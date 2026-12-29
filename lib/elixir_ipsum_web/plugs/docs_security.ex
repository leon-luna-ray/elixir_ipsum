defmodule ElixirIpsumWeb.Plugs.DocsSecurity do
  @moduledoc """
  Security headers for Swagger UI, which loads its files from a CDN and runs one inline
  script. The nonce is a one-time password that allows only that script.
  """

  @behaviour Plug

  import Plug.Conn

  @cdn "https://cdnjs.cloudflare.com"

  @impl true
  def init(opts), do: opts

  @impl true
  def call(conn, _opts) do
    nonce = Base.encode64(:crypto.strong_rand_bytes(16))

    policy =
      Enum.join(
        [
          "default-src 'none'",
          "script-src 'nonce-#{nonce}' #{@cdn}",
          "style-src 'unsafe-inline' #{@cdn}",
          "img-src 'self' data: #{@cdn}",
          "connect-src 'self'",
          "base-uri 'none'",
          "form-action 'self'",
          "frame-ancestors 'none'"
        ],
        "; "
      )

    conn
    |> assign(:csp_nonce, nonce)
    |> merge_resp_headers([
      {"content-security-policy", policy},
      {"x-content-type-options", "nosniff"},
      {"x-robots-tag", "noindex"}
    ])
  end
end
