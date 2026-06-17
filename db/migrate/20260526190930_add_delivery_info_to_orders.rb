class AddDeliveryInfoToOrders < ActiveRecord::Migration[7.1]
  def change
    add_column :orders, :full_name, :string
    # ВИДАЛИ АБО ЗАКОМЕНТУЙ НАСТУПНИЙ РЯДОК:
    # add_column :orders, :phone, :string
    add_column :orders, :city_ref, :string
    add_column :orders, :warehouse_ref, :string
  end
end