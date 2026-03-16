FactoryBot.define do
  factory :didactic_unit do
    association :modular_certification
    association :curriculum_plan
    sequence(:name) { |n| "Unidad Didáctica #{n}" }
    sequence(:code) { |n| "UD-#{n}" }
    capacity_type { :technical }
    capacity_description { "Descripción de la capacidad" }
    theoretical_credits { 2 }
    practical_credits { 3 }
    theoretical_hours { 32 }
    practical_hours { 48 }
    recommended_semester { 1 }
  end
end
