FactoryBot.define do
  factory :comment do
    association :ticket
    association :user, factory: :agent
    body { "A comment." }
    internal { false }
  end
end
