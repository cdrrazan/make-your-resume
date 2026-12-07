FactoryBot.define do
  factory :project do
    experience
    pname { "Resume builder" }
    description { "A Rails app that renders resumes as PDF" }
    startdate { "2020-01-01" }
    enddate { "2020-06-30" }
  end
end
