# app/controllers/player/attempts_controller.rb
module Player
  class AttemptsController < ApplicationController
    include PlayerAuthorization

    before_action :set_attempt, only: %i[show submit]

    def create
      quiz = Quiz.published.find(params[:quiz_id])
      @attempt = Current.user.attempts.in_progress.find_by(quiz: quiz)
      @attempt ||= Current.user.attempts.create!(quiz: quiz)

      redirect_to player_attempt_path(@attempt)
    end

    def show
      @quiz = @attempt.quiz
      @questions = @quiz.questions.includes(:options)

      if @attempt.completed?
        render :result
      else
        render :show
      end
    end

    def submit
      if @attempt.completed?
        redirect_to player_attempt_path(@attempt), alert: "Already completed."
        return
      end

      answers_params = params.permit(answers: {})[:answers] || {}
      answers_params.each do |question_id, option_id|
        next if option_id.blank?
        @attempt.answers.find_or_initialize_by(question_id: question_id).tap do |a|
          a.option_id = option_id
          a.save!
        end
      end

      @attempt.complete!
      redirect_to player_attempt_path(@attempt), notice: "Quiz completed!"
    end

    private

    def set_attempt
      @attempt = Current.user.attempts.find(params[:id])
    end
  end
end
