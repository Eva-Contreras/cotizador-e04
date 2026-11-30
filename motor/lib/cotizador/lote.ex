defmodule Cotizador.Lote do
  @moduledoc """
  Cotiza un lote de embarques con un proceso por embarque.

  Devuelve exactamente lo mismo que `Cotizador.resumen/2`. Los procesos no
  comparten estado: cada uno cotiza su embarque y regresa el resultado, y el
  resumen se arma aquí, en el proceso que recibe.
  """

  @timeout 5_000

  def resumen(embarques, reglas) do
    embarques
    # Un proceso por embarque. Task.async_stream entrega los resultados en el
    # orden de la lista, aunque los procesos terminen en otro orden. Si una
    # tarea falla o pasa de @timeout, el lote entero falla: un resumen con
    # embarques faltantes sería peor que ningún resumen.
    |> Task.async_stream(
      fn embarque -> {embarque, Cotizador.cotizar(embarque, reglas)} end,
      timeout: @timeout
    )
    |> Enum.map(fn {:ok, resultado} -> resultado end)
    |> armar_resumen()
  end

  defp armar_resumen(resultados) do
    inicial = %{
      cotizados: 0,
      rechazados: [],
      total: 0,
      por_puente: %{comercio_mundial: 0, colombia: 0}
    }

    resumen = Enum.reduce(resultados, inicial, &agregar/2)

    # Los rechazados se fueron agregando al frente: se invierten una vez al final.
    %{resumen | rechazados: Enum.reverse(resumen.rechazados)}
  end

  defp agregar({embarque, {:ok, cotizacion}}, acumulado) do
    %{
      acumulado
      | cotizados: acumulado.cotizados + 1,
        total: acumulado.total + cotizacion.total,
        por_puente: Map.update!(acumulado.por_puente, embarque.puente, &(&1 + cotizacion.total))
    }
  end

  defp agregar({embarque, {:error, motivo}}, acumulado) do
    %{acumulado | rechazados: [{embarque.id, motivo} | acumulado.rechazados]}
  end
end
