module Api
  module V1
    class QuestionsController < BaseController
      before_action :require_admin!
      before_action :set_quiz

      def create
        question = @quiz.questions.build(question_params)
        question.position = @quiz.questions.count + 1
        set_correct_option(question)

        if question.save
          render json: question_json(question), status: :created
        else
          render json: { errors: question.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        question = @quiz.questions.find(params[:id])
        question.assign_attributes(question_params)
        set_correct_option(question)

        if question.save
          render json: question_json(question)
        else
          render json: { errors: question.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        question = @quiz.questions.find(params[:id])
        question.destroy
        render json: { message: "Question deleted" }
      end

      private

      def set_quiz
        @quiz = current_api_user.quizzes.find(params[:quiz_id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Not found" }, status: :not_found
      end

      def question_params
        params.permit(:body, options_attributes: %i[body correct])
      end

      def set_correct_option(question)
        correct_index = params[:correct_option]&.to_i
        return unless correct_index

        question.options.each_with_index do |option, i|
          option.correct = (i == correct_index)
        end
      end

      def question_json(question)
        {
          id: question.id,
          body: question.body,
          position: question.position,
          options: question.options.map do |o|
            { id: o.id, body: o.body, correct: o.correct }
          end
        }
      end
    end
  end
end
