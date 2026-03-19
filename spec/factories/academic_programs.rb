FactoryBot.define do
  factory :academic_program do
    association :organization
    sequence(:name) { |n| "Programa Académico #{n}" }
    sequence(:code) { |n| "PA-#{n}" }
    description { "Descripción del programa académico" }
    active { true }

    trait :with_coordinator do
      association :coordinator, factory: :user, role: :coordinator
    end
  end
end
