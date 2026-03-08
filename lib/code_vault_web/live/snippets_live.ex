defmodule CodeVaultWeb.SnippetsLive do
  use CodeVaultWeb, :live_view

  alias CodeVault.Snippets

  @impl true
  def mount(_params, _session, socket) do
    snippets = Snippets.list_user_snippets(socket.assigns.current_user.id)

    {:ok,
     assign(socket,
       page_title: "My Snippets",
       snippets: snippets,
       search: "",
       language_filter: nil,
       visibility_filter: nil
     )}
  end

  @impl true
  def handle_event("search", %{"search" => search}, socket) do
    snippets =
      Snippets.list_user_snippets(socket.assigns.current_user.id,
        search: search,
        language: socket.assigns.language_filter,
        visibility: socket.assigns.visibility_filter
      )

    {:noreply, assign(socket, snippets: snippets, search: search)}
  end

  @impl true
  def handle_event("filter_language", %{"language" => language}, socket) do
    lang = if language == "", do: nil, else: language

    snippets =
      Snippets.list_user_snippets(socket.assigns.current_user.id,
        search: socket.assigns.search,
        language: lang,
        visibility: socket.assigns.visibility_filter
      )

    {:noreply, assign(socket, snippets: snippets, language_filter: lang)}
  end

  @impl true
  def handle_event("filter_visibility", %{"visibility" => vis}, socket) do
    visibility = if vis == "", do: nil, else: String.to_existing_atom(vis)

    snippets =
      Snippets.list_user_snippets(socket.assigns.current_user.id,
        search: socket.assigns.search,
        language: socket.assigns.language_filter,
        visibility: visibility
      )

    {:noreply, assign(socket, snippets: snippets, visibility_filter: visibility)}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    snippet = Snippets.get_snippet!(id)

    if snippet.user_id == socket.assigns.current_user.id do
      {:ok, _} = Snippets.delete_snippet(snippet)
      snippets = Snippets.list_user_snippets(socket.assigns.current_user.id)
      {:noreply, assign(socket, snippets: snippets) |> put_flash(:info, "Snippet deleted.")}
    else
      {:noreply, put_flash(socket, :error, "Not authorized")}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="max-w-7xl mx-auto px-4 py-8">
      <div class="flex items-center justify-between mb-6">
        <h1 class="text-2xl font-bold text-white">My Snippets</h1>
        <.link
          navigate={~p"/snippets/new"}
          class="px-4 py-2 bg-emerald-600 hover:bg-emerald-500 text-white font-medium rounded-lg transition-colors"
        >
          New Snippet
        </.link>
      </div>
      
    <!-- Filters -->
      <div class="flex flex-wrap gap-4 mb-6">
        <form phx-change="search" class="flex-1 min-w-[200px]">
          <input
            type="text"
            name="search"
            value={@search}
            placeholder="Search snippets..."
            phx-debounce="300"
            class="w-full px-3 py-2 bg-zinc-900 border border-zinc-700 rounded-lg text-white placeholder-zinc-500 focus:outline-none focus:ring-2 focus:ring-emerald-500"
          />
        </form>
        <form phx-change="filter_language">
          <select
            name="language"
            class="px-3 py-2 bg-zinc-900 border border-zinc-700 rounded-lg text-white focus:outline-none focus:ring-2 focus:ring-emerald-500"
          >
            <option value="">All Languages</option>
            <option
              :for={lang <- CodeVault.Snippets.Snippet.supported_languages()}
              value={lang}
              selected={@language_filter == lang}
            >
              {lang}
            </option>
          </select>
        </form>
        <form phx-change="filter_visibility">
          <select
            name="visibility"
            class="px-3 py-2 bg-zinc-900 border border-zinc-700 rounded-lg text-white focus:outline-none focus:ring-2 focus:ring-emerald-500"
          >
            <option value="">All Visibility</option>
            <option value="public" selected={@visibility_filter == :public}>Public</option>
            <option value="private" selected={@visibility_filter == :private}>Private</option>
            <option value="unlisted" selected={@visibility_filter == :unlisted}>Unlisted</option>
          </select>
        </form>
      </div>
      
    <!-- Snippet List -->
      <%= if Enum.empty?(@snippets) do %>
        <div class="text-center py-16 bg-zinc-900 rounded-xl border border-zinc-800">
          <svg
            xmlns="http://www.w3.org/2000/svg"
            class="h-12 w-12 text-zinc-600 mx-auto mb-4"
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
          <p class="text-zinc-400 mb-4">No snippets found</p>
          <.link navigate={~p"/snippets/new"} class="text-emerald-400 hover:text-emerald-300">
            Create your first snippet
          </.link>
        </div>
      <% else %>
        <div class="space-y-3">
          <div
            :for={snippet <- @snippets}
            class="bg-zinc-900 rounded-xl border border-zinc-800 p-5 hover:border-zinc-700 transition-colors"
          >
            <div class="flex items-start justify-between">
              <div class="min-w-0 flex-1">
                <.link
                  navigate={~p"/snippets/#{snippet.slug}"}
                  class="text-lg font-medium text-white hover:text-emerald-400"
                >
                  {snippet.title}
                </.link>
                <p :if={snippet.description} class="text-sm text-zinc-400 mt-1 line-clamp-2">
                  {snippet.description}
                </p>
                <div class="flex items-center gap-2 mt-3">
                  <span class="text-xs px-2 py-0.5 bg-zinc-800 text-zinc-300 rounded border border-zinc-700">
                    {snippet.language}
                  </span>
                  <span class={"text-xs px-2 py-0.5 rounded #{visibility_class(snippet.visibility)}"}>
                    {snippet.visibility}
                  </span>
                  <span
                    :for={tag <- snippet.tags}
                    class="text-xs px-2 py-0.5 bg-emerald-900/30 text-emerald-400 rounded"
                  >
                    {tag.name}
                  </span>
                  <span class="text-xs text-zinc-500 ml-auto">
                    Updated {Calendar.strftime(snippet.updated_at, "%b %d, %Y")}
                  </span>
                </div>
              </div>
              <button
                phx-click="delete"
                phx-value-id={snippet.id}
                data-confirm="Are you sure you want to delete this snippet?"
                class="ml-4 p-2 text-zinc-500 hover:text-red-400 transition-colors"
              >
                <svg
                  xmlns="http://www.w3.org/2000/svg"
                  class="h-4 w-4"
                  fill="none"
                  viewBox="0 0 24 24"
                  stroke="currentColor"
                >
                  <path
                    stroke-linecap="round"
                    stroke-linejoin="round"
                    stroke-width="2"
                    d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"
                  />
                </svg>
              </button>
            </div>
          </div>
        </div>
      <% end %>
    </div>
    """
  end

  defp visibility_class(:public), do: "bg-emerald-900/30 text-emerald-400"
  defp visibility_class(:private), do: "bg-zinc-700/50 text-zinc-400"
  defp visibility_class(:unlisted), do: "bg-amber-900/30 text-amber-400"
  defp visibility_class(_), do: "bg-zinc-700/50 text-zinc-400"
end
