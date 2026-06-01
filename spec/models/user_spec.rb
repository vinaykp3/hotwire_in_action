require 'rails_helper'

RSpec.describe User, type: :model do
  subject { build(:user) }

  describe 'associations' do
    it { is_expected.to have_many(:task_lists).dependent(:destroy) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_uniqueness_of(:email).case_insensitive }
    it { is_expected.to validate_length_of(:password).is_at_least(8) }
    it { is_expected.to have_secure_password }

    it 'validates email format' do
      user = build(:user, email: 'invalid-email')
      expect(user).not_to be_valid
      expect(user.errors[:email]).to include('is invalid')
    end

    it 'accepts valid email formats' do
      user = build(:user, email: 'valid@example.com')
      expect(user).to be_valid
    end

    it 'rejects duplicate emails case-insensitively' do
      create(:user, email: 'Test@Example.com')
      duplicate = build(:user, email: 'test@example.com')
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:email]).to include('has already been taken')
    end

    it 'rejects passwords shorter than 8 characters' do
      user = build(:user, password: 'short', password_confirmation: 'short')
      expect(user).not_to be_valid
      expect(user.errors[:password]).to include('is too short (minimum is 8 characters)')
    end

    it 'accepts passwords of 8 or more characters' do
      user = build(:user, password: 'longpass', password_confirmation: 'longpass')
      expect(user).to be_valid
    end
  end

  describe 'email normalization' do
    it 'normalizes email to lowercase and strips whitespace' do
      user = create(:user, email: '  Test@Example.COM  ')
      expect(user.email).to eq('test@example.com')
    end
  end

  describe 'has_secure_password' do
    it 'authenticates with correct password' do
      user = create(:user, password: 'password123', password_confirmation: 'password123')
      expect(user.authenticate('password123')).to eq(user)
    end

    it 'does not authenticate with incorrect password' do
      user = create(:user, password: 'password123', password_confirmation: 'password123')
      expect(user.authenticate('wrongpassword')).to be_falsey
    end
  end
end
