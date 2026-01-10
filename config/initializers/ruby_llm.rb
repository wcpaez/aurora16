# frozen_string_literal: true

# RubyLLM configuration for AI-powered syllabus generation
# https://github.com/crmne/ruby_llm

RubyLLM.configure do |config|
  # OpenAI API key from environment variable
  config.openai_api_key = ENV["OPENAI_API_KEY"]

  # Default model for syllabus generation
  # gpt-4o-mini provides good quality at lower cost
  config.default_model = "gpt-4o-mini"

  # Request timeout in seconds (60s per LLM call as per design)
  config.request_timeout = 60
end
