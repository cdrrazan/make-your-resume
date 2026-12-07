# Configuration

## Environment variables

None are needed for local development. The app doesn't load `.env` files itself, so set these in your shell, process manager or deploy environment (Kamal passes them from `config/deploy.yml`). [`.env.example`](../.env.example) lists every variable below, with no values.

### Runtime (read by the app)

| Variable | Used in | Required | Default | Purpose |
|---|---|---|---|---|
| `RAILS_MASTER_KEY` | Rails credentials | Production, unless `config/master.key` is present | none | Decrypts `config/credentials.yml.enc` (holds `secret_key_base`) |
| `DB_HOST` | `config/database.yml` (production) | Production | none | PostgreSQL host |
| `RESUMES_DATABASE_USER` | `config/database.yml` (production) | No | `resumes` | PostgreSQL user |
| `RESUMES_DATABASE_PASSWORD` | `config/database.yml` (production) | Production | none | PostgreSQL password |
| `DATABASE_URL` | Rails (merged over `config/database.yml`) | No | unset | Full connection URL; overrides the primary database settings |
| `APP_HOST` | `config/environments/production.rb` | Production | `localhost` | Host used in links inside emails (password reset) |
| `MAILER_SENDER` | Devise initializer, `ApplicationMailer` | Production | `no-reply@localhost` | "From" address for emails |
| `PORT` | `config/puma.rb` | No | `3000` | Port Puma listens on |
| `RAILS_MAX_THREADS` | `config/puma.rb`, `config/database.yml` | No | `3` (Puma), `5` (DB pool) | Puma threads and DB pool size |
| `WEB_CONCURRENCY` | Puma | No | `1` | Number of Puma worker processes |
| `SOLID_QUEUE_IN_PUMA` | `config/puma.rb` | No | unset | When set, runs the Solid Queue supervisor inside Puma |
| `JOB_CONCURRENCY` | `config/queue.yml` | No | `1` | Solid Queue worker processes |
| `RAILS_LOG_LEVEL` | `config/environments/production.rb` | No | `info` | Production log level |
| `PIDFILE` | `config/puma.rb` | No | unset | Where Puma writes its PID |
| `PUPPETEER_EXECUTABLE_PATH` | `config/initializers/grover.rb`, Puppeteer | No | Puppeteer's downloaded Chrome | Path to the Chrome/Chromium binary used for PDFs. The Docker image sets `/usr/bin/chromium` |
| `GROVER_NO_SANDBOX` | `config/initializers/grover.rb` | No | unset | `true` launches Chrome with `--no-sandbox`. Set in the Docker image, where Chrome runs as a non-root user without sandbox support |
| `PUPPETEER_SKIP_DOWNLOAD` | Puppeteer (npm install) | No | unset | `true` stops `npm install` from downloading Chrome. Set in the Docker image |
| `HEADLESS` | `spec/support/capybara.rb` | No | `true` | `false` shows the browser while JavaScript system specs run |

### Deploy-time (read by Kamal from your shell)

| Variable | Required | Purpose |
|---|---|---|
| `KAMAL_IMAGE` | Yes | Image name, e.g. `your-registry-user/make-your-resume` |
| `KAMAL_WEB_HOST` | Yes | IP or hostname of the server to deploy to |
| `KAMAL_REGISTRY_USERNAME` | Yes | Container registry user |
| `KAMAL_REGISTRY_PASSWORD` | Yes | Container registry password or token (secret) |
| `KAMAL_REGISTRY_SERVER` | No | Registry host, defaults to `docker.io` |
| `APP_HOST`, `DB_HOST`, `MAILER_SENDER` | See above | Passed through to the container |
| `RESUMES_DATABASE_PASSWORD` | Yes | Passed to the container as a secret |

## Database

`config/database.yml` uses PostgreSQL in every environment:

| Environment | Databases |
|---|---|
| development | `resumes_development` |
| test | `resumes_test` |
| production | `resumes_production` (primary), plus `resumes_production_cache`, `resumes_production_queue` and `resumes_production_cable` for Solid Cache, Solid Queue and Solid Cable |

Development and test connect over the local socket as your system user. `config/database.yml.gitlab` is only used by the legacy GitLab CI job.

## Credentials

Secrets live in `config/credentials.yml.enc`, decrypted with `config/master.key` (gitignored, never committed) or `RAILS_MASTER_KEY`. The only secret the app needs is `secret_key_base`, which `bin/rails credentials:edit` generates. The old `config/secrets.yml`, which held committed keys, was removed in the Rails 8.1 upgrade.

## Other configuration

| File | What it configures |
|---|---|
| `config/initializers/devise.rb` | Devise; sender from `MAILER_SENDER`, sign-out via DELETE |
| `config/initializers/rails_admin.rb` | RailsAdmin; importmap assets, Devise sign-in, admin-only authorization |
| `config/initializers/grover.rb` | Chrome launch arguments and executable for PDF rendering |
| `config/initializers/dartsass.rb` | Builds `rails_admin.css` from the `rails_admin` npm package |
| `config/importmap.rb` | App JavaScript pins (Turbo, Stimulus, controllers) |
| `config/importmap.rails_admin.rb` | RailsAdmin's JavaScript pins |
| `config/deploy.yml`, `.kamal/secrets` | Kamal deployment |
