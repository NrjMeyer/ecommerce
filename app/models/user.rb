class User < ApplicationRecord
  has_secure_password
  has_many :orders, dependent: :destroy

  enum :role, { customer: 0, admin: 1 }

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 6 }, if: -> { new_record? || password.present? }
end
