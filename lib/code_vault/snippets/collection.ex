defmodule CodeVault.Snippets.Collection do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "collections" do
    field :name, :string
    field :description, :string
    field :slug, :string
    field :is_public, :boolean, default: false

    belongs_to :user, CodeVault.Accounts.User
    has_many :snippets, CodeVault.Snippets.Snippet

    timestamps(type: :utc_datetime)
  end

  def changeset(collection, attrs) do
    collection
    |> cast(attrs, [:name, :description, :is_public])
    |> validate_required([:name])
    |> validate_length(:name, min: 1, max: 100)
    |> validate_length(:description, max: 500)
    |> maybe_generate_slug()
  end

  defp maybe_generate_slug(changeset) do
    case get_field(changeset, :slug) do
      nil ->
        name = get_change(changeset, :name) || "collection"
        slug = Slug.slugify(name) <> "-" <> Nanoid.generate(8)
        put_change(changeset, :slug, slug)

      _ ->
        changeset
    end
  end
end
