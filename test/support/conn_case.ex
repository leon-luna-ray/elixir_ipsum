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
    # Each test gets its own address, so that tests don't use up each other's rate limit
    ip = "test-#{System.unique_integer([:positive])}"
    conn = Plug.Conn.put_req_header(Phoenix.ConnTest.build_conn(), "fly-client-ip", ip)
    {:ok, conn: conn}
  end
end
