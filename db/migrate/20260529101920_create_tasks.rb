class CreateTasks < ActiveRecord::Migration[7.2]
  def change
    create_table :tasks do |t|
      t.string :title
      t.text :description
      t.date :due_date
      t.integer :priority
      t.boolean :completed
      t.datetime :completed_at
      t.references :task_list, null: false, foreign_key: true

      t.timestamps
    end
  end
end
