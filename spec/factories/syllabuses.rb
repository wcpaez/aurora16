FactoryBot.define do
  factory :syllabus do
    association :teaching_assignment
    start_date { Date.current }
    end_date { Date.current + 16.weeks }
    academic_approach { "Enfoque académico de prueba" }
    status { :pending }
    review_status { :draft }
  end
end
