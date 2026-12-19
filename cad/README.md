# CAD V1: piezas imprimibles (OpenSCAD)

Diseño paramétrico de toda la mecánica de la V1 para el motor Johnson, la correa GT2 20T/80T (4:1) y el encoder MT6701 en el eje del volante.

> **Diseñado pero sin probar físicamente.** Antes de imprimir el conjunto completo, imprime primero la **polea de 20T** y un **trozo de placa con el alojamiento del rodamiento** para comprobar ajustes.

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
openscad -o stl/pulley_20t.stl -D 'part="pulley_20t"' ffb_v1.scad
```

## 1. Mide antes de imprimir

Edita `ffb_v1_params.scad` con tus medidas reales (calibre):

| Parámetro | Por defecto | Qué medir |
|---|---|---|
| `motor_d` | 36 | Diámetro de la carcasa del motor (un 550 mide ≈ 36, un 775 ≈ 42) |
| `motor_len` | 60 | Longitud de la carcasa |
| `motor_shaft_d` | 3.17 | Diámetro del eje del motor (3,17 o 5) |
| `mt6701_pcb` | 20 × 20 | Tamaño de la placa del encoder |
| `bts_holes`, `bts_pos` | 41 × 41 | Separación de los agujeros del BTS7960 |
| `buck_holes`, `buck_pos` | — | Agujeros del módulo buck |
| `fan_size`, `fan_hole` | 60 / 50 | Ventilador del motor que tengas |

Si las cambias, vuelve a exportar con `./export.sh`. Los STL de `stl/` solo valen para las medidas por defecto.

Valores calculados (salen en la consola de OpenSCAD):
- **Distancia entre ejes: 87,9 mm** (correa de 280 mm, 20T/80T). Con 16T: 89,7 mm.
- **Corta el eje de 12 mm a 141,5 mm.**
- Recorrido de tensado del motor: ±5 mm con las ranuras.

## 2. Impresión

Material: **PETG** en todo (PLA+ vale para la caja, el aro y la base). Capa de 0,2 mm, salvo en las poleas.

| Pieza | Cant. | Orientación | Perímetros / relleno | Soportes |
|---|---|---|---|---|
| `pulley_20t` (o `pulley_16t`) | 1 | Buje hacia arriba | 5 / 100 %, **capa de 0,12 mm** | No |
| `pulley_80t` | 1 | Buje hacia arriba | 5 / 50 % gyroid, capa de 0,16 mm | No |
| `plate_front` | 1 | Tumbada, tal como sale | 5 / 40 % | No |
| `plate_rear` | 1 | Tumbada, tal como sale | 5 / 40 % | No |
| `base` | 1 | Plana | 4 / 30 % | No |
| `spacer` | 4 | De pie | 4 / 100 % | No |
| `washer` | 2 | Plana | — / 100 % | No |
| `motor_clamp` | 1 | Brida abajo | 5 / 50 % | No |
| `motor_fan_shroud` | 1 | Placa del ventilador abajo | 3 / 20 % | No |
| `magnet_cap` | 1 | Hueco del imán arriba | 4 / 100 % | No |
| `encoder_bracket` | 1 | Tal como sale | 4 / 40 % | No |
| `wheel_hub` | 1 | Disco abajo | 6 / 60 % | No |
| `wheel_center_plate` | 1 | Plana | 4 / 40 % | No |
| `wheel_rim_segment` | **4** | Tal como sale | 4 / 25 % | Mínimos o ninguno |
| `electronics_box` | 1 | Abierta hacia arriba | 3 / 20 % | No |
| `electronics_lid` | 1 | Cara exterior abajo | 3 / 20 % | No |

**Sobre la polea del motor:** se puede imprimir, pero una **polea GT2 de aluminio de 20T para correa de 10 mm** (unos 2 €) dura mucho más. La impresa sirve para empezar. Si se ablanda con el calor del motor, cámbiala por la de aluminio.

**Ajustes:**
- Si el rodamiento entra flojo, baja `brg_fit` a 0,05. Si entra muy duro, súbelo a 0,25.
- Si la correa entra justa en los dientes de la polea, sube `tooth_tol`.

## 3. Tornillería y piezas compradas (cambios respecto al pedido anterior)

El diseño usa **rodamientos 6001-2RS dentro de las placas impresas**, no los soportes KFL001. Si ya los compraste, también sirven atornillados por fuera, pero las placas no tienen sus agujeros.

| Pieza | Cant. |
|---|---|
| Rodamiento **6001-2RS** (12 × 28 × 8) | 2 |
| Eje de acero de 12 mm (cortar a 141,5 mm) | 1 |
| Anillo de retención de 12 mm | 2 |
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
3. **Eje y polea de 80T:** pasa el eje desde delante. Dentro del hueco, por orden: arandela, polea de 80T (con la abrazadera M4 apretada) y anillo de retención. Detrás de la placa trasera va la otra arandela con su anillo. El eje no debe tener juego axial.
4. **Motor:** pon la polea de 20T en el eje (con la parte plana en "D" bajo el prisionero). Mete el motor por el agujero ovalado de la placa trasera y sujétalo con `motor_clamp` (abrazadera M4). Desliza el motor hacia delante o atrás hasta que la polea quede **alineada con la de 80T**: compruébalo con una regla.
5. **Correa:** monta la correa de 280 mm, baja el motor por las ranuras hasta tensarla y aprieta los 4 M4. Tensión: con un dedo, la correa debe ceder unos 3-4 mm en el centro y no saltar de diente al frenar el aro a mano.
6. **Encoder:** pega el imán en `magnet_cap` con epoxi (cuidando que quede centrado) y fija la pieza en la punta trasera del eje con el prisionero M3. Atornilla `encoder_bracket` a la placa trasera (insertos M3) con la placa del MT6701 en su alojamiento. **Separación entre el imán y el chip: 1-2 mm**; ajústala con las ranuras.
7. **Ventilador del motor:** coloca `motor_fan_shroud` en la tapa trasera del motor con el ventilador de 60 mm soplando hacia dentro.
8. **Volante:** une los 4 `wheel_rim_segment` con las varillas de Ø5 mm y epoxi. Atornilla el aro a `wheel_center_plate` y esta a `wheel_hub` (6 × M5 sobre un diámetro de 70 mm, compatible con muchos volantes comerciales). Aprieta la abrazadera del buje en la parte delantera del eje.
9. **Electrónica:** antes de imprimir la caja, ajusta los agujeros del BTS7960 y del buck. Monta los módulos, la Black Pill en la placa perforada, los prensaestopas para el motor y los 12 V, y la seta en la tapa.

Después sigue el checklist de pruebas del README principal, **empezando sin correa**.

## Vistas

| | |
|---|---|
| ![Lateral](img/side_view.png) | ![Placa trasera](img/plate_rear.png) |
| ![Polea 20T](img/pulley_20t.png) | ![Polea 80T](img/pulley_80t.png) |
| ![Caja](img/electronics_box.png) | ![Polea 16T](img/pulley_16t.png) |
