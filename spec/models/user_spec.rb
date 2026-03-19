require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:email) }
    it { should validate_numericality_of(:active_courses_limit).is_greater_than(0).only_integer }
  end

  describe 'associations' do
    it { should have_many(:teaching_assignments).dependent(:destroy) }
    it { should have_many(:payments).dependent(:destroy) }
    it { should belong_to(:last_active_course).class_name('TeachingAssignment').optional }
    it { should have_one(:coordinated_program).class_name('AcademicProgram').with_foreign_key(:coordinator_id).dependent(:nullify) }
  end

  describe '#full_name' do
    context 'when both first_name and last_name are present' do
      it 'returns first and last name concatenated' do
        user = create(:user, first_name: 'John', last_name: 'Doe')
        expect(user.full_name).to eq('John Doe')
      end
    end

    context 'when only first_name is present' do
      it 'returns only first_name' do
        user = create(:user, first_name: 'John', last_name: nil)
        expect(user.full_name).to eq('John')
      end
    end

    context 'when only last_name is present' do
      it 'returns only last_name' do
        user = create(:user, first_name: nil, last_name: 'Doe')
        expect(user.full_name).to eq('Doe')
      end
    end

    context 'when both names are blank' do
      it 'returns nil' do
        user = create(:user, first_name: nil, last_name: nil)
        expect(user.full_name).to be_nil
      end
    end
  end

  describe '#display_name' do
    context 'when full_name is present' do
      it 'returns full_name' do
        user = create(:user, first_name: 'John', last_name: 'Doe')
        expect(user.display_name).to eq('John Doe')
      end
    end

    context 'when full_name is blank' do
      it 'returns email username' do
        user = create(:user, first_name: nil, last_name: nil, email: 'john.doe@example.com')
        expect(user.display_name).to eq('john.doe')
      end
    end
  end

  describe '#can_create_more_courses?' do
    context 'when under limit' do
      it 'returns true' do
        user = create(:user, active_courses_limit: 3)
        create_list(:teaching_assignment, 2, user: user)
        expect(user.can_create_more_courses?).to be true
      end
    end

    context 'when at limit' do
      it 'returns false' do
        user = create(:user, :at_limit)
        create(:teaching_assignment, user: user)
        expect(user.can_create_more_courses?).to be false
      end
    end

    context 'when over limit' do
      it 'returns false' do
        user = create(:user, active_courses_limit: 1)
        create_list(:teaching_assignment, 2, user: user)
        expect(user.can_create_more_courses?).to be false
      end
    end
  end

  describe '#remaining_course_slots' do
    context 'when under limit' do
      it 'returns remaining slots' do
        user = create(:user, active_courses_limit: 3)
        create(:teaching_assignment, user: user)
        expect(user.remaining_course_slots).to eq(2)
      end
    end

    context 'when at limit' do
      it 'returns 0' do
        user = create(:user, active_courses_limit: 2)
        create_list(:teaching_assignment, 2, user: user)
        expect(user.remaining_course_slots).to eq(0)
      end
    end

    context 'when over limit' do
      it 'returns 0' do
        user = create(:user, active_courses_limit: 1)
        create_list(:teaching_assignment, 2, user: user)
        expect(user.remaining_course_slots).to eq(0)
      end
    end
  end

  describe 'role enum' do
    it 'defines profesor role with value 0' do
      user = create(:user, role: :profesor)
      expect(user.role).to eq('profesor')
      expect(User.roles['profesor']).to eq(0)
    end

    it 'defines coordinator role with value 1' do
      user = create(:user, role: :coordinator)
      expect(user.role).to eq('coordinator')
      expect(User.roles['coordinator']).to eq(1)
    end

    it 'defaults to profesor role for new users' do
      user = User.new(email: 'test@example.com', password: 'password123')
      expect(user.role).to eq('profesor')
    end
  end

  describe '#coordinator?' do
    context 'when user is a coordinator and not admin' do
      it 'returns true' do
        user = create(:user, role: :coordinator, admin: false)
        expect(user.coordinator?).to be true
      end
    end

    context 'when user is a profesor' do
      it 'returns false' do
        user = create(:user, role: :profesor, admin: false)
        expect(user.coordinator?).to be false
      end
    end

    context 'when user is admin' do
      it 'returns false because admins ignore role attribute' do
        user = create(:user, role: :profesor, admin: false)
        user.update_column(:admin, true) # Bypass callback to keep role value
        expect(user.coordinator?).to be false
      end
    end
  end

  describe '#profesor?' do
    context 'when user is a profesor and not admin' do
      it 'returns true' do
        user = create(:user, role: :profesor, admin: false)
        expect(user.profesor?).to be true
      end
    end

    context 'when user is a coordinator' do
      it 'returns false' do
        user = create(:user, role: :coordinator, admin: false)
        expect(user.profesor?).to be false
      end
    end

    context 'when user is admin' do
      it 'returns false because admins ignore role attribute' do
        user = create(:user, role: :coordinator, admin: false)
        user.update_column(:admin, true) # Bypass callback to keep role value
        expect(user.profesor?).to be false
      end
    end
  end

  describe '#display_role' do
    context 'when user is admin' do
      it 'returns "Administrador"' do
        user = create(:user, role: :profesor, admin: false)
        user.update_column(:admin, true)
        expect(user.display_role).to eq('Administrador')
      end
    end

    context 'when user is coordinator' do
      it 'returns "Coordinador"' do
        user = create(:user, role: :coordinator, admin: false)
        expect(user.display_role).to eq('Coordinador')
      end
    end

    context 'when user is profesor' do
      it 'returns "Profesor"' do
        user = create(:user, role: :profesor, admin: false)
        expect(user.display_role).to eq('Profesor')
      end
    end
  end

  describe '.coordinators scope' do
    it 'returns only non-admin users with coordinator role' do
      coordinator1 = create(:user, role: :coordinator, admin: false)
      coordinator2 = create(:user, role: :coordinator, admin: false)
      profesor = create(:user, role: :profesor, admin: false)
      admin_user = create(:user, role: :profesor, admin: false)
      admin_user.update_column(:admin, true)

      coordinators = User.coordinators
      expect(coordinators).to include(coordinator1, coordinator2)
      expect(coordinators).not_to include(profesor, admin_user)
    end
  end

  describe '.profesores scope' do
    it 'returns only non-admin users with profesor role' do
      profesor1 = create(:user, role: :profesor, admin: false)
      profesor2 = create(:user, role: :profesor, admin: false)
      coordinator = create(:user, role: :coordinator, admin: false)
      admin_user = create(:user, role: :profesor, admin: false)
      admin_user.update_column(:admin, true)

      profesores = User.profesores
      expect(profesores).to include(profesor1, profesor2)
      expect(profesores).not_to include(coordinator, admin_user)
    end
  end

  describe '.coordinators_with_program scope' do
    it 'returns only coordinators with assigned programs' do
      coordinator_with_program = create(:user, role: :coordinator, admin: false)
      coordinator_without_program = create(:user, role: :coordinator, admin: false)
      profesor = create(:user, role: :profesor, admin: false)

      program = create(:academic_program, coordinator: coordinator_with_program)

      coordinators = User.coordinators_with_program
      expect(coordinators).to include(coordinator_with_program)
      expect(coordinators).not_to include(coordinator_without_program, profesor)
    end
  end

  describe '.coordinators_without_program scope' do
    it 'returns only coordinators without assigned programs' do
      coordinator_with_program = create(:user, role: :coordinator, admin: false)
      coordinator_without_program = create(:user, role: :coordinator, admin: false)
      profesor = create(:user, role: :profesor, admin: false)

      program = create(:academic_program, coordinator: coordinator_with_program)

      coordinators = User.coordinators_without_program
      expect(coordinators).to include(coordinator_without_program)
      expect(coordinators).not_to include(coordinator_with_program, profesor)
    end
  end

  describe '#has_coordinated_program?' do
    context 'when user has a coordinated program' do
      it 'returns true' do
        coordinator = create(:user, role: :coordinator, admin: false)
        program = create(:academic_program, coordinator: coordinator)

        expect(coordinator.has_coordinated_program?).to be true
      end
    end

    context 'when user does not have a coordinated program' do
      it 'returns false' do
        coordinator = create(:user, role: :coordinator, admin: false)

        expect(coordinator.has_coordinated_program?).to be false
      end
    end
  end

  describe '#coordinated_program_name' do
    context 'when user has a coordinated program' do
      it 'returns the program name' do
        coordinator = create(:user, role: :coordinator, admin: false)
        program = create(:academic_program, name: 'Desarrollo de Software', coordinator: coordinator)

        expect(coordinator.coordinated_program_name).to eq('Desarrollo de Software')
      end
    end

    context 'when user does not have a coordinated program' do
      it 'returns nil' do
        coordinator = create(:user, role: :coordinator, admin: false)

        expect(coordinator.coordinated_program_name).to be_nil
      end
    end
  end
end
