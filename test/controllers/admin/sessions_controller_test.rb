require "test_helper"

class Admin::SessionsControllerTest < ActionDispatch::IntegrationTest
  test "login page links to admin registration" do
    get new_admin_user_session_url

    assert_response :success
    assert_select "a[href='#{new_admin_user_registration_path}']", "Cadastre-se"
  end

  test "signing in redirects to the admin product list" do
    admin = AdminUser.create!(
      username: "admin-login-test",
      email: "admin-login-test@example.com",
      password: "valid-password-123"
    )

    post admin_user_session_url, params: {
      admin_user: { email: admin.email, password: "valid-password-123" }
    }

    assert_redirected_to admin_produtos_url
  end
end
