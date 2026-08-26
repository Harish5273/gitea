# Task 1: Gitea Local Setup & Understanding

This is my first hands-on experience with Gitea. Below is what I understood and the steps I followed.

## What is Gitea

- **Git** is the underlying version control tool — tracks code changes locally, no server required.
- **GitHub** is a hosted, closed-source platform that provides Git hosting + a web UI + collaboration features (issues, PRs).
- **Gitea** does the same job as GitHub but is **open-source and self-hosted** — you run the server yourself instead of depending on a third party. Good for privacy, cost control, and full ownership of your data.

## Gitea source repository vs the running Gitea application

These are two different things living in the same folder:
- The **source repository** (what I cloned from GitHub) is the code that *builds* Gitea.
- The **running application** is the compiled binary (`./gitea`) actively serving requests on a port, with its own separate runtime data — the config (`app.ini`), the database, and the actual repositories created inside it.

## Repository structure — important directories/files

- `main.go` — application entry point
- `routers/` — handles incoming HTTP requests
- `models/` — defines the current database schema (User, Repository, Issue, etc. as Go structs)
- `modelmigration/` — handles database schema migrations between versions, so upgrades don't destroy existing data
- `modules/` — shared backend logic (auth, git operations, etc.)
- `services/` — business logic layer between routers and models
- `templates/` — server-rendered HTML templates
- `web_src/` — frontend source code (JS/TypeScript, CSS)
- `custom/` — local runtime config, including `app.ini` (created after setup, not in the original clone)
- `Makefile` — build automation recipes (e.g. `make build`)
- `go.mod` / `go.sum` — Go dependency manifest
- `package.json` / `pnpm-lock.yaml` — frontend JS dependency manifest

## Core Git concepts I reinforced

- `git clone` — downloads a remote repository, with full history, to a local machine
- **Local vs remote repository** — local is the copy on my disk; remote is the hosted copy (GitHub, or a running Gitea instance). They sync via `push`/`pull`.
- `.git` — hidden folder inside every repo holding the full commit history; the actual database of the repo
- **Commits** — saved snapshots of changes with a message
- **Branches** — independent lines of development
- **Pull Requests** — requests to merge one branch into another, with review attached

## Gitea build concept

Gitea has two codebases glued into one binary:
- **Go/backend** — compiled into machine code, handles the server and database logic
- **Node.js/frontend** — TypeScript/CSS bundled into browser-ready assets

Running `make build` triggers both, and the `bindata` build tag embeds the frontend assets directly into the final binary, producing a single self-contained executable.

## Steps I followed

1. Forked `go-gitea/gitea` to my GitHub account and cloned my fork locally.
2. Checked installed dependencies and found gaps: Go was missing, Node.js was outdated (v18), pnpm was missing.
3. Installed Go 1.27 (via snap), upgraded Node.js to v22.23 (via NodeSource), installed pnpm 11.22 (via npm).
4. Built the project from source:
   `TAGS="bindata sqlite sqlite_unlock_notify" make build`
5. Created `custom/conf/app.ini` with `HTTP_PORT = 2000` (port 3000 was already in use on my machine).
6. Ran `./gitea web` and completed Gitea's initial configuration wizard in the browser.

## Gitea initial configuration

The wizard only appears the first time Gitea starts without an existing config. It sets:
- **Database type** — I chose **SQLite3** since the task didn't specify a database, and SQLite requires no separate server process, just a single file — the simplest option for local development. (MySQL/PostgreSQL would need a whole separate database server installed and running.)
- **Database purpose** — stores everything about the app *except* actual git file contents: users, permissions, issue/PR metadata, settings.
- **Admin account** — created my first user, marked admin automatically since it's the first registered user.

`app.ini` is the config file Gitea reads on every startup (port, database connection, paths). Once the wizard completes, it's fully written and the wizard won't run again.

**Repository root vs Gitea source directory** — the source directory (`~/gitea`) is where Gitea's own code lives. The repository root is a separate folder (set during install) where the *actual repositories created inside the running Gitea app* are stored on disk — easy to confuse since both involve "gitea," but they're distinct.

## Running Gitea without Docker

Docker would normally bundle Gitea and its dependencies into an isolated container. Running without Docker meant installing Go, Node.js, and pnpm directly on my OS (Ubuntu) and building/running the native binary myself — giving more visibility into each moving part.

## Verification

- Opened `http://localhost:2000` and completed the install wizard successfully
- Logged in with the admin account I created
- Created a test repository through the UI to confirm the full stack (web server + database + git operations) works end to end

## Issues faced

- Port 3000 was already in use by another application — changed `HTTP_PORT` to 2000 in `app.ini`.
- Running `go version` triggered an automatic download of Go 1.27.0 (toolchain auto-switching based on `go.mod`), which failed once due to a network blip and succeeded on retry.

## What I learned

- The difference between a version control tool (Git), a hosting platform (GitHub), and a self-hosted alternative (Gitea)
- How Gitea's backend (Go) and frontend (Node.js/TypeScript) are built separately but bundled into one binary via Make
- Why SQLite is the standard low-friction database choice for local development
- The fork → clone → branch → PR workflow used for contributing to open-source projects
- How to diagnose and resolve missing/outdated dependencies from raw terminal error output

## Acknowledgement

Thank you to the Pearlthought team for this opportunity and for a well-structured
first task — it gave me a solid hands-on introduction to Gitea's architecture and
the fork/build/PR workflow.
