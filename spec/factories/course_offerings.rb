FactoryBot.define do
  factory :course_offering do
    association :academic_period
    association :didactic_unit
    sequence(:section_code) { |n| "A#{n}" }
    modality { :in_person }
    capacity { 30 }
  end
end
