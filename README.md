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
| `start_with_lorem` | `true`, `false` | `false` |
| `format` | `json`, `text`, `html` | `json` |
| `seed` | 0 to 2147483647. The same seed gives the same text. | random |

```sh
curl "https://ipsum.rayluna.app/api/v1/lorem?type=words&count=5&start_with_lorem=true&seed=42"
```

```json
{ "count": 5, "type": "words", "text": "lorem ipsum dolor sit amet", "seed": 42 }
```

A wrong value returns status 422 and says what to fix:

```json
{ "errors": [{ "field": "count", "message": "must be between 1 and 20 for paragraphs" }] }
```

| Other routes | |
|---|---|
| `/` | Documentation and playground |
| `/docs` | Swagger UI |
| `/api/openapi` | OpenAPI description |
| `/health` | Returns `{"status":"ok"}` |

## How the code is organized

A request goes through these files in order:

1. [`endpoint.ex`](./lib/elixir_ipsum_web/endpoint.ex) receives it. An endpoint is a list of *plugs*: functions that take the connection and return it changed, like middleware in Express.
2. [`router.ex`](./lib/elixir_ipsum_web/router.ex) matches the path and picks a controller.
3. [`lorem_controller.ex`](./lib/elixir_ipsum_web/controllers/lorem_controller.ex) describes the parameters, checks them and sends the response. Swagger UI and the table on the home page are built from the same description.
4. [`lorem.ex`](./lib/elixir_ipsum/lorem.ex) makes the text. It knows nothing about the web, so it is the best file to read first.

`lib/elixir_ipsum` holds the logic and `lib/elixir_ipsum_web` holds everything about HTTP. Tests are in `test`, and the `iex>` examples in `lorem.ex` run as tests too.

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
- Repo: [https://github.com/leon-luna-ray/elixir_ipsum_api/](https://github.com/leon-luna-ray/elixir_ipsum_api/)

## Contact

Author: Ray Luna

- E-Mail: leon.luna.ray@gmail.com
- GitHub: [leon-luna-ray](https://github.com/leon-luna-ray/)
- Website: [https://www.rayluna.dev/](https://www.rayluna.dev/)
