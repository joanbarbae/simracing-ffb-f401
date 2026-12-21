# CAD V1: piezas imprimibles (OpenSCAD)

Diseño paramétrico de toda la mecánica de la V1: motor Johnson, **transmisión GT2 de dos etapas a 15:1** y encoder MT6701 en el eje del volante.

| Etapa | Poleas | Relación | Correa cerrada GT2 de 10 mm | Distancia entre ejes |
|---|---|---|---|---|
| 1. Motor → eje intermedio | 16T → 72T | 4,5:1 | 200 mm | 53,0 mm |
| 2. Eje intermedio → volante | 24T → 80T | 3,33:1 | 200 mm | 44,4 mm |
| **Total** | | **15:1** | | |

Las poleas de 72T y 24T son **una sola pieza** (`pulley_72t_24t`) que gira con dos rodamientos 608 sobre un **eje fijo M8**. El par pasa de una polea a otra por el plástico, no por el eje.

Fuerza estimada en el volante: unos 0,9 N·m continuos (10 A) y 2,2 N·m de pico (25 A).

> **Diseñado pero sin probar físicamente.** Antes de imprimir el conjunto completo, imprime primero la **polea doble** (`pulley_72t_24t`) y la **polea del motor**, y prueba en ellas los rodamientos 608, el eje del motor y la correa para comprobar ajustes.

![Conjunto](img/assembly_iso.png)

## Archivos

| Archivo | Para qué sirve |
|---|---|
| `ffb_v1_params.scad` | **Medidas editables.** Toca solo este archivo. |
| `ffb_v1.scad` | Modelos. Ábrelo en OpenSCAD para ver el conjunto. |
| `export.sh` | Regenera todos los STL y las imágenes (`./export.sh`, requiere OpenSCAD). |
| `stl/` | STL listos para el laminador, con los parámetros por defecto. |
| `img/` | Vistas del conjunto y de las piezas. |

Para exportar una sola pieza:

```bash
openscad -o stl/pulley_motor.stl -D 'part="pulley_motor"' ffb_v1.scad
```

## 1. Mide antes de imprimir

Edita `ffb_v1_params.scad` con tus medidas reales (calibre):

| Parámetro | Por defecto | Qué medir |
|---|---|---|
| `motor_d` | 36 | Diámetro de la carcasa del motor (un 550 mide ≈ 36, un 775 ≈ 42) |
| `motor_len` | 60 | Longitud de la carcasa |
| `motor_shaft_d` | 3.17 | Diámetro del eje del motor (3,17 o 5) |
| `motor_shaft_len` | 12 | Lo que sobresale el eje del motor sin el piñón. Con menos de 22 mm la polea va **a presión y con epoxi** (sin prisionero); con 22 mm o más lleva buje y prisionero M3 |
| `mt6701_pcb` | 20 × 20 | Tamaño de la placa del encoder |
| `bts_holes`, `bts_pos` | 41 × 41 | Separación de los agujeros del BTS7960 |
| `buck_holes`, `buck_pos` | — | Agujeros del módulo buck |
| `fan_size`, `fan_hole` | 60 / 50 | Ventilador del motor que tengas |

Si las cambias, vuelve a exportar con `./export.sh`. Los STL de `stl/` solo valen para las medidas por defecto.

Valores calculados (salen en la consola de OpenSCAD):
- Alturas sobre la base: **eje del volante 145 mm**, eje intermedio 100,6 mm, motor 47,7 mm.
- **Corta el eje de 12 mm a 141,5 mm.**
- Tensado: el eje intermedio baja hasta 4 mm (etapa 2) y el motor se mueve ±5 mm (etapa 1), con ranuras en las placas.

## 2. Impresión

Material: **PETG** en todo (PLA+ vale para la caja, el aro y la base). Capa de 0,2 mm, salvo en las poleas.

| Pieza | Cant. | Orientación | Perímetros / relleno | Soportes |
|---|---|---|---|---|
| `pulley_motor` (16T) | 1 | Tal como sale | 100 %, **capa de 0,12 mm** | No |
| `pulley_72t_24t` | 1 | 72T sobre la cama | 5 / 60 %, **capa de 0,12 mm** | No |
| `pulley_80t` | 1 | Buje hacia arriba | 5 / 50 % gyroid, capa de 0,16 mm | No |
| `plate_front` | 1 | Tumbada, tal como sale | 5 / 40 % | No |
| `plate_rear` | 1 | Tumbada, tal como sale | 5 / 40 % | No |
| `base` | 1 | Plana | 4 / 30 % | No |
| `spacer` | 4 | De pie | 4 / 100 % | No |
| `washer` | 2 | Plana | — / 100 % | No |
| `washer_8` | 2 | Plana | — / 100 % | No |
| `shaft_collar` (si no compras los anillos) | 2 | Plana | 4 / 100 % | No |
| `motor_clamp` | 1 | Brida abajo | 5 / 50 % | No |
| `motor_fan_shroud` | 1 | Placa del ventilador abajo | 3 / 20 % | No |
| `magnet_cap` | 1 | Hueco del imán arriba | 4 / 100 % | No |
| `encoder_bracket` | 1 | Tal como sale | 4 / 40 % | No |
| `wheel_hub` | 1 | Disco abajo | 6 / 60 % | No |
| `wheel_center_plate` | 1 | Plana | 4 / 40 % | No |
| `wheel_rim_segment` | **4** | Tal como sale | 4 / 25 % | Mínimos o ninguno |
| `electronics_box` | 1 | Abierta hacia arriba | 3 / 20 % | No |
| `electronics_lid` | 1 | Cara exterior abajo | 3 / 20 % | No |

**Materiales de las poleas:** la del motor en **ABS o ASA** (PETG si el motor lleva ventilador), nunca en PLA, porque recibe el calor del eje del motor. La polea doble y la de 80T, en **PETG**. La 72T/24T se imprime sin soportes: el techo del segundo rodamiento es un cono de 45°.

**Polea del motor a presión:** lima un plano en "D" en el eje, prueba que entra apretada y pégala con epoxi. Con el pegamento, el eje debe llegar como mínimo a la mitad del dentado.

**Ajustes:**
- Si el rodamiento entra flojo, baja `brg_fit` a 0,05. Si entra muy duro, súbelo a 0,25.
- Si la correa entra justa en los dientes de la polea, sube `tooth_tol`.

## 3. Tornillería y piezas compradas (cambios respecto al pedido anterior)

El diseño usa **rodamientos 6001-2RS dentro de las placas impresas**, no los soportes KFL001. Los anillos de retención de 12 mm pueden ser impresos (`shaft_collar`).

| Pieza | Cant. |
|---|---|
| Rodamiento **6001-2RS** (12 × 28 × 8) | 2 |
| Eje de acero de 12 mm (cortar a 141,5 mm) | 1 |
| Anillo de retención de 12 mm (o `shaft_collar` impreso) | 2 |
| **Correa GT2 cerrada de 200 mm y 10 mm de ancho** | **2** |
| **Rodamiento 608** (8 × 22 × 7, de patinete) | **2** |
| **Tornillo M8 × 90 (DIN 931, con caña lisa)** + tuerca autoblocante + 2 arandelas anchas M8 (eje intermedio) | 1 |
| Tornillo **M5 × 80** + tuerca (unen las placas a través de los separadores) | 4 |
| Tornillos M5 × 20 + tuercas (6 para el buje, 8 para unir el aro a la placa central) | 14 |
| Tornillos M4 × 20 + tuercas (placas a la base, abrazaderas de poleas y del buje, motor) | unos 16 |
| Tornillos M6 (base a la mesa o al cockpit) | 4 |
| Insertos térmicos M3 (caja y soporte del encoder) | unos 10 |
| Tornillos M3 × 8 / M3 × 10 + prisioneros M3 | unos 20 |
| Varilla de Ø5 mm (o M5), 4 trozos de 30 mm + epoxi (unión de los cuartos del aro) | 4 |
| Imán diametral de 6 × 2,5 mm (suele venir con el MT6701) | 1 |
| Ventilador de 60 mm a 12 V (motor) y de 40 mm a 12 V (caja) | 1 + 1 |
| Seta de emergencia de 22 mm **1NO + 1NC** | 1 |
| Placa perforada para las resistencias y los conectores | 1 |

## 4. Montaje

1. **Rodamientos:** encaja un 6001-2RS en cada placa desde la cara exterior, presionando con un tornillo de banco. El reborde interior hace de tope.
2. **Estructura:** atornilla las dos placas a la base (M4) y únelas arriba con los 4 separadores y los M5 × 80. Comprueba que el eje gira sin esfuerzo al pasarlo por los dos rodamientos. Si roza, afloja los tornillos de la base y realinea.
3. **Polea doble:** mete los dos 608 desde la cara de la 72T. El primero se empuja hasta el fondo (pasa holgado hasta su tope) y el segundo queda a ras de la cara.
4. **Eje del volante y polea de 80T:** pasa el eje desde delante. La 80T va con la **pestaña plana hacia la placa delantera y el buje hacia atrás**. Delante de la placa delantera va el anillo (y su arandela); detrás de la trasera, la otra arandela con su anillo. Monta ya la **correa de la etapa 2** en la 80T. Todavía no aprietes la abrazadera.
5. **Eje intermedio:** pasa el M8 desde delante con su arandela ancha, una `washer_8`, la polea doble (la 24T hacia delante, metida en la correa de la etapa 2), la otra `washer_8` y sal por la placa trasera. Pon la arandela ancha y la tuerca autoblocante. La polea debe girar libre con un poco de juego axial.
6. **Alinea y aprieta la 80T:** desliza la 80T por el eje hasta que su dentado quede alineado con la 24T y aprieta los 2 M4.
7. **Tensa la etapa 2:** baja el M8 por las ranuras hasta que la correa quede tensa y aprieta la tuerca.
8. **Motor:** pon la polea de 16T en el eje (a presión y con epoxi, o con prisionero si tu eje es largo). Monta la **correa de la etapa 1** en la 72T, mete el motor por el agujero ovalado de la placa trasera y sujétalo con `motor_clamp` (abrazadera M4). Desliza el motor hacia delante o atrás hasta que la polea de 16T quede **alineada con la 72T** (compruébalo con una regla).
9. **Tensa la etapa 1:** baja el motor por las ranuras y aprieta los 4 M4. En las dos correas, con un dedo deben ceder unos 2-3 mm en el centro y no saltar de diente al frenar el aro a mano.
10. **Encoder:** pega el imán en `magnet_cap` con epoxi (cuidando que quede centrado) y fija la pieza en la punta trasera del eje con el prisionero M3. Atornilla `encoder_bracket` a la placa trasera (insertos M3) con la placa del MT6701 en su alojamiento. **Separación entre el imán y el chip: 1-2 mm**; ajústala con las ranuras.
11. **Ventilador del motor:** coloca `motor_fan_shroud` en la tapa trasera del motor con el ventilador de 60 mm soplando hacia dentro.
12. **Volante:** une los 4 `wheel_rim_segment` con las varillas de Ø5 mm y epoxi. Atornilla el aro a `wheel_center_plate` y esta a `wheel_hub` (6 × M5 sobre un diámetro de 70 mm, compatible con muchos volantes comerciales). Aprieta la abrazadera del buje en la parte delantera del eje.
13. **Electrónica:** antes de imprimir la caja, ajusta los agujeros del BTS7960 y del buck. Monta los módulos, la Black Pill en la placa perforada, los prensaestopas para el motor y los 12 V, y la seta en la tapa.

Después sigue el checklist de pruebas del README principal, **empezando sin la correa de la etapa 1**. Al girar el volante a mano con todo montado, debe moverse con suavidad. Un poco de resistencia es normal: con 15:1 se nota el rozamiento de las escobillas del motor, y lo compensa el efecto *Friction* de OpenFFBoard.

## Vistas

| | |
|---|---|
| ![Lateral](img/side_view.png) | ![Placa trasera](img/plate_rear.png) |
| ![Polea doble 72T/24T](img/pulley_72t_24t.png) | ![Polea 80T](img/pulley_80t.png) |
| ![Caja](img/electronics_box.png) | ![Polea del motor 16T](img/pulley_motor.png) |
