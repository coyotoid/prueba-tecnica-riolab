class AddDefaultToQuizStatus < ActiveRecord::Migration[8.1]
  def change
    change_column_default :quizzes, :status, from: nil, to: 0
  end
end
