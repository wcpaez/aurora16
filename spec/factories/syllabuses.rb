FactoryBot.define do
  factory :syllabus do
    association :teaching_assignment
    start_date { Date.current }
    end_date { Date.current + 16.weeks }
    academic_approach { "Enfoque académico de prueba" }
    status { :pending }
    review_status { :draft }

    after(:create) do |syllabus|
      # Create at least one syllabus week for testing
      create(:syllabus_week, syllabus: syllabus, week_number: 1) unless syllabus.syllabus_weeks.any?
    end
  end
end
