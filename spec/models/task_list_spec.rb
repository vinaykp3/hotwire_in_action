require 'rails_helper'

RSpec.describe TaskList, type: :model do
  subject { build(:task_list) }

  describe 'associations' do
    it { is_expected.to belong_to(:user) }

    # Task model will be created in a later task (5.1)
    # Verify the association is declared in the model
    it 'declares has_many :tasks with dependent destroy' do
      association = described_class.reflect_on_association(:tasks)
      expect(association).not_to be_nil
      expect(association.macro).to eq(:has_many)
      expect(association.options[:dependent]).to eq(:destroy)
    end
  end

  describe 'broadcasting' do
    before do
      ActionCable.server.pubsub.clear
    end

    it 'broadcasts header update when name changes' do
      task_list = create(:task_list, name: "Original Name")
      stream = task_list.to_gid_param
      ActionCable.server.pubsub.clear

      expect {
        task_list.update!(name: "New Name")
      }.to change { ActionCable.server.pubsub.broadcasts(stream).size }.by(1)
    end

    it 'does not broadcast when name is unchanged' do
      task_list = create(:task_list, name: "Same Name")
      stream = task_list.to_gid_param
      ActionCable.server.pubsub.clear

      expect {
        task_list.touch
      }.not_to change { ActionCable.server.pubsub.broadcasts(stream).size }
    end
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }

    it 'is valid with a name and user' do
      task_list = build(:task_list)
      expect(task_list).to be_valid
    end

    it 'is invalid without a name' do
      task_list = build(:task_list, name: nil)
      expect(task_list).not_to be_valid
      expect(task_list.errors[:name]).to include("can't be blank")
    end

    it 'is invalid with a blank name' do
      task_list = build(:task_list, name: '')
      expect(task_list).not_to be_valid
    end
  end
end
