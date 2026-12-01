defmodule Cotizador.CarreraTest do
  use ExUnit.Case, async: true

  alias Cotizador.Contador

  # Tiempo máximo de espera de cada paso. Nada depende de Process.sleep/1.
  @limite 1_000

  test "dos incrementos que leen el mismo valor no pierden ninguno" do
    contador = Contador.nuevo()
    prueba = self()

    # Dos procesos incrementan. En el callback, cada uno avisa que ya leyó
    # y se queda esperando a que la prueba lo libere.
    tareas =
      for _ <- 1..2 do
        Task.async(fn ->
          Contador.incrementar(contador, fn ->
            send(prueba, {:leyo, self()})

            receive do
              :seguir -> :ok
            after
              @limite -> exit(:nadie_me_libero)
            end
          end)
        end)
      end

    # La prueba espera los dos avisos, así que sabe que ambos ya leyeron.
    pids =
      for _ <- 1..2 do
        receive do
          {:leyo, pid} -> pid
        after
          @limite -> flunk("un proceso no avisó que leyó")
        end
      end

    # Libera a los dos y espera a que terminen antes de comprobar el total.
    Enum.each(pids, &send(&1, :seguir))
    Enum.each(tareas, &Task.await(&1, @limite))

    assert Contador.total(contador) == 2
  end
end
