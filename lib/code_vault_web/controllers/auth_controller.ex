defmodule CodeVaultWeb.AuthController do
  use CodeVaultWeb, :controller
  plug Ueberauth

  alias CodeVault.Accounts
  alias CodeVaultWeb.Plugs.Auth

  def login(conn, _params) do
    if conn.assigns[:current_user] do
      redirect(conn, to: ~p"/dashboard")
    else
      render(conn, :login, error: nil)
    end
  end

  def login_submit(conn, %{"email" => email, "password" => password}) do
    case Accounts.authenticate_user(email, password) do
      {:ok, user} ->
        conn
        |> Auth.log_in_user(user)
        |> put_flash(:info, "Welcome back, #{user.name}!")
        |> redirect(to: ~p"/dashboard")

      {:error, _reason} ->
        render(conn, :login, error: "Invalid email or password")
    end
  end

  def register(conn, _params) do
    if conn.assigns[:current_user] do
      redirect(conn, to: ~p"/dashboard")
    else
      render(conn, :register,
        changeset: Accounts.User.registration_changeset(%Accounts.User{}, %{})
      )
    end
  end

  def register_submit(conn, %{"user" => user_params}) do
    case Accounts.register_user(user_params) do
      {:ok, user} ->
        conn
        |> Auth.log_in_user(user)
        |> put_flash(:info, "Account created successfully!")
        |> redirect(to: ~p"/dashboard")

      {:error, changeset} ->
        render(conn, :register, changeset: changeset)
    end
  end

  def callback(%{assigns: %{ueberauth_auth: auth}} = conn, _params) do
    github_info = %{
      email: auth.info.email || "#{auth.uid}@github.noemail",
      name: auth.info.name || auth.info.nickname,
      avatar_url: auth.info.image,
      github_id: auth.uid,
      github_username: auth.info.nickname
    }

    case Accounts.find_or_create_github_user(github_info) do
      {:ok, user} ->
        conn
        |> Auth.log_in_user(user)
        |> put_flash(:info, "Welcome, #{user.name}!")
        |> redirect(to: ~p"/dashboard")

      {:error, _reason} ->
        conn
        |> put_flash(:error, "GitHub authentication failed.")
        |> redirect(to: ~p"/login")
    end
  end

  def callback(%{assigns: %{ueberauth_failure: _failure}} = conn, _params) do
    conn
    |> put_flash(:error, "GitHub authentication failed.")
    |> redirect(to: ~p"/login")
  end

  def logout(conn, _params) do
    conn
    |> put_flash(:info, "Logged out successfully.")
    |> Auth.log_out_user()
  end
end
