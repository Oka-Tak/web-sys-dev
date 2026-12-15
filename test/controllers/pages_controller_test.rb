# test/controllers/pages_controller_test.rb
require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  setup do
    User.delete_all

    @user1 = User.create!(
      email: "user1@example.com",
      name: "testname1",
      address: "静岡県浜松市中央区0-1",
      phone: "090-0000-0001",
      password: "pass1",
      age: 28,
      gender: "女性"
    )
    @user2 = User.create!(
      email: "user2@example.com",
      name: "testname2",
      address: "静岡県浜松市中央区0-2",
      phone: "090-0000-0002",
      password: "pass2",
      age: 19,
      gender: "男性"
    )
    @user3 = User.create!(
      email: "user3@example.com",
      name: "testname3",
      address: "静岡県浜松市中央区0-3",
      phone: "090-0000-0003",
      password: "pass3",
      age: 37,
      gender: "その他"
    )
    @user4 = User.create!(
      email: "user4@example.com",
      name: "testname4",
      address: "静岡県浜松市中央区0-4",
      phone: "090-0000-0004",
      password: "pass4",
      age: 22,
      gender: "女性"
    )
  end

  # --- 管理者ログイン ---
  test "管理者: emailとpasswordがともにadminなら管理者マイページへ遷移する" do
    post "/pages/login-admincheck", params: { email: "admin", password: "admin" }
    assert_response :see_other
    assert_redirected_to "/pages/admin-mypage"
    assert_nil flash[:alert]
  end

  test "管理者不正: emailがadminでpasswordが異なる場合はログイン画面へ戻す" do
    post "/pages/login-admincheck", params: { email: "admin", password: "wrong" }
    assert_response :see_other
    assert_redirected_to "/pages/login"
    assert_predicate flash[:alert], :present?
  end

  test "管理者不正: emailがadminでpasswordが空欄の場合はログイン画面へ戻す" do
    post "/pages/login-admincheck", params: { email: "admin", password: "" }
    assert_response :see_other
    assert_redirected_to "/pages/login"
    assert_predicate flash[:alert], :present?
  end

  # --- 一般ユーザログイン ---
  test "一般ユーザ: DB登録済みのメールとパスワードが一致すればマイページへ遷移しセッションを保存する" do
    post "/pages/login-admincheck", params: { email: "user1@example.com", password: "pass1" }
    assert_response :see_other
    assert_redirected_to "/pages/mypage"
    assert_nil flash[:alert]
    assert_equal @user1.id, session[:user_id]
  end

  test "一般ユーザ: メールとパスワードが不一致ならログイン画面に戻す" do
    post "/pages/login-admincheck", params: { email: "user1@example.com", password: "pass2" }
    assert_response :see_other
    assert_redirected_to "/pages/login"
    assert_predicate flash[:alert], :present?
    assert_nil session[:user_id]
  end

  test "一般ユーザ: パスワード空欄の場合はログイン画面に戻す" do
    post "/pages/login-admincheck", params: { email: "user1@example.com", password: "" }
    assert_response :see_other
    assert_redirected_to "/pages/login"
    assert_predicate flash[:alert], :present?
    assert_nil session[:user_id]
  end

  test "一般ユーザ: 未登録のメールアドレスならログイン画面に戻す" do
    post "/pages/login-admincheck", params: { email: "notfound@example.com", password: "pass1" }
    assert_response :see_other
    assert_redirected_to "/pages/login"
    assert_predicate flash[:alert], :present?
    assert_nil session[:user_id]
  end

  test "一般ユーザ: メール・パスワード前後に空白があっても正規化されマイページへ遷移する" do
    post "/pages/login-admincheck", params: { email: "  user1@example.com  ", password: "  pass1  " }
    assert_response :see_other
    assert_redirected_to "/pages/mypage"
    assert_nil flash[:alert]
    assert_equal @user1.id, session[:user_id]
  end

  # --- 不正入力 ---
  test "不正入力: passwordがadminでもメール入力が不正ならログイン画面へ戻す" do
    post "/pages/login-admincheck", params: { email: "invalid-text", password: "admin" }
    assert_response :see_other
    assert_redirected_to "/pages/login"
    assert_predicate flash[:alert], :present?
    assert_nil session[:user_id]
  end

  test "不正入力: emailとpasswordがともに空欄ならログイン画面へ戻す" do
    post "/pages/login-admincheck", params: { email: "", password: "" }
    assert_response :see_other
    assert_redirected_to "/pages/login"
    assert_predicate flash[:alert], :present?
    assert_nil session[:user_id]
  end

  # --- 登録者統計 ---
  test "登録者統計: 登録データから年代・性別ごとの構成比が表示される" do
    # setupの4件内訳: ~10代男性(25.0%), 20代女性(50.0%), 30代その他(25.0%)
    get "/pages/user-statistics"
    assert_response :success
    assert_select "h1", "登録者統計"
    # ※小数点以下を丸めて整数表示にしている場合は "50%" / "25%" に調整してください
    assert_select "td", text: "50.0%", count: 1
    assert_select "td", text: "25.0%", count: 2
  end

  test "登録者統計: 登録者が0件でもエラーにならず表示される" do
    User.delete_all
    get "/pages/user-statistics"
    assert_response :success
    assert_select "h1", "登録者統計"
    assert_includes response.body, "0%"
  end
end
