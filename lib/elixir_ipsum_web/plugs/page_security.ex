defmodule ElixirIpsumWeb.Plugs.PageSecurity do
  @moduledoc "Security headers for the home page, which only loads its own files."

  @behaviour Plug

  import Plug.Conn

  # Live reload adds a frame to the page in development.
  @frames if Application.compile_env(:elixir_ipsum, :live_reload), do: "'self'", else: "'none'"

  @policy Enum.join(
            [
              "default-src 'none'",
              "script-src 'self'",
              "style-src 'self'",
              "font-src 'self'",
              "img-src 'self'",
              "connect-src 'self'",
              "manifest-src 'self'",
              "frame-src #{@frames}",
              "base-uri 'none'",
              "form-action 'self'",
              "frame-ancestors 'none'"
            ],
            "; "
          )

  @impl true
  def init(opts), do: opts

  @impl true
  def call(conn, _opts) do
    merge_resp_headers(conn, [
      {"content-security-policy", @policy},
      {"x-content-type-options", "nosniff"},
      {"referrer-policy", "strict-origin-when-cross-origin"}
    ])
  end
end
