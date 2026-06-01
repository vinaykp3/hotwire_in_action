require 'rails_helper'

RSpec.describe "Authentication", type: :request do
  describe "protected routes" do
    context "when user is not authenticated" do
      it "redirects GET /task_lists to login" do
        get task_lists_path
        expect(response).to redirect_to(login_path)
      end
    end

    context "when user is authenticated" do
      let(:user) { create(:user) }

      before do
        post login_path, params: { email: user.email, password: "password123" }
      end

      it "allows access to GET /task_lists" do
        get task_lists_path
        expect(response).to have_http_status(:ok)
      end
    end
  end

  describe "public routes" do
    it "allows access to GET /signup without authentication" do
      get signup_path
      expect(response).to have_http_status(:ok)
    end

    it "allows access to GET /login without authentication" do
      get login_path
      expect(response).to have_http_status(:ok)
    end
  end
end
