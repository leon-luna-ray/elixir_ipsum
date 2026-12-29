defmodule ElixirIpsumWeb.ConnCase do
  @moduledoc "Setup for tests that send requests to the app."

  use ExUnit.CaseTemplate

  using do
    quote do
      @endpoint ElixirIpsumWeb.Endpoint

      use ElixirIpsumWeb, :verified_routes

      import Plug.Conn
      import Phoenix.ConnTest
    end
  end

  setup do
    {:ok, conn: Phoenix.ConnTest.build_conn()}
  end
end
