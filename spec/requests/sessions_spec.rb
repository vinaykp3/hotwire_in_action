require 'rails_helper'

RSpec.describe "Sessions", type: :request do
  describe "GET /login" do
    it "renders the login form" do
      get login_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Log In")
    end
  end

  describe "POST /login" do
    let!(:user) { create(:user, email: "test@example.com", password: "password123") }

    context "with valid credentials" do
      it "authenticates the user and sets session" do
        post login_path, params: { email: "test@example.com", password: "password123" }
        expect(session[:user_id]).to eq(user.id)
      end

      it "redirects to task_lists_path" do
        post login_path, params: { email: "test@example.com", password: "password123" }
        expect(response).to redirect_to(task_lists_path)
      end

      it "authenticates with case-insensitive email" do
        post login_path, params: { email: "TEST@EXAMPLE.COM", password: "password123" }
        expect(session[:user_id]).to eq(user.id)
      end
    end

    context "with invalid credentials" do
      it "re-renders the form with unprocessable_entity status when email is wrong" do
        post login_path, params: { email: "wrong@example.com", password: "password123" }
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("Invalid email or password")
      end

      it "re-renders the form with unprocessable_entity status when password is wrong" do
        post login_path, params: { email: "test@example.com", password: "wrongpassword" }
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("Invalid email or password")
      end

      it "shows the same error message regardless of which field is wrong" do
        post login_path, params: { email: "wrong@example.com", password: "password123" }
        wrong_email_body = response.body

        post login_path, params: { email: "test@example.com", password: "wrongpassword" }
        wrong_password_body = response.body

        # Both should contain the same generic error message
        expect(wrong_email_body).to include("Invalid email or password")
        expect(wrong_password_body).to include("Invalid email or password")
      end

      it "does not set session" do
        post login_path, params: { email: "wrong@example.com", password: "wrongpassword" }
        expect(session[:user_id]).to be_nil
      end
    end
  end

  describe "DELETE /logout" do
    let!(:user) { create(:user, email: "test@example.com", password: "password123") }

    before do
      post login_path, params: { email: "test@example.com", password: "password123" }
    end

    it "clears the session" do
      delete logout_path
      expect(session[:user_id]).to be_nil
    end

    it "redirects to login_path" do
      delete logout_path
      expect(response).to redirect_to(login_path)
    end
  end
end
