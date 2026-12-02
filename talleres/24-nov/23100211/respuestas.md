# Taller 8 · Actualización perdida

Nombre: Valeria Segovia Espinoza
Número de control: 23100211
Equipo: 4

## 1 · Qué pasa si dos procesos leen el mismo valor antes de que cualquiera escriba

`incrementar/2` hace tres pasos separados: **lee** el total, **calcula** `actual + 1` y **escribe**. Nada impide que otro proceso se meta entre la lectura y la escritura.

```
tiempo →

Proceso A:  lee total (0) ───────────────► escribe 0 + 1 = 1
Proceso B:        lee total (0) ───────────────► escribe 0 + 1 = 1

Total al final: 1      (debían ser 2: se perdió una actualización)
```

A y B leyeron `0` antes de que cualquiera escribiera. Cada uno calculó `0 + 1` con un valor que ya estaba viejo, y el segundo en escribir pisó el resultado del primero.

## 2 · La prueba que falla

El archivo es `motor/test/carrera_test.exs`. Lanza dos procesos con `Task.async`. Cada uno llama `Contador.incrementar(contador, callback)`, y el callback hace dos cosas: manda `{:leyo, self()}` a la prueba y se queda esperando el mensaje `:seguir`.

La prueba espera los dos avisos con `receive ... after`, o sea que sabe con certeza que **los dos ya leyeron** el mismo valor. Hasta entonces nadie ha escrito. Luego manda `:seguir` a los dos, espera a que terminen con `Task.await/2` y comprueba que el total sea 2.

No usa `Process.sleep/1`: el orden lo fuerzan los mensajes, así que la carrera se reproduce **siempre**, no "a veces". Cada espera tiene límite de tiempo (1 segundo) para que la prueba falle en vez de colgarse.

Con el contador original la prueba falla:

```
Assertion with == failed
left:  1
right: 2
```

Enlace al commit de la prueba (antes de la corrección): https://github.com/Eva-Contreras/cotizador-e04/commit/89768e080e4878affed80636e1b7899893bc01bd

## 3 · La corrección

El problema era que el total vivía en una tabla ETS pública que cualquiera podía leer y escribir. La corrección es que **un solo proceso posea el total** y los demás le manden mensajes. Ese proceso atiende un mensaje a la vez, así que "leer + sumar + escribir" ya no se puede intercalar con otro incremento.

- `nuevo/0` lanza el proceso dueño, que corre un ciclo recursivo con el total como argumento.
- `incrementar/2` manda `{:incrementar, self(), ref}` y espera la confirmación. El dueño suma 1 y se llama a sí mismo con el total nuevo.
- `total/1` pide el total con otro mensaje.
- Se conserva la firma pública (`nuevo/0`, `total/1`, `incrementar/2` con su callback), por eso **la misma prueba** corre sin cambios.

El callback se ejecuta en el proceso que llama, **antes** de mandar el mensaje, y no dentro del proceso dueño. Si estuviera dentro, el dueño se quedaría esperando el `:seguir` de la prueba mientras el otro proceso tampoco puede avisar, y la prueba se trabaría. Fuera de la operación serializada, el dueño nunca espera a nadie.

Con la corrección, la misma prueba pasa, y las 19 pruebas del motor pasan con `mix test`.

## 4 · Qué aprendí

La carrera no es un error de la suma, es de la **forma** del estado: un valor compartido que varios leen y escriben. Con mensajes, el estado deja de compartirse y la serialización sale de la estructura del programa, sin candados.