defmodule ElixirIpsumWeb.PageHTML do
  use ElixirIpsumWeb, :html

  alias ElixirIpsum.Lorem
  alias ElixirIpsumWeb.ApiSpec

  embed_templates "page_html/*"

  attr :id, :string, required: true
  attr :label, :string, required: true
  attr :text, :string, required: true

  defp copy_row(assigns) do
    ~H"""
    <div class="copy-row">
      <span class="copy-label" id={@id <> "-label"}>{@label}</span>
      <code class="copy-text" id={@id} role="region" aria-labelledby={@id <> "-label"} tabindex="0">{@text}</code>
      <button type="button" class="button-small" data-copy={@id} hidden>
        Copy<span class="sr-only">{" " <> @label}</span>
      </button>
    </div>
    """
  end

  defp sample_url, do: url(~p"/api/v1/lorem?type=paragraphs&count=1&start_with_lorem=true")

  defp allowed(%{enum: [_ | _] = values}), do: Enum.join(values, ", ")
  defp allowed(%{type: :boolean}), do: "true, false"
  defp allowed(%{minimum: min, maximum: max}), do: "#{min} to #{max}"

  defp default(%{default: nil}), do: "random"
  defp default(%{default: value}), do: to_string(value)

  defp examples do
    [
      {"Three paragraphs", ~p"/api/v1/lorem"},
      {"A heading", ~p"/api/v1/lorem?type=heading"},
      {"Fifty words as plain text", ~p"/api/v1/lorem?type=words&count=50&format=text"},
      {"Two HTML paragraphs that never change",
       ~p"/api/v1/lorem?count=2&format=html&start_with_lorem=true&seed=42"}
    ]
  end
end
