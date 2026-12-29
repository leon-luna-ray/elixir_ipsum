import Config

config :elixir_ipsum, ElixirIpsumWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: ElixirIpsumWeb.ErrorHTML, json: ElixirIpsumWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: ElixirIpsum.PubSub

config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

config :phoenix, :json_library, Jason

import_config "#{config_env()}.exs"
