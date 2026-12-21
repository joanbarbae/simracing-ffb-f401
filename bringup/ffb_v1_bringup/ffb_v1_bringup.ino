/*
  FFB V1 - Firmware de PRUEBAS (bring-up), NO es un firmware FFB.
  Placa: STM32 Black Pill F401CE (WeAct) - core STM32duino
  Driver: BTS7960 (IBT-2)  |  Motor: Johnson 14.4V a 12V  |  Encoder incremental A/B

  Sirve para: comprobar sentido de giro, lectura del encoder, limites de PWM
  y corriente ANTES de cargar el firmware FFB definitivo.

  Pines (los MISMOS que el firmware OpenFFBoard F401CE_BLACKPILL):
    PB6  -> RPWM  (TIM4_CH1)        PB9 <- Paro de emergencia (contacto NO a GND: LOW = paro)
    PB7  -> LPWM  (TIM4_CH2)        PA5 <- R_IS (opcional, via divisor 10k/10k)
    PB4  <- Encoder A (TIM3_CH1)    PA6 <- L_IS (opcional, via divisor 10k/10k)
    PB5  <- Encoder B (TIM3_CH2)    PC13 -> LED placa (encendido = puente habilitado)
    R_EN + L_EN del BTS7960: a 3V3 a traves del contacto NC de la seta (10k a GND).
    El firmware no los controla: "deshabilitar" aqui = PWM a 0.

  Comandos por monitor serie USB (115200):
    e = habilitar puente     d = deshabilitar (PWM 0, EN bajo)
    + / - = subir/bajar consigna 2%      0 = consigna 0
    r = invertir sentido     z = poner encoder a cero
    1..9 = limite de PWM 10%..90% (por defecto 30%)
    p = imprimir estado
*/

#include <Arduino.h>

// ---------------- Configuracion ----------------
static const uint32_t PWM_FREQ_HZ      = 20000;  // 20 kHz: inaudible y dentro del limite del BTS7960 (~25 kHz)
static const float    PWM_LIMIT_HARD   = 0.80f;  // maximo absoluto, nunca se supera
static float          pwmLimit         = 0.30f;  // limite inicial conservador
static const int32_t  ENC_CPR          = 4096;   // MT6701 a 1024 PPR (x4). LPD3806-600: 2400
static const float    GEAR_RATIO       = 1.0f;   // 1.0 si el encoder va en el eje del volante (diseño de cad/); 15.0 si fuera en el motor
static const float    WHEEL_RANGE_DEG  = 900.0f; // rango total del volante
static const float    SOFT_STOP_MARGIN = 20.0f;  // grados antes del tope en que se corta
static const float    IS_TRIP_VOLTS    = 1.40f;  // tension en ADC (tras divisor) que dispara sobrecorriente
static const uint32_t RAMP_MS_PER_PCT  = 15;     // rampa: ms por cada 1% de PWM
static const uint32_t DEADMAN_MS       = 3000;   // sin comandos y con PWM > 0 -> para

// ---------------- Pines ----------------
#define PIN_RPWM  PB6
#define PIN_LPWM  PB7
#define PIN_ESTOP PB9
#define PIN_RIS   PA5
#define PIN_LIS   PA6
static const bool USE_IS_PINS = false;   // true si conectas R_IS/L_IS con divisor
#define PIN_LED   PC13

HardwareTimer *pwmTim;
TIM_HandleTypeDef htim3;

static bool    enabled  = false;
static bool    reversed = false;
static float   target   = 0.0f;   // -1..1 (antes de limite)
static float   output   = 0.0f;   // valor rampeado aplicado
static uint32_t lastCmdMs = 0;
static const char *lastFault = "ninguno";

// ---------------- Encoder (TIM3 16 bits ampliado a 32 por software, x4) ----------------
static void encoderInit() {
  __HAL_RCC_TIM3_CLK_ENABLE();
  __HAL_RCC_GPIOB_CLK_ENABLE();

  GPIO_InitTypeDef g = {0};
  g.Pin       = GPIO_PIN_4 | GPIO_PIN_5;
  g.Mode      = GPIO_MODE_AF_PP;
  g.Pull      = GPIO_NOPULL;            // MT6701 push-pull. Si es open collector: pull-ups 2.2k a 3.3V
  g.Speed     = GPIO_SPEED_FREQ_LOW;
  g.Alternate = GPIO_AF2_TIM3;
  HAL_GPIO_Init(GPIOB, &g);

  htim3.Instance               = TIM3;
  htim3.Init.Prescaler         = 0;
  htim3.Init.CounterMode       = TIM_COUNTERMODE_UP;
  htim3.Init.Period            = 0xFFFF;
  htim3.Init.ClockDivision     = TIM_CLOCKDIVISION_DIV1;
  htim3.Init.AutoReloadPreload = TIM_AUTORELOAD_PRELOAD_DISABLE;

  TIM_Encoder_InitTypeDef e = {0};
  e.EncoderMode  = TIM_ENCODERMODE_TI12;   // x4
  e.IC1Polarity  = TIM_ICPOLARITY_RISING;
  e.IC1Selection = TIM_ICSELECTION_DIRECTTI;
  e.IC1Prescaler = TIM_ICPSC_DIV1;
  e.IC1Filter    = 0x6;                    // filtro digital anti-ruido
  e.IC2Polarity  = TIM_ICPOLARITY_RISING;
  e.IC2Selection = TIM_ICSELECTION_DIRECTTI;
  e.IC2Prescaler = TIM_ICPSC_DIV1;
  e.IC2Filter    = 0x6;
  HAL_TIM_Encoder_Init(&htim3, &e);
  HAL_TIM_Encoder_Start(&htim3, TIM_CHANNEL_ALL);
  __HAL_TIM_SET_COUNTER(&htim3, 0);
}

// Extiende el contador de 16 bits: se llama a menudo desde loop() (bastan unas
// pocas veces por cada 32768 cuentas, muy por encima de la velocidad de un volante)
static int32_t  encAccum = 0;
static uint16_t encLast  = 0;
static inline void encoderUpdate() {
  uint16_t now = (uint16_t)__HAL_TIM_GET_COUNTER(&htim3);
  encAccum += (int16_t)(now - encLast);
  encLast = now;
}
static inline void encoderZero() { encoderUpdate(); encAccum = 0; }
static inline int32_t encoderCount() { encoderUpdate(); return encAccum; }
static inline float wheelDeg() {
  return (float)encoderCount() * 360.0f / ((float)ENC_CPR * GEAR_RATIO);
}

// ---------------- Motor ----------------
static void applyPwm(float v) {   // v en -1..1, ya limitado
  if (reversed) v = -v;
  uint32_t r = 0, l = 0;
  if (v > 0) r = (uint32_t)(v * 100.0f + 0.5f);
  if (v < 0) l = (uint32_t)(-v * 100.0f + 0.5f);
  // Nunca ambos lados a la vez
  pwmTim->setCaptureCompare(1, r, PERCENT_COMPARE_FORMAT);
  pwmTim->setCaptureCompare(2, l, PERCENT_COMPARE_FORMAT);
}

static void disableBridge(const char *why) {
  target = 0; output = 0;
  applyPwm(0);
  digitalWrite(PIN_LED, HIGH);      // LED PC13 es activo en bajo
  if (enabled && why) { lastFault = why; Serial.print("!! PARO: "); Serial.println(why); }
  enabled = false;
}

static float isVolts(uint32_t pin) { return analogRead(pin) * 3.3f / 4095.0f; }

static void printStatus() {
  Serial.print(enabled ? "EN " : "OFF ");
  Serial.print("tgt="); Serial.print(target * 100, 0);
  Serial.print("% out="); Serial.print(output * 100, 0);
  Serial.print("% lim="); Serial.print(pwmLimit * 100, 0);
  Serial.print("% cnt="); Serial.print(encoderCount());
  Serial.print(" volante="); Serial.print(wheelDeg(), 1);
  Serial.print("deg R_IS="); Serial.print(isVolts(PIN_RIS), 2);
  Serial.print("V L_IS="); Serial.print(isVolts(PIN_LIS), 2);
  Serial.print("V rev="); Serial.print(reversed);
  Serial.print(" ultimo_fallo="); Serial.println(lastFault);
}

void setup() {
  pinMode(PIN_LED, OUTPUT);   digitalWrite(PIN_LED, HIGH);
  pinMode(PIN_ESTOP, INPUT_PULLUP);
  analogReadResolution(12);

  // PWM en TIM4: PB6 = CH1 (RPWM), PB7 = CH2 (LPWM)
  pwmTim = new HardwareTimer(TIM4);
  pwmTim->setMode(1, TIMER_OUTPUT_COMPARE_PWM1, PIN_RPWM);
  pwmTim->setMode(2, TIMER_OUTPUT_COMPARE_PWM1, PIN_LPWM);
  pwmTim->setOverflow(PWM_FREQ_HZ, HERTZ_FORMAT);
  pwmTim->setCaptureCompare(1, 0, PERCENT_COMPARE_FORMAT);
  pwmTim->setCaptureCompare(2, 0, PERCENT_COMPARE_FORMAT);
  pwmTim->resume();

  encoderInit();
  Serial.begin(115200);
  lastCmdMs = millis();
}

void loop() {
  encoderUpdate();

  // ---- Comandos ----
  while (Serial.available()) {
    char c = Serial.read();
    lastCmdMs = millis();
    switch (c) {
      case 'e':
        if (digitalRead(PIN_ESTOP) == LOW) { Serial.println("Seta de emergencia activa"); break; }
        target = 0; output = 0; applyPwm(0);
        digitalWrite(PIN_LED, LOW);
        enabled = true; Serial.println("Puente habilitado (consigna 0)"); break;
      case 'd': disableBridge(nullptr); Serial.println("Puente deshabilitado"); break;
      case '+': target = min(target + 0.02f,  1.0f); break;
      case '-': target = max(target - 0.02f, -1.0f); break;
      case '0': target = 0; break;
      case 'r': if (output == 0) reversed = !reversed; else Serial.println("Pon consigna 0 antes"); break;
      case 'z': encoderZero(); break;
      case 'p': break;
      default:
        if (c >= '1' && c <= '9') pwmLimit = min((c - '0') * 0.10f, PWM_LIMIT_HARD);
        else continue;
    }
    printStatus();
  }

  // ---- Protecciones ----
  if (enabled) {
    if (digitalRead(PIN_ESTOP) == LOW) disableBridge("seta de emergencia");
    float half = WHEEL_RANGE_DEG / 2.0f - SOFT_STOP_MARGIN;
    float a = wheelDeg();
    // Solo corta si empuja hacia fuera del rango
    if ((a > half && output > 0) || (a < -half && output < 0)) disableBridge("limite de giro software");
    if (USE_IS_PINS && (isVolts(PIN_RIS) > IS_TRIP_VOLTS || isVolts(PIN_LIS) > IS_TRIP_VOLTS)) disableBridge("sobrecorriente (IS)");
    if (output != 0 && millis() - lastCmdMs > DEADMAN_MS) disableBridge("sin comandos (hombre muerto)");
  }

  // ---- Rampa y limite ----
  static uint32_t lastRamp = 0;
  if (millis() - lastRamp >= RAMP_MS_PER_PCT) {
    lastRamp = millis();
    float t = constrain(target, -pwmLimit, pwmLimit);
    if (!enabled) t = 0;
    if (output < t) output = min(output + 0.01f, t);
    else if (output > t) output = max(output - 0.01f, t);
    applyPwm(output);
  }

  // ---- Telemetria periodica ----
  static uint32_t lastPrint = 0;
  if (enabled && millis() - lastPrint > 250) { lastPrint = millis(); printStatus(); }
}
