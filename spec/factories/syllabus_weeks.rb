FactoryBot.define do
  factory :syllabus_week do
    association :syllabus
    sequence(:week_number) { |n| n }
    week_type { :regular }
    start_date { Date.current }
    end_date { Date.current + 6.days }

    session_name { "Sesión de aprendizaje #{week_number}" }
    capacity_indicator { "Indicador de capacidad" }
    content_description { "Descripción del contenido" }
    session_indicators { "Indicadores de sesión" }
    evaluation_instrument { "Rúbrica" }

    trait :regular do
      week_type { :regular }
    end

    trait :recovery_process do
      week_type { :recovery_process }
    end

    trait :recovery_evaluation do
      week_type { :recovery_evaluation }
    end
  end
end
