defmodule CodeVault.Accounts do
  import Ecto.Query
  alias CodeVault.Repo
  alias CodeVault.Accounts.User

  def get_user!(id), do: Repo.get!(User, id)

  def get_user(id), do: Repo.get(User, id)

  def get_user_by_email(email) do
    Repo.get_by(User, email: String.downcase(String.trim(email)))
  end

  def get_user_by_github_id(github_id) do
    Repo.get_by(User, github_id: github_id)
  end

  def register_user(attrs) do
    %User{}
    |> User.registration_changeset(attrs)
    |> Repo.insert()
  end

  def authenticate_user(email, password) do
    user = get_user_by_email(email)

    cond do
      user && Bcrypt.verify_pass(password, user.password_hash) ->
        {:ok, user}

      user ->
        {:error, :invalid_credentials}

      true ->
        Bcrypt.no_user_verify()
        {:error, :invalid_credentials}
    end
  end

  def find_or_create_github_user(github_info) do
    case get_user_by_github_id(github_info.github_id) do
      nil ->
        %User{}
        |> User.github_changeset(github_info)
        |> Repo.insert()

      user ->
        user
        |> User.github_changeset(github_info)
        |> Repo.update()
    end
  end

  def update_user_profile(user, attrs) do
    user
    |> User.profile_changeset(attrs)
    |> Repo.update()
  end

  def get_user_stats(user_id) do
    snippet_count =
      from(s in "snippets", where: s.user_id == ^user_id, select: count(s.id))
      |> Repo.one()

    collection_count =
      from(c in "collections", where: c.user_id == ^user_id, select: count(c.id))
      |> Repo.one()

    %{snippets: snippet_count, collections: collection_count}
  end
end
