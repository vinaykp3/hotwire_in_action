FactoryBot.define do
  factory :task do
    sequence(:title) { |n| "Task #{n}" }
    description { "A sample task description" }
    priority { "low" }
    completed { false }
    association :task_list

    trait :medium_priority do
      priority { "medium" }
    end

    trait :high_priority do
      priority { "high" }
    end

    trait :completed do
      completed { true }
      completed_at { Time.current }
    end

    trait :with_due_date do
      due_date { Date.today + 7.days }
    end
  end
end
