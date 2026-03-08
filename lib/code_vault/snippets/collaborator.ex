defmodule CodeVault.Snippets.Collaborator do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "collaborators" do
    field :role, Ecto.Enum, values: [:viewer, :editor], default: :viewer

    belongs_to :snippet, CodeVault.Snippets.Snippet
    belongs_to :user, CodeVault.Accounts.User

    timestamps(type: :utc_datetime)
  end

  def changeset(collaborator, attrs) do
    collaborator
    |> cast(attrs, [:role, :snippet_id, :user_id])
    |> validate_required([:role, :snippet_id, :user_id])
    |> unique_constraint([:snippet_id, :user_id])
  end
end
