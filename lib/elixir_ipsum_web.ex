defmodule ElixirIpsumWeb do
  @moduledoc """
  Shared setup for the web modules. `use ElixirIpsumWeb, :controller` runs `controller/0`
  below inside the module that calls it.
  """

  def static_paths,
    do: ~w(css js fonts icons images favicon.ico favicon.svg manifest.json robots.txt sitemap.xml)

  def router do
    quote do
      use Phoenix.Router, helpers: false

      import Plug.Conn
      import Phoenix.Controller
    end
  end

  def controller do
    quote do
      use Phoenix.Controller, formats: [:html, :json]

      import Plug.Conn

      unquote(verified_routes())
    end
  end

  def html do
    quote do
      use Phoenix.Component

      unquote(verified_routes())
    end
  end

  def verified_routes do
    quote do
      use Phoenix.VerifiedRoutes,
        endpoint: ElixirIpsumWeb.Endpoint,
        router: ElixirIpsumWeb.Router,
        statics: ElixirIpsumWeb.static_paths()
    end
  end

  defmacro __using__(which) when is_atom(which) do
    apply(__MODULE__, which, [])
  end
end
