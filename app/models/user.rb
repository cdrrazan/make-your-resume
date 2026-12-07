# frozen_string_literal: true

# == Schema Information
#
# Table name: users
#
#  id                     :integer          not null, primary key
#  email                  :string           default(""), not null
#  encrypted_password     :string           default(""), not null
#  reset_password_token   :string
#  reset_password_sent_at :datetime
#  remember_created_at    :datetime
#  sign_in_count          :integer          default(0), not null
#  current_sign_in_at     :datetime
#  last_sign_in_at        :datetime
#  current_sign_in_ip     :string
#  last_sign_in_ip        :string
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#

# An account holder, authenticated with Devise. Owns at most one {Resume}.
class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable and :omniauthable

  has_one :resume

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :trackable, :validatable
  # NOTE: this bare symbol is a no-op. It isn't passed to +devise+, so the
  # confirmable module is not enabled (and the users table has no
  # confirmation columns).
  :confirmable
end
