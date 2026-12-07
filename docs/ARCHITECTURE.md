# Architecture

make-your-resume is a server-rendered Rails 8.1 monolith built on Hotwire. There's no API layer and no background work yet. Outside the Ruby process it depends on PostgreSQL and on headless Chrome (driven through Node.js and Puppeteer) for PDFs.

## Components

| Component | Where | Role |
|---|---|---|
| Authentication | Devise (`User`, `app/views/devise/`) | Sign up, log in, password reset, remember me, sign-in tracking, account deletion |
| Resume CRUD | `ResumesController` | Create, show, edit, update and delete the signed-in user's resume |
| PDF rendering | `ResumePdf` (`app/services`), Grover | Renders `resumes/pdf` in `layouts/pdf` with Tailwind inlined, then prints it to A4 in headless Chrome |
| Nested form rows | Stimulus `nested-form` controller | Adds and removes education, experience and project rows using `<template>` markup |
| End dates | Stimulus `end-date` controller | Hides and clears the end date for current jobs and ongoing projects |
| Static pages | `StaticPagesController` | About (also the root page) and Contact |
| Admin | RailsAdmin at `/myc-adminit` | Browse and edit every model. Users with `admin: true` only |
| Health check | `rails/health#show` at `/up` | Used by Kamal Proxy and uptime monitors |

## Data model

```mermaid
erDiagram
    USERS ||--o| RESUMES : "has one"
    RESUMES ||--o{ EDUCATIONS : "has many"
    RESUMES ||--o{ EXPERIENCES : "has many"
    EXPERIENCES ||--o{ PROJECTS : "has many"

    USERS {
        string email
        string encrypted_password
        boolean admin
    }
    RESUMES {
        bigint user_id
        string fname
        string mname
        string lname
        string email
        string website
        string mobile
        string land
        string street
        string district
        string country
        text skill
        text interest
    }
    EDUCATIONS {
        bigint resume_id
        string level
        string institute
        string year
        string percentage
    }
    EXPERIENCES {
        bigint resume_id
        string company
        string position
        text jobdetail
        text startdate
        text enddate
    }
    PROJECTS {
        bigint experience_id
        bigint resume_id
        string pname
        text description
        string startdate
        string enddate
    }
```

Notes:

- The whole resume is saved from one form. `Resume` accepts nested attributes for `educations` and `experiences`, and `Experience` accepts them for `projects`. Project rows left completely blank are skipped.
- Deleting a user deletes their resume; deleting a resume deletes its educations and experiences; deleting an experience deletes its projects.
- A resume needs at least one education and one experience.
- `country` holds an ISO 3166 code from the country dropdown. Resumes saved before the dropdown hold free text, which `Resume#country_name` shows unchanged.
- Dates on educations, experiences and projects are free text, exactly as typed. A blank end date means "Present" for jobs and "Ongoing" for projects.
- `projects.resume_id` exists in the schema, but `Project` only declares `belongs_to :experience`.
- Column names like `fname`, `pname` and `jobdetail` predate the upgrade and are kept so existing data keeps working.

## Request flow

```mermaid
sequenceDiagram
    actor U as User
    participant R as ResumesController
    participant DB as PostgreSQL
    participant P as ResumePdf
    participant C as Headless Chrome

    U->>R: GET /my_cv
    R->>DB: current_user.resume
    alt no resume yet
        R-->>U: redirect to /resumes/new
    else resume exists
        R-->>U: render resumes/show (Tailwind page)
    end
    U->>R: GET /resumes/:id.pdf
    R->>DB: current_user.resume
    R->>P: ResumePdf.new(resume).render
    P->>C: HTML with inlined CSS (Grover / Puppeteer)
    C-->>P: PDF bytes
    R-->>U: inline application/pdf
```

## Authorization

- Every `ResumesController` action works on `current_user.resume` and ignores the `:id` in the URL, so one user can never read or change another user's resume.
- A user has at most one resume: `new` and `create` redirect to the existing one.
- RailsAdmin is mounted inside an `authenticated :user, ->(user) { user.admin? }` route constraint, so anyone who isn't an admin gets a 404. RailsAdmin also checks `current_user.admin?` itself.

## Routes

| Path | Action |
|---|---|
| `/` and `/about` | `static_pages#about` |
| `/contact` | `static_pages#contact` |
| `/users/*` | Devise (sessions, registrations, passwords) |
| `/resumes` (resourceful) | `ResumesController`; `index` redirects to `/my_cv` |
| `/my_cv` | `resumes#show` |
| `/resumes/:id.pdf` | `resumes#show` as PDF |
| `/myc-adminit` | RailsAdmin (admins only) |
| `/up` | Health check |

## Front-end assets

- **Tailwind CSS 4** is built by `tailwindcss-rails` from `app/assets/tailwind/application.css` into `app/assets/builds/tailwind.css`. Shared classes (`btn-primary`, `input`, `card`…) are defined there with `@utility`.
- **JavaScript** loads through importmap: Turbo, Stimulus and the app's Stimulus controllers. No bundler.
- **RailsAdmin** has its own importmap (`config/importmap.rails_admin.rb`) and its Sass stylesheet is compiled by `dartsass-rails` from the `rails_admin` npm package into `app/assets/builds/rails_admin.css`. The app layout links only `tailwind.css` so Bootstrap from RailsAdmin never reaches app pages.
