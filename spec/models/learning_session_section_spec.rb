require 'rails_helper'

RSpec.describe LearningSessionSection, type: :model do
  describe 'associations' do
    it { should belong_to(:learning_session) }
  end

  describe 'validations' do
    subject { build(:learning_session_section) }

    it { should validate_presence_of(:section_type) }
    it { should validate_presence_of(:position) }

    describe 'uniqueness of section_type scoped to learning_session_id' do
      let(:learning_session) { create(:learning_session) }
      let!(:existing_section) do
        create(:learning_session_section,
          learning_session: learning_session,
          section_type: :general_info,
          position: 1
        )
      end

      it 'does not allow duplicate section_type for the same learning_session' do
        duplicate_section = build(:learning_session_section,
          learning_session: learning_session,
          section_type: :general_info,
          position: 2
        )

        expect(duplicate_section).not_to be_valid
        expect(duplicate_section.errors[:section_type]).to include('has already been taken')
      end

      it 'allows same section_type for different learning_sessions' do
        other_learning_session = create(:learning_session)
        other_section = build(:learning_session_section,
          learning_session: other_learning_session,
          section_type: :general_info,
          position: 1
        )

        expect(other_section).to be_valid
      end
    end
  end

  describe 'enums' do
    describe 'section_type' do
      it 'defines section_type enum with correct values' do
        expect(LearningSessionSection.section_types).to eq({
          'general_info' => 0,
          'didactic_sequence_inicio' => 1,
          'didactic_sequence_proceso' => 2,
          'didactic_sequence_cierre' => 3,
          'evaluation_activity' => 4,
          'evaluation_instrument' => 5
        })
      end

      it 'allows setting section_type to general_info' do
        section = build(:learning_session_section, section_type: :general_info)
        expect(section.section_type).to eq('general_info')
        expect(section.general_info?).to be true
      end

      it 'allows setting section_type to didactic_sequence_inicio' do
        section = build(:learning_session_section, section_type: :didactic_sequence_inicio)
        expect(section.section_type).to eq('didactic_sequence_inicio')
        expect(section.didactic_sequence_inicio?).to be true
      end

      it 'allows setting section_type to didactic_sequence_proceso' do
        section = build(:learning_session_section, section_type: :didactic_sequence_proceso)
        expect(section.section_type).to eq('didactic_sequence_proceso')
        expect(section.didactic_sequence_proceso?).to be true
      end

      it 'allows setting section_type to didactic_sequence_cierre' do
        section = build(:learning_session_section, section_type: :didactic_sequence_cierre)
        expect(section.section_type).to eq('didactic_sequence_cierre')
        expect(section.didactic_sequence_cierre?).to be true
      end

      it 'allows setting section_type to evaluation_activity' do
        section = build(:learning_session_section, section_type: :evaluation_activity)
        expect(section.section_type).to eq('evaluation_activity')
        expect(section.evaluation_activity?).to be true
      end

      it 'allows setting section_type to evaluation_instrument' do
        section = build(:learning_session_section, section_type: :evaluation_instrument)
        expect(section.section_type).to eq('evaluation_instrument')
        expect(section.evaluation_instrument?).to be true
      end
    end

    describe 'status' do
      it 'defines status enum with correct values' do
        expect(LearningSessionSection.statuses).to eq({
          'pending' => 0,
          'generating' => 1,
          'completed' => 2,
          'error' => 3
        })
      end

      it 'allows setting status to pending' do
        section = build(:learning_session_section, status: :pending)
        expect(section.status).to eq('pending')
        expect(section.pending?).to be true
      end

      it 'allows setting status to generating' do
        section = build(:learning_session_section, status: :generating)
        expect(section.status).to eq('generating')
        expect(section.generating?).to be true
      end

      it 'allows setting status to completed' do
        section = build(:learning_session_section, status: :completed)
        expect(section.status).to eq('completed')
        expect(section.completed?).to be true
      end

      it 'allows setting status to error' do
        section = build(:learning_session_section, status: :error)
        expect(section.status).to eq('error')
        expect(section.error?).to be true
      end
    end
  end

  describe 'scopes' do
    describe '.ordered' do
      let(:learning_session) { create(:learning_session) }

      it 'returns sections ordered by position' do
        section_3 = create(:learning_session_section,
          learning_session: learning_session,
          section_type: :evaluation_activity,
          position: 3
        )
        section_1 = create(:learning_session_section,
          learning_session: learning_session,
          section_type: :general_info,
          position: 1
        )
        section_2 = create(:learning_session_section,
          learning_session: learning_session,
          section_type: :didactic_sequence_inicio,
          position: 2
        )

        ordered_sections = learning_session.learning_session_sections.ordered

        expect(ordered_sections.to_a).to eq([ section_1, section_2, section_3 ])
      end
    end
  end
end
