# frozen_string_literal: true

require 'rails_helper'

RSpec.describe LearningSessionGenerationJob, type: :job do
  let(:organization) { create(:organization) }
  let(:academic_program) { create(:academic_program, organization: organization) }
  let(:curriculum_plan) { create(:curriculum_plan, academic_program: academic_program) }
  let(:modular_certification) { create(:modular_certification, curriculum_plan: curriculum_plan) }
  let(:didactic_unit) { create(:didactic_unit, curriculum_plan: curriculum_plan, modular_certification: modular_certification) }
  let(:academic_period) { create(:academic_period, organization: organization, status: :active) }
  let(:course_offering) { create(:course_offering, academic_period: academic_period, didactic_unit: didactic_unit) }
  let(:user) { create(:user) }
  let(:teaching_assignment) { create(:teaching_assignment, course_offering: course_offering, user: user) }
  let(:syllabus) { create(:syllabus, teaching_assignment: teaching_assignment) }
  let(:syllabus_week) { SyllabusWeek.create!(syllabus: syllabus, week_number: 1, start_date: Date.current, end_date: Date.current + 7.days) }
  let(:learning_session) { LearningSession.create!(syllabus_week: syllabus_week, status: :pending) }

  describe '#perform' do
    context 'when job is enqueued' do
      it 'enqueues the job on the default queue' do
        expect(described_class.new.queue_name).to eq('default')
      end
    end

    context 'when learning session exists and is pending' do
      it 'calls LearningSessionGeneratorService#generate' do
        generator = instance_double(LearningSessionGeneratorService)
        allow(LearningSessionGeneratorService).to receive(:new).with(learning_session).and_return(generator)
        expect(generator).to receive(:generate)

        described_class.new.perform(learning_session.id)
      end

      it 'uses Spanish locale' do
        generator = instance_double(LearningSessionGeneratorService)
        allow(LearningSessionGeneratorService).to receive(:new).and_return(generator)
        allow(generator).to receive(:generate)

        expect(I18n).to receive(:with_locale).with(:es).and_call_original

        described_class.new.perform(learning_session.id)
      end

      it 'processes the learning session successfully' do
        generator = instance_double(LearningSessionGeneratorService)
        allow(LearningSessionGeneratorService).to receive(:new).with(learning_session).and_return(generator)
        allow(generator).to receive(:generate)

        expect {
          described_class.new.perform(learning_session.id)
        }.not_to raise_error
      end
    end

    context 'when learning session is already completed' do
      let(:completed_syllabus_week) { SyllabusWeek.create!(syllabus: syllabus, week_number: 2, start_date: Date.current + 7.days, end_date: Date.current + 14.days) }
      let(:completed_learning_session) { LearningSession.create!(syllabus_week: completed_syllabus_week, status: :completed) }

      it 'does not process the learning session' do
        expect(LearningSessionGeneratorService).not_to receive(:new)

        described_class.new.perform(completed_learning_session.id)
      end

      it 'returns early without calling generate' do
        generator = instance_double(LearningSessionGeneratorService)
        allow(LearningSessionGeneratorService).to receive(:new).and_return(generator)
        expect(generator).not_to receive(:generate)

        described_class.new.perform(completed_learning_session.id)
      end
    end

    context 'when learning session does not exist' do
      it 'raises ActiveRecord::RecordNotFound' do
        expect {
          described_class.new.perform(999_999)
        }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end

    context 'when an error occurs during generation' do
      let(:error_message) { 'LLM API error' }

      before do
        generator = instance_double(LearningSessionGeneratorService)
        allow(LearningSessionGeneratorService).to receive(:new).with(learning_session).and_return(generator)
        allow(generator).to receive(:generate).and_raise(StandardError, error_message)
      end

      it 'updates learning session status to failed' do
        broadcaster = instance_double(LearningSessionServices::Broadcaster)
        allow(LearningSessionServices::Broadcaster).to receive(:new).and_return(broadcaster)
        allow(broadcaster).to receive(:status)

        expect {
          described_class.new.perform(learning_session.id)
        }.to raise_error(StandardError)

        expect(learning_session.reload.status).to eq('failed')
      end

      it 'broadcasts error message' do
        broadcaster = instance_double(LearningSessionServices::Broadcaster)
        allow(LearningSessionServices::Broadcaster).to receive(:new).with(learning_session).and_return(broadcaster)
        expect(broadcaster).to receive(:status).with("Error en la generación: #{error_message}")

        expect {
          described_class.new.perform(learning_session.id)
        }.to raise_error(StandardError)
      end

      it 'logs the error' do
        broadcaster = instance_double(LearningSessionServices::Broadcaster)
        allow(LearningSessionServices::Broadcaster).to receive(:new).and_return(broadcaster)
        allow(broadcaster).to receive(:status)
        allow(Rails.logger).to receive(:error)

        expect(Rails.logger).to receive(:error).with("Learning session generation failed: #{error_message}")

        expect {
          described_class.new.perform(learning_session.id)
        }.to raise_error(StandardError)
      end

      it 're-raises the error after handling' do
        broadcaster = instance_double(LearningSessionServices::Broadcaster)
        allow(LearningSessionServices::Broadcaster).to receive(:new).and_return(broadcaster)
        allow(broadcaster).to receive(:status)

        expect {
          described_class.new.perform(learning_session.id)
        }.to raise_error(StandardError, error_message)
      end
    end

    context 'when learning session is deleted during processing' do
      before do
        generator = instance_double(LearningSessionGeneratorService)
        allow(LearningSessionGeneratorService).to receive(:new).with(learning_session).and_return(generator)
        allow(generator).to receive(:generate).and_raise(StandardError, 'Processing error')
        allow(LearningSession).to receive(:find_by).with(id: learning_session.id).and_return(nil)
      end

      it 'handles missing learning session gracefully in error handler' do
        expect {
          described_class.new.perform(learning_session.id)
        }.to raise_error(StandardError)

        # Should not attempt to update or broadcast if learning_session is nil
        expect(LearningSessionServices::Broadcaster).not_to receive(:new)
      end
    end

    context 'integration with locale' do
      it 'executes the entire job within Spanish locale context' do
        generator = instance_double(LearningSessionGeneratorService)
        allow(LearningSessionGeneratorService).to receive(:new).and_return(generator)
        allow(generator).to receive(:generate) do
          expect(I18n.locale).to eq(:es)
        end

        described_class.new.perform(learning_session.id)
      end
    end
  end
end
