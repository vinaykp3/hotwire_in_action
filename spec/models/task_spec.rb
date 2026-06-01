require 'rails_helper'

RSpec.describe Task, type: :model do
  subject { build(:task) }

  describe 'associations' do
    it { is_expected.to belong_to(:task_list) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:title) }

    it 'is valid with valid attributes' do
      task = build(:task)
      expect(task).to be_valid
    end

    it 'is invalid without a title' do
      task = build(:task, title: nil)
      expect(task).not_to be_valid
      expect(task.errors[:title]).to include("can't be blank")
    end

    it 'is invalid with a blank title' do
      task = build(:task, title: '')
      expect(task).not_to be_valid
    end

    it 'is invalid with an invalid priority' do
      expect {
        build(:task, priority: :invalid)
      }.to raise_error(ArgumentError, /'invalid' is not a valid priority/)
    end

    it 'is valid with low priority' do
      task = build(:task, priority: :low)
      expect(task).to be_valid
    end

    it 'is valid with medium priority' do
      task = build(:task, priority: :medium)
      expect(task).to be_valid
    end

    it 'is valid with high priority' do
      task = build(:task, priority: :high)
      expect(task).to be_valid
    end
  end

  describe 'enum' do
    it 'defines priority enum with low, medium, high' do
      expect(described_class.priorities).to eq({ 'low' => 0, 'medium' => 1, 'high' => 2 })
    end

    it { is_expected.to respond_to(:low?) }
    it { is_expected.to respond_to(:medium?) }
    it { is_expected.to respond_to(:high?) }
  end

  describe 'defaults' do
    it 'defaults completed to false' do
      task = described_class.new
      expect(task.completed).to eq(false)
    end

    it 'defaults priority to low (0)' do
      task = described_class.new
      expect(task.priority).to eq('low')
    end
  end

  describe 'optional fields' do
    it 'is valid without a description' do
      task = build(:task, description: nil)
      expect(task).to be_valid
    end

    it 'is valid without a due_date' do
      task = build(:task, due_date: nil)
      expect(task).to be_valid
    end

    it 'is valid without completed_at' do
      task = build(:task, completed_at: nil)
      expect(task).to be_valid
    end
  end

  describe 'broadcasting' do
    before do
      ActionCable.server.pubsub.clear
    end

    let(:task_list) { create(:task_list) }

    it 'broadcasts after create' do
      task = build(:task, task_list: task_list)
      stream = task_list.to_gid_param

      expect {
        task.save!
      }.to change { ActionCable.server.pubsub.broadcasts(stream).size }.by(2)
    end

    it 'broadcasts after update' do
      task = create(:task, task_list: task_list)
      stream = task_list.to_gid_param
      ActionCable.server.pubsub.clear

      expect {
        task.update!(title: "Updated title")
      }.to change { ActionCable.server.pubsub.broadcasts(stream).size }.by(2)
    end

    it 'broadcasts after destroy' do
      task = create(:task, task_list: task_list)
      stream = task_list.to_gid_param
      ActionCable.server.pubsub.clear

      expect {
        task.destroy!
      }.to change { ActionCable.server.pubsub.broadcasts(stream).size }.by(2)
    end

    it 'broadcasts completion count update when toggled' do
      task = create(:task, task_list: task_list, completed: false)
      stream = task_list.to_gid_param
      ActionCable.server.pubsub.clear

      # Toggling broadcasts both the task replace and the completion count update
      expect {
        task.update!(completed: true, completed_at: Time.current)
      }.to change { ActionCable.server.pubsub.broadcasts(stream).size }.by(2)
    end
  end

  describe 'factory traits' do
    it 'creates a completed task' do
      task = build(:task, :completed)
      expect(task.completed).to be true
      expect(task.completed_at).not_to be_nil
    end

    it 'creates a task with medium priority' do
      task = build(:task, :medium_priority)
      expect(task).to be_medium
    end

    it 'creates a task with high priority' do
      task = build(:task, :high_priority)
      expect(task).to be_high
    end
  end
end
