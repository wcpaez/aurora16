FactoryBot.define do
  factory :organization do
    sequence(:name) { |n| "Organization #{n}" }
    description { "A test educational institution" }
    active { true }

    trait :inactive do
      active { false }
    end
  end
end
