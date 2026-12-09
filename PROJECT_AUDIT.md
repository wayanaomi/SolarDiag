# Project / Environment Audit

Date: 2026-12-08

## Workspace state before build
- Workspace root: `/Users/onestopinnovations/Documents/Prolog`
- Contents prior to build: only `.github/modernize/` (tooling metadata, unrelated to this project)
- No existing frontend, Prolog code, or documentation to preserve
- No source PDFs found anywhere in the workspace (see PROJECT_REQUIREMENTS.md §1)

## Tooling audit
| Tool | Status |
|---|---|
| Node.js | v24.22.3 — present |
| npm | 11.19.1 — present |
| SWI-Prolog (`swipl`) | **Not installed** |
| Homebrew | Not installed |
| MacPorts / conda / mamba | Not installed |
| Python 3 | 3.14, present (not used for reasoning — see Rule C) |
| Architecture | macOS x86_64 (Intel), Command Line Tools present |

### SWI-Prolog installation
SWI-Prolog 11.0.2 is distributed for macOS only as a signed `.pkg` installer (universal
x86_64 + arm64) or as source. Both require either the macOS installer GUI or
`sudo installer -pkg <file> -target /`, i.e. the user's own admin password. This agent
does not perform interactive privilege escalation, so **the user must install SWI-Prolog
themselves**:

```
# Download, then either double-click the .pkg, or:
sudo installer -pkg ~/Downloads/swipl-*.pkg -target /
```

After installation `swipl` is normally available at `/usr/local/bin/swipl` or via the
`SWI-Prolog.app` bundle. The backend (`prolog/server.pl`) and all Prolog code in this
repository were written and are ready to run as soon as `swipl` is on `PATH`; see
`docs/USER_GUIDE.md` for exact run commands. This was confirmed as the user's own
responsibility during the planning conversation (2026-12-08).

## VS Code extensions
Not pre-installed: SWI-Prolog syntax highlighting. Recommended extension id
`arthurwang.vsc-prolog` (syntax highlighting + basic linting for `.pl` files) can be
installed on request; it is not required for the backend to run since all execution
happens via `swipl` in the terminal / HTTP server, not inside VS Code.

## Decisions carried into implementation
- Project built directly at the workspace root (`frontend/`, `prolog/`, `docs/`) rather than
  inside an extra `solar-diag/` wrapper directory, since the workspace folder is already the
  dedicated project root.
- Frontend: Next.js (App Router) + TypeScript + Tailwind CSS, matching §3 of the master
  prompt, using current stable versions resolved by `create-next-app` at build time.
- Backend: SWI-Prolog HTTP server using `library(http/thread_httpd)` and
  `library(http/http_json)`, no external Prolog packs beyond what ships with SWI-Prolog.
