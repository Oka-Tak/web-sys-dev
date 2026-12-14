class PagesController < ApplicationController
  ADMIN_EMAIL_REGEX = /\A[\w+\-.]+@admin\.example\.com\z/i
  def index
  end
  def admin_detail
  end
  def admin_mypage
  end
  def cart
  end
  def detail
  end
  def edit_info
  end
  def history
  end
  def login
  end
  def mypage
  end
  def pickup_store
  end
  def results
  end
  def review
  end
  def search
  end
  def cart_submit
    redirect_to "/pages/cart", status: :see_other
  end
  def mypage_submit
    redirect_to "/pages/mypage", status: :see_other
  end
  def history_submit
    redirect_to "/pages/history", status: :see_other
  end
  def detail_submit
    redirect_to "/pages/detail", status: :see_other
  end
  def login_admincheck
    email = params[:email].to_s.strip
    password = params[:password].to_s.strip
    if email.match?("admin") && password.match?("admin")  # 管理者アドレスの場合
        redirect_to "/pages/admin-mypage", status: :see_other
        return
    end

    user = User.find_by(email: email)

    if user.present? && user.password == password  # 一般ユーザの場合
      session[:user_id] = user.id
      redirect_to "/pages/mypage", status: :see_other
    else
      redirect_to "/pages/login", alert: "メールアドレスかパスワードが不正です", status: :see_other
    end
  end
  def user_statistics
    total_count = User.count
    # ラベルと範囲の定義
    age_groups = [
      { label: "~10代", range: 0..19 },
      { label: "20代",  range: 20..29 },
      { label: "30代",  range: 30..39 },
      { label: "40代",  range: 40..49 },
      { label: "50代",  range: 50..59 },
      { label: "60代",  range: 60..69 },
      { label: "70代~", range: 70..120 }
    ]

    @stats = age_groups.map do |group|
      if total_count > 0
        # 割合を算出
        male_cnt   = User.where(age: group[:range], gender: "男性").count
        female_cnt = User.where(age: group[:range], gender: "女性").count
        other_cnt  = User.where(age: group[:range], gender: "その他").count

        {
          label:  group[:label],
          male:   (male_cnt.to_f / total_count * 100).round(1),
          female: (female_cnt.to_f / total_count * 100).round(1),
          other:  (other_cnt.to_f / total_count * 100).round(1)
        }
      else
        { label: group[:label], male: 0.0, female: 0.0, other: 0.0 }
      end
    end
  end
end
