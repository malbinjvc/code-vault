defmodule CodeVault.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      CodeVaultWeb.Telemetry,
      CodeVault.Repo,
      {DNSCluster, query: Application.get_env(:code_vault, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: CodeVault.PubSub},
      CodeVaultWeb.Presence,
      CodeVaultWeb.Endpoint
    ]

    opts = [strategy: :one_for_one, name: CodeVault.Supervisor]
    Supervisor.start_link(children, opts)
  end

  @impl true
  def config_change(changed, _new, removed) do
    CodeVaultWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
