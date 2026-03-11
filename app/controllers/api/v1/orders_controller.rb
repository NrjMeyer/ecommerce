class Api::V1::OrdersController < ApplicationController
  before_action :authenticate_request!

  # GET /api/v1/orders
  def index
    orders = accessible_orders
                          .includes(order_items: :product)
                          .page(params[:page])
                          .per(params[:per_page] || 10)
    render json: {
      data: OrderSerializer.new(orders).serializable_hash[:data],
      meta: pagination_meta(orders)
    }
  end

  # GET /api/v1/orders/:id
  def show
    order = accessible_orders.includes(order_items: :product).find(params[:id])
    render json: OrderSerializer.new(order, include: [:order_items, :'order_items.product'])
                                .serializable_hash
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Commande introuvable" }, status: :not_found
  end

  # POST /api/v1/orders
  def create
    order = @current_user.orders.new(status: :pending, total: 0)

    ActiveRecord::Base.transaction do
      params[:items].each do |item|
        product = Product.find(item[:product_id])

        # Vérification du stock
        raise ActiveRecord::Rollback, "Stock insuffisant pour #{product.name}" if product.stock < item[:quantity].to_i

        order.order_items.build(
          product: product,
          quantity: item[:quantity],
          unit_price: product.price
        )

        # Décrémente le stock
        product.decrement!(:stock, item[:quantity].to_i)
      end

      order.calculate_total
      order.save!
    end

    render json: OrderSerializer.new(order, include: [:order_items])
                                .serializable_hash, status: :created

  rescue ActiveRecord::RecordNotFound
    render json: { error: "Produit introuvable" }, status: :not_found
  rescue ActiveRecord::RecordInvalid => e
    render json: { error: e.message }, status: :unprocessable_entity
  rescue ActiveRecord::Rollback => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  # PATCH /api/v1/orders/:id/cancel
  def cancel
    order = accessible_orders.find(params[:id])

    if order.pending?
      ActiveRecord::Base.transaction do
        # Restitue le stock
        order.order_items.each do |item|
          item.product.increment!(:stock, item.quantity)
        end
        order.cancelled!
      end
      render json: OrderSerializer.new(order).serializable_hash
    else
      render json: { error: "Seules les commandes en attente peuvent être annulées" },
             status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Commande introuvable" }, status: :not_found
  end

  def accessible_orders
    @current_user.admin? ? Order.all : @current_user.orders
  end
end
