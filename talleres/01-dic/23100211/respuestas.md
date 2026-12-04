# Taller 9 · Elegir el modelo correcto

Nombre: Valeria Segovia Espinoza
Número de control: 23100211
Equipo: 4

## Escenario 1 · Agregar un recargo (por ejemplo, el tipo `perecedera`)

**Enfoque que elijo: reglas declarativas (Prolog).**

**Por qué.** En Prolog el recargo es un dato. Para agregar `perecedera` basta una línea en `reglas/variante.pl`:

```prolog
recargo(perecedera, 10, 5000).
```

`cotizador.pl` no se toca. El programa solo consulta `recargo(Tipo, Porcentaje, Fija)`, y el rechazo `tipo_desconocido` también sale de ahí (`\+ recargo(Tipo, _, _)`), así que al agregar el hecho el tipo pasa a ser válido y se cotiza con su recargo.

Con funciones puras sería más trabajo. En `motor/lib/cotizador.ex` la lista de tipos está escrita dentro del programa (`@tipos [:general, :refrigerada, :peligrosa, :sobredimensionada]`, línea 2), así que además de agregar el recargo en el mapa de reglas hay que **editar el código**.

**Limitación.** Las reglas como datos solo cubren lo que el programa ya sabe consultar. Si `perecedera` exigiera un documento, como la peligrosa con su número UN, ya no basta un hecho: hay que escribir una cláusula nueva de `rechazo/2`, y su posición importa porque el orden de las cláusulas es el orden de los motivos. Es decir, se vuelve a tocar el programa.

## Escenario 2 · Procesar mil embarques conservando el orden de los rechazos

**Enfoque que elijo: procesos concurrentes (Elixir), un proceso por embarque.**

**Por qué.** Cotizar un embarque es una función pura (`Cotizador.cotizar/2` solo recibe datos y regresa un resultado), así que no comparte estado con los demás y se puede repartir sin candados. Eso es lo que hace mi `Cotizador.Lote.resumen/2` en `motor/lib/cotizador/lote.ex`:

```elixir
embarques
|> Task.async_stream(
  fn embarque -> {embarque, Cotizador.cotizar(embarque, reglas)} end,
  timeout: @timeout
)
|> Enum.map(fn {:ok, resultado} -> resultado end)
|> armar_resumen()
```

Cada embarque se cotiza en su propio proceso y el resumen se arma después, en el proceso que recibe. El orden de los rechazos se conserva porque `Task.async_stream` entrega los resultados en el orden de la lista, aunque los procesos terminen en otro orden.

**Limitación.** Un proceso tiene un costo de crearlo y de mandar mensajes. Cotizar un embarque es una cuenta muy corta, así que para mil embarques la versión concurrente puede incluso salir **más lenta** que `Cotizador.resumen/2`, que recorre la lista con `Enum.map` y conserva el orden sin ningún esfuerzo extra. Además, si una tarea falla, falla el lote completo. Lo correcto es medirlo (con `comparar.exs`) antes de asumir que concurrente es mejor.