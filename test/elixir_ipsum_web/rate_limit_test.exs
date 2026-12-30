defmodule ElixirIpsumWeb.RateLimitTest do
  use ElixirIpsumWeb.ConnCase, async: true

  import OpenApiSpex.TestAssertions

  alias ElixirIpsum.RateLimiter

  doctest RateLimiter

  # The key is in config/test.exs
  defp with_key(conn, key), do: put_req_header(conn, "authorization", "Bearer " <> key)

  defp from_ip(conn, ip), do: put_req_header(conn, "fly-client-ip", ip)

  defp send_requests(conn, count) do
    for _ <- 1..count, do: get(conn, ~p"/api/v1/lorem?type=heading")
  end

  # Waits for the next minute if this one is about to end, so that the count can't reset
  # in the middle of a test.
  setup do
    left = 60 - rem(System.system_time(:second), 60)
    if left <= 3, do: Process.sleep(:timer.seconds(left))
    :ok
  end

  test "the public gets 60 requests a minute", %{conn: conn} do
    allowed = send_requests(conn, 60)
    assert Enum.all?(allowed, &(&1.status == 200))
    assert get_resp_header(hd(allowed), "x-ratelimit-limit") == ["60"]
    assert get_resp_header(hd(allowed), "x-ratelimit-remaining") == ["59"]

    blocked = get(conn, ~p"/api/v1/lorem")
    body = json_response(blocked, 429)
    assert_schema(body, "Errors", ElixirIpsumWeb.ApiSpec.spec())
    assert [%{"message" => "Too many requests." <> _}] = body["errors"]

    assert [seconds] = get_resp_header(blocked, "retry-after")
    assert String.to_integer(seconds) in 1..60
    assert get_resp_header(blocked, "access-control-allow-origin") == ["*"]

    # Another address has its own count, and health checks and preflights are never blocked
    assert conn |> from_ip("203.0.113.9") |> get(~p"/api/v1/lorem") |> json_response(200)
    assert conn |> get(~p"/health") |> json_response(200)
    assert conn |> options("/api/v1/lorem") |> response(204)
  end

  test "a trusted app gets 600, counted for the app and not by address", %{conn: conn} do
    first = conn |> with_key("test-key") |> get(~p"/api/v1/lorem")
    second = conn |> with_key("test-key") |> from_ip("203.0.113.10") |> get(~p"/api/v1/lorem")

    assert get_resp_header(first, "x-ratelimit-limit") == ["600"]
    assert get_resp_header(first, "x-ratelimit-remaining") == ["599"]
    assert get_resp_header(second, "x-ratelimit-remaining") == ["598"]
  end

  test "a wrong key gets the public limit", %{conn: conn} do
    for key <- ["wrong", "", "test-key2"] do
      conn = conn |> with_key(key) |> get(~p"/api/v1/lorem")
      assert conn.status == 200
      assert get_resp_header(conn, "x-ratelimit-limit") == ["60"]
    end
  end

  test "the count starts again in the next minute" do
    assert RateLimiter.hit("next minute", 1, 600) == {:ok, 0}
    assert RateLimiter.hit("next minute", 1, 645) == {:error, 15}
    assert RateLimiter.hit("next minute", 1, 660) == {:ok, 0}
  end
end
