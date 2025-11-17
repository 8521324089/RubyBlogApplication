class AddDeviseToUsers < ActiveRecord::Migration[8.1]
  def change
    change_table :users do |t|
      ## Database authenticatable
      # You already have :email, so we don't add it again
      # t.string :email, null: false, default: ""

      # Devise needs this:
      t.string :encrypted_password, null: false, default: ""

      ## Recoverable
      t.string   :reset_password_token
      t.datetime :reset_password_sent_at

      ## Rememberable
      t.datetime :remember_created_at

      # If you later want trackable, confirmable, etc, you can add here
    end

    # Indexes
    add_index :users, :email, unique: true unless index_exists?(:users, :email)
    add_index :users, :reset_password_token, unique: true
  end
end
