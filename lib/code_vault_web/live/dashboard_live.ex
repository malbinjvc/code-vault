defmodule CodeVaultWeb.DashboardLive do
  use CodeVaultWeb, :live_view

  alias CodeVault.Snippets

  @impl true
  def mount(_params, _session, socket) do
    stats = Snippets.dashboard_stats(socket.assigns.current_user.id)
    popular_tags = Snippets.list_popular_tags(10)

    {:ok,
     assign(socket,
       page_title: "Dashboard",
       stats: stats,
       popular_tags: popular_tags
     )}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="max-w-7xl mx-auto px-4 py-8">
      <div class="mb-8">
        <h1 class="text-2xl font-bold text-white">
          Welcome back, {@current_user.name}
        </h1>
        <p class="text-zinc-400 mt-1">Here's an overview of your code vault</p>
      </div>
      
    <!-- Stats Cards -->
      <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 mb-8">
        <.stat_card title="Total Snippets" value={@stats.total_snippets} icon="code" />
        <.stat_card title="Public Snippets" value={@stats.public_snippets} icon="globe" />
        <.stat_card title="Collections" value={@stats.total_collections} icon="folder" />
        <.stat_card title="Total Views" value={@stats.total_views} icon="eye" />
      </div>

      <div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <!-- Recent Snippets -->
        <div class="lg:col-span-2">
          <div class="bg-zinc-900 rounded-xl border border-zinc-800 p-6">
            <div class="flex items-center justify-between mb-4">
              <h2 class="text-lg font-semibold text-white">Recent Snippets</h2>
              <.link
                navigate={~p"/snippets/new"}
                class="text-sm text-emerald-400 hover:text-emerald-300"
              >
                New Snippet
              </.link>
            </div>
            <%= if Enum.empty?(@stats.recent_snippets) do %>
              <p class="text-zinc-500 text-center py-8">No snippets yet. Create your first one!</p>
            <% else %>
              <div class="space-y-3">
                <div
                  :for={snippet <- @stats.recent_snippets}
                  class="flex items-center justify-between p-3 bg-zinc-800/50 rounded-lg hover:bg-zinc-800 transition-colors"
                >
                  <div class="min-w-0 flex-1">
                    <.link
                      navigate={~p"/snippets/#{snippet.slug}"}
                      class="text-white font-medium hover:text-emerald-400 truncate block"
                    >
                      {snippet.title}
                    </.link>
                    <div class="flex items-center gap-2 mt-1">
                      <span class="text-xs px-2 py-0.5 bg-zinc-700 text-zinc-300 rounded">
                        {snippet.language}
                      </span>
                      <span
                        :for={tag <- Enum.take(snippet.tags, 2)}
                        class="text-xs px-2 py-0.5 bg-emerald-900/30 text-emerald-400 rounded"
                      >
                        {tag.name}
                      </span>
                    </div>
                  </div>
                  <span class="text-xs text-zinc-500 ml-4 whitespace-nowrap">
                    {Calendar.strftime(snippet.updated_at, "%b %d")}
                  </span>
                </div>
              </div>
            <% end %>
          </div>
        </div>
        
    <!-- Sidebar -->
        <div class="space-y-6">
          <!-- Languages -->
          <div class="bg-zinc-900 rounded-xl border border-zinc-800 p-6">
            <h2 class="text-lg font-semibold text-white mb-4">Languages</h2>
            <%= if Enum.empty?(@stats.languages) do %>
              <p class="text-zinc-500 text-sm">No snippets yet</p>
            <% else %>
              <div class="space-y-2">
                <div :for={lang <- @stats.languages} class="flex items-center justify-between">
                  <span class="text-sm text-zinc-300">{lang.language}</span>
                  <span class="text-sm text-zinc-500">{lang.count}</span>
                </div>
              </div>
            <% end %>
          </div>
          
    <!-- Popular Tags -->
          <div class="bg-zinc-900 rounded-xl border border-zinc-800 p-6">
            <h2 class="text-lg font-semibold text-white mb-4">Popular Tags</h2>
            <%= if Enum.empty?(@popular_tags) do %>
              <p class="text-zinc-500 text-sm">No tags yet</p>
            <% else %>
              <div class="flex flex-wrap gap-2">
                <span
                  :for={tag <- @popular_tags}
                  class="text-xs px-2 py-1 bg-zinc-800 text-zinc-300 rounded-full border border-zinc-700"
                >
                  {tag.name} ({tag.count})
                </span>
              </div>
            <% end %>
          </div>
        </div>
      </div>
    </div>
    """
  end

  defp stat_card(assigns) do
    ~H"""
    <div class="bg-zinc-900 rounded-xl border border-zinc-800 p-5">
      <div class="flex items-center justify-between">
        <p class="text-sm text-zinc-400">{@title}</p>
        <span class="text-zinc-600">
          <.stat_icon name={@icon} />
        </span>
      </div>
      <p class="text-2xl font-bold text-white mt-2">{@value}</p>
    </div>
    """
  end

  defp stat_icon(%{name: "code"} = assigns) do
    ~H"""
    <svg
      xmlns="http://www.w3.org/2000/svg"
      class="h-5 w-5"
      fill="none"
      viewBox="0 0 24 24"
      stroke="currentColor"
    >
      <path
        stroke-linecap="round"
        stroke-linejoin="round"
        stroke-width="2"
        d="M10 20l4-16m4 4l4 4-4 4M6 16l-4-4 4-4"
      />
    </svg>
    """
  end

  defp stat_icon(%{name: "globe"} = assigns) do
    ~H"""
    <svg
      xmlns="http://www.w3.org/2000/svg"
      class="h-5 w-5"
      fill="none"
      viewBox="0 0 24 24"
      stroke="currentColor"
    >
      <path
        stroke-linecap="round"
        stroke-linejoin="round"
        stroke-width="2"
        d="M3.055 11H5a2 2 0 012 2v1a2 2 0 002 2 2 2 0 012 2v2.945M8 3.935V5.5A2.5 2.5 0 0010.5 8h.5a2 2 0 012 2 2 2 0 104 0 2 2 0 012-2h1.064M15 20.488V18a2 2 0 012-2h3.064M21 12a9 9 0 11-18 0 9 9 0 0118 0z"
      />
    </svg>
    """
  end

  defp stat_icon(%{name: "folder"} = assigns) do
    ~H"""
    <svg
      xmlns="http://www.w3.org/2000/svg"
      class="h-5 w-5"
      fill="none"
      viewBox="0 0 24 24"
      stroke="currentColor"
    >
      <path
        stroke-linecap="round"
        stroke-linejoin="round"
        stroke-width="2"
        d="M3 7v10a2 2 0 002 2h14a2 2 0 002-2V9a2 2 0 00-2-2h-6l-2-2H5a2 2 0 00-2 2z"
      />
    </svg>
    """
  end

  defp stat_icon(%{name: "eye"} = assigns) do
    ~H"""
    <svg
      xmlns="http://www.w3.org/2000/svg"
      class="h-5 w-5"
      fill="none"
      viewBox="0 0 24 24"
      stroke="currentColor"
    >
      <path
        stroke-linecap="round"
        stroke-linejoin="round"
        stroke-width="2"
        d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"
      />
      <path
        stroke-linecap="round"
        stroke-linejoin="round"
        stroke-width="2"
        d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"
      />
    </svg>
    """
  end

  defp stat_icon(assigns) do
    ~H"""
    <svg
      xmlns="http://www.w3.org/2000/svg"
      class="h-5 w-5"
      fill="none"
      viewBox="0 0 24 24"
      stroke="currentColor"
    >
      <path
        stroke-linecap="round"
        stroke-linejoin="round"
        stroke-width="2"
        d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"
      />
    </svg>
    """
  end
end
