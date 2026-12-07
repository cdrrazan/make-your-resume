require "rails_helper"

RSpec.describe User do
  it "is not an admin by default" do
    expect(create(:user)).not_to be_admin
  end

  it "has at most one resume" do
    user = create(:user)
    resume = create(:resume, user: user)

    expect(user.reload.resume).to eq(resume)
  end

  it "deletes its resume when the user is deleted" do
    user = create(:user)
    create(:resume, user: user)

    expect { user.destroy }.to change(Resume, :count).by(-1)
  end
end
