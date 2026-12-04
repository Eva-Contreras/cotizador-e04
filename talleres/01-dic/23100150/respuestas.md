# Taller 9 · Elegir el modelo correcto

Número de control: 23100150
Equipo: E04

## Escenario 1 · Agregar un recargo

**Elijo las reglas declarativas en Prolog.** Si el nuevo tipo sigue la misma fórmula de porcentaje y cuota fija que los demás, puedo declararlo con un hecho en `reglas/variante.pl`. Por ejemplo, este hecho hipotético agrega un tipo con 10 % y 5000 centavos de cuota fija:

```prolog
recargo(perecedera, 10, 5000).
```

En `reglas/cotizador.pl`, `calcular/2` consulta `recargo/3` para obtener esos valores. Además, el rechazo por tipo desconocido comprueba si existe ese hecho. Así, para este caso no tendría que cambiar el cálculo.

Con funciones puras también podría pasar los valores en el mapa de reglas, pero el motor actual mantiene los tipos permitidos en `@tipos`, por lo que habría que modificarlo. Los procesos concurrentes no son necesarios para expresar un solo recargo: ayudan a repartir cotizaciones, no a definir la regla.

**Limitación:** agregar el hecho no basta si el nuevo tipo necesita una validación especial, como exigir un documento. Tendría que agregar una cláusula de rechazo y cuidar su posición respecto a los demás motivos.

## Escenario 2 · Procesar mil embarques en orden

**Elijo procesos concurrentes en Elixir.** Cada embarque se puede cotizar de forma independiente y el proceso receptor reúne los resultados. En `motor/lib/cotizador/lote.ex`, `Task.async_stream` devuelve los resultados en el orden de entrada aunque las tareas terminen en otro orden. Después, `armar_resumen/1` agrega los rechazos al frente y los invierte para conservar ese orden.

El motor secuencial con funciones puras también puede producir el mismo resumen: usa `Enum.map`, `Enum.reduce` y una inversión final de los rechazos. Las reglas Prolog expresan las condiciones de la cotización, pero el resumen recursivo actual procesa la lista sin repartir los embarques entre procesos.

**Limitación:** crear tareas y enviar mensajes tiene un costo, así que concurrencia no garantiza que el lote sea más rápido. Además, el lote actual falla completo si una tarea falla o supera el tiempo de espera. Conviene medir ambos enfoques antes de decidir por rendimiento.
