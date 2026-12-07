# frozen_string_literal: true

# == Schema Information
#
# Table name: projects
#
#  id            :integer          not null, primary key
#  pname         :string
#  description   :text
#  startdate     :string
#  enddate       :string
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  resume_id        :integer
#  experience_id :integer
#

# A project done as part of an {Experience}.
#
# The +projects+ table also has a +resume_id+ column, but the association
# only goes through the experience.
class Project < ApplicationRecord
  belongs_to :experience, optional: true
end
