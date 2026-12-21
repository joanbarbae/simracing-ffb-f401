# Volante simracing FFB DIY: V1 con STM32F401 + BTS7960

Volante de simulación con force feedback casero:

- **Microcontrolador:** WeAct Black Pill STM32F401CEU6
- **Driver de motor:** BTS7960 (IBT-2) en modo dual PWM
- **Motor:** Johnson de 14,4 V (de taladro) a 12 V
- **Transmisión:** dos etapas GT2 de 10 mm, 16T→72T y 24T→80T (**15:1**), dos correas cerradas de 200 mm
- **Encoder:** magnético MT6701 (salida ABZ) en el eje del volante
- **Firmware:** OpenFFBoard adaptado a la F401CE (port no oficial)

> ⚠️ El firmware compila pero **no se ha probado en hardware todavía**. Empieza con el motor sin correa y con **Power** bajo.

## Contenido

| Carpeta | Qué es |
|---|---|
| `firmware/bin/` | Firmware compilado (`.hex` / `.bin`) listo para cargar |
| `firmware/openffboard-f401ce/` | Patch del target `F401CE_BLACKPILL` sobre OpenFFBoard + `build.sh` para recompilarlo |
| `bringup/ffb_v1_bringup/` | Sketch Arduino (STM32duino) de pruebas: giro, encoder, límites de PWM y paro de emergencia |
| `cad/` | Piezas imprimibles en 3D (OpenSCAD + STL): poleas, placas, base, soportes del motor y del encoder, volante y caja de electrónica. Ver [`cad/README.md`](cad/README.md) |

## Cableado (el mismo para el sketch y para el firmware)

| Black Pill | Va a |
|---|---|
| PB6 / PB7 | RPWM / LPWM del BTS7960 |
| PB4 / PB5 | Encoder A / B (MT6701 alimentado a 3,3 V) |
| PA8 | Encoder Z (opcional) |
| PB9 | Seta de emergencia, contacto **NO** a GND (LOW = paro) |
| R_EN + L_EN | 3V3 a través del contacto **NC** de la seta, con 10k a GND (paro por hardware) |
| PA0 | Botón de centrar a **3V3** |
| PA1..PA6 | Pedales y freno de mano (máximo 3,3 V) |
| PA7 y PB0 | A GND (desactivan la lógica de la resistencia de frenado) |
| PA15, PB3, PB8, PB10, PA9, PA10 | Botones a GND |
| 3V3 / GND | VCC / GND del BTS7960 (lógica a 3,3 V) |

Potencia: fuente de 12 V → fusible de 20 A → B+/B− del BTS7960, con un condensador de 4700 µF junto al módulo.
La Black Pill se alimenta por USB. **Masa común.**

Detalle de todos los pines: [`firmware/openffboard-f401ce/README.md`](firmware/openffboard-f401ce/README.md)

## Cargar el firmware

1. Mantén **BOOT0**, pulsa y suelta **NRST** y suelta BOOT0 (modo DFU).
2. Con STM32CubeProgrammer (USB): borrado completo y carga de `firmware/bin/OpenFFBoard_F401CE_BLACKPILL.hex`.
3. Abre OpenFFBoard Configurator y configura: driver **PWM**, modo **Dual PWM**, **17 kHz**, encoder **Local ABN** (CPR 4096) y **Power** bajo.

## Recompilar

```bash
cd firmware/openffboard-f401ce
./build.sh          # necesita git, make y arm-none-eabi-gcc
```

## Mecánica

- Con una sola etapa (4:1 o 5:1) el motor de taladro se queda corto: da unos 0,07 N·m por cada 10 A en su eje. Por eso la V1 usa **15:1** en dos etapas, que da unos 0,9 N·m continuos y 2,2 N·m de pico en el volante.
- Etapa 1: 16T→72T, correa de 200 mm, **53,0 mm** entre ejes. Etapa 2: 24T→80T, correa de 200 mm, **44,4 mm** entre ejes.
- Detalles, piezas y montaje en [`cad/`](cad/README.md): eje de 12 mm cortado a 141,5 mm con rodamientos 6001-2RS, y eje intermedio fijo M8 con 2 rodamientos 608.

## Seguridad

- En FFB el motor trabaja casi parado: la corriente ≈ PWM × 12 V ÷ R del motor. Mide R y limita **Power** a unos 12-15 A como máximo.
- Primeras pruebas sin correa y con la seta de emergencia probada.

## Licencias

- Firmware basado en [OpenFFBoard](https://github.com/Ultrawipf/OpenFFBoard) (MIT, ver `firmware/openffboard-f401ce/LICENSE-OpenFFBoard`). Los archivos de ST conservan su licencia original.
- El resto del repositorio: CC0 (ver `LICENSE`).
