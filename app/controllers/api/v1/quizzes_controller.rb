module Api
  module V1
    class QuizzesController < BaseController
      before_action :require_admin!, only: %i[create update publish]
      before_action :set_quiz, only: %i[show update publish]

      def index
        quizzes = if current_api_user.admin?
                    current_api_user.quizzes
                  else
                    Quiz.published
                  end

        render json: quizzes.map { |q| quiz_json(q) }
      end

      def show
        render json: quiz_json(@quiz, include_questions: true)
      end

      def create
        quiz = current_api_user.quizzes.build(quiz_params)

        if quiz.save
          render json: quiz_json(quiz), status: :created
        else
          render json: { errors: quiz.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if @quiz.update(quiz_params)
          render json: quiz_json(@quiz)
        else
          render json: { errors: @quiz.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def publish
        if @quiz.publishable?
          @quiz.published!
          render json: quiz_json(@quiz)
        else
          render json: { errors: ["Cannot publish. Ensure all questions have a correct option."] }, status: :unprocessable_entity
        end
      end

      private

      def set_quiz
        @quiz = if current_api_user.admin?
                  current_api_user.quizzes.find(params[:id])
                else
                  Quiz.published.find(params[:id])
                end
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Not found" }, status: :not_found
      end

      def quiz_params
        params.permit(:title, :description)
      end

      def quiz_json(quiz, include_questions: false)
        data = {
          id: quiz.id,
          title: quiz.title,
          description: quiz.description,
          status: quiz.status,
          total_questions: quiz.total_questions,
          created_at: quiz.created_at
        }

        if include_questions
          data[:questions] = quiz.questions.includes(:options).map do |q|
            {
              id: q.id,
              body: q.body,
              position: q.position,
              options: q.options.map { |o| { id: o.id, body: o.body } }
            }
          end
        end

        data
      end
    end
  end
end
