# frozen_string_literal: true

require 'rails_helper'

RSpec.describe LearningSessionGeneratorService, type: :service do
  let(:organization) { create(:organization, name: 'IEST Test') }
  let(:academic_program) { create(:academic_program, organization: organization) }
  let(:curriculum_plan) { create(:curriculum_plan, academic_program: academic_program) }
  let(:modular_certification) { create(:modular_certification, curriculum_plan: curriculum_plan) }
  let(:didactic_unit) do
    create(:didactic_unit,
      modular_certification: modular_certification,
      curriculum_plan: curriculum_plan,
      name: 'Programación Web',
      code: 'PW101',
      theoretical_hours: 48,
      practical_hours: 72,
      capacity_description: 'Desarrolla aplicaciones web'
    )
  end
  let(:academic_period) { create(:academic_period, organization: organization, status: :active) }
  let(:course_offering) { create(:course_offering, academic_period: academic_period, didactic_unit: didactic_unit) }
  let(:user) { create(:user) }
  let(:teaching_assignment) { create(:teaching_assignment, course_offering: course_offering, user: user) }
  let(:syllabus) { create(:syllabus, teaching_assignment: teaching_assignment) }
  let(:syllabus_week) do
    create(:syllabus_week,
      syllabus: syllabus,
      week_number: 2,
      week_type: :regular,
      start_date: Date.today,
      end_date: Date.today + 6.days,
      session_name: 'Introducción a HTML',
      capacity_indicator: 'Crea páginas web básicas usando HTML',
      session_indicators: 'Indicador 1, Indicador 2',
      evaluation_instrument: 'Rúbrica'
    )
  end
  let(:learning_session) { create(:learning_session, syllabus_week: syllabus_week, status: :generating) }
  let(:service) { described_class.new(learning_session) }

  before do
    # Create syllabus sections for context
    syllabus.syllabus_sections.create!(
      section_type: :summary,
      position: 2,
      status: :completed,
      content: 'Sumilla del curso de programación web'
    )
    syllabus.syllabus_sections.create!(
      section_type: :competency_unit,
      position: 3,
      status: :completed,
      content: 'Competencia del módulo técnico'
    )
    syllabus.syllabus_sections.create!(
      section_type: :methodology,
      position: 6,
      status: :completed,
      content: 'Metodología activa y participativa'
    )

    # Create section placeholders
    LearningSessionGeneratorService::SECTIONS.each do |config|
      learning_session.learning_session_sections.create!(
        section_type: config[:type],
        position: config[:position],
        status: :pending
      )
    end
  end

  describe '#initialize' do
    it 'sets up all required instance variables' do
      expect(service.learning_session).to eq(learning_session)
      expect(service.week).to eq(syllabus_week)
      expect(service.syllabus).to eq(syllabus)
      expect(service.teaching_assignment).to eq(teaching_assignment)
    end
  end

  describe '#build_context_data' do
    it 'returns a hash with all required context data' do
      context_data = service.send(:build_context_data)

      expect(context_data).to be_a(Hash)
      expect(context_data[:organization_name]).to eq('IEST Test')
      expect(context_data[:didactic_unit_name]).to eq('Programación Web')
      expect(context_data[:didactic_unit_code]).to eq('PW101')
      expect(context_data[:session_name]).to eq('Introducción a HTML')
      expect(context_data[:achievement_indicator]).to eq('Crea páginas web básicas usando HTML')
      expect(context_data[:session_indicators]).to eq('Indicador 1, Indicador 2')
      expect(context_data[:evaluation_instrument]).to eq('Rúbrica')
      expect(context_data[:theoretical_hours]).to eq(48)
      expect(context_data[:practical_hours]).to eq(72)
      expect(context_data[:total_hours]).to eq(120)
      expect(context_data[:week_number]).to eq(2)
      expect(context_data[:syllabus_summary]).to eq('Sumilla del curso de programación web')
      expect(context_data[:syllabus_competency]).to eq('Competencia del módulo técnico')
      expect(context_data[:syllabus_methodology]).to eq('Metodología activa y participativa')
      expect(context_data[:capacity_description]).to eq('Desarrolla aplicaciones web')
    end

    it 'handles nil values for optional fields' do
      didactic_unit.update!(theoretical_hours: nil, practical_hours: nil)
      syllabus.syllabus_sections.destroy_all

      context_data = service.send(:build_context_data)

      expect(context_data[:theoretical_hours]).to eq(0)
      expect(context_data[:practical_hours]).to eq(0)
      expect(context_data[:total_hours]).to eq(0)
      expect(context_data[:syllabus_summary]).to be_nil
      expect(context_data[:syllabus_competency]).to be_nil
      expect(context_data[:syllabus_methodology]).to be_nil
    end
  end

  describe '#build_prompt' do
    it 'includes base context information' do
      prompt = service.send(:build_prompt, :general_info)

      expect(prompt).to include('IEST Test')
      expect(prompt).to include('Programación Web')
      expect(prompt).to include('PW101')
      expect(prompt).to include('Introducción a HTML')
      expect(prompt).to include('Crea páginas web básicas usando HTML')
      expect(prompt).to include('Rúbrica')
    end

    it 'includes section-specific prompt' do
      prompt = service.send(:build_prompt, :general_info)

      expect(prompt).to include('I. Información General')
    end

    it 'includes user context when provided' do
      user_context = 'Por favor enfócate en HTML5 semántico'
      prompt = service.send(:build_prompt, :general_info, user_context)

      expect(prompt).to include('Instrucciones adicionales del usuario')
      expect(prompt).to include('Por favor enfócate en HTML5 semántico')
    end

    it 'does not include user context when not provided' do
      prompt = service.send(:build_prompt, :general_info)

      expect(prompt).not_to include('Instrucciones adicionales del usuario')
    end
  end

  describe '#section_specific_prompt' do
    let(:context) { service.send(:build_context_data) }

    context 'for general_info section' do
      it 'includes session name and achievement indicator' do
        prompt = service.send(:section_specific_prompt, :general_info, context)

        expect(prompt).to include('I. Información General')
        expect(prompt).to include('Introducción a HTML')
        expect(prompt).to include('Crea páginas web básicas usando HTML')
      end
    end

    context 'for didactic_sequence_inicio section' do
      it 'includes inicio-specific instructions' do
        prompt = service.send(:section_specific_prompt, :didactic_sequence_inicio, context)

        expect(prompt).to include('INICIO')
        expect(prompt).to include('3-5 actividades')
        expect(prompt).to include('20%')
        expect(prompt).to include('Motivar')
        expect(prompt).to include('saberes previos')
      end

      it 'calculates time as 20% of total hours' do
        prompt = service.send(:section_specific_prompt, :didactic_sequence_inicio, context)

        # 120 hours * 60 minutes * 0.2 = 1440 minutes
        expect(prompt).to include('1440 minutos')
      end
    end

    context 'for didactic_sequence_proceso section' do
      it 'includes proceso-specific instructions' do
        prompt = service.send(:section_specific_prompt, :didactic_sequence_proceso, context)

        expect(prompt).to include('PROCESO')
        expect(prompt).to include('5-8 actividades')
        expect(prompt).to include('60%')
        expect(prompt).to include('construcción del conocimiento')
      end

      it 'calculates time as 60% of total hours' do
        prompt = service.send(:section_specific_prompt, :didactic_sequence_proceso, context)

        # 120 hours * 60 minutes * 0.6 = 4320 minutes
        expect(prompt).to include('4320 minutos')
      end
    end

    context 'for didactic_sequence_cierre section' do
      it 'includes cierre-specific instructions' do
        prompt = service.send(:section_specific_prompt, :didactic_sequence_cierre, context)

        expect(prompt).to include('CIERRE')
        expect(prompt).to include('2-4 actividades')
        expect(prompt).to include('20%')
        expect(prompt).to include('Consolidar')
        expect(prompt).to include('metacognición')
      end

      it 'calculates time as 20% of total hours' do
        prompt = service.send(:section_specific_prompt, :didactic_sequence_cierre, context)

        # 120 hours * 60 minutes * 0.2 = 1440 minutes
        expect(prompt).to include('1440 minutos')
      end
    end

    context 'for evaluation_activity section' do
      it 'includes evaluation activity table format' do
        prompt = service.send(:section_specific_prompt, :evaluation_activity, context)

        expect(prompt).to include('tabla de actividad de evaluación')
        expect(prompt).to include('Rúbrica')
        expect(prompt).to include('tabla HTML')
      end
    end

    context 'for evaluation_instrument section with Rúbrica' do
      it 'includes rubric-specific instructions' do
        prompt = service.send(:section_specific_prompt, :evaluation_instrument, context)

        expect(prompt).to include('rúbrica de evaluación')
        expect(prompt).to include('Excelente')
        expect(prompt).to include('Bueno')
        expect(prompt).to include('Regular')
        expect(prompt).to include('Deficiente')
      end
    end

    context 'for evaluation_instrument section with Lista de cotejo' do
      it 'includes checklist-specific instructions' do
        # Update the context to use Lista de cotejo
        updated_context = service.send(:build_context_data).merge(evaluation_instrument: 'Lista de cotejo')

        prompt = service.send(:section_specific_prompt, :evaluation_instrument, updated_context)

        expect(prompt).to include('lista de cotejo')
        expect(prompt).to include('Sí')
        expect(prompt).to include('No')
      end
    end
  end

  describe '#generate_section' do
    let(:section) { learning_session.learning_session_sections.find_by(section_type: :general_info) }
    let(:llm_response) { 'Generated content for general info section' }

    before do
      # Mock LLM service
      chat_double = instance_double('RubyLLM::Chat')
      response_double = instance_double('RubyLLM::Response', content: llm_response)

      allow(RubyLLM).to receive(:chat).and_return(chat_double)
      allow(chat_double).to receive(:ask).and_return(response_double)

      # Mock Turbo broadcasts
      allow(Turbo::StreamsChannel).to receive(:broadcast_replace_to)
    end

    it 'updates section status to generating' do
      service.generate_section(section)

      section.reload
      expect(section.status).to eq('completed')
    end

    it 'calls LLM with built prompt' do
      chat_double = instance_double('RubyLLM::Chat')
      response_double = instance_double('RubyLLM::Response', content: llm_response)

      expect(RubyLLM).to receive(:chat).and_return(chat_double)
      expect(chat_double).to receive(:ask).with(kind_of(String)).and_return(response_double)

      service.generate_section(section)
    end

    it 'updates section with generated content' do
      service.generate_section(section)

      section.reload
      expect(section.content).to eq(llm_response)
      expect(section.status).to eq('completed')
      expect(section.generated_at).to be_present
    end

    it 'broadcasts section update on success' do
      expect(Turbo::StreamsChannel).to receive(:broadcast_replace_to).twice

      service.generate_section(section)
    end

    it 'sets edited_at when user_context is provided' do
      service.generate_section(section, user_context: 'Custom instructions')

      section.reload
      expect(section.edited_at).to be_present
    end

    it 'does not set edited_at when user_context is not provided' do
      service.generate_section(section)

      section.reload
      expect(section.edited_at).to be_nil
    end

    context 'when LLM call fails' do
      before do
        allow(RubyLLM).to receive(:chat).and_raise(StandardError.new('LLM API error'))
      end

      it 'updates section status to error' do
        expect { service.generate_section(section) }.to raise_error(StandardError)

        section.reload
        expect(section.status).to eq('error')
        expect(section.error_message).to eq('LLM API error')
      end

      it 'broadcasts error update' do
        expect(Turbo::StreamsChannel).to receive(:broadcast_replace_to).twice

        expect { service.generate_section(section) }.to raise_error(StandardError)
      end

      it 'logs the error' do
        allow(Rails.logger).to receive(:error)

        expect(Rails.logger).to receive(:error).with(/LearningSessionSection generation failed/)

        expect { service.generate_section(section) }.to raise_error(StandardError)
      end

      it 'raises the error' do
        expect { service.generate_section(section) }.to raise_error(StandardError, 'LLM API error')
      end
    end
  end

  describe '#generate_all_sections' do
    let(:llm_response) { 'Generated content' }

    before do
      # Mock LLM service
      chat_double = instance_double('RubyLLM::Chat')
      response_double = instance_double('RubyLLM::Response', content: llm_response)

      allow(RubyLLM).to receive(:chat).and_return(chat_double)
      allow(chat_double).to receive(:ask).and_return(response_double)
      allow(RubyLLM.config).to receive(:default_model).and_return('gpt-4')

      # Mock Turbo broadcasts
      allow(Turbo::StreamsChannel).to receive(:broadcast_replace_to)
    end

    it 'generates all 6 sections' do
      service.generate_all_sections

      learning_session.reload
      expect(learning_session.learning_session_sections.completed.count).to eq(6)
    end

    it 'updates learning session status to completed' do
      service.generate_all_sections

      learning_session.reload
      expect(learning_session.status).to eq('completed')
      expect(learning_session.completed_at).to be_present
    end

    it 'records generation duration' do
      service.generate_all_sections

      learning_session.reload
      expect(learning_session.generation_duration_seconds).to be_present
      expect(learning_session.generation_duration_seconds).to be >= 0
    end

    it 'records LLM model used' do
      service.generate_all_sections

      learning_session.reload
      expect(learning_session.llm_model).to eq('gpt-4')
    end

    it 'broadcasts status update on completion' do
      expect(Turbo::StreamsChannel).to receive(:broadcast_replace_to).at_least(:once)

      service.generate_all_sections
    end

    context 'when generation fails' do
      before do
        allow(RubyLLM).to receive(:chat).and_raise(StandardError.new('Generation failed'))
      end

      it 'updates learning session status to failed' do
        expect { service.generate_all_sections }.to raise_error(StandardError)

        learning_session.reload
        expect(learning_session.status).to eq('failed')
      end

      it 'broadcasts status update on failure' do
        expect(Turbo::StreamsChannel).to receive(:broadcast_replace_to).at_least(:once)

        expect { service.generate_all_sections }.to raise_error(StandardError)
      end

      it 'logs the error' do
        allow(Rails.logger).to receive(:error)

        expect(Rails.logger).to receive(:error).with(/LearningSession generation failed/)

        expect { service.generate_all_sections }.to raise_error(StandardError)
      end

      it 'raises the error' do
        expect { service.generate_all_sections }.to raise_error(StandardError, 'Generation failed')
      end
    end
  end

  describe '#parse_response' do
    it 'strips whitespace from response' do
      response = "  \n  Generated content  \n  "
      parsed = service.send(:parse_response, response, :general_info)

      expect(parsed).to eq('Generated content')
    end

    it 'returns the response as-is after stripping' do
      response = 'This is the generated content'
      parsed = service.send(:parse_response, response, :general_info)

      expect(parsed).to eq('This is the generated content')
    end
  end
end
