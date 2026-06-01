class TaskListsController < ApplicationController
  before_action :set_task_list, only: [:show, :edit, :update, :destroy]

  def index
    @task_lists = current_user.task_lists
    @task_list = TaskList.new
  end

  def show
    @tasks = @task_list.tasks.order(created_at: :desc)
  end

  def create
    @task_list = current_user.task_lists.build(task_list_params)

    if @task_list.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to task_lists_path }
      end
    else
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace("new_task_list_form", partial: "task_lists/form", locals: { task_list: @task_list }), status: :unprocessable_entity }
        format.html { render :index, status: :unprocessable_entity }
      end
    end
  end

  def edit
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.replace(@task_list, partial: "task_lists/form", locals: { task_list: @task_list }) }
      format.html
    end
  end

  def update
    if @task_list.update(task_list_params)
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace(@task_list, partial: "task_lists/task_list", locals: { task_list: @task_list }) }
        format.html { redirect_to task_lists_path }
      end
    else
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace(@task_list, partial: "task_lists/form", locals: { task_list: @task_list }), status: :unprocessable_entity }
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @task_list.destroy

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to task_lists_path }
    end
  end

  private

  def set_task_list
    @task_list = current_user.task_lists.find(params[:id])
  end

  def task_list_params
    params.require(:task_list).permit(:name)
  end
end
