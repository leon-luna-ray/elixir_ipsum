defmodule ElixirIpsumWeb.ApiSpec do
  @moduledoc """
  The OpenAPI description of the API. Swagger UI reads it at `/docs`, and the home page
  builds its parameter table from it.
  """

  @behaviour OpenApiSpex.OpenApi

  alias OpenApiSpex.{Info, OpenApi, Paths, Server}

  @impl true
  def spec do
    OpenApiSpex.resolve_schema_modules(%OpenApi{
      info: %Info{
        title: "Elixir Ipsum",
        version: to_string(Application.spec(:elixir_ipsum, :vsn)),
        description: "Lorem ipsum, made to order. No key needed. [Back to the home page](/)"
      },
      servers: [%Server{url: "/"}],
      paths: Paths.from_router(ElixirIpsumWeb.Router)
    })
  end

  @doc "The parameters of `/api/v1/lorem`, as described in its controller."
  def lorem_parameters, do: spec().paths["/api/v1/lorem"].get.parameters
end
