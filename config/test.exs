import Config

config :elixir_ipsum, ElixirIpsumWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  server: false

config :elixir_ipsum, trusted_clients: [{"test_app", "test-key"}]

config :logger, level: :warning

config :phoenix, :plug_init_mode, :runtime
