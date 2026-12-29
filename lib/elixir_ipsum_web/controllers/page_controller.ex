defmodule ElixirIpsumWeb.PageController do
  use ElixirIpsumWeb, :controller

  alias ElixirIpsum.Lorem

  @seed 1842

  def home(conn, _params) do
    text =
      :paragraphs
      |> Lorem.generate(1, seed: @seed)
      |> Lorem.to_text()

    sample = %{text: text, type: :paragraphs, count: 1, category: :classic, seed: @seed}
    render(conn, :home, sample: Jason.encode!(sample, pretty: true))
  end
end
