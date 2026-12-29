defmodule ElixirIpsumWeb.FallbackController do
  use ElixirIpsumWeb, :controller
  use OpenApiSpex.ControllerSpecs

  operation :not_found, false

  def not_found(conn, _params) do
    conn
    |> put_status(:not_found)
    |> json(%{errors: [%{message: "Not Found"}]})
  end
end
