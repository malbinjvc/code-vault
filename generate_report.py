#!/usr/bin/env python3
"""Generate CodeVault Project Report PDF using fpdf2."""

from fpdf import FPDF, XPos, YPos
import os


class ProjectReport(FPDF):
    def header(self):
        self.set_font("Helvetica", "B", 10)
        self.set_text_color(100, 100, 100)
        self.cell(0, 8, "CodeVault - Project Report", new_x=XPos.LMARGIN, new_y=YPos.NEXT, align="R")
        self.line(10, self.get_y(), 200, self.get_y())
        self.ln(4)

    def footer(self):
        self.set_y(-15)
        self.set_font("Helvetica", "I", 8)
        self.set_text_color(128, 128, 128)
        self.cell(0, 10, f"Page {self.page_no()}/{{nb}}", align="C")

    def section_title(self, title):
        self.set_font("Helvetica", "B", 14)
        self.set_text_color(30, 60, 120)
        self.cell(0, 10, title, new_x=XPos.LMARGIN, new_y=YPos.NEXT)
        self.line(10, self.get_y(), 200, self.get_y())
        self.ln(4)

    def subsection(self, title):
        self.set_font("Helvetica", "B", 11)
        self.set_text_color(50, 50, 50)
        self.cell(0, 8, title, new_x=XPos.LMARGIN, new_y=YPos.NEXT)
        self.ln(2)

    def body_text(self, text):
        self.set_font("Helvetica", "", 10)
        self.set_text_color(40, 40, 40)
        self.multi_cell(0, 5.5, text)
        self.ln(2)

    def bullet(self, text):
        self.set_font("Helvetica", "", 10)
        self.set_text_color(40, 40, 40)
        self.set_x(self.l_margin)
        self.multi_cell(w=0, h=5.5, text="  - " + text, new_x=XPos.LMARGIN, new_y=YPos.NEXT)

    def table_row(self, col1, col2, bold=False):
        style = "B" if bold else ""
        self.set_font("Helvetica", style, 10)
        if bold:
            self.set_fill_color(230, 235, 245)
            self.set_text_color(30, 60, 120)
        else:
            self.set_fill_color(255, 255, 255)
            self.set_text_color(40, 40, 40)
        self.cell(55, 7, col1, border=1, fill=True)
        self.cell(0, 7, col2, border=1, fill=True, new_x=XPos.LMARGIN, new_y=YPos.NEXT)


def main():
    pdf = ProjectReport()
    pdf.alias_nb_pages()
    pdf.set_auto_page_break(auto=True, margin=20)

    # -- Page 1: Title --
    pdf.add_page()
    pdf.ln(40)
    pdf.set_font("Helvetica", "B", 32)
    pdf.set_text_color(30, 60, 120)
    pdf.cell(0, 15, "CodeVault", new_x=XPos.LMARGIN, new_y=YPos.NEXT, align="C")
    pdf.set_font("Helvetica", "", 16)
    pdf.set_text_color(80, 80, 80)
    pdf.cell(0, 10, "Collaborative Code Snippet Manager", new_x=XPos.LMARGIN, new_y=YPos.NEXT, align="C")
    pdf.ln(10)
    pdf.set_font("Helvetica", "", 12)
    pdf.cell(0, 8, "Project Report", new_x=XPos.LMARGIN, new_y=YPos.NEXT, align="C")
    pdf.cell(0, 8, "March 2026", new_x=XPos.LMARGIN, new_y=YPos.NEXT, align="C")
    pdf.ln(20)
    pdf.set_font("Helvetica", "I", 10)
    pdf.set_text_color(100, 100, 100)
    pdf.cell(0, 8, "Backend: Elixir / Phoenix 1.8.5 | Frontend: Phoenix LiveView 1.1 | AI: Anthropic Claude API", new_x=XPos.LMARGIN, new_y=YPos.NEXT, align="C")
    pdf.cell(0, 8, "PostgreSQL | Elasticsearch 8 | Docker Compose | GitHub Actions CI", new_x=XPos.LMARGIN, new_y=YPos.NEXT, align="C")

    # -- Page 2: Overview --
    pdf.add_page()
    pdf.section_title("1. Project Overview")
    pdf.body_text(
        "CodeVault is a full-stack collaborative code snippet manager built with Elixir and "
        "the Phoenix Framework. It enables developers to store, organize, search, and share "
        "code snippets with real-time collaborative editing, full-text search powered by "
        "Elasticsearch, and AI-driven code analysis via the Anthropic Claude API."
    )
    pdf.body_text(
        "The platform supports multi-language syntax highlighting for over 30 programming "
        "languages, version history tracking for every snippet, tag-based organization with "
        "collections, and fine-grained visibility controls (public, private, unlisted). "
        "Phoenix LiveView delivers a server-rendered real-time UI with no JavaScript framework "
        "required on the client side."
    )

    # -- Tech Stack --
    pdf.section_title("2. Tech Stack")
    pdf.table_row("Component", "Technology", bold=True)
    pdf.table_row("Backend", "Elixir 1.19 / OTP 28 with Phoenix 1.8.5")
    pdf.table_row("Frontend", "Phoenix LiveView 1.1 (server-rendered real-time UI)")
    pdf.table_row("Styling", "Tailwind CSS with dark theme")
    pdf.table_row("Database", "PostgreSQL 16 with Ecto ORM")
    pdf.table_row("Search", "Elasticsearch 8 (full-text code search)")
    pdf.table_row("AI", "Anthropic Claude API (code analysis)")
    pdf.table_row("Auth", "Ueberauth + GitHub OAuth2 + bcrypt")
    pdf.table_row("Real-time", "Phoenix Presence + PubSub (collaborative editing)")
    pdf.table_row("Infrastructure", "Docker Compose, multi-stage Dockerfile")
    pdf.table_row("CI/CD", "GitHub Actions (3 jobs: compile/format, tests, Docker)")
    pdf.ln(4)

    # -- Features --
    pdf.section_title("3. Features")

    pdf.subsection("Code Snippet Management")
    pdf.bullet("Full CRUD for code snippets with title, code body, language, and description")
    pdf.bullet("Version history -- every edit creates a new version with change message tracking")
    pdf.bullet("Multi-language syntax support for 30+ programming languages")
    pdf.bullet("Public, private, and unlisted visibility settings per snippet")
    pdf.bullet("Unique slug-based URLs for shareable snippet links")

    pdf.subsection("Organization & Search")
    pdf.bullet("Tag-based organization with a many-to-many snippet-tags relationship")
    pdf.bullet("Collection grouping -- organize snippets into named, slug-identified collections")
    pdf.bullet("Full-text code search powered by Elasticsearch 8 with PostgreSQL fallback")
    pdf.bullet("Filter snippets by language, tags, and collection")

    pdf.subsection("Real-Time Collaboration")
    pdf.bullet("Live collaborative editing powered by Phoenix Presence")
    pdf.bullet("Track active editors on each snippet in real time")
    pdf.bullet("Phoenix PubSub broadcasts updates to all connected viewers")

    pdf.subsection("AI-Powered Code Analysis")
    pdf.bullet("Anthropic Claude API integration for intelligent code analysis")
    pdf.bullet("Analyze snippets for complexity, best practices, and improvement suggestions")

    pdf.subsection("Authentication & User Management")
    pdf.bullet("GitHub OAuth2 authentication via Ueberauth")
    pdf.bullet("Email/password registration and login with bcrypt hashing")
    pdf.bullet("Session-based authentication with LiveView on_mount protection")
    pdf.bullet("Profile and settings management")

    pdf.subsection("Dashboard & UI")
    pdf.bullet("Dashboard with stats overview -- snippet counts, language distribution, popular tags")
    pdf.bullet("Dark theme UI built with Tailwind CSS")

    # -- Architecture --
    pdf.section_title("4. Architecture")
    pdf.body_text(
        "CodeVault follows the standard Phoenix layered architecture with clear separation "
        "of concerns. All requests flow through a well-defined pipeline:"
    )
    pdf.body_text(
        "Router --> Plugs (auth, CSRF) --> Controllers / LiveViews --> Contexts --> Schemas --> Repo\n"
        "    |-- PostgreSQL (snippets, users, collections, tags, versions)\n"
        "    |-- Elasticsearch (full-text code search)\n"
        "    |-- Anthropic Claude API (AI code analysis)"
    )

    pdf.subsection("Contexts (Business Logic)")
    pdf.bullet("Accounts -- user registration, authentication, GitHub OAuth, profile management")
    pdf.bullet("Snippets -- CRUD operations, version history, tags, collaborators, collections")

    pdf.subsection("Services")
    pdf.bullet("AI Service -- Anthropic Claude API integration for code analysis")
    pdf.bullet("Search Service -- Elasticsearch 8 indexing and full-text search with PostgreSQL fallback")

    pdf.subsection("Real-Time Layer")
    pdf.bullet("Phoenix.PubSub -- broadcasts snippet updates to all connected clients")
    pdf.bullet("Phoenix.Presence -- tracks active editors per snippet for collaborative editing")

    pdf.subsection("LiveView Components")
    pdf.bullet("Dashboard -- stats overview with language distribution and popular tags")
    pdf.bullet("Snippet List -- searchable, filterable list with tag and language filters")
    pdf.bullet("Snippet New/Edit -- code editor with language selection and tag input")
    pdf.bullet("Snippet Show -- view with version history, collaborator list, and AI analysis")
    pdf.bullet("Collections -- manage and browse snippet collections")
    pdf.bullet("Settings -- profile and account management")

    # -- Routes --
    pdf.section_title("5. Routes & Endpoints")
    pdf.table_row("Route", "Description", bold=True)
    pdf.table_row("GET /", "Redirect to dashboard or login")
    pdf.table_row("GET /login", "Login page (email/password)")
    pdf.table_row("POST /auth/login", "Authenticate with email/password")
    pdf.table_row("GET /register", "Registration page")
    pdf.table_row("POST /auth/register", "Create new account")
    pdf.table_row("GET /auth/github", "Initiate GitHub OAuth2 flow")
    pdf.table_row("GET /auth/github/callback", "GitHub OAuth2 callback handler")
    pdf.table_row("DELETE /auth/logout", "Destroy session and log out")
    pdf.table_row("LiveView /dashboard", "Stats overview with charts")
    pdf.table_row("LiveView /snippets", "List, search, and filter snippets")
    pdf.table_row("LiveView /snippets/new", "Create a new snippet")
    pdf.table_row("LiveView /snippets/:slug", "View snippet with version history")
    pdf.table_row("LiveView /snippets/:slug/edit", "Edit snippet with real-time presence")
    pdf.table_row("LiveView /collections", "Manage snippet collections")
    pdf.table_row("LiveView /settings", "Profile and account settings")
    pdf.ln(4)

    # -- Database Schema --
    pdf.section_title("6. Database Schema")
    pdf.body_text("PostgreSQL schema with 7 tables using UUID primary keys and proper foreign key relationships:")

    pdf.subsection("users")
    pdf.bullet("id (UUID PK), email (unique), password_hash, github_id, github_username")
    pdf.bullet("Timestamps: inserted_at, updated_at")

    pdf.subsection("snippets")
    pdf.bullet("id (UUID PK), title, code, language, visibility (enum: public/private/unlisted)")
    pdf.bullet("slug (unique), user_id (FK users), collection_id (FK collections, nullable)")
    pdf.bullet("Timestamps: inserted_at, updated_at")

    pdf.subsection("collections")
    pdf.bullet("id (UUID PK), name, slug (unique), is_public (boolean), user_id (FK users)")
    pdf.bullet("Timestamps: inserted_at, updated_at")

    pdf.subsection("snippet_versions")
    pdf.bullet("id (UUID PK), code, language, version_number, change_message")
    pdf.bullet("snippet_id (FK snippets), timestamps")

    pdf.subsection("tags & snippet_tags")
    pdf.bullet("tags -- id (UUID PK), name (unique)")
    pdf.bullet("snippet_tags -- join table with snippet_id (FK) and tag_id (FK)")

    pdf.subsection("collaborators")
    pdf.bullet("id (UUID PK), role (enum: viewer/editor/admin)")
    pdf.bullet("snippet_id (FK snippets), user_id (FK users), timestamps")

    # -- Security --
    pdf.section_title("7. Security Audit & Hardening")
    pdf.body_text(
        "A comprehensive pre-commit security audit was performed following the project's mandatory "
        "security checklist. The following security measures are in place:"
    )

    pdf.subsection("Query Safety")
    pdf.bullet("All database queries use parameterized Ecto queries -- no raw SQL string interpolation")
    pdf.bullet("Ecto changesets validate and sanitize all user input before persistence")

    pdf.subsection("Authentication & Authorization")
    pdf.bullet("Passwords hashed with bcrypt (Bcrypt.hash_pwd_salt)")
    pdf.bullet("CSRF protection enabled on all forms via Phoenix's built-in plug")
    pdf.bullet("Session-based authentication with on_mount LiveView protection hooks")
    pdf.bullet("Owner-scoped data access -- all queries filter by current user")

    pdf.subsection("Infrastructure Security")
    pdf.bullet("Multi-stage Docker build with non-root user in production image")
    pdf.bullet("No secrets committed to source code -- all via environment variables")
    pdf.bullet(".gitignore covers .env, *.pem, *.key, *.p12, *.pfx, *.crt files")

    # -- CI/CD --
    pdf.section_title("8. CI/CD Pipeline")
    pdf.body_text("GitHub Actions workflow with 3 jobs running on every push and PR to main:")

    pdf.table_row("Job", "Description", bold=True)
    pdf.table_row("Compile & Format", "mix deps.get + mix format --check-formatted + mix compile --warnings-as-errors")
    pdf.table_row("Tests", "PostgreSQL service, mix ecto.setup, mix test with coverage")
    pdf.table_row("Docker Build", "Multi-stage build of the production release image")
    pdf.ln(4)

    # -- Configuration --
    pdf.section_title("9. Configuration")
    pdf.table_row("Variable", "Purpose", bold=True)
    pdf.table_row("DATABASE_URL", "PostgreSQL connection string")
    pdf.table_row("SECRET_KEY_BASE", "Phoenix session signing secret")
    pdf.table_row("ELASTICSEARCH_URL", "Elasticsearch 8 connection URL")
    pdf.table_row("ANTHROPIC_API_KEY", "Anthropic Claude API key (optional)")
    pdf.table_row("GITHUB_CLIENT_ID", "GitHub OAuth2 application client ID")
    pdf.table_row("GITHUB_CLIENT_SECRET", "GitHub OAuth2 application secret")
    pdf.table_row("PHX_HOST", "Production hostname for URL generation")
    pdf.table_row("PORT", "HTTP port (default 4000)")
    pdf.ln(4)

    # -- Quick Start --
    pdf.section_title("10. Quick Start")
    pdf.subsection("Docker (Recommended)")
    pdf.body_text(
        "1. cp .env.example .env\n"
        "2. Edit .env with your database credentials and secrets\n"
        "3. docker compose up --build\n"
        "4. Visit http://localhost:4000"
    )
    pdf.subsection("Local Development")
    pdf.body_text(
        "1. docker compose up -d postgres elasticsearch\n"
        "2. mix deps.get\n"
        "3. mix ecto.setup\n"
        "4. mix phx.server\n"
        "5. Visit http://localhost:4000"
    )

    # -- Portfolio Value --
    pdf.section_title("11. Portfolio Value")
    pdf.body_text(
        "CodeVault demonstrates the following skills relevant to senior full-stack engineering roles:"
    )
    pdf.bullet("Elixir/OTP systems programming with Phoenix Framework and LiveView")
    pdf.bullet("Real-time collaborative features with Phoenix Presence and PubSub")
    pdf.bullet("Full-text search integration with Elasticsearch 8")
    pdf.bullet("AI integration with Anthropic Claude API for code analysis")
    pdf.bullet("OAuth2 authentication flow with GitHub via Ueberauth")
    pdf.bullet("Production security practices (parameterized queries, bcrypt, CSRF, session auth)")
    pdf.bullet("Infrastructure-as-code with Docker Compose and multi-stage builds")
    pdf.bullet("CI/CD pipeline design with GitHub Actions")
    pdf.bullet("Database design with PostgreSQL (UUID PKs, enums, join tables, version tracking)")
    pdf.bullet("Server-rendered real-time UI -- no heavy JavaScript framework dependency")

    # Output
    output_path = os.path.join(os.path.dirname(__file__), "CodeVault_Project_Report.pdf")
    pdf.output(output_path)
    print(f"Report generated: {output_path}")


if __name__ == "__main__":
    main()
