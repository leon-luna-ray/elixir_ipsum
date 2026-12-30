defmodule ElixirIpsumWeb.Plugs.RateLimit do
  @moduledoc """
  Limits how many requests a caller can make each minute.

  The public is counted by IP address. A trusted app sends a key and gets a higher limit,
  counted for the whole app. The keys come from `TRUSTED_CLIENTS`, see `config/runtime.exs`.
  """

  @behaviour Plug

  import Plug.Conn
  import Phoenix.Controller, only: [json: 2]

  alias ElixirIpsum.RateLimiter

  @public_limit 60
  @trusted_limit 600

  @impl true
  def init(opts), do: opts

  @impl true
  def call(conn, _opts) do
    {caller, limit} = identify(conn)
    conn = put_resp_header(conn, "x-ratelimit-limit", to_string(limit))

    case RateLimiter.hit(caller, limit) do
      {:ok, remaining} ->
        put_resp_header(conn, "x-ratelimit-remaining", to_string(remaining))

      {:error, retry_after} ->
        conn
        |> put_resp_header("x-ratelimit-remaining", "0")
        |> put_resp_header("retry-after", to_string(retry_after))
        |> put_status(:too_many_requests)
        |> json(%{
          errors: [%{message: "Too many requests. Try again in #{retry_after} seconds."}]
        })
        |> halt()
    end
  end

  # A wrong key is not an error. It gets the public limit.
  defp identify(conn) do
    case trusted_client(conn) do
      {name, _key} -> {{:client, name}, @trusted_limit}
      nil -> {{:ip, ip(conn)}, @public_limit}
    end
  end

  defp trusted_client(conn) do
    with ["Bearer " <> sent_key] <- get_req_header(conn, "authorization") do
      clients = Application.get_env(:elixir_ipsum, :trusted_clients, [])

      # secure_compare takes the same time for any wrong key, so timing gives no hints
      Enum.find(clients, fn {_name, key} -> Plug.Crypto.secure_compare(sent_key, key) end)
    else
      _ -> nil
    end
  end

  # On Fly, conn.remote_ip is Fly's proxy. The proxy puts the caller's address in this header.
  defp ip(conn) do
    case get_req_header(conn, "fly-client-ip") do
      [ip | _] -> ip
      [] -> conn.remote_ip |> :inet.ntoa() |> to_string()
    end
  end
end
