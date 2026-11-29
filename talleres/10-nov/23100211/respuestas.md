# Taller 6 · Unificación paso a paso

Nombre: Valeria Segovia Espinoza
Número de control: 23100211
Equipo: 4

## Paso 2 · Trazar a mano

| # | ¿Unifican? | Ligaduras, o la regla que lo impide |
|---|---|---|
| 1 | Sí | `Id = 'EMB-1'`, `P = 5000`, `T = general` |
| 2 | No | Mismo nombre (`cotizacion`), pero uno tiene 2 argumentos y el otro 3 (regla 3) |
| 3 | Sí | `X = a`, `R = [b, c]` |
| 4 | No | `[X, Y]` es una lista de exactamente dos elementos y `[a, b, c]` tiene tres |
| 5 | Sí | `Colombia = colombia`. `colombia` en minúscula es una constante, pero `Colombia` en mayúscula es una variable |
| 6 | No | `X` se liga a `a` en el primer argumento. En el segundo, `X` ya vale `a`, y `a` no unifica con `b` (regla 1) |
| 7 | Sí | Primero `X = Y`, luego `Y = a`, así que `X = a` y `Y = a` |
| 8 | Sí | `Id = 'EMB-2'`, `T = 950150`. El `_` unifica con `950150` y no guarda nada |
| 9 | No | `T = 1` en el primer argumento. Después `T` (que ya vale `1`) tendría que unificar con `2` y no puede |
| 10 | No | `[C \| R]` necesita al menos un elemento y `[]` no tiene ninguno |

Los comprobé en SWISH con `?- Término1 = Término2.` y salió lo mismo que a mano.

## Paso 3 · Los tres predicados

Las 9 pruebas de `pruebas.plt` pasan con `unificacion.pl`. Ninguno de los tres usa `=`, `==`, `->` ni `;`.

## Paso 4 · El trazo

`?- aplica_descuento(8000, descuento(8000, 5, mas_de)).`

Primera cláusula que intenta:
`aplica_descuento(Peso, descuento(Umbral, _, a_partir_de)) :- Peso >= Umbral.`

Qué pasa en su cabeza:
Prolog unifica la consulta con la cabeza. `Peso = 8000`, `Umbral = 8000` y `_` se une con `5`. En el tercer argumento de `descuento` tiene que unificar `a_partir_de` con `mas_de`, pero son dos constantes distintas y no unifican (regla 1). La unificación falla en la cabeza, así que el cuerpo (`Peso >= Umbral`) ni se llega a ejecutar y Prolog pasa a la siguiente cláusula. Las ligaduras que alcanzó a hacer se deshacen.

Segunda cláusula:
`aplica_descuento(Peso, descuento(Umbral, _, mas_de)) :- Peso > Umbral.`

Qué pasa en su cabeza y en su cuerpo:
En la cabeza todo unifica: `Peso = 8000`, `Umbral = 8000`, `_ = 5` y `mas_de = mas_de`. Entonces Prolog entra al cuerpo y evalúa `8000 > 8000`, que es falso, porque con el criterio "más de" el umbral exacto no cuenta. El cuerpo falla y no quedan más cláusulas.

Respuesta final de Prolog: `false.`
