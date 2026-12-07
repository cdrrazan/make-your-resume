# Deployment

The repo contains three deployment setups from different points in the project's history. None of them has been verified against the current code, so treat this as a description of what's in the repo, not a tested runbook.

## Capistrano (VPS with Puma and Nginx)

Files: `Capfile`, `config/deploy.rb`, `config/deploy/production.rb`, `config/deploy/staging.rb`, `config/nginx.conf`.

- Plugins: `capistrano/rails`, `capistrano/bundler`, `capistrano/rvm`, `capistrano3-puma`.
- `config/deploy.rb` defines one server with the `web`, `app` and `db` roles, deploys as user `rails` to `/home/rails/apps/resumes`, and runs Puma on a Unix socket at `shared/tmp/sockets/resumes-puma.sock`.
- Before deploying, `deploy:check_revision` stops the deploy if local `HEAD` doesn't match `origin/master`.
- After deploying, it compiles assets, cleans up old releases and restarts Puma.
- `config/nginx.conf` proxies to that Puma socket.

```bash
bundle exec cap production deploy:initial   # first deploy (also starts Puma)
bundle exec cap production deploy           # later deploys
```

Before using it, update `server` and `repo_url` in `config/deploy.rb`. The `repo_url` still points at the old repository name (`cdrrazan/resumes`).

On the server, set `RAILS_ENV=production` and a `secret_key_base` (see [CONFIGURATION.md](CONFIGURATION.md#secrets)), create `resumes_production` in PostgreSQL, and make sure `wkhtmltopdf` can run.

## Docker Compose

Files: `Dockerfile`, `docker-compose.yml`.

`docker-compose.yml` defines a `db` service (the `postgres` image) and a `web` service that builds the Dockerfile and runs `bundle exec rails s -p 3000 -b '0.0.0.0'` on port 3000.

The files need fixes before they'll build and run:

- `Dockerfile` line 1 is `FROM RUBY:2.6.5`. Image names must be lowercase (`ruby:2.6.5`).
- The last line is `ADD ./myapp`, which is missing a space (`ADD . /myapp`).
- `config/database.yml` has no `host`, so the `web` container can't reach the `db` service. Set `DATABASE_URL=postgres://postgres@db/resumes_development` or similar.
- Recent `postgres` images refuse to start without `POSTGRES_PASSWORD` (or `POSTGRES_HOST_AUTH_METHOD`).

## Legacy CI files

`.travis.yml` and `.gitlab-ci.yml` are kept for reference. Both run the RSpec suite against PostgreSQL on Ruby 2.6.5. The active pipeline is GitHub Actions (`.github/workflows/ci.yml`).
