FactoryBot.define do
  factory :teaching_assignment do
    association :course_offering
    association :user
    formal_name { "Prof. Juan Pérez" }
    work_email { "juan.perez@institution.edu" }
    shift { "Mañana" }
    finished { false }
    assigned_at { Time.current }

    trait :finished do
      finished { true }
    end
  end
end
