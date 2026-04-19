# frozen_string_literal: true

require 'rails_helper'

RSpec.describe LearningSessionServices::Broadcaster, type: :service do
  let(:organization) { create(:organization, name: "Instituto Superior Tecnológico") }
  let(:academic_program) { create(:academic_program, organization: organization, name: "Desarrollo de Software") }
  let(:curriculum_plan) { create(:curriculum_plan, academic_program: academic_program) }
  let(:modular_certification) { create(:modular_certification, curriculum_plan: curriculum_plan, name: "Desarrollo Web") }
  let(:didactic_unit) do
    create(:didactic_unit,
           curriculum_plan: curriculum_plan,
           modular_certification: modular_certification,
           name: "Programación Web Avanzada")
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
      learning_session: "Actividad 05: Implementación de componentes React"
    )
  end
  let(:learning_session) do
    LearningSession.create!(
      syllabus_week: syllabus_week,
      status: :pending,
      review_status: :draft
    )
  end

  let(:broadcaster) { described_class.new(learning_session) }

  describe '#status' do
    it 'broadcasts status message with progress information' do
      message = "Generando contenido..."
      current_section = 2
      total_sections = 4

      expect(Turbo::StreamsChannel).to receive(:broadcast_replace_to).with(
        learning_session,
        target: "learning_session_status",
        partial: "app/learning_sessions/status",
        locals: {
          learning_session: learning_session,
          message: message,
          current_section: current_section,
          total_sections: total_sections
        }
      )

      broadcaster.status(message, current_section: current_section, total_sections: total_sections)
    end

    it 'broadcasts status message without progress information' do
      message = "¡Generación completada!"

      expect(Turbo::StreamsChannel).to receive(:broadcast_replace_to).with(
        learning_session,
        target: "learning_session_status",
        partial: "app/learning_sessions/status",
        locals: {
          learning_session: learning_session,
          message: message,
          current_section: nil,
          total_sections: nil
        }
      )

      broadcaster.status(message)
    end

    it 'includes current_section in the broadcast' do
      expect(Turbo::StreamsChannel).to receive(:broadcast_replace_to) do |_stream, options|
        expect(options[:locals][:current_section]).to eq(1)
      end

      broadcaster.status("Test", current_section: 1, total_sections: 4)
    end

    it 'includes total_sections in the broadcast' do
      expect(Turbo::StreamsChannel).to receive(:broadcast_replace_to) do |_stream, options|
        expect(options[:locals][:total_sections]).to eq(4)
      end

      broadcaster.status("Test", current_section: 1, total_sections: 4)
    end

    it 'uses correct target for status updates' do
      expect(Turbo::StreamsChannel).to receive(:broadcast_replace_to) do |_stream, options|
        expect(options[:target]).to eq("learning_session_status")
      end

      broadcaster.status("Test")
    end
  end

  describe '#section_update' do
    let(:section) do
      LearningSessionSection.create!(
        learning_session: learning_session,
        section_type: :didactic_sequence,
        position: 2,
        status: :completed,
        content: "<table>Content</table>"
      )
    end

    it 'broadcasts section update with correct target' do
      expect(Turbo::StreamsChannel).to receive(:broadcast_replace_to).with(
        learning_session,
        target: "learning_session_section_#{section.id}",
        partial: "app/learning_sessions/section",
        locals: {
          section: section,
          learning_session: learning_session,
          week: syllabus_week,
          index: 1
        }
      )

      broadcaster.section_update(section)
    end

    it 'uses correct target format with section id' do
      expect(Turbo::StreamsChannel).to receive(:broadcast_replace_to) do |_stream, options|
        expect(options[:target]).to eq("learning_session_section_#{section.id}")
      end

      broadcaster.section_update(section)
    end

    it 'includes section in locals' do
      expect(Turbo::StreamsChannel).to receive(:broadcast_replace_to) do |_stream, options|
        expect(options[:locals][:section]).to eq(section)
      end

      broadcaster.section_update(section)
    end

    it 'includes learning_session in locals' do
      expect(Turbo::StreamsChannel).to receive(:broadcast_replace_to) do |_stream, options|
        expect(options[:locals][:learning_session]).to eq(learning_session)
      end

      broadcaster.section_update(section)
    end

    it 'includes week in locals' do
      expect(Turbo::StreamsChannel).to receive(:broadcast_replace_to) do |_stream, options|
        expect(options[:locals][:week]).to eq(syllabus_week)
      end

      broadcaster.section_update(section)
    end

    it 'calculates index from section position' do
      expect(Turbo::StreamsChannel).to receive(:broadcast_replace_to) do |_stream, options|
        expect(options[:locals][:index]).to eq(section.position - 1)
      end

      broadcaster.section_update(section)
    end

    context 'with different section positions' do
      it 'calculates correct index for position 1' do
        section.update!(position: 1)

        expect(Turbo::StreamsChannel).to receive(:broadcast_replace_to) do |_stream, options|
          expect(options[:locals][:index]).to eq(0)
        end

        broadcaster.section_update(section)
      end

      it 'calculates correct index for position 4' do
        section.update!(position: 4)

        expect(Turbo::StreamsChannel).to receive(:broadcast_replace_to) do |_stream, options|
          expect(options[:locals][:index]).to eq(3)
        end

        broadcaster.section_update(section)
      end
    end
  end

  describe 'constants' do
    it 'defines SECTION_TITLES with correct mappings' do
      expect(described_class::SECTION_TITLES).to eq({
        "general_info" => "Información General",
        "didactic_sequence" => "Secuencia Didáctica",
        "evaluation_activities" => "Actividades de Evaluación",
        "checklist" => "Lista de Cotejo"
      })
    end

    it 'defines TOTAL_SECTIONS as 4' do
      expect(described_class::TOTAL_SECTIONS).to eq(4)
    end
  end
end
