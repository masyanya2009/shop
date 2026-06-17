class OrdersController < ApplicationController
  before_action :authenticate_user! # Переконайся, що користувач авторизований

  # GET /orders/new
  def new
    @order = Order.new
    # Отримуємо список міст для випадаючого списку
    service = NovaPoshtaService.new
    cities_response = service.request_api('Address', 'getCities', {})
    @cities = cities_response['data'] || []
  end

  # POST /orders
  def create
    @order = current_user.orders.build(order_params)

    # Рахуємо загальну суму кошика перед збереженням
    total = 0
    if session[:cart].present?
      session[:cart].each do |product_id, quantity|
        product = Product.find_by(id: product_id)
        total += (product.price * quantity) if product
      end
    end
    @order.total_price = total

    if @order.save
      # Очищаємо кошик після успішного замовлення
      session[:cart] = {}

      # ПЕРЕНАПРАВЛЯЄМО НА ОПЛАТУ замість сторінки успішного замовлення
      redirect_to payment_order_path(@order), notice: 'Замовлення створено. Перехід до оплати...', status: :see_other
    else
      service = NovaPoshtaService.new
      response = service.request_api('Address', 'getCities')
      @cities = response['data'] || []

      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /orders/:id
  # Викликається з адмінки при зміні статусу замовлення
  def update
    @order = Order.find(params[:id])

    if current_user.admin? && @order.update(order_params)
      redirect_back fallback_location: profile_path(tab: 'admin'), notice: 'Статус замовлення успішно оновлено!'
    else
      redirect_back fallback_location: profile_path(tab: 'admin'), alert: 'Помилка: не вдалося оновити статус.'
    end
  end

  # GET /orders/get_warehouses?city_ref=...
  # Цей метод викликається через AJAX/fetch з фронтенду
  def get_warehouses
    city_ref = params[:city_ref]

    if city_ref.blank? || city_ref == 'undefined'
      render json: []
      return
    end

    service = NovaPoshtaService.new

    response = service.request_api('Address', 'getWarehouses', {
      CityRef: city_ref,
      Limit: "500",
      Page: "1"
    })

    render json: response['data'] || []
  end

  # GET /orders/:id
  def show
    @order = Order.find(params[:id])
  end
  # GET /orders/:id/payment
  # Відповідає за відображення сторінки з формою картки
  def payment
    @order = Order.find(params[:id])
  end

  # PATCH /orders/:id/process_payment
  # Викликається, коли клієнт натискає кнопку "ОПЛАТИТИ"
  def process_payment
    @order = Order.find(params[:id])

    # Імітуємо успішну оплату: змінюємо статус на 'paid' (оплачено) або 'processing'
    if @order.update(status: 'paid')
      # Після "оплати" перекидаємо на сторінку із зеленою галочкою
      redirect_to order_path(@order), notice: 'Оплату успішно завершено!'
    else
      # Якщо щось пішло не так
      redirect_to payment_order_path(@order), alert: 'Помилка при обробці платежу.'
    end
  end
  # GET /orders
  # GET /orders
  def index
    # Перехоплюємо всі переходи на /orders і кидаємо юзера прямо в його профіль на вкладку замовлень
    redirect_to profile_path(tab: 'orders')
  end

  private

  def order_params
    # Дозволяємо всі необхідні поля, включаючи статус для адміна
    params.require(:order).permit(:full_name, :phone, :city_ref, :warehouse_ref, :status)
  end
end