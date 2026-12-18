FactoryBot.define do
  factory :user, aliases: [ :customer ] do
    sequence(:email_address) { |n| "user#{n}@example.com" }
    sequence(:name) { |n| "User #{n}" }
    password { "password123" }
    role { :customer }

    factory :agent do
      role { :agent }
    end
  end
end
