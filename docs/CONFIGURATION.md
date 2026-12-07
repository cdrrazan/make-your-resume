# Configuration

## Environment variables

None are needed for local development. Every key is listed in [`.env.example`](../.env.example). The app doesn't load `.env` files itself (there's no `dotenv` gem), so export them in your shell, process manager or deploy environment.

| Variable | Used in | Required | Default | Purpose |
|---|---|---|---|---|
| `RAILS_ENV` | `config/puma.rb`, Rails | No | `development` | Rails environment |
| `PORT` | `config/puma.rb` | No | `3000` | Port Puma listens on |
| `RAILS_MAX_THREADS` | `config/puma.rb` | No | `5` | Puma min/max threads |
| `RAILS_SERVE_STATIC_FILES` | `config/environments/production.rb` | No | unset (off) | When present, Rails serves `public/` itself; leave unset behind Nginx |
| `RAILS_LOG_TO_STDOUT` | `config/environments/production.rb` | No | unset (off) | When present, production logs go to STDOUT |
| `DATABASE_URL` | Rails (merged over `config/database.yml`) | No | unset | Overrides the database connection, e.g. on a PaaS |

## Database

`config/database.yml` uses the `postgresql` adapter in every environment:

| Environment | Database |
|---|---|
| development | `resumes_development` |
| test | `resumes_test` |
| production | `resumes_production` |

No host, username or password is set, so Rails connects over the local socket as your system user. Use `DATABASE_URL` to point somewhere else.

`config/database.yml.gitlab` is the test config used by the legacy GitLab CI job (host `postgres`, user `gitci`).

## Secrets

This is a Rails 5.2 app that still uses `config/secrets.yml` for `secret_key_base`. Rails doesn't use `config/credentials.yml.enc` here, and there's no `config/master.key`.

For production, don't keep the key in the file. Generate one with `bin/rails secret` and set it through the environment, for example:

```yaml
production:
  secret_key_base: <%= ENV["SECRET_KEY_BASE"] %>
```

The committed `config/secrets.yml` still contains literal keys. Treat them as public: rotate them and load the production key from the environment.

## Other configuration

| File | What it configures |
|---|---|
| `config/initializers/devise.rb` | Devise; the mailer sender is the Devise default |
| `config/initializers/rails_admin.rb` | RailsAdmin; authenticates with Devise (`warden.authenticate! scope: :user`) |
| `config/initializers/wicked_pdf.rb` | wicked_pdf; uses the binary from `wkhtmltopdf-binary` |
| `config/initializers/simple_form*.rb` | Simple Form with Bootstrap 3 wrappers |
| `app/mailers/application_mailer.rb` | Default mail sender (`from@example.com`) |
