# Deployment

make-your-resume deploys as a Docker container with [Kamal 2](https://kamal-deploy.org). Kamal Proxy terminates SSL (Let's Encrypt) and Thruster sits in front of Puma inside the container.

## What you need

- A Linux server reachable over SSH with Docker installed (Kamal can install it for you).
- A container registry account (Docker Hub by default).
- A PostgreSQL server the app can reach, with these databases created for the `RESUMES_DATABASE_USER` user: `resumes_production`, `resumes_production_cache`, `resumes_production_queue` and `resumes_production_cable`.
- `config/master.key` locally, or `RAILS_MASTER_KEY` in your environment.

## Environment

`config/deploy.yml` doesn't hard-code any server details. Export these before running Kamal (full descriptions in [CONFIGURATION.md](CONFIGURATION.md#deploy-time-read-by-kamal-from-your-shell)):

```bash
export KAMAL_IMAGE=your-registry-user/make-your-resume
export KAMAL_WEB_HOST=203.0.113.10        # your server
export KAMAL_REGISTRY_USERNAME=your-registry-user
export KAMAL_REGISTRY_PASSWORD=...        # registry token
export APP_HOST=resume.example.com        # public hostname
export DB_HOST=db.internal                # PostgreSQL host
export RESUMES_DATABASE_PASSWORD=...
export MAILER_SENDER=no-reply@resume.example.com   # optional
```

`.kamal/secrets` reads `KAMAL_REGISTRY_PASSWORD`, `RESUMES_DATABASE_PASSWORD` and `RAILS_MASTER_KEY` (from `config/master.key`) without storing any values.

## Deploying

```bash
bin/kamal setup    # first deploy: installs Docker, boots Kamal Proxy and the app
bin/kamal deploy   # later deploys
```

On boot, `bin/docker-entrypoint` runs `bin/rails db:prepare`, which creates and migrates the databases. Useful aliases from `config/deploy.yml`:

```bash
bin/kamal console   # Rails console
bin/kamal logs      # follow logs
bin/kamal dbc       # database console
```

To make yourself an admin after the first deploy:

```bash
bin/kamal app exec 'bin/rails runner "User.find_by!(email: %q(you@example.com)).update!(admin: true)"'
```

## The Docker image

The `Dockerfile` is the Rails 8.1 production image plus what PDF rendering needs:

- **Node.js 22 (copied from the official `node` image) and Debian's Chromium** in the base image. Puppeteer 26 is ESM-only, and Grover loads it with `require()`, which needs Node 22.12 or newer; Debian's `nodejs` package is older. Puppeteer uses the system Chromium (`PUPPETEER_EXECUTABLE_PATH=/usr/bin/chromium`) and skips downloading its own (`PUPPETEER_SKIP_DOWNLOAD=true`).
- **`npm ci`** in the build stage installs Puppeteer and RailsAdmin's Sass sources; `assets:precompile` then builds Tailwind and RailsAdmin's CSS.
- The app runs as the non-root `rails` user, so Chrome runs with `--no-sandbox` (`GROVER_NO_SANDBOX=true`). Only the app's own resume HTML is ever rendered.

CI builds the image on every pull request (the `docker` job in `.github/workflows/ci.yml`) without pushing it.

## Legacy CI files

`.travis.yml` and `.gitlab-ci.yml` are kept for reference only. They still target Ruby 2.6.5 and no longer match the app. The active pipeline is GitHub Actions (`.github/workflows/ci.yml`).
