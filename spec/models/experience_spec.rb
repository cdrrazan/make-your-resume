require "rails_helper"

RSpec.describe Experience do
  %i[company position jobdetail startdate].each do |attribute|
    it "requires #{attribute}" do
      experience = build(:experience, attribute => nil)

      expect(experience).not_to be_valid
      expect(experience.errors[attribute]).to be_present
    end
  end

  it "doesn't require an end date, so a current job can stay open" do
    expect(build(:experience, enddate: nil)).to be_valid
  end

  it "ignores project rows left completely blank in the form" do
    experience = build(:experience, projects_attributes: [ { pname: "", description: "", startdate: "", enddate: "" } ])

    expect(experience.projects).to be_empty
  end

  it "deletes its projects when deleted" do
    project = create(:project)

    expect { project.experience.destroy }.to change(Project, :count).by(-1)
  end
end
