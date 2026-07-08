class DropCommentsTable < ActiveRecord::Migration[7.2]
  def change
    drop_table :comments if table_exists?(:comments)
  end
end
