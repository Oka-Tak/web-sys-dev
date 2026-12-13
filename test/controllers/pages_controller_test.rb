# test/controllers/pages_controller_test.rb
require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "管理者: emailとpasswordがともにadminなら管理者マイページへ遷移する" do
    post "/pages/login-admincheck", params: { email: "admin", password: "admin" }
    assert_redirected_to "/pages/admin-mypage"
    assert_nil flash[:alert]
  end

  test "管理者不正: emailがadminでpasswordが異なる場合はログイン画面へ戻す" do
    post "/pages/login-admincheck", params: { email: "admin", password: "wrong" }
    assert_redirected_to "/pages/login"
    assert_predicate flash[:alert], :present?
  end

  test "管理者不正: emailがadminでpasswordが空欄の場合はログイン画面へ戻す" do
    post "/pages/login-admincheck", params: { email: "admin", password: "" }
    assert_redirected_to "/pages/login"
    assert_predicate flash[:alert], :present?
  end

  test "一般ユーザ: メール形式一致かつパスワード入力ありでマイページへ遷移する" do
    post "/pages/login-admincheck", params: { email: "user@example.com", password: "pass123" }
    assert_redirected_to "/pages/mypage"
    assert_nil flash[:alert]
  end

  test "一般ユーザ: メール形式一致ならパスワード空欄でもマイページへ遷移する" do
    post "/pages/login-admincheck", params: { email: "user@example.com", password: "" }
    assert_redirected_to "/pages/mypage"
    assert_nil flash[:alert]
  end

  test "一般ユーザ: メール前後に空白があっても正規化されマイページへ遷移する" do
    post "/pages/login-admincheck", params: { email: "  user@example.com  ", password: "" }
    assert_redirected_to "/pages/mypage"
    assert_nil flash[:alert]
  end

  test "不正入力: メール形式不正かつpasswordがadminでもログイン画面へ戻す" do
    post "/pages/login-admincheck", params: { email: "invalid-text", password: "admin" }
    assert_redirected_to "/pages/login"
    assert_predicate flash[:alert], :present?
  end

  test "不正入力: emailとpasswordがともに空欄ならログイン画面へ戻す" do
    post "/pages/login-admincheck", params: { email: "", password: "" }
    assert_redirected_to "/pages/login"
    assert_predicate flash[:alert], :present?
  end
end
