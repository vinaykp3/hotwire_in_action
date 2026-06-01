require 'rails_helper'

RSpec.describe "Registrations", type: :request do
  describe "GET /signup" do
    it "renders the signup form" do
      get signup_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Sign Up")
    end
  end

  describe "POST /signup" do
    context "with valid parameters" do
      let(:valid_params) do
        {
          user: {
            email: "newuser@example.com",
            password: "password123",
            password_confirmation: "password123"
          }
        }
      end

      it "creates a new user" do
        expect {
          post signup_path, params: valid_params
        }.to change(User, :count).by(1)
      end

      it "establishes a session" do
        post signup_path, params: valid_params
        expect(session[:user_id]).to eq(User.last.id)
      end

      it "redirects to task_lists_path" do
        post signup_path, params: valid_params
        expect(response).to redirect_to(task_lists_path)
      end
    end

    context "with invalid parameters" do
      context "when email is blank" do
        it "re-renders the form with errors" do
          post signup_path, params: { user: { email: "", password: "password123", password_confirmation: "password123" } }
          expect(response).to have_http_status(:unprocessable_entity)
          expect(response.body).to include("Email")
        end
      end

      context "when email is already taken" do
        before { create(:user, email: "taken@example.com") }

        it "re-renders the form with uniqueness error" do
          post signup_path, params: { user: { email: "taken@example.com", password: "password123", password_confirmation: "password123" } }
          expect(response).to have_http_status(:unprocessable_entity)
          expect(response.body).to include("already been taken")
        end
      end

      context "when password is too short" do
        it "re-renders the form with password length error" do
          post signup_path, params: { user: { email: "short@example.com", password: "short", password_confirmation: "short" } }
          expect(response).to have_http_status(:unprocessable_entity)
          expect(response.body).to include("too short")
        end
      end

      context "when password confirmation does not match" do
        it "re-renders the form with confirmation error" do
          post signup_path, params: { user: { email: "mismatch@example.com", password: "password123", password_confirmation: "different123" } }
          expect(response).to have_http_status(:unprocessable_entity)
        end
      end

      it "does not create a user" do
        expect {
          post signup_path, params: { user: { email: "", password: "short", password_confirmation: "short" } }
        }.not_to change(User, :count)
      end
    end
  end
end
