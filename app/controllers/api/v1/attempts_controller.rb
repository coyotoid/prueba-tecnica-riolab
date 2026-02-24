module Api
  module V1
    class AttemptsController < BaseController
      before_action :require_player!

      def create
        quiz = Quiz.published.find(params[:quiz_id])
        attempt = current_api_user.attempts.in_progress.find_by(quiz: quiz)
        attempt ||= current_api_user.attempts.create!(quiz: quiz)

        render json: attempt_json(attempt), status: :created
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Not found" }, status: :not_found
      end

      def show
        attempt = current_api_user.attempts.find(params[:id])
        render json: attempt_json(attempt, include_detail: true)
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Not found" }, status: :not_found
      end

      def submit
        attempt = current_api_user.attempts.find(params[:id])

        if attempt.completed?
          return render json: { error: "Attempt already completed" }, status: :unprocessable_entity
        end

        answers = params[:answers] || {}
        answers.each do |question_id, option_id|
          next if option_id.blank?
          attempt.answers.find_or_initialize_by(question_id: question_id).tap do |a|
            a.option_id = option_id
            a.save!
          end
        end

        attempt.complete!
        render json: attempt_json(attempt, include_detail: true)
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Not found" }, status: :not_found
      end

      private

      def attempt_json(attempt, include_detail: false)
        data = {
          id: attempt.id,
          quiz_id: attempt.quiz_id,
          quiz_title: attempt.quiz.title,
          completed: attempt.completed?,
          score: attempt.score,
          total_questions: attempt.quiz.total_questions,
          score_percentage: attempt.completed? ? attempt.score_percentage : nil,
          created_at: attempt.created_at
        }

        if include_detail && attempt.completed?
          data[:answers] = attempt.answers.includes(question: :options, option: {}).map do |a|
            {
              question: a.question.body,
              selected: a.option.body,
              correct: a.correct?,
              correct_answer: a.question.correct_option&.body
            }
          end
        end

        data
      end
    end
  end
end
