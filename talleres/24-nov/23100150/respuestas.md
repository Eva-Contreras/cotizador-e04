# Taller 8 · Actualizacion perdida

Numero de control: 23100150
Equipo: E04

## 1 · Intercalado que pierde una actualizacion

En la implementacion inicial, `incrementar/2` lee el total de ETS, calcula `actual + 1` y despues escribe. Como la tabla es publica, dos procesos pueden intercalar esos pasos:

```
Proceso A: lee 0                  escribe 1
Proceso B:        lee 0           escribe 1
Total final: 1 (se esperaban 2)
```

La segunda escritura reemplaza el mismo valor que escribio el primer proceso; por eso uno de los incrementos se pierde.

## 2 · Prueba controlada

En `motor/test/carrera_test.exs`, la prueba lanza dos tareas y usa el callback de `incrementar/2` para enviar un aviso a la prueba y esperar el mensaje de liberacion. La prueba espera ambos avisos antes de liberar las tareas, y luego espera a que ambas terminen antes de comprobar que el total sea 2. Cada espera tiene un limite; no se usa `Process.sleep/1`.

Con el contador inicial, el callback se ejecuta despues de la lectura. Por tanto, cuando llegan los dos avisos, ambos procesos ya leyeron 0 y la prueba reproduce de forma determinista el resultado incorrecto: 1 en vez de 2.

Commit de la prueba, anterior a la correccion: [89768e0](https://github.com/Eva-Contreras/cotizador-e04/commit/89768e080e4878affed80636e1b7899893bc01bd).

## 3 · Correccion

El contador corregido tiene un proceso dueño que conserva el total. Cada incremento se envia como mensaje; ese proceso atiende un mensaje a la vez, aumenta su propio total y confirma la operacion. `total/1` tambien solicita el valor por mensaje. Se conserva la interfaz publica de `nuevo/0`, `total/1` e `incrementar/2`.

El callback se ejecuta en el proceso que llama, antes de enviar el incremento, para que nunca bloquee al proceso dueño. Por eso, con la version corregida, la barrera de la prueba ya no significa que ambos leyeron el mismo total: permite liberar a ambos llamadores antes de que encolen sus incrementos. La serializacion del proceso dueño asegura que los dos se contabilicen.

## 4 · Verificacion

Desde `motor/`, `mix test` termina con 19 pruebas pasadas. El historial conserva el orden requerido: commit de la prueba, commit de la correccion y commit de esta explicacion.
