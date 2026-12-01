require "test_helper"

class Admin::RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "registration page uses the login card and asks for username" do
    get new_admin_user_registration_url

    assert_response :success
    assert_select ".login-container h2", "Criar conta administrativa"
    assert_select 'input[name="admin_user[username]"]'
  end

  test "registration creates an admin account" do
    assert_difference("AdminUser.count") do
      post admin_user_registration_url, params: {
        admin_user: {
          username: "admin-signup-test",
          email: "admin-signup-test@example.com",
          password: "valid-password-123",
          password_confirmation: "valid-password-123"
        }
      }
    end
  end
end
