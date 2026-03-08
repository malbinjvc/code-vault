defmodule CodeVault.Repo do
  use Ecto.Repo,
    otp_app: :code_vault,
    adapter: Ecto.Adapters.Postgres
end
