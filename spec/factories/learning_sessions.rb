FactoryBot.define do
  factory :learning_session do
    syllabus_week { nil }
    status { 1 }
    review_status { 1 }
    llm_model { "MyString" }
    generation_duration_seconds { 1 }
    completed_at { "2026-04-18 19:05:02" }
  end
end
