# Architecture

make-your-resume is a classic server-rendered Rails 5.2 monolith. There's no API layer, no background job system and no external service beyond PostgreSQL and the local `wkhtmltopdf` binary.

## Components

| Component | Where | Role |
|---|---|---|
| Authentication | Devise (`User` model, `app/views/devise/`) | Sign up, sign in, password reset, remember me, sign-in tracking |
| Resume CRUD | `ResumesController` | Create, show, edit, update and delete the signed-in user's resume |
| PDF rendering | `ResumesController#show` (`format.pdf`), wicked_pdf | Renders `resumes/resume.html.erb` inside `layouts/pdf.html.erb` and converts it with wkhtmltopdf |
| Static pages | `StaticPagesController` | About (also the root page) and Contact |
| Admin | RailsAdmin, mounted at `/myc-adminit` | Browse and edit every model; requires a signed-in user |
| Nested forms | Cocoon + Simple Form | Add and remove education, experience and project rows in the browser |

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
    }
    RESUMES {
        bigint user_id
        string fname
        string mname
        string lname
        string email
        string website
        string mobile
        string street
        string district
        string country
        string land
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

- `Resume` accepts nested attributes for `educations` and `experiences`, and `Experience` accepts nested attributes for `projects`, so the whole resume is saved from one form submission.
- Deleting a resume deletes its educations and experiences; deleting an experience deletes its projects (`dependent: :destroy`).
- A resume must have at least one education and one experience (`validates_presence_of :educations, :experiences`).
- `projects.resume_id` exists in the schema, but `Project` only declares `belongs_to :experience`.
- A `versions` table exists from the `paper_trail` install, but no model calls `has_paper_trail`, so nothing is versioned today.
- Dates on experiences, projects and educations are stored as strings or text, exactly as typed into the datepicker fields.

## Request flow

```mermaid
sequenceDiagram
    actor U as User
    participant R as ResumesController
    participant DB as PostgreSQL
    participant W as wicked_pdf / wkhtmltopdf

    U->>R: GET /my_cv
    R->>DB: current_user.resume
    alt no resume yet
        R-->>U: redirect to /resumes/new
    else resume exists
        R-->>U: render resumes/show.html.erb
    end
    U->>R: GET /resumes/:id.pdf
    R->>DB: current_user.resume
    R->>W: render resumes/resume.html.erb in layouts/pdf.html.erb
    W-->>U: inline application/pdf
```

`show` always loads `current_user.resume`, whatever `:id` is in the URL.

## Routes

| Path | Action |
|---|---|
| `/` | `static_pages#about` |
| `/about`, `/contact` | Static pages |
| `/users/*` | Devise |
| `/resumes` (resourceful) | `ResumesController` |
| `/my_cv` | `resumes#show` |
| `/users/:id` | `users#show` |
| `/myc-adminit` | RailsAdmin |

`config/routes.rb` declares `root` twice. Rails uses the first one, `static_pages#about`.
