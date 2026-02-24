class Attempt < ApplicationRecord
  belongs_to :user
  belongs_to :quiz
  has_many :answers, dependent: :destroy

  validate :quiz_must_be_published

  scope :completed, -> { where.not(completed_at: nil) }
  scope :in_progress, -> { where(completed_at: nil) }

  def completed?
    completed_at.present?
  end

  def complete!
    return if completed?
    correct_count = answers.joins(:option).where(options: { correct: true }).count
    update!(completed_at: Time.current, score: correct_count)
  end

  def score_percentage
    return 0 if quiz.total_questions.zero?
    (score.to_f / quiz.total_questions * 100).round(1)
  end

  private

  def quiz_must_be_published
    errors.add(:quiz, "must be published") unless quiz&.published?
  end
end
