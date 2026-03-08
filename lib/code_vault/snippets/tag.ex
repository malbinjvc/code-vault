defmodule CodeVault.Snippets.Tag do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "tags" do
    field :name, :string

    many_to_many :snippets, CodeVault.Snippets.Snippet, join_through: "snippet_tags"

    timestamps(type: :utc_datetime, updated_at: false)
  end

  def changeset(tag, attrs) do
    tag
    |> cast(attrs, [:name])
    |> validate_required([:name])
    |> validate_length(:name, min: 1, max: 50)
    |> update_change(:name, &String.downcase/1)
    |> unique_constraint(:name)
  end
end
