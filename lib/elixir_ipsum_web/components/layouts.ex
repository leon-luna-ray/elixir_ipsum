defmodule ElixirIpsumWeb.Layouts do
  @moduledoc "The HTML around every page."

  use ElixirIpsumWeb, :html

  @title "Elixir Ipsum | Free lorem ipsum API"
  @description "A free lorem ipsum API. Pick paragraphs, sentences, words or a heading, and get JSON, plain text or HTML. No key needed."

  embed_templates "layouts/*"

  defp title, do: @title
  defp description, do: @description
  defp home_url, do: url(~p"/")
end
