# frozen_string_literal: true

module SyllabusServices
  # Wrapper for LLM calls with consistent configuration
  class LlmClient
    def self.ask(prompt)
      chat = RubyLLM.chat(model: RubyLLM.config.default_model)
      response = chat.ask(prompt)
      response.content
    end
  end
end
