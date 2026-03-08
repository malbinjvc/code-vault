defmodule CodeVaultWeb.SettingsLive do
  use CodeVaultWeb, :live_view

  alias CodeVault.Accounts

  @impl true
  def mount(_params, _session, socket) do
    user = socket.assigns.current_user
    stats = Accounts.get_user_stats(user.id)

    {:ok,
     assign(socket,
       page_title: "Settings",
       stats: stats,
       name: user.name,
       saved: false
     )}
  end

  @impl true
  def handle_event("save_profile", %{"name" => name}, socket) do
    case Accounts.update_user_profile(socket.assigns.current_user, %{name: name}) do
      {:ok, user} ->
        {:noreply,
         socket
         |> assign(current_user: user, name: user.name, saved: true)
         |> put_flash(:info, "Profile updated!")}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Failed to update profile")}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="max-w-3xl mx-auto px-4 py-8">
      <h1 class="text-2xl font-bold text-white mb-8">Settings</h1>
      
    <!-- Profile -->
      <div class="bg-zinc-900 rounded-xl border border-zinc-800 p-6 mb-6">
        <h2 class="text-lg font-semibold text-white mb-4">Profile</h2>
        <form phx-submit="save_profile" class="space-y-4">
          <div>
            <label class="block text-sm font-medium text-zinc-300 mb-1">Name</label>
            <input
              type="text"
              name="name"
              value={@name}
              required
              class="w-full px-3 py-2 bg-zinc-800 border border-zinc-700 rounded-lg text-white focus:outline-none focus:ring-2 focus:ring-emerald-500"
            />
          </div>
          <div>
            <label class="block text-sm font-medium text-zinc-300 mb-1">Email</label>
            <input
              type="email"
              value={@current_user.email}
              disabled
              class="w-full px-3 py-2 bg-zinc-800/50 border border-zinc-700 rounded-lg text-zinc-400 cursor-not-allowed"
            />
          </div>
          <button
            type="submit"
            class="px-4 py-2 bg-emerald-600 hover:bg-emerald-500 text-white font-medium rounded-lg transition-colors"
          >
            Save Changes
          </button>
        </form>
      </div>
      
    <!-- Account Stats -->
      <div class="bg-zinc-900 rounded-xl border border-zinc-800 p-6 mb-6">
        <h2 class="text-lg font-semibold text-white mb-4">Account Stats</h2>
        <div class="grid grid-cols-2 gap-4">
          <div class="bg-zinc-800/50 rounded-lg p-4">
            <p class="text-2xl font-bold text-white">{@stats.snippets}</p>
            <p class="text-sm text-zinc-400">Snippets</p>
          </div>
          <div class="bg-zinc-800/50 rounded-lg p-4">
            <p class="text-2xl font-bold text-white">{@stats.collections}</p>
            <p class="text-sm text-zinc-400">Collections</p>
          </div>
        </div>
      </div>
      
    <!-- Connected Accounts -->
      <div class="bg-zinc-900 rounded-xl border border-zinc-800 p-6 mb-6">
        <h2 class="text-lg font-semibold text-white mb-4">Connected Accounts</h2>
        <div class="flex items-center justify-between p-3 bg-zinc-800/50 rounded-lg">
          <div class="flex items-center gap-3">
            <svg class="w-5 h-5 text-white" fill="currentColor" viewBox="0 0 24 24">
              <path d="M12 0c-6.626 0-12 5.373-12 12 0 5.302 3.438 9.8 8.207 11.387.599.111.793-.261.793-.577v-2.234c-3.338.726-4.033-1.416-4.033-1.416-.546-1.387-1.333-1.756-1.333-1.756-1.089-.745.083-.729.083-.729 1.205.084 1.839 1.237 1.839 1.237 1.07 1.834 2.807 1.304 3.492.997.107-.775.418-1.305.762-1.604-2.665-.305-5.467-1.334-5.467-5.931 0-1.311.469-2.381 1.236-3.221-.124-.303-.535-1.524.117-3.176 0 0 1.008-.322 3.301 1.23.957-.266 1.983-.399 3.003-.404 1.02.005 2.047.138 3.006.404 2.291-1.552 3.297-1.23 3.297-1.23.653 1.653.242 2.874.118 3.176.77.84 1.235 1.911 1.235 3.221 0 4.609-2.807 5.624-5.479 5.921.43.372.823 1.102.823 2.222v3.293c0 .319.192.694.801.576 4.765-1.589 8.199-6.086 8.199-11.386 0-6.627-5.373-12-12-12z" />
            </svg>
            <div>
              <p class="text-sm text-white">GitHub</p>
              <p :if={@current_user.github_username} class="text-xs text-zinc-400">
                @{@current_user.github_username}
              </p>
            </div>
          </div>
          <%= if @current_user.github_id do %>
            <span class="text-xs px-2 py-1 bg-emerald-900/30 text-emerald-400 rounded">
              Connected
            </span>
          <% else %>
            <a
              href={~p"/auth/github"}
              class="text-xs px-3 py-1.5 bg-zinc-700 hover:bg-zinc-600 text-white rounded transition-colors"
            >
              Connect
            </a>
          <% end %>
        </div>
      </div>
      
    <!-- Danger Zone -->
      <div class="bg-zinc-900 rounded-xl border border-red-900/50 p-6">
        <h2 class="text-lg font-semibold text-red-400 mb-4">Danger Zone</h2>
        <div class="flex items-center justify-between">
          <div>
            <p class="text-sm text-white">Delete Account</p>
            <p class="text-xs text-zinc-400">Permanently delete your account and all data</p>
          </div>
          <button
            disabled
            class="px-3 py-1.5 bg-red-900/30 text-red-400 text-sm rounded-lg border border-red-900/50 cursor-not-allowed opacity-50"
          >
            Delete Account
          </button>
        </div>
      </div>
    </div>
    """
  end
end
