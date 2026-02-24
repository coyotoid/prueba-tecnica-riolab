class Answer < ApplicationRecord
  belongs_to :attempt
  belongs_to :question
  belongs_to :option

  validates :question_id, uniqueness: { scope: :attempt_id, message: "already answered" }
  validate :option_belongs_to_question

  def correct?
    option.correct?
  end

  private

  def option_belongs_to_question
    errors.add(:option, "must belong to the question") unless option&.question_id == question_id
  end
end
