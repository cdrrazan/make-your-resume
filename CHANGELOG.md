# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- **BREAKING:** Upgraded to Ruby 3.4.13 and Rails 8.1 on a fresh Rails 8 skeleton: Propshaft, importmap, Turbo, Stimulus, Tailwind CSS 4, Solid Cache/Queue/Cable and Thruster.
- Rebuilt every page with Tailwind, including the Devise pages.
- Replaced Cocoon and jQuery with Stimulus controllers for nested form rows and the "currently work here" toggle.
- PDFs are rendered by headless Chrome through Grover instead of wkhtmltopdf, which is no longer maintained.
- Country is picked from a dropdown and stored as an ISO code; older free-text values still display.
- Upgraded RailsAdmin to 3.3 and Devise to 5.0.
- Deployment moved from Capistrano to Kamal 2 with a production Dockerfile.
- RuboCop now uses rubocop-rails-omakase; CI runs Brakeman, bundler-audit, importmap audit, RSpec and a Docker build.
- Rewrote the README and the docs in `docs/` for the new stack.
- Upgraded Puppeteer to 26, which clears the high-severity npm advisories in its dependencies. Node.js 22.12 or newer is now required, and the Docker image takes Node from the official `node` image.
- Bumped the GitHub Actions used in CI: checkout 7, cache 6, setup-node 7, setup-buildx-action 4, build-push-action 7.

### Added

- `admin` flag on users; only admins can open the RailsAdmin dashboard.
- Delete-account section in account settings.
- `/up` health check.
- RSpec suite covering models, requests (including ownership checks), PDF rendering, and system specs for the resume form (in headless Chrome through Cuprite) and the sign-in flows.
- Contributing guide, code of conduct, security policy and this changelog.
- Issue forms, pull request template, CODEOWNERS and Dependabot for bundler, npm and GitHub Actions.

### Fixed

- Any signed-in user could edit or delete another user's resume by changing the id in the URL.
- Any signed-in user could open the admin dashboard.
- The resume page and PDF crashed when the middle name was blank.
- Deleting a user with a resume failed on the foreign key.
- Invalid resume submissions threw away what was typed instead of showing errors.
- Empty project rows were saved as blank projects.

### Removed

- `config/secrets.yml` and the Devise `secret_key`, which were committed with real values. Secrets now live in encrypted credentials.
- The broken `/users/:id` page, the unused PaperTrail `versions` table and a long list of unused gems.
- Capistrano, nginx, docker-compose and `make-your-resume.sh` setup files.
- Committed precompiled assets in `public/assets`.
- The Universal Analytics snippet (Google shut UA down in 2023) and the footer's placeholder links.

## [1.2] - 2018-09-15

Tagged release. No release notes were recorded.

## [1.1] - 2018-02-25

Tagged release. No release notes were recorded.

## [1.0-pre-release] - 2018-02-12

Tagged release. No release notes were recorded.

[Unreleased]: https://github.com/cdrrazan/make-your-resume/compare/v1.2...HEAD
[1.2]: https://github.com/cdrrazan/make-your-resume/compare/v1.1...v1.2
[1.1]: https://github.com/cdrrazan/make-your-resume/compare/v1.0-pre-release...v1.1
[1.0-pre-release]: https://github.com/cdrrazan/make-your-resume/releases/tag/v1.0-pre-release
