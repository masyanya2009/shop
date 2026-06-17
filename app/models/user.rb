class User < ApplicationRecord
  # Вказуємо Devise один раз з усіма модулями
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable,
         :omniauthable, omniauth_providers: [:google_oauth2]

  has_many :reviews, dependent: :destroy
  has_many :orders, dependent: :destroy

  # Метод для перевірки адміна
  def admin?
    self.admin
  end

  # Метод класу має бути на рівні класу, а не всередині іншого методу
  def self.from_omniauth(access_token)
    data = access_token.info
    user = User.where(email: data['email']).first

    unless user
      user = User.create(
        email: data['email'],
        password: Devise.friendly_token[0, 20]
      )
    end
    user
  end
end