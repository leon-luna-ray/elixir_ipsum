defmodule ElixirIpsumWeb.Plugs.Cors do
  @moduledoc """
  Lets any website call the API from the browser. That is safe here: the API is public,
  read-only and has no accounts.
  """

  @behaviour Plug

  import Plug.Conn

  # Browsers hide these from other websites unless they are listed
  @exposed_headers "retry-after, x-ratelimit-limit, x-ratelimit-remaining"

  @impl true
  def init(opts), do: opts

  @impl true
  def call(conn, _opts) do
    conn
    |> put_resp_header("access-control-allow-origin", "*")
    |> put_resp_header("access-control-expose-headers", @exposed_headers)
    |> put_resp_header("cache-control", "no-store")
    |> put_resp_header("x-content-type-options", "nosniff")
    |> answer_preflight()
  end

  # Browsers send an OPTIONS request first when a call uses custom headers.
  defp answer_preflight(%{method: "OPTIONS"} = conn) do
    conn
    |> put_resp_header("access-control-allow-methods", "GET, HEAD, OPTIONS")
    |> put_resp_header("access-control-allow-headers", "*")
    |> send_resp(:no_content, "")
    |> halt()
  end

  defp answer_preflight(conn), do: conn
end
