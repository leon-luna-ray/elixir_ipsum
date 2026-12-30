defmodule ElixirIpsum.Application do
  @moduledoc """
  Starts the app. The supervisor restarts any child that crashes.
  """

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      {Phoenix.PubSub, name: ElixirIpsum.PubSub},
      ElixirIpsum.RateLimiter,
      ElixirIpsumWeb.Endpoint
    ]

    Supervisor.start_link(children, strategy: :one_for_one, name: ElixirIpsum.Supervisor)
  end

  @impl true
  def config_change(changed, _new, removed) do
    ElixirIpsumWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
