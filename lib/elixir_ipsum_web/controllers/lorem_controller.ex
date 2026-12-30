defmodule ElixirIpsumWeb.LoremController do
  use ElixirIpsumWeb, :controller
  use OpenApiSpex.ControllerSpecs

  alias ElixirIpsum.Lorem
  alias ElixirIpsumWeb.{InvalidParams, Schemas}
  alias OpenApiSpex.{MediaType, Response, Schema}

  plug :drop_blank_params

  # Checks the parameters against the operation below before `show/2` runs.
  plug OpenApiSpex.Plug.CastAndValidate, render_error: InvalidParams

  tags ["Lorem"]

  operation :show,
    summary: "Generate lorem ipsum",
    parameters: [
      type: [
        in: :query,
        description: "What to generate.",
        schema: %Schema{type: :string, enum: Lorem.kinds(), default: :paragraphs}
      ],
      count: [
        in: :query,
        description:
          "How many. Up to #{Lorem.max_count(:paragraphs)} paragraphs, " <>
            "#{Lorem.max_count(:sentences)} sentences or #{Lorem.max_count(:words)} words. " <>
            "Ignored for a heading.",
        schema: %Schema{
          type: :integer,
          minimum: 1,
          maximum: Lorem.max_count(:words),
          default: 3
        }
      ],
      category: [
        in: :query,
        description:
          "Where the words come from: Latin, tech jargon or the slang of a generation.",
        schema: %Schema{type: :string, enum: Lorem.categories(), default: :classic}
      ],
      start_with_lorem: [
        in: :query,
        description: "Begin with “Lorem ipsum dolor sit amet”.",
        schema: %Schema{type: :boolean, default: false}
      ],
      format: [
        in: :query,
        description: "JSON, plain text, or HTML tags around each paragraph.",
        schema: %Schema{type: :string, enum: [:json, :text, :html], default: :json}
      ],
      seed: [
        in: :query,
        description: "The same seed gives the same text every time. Random if left out.",
        schema: %Schema{type: :integer, minimum: 0, maximum: Lorem.max_seed()}
      ]
    ],
    responses: [
      ok: %Response{
        description: "The generated text",
        content: %{
          "application/json" => %MediaType{schema: Schemas.Lorem},
          "text/plain" => %MediaType{schema: %Schema{type: :string}},
          "text/html" => %MediaType{schema: %Schema{type: :string}}
        }
      },
      unprocessable_entity: {"A parameter was wrong", "application/json", Schemas.Errors},
      too_many_requests:
        {"Too many requests this minute. The retry-after header says how many seconds to wait",
         "application/json", Schemas.Errors}
    ]

  def show(conn, %{type: :heading} = params), do: respond(conn, %{params | count: 1})

  def show(conn, %{type: type, count: count} = params) do
    max = Lorem.max_count(type)

    if count <= max do
      respond(conn, params)
    else
      message = "must be between 1 and #{max} for #{type}"
      InvalidParams.send_errors(conn, [%{field: "count", message: message}])
    end
  end

  # A form sends every field, even the empty ones: "?seed=&count=3"
  defp drop_blank_params(conn, _opts) do
    params = Map.reject(conn.query_params, fn {_name, value} -> value == "" end)
    %{conn | query_params: params, params: params}
  end

  defp respond(conn, %{type: type, count: count, category: category} = params) do
    seed = Map.get_lazy(params, :seed, &Lorem.random_seed/0)
    opts = [seed: seed, category: category, start_with_lorem: params.start_with_lorem]
    blocks = Lorem.generate(type, count, opts)
    text = Lorem.to_text(blocks)

    case params.format do
      :json -> json(conn, %{text: text, type: type, count: count, category: category, seed: seed})
      :text -> text(conn, text)
      :html -> html(conn, Lorem.to_html(blocks, type))
    end
  end
end
