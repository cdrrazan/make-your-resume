# frozen_string_literal: true

# == Schema Information
#
# Table name: resumes
#
#  id         :integer          not null, primary key
#  email      :string
#  website    :string
#  skill      :text
#  interest   :text
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :integer
#  fname      :string
#  mname      :string
#  lname      :string
#  street     :string
#  district   :string
#  country    :string
#  land       :string
#  mobile     :string
#

# A user's resume: contact details, skills and interests, plus nested
# {Education} and {Experience} entries.
#
# Each {User} has at most one resume, and it's rendered both as HTML and as
# a PDF (see ResumesController#show).
class Resume < ApplicationRecord
  belongs_to :user

  has_many :educations, inverse_of: :resume, dependent: :destroy

  has_many :experiences, inverse_of: :resume, dependent: :destroy

  # The whole resume, including education and experience rows, is saved
  # from one form submission.
  accepts_nested_attributes_for :educations, :experiences, allow_destroy: true

  validates :fname, :lname, :street, :district, :country, :land,
            :mobile, :email, :website, :skill, :interest,
            presence: true

  # A resume needs at least one education and one experience entry.
  validates :educations, :experiences, presence: true

  # The name as printed on the resume, capitalized, skipping a blank middle
  # name.
  #
  # @return [String]
  # @example
  #   Resume.new(fname: "asha", mname: "", lname: "gurung").full_name #=> "Asha Gurung"
  def full_name
    [ fname, mname, lname ].compact_blank.map(&:capitalize).join(" ")
  end

  # The country's display name.
  #
  # New resumes store an ISO 3166 code from the country dropdown; resumes
  # saved before it store the name as typed, which is returned unchanged.
  #
  # @return [String, nil]
  def country_name
    ISO3166::Country[country]&.common_name || country
  end
end
