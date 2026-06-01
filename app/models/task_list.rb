class TaskList < ApplicationRecord
  belongs_to :user
  has_many :tasks, dependent: :destroy

  validates :name, presence: true

  # Broadcast name changes to subscribers viewing this task list
  after_update_commit :broadcast_task_list_updated, if: :saved_change_to_name?

  private

  def broadcast_task_list_updated
    broadcast_replace_to self,
      target: "task_list_header",
      html: "<h1 id=\"task_list_header\">#{ERB::Util.html_escape(name)}</h1>"
  end
end
