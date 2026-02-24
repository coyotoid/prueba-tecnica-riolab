# app/controllers/admin/questions_controller.rb
module Admin
  class QuestionsController < ApplicationController
    include AdminAuthorization

    before_action :set_quiz
    before_action :set_question, only: %i[show edit update destroy]

    def new
      @question = @quiz.questions.build
      4.times { @question.options.build }
    end

    def create
      @question = @quiz.questions.build(question_params)
      @question.position = @quiz.questions.count + 1
      set_correct_option

      if @question.save
        redirect_to admin_quiz_path(@quiz), notice: "Question added."
      else
        4.times { @question.options.build } if @question.options.empty?
        render :new, status: :unprocessable_entity
      end
    end

    def update
      @question.assign_attributes(question_params)
      set_correct_option

      if @question.save
        redirect_to admin_quiz_path(@quiz), notice: "Question updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def show
    end

    def edit
      (4 - @question.options.count).times { @question.options.build }
    end

    def destroy
      @question.destroy
      redirect_to admin_quiz_path(@quiz), notice: "Question removed."
    end

    private

    def set_quiz
      @quiz = Current.user.quizzes.find(params[:quiz_id])
    end

    def set_question
      @question = @quiz.questions.find(params[:id])
    end

    def question_params
      params.require(:question).permit(
        :body, :media,
        options_attributes: %i[id body correct _destroy]
      )
    end

    private

    def set_correct_option
      correct_index = params[:correct_option]&.to_i
      @question.options.each_with_index do |option, i|
        option.correct = (i == correct_index)
      end
    end
  end
end
