defmodule CodeVaultWeb.SnippetEditorLive do
  use CodeVaultWeb, :live_view

  alias CodeVault.Snippets
  alias CodeVault.Snippets.Snippet

  @impl true
  def mount(%{"slug" => slug}, _session, socket) do
    snippet = Snippets.get_snippet_by_slug!(slug)

    if Snippets.user_can_edit?(snippet, socket.assigns.current_user.id) do
      if connected?(socket) do
        CodeVaultWeb.Endpoint.subscribe("snippet:#{snippet.id}")

        CodeVaultWeb.Presence.track(
          self(),
          "snippet:#{snippet.id}",
          socket.assigns.current_user.id,
          %{
            name: socket.assigns.current_user.name,
            avatar_url: socket.assigns.current_user.avatar_url
          }
        )
      end

      presences = CodeVaultWeb.Presence.list("snippet:#{snippet.id}")

      {:ok,
       assign(socket,
         page_title: "Edit: #{snippet.title}",
         snippet: snippet,
         changeset: Snippet.changeset(snippet, %{}),
         tag_input: Enum.map_join(snippet.tags, ", ", & &1.name),
         presences: presences,
         saving: false,
         ai_analysis: nil,
         ai_loading: false
       )}
    else
      {:ok,
       socket
       |> put_flash(:error, "Not authorized to edit this snippet")
       |> redirect(to: ~p"/snippets")}
    end
  end

  def mount(%{"id" => "new"}, _session, socket) do
    {:ok,
     assign(socket,
       page_title: "New Snippet",
       snippet: nil,
       changeset: Snippet.changeset(%Snippet{}, %{}),
       tag_input: "",
       presences: %{},
       saving: false,
       ai_analysis: nil,
       ai_loading: false
     )}
  end

  def mount(_params, _session, socket) do
    {:ok,
     assign(socket,
       page_title: "New Snippet",
       snippet: nil,
       changeset: Snippet.changeset(%Snippet{}, %{}),
       tag_input: "",
       presences: %{},
       saving: false,
       ai_analysis: nil,
       ai_loading: false
     )}
  end

  @impl true
  def handle_event("save", %{"snippet" => params}, socket) do
    tags =
      params["tag_input"]
      |> String.split(",")
      |> Enum.map(&String.trim/1)
      |> Enum.reject(&(&1 == ""))

    params = Map.put(params, "tags", tags)

    result =
      if socket.assigns.snippet do
        Snippets.update_snippet(socket.assigns.snippet, params)
      else
        Snippets.create_snippet(socket.assigns.current_user.id, params)
      end

    case result do
      {:ok, snippet} ->
        if socket.assigns.snippet do
          CodeVaultWeb.Endpoint.broadcast("snippet:#{snippet.id}", "snippet_updated", %{})
        end

        {:noreply,
         socket
         |> put_flash(
           :info,
           if(socket.assigns.snippet, do: "Snippet updated!", else: "Snippet created!")
         )
         |> redirect(to: ~p"/snippets/#{snippet.slug}")}

      {:error, changeset} ->
        {:noreply, assign(socket, changeset: changeset)}
    end
  end

  @impl true
  def handle_event("validate", %{"snippet" => params}, socket) do
    changeset =
      (socket.assigns.snippet || %Snippet{})
      |> Snippet.changeset(params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, changeset: changeset, tag_input: params["tag_input"] || "")}
  end

  @impl true
  def handle_event("ai_analyze", _params, socket) do
    snippet = socket.assigns.snippet

    if snippet && snippet.code != "" do
      send(self(), {:run_ai_analysis, snippet.code, snippet.language})
      {:noreply, assign(socket, ai_loading: true)}
    else
      {:noreply, put_flash(socket, :error, "Save your snippet first to analyze it")}
    end
  end

  @impl true
  def handle_info({:run_ai_analysis, code, language}, socket) do
    case CodeVault.AI.analyze_code(code, language) do
      {:ok, analysis} ->
        {:noreply, assign(socket, ai_analysis: analysis, ai_loading: false)}

      {:error, reason} ->
        {:noreply,
         socket
         |> assign(ai_loading: false)
         |> put_flash(:error, "AI analysis failed: #{reason}")}
    end
  end

  @impl true
  def handle_info(%{event: "presence_diff"}, socket) do
    snippet = socket.assigns.snippet

    if snippet do
      presences = CodeVaultWeb.Presence.list("snippet:#{snippet.id}")
      {:noreply, assign(socket, presences: presences)}
    else
      {:noreply, socket}
    end
  end

  @impl true
  def handle_info(%{event: "snippet_updated"}, socket) do
    if socket.assigns.snippet do
      snippet = Snippets.get_snippet!(socket.assigns.snippet.id)

      {:noreply,
       assign(socket, snippet: snippet) |> put_flash(:info, "Snippet updated by another user")}
    else
      {:noreply, socket}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="max-w-6xl mx-auto px-4 py-8">
      <div class="flex items-center justify-between mb-6">
        <h1 class="text-2xl font-bold text-white">
          {if @snippet, do: "Edit Snippet", else: "New Snippet"}
        </h1>
        <div class="flex items-center gap-3">
          <!-- Presence indicators -->
          <div :if={map_size(@presences) > 1} class="flex -space-x-2">
            <div
              :for={{_id, %{metas: [meta | _]}} <- @presences}
              class="w-8 h-8 rounded-full bg-emerald-600 border-2 border-zinc-900 flex items-center justify-center text-xs text-white"
              title={meta.name}
            >
              {String.first(meta.name)}
            </div>
          </div>
          <.link navigate={~p"/snippets"} class="text-zinc-400 hover:text-white text-sm">
            Back to Snippets
          </.link>
        </div>
      </div>

      <.form :let={f} for={@changeset} phx-submit="save" phx-change="validate" class="space-y-6">
        <div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
          <!-- Main Editor -->
          <div class="lg:col-span-2 space-y-4">
            <div>
              <label class="block text-sm font-medium text-zinc-300 mb-1">Title</label>
              <input
                type="text"
                name="snippet[title]"
                value={Phoenix.HTML.Form.input_value(f, :title)}
                required
                class="w-full px-3 py-2 bg-zinc-900 border border-zinc-700 rounded-lg text-white focus:outline-none focus:ring-2 focus:ring-emerald-500"
                placeholder="My awesome snippet"
              />
              <p :for={{msg, _} <- f[:title].errors} class="mt-1 text-sm text-red-400">{msg}</p>
            </div>

            <div>
              <label class="block text-sm font-medium text-zinc-300 mb-1">Code</label>
              <textarea
                name="snippet[code]"
                rows="20"
                class="w-full px-3 py-2 bg-zinc-950 border border-zinc-700 rounded-lg text-emerald-300 font-mono text-sm focus:outline-none focus:ring-2 focus:ring-emerald-500 resize-y"
                placeholder="Paste your code here..."
                spellcheck="false"
              ><%= Phoenix.HTML.Form.input_value(f, :code) %></textarea>
              <p :for={{msg, _} <- f[:code].errors} class="mt-1 text-sm text-red-400">{msg}</p>
            </div>
          </div>
          
    <!-- Sidebar -->
          <div class="space-y-4">
            <div>
              <label class="block text-sm font-medium text-zinc-300 mb-1">Language</label>
              <select
                name="snippet[language]"
                class="w-full px-3 py-2 bg-zinc-900 border border-zinc-700 rounded-lg text-white focus:outline-none focus:ring-2 focus:ring-emerald-500"
              >
                <option
                  :for={lang <- Snippet.supported_languages()}
                  value={lang}
                  selected={Phoenix.HTML.Form.input_value(f, :language) == lang}
                >
                  {lang}
                </option>
              </select>
            </div>

            <div>
              <label class="block text-sm font-medium text-zinc-300 mb-1">Visibility</label>
              <select
                name="snippet[visibility]"
                class="w-full px-3 py-2 bg-zinc-900 border border-zinc-700 rounded-lg text-white focus:outline-none focus:ring-2 focus:ring-emerald-500"
              >
                <option
                  value="private"
                  selected={Phoenix.HTML.Form.input_value(f, :visibility) in [:private, "private"]}
                >
                  Private
                </option>
                <option
                  value="public"
                  selected={Phoenix.HTML.Form.input_value(f, :visibility) in [:public, "public"]}
                >
                  Public
                </option>
                <option
                  value="unlisted"
                  selected={Phoenix.HTML.Form.input_value(f, :visibility) in [:unlisted, "unlisted"]}
                >
                  Unlisted
                </option>
              </select>
            </div>

            <div>
              <label class="block text-sm font-medium text-zinc-300 mb-1">Description</label>
              <textarea
                name="snippet[description]"
                rows="3"
                class="w-full px-3 py-2 bg-zinc-900 border border-zinc-700 rounded-lg text-white focus:outline-none focus:ring-2 focus:ring-emerald-500 resize-none"
                placeholder="Optional description..."
              ><%= Phoenix.HTML.Form.input_value(f, :description) %></textarea>
            </div>

            <div>
              <label class="block text-sm font-medium text-zinc-300 mb-1">
                Tags (comma separated)
              </label>
              <input
                type="text"
                name="snippet[tag_input]"
                value={@tag_input}
                class="w-full px-3 py-2 bg-zinc-900 border border-zinc-700 rounded-lg text-white focus:outline-none focus:ring-2 focus:ring-emerald-500"
                placeholder="elixir, genserver, otp"
              />
            </div>

            <div :if={@snippet}>
              <label class="block text-sm font-medium text-zinc-300 mb-1">Change Message</label>
              <input
                type="text"
                name="snippet[change_message]"
                class="w-full px-3 py-2 bg-zinc-900 border border-zinc-700 rounded-lg text-white focus:outline-none focus:ring-2 focus:ring-emerald-500"
                placeholder="What changed?"
              />
            </div>

            <button
              type="submit"
              class="w-full py-2.5 bg-emerald-600 hover:bg-emerald-500 text-white font-medium rounded-lg transition-colors"
            >
              {if @snippet, do: "Update Snippet", else: "Create Snippet"}
            </button>
            
    <!-- AI Analysis -->
            <div :if={@snippet} class="border-t border-zinc-700 pt-4">
              <button
                type="button"
                phx-click="ai_analyze"
                disabled={@ai_loading}
                class="w-full py-2.5 bg-purple-600 hover:bg-purple-500 disabled:opacity-50 text-white font-medium rounded-lg transition-colors"
              >
                {if @ai_loading, do: "Analyzing...", else: "AI Code Analysis"}
              </button>

              <div
                :if={@ai_analysis}
                class="mt-4 p-4 bg-zinc-950 rounded-lg border border-purple-900/50"
              >
                <h3 class="text-sm font-semibold text-purple-400 mb-2">AI Analysis</h3>
                <div class="text-sm text-zinc-300 whitespace-pre-wrap">{@ai_analysis}</div>
              </div>
            </div>
          </div>
        </div>
      </.form>
    </div>
    """
  end
end
