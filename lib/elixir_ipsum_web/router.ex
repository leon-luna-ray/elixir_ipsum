defmodule ElixirIpsumWeb.Router do
  use ElixirIpsumWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_query_params
    plug :put_root_layout, html: {ElixirIpsumWeb.Layouts, :root}
    plug ElixirIpsumWeb.Plugs.PageSecurity
  end

  pipeline :docs do
    plug ElixirIpsumWeb.Plugs.DocsSecurity
  end

  pipeline :api do
    plug ElixirIpsumWeb.Plugs.Cors
    plug :fetch_query_params
    plug OpenApiSpex.Plug.PutApiSpec, module: ElixirIpsumWeb.ApiSpec
  end

  pipeline :rate_limited do
    plug ElixirIpsumWeb.Plugs.RateLimit
  end

  scope "/", ElixirIpsumWeb do
    pipe_through :browser

    get "/", PageController, :home
  end

  scope "/docs" do
    pipe_through :docs

    get "/", OpenApiSpex.Plug.SwaggerUI,
      path: "/api/openapi",
      csp_nonce_assign_key: :csp_nonce
  end

  scope "/health", ElixirIpsumWeb do
    pipe_through :api

    get "/", HealthController, :show, log: false
  end

  scope "/api" do
    pipe_through [:api, :rate_limited]

    get "/openapi", OpenApiSpex.Plug.RenderSpec, []
    get "/v1/lorem", ElixirIpsumWeb.LoremController, :show
    match :*, "/*path", ElixirIpsumWeb.FallbackController, :not_found
  end
end
