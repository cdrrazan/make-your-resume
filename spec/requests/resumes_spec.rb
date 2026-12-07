require "rails_helper"

RSpec.describe "Resumes" do
  let(:user) { create(:user) }

  def resume_params(overrides = {})
    {
      resume: {
        fname: "Asha", mname: "", lname: "Gurung",
        street: "Patan Dhoka", district: "Lalitpur", country: "NP",
        land: "01-5551234", mobile: "9800000000",
        email: "asha@example.com", website: "asha.dev",
        skill: "Rails", interest: "Tooling",
        educations_attributes: {
          "0" => { level: "Bachelor", institute: "TU", year: "2018", percentage: "78" }
        },
        experiences_attributes: {
          "0" => {
            company: "Himalayan Software", position: "Engineer", jobdetail: "Rails apps",
            startdate: "2019-01-01", enddate: "",
            projects_attributes: {
              "0" => { pname: "Resume builder", description: "PDF resumes", startdate: "2020-01", enddate: "" }
            }
          }
        }
      }.deep_merge(overrides)
    }
  end

  context "when signed out" do
    it "redirects to the sign-in page" do
      get my_cv_path

      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "when signed in" do
    before { sign_in user }

    describe "GET /my_cv" do
      it "sends a user without a resume to the new resume form" do
        get my_cv_path

        expect(response).to redirect_to(new_resume_path)
      end

      it "shows the user's resume" do
        create(:resume, user: user, fname: "asha", mname: nil, lname: "gurung")

        get my_cv_path

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Asha Gurung")
      end
    end

    describe "GET /resumes/:id.pdf" do
      it "sends the user's resume as an inline PDF" do
        resume = create(:resume, user: user, fname: "asha")
        allow(ResumePdf).to receive(:new).and_return(instance_double(ResumePdf, render: "%PDF-1.7"))

        get resume_path(resume, format: :pdf)

        expect(response).to have_http_status(:ok)
        expect(response.media_type).to eq("application/pdf")
        expect(response.headers["Content-Disposition"]).to include("inline", "resume_asha.pdf")
        expect(response.body).to eq("%PDF-1.7")
      end
    end

    describe "GET /resumes" do
      it "redirects to the user's resume" do
        get resumes_path

        expect(response).to redirect_to(my_cv_path)
      end
    end

    describe "GET /resumes/new" do
      it "renders the form" do
        get new_resume_path

        expect(response).to have_http_status(:ok)
      end

      it "redirects to the existing resume, since a user has only one" do
        create(:resume, user: user)

        get new_resume_path

        expect(response).to redirect_to(my_cv_path)
      end
    end

    describe "POST /resumes" do
      it "creates the resume with its nested records" do
        expect { post resumes_path, params: resume_params }
          .to change(Resume, :count).by(1)
          .and change(Education, :count).by(1)
          .and change(Experience, :count).by(1)
          .and change(Project, :count).by(1)

        expect(user.reload.resume).to be_present
        expect(response).to redirect_to(my_cv_path)
      end

      it "re-renders the form with errors when invalid" do
        expect { post resumes_path, params: resume_params(fname: "") }
          .not_to change(Resume, :count)

        expect(response).to have_http_status(:unprocessable_content)
      end

      it "doesn't create a second resume" do
        create(:resume, user: user)

        expect { post resumes_path, params: resume_params }.not_to change(Resume, :count)
        expect(response).to redirect_to(my_cv_path)
      end
    end

    describe "editing" do
      let!(:resume) { create(:resume, user: user) }

      it "renders the edit form" do
        get edit_resume_path(resume)

        expect(response).to have_http_status(:ok)
      end

      it "updates the resume" do
        patch resume_path(resume), params: { resume: { skill: "Hotwire" } }

        expect(resume.reload.skill).to eq("Hotwire")
        expect(response).to redirect_to(my_cv_path)
      end

      it "re-renders the form when the update is invalid" do
        patch resume_path(resume), params: { resume: { lname: "" } }

        expect(response).to have_http_status(:unprocessable_content)
      end

      it "deletes the resume" do
        expect { delete resume_path(resume) }.to change(Resume, :count).by(-1)
        expect(response).to redirect_to(root_path)
      end
    end

    describe "another user's resume" do
      let!(:other_resume) { create(:resume, skill: "Original") }

      it "can't be shown" do
        create(:resume, user: user, fname: "mine")

        get resume_path(other_resume)

        expect(response.body).to include("Mine")
        expect(response.body).not_to include(other_resume.full_name)
      end

      it "can't be updated" do
        patch resume_path(other_resume), params: { resume: { skill: "Hacked" } }

        expect(other_resume.reload.skill).to eq("Original")
      end

      it "can't be deleted" do
        expect { delete resume_path(other_resume) }.not_to change(Resume, :count)
      end
    end
  end
end
