require "rails_helper"

RSpec.describe Resume do
  it "is valid with the factory defaults" do
    expect(build(:resume)).to be_valid
  end

  %i[fname lname street district country land mobile email website skill interest].each do |attribute|
    it "requires #{attribute}" do
      resume = build(:resume, attribute => nil)

      expect(resume).not_to be_valid
      expect(resume.errors[attribute]).to be_present
    end
  end

  it "doesn't require a middle name" do
    expect(build(:resume, mname: nil)).to be_valid
  end

  it "requires at least one education" do
    resume = build(:resume)
    resume.educations = []

    expect(resume).not_to be_valid
    expect(resume.errors[:educations]).to be_present
  end

  it "requires at least one experience" do
    resume = build(:resume)
    resume.experiences = []

    expect(resume).not_to be_valid
    expect(resume.errors[:experiences]).to be_present
  end

  it "deletes its educations and experiences when deleted" do
    resume = create(:resume)

    expect { resume.destroy }
      .to change(Education, :count).by(-1)
      .and change(Experience, :count).by(-1)
  end

  describe "#full_name" do
    it "joins first, middle and last names" do
      expect(build(:resume, fname: "asha", mname: "kumari", lname: "gurung").full_name).to eq("Asha Kumari Gurung")
    end

    it "skips a blank middle name" do
      expect(build(:resume, fname: "asha", mname: "", lname: "gurung").full_name).to eq("Asha Gurung")
      expect(build(:resume, mname: nil).full_name).to eq("Asha Gurung")
    end
  end

  describe "#country_name" do
    it "turns the stored country code into its name" do
      expect(build(:resume, country: "NP").country_name).to eq("Nepal")
    end

    it "falls back to the stored value for names saved before the country dropdown" do
      expect(build(:resume, country: "nepal").country_name).to eq("nepal")
    end
  end
end
