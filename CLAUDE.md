# CLAUDE.md

Project instructions for Claude Code. Follow everything here unless I say otherwise in the session. When a command or convention changes, update this file in the same commit.

## Project

- **Name:** `make-your-resume`
- **What it is:** a self-hostable Rails resume builder: users enter their details, education, experience and projects, and download the resume as a PDF.
- **Repo:** `cdrrazan/make-your-resume` · **Visibility:** public (AGPL-3.0)
- **Stack:** Ruby 3.4.13 · Rails 8.1 · PostgreSQL · Hotwire (Turbo + Stimulus, importmap) · Tailwind CSS 4 · Propshaft · Devise 5 · Grover/Puppeteer (PDF) · RailsAdmin 3.3 · Solid Queue/Cache/Cable · RSpec · RuboCop (rails-omakase) · Kamal 2
- **Live / demo:** none
- **Author:** Rajan Bhattarai (@cdrrazan) · github@rajan.dev

## Commands

These need Ruby 3.4.13, Node 22.12+ and a local PostgreSQL.

```bash
npm install                     # Puppeteer + RailsAdmin's Sass sources
bin/setup --skip-server         # gems, database
bin/dev                         # Puma + Tailwind + Dart Sass watchers on :3000
bin/rails db:test:prepare       # prepare the test database
bundle exec rspec               # tests (system specs tagged js: true need Chrome)
bin/rubocop                     # lint (bin/rubocop -a to autocorrect)
bin/brakeman                    # security scan
bin/bundler-audit               # gem vulnerabilities
bin/importmap audit             # JS vulnerabilities
bin/ci                          # everything above, like CI
bin/kamal deploy                # deploy (see docs/DEPLOYMENT.md)
```

## How to work in this repo

1. **TDD for all Ruby/Rails work.** Write the failing spec first (RSpec, in `spec/`), then the implementation, then refactor. No feature or bug fix lands without a spec.
2. **Before finishing any task:** specs pass, RuboCop shows no new offenses, and docs are updated (README, `docs/`, CHANGELOG `Unreleased`, `.env.example`) if behaviour, config or commands changed.
3. **Small, atomic commits.** One concern per commit, using Conventional Commits:
   `feat:` `fix:` `refactor:` `test:` `docs:` `style:` `chore:` `build:` `ci:` `perf:`
   Example: `feat(resume): add a summary section`
4. **Branches:** `main` is the default branch and always deployable; `develop` is the integration branch. Branch from `develop` as `feat/<slug>`, `fix/<slug>`, `chore/<slug>` or `docs/<slug>`, and open PRs into `develop`; `develop` is merged into `main` for releases. Never force-push `main` or `develop`.
5. **Ask before:** adding a dependency, changing the DB schema in a destructive way, changing public routes or env var names, upgrading Ruby/Rails, or any architectural change.
6. **Don't guess.** If context is missing, ask. Never invent URLs, credentials, version history or features in docs.

## Known state

- DB column names like `fname`, `pname`, `jobdetail` predate the Rails 8 upgrade and are kept for existing data. Don't rename them without a migration plan and approval.
- Migrations from 2018 are excluded from RuboCop and must stay untouched.
- `country` holds ISO codes for new resumes and free text for old ones; use `Resume#country_name` to display it.
- Puppeteer 26 is ESM-only; Grover `require()`s it, so Node must be 22.12 or newer. `npm audit` still reports a low-severity Turbo advisory through RailsAdmin's npm package, with no fix yet.
- `.travis.yml` and `.gitlab-ci.yml` are legacy and target Ruby 2.6.5; GitHub Actions is the real CI.

## Code standards

### Naming

- **Ruby:** `snake_case` methods/variables/files · `CamelCase` classes/modules · `SCREAMING_SNAKE_CASE` constants · predicates end in `?` · dangerous methods end in `!` · file paths match constants.
- **Rails:** RESTful actions only (add a new controller rather than a custom action) · plural controllers/tables, singular models · suffixes `*Service`, `*Job`, `*Mailer`, `*Query`, `*Form`.
- **Names should say what something is or does.** No abbreviations except well-known ones (`id`, `url`, `html`).

### Comments and docs in code

- **YARD** on every class, module and public method: a summary line, plus `@param`, `@return`, `@raise`, and `@example` for non-obvious public APIs.
- **Inline comments explain *why*, not *what*:** business rules, workarounds, edge cases, non-obvious decisions. No noise comments. No commented-out code; git history keeps it.
- When you change code, update its comments in the same commit.

### Rails conventions

- Thin controllers and lean models. Put business logic in service objects (`app/services`) with a single public `call`.
- Hotwire first: Turbo for navigation and forms, Stimulus for behaviour (`app/javascript/controllers`, JSDoc on each). No jQuery, no heavy JS frameworks.
- Styling is Tailwind; shared classes live as `@utility` blocks in `app/assets/tailwind/application.css`. The app layout links only `tailwind.css`.
- Queries that get reused go in scopes. Avoid N+1s with `includes`/`preload`.
- Migrations must be reversible. Don't edit a migration that has already been merged; write a new one.
- Secrets live in Rails credentials or ENV. Never commit them. Every ENV key goes in `docs/CONFIGURATION.md` and `.env.example`, with a comment.
- PDF output comes from the shared `resumes/_resume` partial, rendered by `ResumePdf` in the `pdf` layout. Check the PDF whenever you change resume fields.
- Every resume action works on `current_user.resume`; keep it that way, never `Resume.find(params[:id])`.

## Required repo files

Keep all of these present and accurate.

| File | Purpose |
|---|---|
| `README.md` | Badges (real ones only), overview, features, tech stack, architecture (Mermaid), getting started, usage, project structure, contributing, license, funding, author |
| `LICENSE` | AGPL-3.0 |
| `CONTRIBUTING.md` | Setup, branching, commit style, code style, tests |
| `CODE_OF_CONDUCT.md` | Contributor Covenant v2.1, contact github@rajan.dev |
| `SECURITY.md` | Supported versions, private reporting |
| `CHANGELOG.md` | Keep a Changelog + SemVer. Add entries under `Unreleased` as you go. |
| `.github/PULL_REQUEST_TEMPLATE.md` | Summary, type, checklist |
| `.github/ISSUE_TEMPLATE/` | Bug/feature issue forms |
| `.github/CODEOWNERS` | `* @cdrrazan` |
| `.github/FUNDING.yml` | Buy Me a Momo link |
| `.github/workflows/ci.yml` | Brakeman, bundler-audit, importmap audit, RuboCop, RSpec, Docker build on push/PR |
| `.github/dependabot.yml` | Weekly, grouped minor/patch, bundler + npm + GitHub Actions |
| `.editorconfig`, `.gitignore`, `.gitattributes` | Consistent formatting and line endings |
| `.ruby-version`, `.nvmrc` | Pinned runtimes (Ruby 3.4.13, Node 22) |
| `.env.example` | Every ENV key with no values, each commented |
| `docs/` | `ARCHITECTURE.md`, `CONFIGURATION.md`, `DEPLOYMENT.md` |
| `.travis.yml`, `.gitlab-ci.yml` | Legacy CI, kept for reference |

## Definition of done

- [ ] Specs written first and passing
- [ ] `bin/ci` green (RuboCop, RSpec, security scans)
- [ ] Public methods/classes documented (YARD)
- [ ] README / `docs/` / `.env.example` updated if behaviour, config or commands changed
- [ ] `CHANGELOG.md` `Unreleased` entry added for user-facing changes
- [ ] Atomic Conventional Commits, no secrets committed
- [ ] CI green

## Never

- Commit secrets, `.env`, `config/master.key`, or production keys
- Force-push shared branches
- Mix unrelated changes in one commit
- Add dependencies without asking
- Write placeholder images, fake badges, or invented docs content
- Rename public routes, DB columns or env vars without explicit approval
