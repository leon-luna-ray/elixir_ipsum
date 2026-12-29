defmodule ElixirIpsumWeb.Schemas do
  @moduledoc "The JSON that the API sends back."

  alias OpenApiSpex.Schema

  defmodule Lorem do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "Lorem",
      type: :object,
      required: [:text, :type, :count, :category, :seed],
      properties: %{
        text: %Schema{type: :string, description: "Paragraphs are separated by a blank line."},
        type: %Schema{type: :string, enum: ElixirIpsum.Lorem.kinds()},
        count: %Schema{type: :integer},
        category: %Schema{type: :string, enum: ElixirIpsum.Lorem.categories()},
        seed: %Schema{type: :integer, description: "Send it back to get the same text again."}
      },
      example: %{
        text: "Lorem ipsum dolor sit amet, magna aliqua enim.",
        type: "sentences",
        count: 1,
        category: "classic",
        seed: 42
      }
    })
  end

  defmodule Errors do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "Errors",
      type: :object,
      required: [:errors],
      properties: %{
        errors: %Schema{
          type: :array,
          items: %Schema{
            type: :object,
            required: [:message],
            properties: %{
              field: %Schema{type: :string, description: "The parameter that was wrong."},
              message: %Schema{type: :string}
            }
          }
        }
      },
      example: %{
        errors: [%{field: "count", message: "must be between 1 and 20 for paragraphs"}]
      }
    })
  end

  defmodule Health do
    require OpenApiSpex

    OpenApiSpex.schema(%{
      title: "Health",
      type: :object,
      required: [:status],
      properties: %{status: %Schema{type: :string}},
      example: %{status: "ok"}
    })
  end
end
