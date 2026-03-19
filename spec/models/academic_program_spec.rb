require 'rails_helper'

RSpec.describe AcademicProgram, type: :model do
  describe 'associations' do
    it { should belong_to(:organization) }
    it { should belong_to(:coordinator).class_name('User').optional }
    it { should have_many(:curriculum_plans).dependent(:restrict_with_error) }
  end

  describe 'validations' do
    subject { build(:academic_program) }

    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:code) }
    it { should validate_presence_of(:organization) }
    it { should validate_uniqueness_of(:code) }

    describe 'coordinator uniqueness' do
      let(:coordinator) { create(:user, role: :coordinator, admin: false) }
      let!(:program1) { create(:academic_program, coordinator: coordinator) }

      it 'prevents assigning same coordinator to multiple programs' do
        program2 = build(:academic_program, coordinator: coordinator)

        expect(program2).not_to be_valid
        expect(program2.errors[:coordinator_id]).to include(match(/ya está asignado/))
      end

      it 'allows updating program with same coordinator' do
        program1.name = 'Updated Name'

        expect(program1).to be_valid
      end

      it 'allows nil coordinator' do
        program = build(:academic_program, coordinator: nil)

        expect(program).to be_valid
      end

      it 'error message includes name of conflicting program' do
        program2 = build(:academic_program, coordinator: coordinator)
        program2.valid?

        expect(program2.errors[:coordinator_id].first).to include(program1.name)
      end
    end

    describe 'coordinator role validation' do
      it 'rejects users without coordinator role' do
        profesor = create(:user, role: :profesor, admin: false)
        program = build(:academic_program, coordinator: profesor)

        expect(program).not_to be_valid
        expect(program.errors[:coordinator_id]).to include(match(/rol de coordinador/))
      end

      it 'accepts users with coordinator role' do
        coordinator = create(:user, role: :coordinator, admin: false)
        program = build(:academic_program, coordinator: coordinator)

        expect(program).to be_valid
      end

      it 'error message indicates user must be coordinator' do
        profesor = create(:user, role: :profesor, admin: false)
        program = build(:academic_program, coordinator: profesor)
        program.valid?

        expect(program.errors[:coordinator_id].first).to eq('debe ser un usuario con rol de coordinador')
      end
    end
  end

  describe 'scopes' do
    describe '.with_coordinator' do
      let!(:with_coord) { create(:academic_program, coordinator: create(:user, role: :coordinator, admin: false)) }
      let!(:without_coord) { create(:academic_program, coordinator: nil) }

      it 'filters programs with coordinator' do
        expect(AcademicProgram.with_coordinator).to include(with_coord)
        expect(AcademicProgram.with_coordinator).not_to include(without_coord)
      end
    end

    describe '.without_coordinator' do
      let!(:with_coord) { create(:academic_program, coordinator: create(:user, role: :coordinator, admin: false)) }
      let!(:without_coord) { create(:academic_program, coordinator: nil) }

      it 'filters programs without coordinator' do
        expect(AcademicProgram.without_coordinator).to include(without_coord)
        expect(AcademicProgram.without_coordinator).not_to include(with_coord)
      end
    end
  end

  describe '#has_coordinator?' do
    context 'when coordinator is assigned' do
      it 'returns true' do
        coordinator = create(:user, role: :coordinator, admin: false)
        program = create(:academic_program, coordinator: coordinator)

        expect(program.has_coordinator?).to be true
      end
    end

    context 'when no coordinator is assigned' do
      it 'returns false' do
        program = create(:academic_program, coordinator: nil)

        expect(program.has_coordinator?).to be false
      end
    end
  end

  describe '#coordinator_name' do
    context 'when coordinator has full_name' do
      it 'returns coordinator full_name' do
        coordinator = create(:user, role: :coordinator, admin: false, first_name: 'Juan', last_name: 'Pérez')
        program = create(:academic_program, coordinator: coordinator)

        expect(program.coordinator_name).to eq('Juan Pérez')
      end
    end

    context 'when coordinator has no full_name' do
      it 'returns coordinator display_name' do
        coordinator = create(:user, role: :coordinator, admin: false, first_name: nil, last_name: nil, email: 'juan.perez@example.com')
        program = create(:academic_program, coordinator: coordinator)

        expect(program.coordinator_name).to eq('juan.perez')
      end
    end

    context 'when no coordinator is assigned' do
      it 'returns nil' do
        program = create(:academic_program, coordinator: nil)

        expect(program.coordinator_name).to be_nil
      end
    end
  end

  describe '#coordinator_email' do
    context 'when coordinator is assigned' do
      it 'returns coordinator email' do
        coordinator = create(:user, role: :coordinator, admin: false, email: 'coordinator@example.com')
        program = create(:academic_program, coordinator: coordinator)

        expect(program.coordinator_email).to eq('coordinator@example.com')
      end
    end

    context 'when no coordinator is assigned' do
      it 'returns nil' do
        program = create(:academic_program, coordinator: nil)

        expect(program.coordinator_email).to be_nil
      end
    end
  end
end
