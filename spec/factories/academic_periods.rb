FactoryBot.define do
  factory :academic_period do
    association :organization
    sequence(:name) { |n| "Periodo #{n}" }
    sequence(:code) { |n| "2024-#{n}" }
    start_date { 1.month.ago }
    end_date { 5.months.from_now }
    status { :active }

    trait :planned do
      status { :planned }
    end

    trait :finished do
      status { :finished }
    end
  end
end
