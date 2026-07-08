class AddEditedToMicroposts < ActiveRecord::Migration[7.2]
  def change
    add_column :microposts, :edited, :boolean, default: false
  end
end
