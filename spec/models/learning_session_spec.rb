require 'rails_helper'

RSpec.describe LearningSession, type: :model do
  describe 'associations' do
    it { should belong_to(:syllabus_week) }
    it { should have_many(:learning_session_sections).dependent(:destroy) }
  end

  describe 'delegations' do
    let(:organization) { create(:organization) }
    let(:academic_program) { create(:academic_program, organization: organization) }
    let(:curriculum_plan) { create(:curriculum_plan, academic_program: academic_program) }
    let(:didactic_unit) { create(:didactic_unit, curriculum_plan: curriculum_plan) }
    let(:academic_period) { create(:academic_period, organization: organization, status: :active) }
    let(:course_offering) { create(:course_offering, didactic_unit: didactic_unit, academic_period: academic_period) }
    let(:user) { create(:user) }
    let(:teaching_assignment) { create(:teaching_assignment, course_offering: course_offering, user: user) }
    let(:syllabus) { create(:syllabus, teaching_assignment: teaching_assignment) }
    let(:syllabus_week) { SyllabusWeek.create!(syllabus: syllabus, week_number: 1, start_date: Date.current, end_date: Date.current + 7.days) }
    let(:learning_session) { LearningSession.create!(syllabus_week: syllabus_week) }

    it 'delegates syllabus to syllabus_week' do
      expect(learning_session.syllabus).to eq(syllabus)
    end

    it 'delegates week_number to syllabus_week' do
      expect(learning_session.week_number).to eq(1)
    end

    it 'delegates teaching_assignment to syllabus' do
      expect(learning_session.teaching_assignment).to eq(teaching_assignment)
    end

    it 'delegates didactic_unit to syllabus' do
      expect(learning_session.didactic_unit).to eq(didactic_unit)
    end

    it 'delegates course_offering to syllabus' do
      expect(learning_session.course_offering).to eq(course_offering)
    end

    it 'delegates academic_period to syllabus' do
      expect(learning_session.academic_period).to eq(academic_period)
    end

    it 'delegates user to syllabus' do
      expect(learning_session.user).to eq(user)
    end

    it 'delegates organization to syllabus' do
      expect(learning_session.organization).to eq(organization)
    end
  end

  describe 'enums' do
    describe 'status' do
      it 'defines pending status with value 0' do
        learning_session = LearningSession.new(status: :pending)
        expect(learning_session.status).to eq('pending')
        expect(LearningSession.statuses['pending']).to eq(0)
      end

      it 'defines generating status with value 1' do
        learning_session = LearningSession.new(status: :generating)
        expect(learning_session.status).to eq('generating')
        expect(LearningSession.statuses['generating']).to eq(1)
      end

      it 'defines completed status with value 2' do
        learning_session = LearningSession.new(status: :completed)
        expect(learning_session.status).to eq('completed')
        expect(LearningSession.statuses['completed']).to eq(2)
      end

      it 'defines failed status with value 3' do
        learning_session = LearningSession.new(status: :failed)
        expect(learning_session.status).to eq('failed')
        expect(LearningSession.statuses['failed']).to eq(3)
      end
    end

    describe 'review_status' do
      it 'defines draft review_status with value 0' do
        learning_session = LearningSession.new(review_status: :draft)
        expect(learning_session.review_status).to eq('draft')
        expect(LearningSession.review_statuses['draft']).to eq(0)
      end

      it 'defines finalized review_status with value 1' do
        learning_session = LearningSession.new(review_status: :finalized)
        expect(learning_session.review_status).to eq('finalized')
        expect(LearningSession.review_statuses['finalized']).to eq(1)
      end

      it 'provides review_draft? predicate method' do
        learning_session = LearningSession.new(review_status: :draft)
        expect(learning_session.review_draft?).to be true
      end

      it 'provides review_finalized? predicate method' do
        learning_session = LearningSession.new(review_status: :finalized)
        expect(learning_session.review_finalized?).to be true
      end
    end
  end

  describe 'validations' do
    let(:syllabus) { create(:syllabus) }
    let(:syllabus_week) { SyllabusWeek.create!(syllabus: syllabus, week_number: 1, start_date: Date.current, end_date: Date.current + 7.days) }

    it 'validates uniqueness of syllabus_week_id' do
      LearningSession.create!(syllabus_week: syllabus_week)
      duplicate_learning_session = LearningSession.new(syllabus_week: syllabus_week)

      expect(duplicate_learning_session).not_to be_valid
      expect(duplicate_learning_session.errors[:syllabus_week_id]).to include('has already been taken')
    end

    it 'allows learning session with different syllabus_week' do
      LearningSession.create!(syllabus_week: syllabus_week)
      another_week = SyllabusWeek.create!(syllabus: syllabus, week_number: 2, start_date: Date.current + 7.days, end_date: Date.current + 14.days)
      another_learning_session = LearningSession.new(syllabus_week: another_week)

      expect(another_learning_session).to be_valid
    end
  end

  describe '#editable?' do
    let(:organization) { create(:organization) }
    let(:academic_program) { create(:academic_program, organization: organization) }
    let(:curriculum_plan) { create(:curriculum_plan, academic_program: academic_program) }
    let(:didactic_unit) { create(:didactic_unit, curriculum_plan: curriculum_plan) }
    let(:user) { create(:user) }

    context 'when review_status is draft and course is active' do
      it 'returns true' do
        academic_period = create(:academic_period, organization: organization, status: :active)
        course_offering = create(:course_offering, didactic_unit: didactic_unit, academic_period: academic_period)
        teaching_assignment = create(:teaching_assignment, course_offering: course_offering, user: user, finished: false)
        syllabus = create(:syllabus, teaching_assignment: teaching_assignment, review_status: :draft)
        syllabus_week = SyllabusWeek.create!(syllabus: syllabus, week_number: 1, start_date: Date.current, end_date: Date.current + 7.days)
        learning_session = LearningSession.create!(syllabus_week: syllabus_week, review_status: :draft)

        expect(learning_session.editable?).to be true
      end
    end

    context 'when review_status is finalized' do
      it 'returns false' do
        academic_period = create(:academic_period, organization: organization, status: :active)
        course_offering = create(:course_offering, didactic_unit: didactic_unit, academic_period: academic_period)
        teaching_assignment = create(:teaching_assignment, course_offering: course_offering, user: user, finished: false)
        syllabus = create(:syllabus, teaching_assignment: teaching_assignment, review_status: :draft)
        syllabus_week = SyllabusWeek.create!(syllabus: syllabus, week_number: 1, start_date: Date.current, end_date: Date.current + 7.days)
        learning_session = LearningSession.create!(syllabus_week: syllabus_week, review_status: :finalized)

        expect(learning_session.editable?).to be false
      end
    end

    context 'when course is not active (teaching_assignment finished)' do
      it 'returns false' do
        academic_period = create(:academic_period, organization: organization, status: :active)
        course_offering = create(:course_offering, didactic_unit: didactic_unit, academic_period: academic_period)
        teaching_assignment = create(:teaching_assignment, course_offering: course_offering, user: user, finished: true)
        syllabus = create(:syllabus, teaching_assignment: teaching_assignment, review_status: :draft)
        syllabus_week = SyllabusWeek.create!(syllabus: syllabus, week_number: 1, start_date: Date.current, end_date: Date.current + 7.days)
        learning_session = LearningSession.create!(syllabus_week: syllabus_week, review_status: :draft)

        expect(learning_session.editable?).to be false
      end
    end

    context 'when academic period is finished' do
      it 'returns false' do
        academic_period = create(:academic_period, organization: organization, status: :active)
        course_offering = create(:course_offering, didactic_unit: didactic_unit, academic_period: academic_period)
        teaching_assignment = create(:teaching_assignment, course_offering: course_offering, user: user, finished: false)
        syllabus = create(:syllabus, teaching_assignment: teaching_assignment, review_status: :draft)
        syllabus_week = SyllabusWeek.create!(syllabus: syllabus, week_number: 1, start_date: Date.current, end_date: Date.current + 7.days)
        learning_session = LearningSession.create!(syllabus_week: syllabus_week, review_status: :draft)

        # Change period status after creating the teaching assignment
        academic_period.update!(status: :finished)

        expect(learning_session.editable?).to be false
      end
    end
  end

  describe '#finalize!' do
    let(:syllabus) { create(:syllabus) }
    let(:syllabus_week) { SyllabusWeek.create!(syllabus: syllabus, week_number: 1, start_date: Date.current, end_date: Date.current + 7.days) }
    let(:learning_session) { LearningSession.create!(syllabus_week: syllabus_week, review_status: :draft) }

    it 'changes review_status from draft to finalized' do
      expect { learning_session.finalize! }.to change { learning_session.review_status }.from('draft').to('finalized')
    end

    it 'persists the change to the database' do
      learning_session.finalize!
      expect(learning_session.reload.review_finalized?).to be true
    end

    it 'returns true on successful update' do
      expect(learning_session.finalize!).to be true
    end
  end
end
