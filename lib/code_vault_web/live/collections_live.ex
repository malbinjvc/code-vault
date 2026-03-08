defmodule CodeVaultWeb.CollectionsLive do
  use CodeVaultWeb, :live_view

  alias CodeVault.Snippets

  @impl true
  def mount(_params, _session, socket) do
    collections = Snippets.list_user_collections(socket.assigns.current_user.id)

    {:ok,
     assign(socket,
       page_title: "Collections",
       collections: collections,
       show_form: false,
       editing: nil,
       form_name: "",
       form_description: "",
       form_is_public: false
     )}
  end

  @impl true
  def handle_event("toggle_form", _params, socket) do
    {:noreply,
     assign(socket,
       show_form: !socket.assigns.show_form,
       editing: nil,
       form_name: "",
       form_description: "",
       form_is_public: false
     )}
  end

  @impl true
  def handle_event("edit", %{"id" => id}, socket) do
    collection = Snippets.get_collection!(id)

    {:noreply,
     assign(socket,
       show_form: true,
       editing: collection,
       form_name: collection.name,
       form_description: collection.description || "",
       form_is_public: collection.is_public
     )}
  end

  @impl true
  def handle_event(
        "save",
        %{"name" => name, "description" => desc, "is_public" => is_public},
        socket
      ) do
    attrs = %{name: name, description: desc, is_public: is_public == "true"}

    result =
      if socket.assigns.editing do
        Snippets.update_collection(socket.assigns.editing, attrs)
      else
        Snippets.create_collection(socket.assigns.current_user.id, attrs)
      end

    case result do
      {:ok, _} ->
        collections = Snippets.list_user_collections(socket.assigns.current_user.id)

        {:noreply,
         socket
         |> assign(collections: collections, show_form: false, editing: nil)
         |> put_flash(
           :info,
           if(socket.assigns.editing, do: "Collection updated!", else: "Collection created!")
         )}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Failed to save collection")}
    end
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    collection = Snippets.get_collection!(id)

    if collection.user_id == socket.assigns.current_user.id do
      {:ok, _} = Snippets.delete_collection(collection)
      collections = Snippets.list_user_collections(socket.assigns.current_user.id)

      {:noreply,
       assign(socket, collections: collections) |> put_flash(:info, "Collection deleted.")}
    else
      {:noreply, put_flash(socket, :error, "Not authorized")}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="max-w-5xl mx-auto px-4 py-8">
      <div class="flex items-center justify-between mb-6">
        <h1 class="text-2xl font-bold text-white">Collections</h1>
        <button
          phx-click="toggle_form"
          class="px-4 py-2 bg-emerald-600 hover:bg-emerald-500 text-white font-medium rounded-lg transition-colors"
        >
          {if @show_form, do: "Cancel", else: "New Collection"}
        </button>
      </div>
      
    <!-- Create/Edit Form -->
      <div :if={@show_form} class="bg-zinc-900 rounded-xl border border-zinc-800 p-6 mb-6">
        <h2 class="text-lg font-semibold text-white mb-4">
          {if @editing, do: "Edit Collection", else: "New Collection"}
        </h2>
        <form phx-submit="save" class="space-y-4">
          <div>
            <label class="block text-sm font-medium text-zinc-300 mb-1">Name</label>
            <input
              type="text"
              name="name"
              value={@form_name}
              required
              class="w-full px-3 py-2 bg-zinc-800 border border-zinc-700 rounded-lg text-white focus:outline-none focus:ring-2 focus:ring-emerald-500"
            />
          </div>
          <div>
            <label class="block text-sm font-medium text-zinc-300 mb-1">Description</label>
            <textarea
              name="description"
              rows="2"
              class="w-full px-3 py-2 bg-zinc-800 border border-zinc-700 rounded-lg text-white focus:outline-none focus:ring-2 focus:ring-emerald-500 resize-none"
            ><%= @form_description %></textarea>
          </div>
          <div class="flex items-center gap-2">
            <input type="hidden" name="is_public" value="false" />
            <input
              type="checkbox"
              name="is_public"
              value="true"
              checked={@form_is_public}
              class="rounded bg-zinc-800 border-zinc-600 text-emerald-600 focus:ring-emerald-500"
            />
            <label class="text-sm text-zinc-300">Make this collection public</label>
          </div>
          <button
            type="submit"
            class="px-4 py-2 bg-emerald-600 hover:bg-emerald-500 text-white font-medium rounded-lg transition-colors"
          >
            {if @editing, do: "Update", else: "Create"}
          </button>
        </form>
      </div>
      
    <!-- Collections List -->
      <%= if Enum.empty?(@collections) do %>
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
              d="M3 7v10a2 2 0 002 2h14a2 2 0 002-2V9a2 2 0 00-2-2h-6l-2-2H5a2 2 0 00-2 2z"
            />
          </svg>
          <p class="text-zinc-400">No collections yet. Create one to organize your snippets!</p>
        </div>
      <% else %>
        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div
            :for={collection <- @collections}
            class="bg-zinc-900 rounded-xl border border-zinc-800 p-5 hover:border-zinc-700 transition-colors"
          >
            <div class="flex items-start justify-between">
              <div>
                <.link
                  navigate={~p"/collections/#{collection.id}"}
                  class="text-lg font-medium text-white hover:text-emerald-400"
                >
                  {collection.name}
                </.link>
                <p :if={collection.description} class="text-sm text-zinc-400 mt-1">
                  {collection.description}
                </p>
              </div>
              <div class="flex gap-1">
                <button
                  phx-click="edit"
                  phx-value-id={collection.id}
                  class="p-1.5 text-zinc-500 hover:text-white transition-colors"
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
                      d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z"
                    />
                  </svg>
                </button>
                <button
                  phx-click="delete"
                  phx-value-id={collection.id}
                  data-confirm="Delete this collection? Snippets will be unlinked, not deleted."
                  class="p-1.5 text-zinc-500 hover:text-red-400 transition-colors"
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
            <div class="flex items-center gap-3 mt-3 text-sm text-zinc-500">
              <span>{collection.snippet_count} snippets</span>
              <span
                :if={collection.is_public}
                class="text-xs px-2 py-0.5 bg-emerald-900/30 text-emerald-400 rounded"
              >
                Public
              </span>
            </div>
          </div>
        </div>
      <% end %>
    </div>
    """
  end
end
