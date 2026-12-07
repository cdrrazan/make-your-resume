require "rails_helper"

RSpec.describe "Authentication", type: :system do
  it "signs up a new user and sends them to their resume" do
    visit root_path
    within("nav") { click_on "Sign up" }

    fill_in "Email", with: "new-user@example.com"
    fill_in "Password", with: "password123"
    fill_in "Password confirmation", with: "password123"
    click_button "Sign up"

    expect(page).to have_text("Welcome! You have signed up successfully.")
    expect(User.find_by(email: "new-user@example.com")).to be_present
  end

  it "logs a user in and out" do
    user = create(:user)

    visit root_path
    within("nav") { click_on "Log in" }
    fill_in "Email", with: user.email
    fill_in "Password", with: "password123"
    click_button "Log in"

    expect(page).to have_text("Signed in successfully.")
    within("nav") { expect(page).to have_button("Sign out") }

    within("nav") { click_on "Sign out" }

    expect(page).to have_text("Signed out successfully.")
    within("nav") { expect(page).to have_link("Log in") }
  end

  it "rejects a wrong password" do
    user = create(:user)

    visit new_user_session_path
    fill_in "Email", with: user.email
    fill_in "Password", with: "wrong-password"
    click_button "Log in"

    expect(page).to have_text("Invalid email or password.")
  end

  it "deletes the account together with its resume" do
    user = create(:user)
    create(:resume, user: user)
    sign_in user

    visit edit_user_registration_path
    click_on "Delete my account"

    expect(page).to have_text("Your account has been successfully cancelled.")
    expect(User.exists?(user.id)).to be(false)
    expect(Resume.count).to eq(0)
  end
end
