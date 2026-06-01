class TasksController < ApplicationController
  before_action :set_task_list
  before_action :set_task, only: [:edit, :update, :destroy, :toggle]

  def index
    @tasks = @task_list.tasks
    @tasks = apply_filter(@tasks)
    @tasks = apply_sort(@tasks)

    respond_to do |format|
      format.html { render partial: "tasks/tasks_list", locals: { tasks: @tasks, task_list: @task_list } }
      format.turbo_stream { render turbo_stream: turbo_stream.replace("tasks_container", partial: "tasks/tasks_list", locals: { tasks: @tasks, task_list: @task_list }) }
    end
  end

  def create
    @task = @task_list.tasks.build(task_params)

    if @task.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to task_list_path(@task_list) }
      end
    else
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace("new_task_form", partial: "tasks/form", locals: { task: @task, task_list: @task_list }), status: :unprocessable_entity }
        format.html { redirect_to task_list_path(@task_list), alert: "Task could not be created." }
      end
    end
  end

  def edit
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.replace(@task, partial: "tasks/form", locals: { task: @task, task_list: @task_list }) }
      format.html { redirect_to task_list_path(@task_list) }
    end
  end

  def update
    if @task.update(task_params)
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace(@task, partial: "tasks/task", locals: { task: @task, task_list: @task_list }) }
        format.html { redirect_to task_list_path(@task_list) }
      end
    else
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace(@task, partial: "tasks/form", locals: { task: @task, task_list: @task_list }), status: :unprocessable_entity }
        format.html { redirect_to task_list_path(@task_list), alert: "Task could not be updated." }
      end
    end
  end

  def destroy
    @task.destroy

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to task_list_path(@task_list) }
    end
  end

  def toggle
    @task.update(
      completed: !@task.completed,
      completed_at: @task.completed? ? nil : Time.current
    )

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to task_list_path(@task_list) }
    end
  end

  private

  def set_task_list
    @task_list = current_user.task_lists.find(params[:task_list_id])
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end

  def set_task
    @task = @task_list.tasks.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end

  def task_params
    params.require(:task).permit(:title, :description, :due_date, :priority)
  end

  def apply_filter(tasks)
    case params[:filter]
    when "active"
      tasks.where(completed: false)
    when "completed"
      tasks.where(completed: true)
    else
      tasks
    end
  end

  def apply_sort(tasks)
    case params[:sort]
    when "due_date"
      tasks.order(Arel.sql("due_date IS NULL, due_date ASC"))
    when "priority"
      tasks.order(priority: :desc)
    else
      tasks.order(created_at: :desc)
    end
  end
end
