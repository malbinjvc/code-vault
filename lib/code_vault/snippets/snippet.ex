defmodule CodeVault.Snippets.Snippet do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "snippets" do
    field :title, :string
    field :description, :string
    field :code, :string, default: ""
    field :language, :string, default: "plaintext"
    field :visibility, Ecto.Enum, values: [:public, :private, :unlisted], default: :private
    field :slug, :string
    field :view_count, :integer, default: 0

    belongs_to :user, CodeVault.Accounts.User
    belongs_to :collection, CodeVault.Snippets.Collection
    has_many :versions, CodeVault.Snippets.SnippetVersion
    has_many :collaborators, CodeVault.Snippets.Collaborator

    many_to_many :tags, CodeVault.Snippets.Tag,
      join_through: "snippet_tags",
      on_replace: :delete

    timestamps(type: :utc_datetime)
  end

  def changeset(snippet, attrs) do
    snippet
    |> cast(attrs, [:title, :description, :code, :language, :visibility, :collection_id])
    |> validate_required([:title, :code, :language])
    |> validate_length(:title, min: 1, max: 200)
    |> validate_length(:description, max: 1000)
    |> validate_length(:code, max: 100_000)
    |> validate_inclusion(:language, supported_languages())
    |> maybe_generate_slug()
  end

  defp maybe_generate_slug(changeset) do
    case get_field(changeset, :slug) do
      nil ->
        title = get_change(changeset, :title) || "snippet"
        slug = Slug.slugify(title) <> "-" <> Nanoid.generate(8)
        put_change(changeset, :slug, slug)

      _ ->
        changeset
    end
  end

  def supported_languages do
    ~w(
      plaintext elixir erlang rust python javascript typescript ruby go java
      c cpp csharp php swift kotlin scala haskell clojure sql html css json
      yaml toml xml markdown bash shell dockerfile makefile
    )
  end
end
