require 'rails_helper'

RSpec.describe Organization, type: :model do
  subject { build(:organization) }

  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:name) }
  end

  describe 'associations' do
    it { should have_many(:academic_programs).dependent(:restrict_with_error) }
    it { should have_many(:academic_periods).dependent(:restrict_with_error) }
  end

  describe 'scopes' do
    describe '.active' do
      it 'returns only active organizations' do
        active_org = create(:organization, active: true)
        inactive_org = create(:organization, :inactive)

        expect(Organization.active).to include(active_org)
        expect(Organization.active).not_to include(inactive_org)
      end
    end
  end
end
