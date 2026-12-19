FactoryBot.define do
  factory :status_change do
    association :ticket
    association :changed_by, factory: :agent
    from_status { "open" }
    to_status { "in_progress" }
  end
end
