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
end
