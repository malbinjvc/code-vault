defmodule CodeVaultWeb.Layouts do
  use CodeVaultWeb, :html

  embed_templates "layouts/*"

  attr :flash, :map, required: true
  attr :current_scope, :map, default: nil
  slot :inner_block, required: true

  def app(assigns) do
    ~H"""
    <div class="min-h-screen flex">
      <!-- Sidebar -->
      <aside
        :if={assigns[:current_user]}
        class="w-64 bg-zinc-900 border-r border-zinc-800 flex flex-col"
      >
        <div class="p-6">
          <.link navigate="/dashboard" class="text-xl font-bold text-emerald-400">
            CodeVault
          </.link>
        </div>
        <nav class="flex-1 px-4 space-y-1">
          <.nav_link href={~p"/dashboard"} icon="dashboard">Dashboard</.nav_link>
          <.nav_link href={~p"/snippets"} icon="code">Snippets</.nav_link>
          <.nav_link href={~p"/snippets/new"} icon="plus">New Snippet</.nav_link>
          <.nav_link href={~p"/collections"} icon="folder">Collections</.nav_link>
          <.nav_link href={~p"/settings"} icon="settings">Settings</.nav_link>
        </nav>
        <div class="p-4 border-t border-zinc-800">
          <div class="flex items-center gap-3">
            <div class="w-8 h-8 rounded-full bg-emerald-600 flex items-center justify-center text-sm font-medium text-white">
              {String.first(assigns[:current_user].name)}
            </div>
            <div class="min-w-0 flex-1">
              <p class="text-sm text-white truncate">{assigns[:current_user].name}</p>
              <p class="text-xs text-zinc-500 truncate">{assigns[:current_user].email}</p>
            </div>
          </div>
          <.link
            href={~p"/auth/logout"}
            method="delete"
            class="block mt-3 text-sm text-zinc-400 hover:text-red-400 transition-colors"
          >
            Sign out
          </.link>
        </div>
      </aside>
      
    <!-- Main Content -->
      <main class="flex-1 overflow-y-auto">
        {render_slot(@inner_block)}
      </main>
    </div>

    <.flash_group flash={@flash} />
    """
  end

  defp nav_link(assigns) do
    ~H"""
    <.link
      navigate={@href}
      class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm text-zinc-300 hover:text-white hover:bg-zinc-800 transition-colors"
    >
      <.nav_icon name={@icon} />
      {render_slot(@inner_block)}
    </.link>
    """
  end

  defp nav_icon(%{name: "dashboard"} = assigns) do
    ~H"""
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
        d="M4 6a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2H6a2 2 0 01-2-2V6zM14 6a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2h-2a2 2 0 01-2-2V6zM4 16a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2H6a2 2 0 01-2-2v-2zM14 16a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2h-2a2 2 0 01-2-2v-2z"
      />
    </svg>
    """
  end

  defp nav_icon(%{name: "code"} = assigns) do
    ~H"""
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
        d="M10 20l4-16m4 4l4 4-4 4M6 16l-4-4 4-4"
      />
    </svg>
    """
  end

  defp nav_icon(%{name: "plus"} = assigns) do
    ~H"""
    <svg
      xmlns="http://www.w3.org/2000/svg"
      class="h-4 w-4"
      fill="none"
      viewBox="0 0 24 24"
      stroke="currentColor"
    >
      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4" />
    </svg>
    """
  end

  defp nav_icon(%{name: "folder"} = assigns) do
    ~H"""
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
        d="M3 7v10a2 2 0 002 2h14a2 2 0 002-2V9a2 2 0 00-2-2h-6l-2-2H5a2 2 0 00-2 2z"
      />
    </svg>
    """
  end

  defp nav_icon(%{name: "settings"} = assigns) do
    ~H"""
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
        d="M10.325 4.317c.426-1.756 2.924-1.756 3.35 0a1.724 1.724 0 002.573 1.066c1.543-.94 3.31.826 2.37 2.37a1.724 1.724 0 001.066 2.573c1.756.426 1.756 2.924 0 3.35a1.724 1.724 0 00-1.066 2.573c.94 1.543-.826 3.31-2.37 2.37a1.724 1.724 0 00-2.573 1.066c-.426 1.756-2.924 1.756-3.35 0a1.724 1.724 0 00-2.573-1.066c-1.543.94-3.31-.826-2.37-2.37a1.724 1.724 0 00-1.066-2.573c-1.756-.426-1.756-2.924 0-3.35a1.724 1.724 0 001.066-2.573c-.94-1.543.826-3.31 2.37-2.37.996.608 2.296.07 2.572-1.065z"
      />
      <path
        stroke-linecap="round"
        stroke-linejoin="round"
        stroke-width="2"
        d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"
      />
    </svg>
    """
  end

  defp nav_icon(assigns) do
    ~H"""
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
        d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"
      />
    </svg>
    """
  end

  attr :flash, :map, required: true
  attr :id, :string, default: "flash-group"

  def flash_group(assigns) do
    ~H"""
    <div id={@id} class="fixed top-4 right-4 z-50 space-y-2" aria-live="polite">
      <.flash_msg kind={:info} flash={@flash} />
      <.flash_msg kind={:error} flash={@flash} />
    </div>
    """
  end

  attr :kind, :atom, required: true
  attr :flash, :map, required: true
  attr :rest, :global

  defp flash_msg(assigns) do
    msg = Phoenix.Flash.get(assigns.flash, assigns.kind)
    assigns = assign(assigns, :msg, msg)

    ~H"""
    <div
      :if={@msg}
      class={"px-4 py-3 rounded-lg border text-sm #{if @kind == :info, do: "bg-emerald-900/30 border-emerald-800 text-emerald-300", else: "bg-red-900/30 border-red-800 text-red-300"}"}
      {@rest}
    >
      {@msg}
    </div>
    """
  end
end
