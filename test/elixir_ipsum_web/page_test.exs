defmodule ElixirIpsumWeb.PageTest do
  use ElixirIpsumWeb.ConnCase, async: true

  test "the home page documents every parameter", %{conn: conn} do
    html = conn |> get(~p"/") |> html_response(200)

    for name <- ~w(type count category start_with_lorem format seed) do
      assert html =~ ~s(<th scope="row"><code>#{name}</code></th>)
    end
  end

  test "Swagger UI is served and kept out of search results", %{conn: conn} do
    conn = get(conn, ~p"/docs")
    assert html_response(conn, 200) =~ "swagger-ui"
    assert get_resp_header(conn, "x-robots-tag") == ["noindex"]
  end

  test "unknown pages return a 404 page", %{conn: conn} do
    assert conn |> get("/nope") |> html_response(404) =~ "Page not found"
  end
end
