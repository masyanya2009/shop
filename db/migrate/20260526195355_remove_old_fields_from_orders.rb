class RemoveOldFieldsFromOrders < ActiveRecord::Migration[7.1]
  def change
    remove_column :orders, :street, :string
    remove_column :orders, :city, :string
    remove_column :orders, :zip_code, :string
  end
end
