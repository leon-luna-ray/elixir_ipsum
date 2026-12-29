defmodule ElixirIpsumWeb.Endpoint do
  @moduledoc """
  Every request passes through these plugs, top to bottom, and ends at the router.
  """

  use Phoenix.Endpoint, otp_app: :elixir_ipsum

  plug Plug.Static,
    at: "/",
    from: :elixir_ipsum,
    gzip: not code_reloading?,
    only: ElixirIpsumWeb.static_paths(),
    # Release builds add a fingerprint to file names: favicon-1a2b3c.svg
    only_matching: ~w(favicon manifest)

  if code_reloading? do
    socket "/phoenix/live_reload/socket", Phoenix.LiveReloader.Socket
    plug Phoenix.LiveReloader
    plug Phoenix.CodeReloader
  end

  plug Plug.RequestId
  plug Plug.Telemetry, event_prefix: [:phoenix, :endpoint], log: {__MODULE__, :log_level, []}
  plug Plug.Head
  plug ElixirIpsumWeb.Router

  @doc "Health checks run every few seconds, so they stay out of the logs."
  def log_level(%{request_path: "/health"}), do: false
  def log_level(_conn), do: :info
end
