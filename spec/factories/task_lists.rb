FactoryBot.define do
  factory :task_list do
    sequence(:name) { |n| "Task List #{n}" }
    association :user
  end
end
