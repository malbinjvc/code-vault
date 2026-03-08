defmodule CodeVault.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "users" do
    field :email, :string
    field :password_hash, :string
    field :name, :string
    field :avatar_url, :string
    field :github_id, :integer
    field :github_username, :string

    field :password, :string, virtual: true

    has_many :snippets, CodeVault.Snippets.Snippet
    has_many :collections, CodeVault.Snippets.Collection

    timestamps(type: :utc_datetime)
  end

  def registration_changeset(user, attrs) do
    user
    |> cast(attrs, [:email, :password, :name])
    |> validate_required([:email, :password, :name])
    |> validate_email()
    |> validate_password()
    |> hash_password()
  end

  def github_changeset(user, attrs) do
    user
    |> cast(attrs, [:email, :name, :avatar_url, :github_id, :github_username])
    |> validate_required([:email, :name, :github_id, :github_username])
    |> validate_email()
    |> unique_constraint(:github_id)
  end

  def profile_changeset(user, attrs) do
    user
    |> cast(attrs, [:name, :avatar_url])
    |> validate_required([:name])
    |> validate_length(:name, max: 100)
  end

  defp validate_email(changeset) do
    changeset
    |> validate_format(:email, ~r/^[^\s]+@[^\s]+\.[^\s]+$/, message: "must be a valid email")
    |> validate_length(:email, max: 254)
    |> unique_constraint(:email)
  end

  defp validate_password(changeset) do
    changeset
    |> validate_length(:password, min: 8, max: 72)
  end

  defp hash_password(changeset) do
    case get_change(changeset, :password) do
      nil ->
        changeset

      password ->
        changeset
        |> put_change(:password_hash, Bcrypt.hash_pwd_salt(password))
        |> delete_change(:password)
    end
  end
end
