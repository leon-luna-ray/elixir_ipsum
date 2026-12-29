import Config

# Runs when the app starts, not when it is compiled, so it can read environment variables.

if System.get_env("PHX_SERVER") do
  config :elixir_ipsum, ElixirIpsumWeb.Endpoint, server: true
end

if config_env() != :test do
  config :elixir_ipsum, ElixirIpsumWeb.Endpoint,
    http: [port: String.to_integer(System.get_env("PORT", "4000"))]
end

if config_env() == :dev do
  config :elixir_ipsum, ElixirIpsumWeb.Endpoint,
    live_reload: [
      patterns: [
        ~r"priv/static/.*\.(js|css|png|svg)$"E,
        ~r"lib/elixir_ipsum_web/.*\.(ex|heex)$"E
      ]
    ]
end

if config_env() == :prod do
  config :elixir_ipsum, ElixirIpsumWeb.Endpoint,
    url: [host: System.get_env("PHX_HOST", "localhost"), port: 443, scheme: "https"],
    # All IPv6 and IPv4 interfaces
    http: [ip: {0, 0, 0, 0, 0, 0, 0, 0}]
end
