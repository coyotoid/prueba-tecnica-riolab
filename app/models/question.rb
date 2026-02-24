class Question < ApplicationRecord
  belongs_to :quiz
  has_many :answers, dependent: :destroy
  has_many :options, dependent: :destroy
  accepts_nested_attributes_for :options, reject_if: :all_blank, allow_destroy: true
  has_one_attached :media

  validates :body, presence: true

  def correct_option
    options.find_by(correct: true)
  end
end
