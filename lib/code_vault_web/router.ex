defmodule CodeVaultWeb.Router do
  use CodeVaultWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {CodeVaultWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug CodeVaultWeb.Plugs.Auth
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  # Public routes
  scope "/", CodeVaultWeb do
    pipe_through :browser

    get "/", PageController, :home
    get "/login", AuthController, :login
    post "/auth/login", AuthController, :login_submit
    get "/register", AuthController, :register
    post "/auth/register", AuthController, :register_submit
    delete "/auth/logout", AuthController, :logout
  end

  # GitHub OAuth
  scope "/auth", CodeVaultWeb do
    pipe_through :browser

    get "/:provider", AuthController, :request
    get "/:provider/callback", AuthController, :callback
  end

  # Authenticated LiveView routes
  live_session :authenticated,
    on_mount: {CodeVaultWeb.Plugs.OnMountAuth, :default} do
    scope "/", CodeVaultWeb do
      pipe_through :browser

      live "/dashboard", DashboardLive
      live "/snippets", SnippetsLive
      live "/snippets/new", SnippetEditorLive
      live "/snippets/:slug", SnippetShowLive
      live "/snippets/:slug/edit", SnippetEditorLive
      live "/collections", CollectionsLive
      live "/collections/:id", CollectionsLive
      live "/settings", SettingsLive
    end
  end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:code_vault, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: CodeVaultWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
