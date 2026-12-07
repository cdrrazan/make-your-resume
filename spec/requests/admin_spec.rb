require "rails_helper"

RSpec.describe "Admin dashboard" do
  it "is hidden from signed-out visitors" do
    get "/myc-adminit"

    expect(response).to have_http_status(:not_found)
  end

  it "is hidden from signed-in users who aren't admins" do
    sign_in create(:user)

    get "/myc-adminit"

    expect(response).to have_http_status(:not_found)
  end

  it "opens for admins" do
    sign_in create(:user, :admin)

    get "/myc-adminit"

    expect(response).to have_http_status(:ok)
  end
end
