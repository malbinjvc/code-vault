import Config

# config/runtime.exs is executed for all environments, including
# during releases. It is executed after compilation and before the
# system starts.

if System.get_env("PHX_SERVER") do
  config :code_vault, CodeVaultWeb.Endpoint, server: true
end

config :code_vault, CodeVaultWeb.Endpoint,
  http: [port: String.to_integer(System.get_env("PORT", "4000"))]

# Ueberauth GitHub OAuth (optional in dev)
if github_client_id = System.get_env("GITHUB_CLIENT_ID") do
  config :ueberauth, Ueberauth.Strategy.Github.OAuth,
    client_id: github_client_id,
    client_secret: System.get_env("GITHUB_CLIENT_SECRET")
end

# Anthropic Claude API key (optional)
if anthropic_key = System.get_env("ANTHROPIC_API_KEY") do
  config :code_vault, :anthropic_api_key, anthropic_key
end

# Elasticsearch URL (optional)
if es_url = System.get_env("ELASTICSEARCH_URL") do
  config :code_vault, :elasticsearch_url, es_url
end

if config_env() == :prod do
  database_url =
    System.get_env("DATABASE_URL") ||
      raise """
      environment variable DATABASE_URL is missing.
      For example: ecto://USER:PASS@HOST/DATABASE
      """

  maybe_ipv6 = if System.get_env("ECTO_IPV6") in ~w(true 1), do: [:inet6], else: []

  config :code_vault, CodeVault.Repo,
    url: database_url,
    pool_size: String.to_integer(System.get_env("POOL_SIZE") || "10"),
    socket_options: maybe_ipv6

  secret_key_base =
    System.get_env("SECRET_KEY_BASE") ||
      raise """
      environment variable SECRET_KEY_BASE is missing.
      You can generate one by calling: mix phx.gen.secret
      """

  host = System.get_env("PHX_HOST") || "example.com"

  config :code_vault, :dns_cluster_query, System.get_env("DNS_CLUSTER_QUERY")

  config :code_vault, CodeVaultWeb.Endpoint,
    url: [host: host, port: 443, scheme: "https"],
    http: [
      ip: {0, 0, 0, 0, 0, 0, 0, 0}
    ],
    secret_key_base: secret_key_base
end
