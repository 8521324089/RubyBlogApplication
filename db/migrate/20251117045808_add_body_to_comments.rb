class AddBodyToComments < ActiveRecord::Migration[8.1]
  def change
    unless column_exists?(:comments, :body)
      add_column :comments, :body, :text
    end
  end
end
