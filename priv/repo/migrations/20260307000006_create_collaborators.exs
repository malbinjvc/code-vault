defmodule CodeVault.Repo.Migrations.CreateCollaborators do
  use Ecto.Migration

  def change do
    execute "CREATE TYPE collaborator_role AS ENUM ('viewer', 'editor')",
            "DROP TYPE collaborator_role"

    create table(:collaborators, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :role, :collaborator_role, null: false, default: "viewer"

      add :snippet_id, references(:snippets, type: :binary_id, on_delete: :delete_all),
        null: false

      add :user_id, references(:users, type: :binary_id, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:collaborators, [:snippet_id, :user_id])
    create index(:collaborators, [:user_id])
  end
end
