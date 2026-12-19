FactoryBot.define do
  factory :ticket do
    sequence(:title) { |n| "Ticket #{n}" }
    description { "Something is broken." }
    priority { :medium }
    status { :open }
    association :customer

    # In-progress and resolved tickets must have an agent (database rule).
    trait :in_progress do
      status { :in_progress }
      association :agent
    end

    trait :resolved do
      status { :resolved }
      association :agent
    end

    trait :assigned do
      association :agent
    end
  end
end
