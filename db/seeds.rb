# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

Answer.destroy_all
Attempt.destroy_all
Option.destroy_all
Question.destroy_all
Quiz.destroy_all
User.destroy_all

wolf_quiz = admin.quizzes.create!(
  title: "A quiz about wolves",
  description: "Test your knowledge about wolves! :3"
)

def populate_quiz(quiz, data)
  data.each_with_index do |qdata, i|
    question = quiz.questions.create!(
      body: qdata[:body],
      position: i + 1
    )
    qdata[:options].each do |o|
      question.options.create!(o)
    end
  end
end

populate_quiz(
  wolf_quiz,
  [
    {
      body: "What is the scientific name for the gray wolf?",
      options: [
        { body: "Canis lupus", correct: true },
        { body: "Canis familiaris", correct: false },
        { body: "Canis latrans", correct: false },
        { body: "Canis aureus", correct: false }
      ]
    },
    {
      body: "How many members does a typical wolf pack have?",
      options: [
        { body: "2 to 3", correct: false },
        { body: "5 to 10", correct: true },
        { body: "20 to 30", correct: false },
        { body: "50 or more", correct: false }
      ]
    },
    {
      body: "What is the leader of a wolf pack called?",
      options: [
        { body: "Beta", correct: false },
        { body: "Omega", correct: false },
        { body: "Alpha", correct: true },
        { body: "Sigma", correct: false }
      ]
    },
    {
      body: "How do wolves primarily communicate over long distances?",
      options: [
        { body: "Barking", correct: false },
        { body: "Howling", correct: true },
        { body: "Growling", correct: false },
        { body: "Whining", correct: false }
      ]
    },
    {
      body: "Where are wolves NOT found in the wild?",
      options: [
        { body: "North America", correct: false },
        { body: "Europe", correct: false },
        { body: "Antarctica", correct: true },
        { body: "Asia", correct: false }
      ]
    }
  ]
)

wolf_quiz.published!
