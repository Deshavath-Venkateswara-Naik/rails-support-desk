FactoryBot.define do
  factory :ticket do
    sequence(:title) { |n| "Ticket #{n}" }
    description { "Something is broken." }
    priority { :medium }
    status { :open }
    association :customer
  end
end
