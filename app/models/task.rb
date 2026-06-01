class Task < ApplicationRecord
  belongs_to :task_list

  enum :priority, { low: 0, medium: 1, high: 2 }

  validates :title, presence: true
  validates :priority, inclusion: { in: priorities.keys }

  after_initialize :set_defaults, if: :new_record?

  # Real-time broadcasting via ActionCable + Turbo Streams
  after_create_commit :broadcast_task_created
  after_update_commit :broadcast_task_updated
  after_destroy_commit :broadcast_task_destroyed

  private

  def set_defaults
    self.completed = false if completed.nil?
    self.priority ||= "low"
  end

  def broadcast_task_created
    broadcast_append_to task_list, target: "tasks_container", partial: "tasks/task", locals: { task: self, task_list: task_list }
    broadcast_completion_count
    broadcast_task_count
  end

  def broadcast_task_updated
    broadcast_replace_to task_list, partial: "tasks/task", locals: { task: self, task_list: task_list }
    broadcast_completion_count
  end

  def broadcast_task_destroyed
    broadcast_remove_to task_list
    broadcast_completion_count
    broadcast_task_count
  end

  def broadcast_completion_count
    completed_count = task_list.tasks.where(completed: true).count
    total_count = task_list.tasks.count

    broadcast_replace_to task_list,
      target: "completion_count",
      html: "<p id=\"completion_count\">#{completed_count} / #{total_count} completed</p>"
  end

  def broadcast_task_count
    user = task_list.user
    count = task_list.tasks.count
    target_id = "task_count_#{task_list.to_gid_param.parameterize}"

    Turbo::StreamsChannel.broadcast_replace_to(
      [user, :task_lists],
      target: ActionView::RecordIdentifier.dom_id(task_list, :task_count),
      html: "<span id=\"#{ActionView::RecordIdentifier.dom_id(task_list, :task_count)}\" class=\"task-count\">#{count} #{'task'.pluralize(count)}</span>"
    )
  end
end
