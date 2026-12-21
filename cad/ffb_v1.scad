// =====================================================================
//  FFB V1 - Base de volante con motor Johnson, dos etapas GT2 (15:1) y eje de 12 mm
//  OpenSCAD 2021.01+.  Parámetros en ffb_v1_params.scad
//
//  Uso:  openscad -D 'part="pulley_80t"' -o pulley_80t.stl ffb_v1.scad
//        part = "assembly" para ver el conjunto.
//  Cada pieza se genera ya en su orientación de impresión.
// =====================================================================
include <ffb_v1_params.scad>

part = "assembly";  // ver lista al final

// ---------------------------------------------------------------------
//  Cálculos derivados
// ---------------------------------------------------------------------
function gt2_pd(z) = z * 2 / PI;           // Diámetro primitivo
function gt2_od(z) = gt2_pd(z) - 2 * 0.254; // Diámetro exterior (PLD 0.254)

function belt_L(C, d, D) = let(th = asin((D - d) / (2 * C)))
    2 * C * cos(th) + PI * (D + d) / 2 + (th * PI / 180) * (D - d);
function cd_solve(L, d, D, lo, hi, n) = n == 0 ? (lo + hi) / 2 :
    let(m = (lo + hi) / 2)
    belt_L(m, d, D) < L ? cd_solve(L, d, D, m, hi, n - 1) : cd_solve(L, d, D, lo, m, n - 1);

function cdist(L, z1, z2) = cd_solve(L, gt2_pd(z1), gt2_pd(z2), gt2_pd(z2) / 2 + 1, L / 2, 60);
C2 = cdist(belt2_len, mid_small_teeth, wheel_teeth);   // eje del volante <-> eje intermedio
C1 = cdist(belt1_len, motor_teeth, mid_big_teeth);     // eje intermedio <-> motor
z_mid   = shaft_z - C2;
motor_z = z_mid - C1;
ratio   = (mid_big_teeth / motor_teeth) * (wheel_teeth / mid_small_teeth);

// Posiciones a lo largo del eje (Y)
Y_front_in  = plate_t;
Y_rear_in   = plate_t + plate_gap;
Y_rear_out  = 2 * plate_t + plate_gap;

cap_bore    = 8;
cap_h       = cap_bore + 2 + 2.6;           // tapa del imán
Y_cap0      = Y_rear_out + washer_t + collar_w;
shaft_rear  = Y_cap0 + cap_bore;
magnet_face = Y_cap0 + cap_h;
Y_pcb_back  = magnet_face + 1.5 + mt6701_chip_h + pcb_t;  // 1.5 mm imán-chip

hub_disk_t  = 6;
Y_hub_back  = -(washer_t + collar_w);
Y_hub_front = Y_hub_back - hub_len;
shaft_front = Y_hub_front + 0.5;
shaft_len   = shaft_rear - shaft_front;

spacer_xy   = [[-45, plate_h - 20], [45, plate_h - 20], [-45, 95], [45, 95]];  // (X, Z) varillas M5
foot_hole_x = 35;
foot_hole_off = foot_len / 2 + 2;            // desde la cara exterior de la placa
enc_insert_x = 25;

echo(str("Reducción total = ", ratio, ":1"));
echo(str("Etapa 1: ", motor_teeth, "T/", mid_big_teeth, "T, correa ", belt1_len, " mm, distancia entre ejes = ", C1, " mm"));
echo(str("Etapa 2: ", mid_small_teeth, "T/", wheel_teeth, "T, correa ", belt2_len, " mm, distancia entre ejes = ", C2, " mm"));
echo(str("Alturas sobre la base: volante ", shaft_z, ", intermedio ", z_mid, ", motor ", motor_z));
echo(str("Eje del volante: cortar a ", shaft_len, " mm"));
echo(str("Planos de correa en Y: etapa 1 = ", belt1_y, ", etapa 2 = ", belt2_y));
echo(str("Holguras: buje 80T - polea 72T = ", C2 - 16 - (gt2_od(mid_big_teeth) + 3) / 2,
         " mm; cuello - polea 80T = ", C2 - cp_neck_d / 2 - (gt2_od(wheel_teeth) + 3) / 2, " mm"));
assert(motor_z - tension_slot - 35 >= foot_t + 1, "El motor queda demasiado bajo: sube shaft_z");
assert(Y_80_base + pulley_body_h(wheel_teeth) + hub80_h <= Y_rear_in - 1, "El buje de la 80T choca con la placa trasera");

// ---------------------------------------------------------------------
//  Utilidades
// ---------------------------------------------------------------------
module hex_pocket(af, h) { cylinder(d = af / cos(30) + 0.4, h = h, $fn = 6); }

module rounded_square(size, r) {
    offset(r = r) offset(delta = -r) square(size);
}

// Corte de abrazadera: ranura en +X y tornillos M-bolt a través de la ranura
module clamp_cut(od, bore, z0, h, bolt = 4) {
    nut_af = bolt == 3 ? 5.5 : 7;
    head_d = bolt == 3 ? 6.5 : 8;
    bx = bore / 2 + (od / 2 - bore / 2) / 2;
    translate([0, -0.8, z0 - 0.01]) cube([od / 2 + 1, 1.6, h + 0.02]);
    zs = h >= 20 ? [z0 + h * 0.28, z0 + h * 0.75] : [z0 + h / 2];
    for (z = zs) translate([bx, 0, z]) {
        rotate([90, 0, 0]) cylinder(d = bolt + 0.4, h = od + 2, center = true);
        translate([0, 3, 0]) rotate([-90, 0, 0]) cylinder(d = head_d, h = od);
        translate([0, -3, 0]) rotate([90, 0, 0]) rotate([0, 0, 30]) hex_pocket(nut_af, od);
    }
}

// Tornillo prisionero radial (dirección -X) con alojamiento de tuerca abierto hacia abajo
module grub_cut(bore, z, r_out, bolt = 3, open_down = true) {
    nut_af = bolt == 3 ? 5.5 : 7;
    nut_t  = bolt == 3 ? 2.6 : 3.4;
    rn = bore / 2 + (r_out - bore / 2) * 0.45;
    translate([0, 0, z]) rotate([0, -90, 0]) cylinder(d = bolt + 0.3, h = r_out + 1);
    translate([-rn - nut_t / 2, -(nut_af + 0.4) / 2, open_down ? -0.01 : z - (nut_af + 0.4) / 2])
        cube([nut_t, nut_af + 0.4, open_down ? z + (nut_af + 0.4) / 2 : 50]);
}

// ---------------------------------------------------------------------
//  Poleas GT2
// ---------------------------------------------------------------------
module gt2_groove() {
    hull() {
        translate([0, -(0.75 - 0.555)]) circle(r = 0.555 + tooth_tol, $fn = 24);
        for (s = [-1, 1]) translate([s * (0.6 + tooth_tol), 0.4]) circle(r = 0.2, $fn = 12);
    }
}

module gt2_2d(z) {
    od = gt2_od(z);
    difference() {
        circle(d = od, $fn = max(60, z * 4));
        for (i = [0 : z - 1]) rotate(i * 360 / z) translate([0, od / 2]) gt2_groove();
    }
}

// Cuerpo dentado con dos pestañas. Devuelve la altura total por echo.
function pulley_body_h(z) = 1.5 + (belt_w + 1) + 2.25 + 0.8;

module gt2_body(z) {
    od = gt2_od(z);
    fd = od + 3;
    ht = belt_w + 1;
    cylinder(d = fd, h = 1.5);
    translate([0, 0, 1.5]) linear_extrude(ht) gt2_2d(z);
    translate([0, 0, 1.5 + ht]) cylinder(d1 = od - 1.5, d2 = fd, h = 2.25);
    translate([0, 0, 1.5 + ht + 2.25]) cylinder(d = fd, h = 0.8);
}

// Polea grande: 80T, buje-abrazadera para eje de 12 mm (2 x M4)
hub80_d = 32;
hub80_h = 28;
teeth_mid = 1.5 + (belt_w + 1) / 2;   // centro del dentado desde la base de la polea

// Polea doble del eje intermedio (72T + 24T), entre dos arandelas de 2 mm con 0.5 mm de juego
cp_len     = plate_gap - 2 * washer_t - 0.5;
Y_cp_front = Y_front_in + washer_t;
Y_cp_rear  = Y_cp_front + cp_len;
cp_neck_d  = 28.6;
belt1_y = Y_cp_rear - teeth_mid;                                   // etapa 1 (72T, cerca de la placa trasera)
belt2_y = Y_cp_front + 0.8 + 2.25 + (belt_w + 1) / 2;              // etapa 2 (24T, cerca de la delantera)
// La 80T va con la pestaña plana hacia delante y el buje hacia atrás
Y_80_base = belt2_y - teeth_mid;
module pulley_80t() {
    hb = pulley_body_h(wheel_teeth);
    difference() {
        union() {
            gt2_body(wheel_teeth);
            translate([0, 0, hb - 0.01]) cylinder(d = hub80_d, h = hub80_h + 0.01);
        }
        translate([0, 0, -1]) cylinder(d = shaft_d + bore_fit, h = 100);
        clamp_cut(hub80_d, shaft_d + bore_fit, hb, hub80_h, 4);
    }
}

// Polea del motor. Los motores de taladro suelen tener solo ~12 mm de eje: en ese caso
// la polea no lleva buje y se monta a presión sobre el eje limado en D, con epoxi
// (el par en el eje del motor es pequeño, < 0.2 N·m).
motor_pulley_hub = motor_shaft_len >= pulley_body_h(motor_teeth) + 6;
module pulley_motor(z = motor_teeth) {
    if (motor_pulley_hub) pulley_motor_hub(z); else pulley_motor_press(z);
}
module pulley_motor_press(z) {
    bore = motor_shaft_d + 0.05;
    difference() {
        gt2_body(z);
        difference() {
            translate([0, 0, -1]) cylinder(d = bore, h = 100);
            translate([bore / 2 - 0.4, -5, -2]) cube([10, 10, 104]);
        }
        translate([0, 0, -0.01]) cylinder(d1 = bore + 0.8, d2 = bore, h = 0.4);  // chaflán de entrada
    }
}
module pulley_motor_hub(z) {
    hb = pulley_body_h(z);
    bore = motor_shaft_d + 0.15;
    fd = gt2_od(z) + 3;
    hub_d = max(fd, bore + 11);
    cone = (hub_d - fd) / 2;          // transición a 45° si el buje es más ancho que la pestaña
    hub_h = 9;
    difference() {
        union() {
            gt2_body(z);
            translate([0, 0, hb - 0.01]) cylinder(d1 = fd, d2 = hub_d, h = cone + 0.01);
            translate([0, 0, hb + cone - 0.01]) cylinder(d = hub_d, h = hub_h + 0.01);
        }
        // eje en D: plano a 0.4 mm (lima el eje del motor)
        difference() {
            translate([0, 0, -1]) cylinder(d = bore, h = 100);
            translate([bore / 2 - 0.4, -5, -2]) cube([10, 10, 104]);
        }
        // prisionero M3 contra el plano, tuerca insertada desde arriba
        translate([0, 0, hb + cone + hub_h / 2]) rotate([0, 90, 0]) cylinder(d = 3.3, h = hub_d);
        translate([bore / 2 + 1.2, -3.05, hb + cone + hub_h / 2 - 3.05]) cube([2.7, 6.1, 20]);
    }
}

// Polea doble del eje intermedio: 72T (abajo, con 2 rodamientos 608) + cuello + 24T arriba.
// Gira sobre un eje fijo M8. El par pasa de la 72T a la 24T por el plástico, no por el eje.
// Orientación de impresión: 72T sobre la cama. En el conjunto z=0 mira hacia la placa trasera.
module pulley_72t_24t() {
    hb  = pulley_body_h(mid_big_teeth);
    hs  = pulley_body_h(mid_small_teeth);
    z24 = cp_len - hs;                     // inicio del cuerpo de la 24T
    seat = mid_brg_od + brg_fit;
    s2_top = z24 - (19 - (mid_axle_d + 0.6)) / 2;   // el cono de 45° termina donde empieza la 24T
    difference() {
        union() {
            gt2_body(mid_big_teeth);
            translate([0, 0, hb - 0.01]) cylinder(d = cp_neck_d, h = z24 - hb + 0.02);
            translate([0, 0, z24]) gt2_body(mid_small_teeth);
        }
        // rodamiento 1 (cara trasera) y paso holgado hasta el rodamiento 2
        translate([0, 0, -1]) cylinder(d = seat, h = mid_brg_w + 1);
        translate([0, 0, mid_brg_w - 0.01]) cylinder(d = seat + 0.35, h = s2_top - 2 * mid_brg_w + 0.02);
        // rodamiento 2 (al final del cuello), tope de 1.5 mm y cono de 45° hacia el agujero de la 24T
        translate([0, 0, s2_top - mid_brg_w]) cylinder(d = seat, h = mid_brg_w);
        translate([0, 0, s2_top - 0.01]) cylinder(d1 = 19, d2 = mid_axle_d + 0.6, h = (19 - mid_axle_d - 0.6) / 2 + 0.02);
        translate([0, 0, -1]) cylinder(d = mid_axle_d + 0.6, h = cp_len + 2);
        translate([0, 0, -0.01]) cylinder(d1 = seat + 0.8, d2 = seat, h = 0.4);  // chaflán de entrada
    }
}

// ---------------------------------------------------------------------
//  Placas con rodamiento 6001 (orientación de impresión: cara exterior arriba)
//  Local: x lateral, y = altura (Z del conjunto), z = grosor (z=plate_t exterior)
// ---------------------------------------------------------------------
module plate(rear = false) {
    difference() {
        union() {
            translate([-plate_w / 2, 0, 0])
                linear_extrude(plate_t) rounded_square([plate_w, plate_h], 6);
            // pie
            translate([-plate_w / 2, 0, plate_t]) cube([plate_w, foot_t, foot_len]);
            // escuadras
            for (x = [-plate_w / 2, plate_w / 2 - 6]) translate([x, 0, 0])
                rotate([90, 0, 90]) linear_extrude(6)
                    polygon([[foot_t, plate_t], [foot_t + 22, plate_t], [foot_t, plate_t + foot_len - 1]]);
        }
        // alojamiento del rodamiento (abierto hacia fuera) + labio interior
        translate([0, shaft_z, plate_t - brg_w]) cylinder(d = brg_od + brg_fit, h = brg_w + 1);
        translate([0, shaft_z, -1]) cylinder(d = 22, h = plate_t + 2);
        // eje intermedio M8 (colisos: abajo tensa la etapa 2)
        hull() for (dz = [-mid_slot_down, mid_slot_up]) translate([0, z_mid + dz, -1])
            cylinder(d = mid_axle_d + 0.4, h = plate_t + 2);
        // varillas separadoras M5
        for (p = spacer_xy) translate([p[0], p[1], -1]) cylinder(d = 5.4, h = plate_t + 2);
        // tornillos del pie (M4)
        for (x = [-foot_hole_x, foot_hole_x])
            translate([x, -1, plate_t + foot_hole_off]) rotate([-90, 0, 0]) {
                cylinder(d = 4.4, h = foot_t + 2);
                translate([0, 0, foot_t + 1]) cylinder(d = 9, h = 20); // hueco para la cabeza
            }
        if (rear) {
            // paso de la carcasa del motor, con recorrido para tensar
            hull() for (s = [-1, 1]) translate([0, motor_z + s * tension_slot, -1])
                cylinder(d = motor_d + 1, h = plate_t + 2);
            // colisos de la abrazadera del motor
            for (x = [-28, 28], y = [-28, 28]) hull() for (s = [-1, 1])
                translate([x, motor_z + y + s * tension_slot, -1]) cylinder(d = 4.4, h = plate_t + 2);
            // insertos M3 del soporte del encoder
            for (x = [-enc_insert_x, enc_insert_x])
                translate([x, shaft_z, plate_t - 6]) cylinder(d = 4.0, h = 7);
        } else {
            // aligerado de la placa frontal
            translate([0, 62, -1]) linear_extrude(plate_t + 2)
                offset(r = 6) offset(delta = -6) square([56, 50], center = true);
        }
    }
}

module spacer()  { difference() { cylinder(d = 12, h = plate_gap); translate([0, 0, -1]) cylinder(d = 5.5, h = plate_gap + 2); } }
module washer_8() { difference() { cylinder(d = 12.5, h = washer_t); translate([0, 0, -1]) cylinder(d = mid_axle_d + 0.4, h = washer_t + 2); } }
// Anillo de retención impreso para el eje de 12 mm (abrazadera M3), sustituye al comprado
module shaft_collar() {
    difference() {
        cylinder(d = 24, h = collar_w);
        translate([0, 0, -1]) cylinder(d = shaft_d + bore_fit, h = collar_w + 2);
        clamp_cut(24, shaft_d + bore_fit, 0, collar_w, 3);
    }
}
module washer()  { difference() { cylinder(d = 17, h = washer_t); translate([0, 0, -1]) cylinder(d = shaft_d + 0.3, h = washer_t + 2); } }

// ---------------------------------------------------------------------
//  Base
// ---------------------------------------------------------------------
base_y0 = -(foot_len + 8);
base_y1 = Y_rear_out + foot_len + 8;
base_w  = plate_w + 20;
module base() {
    difference() {
        translate([-base_w / 2, base_y0, 0])
            linear_extrude(base_t) rounded_square([base_w, base_y1 - base_y0], 8);
        // tornillos de los pies: M4 con tuerca por debajo
        for (x = [-foot_hole_x, foot_hole_x], y = [-foot_hole_off, Y_rear_out + foot_hole_off])
            translate([x, y, -1]) {
                cylinder(d = 4.4, h = base_t + 2);
                rotate([0, 0, 30]) hex_pocket(7, 4.5);
            }
        // fijación a la mesa (M6 o sargentos)
        for (x = [-base_w / 2 + 10, base_w / 2 - 10], y = [base_y0 + 10, base_y1 - 10])
            translate([x, y, -1]) cylinder(d = 6.6, h = base_t + 2);
        // ventana central
        translate([0, Y_front_in + plate_gap / 2, -1]) linear_extrude(base_t + 2)
            offset(r = 5) offset(delta = -5) square([60, plate_gap - 14], center = true);
    }
    // guías para centrar las placas
    for (y = [Y_front_in, Y_rear_in - 3]) translate([-30, y, base_t]) cube([60, 3, 2]);
}

// ---------------------------------------------------------------------
//  Abrazadera del motor (se atornilla a la cara trasera de la placa trasera)
// ---------------------------------------------------------------------
clamp_ring_h = 20;
module motor_clamp() {
    rd = motor_d + 12;
    ex = motor_d / 2 + 4;
    difference() {
        union() {
            translate([-35, -35, 0]) linear_extrude(5) rounded_square([70, 70], 5);
            cylinder(d = rd, h = clamp_ring_h);
            translate([ex - 4, -8, 0]) cube([14, 16, clamp_ring_h]);
        }
        translate([0, 0, -1]) cylinder(d = motor_d + 0.3, h = clamp_ring_h + 2);
        for (x = [-28, 28], y = [-28, 28]) translate([x, y, -1]) cylinder(d = 4.4, h = 7);
        // ranura de apriete (atraviesa anillo, orejas y brida)
        translate([motor_d / 2 - 1, -1, -1]) cube([40, 2, clamp_ring_h + 2]);
        // tornillo M4 de apriete
        translate([ex + 3, 0, 12.5]) {
            rotate([90, 0, 0]) cylinder(d = 4.4, h = 40, center = true);
            translate([0, 3, 0]) rotate([-90, 0, 0]) cylinder(d = 8, h = 20);
            translate([0, -3, 0]) rotate([90, 0, 0]) rotate([0, 0, 30]) hex_pocket(7, 20);
        }
    }
}

// ---------------------------------------------------------------------
//  Soporte del ventilador del motor (encaja en la tapa trasera del motor)
// ---------------------------------------------------------------------
module motor_fan_shroud() {
    fs = fan_size;
    fh = 22;
    sl = 12;
    od = motor_d + 6;
    difference() {
        union() {
            hull() {
                translate([-fs / 2, -fs / 2, 0]) linear_extrude(3) rounded_square([fs, fs], 4);
                translate([0, 0, fh]) cylinder(d = od, h = 0.01);
            }
            translate([0, 0, fh]) cylinder(d = od, h = sl);
            translate([od / 2 - 3, -6, fh]) cube([10, 12, sl]);
        }
        hull() {
            translate([0, 0, -1]) cylinder(d = fs - 4, h = 4.01);
            translate([0, 0, fh]) cylinder(d = motor_d - 4, h = 0.01);
        }
        translate([0, 0, fh - 0.01]) cylinder(d = motor_d + 0.4, h = sl + 1);
        for (x = [-1, 1], y = [-1, 1]) translate([x * fan_hole / 2, y * fan_hole / 2, -1])
            cylinder(d = 2.8, h = 10); // M3 autorroscante
        // apriete M3
        translate([motor_d / 2 - 1, -0.8, fh - 1]) cube([20, 1.6, sl + 2]);
        translate([od / 2 + 2, 0, fh + sl / 2]) rotate([90, 0, 0]) cylinder(d = 3.3, h = 30, center = true);
        translate([od / 2 + 2, -2.5, fh + sl / 2]) rotate([90, 0, 0]) rotate([0, 0, 30]) hex_pocket(5.5, 10);
        // salidas de aire laterales
        for (a = [0 : 90 : 359]) rotate(a + 45) translate([0, 0, fh + 3]) rotate([0, 90, 0])
            cylinder(d = 5, h = od);
    }
}

// ---------------------------------------------------------------------
//  Encoder magnético MT6701
// ---------------------------------------------------------------------
module magnet_cap() {
    difference() {
        cylinder(d = 20, h = cap_h);
        translate([0, 0, -1]) cylinder(d = shaft_d + bore_fit, h = cap_bore + 1);
        translate([0, 0, cap_h - 2.6]) cylinder(d = 6.15, h = 3);   // imán diametral 6x2.5
        grub_cut(shaft_d + bore_fit, cap_bore / 2, 10, 3, true);
    }
}

enc_h = max(24, mt6701_pcb[1] + 6);
module encoder_bracket() {
    L = Y_pcb_back - Y_rear_out;      // de la placa al fondo de la PCB
    difference() {
        union() {
            for (s = [-1, 1]) {
                translate([s > 0 ? 19 : -35, 0, 0]) cube([16, 5, enc_h]);          // pie
                translate([s > 0 ? 29 : -35, 0, 0]) cube([6, L + 4, enc_h]);       // columna
            }
            translate([-35, L - 1, 0]) cube([70, 5, enc_h]);                     // travesaño
        }
        // agujeros colisos de los pies (M3 a insertos)
        for (s = [-1, 1]) hull() for (dx = [-1.5, 1.5], dz = [-1.5, 1.5])
            translate([s * enc_insert_x + dx, -1, enc_h / 2 + dz]) rotate([-90, 0, 0]) cylinder(d = 3.4, h = 7);
        // alojamiento de la PCB (cara hacia el imán)
        translate([-(mt6701_pcb[0] + 0.4) / 2, L - 1.01, (enc_h - mt6701_pcb[1] - 0.4) / 2])
            cube([mt6701_pcb[0] + 0.4, 1.01, mt6701_pcb[1] + 0.4]);
        // paso de cables
        translate([-5, L - 2, enc_h - 4]) cube([10, 7, 5]);
        if (mt6701_holes_dx > 0) for (s = [-1, 1])
            translate([s * mt6701_holes_dx / 2, L - 2, enc_h / 2]) rotate([-90, 0, 0]) cylinder(d = 2.2, h = 8);
    }
}

// ---------------------------------------------------------------------
//  Buje del volante: abrazadera en el eje + disco 6 x M5 / PCD 70
// ---------------------------------------------------------------------
module wheel_hub() {
    difference() {
        union() {
            cylinder(d = hub_disk_d, h = hub_disk_t);
            translate([0, 0, hub_disk_t]) cylinder(d1 = 54, d2 = 32, h = 8);
            cylinder(d = 32, h = hub_len);
        }
        translate([0, 0, -1]) cylinder(d = shaft_d + bore_fit, h = hub_len + 2);
        clamp_cut(32, shaft_d + bore_fit, hub_disk_t + 8, hub_len - hub_disk_t - 8, 4);
        for (a = [0 : 60 : 359]) rotate(a) translate([wheel_pcd / 2, 0, -1]) {
            cylinder(d = 5.3, h = hub_disk_t + 2);
            translate([0, 0, hub_disk_t - 3]) rotate([0, 0, 30]) hex_pocket(8, 10);  // tuerca M5
        }
    }
}

// ---------------------------------------------------------------------
//  Aro impreso: 4 segmentos + placa central (Ø rim_d)
// ---------------------------------------------------------------------
rim_rc = rim_d / 2 - 14;
spoke_r = [55, 67];
module rim_section() {
    hull() {
        for (u = [-7, 7]) translate([u, 22 - 7]) circle(r = 7);
        translate([-9, 0]) square([18, 1]);
    }
}
module wheel_rim_segment() {
    difference() {
        union() {
            rotate_extrude(angle = 90, $fn = 240) translate([rim_rc, 0]) rim_section();
            rotate(45) translate([45, -12, 0]) cube([rim_rc - 45, 24, 8]);
        }
        // pasadores entre segmentos (varilla M5 o espiga de 5 mm, 30 mm, con epoxi)
        translate([rim_rc, -0.01, 11]) rotate([-90, 0, 0]) cylinder(d = 5.3, h = 15.5);
        translate([-0.01, rim_rc, 11]) rotate([0, 90, 0]) cylinder(d = 5.3, h = 15.5);
        for (r = spoke_r) rotate(45) translate([r, 0, -1]) cylinder(d = 5.3, h = 10);
    }
}
module wheel_center_plate() {
    difference() {
        cylinder(d = 150, h = 6, $fn = 120);
        translate([0, 0, -1]) cylinder(d = 20, h = 8);
        for (a = [0 : 60 : 359]) rotate(a) translate([wheel_pcd / 2, 0, -1]) cylinder(d = 5.3, h = 8);
        for (a = [45 : 90 : 359], r = spoke_r) rotate(a) translate([r, 0, -1]) {
            cylinder(d = 5.3, h = 8);
            rotate([0, 0, 30]) hex_pocket(8, 4.5);  // tuerca M5 por detrás
        }
        // aligerado
        for (a = [0 : 90 : 359]) rotate(a) translate([0, 0, -1]) linear_extrude(8)
            polygon([[46 * cos(-28), 46 * sin(-28)], [68 * cos(-30), 68 * sin(-30)],
                     [68 * cos(30), 68 * sin(30)], [46 * cos(28), 46 * sin(28)]]);
    }
}

// ---------------------------------------------------------------------
//  Caja de electrónica
// ---------------------------------------------------------------------
wall = 2.4;
floor_t = 3;
box_out = [box_in[0] + 2 * wall, box_in[1] + 2 * wall, box_in[2] + floor_t];
perf_holes = [[0, 0], [85, 0], [0, 65], [85, 65]];  // placa perforada 70x90 (MEDIR)
perf_pos   = [75, 12];
usb_slot   = [47, 17];  // (Y, Z) del centro del USB-C en la pared +X (MEDIR tras montar)

module standoff(p, h = 6) translate([wall + p[0], wall + p[1], floor_t - 0.01])
    difference() { cylinder(d = 7, h = h); cylinder(d = 2.6, h = h + 1); }

module electronics_box() {
    L = box_out[0]; W = box_out[1]; H = box_out[2];
    difference() {
        linear_extrude(H) rounded_square([L, W], 4);
        translate([wall, wall, floor_t]) linear_extrude(H) rounded_square([box_in[0], box_in[1]], 2);
        // pared -X: alimentación (Ø16) y motor (Ø12.5)
        translate([-1, W * 0.3, floor_t + 20]) rotate([0, 90, 0]) cylinder(d = 16, h = wall + 2);
        translate([-1, W * 0.7, floor_t + 20]) rotate([0, 90, 0]) cylinder(d = 12.5, h = wall + 2);
        // pared +X: USB-C y sensores (encoder, pedales, botones)
        translate([L - wall - 1, usb_slot[0] - 7, usb_slot[1] - 5]) cube([wall + 2, 14, 10]);
        translate([L - wall - 1, W * 0.8, floor_t + 25]) rotate([0, 90, 0]) cylinder(d = 12.5, h = wall + 2);
        // pared +Y: ventilador de 40 mm sobre el BTS7960
        translate([wall + bts_pos[0] + bts_holes[0] / 2, W + 1, floor_t + 28]) rotate([90, 0, 0]) {
            for (i = [-1 : 1]) translate([0, i * 8, 0]) linear_extrude(wall + 2)
                square([sqrt(max(1, (fan_box - 6) * (fan_box - 6) / 4 - i * i * 64)) * 2, 4], center = true);
            for (x = [-16, 16], y = [-16, 16]) translate([x, y, 0]) cylinder(d = 3.4, h = wall + 2);
        }
        // pared -Y: rejilla de salida de aire
        for (i = [0 : 5]) translate([95 + i * 10, -1, floor_t + 15]) cube([4, wall + 2, 25]);
    }
    // columnas con inserto M3 para la tapa
    for (x = [wall + 4, L - wall - 4], y = [wall + 4, W - wall - 4]) translate([x, y, 0])
        difference() { cylinder(d = 9, h = H); translate([0, 0, H - 8]) cylinder(d = 4.0, h = 9); }
    // separadores para BTS7960, buck y placa perforada (tornillos M3 autorroscantes)
    for (x = [0, bts_holes[0]], y = [0, bts_holes[1]]) standoff([bts_pos[0] + x, bts_pos[1] + y]);
    for (p = buck_holes) standoff(buck_pos + p);
    for (p = perf_holes) standoff(perf_pos + p, 8);
}

module electronics_lid() {
    L = box_out[0]; W = box_out[1];
    difference() {
        union() {
            linear_extrude(3) rounded_square([L, W], 4);
            translate([wall + 0.3, wall + 0.3, 3]) difference() {
                linear_extrude(3) rounded_square([box_in[0] - 0.6, box_in[1] - 0.6], 2);
                translate([2, 2, -1]) linear_extrude(5) rounded_square([box_in[0] - 4.6, box_in[1] - 4.6], 1);
                for (x = [-1, box_in[0] - 13.6], y = [-1, box_in[1] - 13.6]) translate([x, y, -1]) cube([13, 13, 5]);
            }
        }
        for (x = [wall + 4, L - wall - 4], y = [wall + 4, W - wall - 4]) translate([x, y, -1]) {
            cylinder(d = 3.4, h = 10);
            cylinder(d1 = 6.5, d2 = 3.4, h = 1.8);
        }
        if (estop_on_lid) translate([L - 40, W / 2, -1]) cylinder(d = 22.5, h = 10);
    }
}

// ---------------------------------------------------------------------
//  Conjunto (vista previa con motor, eje, rodamientos y correa simplificados)
// ---------------------------------------------------------------------
module belt_vis(y, za, ta, zb, tb) {
    translate([0, y - belt_w / 2, 0]) rotate([-90, 0, 0]) linear_extrude(belt_w)
        mirror([0, 1, 0]) difference() {
            hull() { translate([0, za]) circle(d = gt2_pd(ta) + 1.4); translate([0, zb]) circle(d = gt2_pd(tb) + 1.4); }
            hull() { translate([0, za]) circle(d = gt2_pd(ta) - 0.2); translate([0, zb]) circle(d = gt2_pd(tb) - 0.2); }
        }
}
module place_front_plate() translate([0, plate_t, 0]) rotate([90, 0, 0]) plate(false);

module assembly() {
    color("dimgray") base();
    color("steelblue") place_front_plate();
    color("steelblue") translate([0, Y_rear_in, 0]) rotate([90, 0, 0]) mirror([0, 0, 1]) plate(true);
    // separadores
    color("silver") for (p = spacer_xy) translate([p[0], Y_front_in, p[1]]) rotate([-90, 0, 0]) spacer();
    // eje y rodamientos
    color("lightgray") translate([0, shaft_front, shaft_z]) rotate([-90, 0, 0]) cylinder(d = shaft_d, h = shaft_len);
    color("gold") for (y = [0, Y_rear_out - brg_w]) translate([0, y, shaft_z]) rotate([-90, 0, 0])
        difference() { cylinder(d = brg_od, h = brg_w); translate([0, 0, -1]) cylinder(d = shaft_d, h = brg_w + 2); }
    color("silver") for (y = [-washer_t - collar_w, Y_rear_out + washer_t]) translate([0, y, shaft_z]) rotate([-90, 0, 0])
        difference() { cylinder(d = 22, h = collar_w); translate([0, 0, -1]) cylinder(d = shaft_d, h = collar_w + 2); }
    // polea 80T: pestaña plana hacia delante, buje hacia atrás
    color("orange") translate([0, Y_80_base, shaft_z]) rotate([-90, 0, 0]) pulley_80t();
    // eje intermedio fijo (M8) con arandelas y polea doble
    color("lightgray") translate([0, -6, z_mid]) rotate([-90, 0, 0]) cylinder(d = mid_axle_d, h = Y_rear_out + 18);
    color("silver") for (y = [Y_front_in, Y_cp_rear + 0.5]) translate([0, y, z_mid]) rotate([-90, 0, 0]) washer_8();
    color("darkorange") translate([0, Y_cp_rear, z_mid]) rotate([90, 0, 0]) pulley_72t_24t();
    // motor + polea
    mb = pulley_body_h(motor_teeth);
    mfd = gt2_od(motor_teeth) + 3;
    motor_face = motor_pulley_hub
        ? belt1_y - teeth_mid + mb + (max(mfd, motor_shaft_d + 0.15 + 11) - mfd) / 2 + 9 + 0.5
        : belt1_y + teeth_mid + 0.5;
    if (motor_pulley_hub)
        color("orange") translate([0, belt1_y - teeth_mid, motor_z]) rotate([-90, 0, 0]) pulley_motor();
    else
        color("orange") translate([0, belt1_y + teeth_mid, motor_z]) rotate([90, 0, 0]) pulley_motor();
    color("darkslategray") translate([0, motor_face, motor_z]) rotate([-90, 0, 0]) cylinder(d = motor_d, h = motor_len);
    color("tomato") translate([0, Y_rear_out, motor_z]) rotate([-90, 0, 0]) motor_clamp();
    color("tomato") translate([0, motor_face + motor_len + 22, motor_z]) rotate([90, 0, 0]) motor_fan_shroud();
    // correas (simplificadas)
    color("black", 0.8) belt_vis(belt1_y, z_mid, mid_big_teeth, motor_z, motor_teeth);
    color("black", 0.8) belt_vis(belt2_y, shaft_z, wheel_teeth, z_mid, mid_small_teeth);
    // encoder
    color("purple") translate([0, Y_cap0, shaft_z]) rotate([-90, 0, 0]) magnet_cap();
    color("mediumpurple") translate([0, Y_rear_out, shaft_z - enc_h / 2]) encoder_bracket();
    color("green") translate([-mt6701_pcb[0] / 2, Y_pcb_back - pcb_t, shaft_z - mt6701_pcb[1] / 2]) cube([mt6701_pcb[0], pcb_t, mt6701_pcb[1]]);
    // buje del volante y aro
    color("orange") translate([0, Y_hub_front, shaft_z]) rotate([-90, 0, 0]) wheel_hub();
    color("dimgray") translate([0, Y_hub_front, shaft_z]) rotate([90, 0, 0]) {
        wheel_center_plate();
        translate([0, 0, 6]) for (a = [0 : 90 : 359]) rotate(a) wheel_rim_segment();
    }
}

// ---------------------------------------------------------------------
//  Selector de piezas (orientación de impresión)
// ---------------------------------------------------------------------
if (part == "assembly")               assembly();
else if (part == "pulley_80t")        pulley_80t();
else if (part == "pulley_motor")      pulley_motor();
else if (part == "pulley_72t_24t")    pulley_72t_24t();
else if (part == "washer_8")          washer_8();
else if (part == "shaft_collar")      shaft_collar();
else if (part == "plate_front")       plate(false);
else if (part == "plate_rear")        plate(true);
else if (part == "base")              base();
else if (part == "spacer")            spacer();
else if (part == "washer")            washer();
else if (part == "motor_clamp")       motor_clamp();
else if (part == "motor_fan_shroud")  motor_fan_shroud();
else if (part == "magnet_cap")        magnet_cap();
else if (part == "encoder_bracket")   encoder_bracket();
else if (part == "wheel_hub")         wheel_hub();
else if (part == "wheel_rim_segment") wheel_rim_segment();
else if (part == "wheel_center_plate") wheel_center_plate();
else if (part == "electronics_box")   electronics_box();
else if (part == "electronics_lid")   electronics_lid();
