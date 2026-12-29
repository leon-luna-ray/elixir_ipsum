defmodule ElixirIpsumWeb.HealthController do
  use ElixirIpsumWeb, :controller
  use OpenApiSpex.ControllerSpecs

  tags ["Status"]

  operation :show,
    summary: "Check that the API is awake",
    responses: [ok: {"It is", "application/json", ElixirIpsumWeb.Schemas.Health}]

  def show(conn, _params), do: json(conn, %{status: "ok"})
end
