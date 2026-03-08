defmodule CodeVault.Repo.Migrations.CreateSnippets do
  use Ecto.Migration

  def change do
    execute "CREATE TYPE snippet_visibility AS ENUM ('public', 'private', 'unlisted')",
            "DROP TYPE snippet_visibility"

    create table(:snippets, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :title, :string, null: false
      add :description, :text
      add :code, :text, null: false, default: ""
      add :language, :string, null: false, default: "plaintext"
      add :visibility, :snippet_visibility, null: false, default: "private"
      add :slug, :string, null: false
      add :view_count, :integer, null: false, default: 0
      add :user_id, references(:users, type: :binary_id, on_delete: :delete_all), null: false
      add :collection_id, references(:collections, type: :binary_id, on_delete: :nilify_all)

      timestamps(type: :utc_datetime)
    end

    create unique_index(:snippets, [:slug])
    create index(:snippets, [:user_id])
    create index(:snippets, [:collection_id])
    create index(:snippets, [:language])
    create index(:snippets, [:visibility])
    create index(:snippets, [:inserted_at])
  end
end
