# frozen_string_literal: true

# == Schema Information
#
# Table name: experiences
#
#  id         :integer          not null, primary key
#  company    :string
#  position   :string
#  jobdetail  :text
#  startdate  :text
#  enddate    :text
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  resume_id     :integer
#

# A job on a {Resume}, with the projects done in that role.
#
# +startdate+ and +enddate+ are stored as text exactly as entered in the
# datepicker; +enddate+ is optional so a current job can be left open.
class Experience < ApplicationRecord
  belongs_to :resume, optional: true

  validates :company, :position, :jobdetail, :startdate, presence: true

  has_many :projects, inverse_of: :experience, dependent: :destroy

  # Lets the resume form create, update and remove projects inside each
  # experience in a single submission. Rows left completely blank are
  # skipped, since projects are optional.
  accepts_nested_attributes_for :projects, allow_destroy: true, reject_if: :all_blank
end
