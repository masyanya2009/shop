class Order < ApplicationRecord
  belongs_to :user

  # ВИДАЛИ або ЗАКОМЕНТУЙ старі валідації, якщо вони є:
  # validates :street, :city, :zip_code, presence: true

  # ДОДАЙ наші нові валідації для Нової Пошти:
  validates :full_name, :phone, :city_ref, :warehouse_ref, presence: true

  validates :total_price, numericality: true
end