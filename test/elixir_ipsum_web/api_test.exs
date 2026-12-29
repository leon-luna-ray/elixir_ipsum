defmodule ElixirIpsumWeb.ApiTest do
  use ElixirIpsumWeb.ConnCase, async: true

  import OpenApiSpex.TestAssertions

  describe "GET /api/v1/lorem" do
    test "returns three paragraphs by default, in the documented shape", %{conn: conn} do
      body = conn |> get(~p"/api/v1/lorem") |> json_response(200)

      assert_schema(body, "Lorem", ElixirIpsumWeb.ApiSpec.spec())
      assert %{"type" => "paragraphs", "count" => 3, "seed" => seed} = body
      assert is_integer(seed)
      assert length(String.split(body["text"], "\n\n")) == 3
    end

    test "returns the same text for the same seed", %{conn: conn} do
      first = conn |> get(~p"/api/v1/lorem?seed=42") |> json_response(200)
      second = conn |> get(~p"/api/v1/lorem?seed=42") |> json_response(200)

      assert first["seed"] == 42
      assert first == second
    end

    test "uses the classic category by default", %{conn: conn} do
      default = conn |> get(~p"/api/v1/lorem?seed=42") |> json_response(200)
      classic = conn |> get(~p"/api/v1/lorem?seed=42&category=classic") |> json_response(200)

      assert default["category"] == "classic"
      assert default == classic
    end

    for category <- ~w(tech boomer gen_x millennial gen_z gen_alpha) do
      test "returns #{category} text in the documented shape", %{conn: conn} do
        path = "/api/v1/lorem?seed=42&category=" <> unquote(category)
        body = conn |> get(path) |> json_response(200)

        assert_schema(body, "Lorem", ElixirIpsumWeb.ApiSpec.spec())
        assert body["category"] == unquote(category)
      end
    end

    test "treats an empty parameter as left out", %{conn: conn} do
      body = conn |> get("/api/v1/lorem?seed=&count=") |> json_response(200)
      assert body["count"] == 3
    end

    test "says which values are allowed", %{conn: conn} do
      body = conn |> get("/api/v1/lorem?format=xml") |> json_response(422)

      assert body["errors"] == [
               %{"field" => "format", "message" => "must be one of: json, text, html"}
             ]
    end

    test "ignores count for a heading", %{conn: conn} do
      body = conn |> get(~p"/api/v1/lorem?type=heading&count=9") |> json_response(200)
      assert body["count"] == 1
    end

    test "returns plain text", %{conn: conn} do
      conn = get(conn, ~p"/api/v1/lorem?type=words&count=2&start_with_lorem=true&format=text")
      assert text_response(conn, 200) == "lorem ipsum"
    end

    test "returns HTML", %{conn: conn} do
      conn = get(conn, ~p"/api/v1/lorem?count=2&format=html")
      assert html_response(conn, 200) =~ ~r{^<p>.+</p>\n<p>.+</p>$}
    end

    test "allows other websites and is not cached", %{conn: conn} do
      conn = get(conn, ~p"/api/v1/lorem")
      assert get_resp_header(conn, "access-control-allow-origin") == ["*"]
      assert get_resp_header(conn, "cache-control") == ["no-store"]
    end

    for {field, query} <- [
          {"type", "type=poem"},
          {"count", "count=0"},
          {"count", "count=lots"},
          {"count", "count=21"},
          {"count", "type=sentences&count=101"},
          {"count", "type=words&count=501"},
          {"category", "category=pirate"},
          {"start_with_lorem", "start_with_lorem=maybe"},
          {"format", "format=xml"},
          {"seed", "seed=-1"},
          {"colour", "colour=red"}
        ] do
      test "rejects #{query}", %{conn: conn} do
        body = conn |> get("/api/v1/lorem?" <> unquote(query)) |> json_response(422)

        assert_schema(body, "Errors", ElixirIpsumWeb.ApiSpec.spec())
        assert [%{"field" => unquote(field), "message" => message}] = body["errors"]
        assert message != ""
      end
    end
  end

  test "GET /health", %{conn: conn} do
    assert conn |> get(~p"/health") |> json_response(200) == %{"status" => "ok"}
  end

  test "the spec lists the public routes", %{conn: conn} do
    spec = conn |> get(~p"/api/openapi") |> json_response(200)
    assert Map.keys(spec["paths"]) == ["/api/v1/lorem", "/health"]
  end

  test "unknown API routes return JSON", %{conn: conn} do
    assert conn |> get("/api/nope") |> json_response(404) ==
             %{"errors" => [%{"message" => "Not Found"}]}
  end

  test "answers a browser's preflight request", %{conn: conn} do
    conn = options(conn, "/api/v1/lorem")
    assert response(conn, 204) == ""
    assert get_resp_header(conn, "access-control-allow-headers") == ["*"]
  end
end
