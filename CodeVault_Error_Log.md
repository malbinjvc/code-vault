# CodeVault - Error Log & Security Audit

## Date: 2026-03-08

---

## Build Errors (Fixed)

### 1. Phoenix LiveView compiler removed in Phoenix 1.8.5
- **Error**: `compilers: [:phoenix_live_view]` no longer valid
- **Fix**: Removed `:phoenix_live_view` from compilers list in `mix.exs`

### 2. `Slugify.slugify/1` undefined module
- **Error**: `warning: Slugify.slugify/1 is undefined (module Slugify is not available)`
- **Cause**: The `slugify` hex package exposes module `Slug`, not `Slugify`
- **Fix**: Changed `Slugify.slugify()` to `Slug.slugify()` in `snippet.ex` and `collection.ex`

### 3. `delete_csrf_token/0` name conflict
- **Error**: `imported Phoenix.Controller.delete_csrf_token/0 conflicts with local function`
- **Cause**: Auth plug imported `Phoenix.Controller` which has `delete_csrf_token/0`, conflicting with local defp
- **Fix**: Replaced with `Plug.CSRFProtection.delete_csrf_token()`

### 4. `.error` component not accessible from LiveViews
- **Error**: `undefined function error/1 (expected CodeVaultWeb.SnippetEditorLive to define such a function)`
- **Cause**: CoreComponents defines `.error` as `defp` (private), not accessible outside the module
- **Fix**: Replaced `.error` calls with inline `<p>` elements for error display

### 5. `flash/1` name conflict in Layouts
- **Error**: `imported CodeVaultWeb.CoreComponents.flash/1 conflicts with local function`
- **Cause**: Custom `flash/1` function clashed with CoreComponents' `flash/1`
- **Fix**: Renamed to `flash_msg/1`

### 6. Home page template referenced removed `theme_toggle`
- **Error**: `CodeVaultWeb.Layouts.theme_toggle/1 is undefined or private`
- **Cause**: Default Phoenix scaffold template referenced theme toggle removed in custom layout
- **Fix**: Replaced default home template with minimal redirect template

### 7. PostgreSQL role "postgres" does not exist
- **Error**: `FATAL 28000 (invalid_authorization_specification) role "postgres" does not exist`
- **Cause**: Local PostgreSQL uses macOS username as default role
- **Fix**: Updated `config/dev.exs` and `config/test.exs` to use `malbinjose` with empty password

### 8. CI Tests: PostgreSQL authentication failed
- **Error**: `FATAL 28P01 (invalid_password) password authentication failed for user "malbinjose"`
- **Cause**: `config/test.exs` had hardcoded local credentials (`malbinjose`/empty), but CI PostgreSQL service uses `postgres/postgres`
- **Fix**: Changed `test.exs` to read `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_HOST` from env vars with local fallback defaults. CI workflow passes `postgres/postgres` via `env:` on test steps.

### 9. CI Docker Build: esbuild cannot resolve `phoenix-colocated/code_vault`
- **Error**: `Could not resolve "phoenix-colocated/code_vault"` during `mix assets.deploy`
- **Cause**: Phoenix 1.8.5 scaffold generates `import {hooks as colocatedHooks} from "phoenix-colocated/code_vault"` in `app.js`. This import requires LiveViews with colocated `.hooks.js` files to generate the module. Since no LiveViews use colocated hooks, the module is never generated and esbuild fails.
- **Fix**: (1) Removed unused `phoenix-colocated/code_vault` import from `app.js` and empty hooks spread. (2) Also reordered Dockerfile to `mix compile && mix assets.deploy && mix release` (correct order regardless).

---

## Pre-Commit Security Audit

### VERDICT: CLEAR TO COMMIT

| # | Check | Status | Severity |
|---|-------|--------|----------|
| 1 | Hardcoded secrets | PASS | -- |
| 2 | SQL injection | PASS | -- |
| 3 | CSRF protection | PASS | -- |
| 4 | Auth bypass | ADVISORY | LOW |
| 5 | Docker security | PASS | -- |
| 6 | Sensitive files in .gitignore | PASS | -- |
| 7 | Input validation | PASS | -- |
| 8 | Session management | ADVISORY | LOW |
| 9 | CORS/Security headers | ADVISORY | LOW |
| 10 | Dependency vulnerabilities | ADVISORY | LOW |

### Advisory Details (non-blocking)

1. **Dead `require_auth` plug code**: The `require_auth/2` function exists but is unused. LiveView routes are protected by `OnMountAuth` which is correctly implemented.

2. **Session encryption_salt not configured**: Session data is signed but not encrypted. Since session only stores `user_id` (UUID), this is low risk.

3. **No Content-Security-Policy header**: Phoenix's HEEx templates auto-escape output (mitigating XSS). A CSP would add defense-in-depth.

4. **Elastix uses legacy HTTP stack**: Uses `httpoison`/`hackney` instead of `req`/`finch`. Consider migrating if library becomes unmaintained.

### Security Strengths
- All Ecto queries use parameterized bindings (^variable pinning)
- bcrypt password hashing with Bcrypt.hash_pwd_salt/1
- CSRF protection on all forms via router plug + template tokens
- Session fixation prevention (renew_session on login/logout)
- Multi-stage Docker build with non-root user
- No production secrets in source code
- .gitignore covers .env, *.pem, *.key, *.crt, etc.
- Owner-scoped data access in all context queries
- Input validation via Ecto changesets with length/format constraints
- Language allowlist prevents arbitrary values
- String.to_existing_atom/1 prevents atom exhaustion
