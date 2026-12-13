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
    if email.match?("admin")
      if password.match?("admin")  # 管理者アドレスの場合
        redirect_to "/pages/admin-mypage", status: :see_other
      else
        redirect_to "/pages/login", alert: "パスワードが一致しません", status: :see_other
      end
    elsif email.match?(URI::MailTo::EMAIL_REGEXP)  # 一般ユーザの場合
      redirect_to "/pages/mypage", status: :see_other
    else
      redirect_to "/pages/login", alert: "メールアドレスの形式が不正です", status: :see_other
    end
  end
end
