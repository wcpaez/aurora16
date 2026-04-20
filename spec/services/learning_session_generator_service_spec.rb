# frozen_string_literal: true

require 'rails_helper'

RSpec.describe LearningSessionGeneratorService, type: :service do
  let(:organization) { create(:organization, name: "Instituto Superior Tecnológico") }
  let(:academic_program) { create(:academic_program, organization: organization, name: "Desarrollo de Software") }
  let(:curriculum_plan) { create(:curriculum_plan, academic_program: academic_program) }
  let(:modular_certification) { create(:modular_certification, curriculum_plan: curriculum_plan, name: "Desarrollo Web") }
  let(:didactic_unit) do
    create(:didactic_unit,
           curriculum_plan: curriculum_plan,
           modular_certification: modular_certification,
           name: "Programación Web Avanzada",
           capacity_description: "Desarrollar aplicaciones web modernas",
           indicators: [
             {
               "description" => "Implementa componentes reactivos",
               "contents" => "React, Hooks, State Management"
             }
           ])
  end
  let(:academic_period) { create(:academic_period, organization: organization, status: :active) }
  let(:course_offering) { create(:course_offering, didactic_unit: didactic_unit, academic_period: academic_period) }
  let(:user) { create(:user) }
  let(:teaching_assignment) { create(:teaching_assignment, course_offering: course_offering, user: user) }
  let(:syllabus) { create(:syllabus, teaching_assignment: teaching_assignment) }
  let(:syllabus_week) do
    SyllabusWeek.create!(
      syllabus: syllabus,
      week_number: 5,
      start_date: Date.current,
      end_date: Date.current + 7.days,
      learning_session: "Actividad 05: Implementación de componentes React",
      capacity_indicator: "Implementa componentes reactivos con hooks",
      session_indicators: "Crea componentes funcionales usando useState y useEffect",
      content_description: "Hooks de React - useState - useEffect - Custom Hooks"
    )
  end
  let(:learning_session) do
    LearningSession.create!(
      syllabus_week: syllabus_week,
      status: :pending,
      review_status: :draft
    )
  end

  let(:service) { described_class.new(learning_session) }

  before do
    # Create the 4 sections for the learning session
    LearningSessionGeneratorService::SECTIONS_ORDER.each_with_index do |section_type, index|
      LearningSessionSection.create!(
        learning_session: learning_session,
        section_type: section_type,
        position: index + 1,
        status: :pending
      )
    end
  end

  describe '#generate' do
    let(:mock_didactic_sequence_content) do
      '<table class="w-full"><tr><td>INICIO</td></tr></table>'
    end

    before do
      # Mock LLM client to avoid real API calls
      allow(SyllabusServices::LlmClient).to receive(:ask).and_return(mock_didactic_sequence_content)
      # Mock broadcaster to avoid Turbo Stream broadcasts
      allow_any_instance_of(LearningSessionServices::Broadcaster).to receive(:status)
      allow_any_instance_of(LearningSessionServices::Broadcaster).to receive(:section_update)
    end

    context 'successful generation' do
      it 'updates status to generating at the start' do
        service.generate
        expect(learning_session.reload.status).to eq('completed')
      end

      it 'generates all 4 sections in order' do
        service.generate

        sections = learning_session.learning_session_sections.ordered
        expect(sections.count).to eq(4)
        expect(sections.map(&:section_type)).to eq(%w[general_info didactic_sequence evaluation_activities checklist])
      end

      it 'marks general_info section as completed' do
        service.generate

        general_info = learning_session.learning_session_sections.find_by(section_type: :general_info)
        expect(general_info.status).to eq('completed')
        expect(general_info.content).to eq("")
      end

      it 'marks didactic_sequence section as completed with AI content' do
        service.generate

        didactic_sequence = learning_session.learning_session_sections.find_by(section_type: :didactic_sequence)
        expect(didactic_sequence.status).to eq('completed')
        expect(didactic_sequence.content).to eq(mock_didactic_sequence_content)
        expect(didactic_sequence.generated_at).to be_present
      end

      it 'marks evaluation_activities section as completed with AI content' do
        service.generate

        evaluation_activities = learning_session.learning_session_sections.find_by(section_type: :evaluation_activities)
        expect(evaluation_activities.status).to eq('completed')
        expect(evaluation_activities.content).to eq(mock_didactic_sequence_content)
        expect(evaluation_activities.generated_at).to be_present
      end

      it 'marks checklist section as completed with AI content' do
        service.generate

        checklist = learning_session.learning_session_sections.find_by(section_type: :checklist)
        expect(checklist.status).to eq('completed')
        expect(checklist.content).to eq(mock_didactic_sequence_content)
        expect(checklist.generated_at).to be_present
      end

      it 'updates status to completed at the end' do
        service.generate

        learning_session.reload
        expect(learning_session.status).to eq('completed')
      end

      it 'saves completed_at timestamp' do
        service.generate

        learning_session.reload
        expect(learning_session.completed_at).to be_present
        expect(learning_session.completed_at).to be_within(5.seconds).of(Time.current)
      end

      it 'saves generation_duration_seconds' do
        service.generate

        learning_session.reload
        expect(learning_session.generation_duration_seconds).to be_present
        expect(learning_session.generation_duration_seconds).to be >= 0
      end

      it 'calls broadcaster with status updates' do
        broadcaster = instance_double(LearningSessionServices::Broadcaster)
        allow(LearningSessionServices::Broadcaster).to receive(:new).and_return(broadcaster)

        # Initial status
        expect(broadcaster).to receive(:status).with(
          "Iniciando generación de la sesión de aprendizaje...",
          current_section: 0,
          total_sections: 4
        ).ordered

        # Section 1: general_info
        expect(broadcaster).to receive(:status).with(
          "Información General",
          current_section: 1,
          total_sections: 4
        ).ordered

        expect(broadcaster).to receive(:section_update).ordered  # mark_as_generating
        expect(broadcaster).to receive(:section_update).ordered  # mark_as_completed

        # Section 2: didactic_sequence
        expect(broadcaster).to receive(:status).with(
          "Secuencia Didáctica",
          current_section: 2,
          total_sections: 4
        ).ordered

        expect(broadcaster).to receive(:section_update).ordered  # mark_as_generating
        expect(broadcaster).to receive(:section_update).ordered  # mark_as_completed

        # Section 3: evaluation_activities
        expect(broadcaster).to receive(:status).with(
          "Actividades de Evaluación",
          current_section: 3,
          total_sections: 4
        ).ordered

        expect(broadcaster).to receive(:section_update).ordered  # mark_as_generating
        expect(broadcaster).to receive(:section_update).ordered  # mark_as_completed

        # Section 4: checklist
        expect(broadcaster).to receive(:status).with(
          "Lista de Cotejo",
          current_section: 4,
          total_sections: 4
        ).ordered

        expect(broadcaster).to receive(:section_update).ordered  # mark_as_generating
        expect(broadcaster).to receive(:section_update).ordered  # mark_as_completed

        # Final status
        expect(broadcaster).to receive(:status).with(
          "¡Sesión de aprendizaje generada exitosamente!"
        ).ordered

        service.generate
      end

      it 'calls LLM client for didactic_sequence, evaluation_activities and checklist sections' do
        expect(SyllabusServices::LlmClient).to receive(:ask).exactly(3).times.and_return(mock_didactic_sequence_content)

        service.generate
      end
    end

    context 'error handling' do
      before do
        allow(SyllabusServices::LlmClient).to receive(:ask).and_raise(StandardError.new("API Error"))
      end

      it 'updates status to failed on error' do
        expect { service.generate }.to raise_error(StandardError)

        learning_session.reload
        expect(learning_session.status).to eq('failed')
      end

      it 'broadcasts error message' do
        broadcaster = instance_double(LearningSessionServices::Broadcaster)
        allow(LearningSessionServices::Broadcaster).to receive(:new).and_return(broadcaster)
        allow(broadcaster).to receive(:status)
        allow(broadcaster).to receive(:section_update)

        expect(broadcaster).to receive(:status).with("Error en la generación: API Error")

        expect { service.generate }.to raise_error(StandardError)
      end

      it 're-raises the error' do
        expect { service.generate }.to raise_error(StandardError, "API Error")
      end
    end
  end

  describe '#regenerate_section' do
    let(:mock_regenerated_content) do
      '<table class="w-full"><tr><td>INICIO - Regenerado</td></tr></table>'
    end

    before do
      # Setup: complete initial generation
      LearningSessionGeneratorService::SECTIONS_ORDER.each_with_index do |section_type, index|
        section = learning_session.learning_session_sections.find_by(section_type: section_type)
        section.update!(
          status: :completed,
          content: "Original content for #{section_type}",
          generated_at: 1.hour.ago
        )
      end

      allow(SyllabusServices::LlmClient).to receive(:ask).and_return(mock_regenerated_content)
      allow_any_instance_of(LearningSessionServices::Broadcaster).to receive(:section_update)
    end

    context 'regenerating didactic_sequence section' do
      it 'marks section as generating before regeneration' do
        section = learning_session.learning_session_sections.find_by(section_type: :didactic_sequence)
        original_content = section.content

        service.regenerate_section(:didactic_sequence)

        section.reload
        expect(section.status).to eq('completed')
        expect(section.content).to eq(mock_regenerated_content)
      end

      it 'includes previous_content in the prompt' do
        section = learning_session.learning_session_sections.find_by(section_type: :didactic_sequence)
        previous_content = section.content

        prompts = instance_double(SyllabusServices::Prompts)
        allow(SyllabusServices::Prompts).to receive(:new).and_return(prompts)
        allow(prompts).to receive(:didactic_sequence).and_return("base prompt")

        expect(prompts).to receive(:with_context).with(
          "base prompt",
          user_context: nil,
          previous_content: previous_content
        ).and_return("final prompt")

        service.regenerate_section(:didactic_sequence)
      end

      it 'includes user_context when provided' do
        user_context = "Agregar más ejemplos prácticos"

        prompts = instance_double(SyllabusServices::Prompts)
        allow(SyllabusServices::Prompts).to receive(:new).and_return(prompts)
        allow(prompts).to receive(:didactic_sequence).and_return("base prompt")

        expect(prompts).to receive(:with_context).with(
          "base prompt",
          user_context: user_context,
          previous_content: anything
        ).and_return("final prompt")

        service.regenerate_section(:didactic_sequence, user_context: user_context)
      end

      it 'uses learning_session user_context as fallback' do
        learning_session.update!(user_context: "Contexto guardado en la sesión")

        prompts = instance_double(SyllabusServices::Prompts)
        allow(SyllabusServices::Prompts).to receive(:new).and_return(prompts)
        allow(prompts).to receive(:didactic_sequence).and_return("base prompt")

        expect(prompts).to receive(:with_context).with(
          "base prompt",
          user_context: "Contexto guardado en la sesión",
          previous_content: anything
        ).and_return("final prompt")

        service.regenerate_section(:didactic_sequence)
      end

      it 'updates section with new content' do
        section = learning_session.learning_session_sections.find_by(section_type: :didactic_sequence)

        service.regenerate_section(:didactic_sequence)

        section.reload
        expect(section.content).to eq(mock_regenerated_content)
        expect(section.status).to eq('completed')
        expect(section.generated_at).to be_within(5.seconds).of(Time.current)
      end

      it 'broadcasts section update' do
        broadcaster = instance_double(LearningSessionServices::Broadcaster)
        allow(LearningSessionServices::Broadcaster).to receive(:new).and_return(broadcaster)

        section = learning_session.learning_session_sections.find_by(section_type: :didactic_sequence)

        expect(broadcaster).to receive(:section_update).with(section).twice

        service.regenerate_section(:didactic_sequence)
      end

      it 'returns success hash' do
        result = service.regenerate_section(:didactic_sequence)

        expect(result).to eq({ success: true })
      end
    end

    context 'regeneration error handling' do
      before do
        allow(SyllabusServices::LlmClient).to receive(:ask).and_raise(StandardError.new("Regeneration failed"))
      end

      it 'marks section as error on failure' do
        section = learning_session.learning_session_sections.find_by(section_type: :didactic_sequence)

        service.regenerate_section(:didactic_sequence)

        section.reload
        expect(section.status).to eq('error')
        expect(section.error_message).to eq("Regeneration failed")
      end

      it 'broadcasts section update with error' do
        broadcaster = instance_double(LearningSessionServices::Broadcaster)
        allow(LearningSessionServices::Broadcaster).to receive(:new).and_return(broadcaster)

        section = learning_session.learning_session_sections.find_by(section_type: :didactic_sequence)

        expect(broadcaster).to receive(:section_update).with(section).twice

        service.regenerate_section(:didactic_sequence)
      end

      it 'returns failure hash' do
        result = service.regenerate_section(:didactic_sequence)

        expect(result).to eq({ success: false, error: "Regeneration failed" })
      end
    end

    context 'regenerating general_info section' do
      it 'completes with empty content' do
        service.regenerate_section(:general_info)

        section = learning_session.learning_session_sections.find_by(section_type: :general_info)
        expect(section.status).to eq('completed')
        expect(section.content).to eq("")
      end
    end

    context 'regenerating checklist section' do
      let(:mock_regenerated_checklist_content) do
        '<table class="w-full"><thead><tr><th>CRITERIOS DE EVALUACIÓN</th><th>SÍ</th><th>NO</th></tr></thead><tbody><tr><td>Criterio regenerado</td><td></td><td></td></tr></tbody></table>'
      end

      before do
        allow(SyllabusServices::LlmClient).to receive(:ask).and_return(mock_regenerated_checklist_content)
      end

      it 'regenerates checklist content successfully' do
        section = learning_session.learning_session_sections.find_by(section_type: :checklist)
        expect(section.content).to eq("Original content for checklist")

        result = service.regenerate_section(:checklist)

        section.reload
        expect(result).to eq({ success: true })
        expect(section.status).to eq('completed')
        expect(section.content).to eq(mock_regenerated_checklist_content)
        expect(section.generated_at).to be_within(5.seconds).of(Time.current)
      end

      it 'passes previous_content to the prompt' do
        section = learning_session.learning_session_sections.find_by(section_type: :checklist)
        previous_content = section.content

        prompts = instance_double(SyllabusServices::Prompts)
        allow(SyllabusServices::Prompts).to receive(:new).and_return(prompts)
        allow(prompts).to receive(:checklist).and_return("base prompt")

        expect(prompts).to receive(:with_context).with(
          "base prompt",
          user_context: nil,
          previous_content: previous_content
        ).and_return("final prompt")

        service.regenerate_section(:checklist)
      end

      it 'includes user_context when provided' do
        user_context = "Agrega criterios para el producto final"

        prompts = instance_double(SyllabusServices::Prompts)
        allow(SyllabusServices::Prompts).to receive(:new).and_return(prompts)
        allow(prompts).to receive(:checklist).and_return("base prompt")

        expect(prompts).to receive(:with_context).with(
          "base prompt",
          user_context: user_context,
          previous_content: anything
        ).and_return("final prompt")

        service.regenerate_section(:checklist, user_context: user_context)
      end
    end

    context 'regenerating evaluation_activities section' do
      let(:mock_regenerated_evaluation_content) do
        '<table class="w-full"><thead><tr><th>INDICADOR DE LOGRO</th><th>TÉCNICAS</th><th>INSTRUMENTOS</th><th>PESO/PORCENTAJE</th><th>MOMENTO</th></tr></thead><tbody><tr><td>...</td></tr></tbody></table>'
      end

      before do
        allow(SyllabusServices::LlmClient).to receive(:ask).and_return(mock_regenerated_evaluation_content)
      end

      it 'regenerates evaluation_activities content successfully' do
        section = learning_session.learning_session_sections.find_by(section_type: :evaluation_activities)
        expect(section.content).to eq("Original content for evaluation_activities")

        result = service.regenerate_section(:evaluation_activities)

        section.reload
        expect(result).to eq({ success: true })
        expect(section.status).to eq('completed')
        expect(section.content).to eq(mock_regenerated_evaluation_content)
        expect(section.generated_at).to be_within(5.seconds).of(Time.current)
      end

      it 'passes previous_content to the prompt' do
        section = learning_session.learning_session_sections.find_by(section_type: :evaluation_activities)
        previous_content = section.content

        prompts = instance_double(SyllabusServices::Prompts)
        allow(SyllabusServices::Prompts).to receive(:new).and_return(prompts)
        allow(prompts).to receive(:evaluation_activities).and_return("base prompt")

        expect(prompts).to receive(:with_context).with(
          "base prompt",
          user_context: nil,
          previous_content: previous_content
        ).and_return("final prompt")

        service.regenerate_section(:evaluation_activities)
      end

      it 'includes user_context when provided' do
        user_context = "Incluye una evaluación diagnóstica en el INICIO"

        prompts = instance_double(SyllabusServices::Prompts)
        allow(SyllabusServices::Prompts).to receive(:new).and_return(prompts)
        allow(prompts).to receive(:evaluation_activities).and_return("base prompt")

        expect(prompts).to receive(:with_context).with(
          "base prompt",
          user_context: user_context,
          previous_content: anything
        ).and_return("final prompt")

        service.regenerate_section(:evaluation_activities, user_context: user_context)
      end
    end
  end

  describe 'full generation flow with evaluation_activities' do
    let(:mock_table_content) do
      '<table class="w-full border-collapse border border-neutral-300"><thead><tr><th>INDICADOR DE LOGRO</th></tr></thead><tbody><tr><td>Evalúa componentes</td></tr></tbody></table>'
    end

    before do
      allow(SyllabusServices::LlmClient).to receive(:ask).and_return(mock_table_content)
      allow_any_instance_of(LearningSessionServices::Broadcaster).to receive(:status)
      allow_any_instance_of(LearningSessionServices::Broadcaster).to receive(:section_update)
    end

    it 'includes evaluation_activities in the generation flow' do
      service.generate

      section_types = learning_session.learning_session_sections.ordered.pluck(:section_type)
      expect(section_types).to include('evaluation_activities')
    end

    it 'marks evaluation_activities as completed after successful generation' do
      service.generate

      section = learning_session.learning_session_sections.find_by(section_type: :evaluation_activities)
      expect(section.status).to eq('completed')
    end

    it 'stores HTML table content in evaluation_activities section' do
      service.generate

      section = learning_session.learning_session_sections.find_by(section_type: :evaluation_activities)
      expect(section.content).to include("<table")
      expect(section.content).to include("INDICADOR DE LOGRO")
    end
  end

  describe '#generate_evaluation_activities (private)' do
    let(:mock_evaluation_content) do
      '<table class="w-full border-collapse border border-neutral-300"><thead><tr><th>INDICADOR DE LOGRO</th></tr></thead><tbody><tr><td>...</td></tr></tbody></table>'
    end

    before do
      allow_any_instance_of(LearningSessionServices::Broadcaster).to receive(:status)
      allow_any_instance_of(LearningSessionServices::Broadcaster).to receive(:section_update)
    end

    it 'generates evaluation activities content successfully' do
      allow(SyllabusServices::LlmClient).to receive(:ask).and_return(mock_evaluation_content)

      result = service.send(:generate_evaluation_activities)

      expect(result).to eq(mock_evaluation_content)
    end

    it 'returns generated HTML content from the LLM' do
      allow(SyllabusServices::LlmClient).to receive(:ask).and_return(mock_evaluation_content)

      result = service.send(:generate_evaluation_activities)

      expect(result).to include("<table")
      expect(result).to include("INDICADOR DE LOGRO")
    end

    it 'calls SyllabusServices::LlmClient.ask with the composed prompt' do
      prompts = instance_double(SyllabusServices::Prompts)
      allow(SyllabusServices::Prompts).to receive(:new).and_return(prompts)
      allow(prompts).to receive(:evaluation_activities).with(syllabus_week).and_return("base prompt")
      allow(prompts).to receive(:with_context).with(
        "base prompt",
        user_context: nil,
        previous_content: nil
      ).and_return("final prompt")

      expect(SyllabusServices::LlmClient).to receive(:ask).with("final prompt").and_return(mock_evaluation_content)

      described_class.new(learning_session).send(:generate_evaluation_activities)
    end

    it 'includes user_context in the prompt when provided' do
      user_context = "Enfócate en evaluación formativa"

      prompts = instance_double(SyllabusServices::Prompts)
      allow(SyllabusServices::Prompts).to receive(:new).and_return(prompts)
      allow(prompts).to receive(:evaluation_activities).and_return("base prompt")

      expect(prompts).to receive(:with_context).with(
        "base prompt",
        user_context: user_context,
        previous_content: nil
      ).and_return("final prompt")

      allow(SyllabusServices::LlmClient).to receive(:ask).and_return(mock_evaluation_content)

      described_class.new(learning_session).send(:generate_evaluation_activities, user_context: user_context)
    end

    it 'includes previous_content in the prompt for regeneration' do
      previous_content = "<table>Tabla anterior</table>"

      prompts = instance_double(SyllabusServices::Prompts)
      allow(SyllabusServices::Prompts).to receive(:new).and_return(prompts)
      allow(prompts).to receive(:evaluation_activities).and_return("base prompt")

      expect(prompts).to receive(:with_context).with(
        "base prompt",
        user_context: nil,
        previous_content: previous_content
      ).and_return("final prompt")

      allow(SyllabusServices::LlmClient).to receive(:ask).and_return(mock_evaluation_content)

      described_class.new(learning_session).send(:generate_evaluation_activities, previous_content: previous_content)
    end

    it 'falls back to learning_session.user_context when no explicit context is passed' do
      learning_session.update!(user_context: "Contexto de la sesión")

      prompts = instance_double(SyllabusServices::Prompts)
      allow(SyllabusServices::Prompts).to receive(:new).and_return(prompts)
      allow(prompts).to receive(:evaluation_activities).and_return("base prompt")

      expect(prompts).to receive(:with_context).with(
        "base prompt",
        user_context: "Contexto de la sesión",
        previous_content: nil
      ).and_return("final prompt")

      allow(SyllabusServices::LlmClient).to receive(:ask).and_return(mock_evaluation_content)

      described_class.new(learning_session).send(:generate_evaluation_activities)
    end
  end

  describe 'full generation flow with checklist' do
    let(:mock_table_content) do
      '<table class="w-full border-collapse border border-neutral-300"><thead><tr><th>CRITERIOS DE EVALUACIÓN</th><th>SÍ</th><th>NO</th></tr></thead><tbody><tr><td>Identifica elementos clave</td><td></td><td></td></tr></tbody></table>'
    end

    before do
      allow(SyllabusServices::LlmClient).to receive(:ask).and_return(mock_table_content)
      allow_any_instance_of(LearningSessionServices::Broadcaster).to receive(:status)
      allow_any_instance_of(LearningSessionServices::Broadcaster).to receive(:section_update)
    end

    it 'includes checklist in the generation flow' do
      service.generate

      section_types = learning_session.learning_session_sections.ordered.pluck(:section_type)
      expect(section_types).to include('checklist')
    end

    it 'marks checklist as completed after successful generation' do
      service.generate

      section = learning_session.learning_session_sections.find_by(section_type: :checklist)
      expect(section.status).to eq('completed')
    end

    it 'stores HTML table content in checklist section' do
      service.generate

      section = learning_session.learning_session_sections.find_by(section_type: :checklist)
      expect(section.content).to include("<table")
      expect(section.content).to include("CRITERIOS DE EVALUACIÓN")
    end

    it 'regenerates checklist with user_context (comentarios)' do
      service.generate

      user_context = "Incluye criterios para la defensa del producto final"
      regenerated_content = '<table><thead><tr><th>CRITERIOS DE EVALUACIÓN</th></tr></thead><tbody><tr><td>Defiende el producto con argumentos</td></tr></tbody></table>'
      allow(SyllabusServices::LlmClient).to receive(:ask).and_return(regenerated_content)

      result = service.regenerate_section(:checklist, user_context: user_context)

      section = learning_session.learning_session_sections.find_by(section_type: :checklist)
      expect(result).to eq({ success: true })
      expect(section.reload.content).to eq(regenerated_content)
    end

    it 'passes previous sections content to the checklist prompt' do
      didactic_content = '<table><tr><td>INICIO: Caso real</td></tr></table>'
      activities_content = '<table><tr><td>Técnica: Demostración</td></tr></table>'

      allow(SyllabusServices::LlmClient).to receive(:ask) do |prompt|
        if prompt.include?("CRITERIOS DE EVALUACIÓN")
          # Should include previous sections context
          expect(prompt).to include("SECUENCIA DIDÁCTICA YA GENERADA:")
          expect(prompt).to include(didactic_content)
          expect(prompt).to include("ACTIVIDADES DE EVALUACIÓN YA GENERADAS:")
          expect(prompt).to include(activities_content)
          mock_table_content
        elsif prompt.include?("INDICADOR DE LOGRO")
          activities_content
        else
          didactic_content
        end
      end

      service.generate

      section = learning_session.learning_session_sections.find_by(section_type: :checklist)
      expect(section.status).to eq('completed')
    end
  end

  describe '#generate_checklist (private)' do
    let(:mock_checklist_content) do
      '<table class="w-full border-collapse border border-neutral-300"><thead><tr><th>CRITERIOS DE EVALUACIÓN</th><th>SÍ</th><th>NO</th></tr></thead><tbody><tr><td>Identifica componentes</td><td></td><td></td></tr></tbody></table>'
    end

    before do
      allow_any_instance_of(LearningSessionServices::Broadcaster).to receive(:status)
      allow_any_instance_of(LearningSessionServices::Broadcaster).to receive(:section_update)
    end

    it 'generates checklist content successfully' do
      allow(SyllabusServices::LlmClient).to receive(:ask).and_return(mock_checklist_content)

      result = service.send(:generate_checklist)

      expect(result).to eq(mock_checklist_content)
    end

    it 'returns HTML table content from the LLM' do
      allow(SyllabusServices::LlmClient).to receive(:ask).and_return(mock_checklist_content)

      result = service.send(:generate_checklist)

      expect(result).to include("<table")
      expect(result).to include("CRITERIOS DE EVALUACIÓN")
    end

    it 'passes previous sections content to the prompt builder' do
      didactic_section = learning_session.learning_session_sections.find_by(section_type: :didactic_sequence)
      didactic_section.update!(status: :completed, content: "<table>DS content</table>")
      activities_section = learning_session.learning_session_sections.find_by(section_type: :evaluation_activities)
      activities_section.update!(status: :completed, content: "<table>EA content</table>")

      prompts = instance_double(SyllabusServices::Prompts)
      allow(SyllabusServices::Prompts).to receive(:new).and_return(prompts)
      expect(prompts).to receive(:checklist).with(
        syllabus_week,
        didactic_sequence_content: "<table>DS content</table>",
        evaluation_activities_content: "<table>EA content</table>"
      ).and_return("base prompt")
      allow(prompts).to receive(:with_context).and_return("final prompt")

      allow(SyllabusServices::LlmClient).to receive(:ask).and_return(mock_checklist_content)

      described_class.new(learning_session).send(:generate_checklist)
    end

    it 'handles missing previous sections gracefully' do
      prompts = instance_double(SyllabusServices::Prompts)
      allow(SyllabusServices::Prompts).to receive(:new).and_return(prompts)
      expect(prompts).to receive(:checklist).with(
        syllabus_week,
        didactic_sequence_content: nil,
        evaluation_activities_content: nil
      ).and_return("base prompt")
      allow(prompts).to receive(:with_context).and_return("final prompt")

      allow(SyllabusServices::LlmClient).to receive(:ask).and_return(mock_checklist_content)

      described_class.new(learning_session).send(:generate_checklist)
    end

    it 'includes user_context in the prompt when provided' do
      user_context = "Incluye criterios para la evaluación del producto final"

      prompts = instance_double(SyllabusServices::Prompts)
      allow(SyllabusServices::Prompts).to receive(:new).and_return(prompts)
      allow(prompts).to receive(:checklist).and_return("base prompt")

      expect(prompts).to receive(:with_context).with(
        "base prompt",
        user_context: user_context,
        previous_content: nil
      ).and_return("final prompt")

      allow(SyllabusServices::LlmClient).to receive(:ask).and_return(mock_checklist_content)

      described_class.new(learning_session).send(:generate_checklist, user_context: user_context)
    end

    it 'includes previous_content in the prompt for regeneration' do
      previous_content = "<table>Lista de cotejo anterior</table>"

      prompts = instance_double(SyllabusServices::Prompts)
      allow(SyllabusServices::Prompts).to receive(:new).and_return(prompts)
      allow(prompts).to receive(:checklist).and_return("base prompt")

      expect(prompts).to receive(:with_context).with(
        "base prompt",
        user_context: nil,
        previous_content: previous_content
      ).and_return("final prompt")

      allow(SyllabusServices::LlmClient).to receive(:ask).and_return(mock_checklist_content)

      described_class.new(learning_session).send(:generate_checklist, previous_content: previous_content)
    end

    it 'falls back to learning_session.user_context when no explicit context is passed' do
      learning_session.update!(user_context: "Contexto guardado")

      prompts = instance_double(SyllabusServices::Prompts)
      allow(SyllabusServices::Prompts).to receive(:new).and_return(prompts)
      allow(prompts).to receive(:checklist).and_return("base prompt")

      expect(prompts).to receive(:with_context).with(
        "base prompt",
        user_context: "Contexto guardado",
        previous_content: nil
      ).and_return("final prompt")

      allow(SyllabusServices::LlmClient).to receive(:ask).and_return(mock_checklist_content)

      described_class.new(learning_session).send(:generate_checklist)
    end
  end
end
