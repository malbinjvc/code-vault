defmodule CodeVault.Snippets.SnippetVersion do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "snippet_versions" do
    field :code, :string
    field :language, :string
    field :version_number, :integer
    field :change_message, :string

    belongs_to :snippet, CodeVault.Snippets.Snippet

    timestamps(type: :utc_datetime, updated_at: false)
  end

  def changeset(version, attrs) do
    version
    |> cast(attrs, [:code, :language, :version_number, :change_message, :snippet_id])
    |> validate_required([:code, :language, :version_number, :snippet_id])
    |> validate_length(:change_message, max: 200)
    |> unique_constraint([:snippet_id, :version_number])
  end
end
