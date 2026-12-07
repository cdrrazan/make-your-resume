require "rails_helper"

RSpec.describe Education do
  %i[level institute year percentage].each do |attribute|
    it "requires #{attribute}" do
      education = build(:education, attribute => nil)

      expect(education).not_to be_valid
      expect(education.errors[attribute]).to be_present
    end
  end
end
