// =====================================================================
//  FFB V1 - Parámetros (edita aquí). Todas las medidas en mm.
//  Ejes del conjunto: X lateral, Y a lo largo del eje del volante
//  (Y=0 = cara delantera de la placa frontal, +Y hacia atrás), Z arriba
//  (Z=0 = cara superior de la base).
// =====================================================================

// ---------- MEDIR ANTES DE IMPRIMIR ----------
motor_d        = 36;    // Diámetro de la carcasa del motor Johnson (550 ≈ 36, 775 ≈ 42)
motor_len      = 60;    // Longitud de la carcasa (cara frontal a tapa trasera)
motor_shaft_d  = 3.17;  // Diámetro del eje del motor (3.17 o 5)
motor_shaft_len = 12;   // Lo que sobresale el eje del motor (sin piñón). Si es >= 22 la polea lleva buje y prisionero
mt6701_pcb     = [20, 20]; // Tamaño de la placa del encoder MT6701 (ancho, alto)
mt6701_holes_dx = 0;    // Separación de sus 2 agujeros de montaje (0 = sin tornillos, se pega)
mt6701_chip_h  = 1.0;   // Altura del chip sobre la PCB
pcb_t          = 1.6;   // Grosor de la PCB del encoder

// ---------- Transmisión GT2: dos etapas, 15:1 ----------
// Etapa 1: motor 16T -> 72T (polea doble, eje intermedio)   = 4.5:1
// Etapa 2: 24T (polea doble) -> 80T (eje del volante)       = 3.33:1
motor_teeth    = 16;
mid_big_teeth  = 72;
mid_small_teeth = 24;
wheel_teeth    = 80;
belt1_len      = 200;   // Correa cerrada GT2 de la etapa 1 (motor)
belt2_len      = 200;   // Correa cerrada GT2 de la etapa 2 (volante)
belt_w         = 10;
tooth_tol      = 0.05;  // Holgura del diente impreso (aumentar si la correa entra justa)
tension_slot   = 5;     // Recorrido ± del motor para tensar la etapa 1
mid_slot_down  = 4;     // Recorrido del eje intermedio hacia abajo (tensa la etapa 2)
mid_slot_up    = 1.5;   // ... y hacia arriba (poco: la polea doble queda cerca del buje de la 80T)

// ---------- Eje intermedio (fijo) ----------
mid_axle_d     = 8;     // Tornillo M8 x 90 (DIN 931, con caña lisa) o varilla lisa de 8 mm
mid_brg_od     = 22;    // Rodamiento 608 (patinete): 8 x 22 x 7
mid_brg_w      = 7;

// ---------- Eje del volante y rodamientos ----------
shaft_d        = 12;
bore_fit       = 0.15;  // Holgura de agujeros que abrazan el eje (12 + 0.15)
brg_od         = 28;    // Rodamiento 6001-2RS: 12 x 28 x 8
brg_w          = 8;
brg_fit        = 0.15;  // Ajuste del alojamiento (28 + 0.15). Bajar a 0.05 si queda flojo
collar_w       = 10;    // Anillo de retención de 12 mm (comprado o impreso: shaft_collar)
washer_t       = 2;     // Arandela impresa entre anillo y rodamiento

// ---------- Estructura ----------
plate_t        = 10;    // Grosor de las placas
plate_gap      = 50;    // Hueco interior entre placas
plate_w        = 110;
shaft_z        = 145;   // Altura del eje del volante sobre la base
plate_h        = 185;
foot_len       = 25;    // Pie de las placas (atornillado a la base)
foot_t         = 6;
base_t         = 8;

// ---------- Volante ----------
hub_len        = 40;    // Buje del volante (abrazadera)
hub_disk_d     = 100;
wheel_pcd      = 70;    // Patrón estándar 6 x M5 sobre 70 mm
rim_d          = 270;   // Diámetro exterior del aro impreso

// ---------- Caja de electrónica (MEDIR los módulos) ----------
box_in         = [170, 115, 55];  // Interior X, Y, Z
bts_holes      = [41, 41];        // BTS7960: separación de agujeros (X, Y)  <- MEDIR
bts_pos        = [20, 15];        // Esquina del módulo dentro de la caja
buck_holes     = [[0,0],[36,15]]; // Buck: agujeros relativos (diagonal)     <- MEDIR
buck_pos       = [100, 70];
blackpill_pcb  = [53, 21];        // Black Pill WeAct
blackpill_pos  = [100, 15];
estop_on_lid   = true;            // Agujero de 22 mm para la seta en la tapa
fan_box        = 40;              // Ventilador lateral de la caja (40 mm)

// ---------- Ventilador del motor ----------
fan_size       = 60;    // 40 / 50 / 60
fan_hole       = 50;    // Separación de agujeros: 40mm->32, 50mm->40, 60mm->50

// ---------- Calidad ----------
$fa = 3;
$fs = 0.35;
