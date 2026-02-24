# app/controllers/player/quizzes_controller.rb
module Player
  class QuizzesController < ApplicationController
    include PlayerAuthorization

    def index
      @quizzes = Quiz.published.includes(:questions).order(created_at: :desc)
    end

    def show
      @quiz = Quiz.published.find(params[:id])
      @existing_attempt = Current.user.attempts.in_progress.find_by(quiz: @quiz)
    end
  end
end
