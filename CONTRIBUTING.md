# Contributing to make-your-resume

Thanks for taking the time to contribute! This guide covers everything you need to get a change from your machine into `master`.

## Getting set up

You'll need:

- Ruby **2.6.5** (see `.ruby-version`)
- Bundler **1.17.3** (the version in `Gemfile.lock`)
- PostgreSQL running locally
- `wkhtmltopdf` (bundled through the `wkhtmltopdf-binary` gem; install it system-wide if the bundled binary doesn't run on your OS)

```bash
git clone https://github.com/cdrrazan/make-your-resume.git
cd make-your-resume
gem install bundler -v 1.17.3
bundle install
bin/rails db:setup
bin/rails server
```

The app runs at <http://localhost:3000>.

## Branches

`master` is the default branch and should always be deployable. Create a branch from it for every change:

| Type of change | Branch name |
|---|---|
| New feature | `feat/<short-slug>` |
| Bug fix | `fix/<short-slug>` |
| Tooling, config, chores | `chore/<short-slug>` |
| Documentation | `docs/<short-slug>` |

Never force-push `master`.

## Commit messages

Use [Conventional Commits](https://www.conventionalcommits.org/). One concern per commit.

```
feat(resume): add a summary section
fix(pdf): keep long project descriptions on one page
docs: explain the wkhtmltopdf setup
```

Allowed types: `feat`, `fix`, `refactor`, `test`, `docs`, `style`, `chore`, `build`, `ci`, `perf`.

## Code style

The project uses [RuboCop](https://rubocop.org/), configured in `.rubocop.yml`.

```bash
bundle exec rubocop        # check
bundle exec rubocop -a     # safe autocorrect
```

### Naming conventions

- `snake_case` for methods, variables and file names
- `CamelCase` for classes and modules
- `SCREAMING_SNAKE_CASE` for constants
- Predicate methods end in `?`, dangerous methods end in `!`
- File paths match the constant they define
- Controllers are plural (`ResumesController`), models are singular (`Resume`)
- Keep controller actions RESTful; add a new controller rather than a custom action

### Comments

- Add YARD docs (summary line, `@param`, `@return`) to classes, modules and public methods.
- Inline comments explain *why*, not *what*.
- Don't leave commented-out code behind; git history keeps it.

## Tests

Specs live in `spec/` and use RSpec. Write the failing spec first, then the code.

```bash
RAILS_ENV=test bin/rails db:create db:schema:load
bundle exec rspec
```

## Pull requests

1. Make sure specs pass and RuboCop is clean.
2. Update `README.md`, `docs/` and `.env.example` if behaviour, config or commands changed.
3. Add a line under `Unreleased` in `CHANGELOG.md` for user-facing changes.
4. Open the PR against `master` and fill in the template.

## Supporting the project

If make-your-resume is useful to you, you can support its development at [buymemomo.com/rajan](https://buymemomo.com/rajan).

## Code of conduct

By taking part in this project you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).
