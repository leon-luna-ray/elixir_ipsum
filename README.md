# Elixir Ipsum

[![Deploy to Fly.io](https://github.com/leon-luna-ray/elixir_ipsum_api/actions/workflows/deploy.yml/badge.svg?branch=main)](https://github.com/leon-luna-ray/elixir_ipsum_api/actions/workflows/deploy.yml)
[![Website](https://img.shields.io/website?url=https%3A%2F%2Fipsum.rayluna.app&label=website)](https://ipsum.rayluna.app/)
[![Last commit](https://img.shields.io/github/last-commit/leon-luna-ray/elixir_ipsum_api/main)](https://github.com/leon-luna-ray/elixir_ipsum_api/commits/main)
[![Elixir version](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fraw.githubusercontent.com%2Fleon-luna-ray%2Felixir_ipsum_api%2Fmain%2F.tool-versions&search=elixir%20(%5B%5Cd.%5D%2B)&replace=%241&label=elixir&color=97301f)](./.tool-versions)

A small REST API that makes lorem ipsum to order, with a page to try it out. Built to learn Elixir and Phoenix.

[🚀 https://ipsum.rayluna.app/](https://ipsum.rayluna.app/)

![Elixir Ipsum home page](./docs/images/elixir-ipsum.png)

## Quick start

You only need [Docker](https://docs.docker.com/get-started/get-docker/).

```sh
docker compose up
```

Then open [http://localhost:4000/](http://localhost:4000/). Code changes reload the page.

| Task | Command |
|---|---|
| Check formatting, compile and test | `docker compose run --rm app mix check` |
| Format the code | `docker compose run --rm app mix format` |
| Open an Elixir shell with the app loaded | `docker compose run --rm app iex -S mix` |
| Run the production build on port 4001 | `docker compose --profile prod up prod --build` |

## API

`GET /api/v1/lorem`

| Parameter | Values | Default |
|---|---|---|
| `type` | `paragraphs`, `sentences`, `words`, `heading` | `paragraphs` |
| `count` | Up to 20 paragraphs, 100 sentences or 500 words. Ignored for a heading. | `3` |
| `category` | `classic` (Latin), `tech` (tech jargon), `millennial`, `gen_z` | `classic` |
| `start_with_lorem` | `true`, `false` | `false` |
| `format` | `json`, `text`, `html` | `json` |
| `seed` | 0 to 2147483647. The same seed gives the same text. | random |

```sh
curl "https://ipsum.rayluna.app/api/v1/lorem?type=words&count=5&start_with_lorem=true&seed=42"
```

```json
{ "count": 5, "type": "words", "category": "classic", "text": "lorem ipsum dolor sit amet", "seed": 42 }
```

`count` includes the words inside phrases: "no cap" is two words. Phrases are never cut in half.

A wrong value returns status 422 and says what to fix:

```json
{ "errors": [{ "field": "count", "message": "must be between 1 and 20 for paragraphs" }] }
```

### Rate limits

| Who | Limit | Counted by |
|---|---|---|
| Everyone | 60 requests a minute | IP address |
| Trusted apps, such as [Placeholdr](https://placeholdr.rayluna.app/) | 600 requests a minute | App |

Every answer under `/api` has `x-ratelimit-limit` and `x-ratelimit-remaining` headers. Over the limit, the API returns status 429, and `retry-after` says how many seconds to wait. The counts are kept in memory, so this works for one machine only.

To trust an app:

1. Make a key: `openssl rand -hex 32`
2. Save it on Fly.io as `name:key`. This replaces the whole list, so include every app, separated by commas:

   ```sh
   fly secrets set TRUSTED_CLIENTS="placeholdr:the-key"
   ```

3. Give the app the same key. It sends it as `Authorization: Bearer the-key`, from a server and never from a browser, where anyone could read it.

### Other routes

| Route | |
|---|---|
| `/` | Documentation and playground |
| `/docs` | Swagger UI |
| `/api/openapi` | OpenAPI description |
| `/health` | Returns `{"status":"ok"}` |

## How it works

This is what happens when someone asks for text:

```mermaid
flowchart TD
    A["Browser or another app<br/>GET /api/v1/lorem?type=words&count=5"] --> B["endpoint.ex<br/>Receives every request"]
    B -->|"A CSS, JS, font or image file"| C["priv/static<br/>Sent as it is"]
    B -->|"Anything else"| D["router.ex<br/>Matches the path"]
    D -->|"/"| E["page_controller.ex<br/>Prepares the example"]
    E --> F["home.html.heex<br/>The HTML of the page"]
    D -->|"/api/v1/lorem"| G["cors.ex<br/>Lets any website call the API"]
    G --> R["rate_limit.ex<br/>Counts the caller's requests"]
    R -->|"Too many"| S["Status 429 and how long to wait"]
    R <-->|"Adds one"| T["rate_limiter.ex<br/>Keeps the counts in memory"]
    R -->|"All good"| H["lorem_controller.ex<br/>Checks the parameters"]
    H -->|"Wrong value"| I["invalid_params.ex<br/>Status 422 and what to fix"]
    H -->|"All good"| J["lorem.ex<br/>Makes the text"]
    J <-->|"Picks words"| K["words.ex<br/>One list per category"]
    J --> L["lorem_controller.ex<br/>Sends JSON, text or HTML"]
```

The form on the home page takes the same route. [`app.js`](./priv/static/js/app.js) reads the form, calls `/api/v1/lorem` and shows the answer.

### Files

Start with the ones marked ⭐, in the order 1 to 4.

```text
elixir_ipsum/
├── lib/                            All the Elixir code
│   ├── elixir_ipsum/               The logic. Knows nothing about the web
│   │   ├── application.ex          Starts the app, and restarts parts that crash
│   │   ├── rate_limiter.ex         Counts requests per caller
│   │   ├── lorem.ex                ⭐ 1. Makes the text
│   │   └── words.ex                The word list of each category
│   ├── elixir_ipsum_web.ex         Imports that the web files share
│   └── elixir_ipsum_web/           Everything about HTTP
│       ├── endpoint.ex             ⭐ 2. The front door: every request starts here
│       ├── router.ex               ⭐ 3. Which path goes to which controller
│       ├── controllers/
│       │   ├── lorem_controller.ex ⭐ 4. The API: parameters in, text out
│       │   ├── invalid_params.ex   The answer to a wrong parameter
│       │   ├── page_controller.ex  The home page
│       │   ├── page_html.ex        Helper functions for the home page's HTML
│       │   ├── page_html/
│       │   │   └── home.html.heex  The home page's HTML
│       │   ├── health_controller.ex    Tells Fly.io that the app is awake
│       │   ├── fallback_controller.ex  Unknown paths under /api
│       │   ├── error_html.ex       Error pages for browsers
│       │   └── error_json.ex       Errors as JSON
│       ├── components/
│       │   ├── layouts.ex          The page title and description
│       │   └── layouts/
│       │       └── root.html.heex  The <head> and <body> around the page
│       ├── plugs/                  Steps that run before a controller
│       │   ├── cors.ex             Lets any website call the API
│       │   ├── rate_limit.ex       Stops callers that send too many requests
│       │   ├── page_security.ex    Security rules for the home page
│       │   └── docs_security.ex    Security rules for Swagger UI
│       ├── api_spec.ex             Describes the API for Swagger UI
│       └── schemas.ex              Describes the JSON that the API returns
├── priv/static/                    CSS, JavaScript, fonts and images
├── test/                           Tests, in the same layout as lib
├── config/                         Settings: config.exs for all, then one per environment
│   └── runtime.exs                 Settings read when the app starts, such as the port
├── mix.exs                         Dependencies and commands, like package.json
├── mix.lock                        Exact versions, like package-lock.json
├── Dockerfile                      Builds the app for development and for Fly.io
├── docker-compose.yml              Runs it on your computer
├── fly.toml                        Settings for Fly.io
└── .github/workflows/deploy.yml    Tests and deploys each push to main
```

`_build` and `deps` are created for you, like `dist` and `node_modules`.

### Words to know

| In the code | What it means |
|---|---|
| `defmodule` | A named group of functions. There are no classes. |
| `def`, `defp` | A public function, and one that only its own module can use |
| `:words` | An atom: a fixed name, used like a constant |
| `a \|> b()` | Passes `a` to `b` as its first argument, so steps read top to bottom |
| `{text, state}` | A tuple: a few values returned together |
| Two functions with the same name | Elixir runs the first one whose arguments match, often instead of `if` |
| `conn` | The request and its response. Each step takes it and returns a changed copy. |
| Plug | One of those steps, like middleware in Express |
| `.heex` | An HTML template, like the `<template>` in a Vue file. `:for` is `v-for`, and `{name}` is `{{ name }}`. |
| `~p"/docs"` | A path that is checked against the router when the code compiles |
| `iex>` | An example in a comment. The ones in `lorem.ex` also run as tests. |

## Technologies

- Elixir
- Phoenix
- OpenAPI
- Docker
- Fly.io
- GitHub Actions

## Links

- Live site: [https://ipsum.rayluna.app/](https://ipsum.rayluna.app/)
- App URL: [https://elixir-ipsum.fly.dev/](https://elixir-ipsum.fly.dev/)
- Repo: [https://github.com/leon-luna-ray/elixir_ipsum/](https://github.com/leon-luna-ray/elixir_ipsum/)

## Contact

Author: Ray Luna

- E-Mail: leon.luna.ray@gmail.com
- GitHub: [leon-luna-ray](https://github.com/leon-luna-ray/)
- Website: [https://www.rayluna.dev/](https://www.rayluna.dev/)
