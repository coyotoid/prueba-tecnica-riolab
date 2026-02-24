class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy

  has_many :quizzes, dependent: :destroy
  has_many :attempts, dependent: :destroy

  enum :role, { player: 0, admin: 1 }

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  validates :email_address, presence: true, uniqueness: true
  validates :role, presence: true

  def generate_api_token
    token = SecureRandom.hex(32)
    update!(api_token: token)
    token
  end

  def invalidate_api_token
    update!(api_token: nil)
  end
end
