# make-your-resume

**A Ruby on Rails resume builder: fill in your details once, then download your resume as a PDF.**

[![CI](https://github.com/cdrrazan/make-your-resume/actions/workflows/ci.yml/badge.svg)](https://github.com/cdrrazan/make-your-resume/actions/workflows/ci.yml)
[![License: AGPL v3](https://img.shields.io/badge/License-AGPL%20v3-blue.svg)](LICENSE)
[![Ruby](https://img.shields.io/badge/Ruby-3.4.13-CC342D?logo=ruby&logoColor=white)](.ruby-version)
[![Rails](https://img.shields.io/badge/Rails-8.1-D30001?logo=rubyonrails&logoColor=white)](Gemfile.lock)

make-your-resume is a self-hostable Rails app for building a personal resume. You sign up, enter your contact details, education, work experience and projects in one form, and the app stores them and renders your resume as a page and as a downloadable PDF.

## Table of contents

- [Features](#features)
- [Tech stack](#tech-stack)
- [Architecture](#architecture)
- [Getting started](#getting-started)
- [Usage](#usage)
- [Project structure](#project-structure)
- [Documentation](#documentation)
- [Roadmap](#roadmap)
- [Contributing](#contributing)
- [Support this project](#support-this-project)
- [License](#license)
- [Author](#author)

## Features

| | Feature |
|---|---|
| 🔐 | Sign up, log in, reset your password and delete your account (Devise) |
| 📝 | One resume per user: personal details, contact info, skills and interests |
| 🎓 | Any number of education entries, added and removed in place |
| 💼 | Any number of jobs, each with its own projects, plus "I currently work here" |
| 📄 | Download the resume as an A4 PDF, rendered by headless Chrome |
| 🛠️ | Admin dashboard (RailsAdmin) for users flagged as admins |
| 🔒 | Every resume action is scoped to the signed-in user |

## Tech stack

| Layer | Technology | Version |
|---|---|---|
| Language | Ruby | 3.4.13 |
| Framework | Ruby on Rails | 8.1 |
| Database | PostgreSQL (`pg`) | 1.7 |
| Front end | Hotwire (Turbo + Stimulus), importmap, Tailwind CSS 4 | |
| Assets | Propshaft | |
| Authentication | Devise | 5.0 |
| PDF | Grover + Puppeteer (headless Chrome) | 2.0 / 24 |
| Admin | RailsAdmin (+ dartsass-rails for its styles) | 3.3 |
| Jobs, cache, cable | Solid Queue, Solid Cache, Solid Cable | |
| Tests | RSpec, FactoryBot, Capybara, Cuprite (headless Chrome) | |
| Quality | RuboCop (rails-omakase), Brakeman, bundler-audit | |
| Deploy | Kamal 2, Docker, Thruster | |

## Architecture

```mermaid
flowchart LR
    Browser -->|HTML, Turbo| Rails[Rails 8.1 app]
    Rails --> Devise[Devise auth]
    Rails --> ResumesController
    Rails -->|admins only| RailsAdmin[RailsAdmin /myc-adminit]
    ResumesController -->|format.pdf| ResumePdf
    ResumePdf -->|HTML + inlined Tailwind| Grover[Grover / Puppeteer]
    Grover --> Chrome[Headless Chrome]
    ResumesController --> Models
    subgraph Models
        User -->|has_one| Resume
        Resume -->|has_many| Education
        Resume -->|has_many| Experience
        Experience -->|has_many| Project
    end
    Models --> PostgreSQL[(PostgreSQL)]
```

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for the full picture.

## Getting started

### Prerequisites

- Ruby **3.4.13** (pinned in `.ruby-version`)
- PostgreSQL, running locally and reachable by your system user
- Node.js **22.12 or newer** (pinned in `.nvmrc`) and npm, for Puppeteer and RailsAdmin's styles
- Google Chrome or Chromium. `npm install` downloads one for Puppeteer; to use a system install instead, set `PUPPETEER_EXECUTABLE_PATH`

### Installation

```bash
git clone https://github.com/cdrrazan/make-your-resume.git
cd make-your-resume
npm install
bin/setup
```

`bin/setup` installs gems, prepares the database and starts the dev server. Use `bin/setup --skip-server` to only set things up.

`config/database.yml` connects to `resumes_development` and `resumes_test` over the local PostgreSQL socket as your system user. Set `DATABASE_URL` to point somewhere else.

### Credentials

The app needs no secrets locally. For production, Rails reads `secret_key_base` from `config/credentials.yml.enc`, which is unlocked by `config/master.key` (gitignored) or the `RAILS_MASTER_KEY` environment variable. If you don't have the key, create your own credentials:

```bash
rm config/credentials.yml.enc
bin/rails credentials:edit
```

### Configuration

Every environment variable the app reads is documented in [docs/CONFIGURATION.md](docs/CONFIGURATION.md).

### Running locally

```bash
bin/dev
```

`bin/dev` runs Puma, the Tailwind watcher and the Dart Sass watcher (for RailsAdmin) from `Procfile.dev`. Open <http://localhost:3000>.

### Making someone an admin

```bash
bin/rails runner 'User.find_by!(email: "you@example.com").update!(admin: true)'
```

Admins see an **Admin** link in the navbar, which opens `/myc-adminit`.

### Running the tests

```bash
bin/rails db:test:prepare
bundle exec rspec
```

System specs in `spec/system` drive the app with Capybara. Specs tagged `js: true` run in headless Chrome through Cuprite, so they need Chrome or Chromium installed; set `HEADLESS=false` to watch them run.

### Linting and security checks

```bash
bin/rubocop
bin/brakeman
bin/bundler-audit
bin/importmap audit
```

`bin/ci` runs setup, RuboCop, RSpec and all three security scans in one go.

### Background jobs and seeds

The app has no background jobs yet. Solid Queue is configured and runs inside Puma in production (`SOLID_QUEUE_IN_PUMA`). `db/seeds.rb` has no seed data.

## Usage

1. Sign up at `/users/sign_up`.
2. Open **My CV** in the navbar (`/my_cv`). With no resume yet, you're sent to the new resume form.
3. Fill in your details, and use **Add education**, **Add experience** and **Add project** to add as many entries as you need.
4. Save to see your resume.
5. Click **Download PDF** to open it as a PDF (`/resumes/:id.pdf`).

## Project structure

```
app/
├── controllers/   # ResumesController (resume CRUD + PDF), StaticPagesController
├── javascript/
│   └── controllers/   # Stimulus: nested-form rows, end-date toggle
├── models/        # User, Resume, Education, Experience, Project
├── services/      # ResumePdf (HTML → PDF via Grover)
└── views/
    ├── resumes/   # Form, nested field partials, page and the shared _resume partial
    ├── layouts/   # App layout, navbar, flash, footer and the PDF layout
    └── devise/    # Tailwind Devise pages
config/
├── deploy.yml     # Kamal deploy config (values from ENV)
└── initializers/  # Devise, RailsAdmin, Grover, Dart Sass
db/
├── migrate/       # Schema history
└── schema.rb      # Current schema
spec/              # RSpec: models, requests, services, factories
```

## Documentation

- [Architecture](docs/ARCHITECTURE.md): components, data model and request flow
- [Configuration](docs/CONFIGURATION.md): environment variables, database and credentials
- [Deployment](docs/DEPLOYMENT.md): Kamal, Docker and the legacy CI files

## Roadmap

Ideas carried over from the original project notes:

- Profile picture upload
- Multiple resumes per user
- More PDF templates
- Email notifications with Action Mailer

## Contributing

Contributions are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) for setup, branch naming, commit style and the PR checklist, and follow the [Code of Conduct](CODE_OF_CONDUCT.md). Report security issues privately as described in [SECURITY.md](SECURITY.md).

## Support this project

If make-your-resume saves you time, you can support its development:

[![Buy Me a Momo](https://img.shields.io/badge/Buy%20Me%20a%20Momo-support-orange)](https://buymemomo.com/rajan)

## License

Released under the [GNU Affero General Public License v3.0](LICENSE).

## Author

**Rajan Bhattarai** · [@cdrrazan](https://github.com/cdrrazan)
