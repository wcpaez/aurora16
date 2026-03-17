FactoryBot.define do
  factory :curriculum_plan do
    association :academic_program
    sequence(:name) { |n| "Plan Curricular #{n}" }
    duration_years { 3 }
    total_credits { 120 }
    active_from { 1.year.ago }
    active_until { 2.years.from_now }
    active { true }
  end
end
