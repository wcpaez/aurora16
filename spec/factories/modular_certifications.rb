FactoryBot.define do
  factory :modular_certification do
    association :curriculum_plan
    sequence(:name) { |n| "Módulo #{n}" }
    sequence(:position) { |n| n }
    competencies { "Competencias del módulo" }
    duration_hours { 200 }
  end
end
