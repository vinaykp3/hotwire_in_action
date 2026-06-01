require 'rails_helper'

RSpec.describe "TaskLists", type: :request do
  let(:user) { create(:user) }

  before do
    post login_path, params: { email: user.email, password: "password123" }
  end

  describe "GET /task_lists" do
    it "renders the index page" do
      create(:task_list, user: user, name: "My List")

      get task_lists_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("My List")
    end

    it "only shows task lists belonging to the current user" do
      create(:task_list, user: user, name: "My List")
      create(:task_list, name: "Other List")

      get task_lists_path
      expect(response.body).to include("My List")
      expect(response.body).not_to include("Other List")
    end
  end

  describe "GET /task_lists/:id" do
    it "renders the show page for own task list" do
      task_list = create(:task_list, user: user, name: "My List")

      get task_list_path(task_list)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("My List")
    end

    it "returns 404 for another user's task list" do
      other_list = create(:task_list, name: "Other List")

      get task_list_path(other_list)
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /task_lists" do
    context "with valid params" do
      it "creates a task list and responds with turbo stream" do
        expect {
          post task_lists_path, params: { task_list: { name: "New List" } }, as: :turbo_stream
        }.to change(TaskList, :count).by(1)

        expect(response).to have_http_status(:ok)
        expect(response.media_type).to eq("text/vnd.turbo-stream.html")
        expect(response.body).to include("New List")
      end

      it "creates a task list belonging to the current user" do
        post task_lists_path, params: { task_list: { name: "New List" } }, as: :turbo_stream

        task_list = TaskList.last
        expect(task_list.user).to eq(user)
        expect(task_list.name).to eq("New List")
      end

      it "responds with HTML redirect when not turbo stream" do
        post task_lists_path, params: { task_list: { name: "New List" } }
        expect(response).to redirect_to(task_lists_path)
      end
    end

    context "with invalid params" do
      it "does not create a task list with blank name" do
        expect {
          post task_lists_path, params: { task_list: { name: "" } }, as: :turbo_stream
        }.not_to change(TaskList, :count)

        expect(response).to have_http_status(:unprocessable_content)
      end

      it "re-renders the form with errors" do
        post task_lists_path, params: { task_list: { name: "" } }, as: :turbo_stream

        expect(response.media_type).to eq("text/vnd.turbo-stream.html")
        expect(response.body).to include("can&#39;t be blank")
      end
    end
  end

  describe "GET /task_lists/:id/edit" do
    it "responds with turbo stream containing edit form" do
      task_list = create(:task_list, user: user, name: "My List")

      get edit_task_list_path(task_list), as: :turbo_stream
      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      expect(response.body).to include("My List")
    end

    it "returns 404 for another user's task list" do
      other_list = create(:task_list, name: "Other List")

      get edit_task_list_path(other_list), as: :turbo_stream
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "PATCH /task_lists/:id" do
    context "with valid params" do
      it "updates the task list and responds with turbo stream" do
        task_list = create(:task_list, user: user, name: "Old Name")

        patch task_list_path(task_list), params: { task_list: { name: "New Name" } }, as: :turbo_stream
        expect(response).to have_http_status(:ok)
        expect(response.media_type).to eq("text/vnd.turbo-stream.html")
        expect(response.body).to include("New Name")
        expect(task_list.reload.name).to eq("New Name")
      end
    end

    context "with invalid params" do
      it "does not update with blank name" do
        task_list = create(:task_list, user: user, name: "Original")

        patch task_list_path(task_list), params: { task_list: { name: "" } }, as: :turbo_stream
        expect(response).to have_http_status(:unprocessable_content)
        expect(task_list.reload.name).to eq("Original")
      end

      it "re-renders the form with errors" do
        task_list = create(:task_list, user: user, name: "Original")

        patch task_list_path(task_list), params: { task_list: { name: "" } }, as: :turbo_stream
        expect(response.media_type).to eq("text/vnd.turbo-stream.html")
        expect(response.body).to include("can&#39;t be blank")
      end
    end

    it "returns 404 for another user's task list" do
      other_list = create(:task_list, name: "Other List")

      patch task_list_path(other_list), params: { task_list: { name: "Hacked" } }, as: :turbo_stream
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "DELETE /task_lists/:id" do
    it "destroys the task list and responds with turbo stream" do
      task_list = create(:task_list, user: user, name: "To Delete")

      expect {
        delete task_list_path(task_list), as: :turbo_stream
      }.to change(TaskList, :count).by(-1)

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("text/vnd.turbo-stream.html")
    end

    it "returns 404 for another user's task list" do
      other_list = create(:task_list, name: "Other List")

      delete task_list_path(other_list), as: :turbo_stream
      expect(response).to have_http_status(:not_found)
    end
  end
end
