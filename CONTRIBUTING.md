# Contributing to make-your-resume

Thanks for taking the time to contribute! This guide covers everything you need to get a change from your machine into `develop`.

## Getting set up

You'll need:

- Ruby **3.4.13** (see `.ruby-version`)
- Node.js **22.12 or newer** (see `.nvmrc`) and npm
- PostgreSQL running locally
- Google Chrome or Chromium, for PDF rendering and the JavaScript system specs

```bash
git clone https://github.com/cdrrazan/make-your-resume.git
cd make-your-resume
npm install
bin/setup --skip-server
bin/dev
```

The app runs at <http://localhost:3000>.

## Branches

`main` is the default branch and always deployable. Day-to-day work lands on `develop`, which is merged into `main` for releases. Create a branch from `develop` for every change:

| Type of change | Branch name |
|---|---|
| New feature | `feat/<short-slug>` |
| Bug fix | `fix/<short-slug>` |
| Tooling, config, chores | `chore/<short-slug>` |
| Documentation | `docs/<short-slug>` |

Never force-push `main` or `develop`.

## Commit messages

Use [Conventional Commits](https://www.conventionalcommits.org/). One concern per commit.

```
feat(resume): add a summary section
fix(pdf): keep long project descriptions on one page
docs: explain the Chromium setup for PDFs
```

Allowed types: `feat`, `fix`, `refactor`, `test`, `docs`, `style`, `chore`, `build`, `ci`, `perf`.

## Code style

The project uses [RuboCop](https://rubocop.org/) with the [rails-omakase](https://github.com/rails/rubocop-rails-omakase) style, configured in `.rubocop.yml`.

```bash
bin/rubocop        # check
bin/rubocop -a     # safe autocorrect
```

Security checks:

```bash
bin/brakeman
bin/bundler-audit
bin/importmap audit
```

### Naming conventions

- `snake_case` for methods, variables and file names
- `CamelCase` for classes and modules
- `SCREAMING_SNAKE_CASE` for constants
- Predicate methods end in `?`, dangerous methods end in `!`
- File paths match the constant they define
- Controllers are plural (`ResumesController`), models are singular (`Resume`)
- Keep controller actions RESTful; add a new controller rather than a custom action
- Stimulus controllers are `kebab-case` in markup (`nested_form_controller.js` → `data-controller="nested-form"`)
- Business logic that isn't a model concern goes in `app/services` with a single public method

### Comments

- Add YARD docs (summary line, `@param`, `@return`) to classes, modules and public methods, and JSDoc to Stimulus controllers.
- Inline comments explain *why*, not *what*.
- Don't leave commented-out code behind; git history keeps it.

## Tests

Specs live in `spec/` and use RSpec. Write the failing spec first, then the code.

```bash
bin/rails db:test:prepare
bundle exec rspec
```

System specs in `spec/system` drive the app with Capybara. Specs tagged `js: true` run in headless Chrome through Cuprite, so they need Chrome or Chromium installed; set `HEADLESS=false` to watch them run.

Anything that depends on Stimulus or other JavaScript needs a `js: true` system spec. Cuprite fails the spec on any uncaught JavaScript error.

`bin/ci` runs setup, RuboCop, RSpec and the security scans together, the same checks CI runs.

## Pull requests

1. Make sure `bin/ci` passes (specs, RuboCop, security scans).
2. Update `README.md`, `docs/` and `.env.example` if behaviour, config or commands changed.
3. Add a line under `Unreleased` in `CHANGELOG.md` for user-facing changes.
4. Open the PR against `develop` and fill in the template.

## Supporting the project

If make-your-resume is useful to you, you can support its development at [buymemomo.com/rajan](https://buymemomo.com/rajan).

## Code of conduct

By taking part in this project you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).
