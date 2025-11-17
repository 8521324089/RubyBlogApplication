# db/migrate/20251115130000_add_body_to_posts.rb
class AddBodyToPosts < ActiveRecord::Migration[7.1]
  def change
    add_column :posts, :body, :text
  end
end
