defmodule Cotizador.Contador do
  @moduledoc """
  Contador concurrente. Un solo proceso posee el total y recibe los
  incrementos como mensajes, así que se atienden de uno en uno.
  """

  @espera 1_000

  def nuevo, do: spawn_link(fn -> ciclo(0) end)

  def total(contador) do
    ref = make_ref()
    send(contador, {:total, self(), ref})

    receive do
      {^ref, total} -> total
    after
      @espera -> exit(:contador_sin_respuesta)
    end
  end

  # La firma pública no cambia. El callback corre aquí, en el proceso que
  # llama, ANTES de mandar el mensaje: así nunca bloquea al dueño del total.
  def incrementar(contador, despues_de_leer \\ fn -> :ok end) do
    despues_de_leer.()
    ref = make_ref()
    send(contador, {:incrementar, self(), ref})

    receive do
      {^ref, :ok} -> :ok
    after
      @espera -> exit(:contador_sin_respuesta)
    end
  end

  # Caso recursivo: atiende un mensaje y se llama con el total nuevo.
  # Es el único lugar donde existe el total, y solo este proceso lo modifica.
  defp ciclo(total) do
    receive do
      {:incrementar, de, ref} ->
        send(de, {ref, :ok})
        ciclo(total + 1)

      {:total, de, ref} ->
        send(de, {ref, total})
        ciclo(total)
    end
  end
end
