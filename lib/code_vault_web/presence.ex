defmodule CodeVaultWeb.Presence do
  use Phoenix.Presence,
    otp_app: :code_vault,
    pubsub_server: CodeVault.PubSub
end
