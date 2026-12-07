require "rails_helper"

RSpec.describe "Static pages" do
  it "serves the about page as the root page" do
    get root_path

    expect(response).to have_http_status(:ok)
  end

  it "serves the about page" do
    get about_path

    expect(response).to have_http_status(:ok)
  end

  it "serves the contact page" do
    get contact_path

    expect(response).to have_http_status(:ok)
  end

  it "serves the health check" do
    get rails_health_check_path

    expect(response).to have_http_status(:ok)
  end
end
