# app/controllers/admin/quizzes_controller.rb
module Admin
  class QuizzesController < ApplicationController
    include AdminAuthorization

    before_action :set_quiz, only: %i[show edit update destroy publish]

    def index
      @quizzes = Current.user.quizzes.order(created_at: :desc)
    end

    def show
    end

    def new
      @quiz = Quiz.new
    end

    def create
      @quiz = Current.user.quizzes.build(quiz_params)

      if @quiz.save
        redirect_to admin_quiz_path(@quiz), notice: "Quiz created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @quiz.update(quiz_params)
        redirect_to admin_quiz_path(@quiz), notice: "Quiz updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @quiz.destroy
      redirect_to admin_quizzes_path, notice: "Quiz deleted."
    end

    def publish
      if @quiz.publishable?
        @quiz.published!
        redirect_to admin_quiz_path(@quiz), notice: "Quiz published!"
      else
        redirect_to admin_quiz_path(@quiz), alert: "Cannot publish: ensure all questions have a correct option."
      end
    end

    private

    def set_quiz
      @quiz = Current.user.quizzes.find(params[:id])
    end

    def quiz_params
      params.require(:quiz).permit(:title, :description, :cover_image)
    end
  end
end
