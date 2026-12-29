defmodule ElixirIpsumWeb.ErrorHTML do
  use ElixirIpsumWeb, :html

  def render(template, assigns) do
    heading = if template == "404.html", do: "Page not found", else: "Something went wrong"
    assigns = assign(assigns, :heading, heading)

    ~H"""
    <!DOCTYPE html>
    <html lang="en">
      <head>
        <meta charset="utf-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <meta name="robots" content="noindex" />
        <title>{@heading} | Elixir Ipsum</title>
        <link rel="icon" href={~p"/favicon.svg"} type="image/svg+xml" />
        <link rel="stylesheet" href={~p"/css/app.css"} />
      </head>
      <body>
        <main class="page">
          <div class="label">
            <h1 class="label-name">{@heading}</h1>
            <p class="label-line"><a href={~p"/"}>Go to the home page</a></p>
          </div>
        </main>
      </body>
    </html>
    """
  end
end
