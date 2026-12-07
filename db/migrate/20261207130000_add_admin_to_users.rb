# Marks which users can open the RailsAdmin dashboard. Before this, any
# signed-in user could.
class AddAdminToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :admin, :boolean, default: false, null: false
  end
end
