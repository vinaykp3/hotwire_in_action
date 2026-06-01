class AddDefaultsToTasks < ActiveRecord::Migration[7.2]
  def change
    change_column_default :tasks, :completed, from: nil, to: false
    change_column_default :tasks, :priority, from: nil, to: 0
  end
end
