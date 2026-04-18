require 'rails_helper'

RSpec.describe LearningSession, type: :model do
  describe 'associations' do
    it { should belong_to(:syllabus_week) }
    it { should have_many(:learning_session_sections).dependent(:destroy) }
  end

  describe 'validations' do
    subject { create(:learning_session) }
    it { should validate_uniqueness_of(:syllabus_week_id) }
  end

  describe 'enums' do
    it 'defines status enum with correct values' do
      expect(LearningSession.statuses).to eq({
        'pending' => 0,
        'generating' => 1,
        'completed' => 2,
        'failed' => 3
      })
    end

    it 'allows setting status to pending' do
      learning_session = build(:learning_session, status: :pending)
      expect(learning_session.status).to eq('pending')
      expect(learning_session.pending?).to be true
    end

    it 'allows setting status to generating' do
      learning_session = build(:learning_session, status: :generating)
      expect(learning_session.status).to eq('generating')
      expect(learning_session.generating?).to be true
    end

    it 'allows setting status to completed' do
      learning_session = build(:learning_session, status: :completed)
      expect(learning_session.status).to eq('completed')
      expect(learning_session.completed?).to be true
    end

    it 'allows setting status to failed' do
      learning_session = build(:learning_session, status: :failed)
      expect(learning_session.status).to eq('failed')
      expect(learning_session.failed?).to be true
    end
  end

  describe 'delegations' do
    let(:organization) { create(:organization) }
    let(:academic_program) { create(:academic_program, organization: organization) }
    let(:curriculum_plan) { create(:curriculum_plan, academic_program: academic_program) }
    let(:modular_certification) { create(:modular_certification, curriculum_plan: curriculum_plan) }
    let(:didactic_unit) { create(:didactic_unit, modular_certification: modular_certification, curriculum_plan: curriculum_plan) }
    let(:academic_period) { create(:academic_period, organization: organization) }
    let(:course_offering) { create(:course_offering, academic_period: academic_period, didactic_unit: didactic_unit) }
    let(:user) { create(:user) }
    let(:teaching_assignment) { create(:teaching_assignment, course_offering: course_offering, user: user) }
    let(:syllabus) { create(:syllabus, teaching_assignment: teaching_assignment) }
    let(:syllabus_week) { syllabus.syllabus_weeks.first }
    let(:learning_session) { create(:learning_session, syllabus_week: syllabus_week) }

    it 'delegates syllabus to syllabus_week' do
      expect(learning_session.syllabus).to eq(syllabus)
    end

    it 'delegates teaching_assignment to syllabus' do
      expect(learning_session.teaching_assignment).to eq(teaching_assignment)
    end

    it 'delegates organization to teaching_assignment' do
      expect(learning_session.organization).to eq(organization)
    end

    it 'delegates didactic_unit to teaching_assignment' do
      expect(learning_session.didactic_unit).to eq(didactic_unit)
    end

    it 'delegates course_offering to teaching_assignment' do
      expect(learning_session.course_offering).to eq(course_offering)
    end
  end

  describe '#editable?' do
    let(:organization) { create(:organization) }
    let(:academic_program) { create(:academic_program, organization: organization) }
    let(:curriculum_plan) { create(:curriculum_plan, academic_program: academic_program) }
    let(:modular_certification) { create(:modular_certification, curriculum_plan: curriculum_plan) }
    let(:didactic_unit) { create(:didactic_unit, modular_certification: modular_certification, curriculum_plan: curriculum_plan) }
    let(:academic_period) { create(:academic_period, organization: organization, status: :active) }
    let(:course_offering) { create(:course_offering, academic_period: academic_period, didactic_unit: didactic_unit) }
    let(:user) { create(:user) }
    let(:teaching_assignment) { create(:teaching_assignment, course_offering: course_offering, user: user, finished: false) }
    let(:syllabus) { create(:syllabus, teaching_assignment: teaching_assignment, review_status: :draft) }
    let(:syllabus_week) { syllabus.syllabus_weeks.first }
    let(:learning_session) { create(:learning_session, syllabus_week: syllabus_week) }

    context 'when syllabus is editable' do
      it 'returns true' do
        expect(learning_session.editable?).to be true
      end
    end

    context 'when syllabus is finalized' do
      before { syllabus.update!(review_status: :finalized) }

      it 'returns false' do
        expect(learning_session.editable?).to be false
      end
    end

    context 'when teaching assignment is finished' do
      before { teaching_assignment.update!(finished: true) }

      it 'returns false' do
        expect(learning_session.editable?).to be false
      end
    end

    context 'when academic period is finished' do
      it 'returns false' do
        # Force creation of all dependencies while period is still active
        learning_session

        # Now update the period status
        academic_period.update!(status: :finished)

        expect(learning_session.editable?).to be false
      end
    end
  end

  describe '#to_context_data' do
    let(:organization) { create(:organization, name: 'IEST Test') }
    let(:academic_program) { create(:academic_program, organization: organization) }
    let(:curriculum_plan) { create(:curriculum_plan, academic_program: academic_program) }
    let(:modular_certification) { create(:modular_certification, curriculum_plan: curriculum_plan) }
    let(:didactic_unit) do
      create(:didactic_unit,
        modular_certification: modular_certification,
        curriculum_plan: curriculum_plan,
        name: 'Programación Web',
        theoretical_hours: 48,
        practical_hours: 72
      )
    end
    let(:academic_period) { create(:academic_period, organization: organization) }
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
        capacity_indicator: 'Crea páginas web básicas',
        session_indicators: 'Indicador 1, Indicador 2',
        evaluation_instrument: 'Rúbrica'
      )
    end
    let(:learning_session) { create(:learning_session, syllabus_week: syllabus_week) }

    before do
      syllabus.syllabus_sections.create!(
        section_type: :summary,
        position: 2,
        status: :completed,
        content: 'Sumilla del curso'
      )
      syllabus.syllabus_sections.create!(
        section_type: :competency_unit,
        position: 3,
        status: :completed,
        content: 'Competencia del módulo'
      )
      syllabus.syllabus_sections.create!(
        section_type: :methodology,
        position: 6,
        status: :completed,
        content: 'Metodología del curso'
      )
    end

    it 'returns a hash with all context data' do
      context_data = learning_session.to_context_data

      expect(context_data).to be_a(Hash)
      expect(context_data[:organization_name]).to eq('IEST Test')
      expect(context_data[:didactic_unit_name]).to eq('Programación Web')
      expect(context_data[:session_name]).to eq('Introducción a HTML')
      expect(context_data[:achievement_indicator]).to eq('Crea páginas web básicas')
      expect(context_data[:session_indicators]).to eq('Indicador 1, Indicador 2')
      expect(context_data[:evaluation_instrument]).to eq('Rúbrica')
      expect(context_data[:theoretical_hours]).to eq(48)
      expect(context_data[:practical_hours]).to eq(72)
      expect(context_data[:syllabus_summary]).to eq('Sumilla del curso')
      expect(context_data[:syllabus_competency]).to eq('Competencia del módulo')
      expect(context_data[:syllabus_methodology]).to eq('Metodología del curso')
    end

    it 'returns nil for missing syllabus sections' do
      syllabus.syllabus_sections.destroy_all

      context_data = learning_session.to_context_data

      expect(context_data[:syllabus_summary]).to be_nil
      expect(context_data[:syllabus_competency]).to be_nil
      expect(context_data[:syllabus_methodology]).to be_nil
    end
  end
end
