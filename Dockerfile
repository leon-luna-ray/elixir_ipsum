ARG ELIXIR_VERSION=1.20.3
ARG OTP_VERSION=28.5.0.5
ARG DEBIAN_VERSION=trixie-20260824-slim

FROM hexpm/elixir:${ELIXIR_VERSION}-erlang-${OTP_VERSION}-debian-${DEBIAN_VERSION} AS base
WORKDIR /app
RUN mix local.hex --force && mix local.rebar --force

FROM base AS dev
RUN apt-get update && apt-get install -y --no-install-recommends inotify-tools \
  && rm -rf /var/lib/apt/lists/*
CMD ["sh", "-c", "mix deps.get && mix phx.server"]

FROM base AS build
ENV MIX_ENV=prod
COPY mix.exs mix.lock ./
RUN mix deps.get --only prod
COPY config/config.exs config/prod.exs config/
RUN mix deps.compile
COPY lib lib
COPY priv priv
RUN mix compile --warnings-as-errors && mix phx.digest
COPY config/runtime.exs config/
RUN mix release

FROM debian:${DEBIAN_VERSION} AS release
RUN apt-get update \
  && apt-get install -y --no-install-recommends libstdc++6 openssl libncurses6 ca-certificates \
  && rm -rf /var/lib/apt/lists/*
WORKDIR /app
ENV LANG=C.UTF-8 MIX_ENV=prod PHX_SERVER=true RELEASE_DISTRIBUTION=none
COPY --from=build --chown=nobody:root /app/_build/prod/rel/elixir_ipsum ./
USER nobody
CMD ["/app/bin/elixir_ipsum", "start"]
