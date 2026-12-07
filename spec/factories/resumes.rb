FactoryBot.define do
  factory :resume do
    user
    fname { "Asha" }
    mname { "Kumari" }
    lname { "Gurung" }
    street { "Patan Dhoka" }
    district { "Lalitpur" }
    country { "NP" }
    land { "01-5551234" }
    mobile { "9800000000" }
    email { "asha@example.com" }
    website { "asha.dev" }
    skill { "Ruby on Rails, PostgreSQL" }
    interest { "Developer tooling" }

    after(:build) do |resume|
      resume.educations << build(:education, resume: resume) if resume.educations.empty?
      resume.experiences << build(:experience, resume: resume) if resume.experiences.empty?
    end
  end
end
