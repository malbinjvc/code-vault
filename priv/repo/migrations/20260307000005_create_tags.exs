defmodule CodeVault.Repo.Migrations.CreateTags do
  use Ecto.Migration

  def change do
    create table(:tags, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :name, :string, null: false

      timestamps(type: :utc_datetime, updated_at: false)
    end

    create unique_index(:tags, [:name])

    create table(:snippet_tags, primary_key: false) do
      add :snippet_id, references(:snippets, type: :binary_id, on_delete: :delete_all),
        null: false

      add :tag_id, references(:tags, type: :binary_id, on_delete: :delete_all), null: false
    end

    create unique_index(:snippet_tags, [:snippet_id, :tag_id])
    create index(:snippet_tags, [:tag_id])
  end
end
