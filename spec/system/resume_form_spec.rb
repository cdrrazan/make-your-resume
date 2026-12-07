require "rails_helper"

RSpec.describe "Resume form", type: :system, js: true do
  let(:user) { create(:user) }

  before { sign_in user }

  def fill_in_personal_details
    fill_in "First *", with: "Asha"
    fill_in "Last *", with: "Gurung"
    fill_in "Street *", with: "Patan Dhoka"
    fill_in "District *", with: "Lalitpur"
    select "Nepal", from: "Country *", match: :first
    fill_in "Landline *", with: "01-5551234"
    fill_in "Mobile *", with: "9800000000"
    fill_in "Email *", with: "asha@example.test"
    fill_in "Website *", with: "asha.example.test"
    fill_in "Skills", with: "Ruby on Rails, Hotwire"
    fill_in "Interests", with: "Developer tooling"
  end

  def education_rows
    all("[data-nested-form-item]:not([hidden])", text: "Institute")
  end

  describe "creating a resume" do
    before { visit new_resume_path }

    it "saves added education, experience and project rows" do
      fill_in_personal_details

      within(education_rows.first) do
        fill_in "Level *", with: "Bachelor"
        fill_in "Institute *", with: "Tribhuvan University"
        fill_in "Completed *", with: "2018"
        fill_in "Percentage / GPA *", with: "78"
      end

      click_on "Add education"
      expect(page).to have_field("Institute *", count: 2)
      within(education_rows.last) do
        fill_in "Level *", with: "Master"
        fill_in "Institute *", with: "Kathmandu University"
        fill_in "Completed *", with: "2021"
        fill_in "Percentage / GPA *", with: "3.6"
      end

      fill_in "Company *", with: "Himalayan Software"
      fill_in "Position *", with: "Engineer"
      fill_in "Job description *", with: "Built Rails apps"
      fill_in "From *", with: "Jan 2019"
      check "I currently work here"

      click_on "Add project"
      fill_in "Project title", with: "Resume builder"
      fill_in "Description", with: "PDF resumes", exact: true

      click_on "Save resume"

      expect(page).to have_text("Your resume has been saved.")
      expect(page).to have_text("Tribhuvan University")
      expect(page).to have_text("Kathmandu University")
      expect(page).to have_text("Jan 2019 – Present")
      expect(page).to have_text("Resume builder")

      resume = user.reload.resume
      expect(resume.educations.count).to eq(2)
      expect(resume.experiences.sole.projects.sole.pname).to eq("Resume builder")
    end

    it "drops an unsaved row when it's removed" do
      click_on "Add education"
      expect(page).to have_field("Institute *", count: 2)

      within(education_rows.last) { click_on "Remove education" }

      expect(page).to have_field("Institute *", count: 1)
    end

    it "hides and clears the end date for a current job" do
      fill_in "To", with: "Jun 2020"

      check "I currently work here"
      expect(page).to have_no_field("To")

      uncheck "I currently work here"
      expect(page).to have_field("To", with: "")
    end
  end

  describe "editing a resume" do
    # Built together with the resume: sign_in hands the server this same
    # in-memory user, so rows created afterwards wouldn't be in its cache.
    let!(:resume) do
      create(:resume, user: user, educations: [
        build(:education),
        build(:education, institute: "Kathmandu University")
      ])
    end

    it "deletes a saved education row on save" do
      visit edit_resume_path(resume)
      expect(page).to have_field("Institute *", count: 2)

      within(education_rows.find { |row| row.has_field?("Institute *", with: "Kathmandu University") }) do
        click_on "Remove education"
      end
      expect(page).to have_field("Institute *", count: 1)

      click_on "Save resume"

      expect(page).to have_text("Your resume has been updated.")
      expect(page).to have_no_text("Kathmandu University")
      expect(resume.educations.reload.count).to eq(1)
    end
  end
end
