# Build stage
FROM elixir:1.19-alpine AS builder

RUN apk add --no-cache build-base git

WORKDIR /app

ENV MIX_ENV=prod

RUN mix local.hex --force && mix local.rebar --force

COPY mix.exs mix.lock ./
RUN mix deps.get --only prod && mix deps.compile

COPY config/config.exs config/runtime.exs config/prod.exs config/
COPY lib lib
COPY priv priv
COPY assets assets

RUN mix assets.deploy && mix compile && mix release

# Runtime stage
FROM alpine:3.20

RUN apk add --no-cache libstdc++ openssl ncurses-libs

RUN adduser -D appuser
WORKDIR /app

COPY --from=builder --chown=appuser:appuser /app/_build/prod/rel/code_vault ./

USER appuser

ENV PHX_SERVER=true

EXPOSE 4000

CMD ["bin/code_vault", "start"]
