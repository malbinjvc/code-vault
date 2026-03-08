defmodule CodeVaultWeb.Plugs.OnMountAuth do
  import Phoenix.LiveView
  import Phoenix.Component

  def on_mount(:default, _params, session, socket) do
    user_id = session["user_id"]

    if user_id do
      user = CodeVault.Accounts.get_user(user_id)

      if user do
        {:cont, assign(socket, :current_user, user)}
      else
        {:halt, redirect(socket, to: "/login")}
      end
    else
      {:halt, redirect(socket, to: "/login")}
    end
  end

  def on_mount(:optional, _params, session, socket) do
    user_id = session["user_id"]

    if user_id do
      user = CodeVault.Accounts.get_user(user_id)
      {:cont, assign(socket, :current_user, user)}
    else
      {:cont, assign(socket, :current_user, nil)}
    end
  end
end
