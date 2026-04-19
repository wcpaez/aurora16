FactoryBot.define do
  factory :learning_session_section do
    learning_session { nil }
    section_type { 1 }
    position { 1 }
    status { 1 }
    content { "MyText" }
    error_message { "MyText" }
    generated_at { "2026-04-18 19:05:21" }
    edited_at { "2026-04-18 19:05:21" }
  end
end
