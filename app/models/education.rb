# frozen_string_literal: true

# == Schema Information
#
# Table name: educations
#
#  id         :integer          not null, primary key
#  level      :string
#  institute  :string
#  year       :string
#  percentage :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  resume_id     :integer
#

# One education entry (degree, school, year, grade) on a {Resume}.
#
# All fields are free text, so +year+ and +percentage+ keep whatever the
# user typed into the form.
class Education < ApplicationRecord
  belongs_to :resume, optional: true

  validates :level, :institute, :year, :percentage,
            presence: true
end
