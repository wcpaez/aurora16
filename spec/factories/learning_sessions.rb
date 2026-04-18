FactoryBot.define do
  factory :learning_session do
    transient do
      syllabus_week { nil }
    end

    syllabus_week_id do
      if syllabus_week
        syllabus_week.id
      else
        # Create a complete unique setup for each learning_session
        organization = create(:organization)
        academic_program = create(:academic_program, organization: organization)
        curriculum_plan = create(:curriculum_plan, academic_program: academic_program)
        modular_certification = create(:modular_certification, curriculum_plan: curriculum_plan)
        didactic_unit = create(:didactic_unit, modular_certification: modular_certification, curriculum_plan: curriculum_plan)
        academic_period = create(:academic_period, organization: organization)
        course_offering = create(:course_offering, academic_period: academic_period, didactic_unit: didactic_unit)
        user = create(:user)
        teaching_assignment = create(:teaching_assignment, course_offering: course_offering, user: user)
        syllabus = create(:syllabus, teaching_assignment: teaching_assignment)
        # Use the first week created by the syllabus factory
        syllabus.syllabus_weeks.first.id
      end
    end

    status { :pending }
    llm_model { nil }
    generation_duration_seconds { nil }
    completed_at { nil }

    trait :generating do
      status { :generating }
    end

    trait :completed do
      status { :completed }
      llm_model { 'gpt-4' }
      generation_duration_seconds { 120 }
      completed_at { Time.current }
    end

    trait :failed do
      status { :failed }
    end
  end
end
