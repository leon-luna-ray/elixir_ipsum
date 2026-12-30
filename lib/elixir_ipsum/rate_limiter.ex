defmodule ElixirIpsum.RateLimiter do
  @moduledoc """
  Counts how many requests each caller has made in the current minute.

  The counts live in ETS, a table in memory. This process owns the table and clears out old
  minutes. Requests write to the table directly, so they never wait for this process.

  The counts are lost on a restart and are not shared between machines. That is fine for one
  machine.
  """

  use GenServer

  @table __MODULE__
  @window 60

  def start_link(_opts), do: GenServer.start_link(__MODULE__, nil, name: __MODULE__)

  @doc """
  Counts one request. Returns how many are left, or how many seconds to wait.

      iex> ElixirIpsum.RateLimiter.hit("doctest", 1)
      {:ok, 0}
  """
  def hit(caller, limit, now \\ System.system_time(:second)) do
    key = {caller, div(now, @window)}

    # Adds 1 to the second item of {key, count}, or starts from {key, 0}
    count = :ets.update_counter(@table, key, {2, 1}, {key, 0})

    if count <= limit do
      {:ok, limit - count}
    else
      {:error, @window - rem(now, @window)}
    end
  end

  @impl true
  def init(_opts) do
    :ets.new(@table, [:named_table, :public, write_concurrency: true])
    schedule_cleanup()
    {:ok, nil}
  end

  @impl true
  def handle_info(:cleanup, state) do
    this_minute = div(System.system_time(:second), @window)

    # Deletes every {{caller, minute}, count} where minute < this_minute
    :ets.select_delete(@table, [{{{:_, :"$1"}, :_}, [{:<, :"$1", this_minute}], [true]}])

    schedule_cleanup()
    {:noreply, state}
  end

  defp schedule_cleanup, do: Process.send_after(self(), :cleanup, :timer.seconds(@window))
end
