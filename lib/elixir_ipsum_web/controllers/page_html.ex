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

  defp sample_url, do: url(~p"/api/v1/lorem?type=paragraphs&count=1")

  defp allowed(%{enum: [_ | _] = values}), do: Enum.join(values, ", ")
  defp allowed(%{type: :boolean}), do: "true, false"
  defp allowed(%{minimum: min, maximum: max}), do: "#{min} to #{max}"

  defp default(%{default: nil}), do: "random"
  defp default(%{default: value}), do: to_string(value)

  defp category_name(:gen_x), do: "Gen X"
  defp category_name(:gen_z), do: "Gen Z"
  defp category_name(:gen_alpha), do: "Gen Alpha"
  defp category_name(category), do: Phoenix.Naming.humanize(category)
end
