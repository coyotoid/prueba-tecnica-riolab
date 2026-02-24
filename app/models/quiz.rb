class Quiz < ApplicationRecord
  belongs_to :user
  has_many :questions, -> { order(:position) }, dependent: :destroy
  has_many :attempts, dependent: :destroy
  has_one_attached :cover_image

  enum :status, { draft: 0, published: 1 }, default: :draft

  validates :title, presence: true

  scope :published, -> { where(status: :published) }

  def total_questions
    questions.count
  end

  def publishable?
    draft? && questions.any? && questions.all? { |q| q.options.where(correct: true).exists? }
  end
end
