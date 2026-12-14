class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|  # 主キーはid
      t.string :name, null: false     # 氏名
      t.integer :age, null: false     # 年齢
      t.string :gender, null: false   # 性別（男性, 女性, その他）
      t.string :address, null: false  # 住所
      t.string :phone, null: false    # 電話番号
      t.string :email, null: false    # メールアドレス
      t.string :password, null: false # パスワード

      t.timestamps
    end

    add_index :users, :email, unique: true
  end
end
