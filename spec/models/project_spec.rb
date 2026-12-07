require "rails_helper"

RSpec.describe Project do
  it "belongs to an experience" do
    expect(create(:project).experience).to be_a(Experience)
  end
end
