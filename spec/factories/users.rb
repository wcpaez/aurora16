FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    first_name { "John" }
    last_name { "Doe" }
    password { "password123" }
    admin { false }
    active_courses_limit { 3 }
    confirmed_at { 1.day.ago }

    trait :admin do
      admin { true }
    end

    trait :at_limit do
      active_courses_limit { 1 }
    end
  end
end
