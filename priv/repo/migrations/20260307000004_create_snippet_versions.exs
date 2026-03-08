defmodule CodeVault.Repo.Migrations.CreateSnippetVersions do
  use Ecto.Migration

  def change do
    create table(:snippet_versions, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :code, :text, null: false
      add :language, :string, null: false
      add :version_number, :integer, null: false
      add :change_message, :string

      add :snippet_id, references(:snippets, type: :binary_id, on_delete: :delete_all),
        null: false

      timestamps(type: :utc_datetime, updated_at: false)
    end

    create index(:snippet_versions, [:snippet_id])
    create unique_index(:snippet_versions, [:snippet_id, :version_number])
  end
end
