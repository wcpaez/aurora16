require 'rails_helper'

RSpec.describe LearningSessionSection, type: :model do
  describe 'associations' do
    it { should belong_to(:learning_session) }
  end

  describe 'enums' do
    describe 'section_type' do
      it 'defines general_info section_type with value 0' do
        section = LearningSessionSection.new(section_type: :general_info)
        expect(section.section_type).to eq('general_info')
        expect(LearningSessionSection.section_types['general_info']).to eq(0)
      end

      it 'defines didactic_sequence section_type with value 1' do
        section = LearningSessionSection.new(section_type: :didactic_sequence)
        expect(section.section_type).to eq('didactic_sequence')
        expect(LearningSessionSection.section_types['didactic_sequence']).to eq(1)
      end

      it 'defines evaluation_activities section_type with value 2' do
        section = LearningSessionSection.new(section_type: :evaluation_activities)
        expect(section.section_type).to eq('evaluation_activities')
        expect(LearningSessionSection.section_types['evaluation_activities']).to eq(2)
      end

      it 'defines checklist section_type with value 3' do
        section = LearningSessionSection.new(section_type: :checklist)
        expect(section.section_type).to eq('checklist')
        expect(LearningSessionSection.section_types['checklist']).to eq(3)
      end

      it 'provides predicate methods for section_type' do
        section = LearningSessionSection.new(section_type: :general_info)
        expect(section.general_info?).to be true
        expect(section.didactic_sequence?).to be false
      end
    end

    describe 'status' do
      it 'defines pending status with value 0' do
        section = LearningSessionSection.new(status: :pending)
        expect(section.status).to eq('pending')
        expect(LearningSessionSection.statuses['pending']).to eq(0)
      end

      it 'defines generating status with value 1' do
        section = LearningSessionSection.new(status: :generating)
        expect(section.status).to eq('generating')
        expect(LearningSessionSection.statuses['generating']).to eq(1)
      end

      it 'defines completed status with value 2' do
        section = LearningSessionSection.new(status: :completed)
        expect(section.status).to eq('completed')
        expect(LearningSessionSection.statuses['completed']).to eq(2)
      end

      it 'defines error status with value 3' do
        section = LearningSessionSection.new(status: :error)
        expect(section.status).to eq('error')
        expect(LearningSessionSection.statuses['error']).to eq(3)
      end

      it 'provides predicate methods for status' do
        section = LearningSessionSection.new(status: :pending)
        expect(section.pending?).to be true
        expect(section.generating?).to be false
        expect(section.completed?).to be false
        expect(section.error?).to be false
      end
    end
  end

  describe 'validations' do
    let(:syllabus) { create(:syllabus) }
    let(:syllabus_week) { SyllabusWeek.create!(syllabus: syllabus, week_number: 1, start_date: Date.current, end_date: Date.current + 7.days) }
    let(:learning_session) { LearningSession.create!(syllabus_week: syllabus_week) }

    it 'validates uniqueness of section_type scoped to learning_session_id' do
      LearningSessionSection.create!(
        learning_session: learning_session,
        section_type: :general_info,
        position: 1
      )

      duplicate_section = LearningSessionSection.new(
        learning_session: learning_session,
        section_type: :general_info,
        position: 2
      )

      expect(duplicate_section).not_to be_valid
      expect(duplicate_section.errors[:section_type]).to include('has already been taken')
    end

    it 'allows same section_type for different learning_sessions' do
      another_week = SyllabusWeek.create!(syllabus: syllabus, week_number: 2, start_date: Date.current + 7.days, end_date: Date.current + 14.days)
      another_learning_session = LearningSession.create!(syllabus_week: another_week)

      LearningSessionSection.create!(
        learning_session: learning_session,
        section_type: :general_info,
        position: 1
      )

      another_section = LearningSessionSection.new(
        learning_session: another_learning_session,
        section_type: :general_info,
        position: 1
      )

      expect(another_section).to be_valid
    end

    it 'validates presence of position' do
      section = LearningSessionSection.new(
        learning_session: learning_session,
        section_type: :general_info,
        position: nil
      )

      expect(section).not_to be_valid
      expect(section.errors[:position]).to include("can't be blank")
    end
  end

  describe 'scopes' do
    let(:syllabus) { create(:syllabus) }
    let(:syllabus_week) { SyllabusWeek.create!(syllabus: syllabus, week_number: 1, start_date: Date.current, end_date: Date.current + 7.days) }
    let(:learning_session) { LearningSession.create!(syllabus_week: syllabus_week) }

    describe '.ordered' do
      it 'orders sections by position' do
        section3 = LearningSessionSection.create!(
          learning_session: learning_session,
          section_type: :checklist,
          position: 3
        )
        section1 = LearningSessionSection.create!(
          learning_session: learning_session,
          section_type: :general_info,
          position: 1
        )
        section2 = LearningSessionSection.create!(
          learning_session: learning_session,
          section_type: :didactic_sequence,
          position: 2
        )

        ordered_sections = LearningSessionSection.ordered
        expect(ordered_sections.pluck(:id)).to eq([ section1.id, section2.id, section3.id ])
      end
    end
  end

  describe '#mark_as_generating!' do
    let(:syllabus) { create(:syllabus) }
    let(:syllabus_week) { SyllabusWeek.create!(syllabus: syllabus, week_number: 1, start_date: Date.current, end_date: Date.current + 7.days) }
    let(:learning_session) { LearningSession.create!(syllabus_week: syllabus_week) }
    let(:section) do
      LearningSessionSection.create!(
        learning_session: learning_session,
        section_type: :general_info,
        position: 1,
        status: :pending,
        error_message: 'Previous error'
      )
    end

    it 'updates status to generating' do
      expect { section.mark_as_generating! }.to change { section.status }.from('pending').to('generating')
    end

    it 'clears error_message' do
      expect { section.mark_as_generating! }.to change { section.error_message }.from('Previous error').to(nil)
    end

    it 'persists the changes to the database' do
      section.mark_as_generating!
      section.reload
      expect(section.generating?).to be true
      expect(section.error_message).to be_nil
    end

    it 'returns true on successful update' do
      expect(section.mark_as_generating!).to be true
    end
  end

  describe '#mark_as_completed!' do
    let(:syllabus) { create(:syllabus) }
    let(:syllabus_week) { SyllabusWeek.create!(syllabus: syllabus, week_number: 1, start_date: Date.current, end_date: Date.current + 7.days) }
    let(:learning_session) { LearningSession.create!(syllabus_week: syllabus_week) }
    let(:section) do
      LearningSessionSection.create!(
        learning_session: learning_session,
        section_type: :general_info,
        position: 1,
        status: :generating,
        error_message: 'Some error'
      )
    end
    let(:content_text) { 'Generated content for the section' }

    it 'updates status to completed' do
      expect { section.mark_as_completed!(content_text) }.to change { section.status }.from('generating').to('completed')
    end

    it 'updates content with provided text' do
      expect { section.mark_as_completed!(content_text) }.to change { section.content }.from(nil).to(content_text)
    end

    it 'sets generated_at to current time' do
      section.mark_as_completed!(content_text)
      expect(section.generated_at).to be_within(1.second).of(Time.current)
    end

    it 'clears error_message' do
      expect { section.mark_as_completed!(content_text) }.to change { section.error_message }.from('Some error').to(nil)
    end

    it 'persists all changes to the database' do
      section.mark_as_completed!(content_text)
      section.reload
      expect(section.completed?).to be true
      expect(section.content).to eq(content_text)
      expect(section.generated_at).not_to be_nil
      expect(section.error_message).to be_nil
    end

    it 'returns true on successful update' do
      expect(section.mark_as_completed!(content_text)).to be true
    end
  end

  describe '#mark_as_error!' do
    let(:syllabus) { create(:syllabus) }
    let(:syllabus_week) { SyllabusWeek.create!(syllabus: syllabus, week_number: 1, start_date: Date.current, end_date: Date.current + 7.days) }
    let(:learning_session) { LearningSession.create!(syllabus_week: syllabus_week) }
    let(:section) do
      LearningSessionSection.create!(
        learning_session: learning_session,
        section_type: :general_info,
        position: 1,
        status: :generating
      )
    end
    let(:error_msg) { 'Failed to generate content' }

    it 'updates status to error' do
      expect { section.mark_as_error!(error_msg) }.to change { section.status }.from('generating').to('error')
    end

    it 'sets error_message with provided message' do
      expect { section.mark_as_error!(error_msg) }.to change { section.error_message }.from(nil).to(error_msg)
    end

    it 'persists the changes to the database' do
      section.mark_as_error!(error_msg)
      section.reload
      expect(section.error?).to be true
      expect(section.error_message).to eq(error_msg)
    end

    it 'returns true on successful update' do
      expect(section.mark_as_error!(error_msg)).to be true
    end
  end
end
