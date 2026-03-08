# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.

import Config

config :code_vault,
  ecto_repos: [CodeVault.Repo],
  generators: [timestamp_type: :utc_datetime, binary_id: true]

# Configure the endpoint
config :code_vault, CodeVaultWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: CodeVaultWeb.ErrorHTML, json: CodeVaultWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: CodeVault.PubSub,
  live_view: [signing_salt: "W3HJCYtY"]

# Configure the mailer
config :code_vault, CodeVault.Mailer, adapter: Swoosh.Adapters.Local

# Ueberauth
config :ueberauth, Ueberauth,
  providers: [
    github: {Ueberauth.Strategy.Github, [default_scope: "user:email"]}
  ]

# Configure esbuild
config :esbuild,
  version: "0.25.4",
  code_vault: [
    args:
      ~w(js/app.js --bundle --target=es2022 --outdir=../priv/static/assets/js --external:/fonts/* --external:/images/* --alias:@=.),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => [Path.expand("../deps", __DIR__), Mix.Project.build_path()]}
  ]

# Configure tailwind
config :tailwind,
  version: "4.1.12",
  code_vault: [
    args: ~w(
      --input=assets/css/app.css
      --output=priv/static/assets/css/app.css
    ),
    cd: Path.expand("..", __DIR__)
  ]

# Configure Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Import environment specific config
import_config "#{config_env()}.exs"
