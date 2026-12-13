class PagesController < ApplicationController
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
end
