FactoryBot.define do
  factory :learning_session_section do
    transient do
      learning_session { nil }
    end

    learning_session_id do
      if learning_session
        learning_session.id
      else
        create(:learning_session).id
      end
    end

    section_type { :general_info }
    position { 1 }
    status { :pending }
    content { nil }
    error_message { nil }
    generated_at { nil }
    edited_at { nil }

    trait :generating do
      status { :generating }
    end

    trait :completed do
      status { :completed }
      content { 'Generated content for this section' }
      generated_at { Time.current }
    end

    trait :error do
      status { :error }
      error_message { 'Failed to generate content' }
    end

    trait :edited do
      edited_at { Time.current }
    end

    # Traits for different section types
    trait :general_info do
      section_type { :general_info }
      position { 1 }
    end

    trait :didactic_sequence_inicio do
      section_type { :didactic_sequence_inicio }
      position { 2 }
    end

    trait :didactic_sequence_proceso do
      section_type { :didactic_sequence_proceso }
      position { 3 }
    end

    trait :didactic_sequence_cierre do
      section_type { :didactic_sequence_cierre }
      position { 4 }
    end

    trait :evaluation_activity do
      section_type { :evaluation_activity }
      position { 5 }
    end

    trait :evaluation_instrument do
      section_type { :evaluation_instrument }
      position { 6 }
    end
  end
end
