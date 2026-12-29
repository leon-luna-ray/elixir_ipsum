defmodule ElixirIpsumWeb.InvalidParams do
  @moduledoc "Answers a request that has wrong parameters."

  @behaviour Plug

  import Plug.Conn
  import Phoenix.Controller, only: [json: 2]

  alias ElixirIpsumWeb.ApiSpec

  @impl true
  def init(errors), do: errors

  @impl true
  def call(conn, errors) do
    send_errors(
      conn,
      for error <- errors do
        %{field: Enum.join(error.path, "."), message: message(error)}
      end
    )
  end

  defp message(%{reason: :invalid_enum, path: [name | _]}) do
    parameter = Enum.find(ApiSpec.lorem_parameters(), &(to_string(&1.name) == to_string(name)))
    "must be one of: #{Enum.join(parameter.schema.enum, ", ")}"
  end

  defp message(error), do: OpenApiSpex.Cast.Error.message(error)

  def send_errors(conn, errors) do
    conn
    |> put_status(:unprocessable_entity)
    |> json(%{errors: errors})
    |> halt()
  end
end
