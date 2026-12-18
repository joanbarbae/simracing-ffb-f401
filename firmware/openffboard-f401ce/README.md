# OpenFFBoard en la WeAct Black Pill STM32F401CEU6 (port no oficial)

Port comunitario de OpenFFBoard para la **Black Pill STM32F401CEU6** (84 MHz, 512 KB de flash, 96 KB de RAM, cristal de 25 MHz).
Está pensado para un **motor DC con escobillas con un puente H por PWM (BTS7960 / IBT-2)** y un **encoder incremental ABZ local**
(magnético MT6701 / AS5047P u óptico).

> **Estado:** compila, pero **no se ha probado en hardware**. Pruébalo con el motor sin correa y con un límite de potencia bajo.
> No hay soporte para TMC4671, CAN, I2C (PCF8574 / ADS111x), UART ni MIDI.

## Pines

| Pin | Función | Notas |
|---|---|---|
| PB6 | PWM1 (TIM4_CH1) | → RPWM del BTS7960 |
| PB7 | PWM2 (TIM4_CH2) | → LPWM del BTS7960 |
| PB4 | Encoder A (TIM3_CH1) | Salida push-pull de 3,3 V o open collector con pull-up a **3V3** |
| PB5 | Encoder B (TIM3_CH2) | |
| PA8 | Encoder Z (índice) | Opcional |
| PB9 | Paro de emergencia | **LOW = paro.** Contacto NO a GND (pull-up interno) |
| PA0 | Botón A | Activo en HIGH: pulsador a **3V3**. Centra el encoder; mantenido al arrancar fuerza el modo failsafe. El botón KEY de la placa (a GND) **no** sirve aquí |
| PA1..PA6 | Entradas analógicas 1-6 | Pedales y freno de mano. Máximo 3,3 V |
| PA7 / PB0 | VEXT / VINT | Detección de tensión para la resistencia de frenado. **Conéctalas a GND** si no las usas |
| PB1 | Salida de la resistencia de frenado | |
| PA15, PB3, PB8, PB10, PA9, PA10 | Botones digitales 1-6 | Pull-up interno, botón a GND |
| PB12 / PB13 / PB14 / PB15 | SPI2 CS / SCK / MISO / MOSI | Placas de botones por SPI y cambio |
| PC13 | LED de sistema | LED azul de la placa (activo en bajo, así que se ve invertido) |
| PB2 | LED de error | Externo, con resistencia |
| PC14 | LED de clipping | Externo, máximo unos 3 mA (pin de baja potencia) |
| PA11 / PA12 | USB | |
| PA13 / PA14 | SWD | |

Los pines de habilitación del BTS7960 (R_EN / L_EN) **no los controla el firmware**. Conéctalos a 3V3 a través del
contacto **NC** de la seta de emergencia, con una resistencia de 10k a GND, para que el paro también funcione por hardware.

## Compilar

```bash
cd Firmware
make MCU_TARGET=F401CE_BLACKPILL
```

Resultado: `build/OpenFFBoard_F401CE_BLACKPILL.hex` / `.bin`.

## Cargar

- **DFU por USB:** mantén BOOT0, pulsa y suelta NRST y suelta BOOT0. Después usa STM32CubeProgrammer (USB) o
  `dfu-util -a 0 -s 0x08000000:leave -D OpenFFBoard_F401CE_BLACKPILL.bin`.
- **ST-Link (SWD):** carga el `.hex` con STM32CubeProgrammer.
- Primera carga: haz un **borrado completo** del chip.

## Configuración en OpenFFBoard Configurator

1. Clase principal: **FFB Wheel**.
2. Driver de motor: **PWM**. Modo: **Dual PWM**. Frecuencia: **17 kHz**.
3. Encoder: **Local ABN**. CPR = cuentas por vuelta (×4 de los PPR). Por ejemplo, 4096 para un MT6701 configurado a 1024 PPR.
4. **Power:** empieza muy bajo y súbelo según la corriente máxima que admita tu motor.

## Diferencias con la F411RE / F407

- Reloj: HSE de 25 MHz → SYSCLK de 84 MHz (VOS scale 2, 2 estados de espera de flash), USB a 48 MHz.
- RAM de 96 KB: el magic de DFU se escribe en `0x20017FF0` (en `main.c` y en el archivo de arranque).
- Sin CCMRAM. La RAM dinámica sigue siendo el heap de FreeRTOS de 64 KB, igual que en los targets oficiales.
- El código de inicialización está escrito a mano a partir del target F411RE; **no hay archivo `.ioc` de CubeMX**.
