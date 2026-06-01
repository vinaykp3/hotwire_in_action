require 'rails_helper'

RSpec.describe "Tasks", type: :request do
  let(:user) { create(:user) }
  let(:task_list) { create(:task_list, user: user) }

  before do
    post login_path, params: { email: user.email, password: "password123" }
  end

  describe "GET /task_lists/:task_list_id/tasks" do
    it "responds with turbo stream containing tasks" do
      create(:task, task_list: task_list, title: "My Task")

      get task_list_tasks_path(task_list), as: :turbo_stream
      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      expect(response.body).to include("My Task")
    end

    it "returns 404 for another user's task list" do
      other_list = create(:task_list)

      get task_list_tasks_path(other_list), as: :turbo_stream
      expect(response).to have_http_status(:not_found)
    end

    context "filtering" do
      let!(:active_task) { create(:task, task_list: task_list, title: "Active Task", completed: false) }
      let!(:completed_task) { create(:task, task_list: task_list, title: "Completed Task", completed: true, completed_at: Time.current) }

      it "returns all tasks with filter=all" do
        get task_list_tasks_path(task_list, filter: "all")
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Active Task")
        expect(response.body).to include("Completed Task")
      end

      it "returns only active tasks with filter=active" do
        get task_list_tasks_path(task_list, filter: "active")
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Active Task")
        expect(response.body).not_to include("Completed Task")
      end

      it "returns only completed tasks with filter=completed" do
        get task_list_tasks_path(task_list, filter: "completed")
        expect(response).to have_http_status(:ok)
        expect(response.body).not_to include("Active Task")
        expect(response.body).to include("Completed Task")
      end

      it "returns all tasks when no filter param is provided" do
        get task_list_tasks_path(task_list)
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Active Task")
        expect(response.body).to include("Completed Task")
      end
    end

    context "sorting" do
      let!(:task_low) { create(:task, task_list: task_list, title: "Low Priority", priority: "low", created_at: 3.days.ago) }
      let!(:task_high) { create(:task, task_list: task_list, title: "High Priority", priority: "high", created_at: 1.day.ago) }
      let!(:task_medium) { create(:task, task_list: task_list, title: "Medium Priority", priority: "medium", created_at: 2.days.ago) }

      it "sorts by priority descending with sort=priority" do
        get task_list_tasks_path(task_list, sort: "priority")
        expect(response).to have_http_status(:ok)
        expect(response.body.index("High Priority")).to be < response.body.index("Medium Priority")
        expect(response.body.index("Medium Priority")).to be < response.body.index("Low Priority")
      end

      it "sorts by created_at descending by default" do
        get task_list_tasks_path(task_list, sort: "created_at")
        expect(response).to have_http_status(:ok)
        expect(response.body.index("High Priority")).to be < response.body.index("Medium Priority")
        expect(response.body.index("Medium Priority")).to be < response.body.index("Low Priority")
      end

      it "sorts by due_date ascending with nulls last with sort=due_date" do
        task_low.update!(due_date: Date.today + 10.days)
        task_high.update!(due_date: Date.today + 1.day)
        # task_medium has no due_date (null) - should appear last

        get task_list_tasks_path(task_list, sort: "due_date")
        expect(response).to have_http_status(:ok)
        expect(response.body.index("High Priority")).to be < response.body.index("Low Priority")
        expect(response.body.index("Low Priority")).to be < response.body.index("Medium Priority")
      end
    end

    context "filtering and sorting combined" do
      let!(:active_high) { create(:task, task_list: task_list, title: "Active High", priority: "high", completed: false) }
      let!(:active_low) { create(:task, task_list: task_list, title: "Active Low", priority: "low", completed: false) }
      let!(:completed_task) { create(:task, task_list: task_list, title: "Done Task", priority: "high", completed: true, completed_at: Time.current) }

      it "filters active tasks and sorts by priority" do
        get task_list_tasks_path(task_list, filter: "active", sort: "priority")
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Active High")
        expect(response.body).to include("Active Low")
        expect(response.body).not_to include("Done Task")
        expect(response.body.index("Active High")).to be < response.body.index("Active Low")
      end
    end

    context "responds within turbo frame" do
      it "renders tasks_container turbo frame for html requests" do
        create(:task, task_list: task_list, title: "Framed Task")

        get task_list_tasks_path(task_list, filter: "all")
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("tasks_container")
        expect(response.body).to include("Framed Task")
      end
    end
  end

  describe "POST /task_lists/:task_list_id/tasks" do
    context "with valid params" do
      it "creates a task and responds with turbo stream" do
        expect {
          post task_list_tasks_path(task_list), params: { task: { title: "New Task", priority: "medium" } }, as: :turbo_stream
        }.to change(Task, :count).by(1)

        expect(response).to have_http_status(:ok)
        expect(response.media_type).to eq("text/vnd.turbo-stream.html")
        expect(response.body).to include("New Task")
      end

      it "creates a task belonging to the correct task list" do
        post task_list_tasks_path(task_list), params: { task: { title: "New Task" } }, as: :turbo_stream

        task = Task.last
        expect(task.task_list).to eq(task_list)
        expect(task.title).to eq("New Task")
      end

      it "appends the task to the tasks container" do
        post task_list_tasks_path(task_list), params: { task: { title: "New Task" } }, as: :turbo_stream

        expect(response.body).to include("tasks_container")
      end

      it "resets the new task form" do
        post task_list_tasks_path(task_list), params: { task: { title: "New Task" } }, as: :turbo_stream

        expect(response.body).to include("new_task_form")
      end
    end

    context "with invalid params" do
      it "does not create a task with blank title" do
        expect {
          post task_list_tasks_path(task_list), params: { task: { title: "" } }, as: :turbo_stream
        }.not_to change(Task, :count)

        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "re-renders the form with errors" do
        post task_list_tasks_path(task_list), params: { task: { title: "" } }, as: :turbo_stream

        expect(response.media_type).to eq("text/vnd.turbo-stream.html")
        expect(response.body).to include("can&#39;t be blank")
      end
    end

    it "returns 404 for another user's task list" do
      other_list = create(:task_list)

      post task_list_tasks_path(other_list), params: { task: { title: "Hacked" } }, as: :turbo_stream
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "GET /task_lists/:task_list_id/tasks/:id/edit" do
    it "responds with turbo stream containing edit form" do
      task = create(:task, task_list: task_list, title: "Edit Me")

      get edit_task_list_task_path(task_list, task), as: :turbo_stream
      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      expect(response.body).to include("Edit Me")
    end

    it "returns 404 for another user's task" do
      other_list = create(:task_list)
      task = create(:task, task_list: other_list)

      get edit_task_list_task_path(other_list, task), as: :turbo_stream
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "PATCH /task_lists/:task_list_id/tasks/:id" do
    context "with valid params" do
      it "updates the task and responds with turbo stream" do
        task = create(:task, task_list: task_list, title: "Old Title")

        patch task_list_task_path(task_list, task), params: { task: { title: "New Title" } }, as: :turbo_stream
        expect(response).to have_http_status(:ok)
        expect(response.media_type).to eq("text/vnd.turbo-stream.html")
        expect(response.body).to include("New Title")
        expect(task.reload.title).to eq("New Title")
      end

      it "updates priority" do
        task = create(:task, task_list: task_list, priority: "low")

        patch task_list_task_path(task_list, task), params: { task: { priority: "high" } }, as: :turbo_stream
        expect(task.reload.priority).to eq("high")
      end
    end

    context "with invalid params" do
      it "does not update with blank title" do
        task = create(:task, task_list: task_list, title: "Original")

        patch task_list_task_path(task_list, task), params: { task: { title: "" } }, as: :turbo_stream
        expect(response).to have_http_status(:unprocessable_entity)
        expect(task.reload.title).to eq("Original")
      end

      it "re-renders the form with errors" do
        task = create(:task, task_list: task_list, title: "Original")

        patch task_list_task_path(task_list, task), params: { task: { title: "" } }, as: :turbo_stream
        expect(response.media_type).to eq("text/vnd.turbo-stream.html")
        expect(response.body).to include("can&#39;t be blank")
      end
    end

    it "returns 404 for another user's task" do
      other_list = create(:task_list)
      task = create(:task, task_list: other_list)

      patch task_list_task_path(other_list, task), params: { task: { title: "Hacked" } }, as: :turbo_stream
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "DELETE /task_lists/:task_list_id/tasks/:id" do
    it "destroys the task and responds with turbo stream" do
      task = create(:task, task_list: task_list)

      expect {
        delete task_list_task_path(task_list, task), as: :turbo_stream
      }.to change(Task, :count).by(-1)

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("text/vnd.turbo-stream.html")
    end

    it "returns 404 for another user's task" do
      other_list = create(:task_list)
      task = create(:task, task_list: other_list)

      delete task_list_task_path(other_list, task), as: :turbo_stream
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "PATCH /task_lists/:task_list_id/tasks/:id/toggle" do
    it "toggles an incomplete task to complete" do
      task = create(:task, task_list: task_list, completed: false)

      patch toggle_task_list_task_path(task_list, task), as: :turbo_stream
      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("text/vnd.turbo-stream.html")

      task.reload
      expect(task.completed).to be true
      expect(task.completed_at).to be_present
    end

    it "toggles a complete task to incomplete" do
      task = create(:task, task_list: task_list, completed: true, completed_at: Time.current)

      patch toggle_task_list_task_path(task_list, task), as: :turbo_stream
      expect(response).to have_http_status(:ok)

      task.reload
      expect(task.completed).to be false
      expect(task.completed_at).to be_nil
    end

    it "responds with turbo stream replace" do
      task = create(:task, task_list: task_list, completed: false)

      patch toggle_task_list_task_path(task_list, task), as: :turbo_stream
      expect(response.body).to include("replace")
    end

    it "returns 404 for another user's task" do
      other_list = create(:task_list)
      task = create(:task, task_list: other_list)

      patch toggle_task_list_task_path(other_list, task), as: :turbo_stream
      expect(response).to have_http_status(:not_found)
    end
  end
end
