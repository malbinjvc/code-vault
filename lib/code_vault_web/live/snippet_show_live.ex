defmodule CodeVaultWeb.SnippetShowLive do
  use CodeVaultWeb, :live_view

  alias CodeVault.Snippets

  @impl true
  def mount(%{"slug" => slug}, _session, socket) do
    snippet = Snippets.get_snippet_by_slug!(slug)

    if Snippets.user_can_view?(snippet, socket.assigns.current_user.id) do
      Snippets.increment_view_count(snippet)
      versions = Snippets.list_snippet_versions(snippet.id)
      collaborators = Snippets.list_collaborators(snippet.id)

      {:ok,
       assign(socket,
         page_title: snippet.title,
         snippet: snippet,
         versions: versions,
         collaborators: collaborators,
         show_versions: false,
         selected_version: nil
       )}
    else
      {:ok,
       socket
       |> put_flash(:error, "Not authorized to view this snippet")
       |> redirect(to: ~p"/snippets")}
    end
  end

  @impl true
  def handle_event("toggle_versions", _params, socket) do
    {:noreply, assign(socket, show_versions: !socket.assigns.show_versions)}
  end

  @impl true
  def handle_event("select_version", %{"id" => id}, socket) do
    version = Enum.find(socket.assigns.versions, &(&1.id == id))
    {:noreply, assign(socket, selected_version: version)}
  end

  @impl true
  def handle_event("clear_version", _params, socket) do
    {:noreply, assign(socket, selected_version: nil)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="max-w-6xl mx-auto px-4 py-8">
      <!-- Header -->
      <div class="flex items-start justify-between mb-6">
        <div>
          <h1 class="text-2xl font-bold text-white">{@snippet.title}</h1>
          <div class="flex items-center gap-3 mt-2">
            <span class="text-sm text-zinc-400">by {@snippet.user.name}</span>
            <span class={"text-xs px-2 py-0.5 rounded #{visibility_class(@snippet.visibility)}"}>
              {@snippet.visibility}
            </span>
            <span class="text-xs px-2 py-0.5 bg-zinc-800 text-zinc-300 rounded border border-zinc-700">
              {@snippet.language}
            </span>
            <span class="text-xs text-zinc-500">{@snippet.view_count} views</span>
          </div>
          <p :if={@snippet.description} class="text-sm text-zinc-400 mt-2">{@snippet.description}</p>
          <div :if={length(@snippet.tags) > 0} class="flex gap-2 mt-2">
            <span
              :for={tag <- @snippet.tags}
              class="text-xs px-2 py-0.5 bg-emerald-900/30 text-emerald-400 rounded"
            >
              {tag.name}
            </span>
          </div>
        </div>
        <div class="flex gap-2">
          <.link
            :if={Snippets.user_can_edit?(@snippet, @current_user.id)}
            navigate={~p"/snippets/#{@snippet.slug}/edit"}
            class="px-3 py-1.5 bg-zinc-800 hover:bg-zinc-700 text-white text-sm rounded-lg border border-zinc-700 transition-colors"
          >
            Edit
          </.link>
          <button
            phx-click="toggle_versions"
            class="px-3 py-1.5 bg-zinc-800 hover:bg-zinc-700 text-white text-sm rounded-lg border border-zinc-700 transition-colors"
          >
            {if @show_versions, do: "Hide", else: "Show"} History ({length(@versions)})
          </button>
        </div>
      </div>

      <div class="grid grid-cols-1 lg:grid-cols-4 gap-6">
        <!-- Code -->
        <div class="lg:col-span-3">
          <div class="bg-zinc-950 rounded-xl border border-zinc-800 overflow-hidden">
            <div class="flex items-center justify-between px-4 py-2 bg-zinc-900 border-b border-zinc-800">
              <span class="text-sm text-zinc-400">
                {if @selected_version,
                  do: "Version #{@selected_version.version_number}",
                  else: "Current"}
              </span>
              <button
                :if={@selected_version}
                phx-click="clear_version"
                class="text-xs text-emerald-400 hover:text-emerald-300"
              >
                Show current
              </button>
            </div>
            <pre class="p-4 overflow-x-auto"><code class="text-sm text-emerald-300 font-mono"><%= if @selected_version, do: @selected_version.code, else: @snippet.code %></code></pre>
          </div>
        </div>
        
    <!-- Sidebar -->
        <div class="space-y-4">
          <!-- Version History -->
          <div :if={@show_versions} class="bg-zinc-900 rounded-xl border border-zinc-800 p-4">
            <h3 class="text-sm font-semibold text-white mb-3">Version History</h3>
            <div class="space-y-2 max-h-64 overflow-y-auto">
              <button
                :for={version <- @versions}
                phx-click="select_version"
                phx-value-id={version.id}
                class={"w-full text-left p-2 rounded-lg text-sm transition-colors #{if @selected_version && @selected_version.id == version.id, do: "bg-emerald-900/30 border border-emerald-800", else: "hover:bg-zinc-800"}"}
              >
                <div class="text-zinc-300 font-medium">v{version.version_number}</div>
                <div :if={version.change_message} class="text-zinc-500 text-xs mt-0.5">
                  {version.change_message}
                </div>
                <div class="text-zinc-600 text-xs mt-0.5">
                  {Calendar.strftime(version.inserted_at, "%b %d, %H:%M")}
                </div>
              </button>
            </div>
          </div>
          
    <!-- Collaborators -->
          <div
            :if={length(@collaborators) > 0}
            class="bg-zinc-900 rounded-xl border border-zinc-800 p-4"
          >
            <h3 class="text-sm font-semibold text-white mb-3">Collaborators</h3>
            <div class="space-y-2">
              <div :for={collab <- @collaborators} class="flex items-center gap-2 text-sm">
                <div class="w-6 h-6 rounded-full bg-emerald-600 flex items-center justify-center text-xs text-white">
                  {String.first(collab.user.name)}
                </div>
                <span class="text-zinc-300">{collab.user.name}</span>
                <span class="text-xs text-zinc-500 ml-auto">{collab.role}</span>
              </div>
            </div>
          </div>
          
    <!-- Info -->
          <div class="bg-zinc-900 rounded-xl border border-zinc-800 p-4">
            <h3 class="text-sm font-semibold text-white mb-3">Info</h3>
            <div class="space-y-2 text-sm">
              <div class="flex justify-between">
                <span class="text-zinc-500">Created</span>
                <span class="text-zinc-300">
                  {Calendar.strftime(@snippet.inserted_at, "%b %d, %Y")}
                </span>
              </div>
              <div class="flex justify-between">
                <span class="text-zinc-500">Updated</span>
                <span class="text-zinc-300">
                  {Calendar.strftime(@snippet.updated_at, "%b %d, %Y")}
                </span>
              </div>
              <div :if={@snippet.collection} class="flex justify-between">
                <span class="text-zinc-500">Collection</span>
                <span class="text-zinc-300">{@snippet.collection.name}</span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
    """
  end

  defp visibility_class(:public), do: "bg-emerald-900/30 text-emerald-400"
  defp visibility_class(:private), do: "bg-zinc-700/50 text-zinc-400"
  defp visibility_class(:unlisted), do: "bg-amber-900/30 text-amber-400"
  defp visibility_class(_), do: "bg-zinc-700/50 text-zinc-400"
end
