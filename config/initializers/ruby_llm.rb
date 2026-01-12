# frozen_string_literal: true

# RubyLLM configuration for AI-powered syllabus generation
# https://github.com/crmne/ruby_llm

RubyLLM.configure do |config|
  # Gemini API key from environment variable
  config.gemini_api_key = ENV["GEMINI_API_KEY"]

  # Default model for syllabus generation
  # gemini-3-flash-preview - latest flash model with good balance of speed/quality
  config.default_model = "gemini-3-flash-preview"

  # Request timeout in seconds (60s per LLM call as per design)
  config.request_timeout = 60
end
