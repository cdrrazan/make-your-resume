# make-your-resume

**A Ruby on Rails resume builder: fill in your details once, then download your resume as a PDF.**

[![CI](https://github.com/cdrrazan/make-your-resume/actions/workflows/ci.yml/badge.svg)](https://github.com/cdrrazan/make-your-resume/actions/workflows/ci.yml)
[![License: AGPL v3](https://img.shields.io/badge/License-AGPL%20v3-blue.svg)](LICENSE)
[![Ruby](https://img.shields.io/badge/Ruby-2.6.5-CC342D?logo=ruby&logoColor=white)](.ruby-version)
[![Rails](https://img.shields.io/badge/Rails-5.2.4-D30001?logo=rubyonrails&logoColor=white)](Gemfile.lock)

make-your-resume is a self-hostable Rails app for building a personal resume. You sign up, enter your contact details, education, work experience and projects in one form, and the app stores them and renders your resume as a downloadable PDF.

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
| 🔐 | Sign up, sign in and password reset with Devise |
| 📝 | One resume per user, with personal details, skills and interests |
| 🎓 | Any number of education entries, added and removed in place (Cocoon nested forms) |
| 💼 | Any number of work experiences, each with its own projects |
| 📄 | Download the resume as a PDF, rendered by wicked_pdf and wkhtmltopdf |
| 🛠️ | Admin dashboard powered by RailsAdmin |

## Tech stack

| Layer | Technology | Version |
|---|---|---|
| Language | Ruby | 2.6.5 |
| Framework | Ruby on Rails | 5.2.4.2 |
| Database | PostgreSQL (`pg` gem) | 0.21.0 |
| Web server | Puma | 3.12.1 |
| Authentication | Devise | 4.6.2 |
| Forms | Simple Form + Cocoon | 4.1.0 / 1.2.14 |
| PDF | wicked_pdf + wkhtmltopdf-binary | 1.4.0 |
| Admin | RailsAdmin | 1.4.3 |
| UI | Bootstrap 3 (`bootstrap-sass`), jQuery, Turbolinks | 3.4.1 |
| Tests | RSpec (`rspec-rails`) | 3.8.2 |
| Lint | RuboCop | 0.72.0 |
| Deploy | Capistrano + Puma, Docker Compose | |

## Architecture

```mermaid
flowchart LR
    Browser -->|HTML / PDF requests| Puma
    Puma --> Rails[Rails app]
    Rails --> Devise[Devise auth]
    Rails --> ResumesController
    Rails --> RailsAdmin[RailsAdmin /myc-adminit]
    ResumesController -->|format.pdf| WickedPDF[wicked_pdf + wkhtmltopdf]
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

- Ruby **2.6.5** (pinned in `.ruby-version` and the `Gemfile`)
- Bundler **1.17.3** (the version that wrote `Gemfile.lock`)
- PostgreSQL, running locally and reachable by your system user
- A JavaScript runtime for the asset pipeline (`therubyracer` is bundled; Node.js also works)

### Installation

```bash
git clone https://github.com/cdrrazan/make-your-resume.git
cd make-your-resume
gem install bundler -v 1.17.3
bundle install
bin/rails db:setup
```

`config/database.yml` connects to `resumes_development` and `resumes_test` over the local PostgreSQL socket with no username or password, so your system user needs a PostgreSQL role.

There's also a helper script that installs gems, starts PostgreSQL with `sudo service postgresql start` (Linux) and prepares the database before starting the server:

```bash
chmod +x make-your-resume.sh
./make-your-resume.sh
```

### Configuration

The app runs locally without any environment variables. The variables it reads in production are listed in [`.env.example`](.env.example) and explained in [docs/CONFIGURATION.md](docs/CONFIGURATION.md).

> **Secrets:** this Rails 5.2 app reads `secret_key_base` from `config/secrets.yml`. For production, set it from the environment instead of committing a value. See [docs/CONFIGURATION.md](docs/CONFIGURATION.md#secrets).

### Running locally

```bash
bin/rails server
```

Open <http://localhost:3000>.

### Running the tests

```bash
RAILS_ENV=test bin/rails db:create db:schema:load
bundle exec rspec
```

### Running the linter

```bash
bundle exec rubocop
```

### Seeds and background jobs

`db/seeds.rb` has no seed data, and the app has no background jobs.

## Usage

1. Sign up at `/users/sign_up`.
2. Open **CV** in the navbar (`/my_cv`). With no resume yet, you're sent to the new resume form.
3. Fill in your personal details, then use **Add Education**, **Add Experience** and **Add Projects** to add as many entries as you need.
4. Submit the form to see your resume.
5. Click **Download Resume in PDF format** to open the PDF (`/resumes/:id.pdf`).

## Project structure

```
app/
├── controllers/   # ResumesController (resume CRUD + PDF), StaticPagesController, UsersController
├── models/        # User, Resume, Education, Experience, Project
├── views/
│   ├── resumes/   # Resume form, nested field partials, HTML view and PDF template (resume.html.erb)
│   ├── layouts/   # Application layout, navbar, footer and the PDF layout (pdf.html.erb)
│   └── devise/    # Customized Devise views
config/
├── deploy.rb      # Capistrano deploy settings
├── deploy/        # Capistrano stages
└── initializers/  # Devise, RailsAdmin, wicked_pdf, Simple Form
db/
├── migrate/       # Schema history
└── schema.rb      # Current schema
spec/              # RSpec specs
make-your-resume.sh  # Local setup helper script
```

## Documentation

- [Architecture](docs/ARCHITECTURE.md): components, data model and request flow
- [Configuration](docs/CONFIGURATION.md): environment variables, database and secrets
- [Deployment](docs/DEPLOYMENT.md): Capistrano, Docker and the legacy CI files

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
