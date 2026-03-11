class Api::V1::ProductsController < ApplicationController
  before_action :require_admin!, only: [:create, :update, :destroy]

  # GET /api/v1/products
  def index
    products = Product.includes(:category).page(params[:page]).per(params[:per_page] || 10)
    render json: {
      data: ProductSerializer.new(products).serializable_hash[:data],
      meta: pagination_meta(products)
    }
  end

  # GET /api/v1/products/:id
  def show
    product = Product.includes(:category).find(params[:id])
    render json: ProductSerializer.new(product).serializable_hash
  end

  # POST /api/v1/products
  def create
    product = Product.new(product_params)
    if product.save
      render json: ProductSerializer.new(product).serializable_hash, status: :created
    else
      render json: { errors: product.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # PUT /api/v1/products/:id
  def update
    product = Product.find(params[:id])
    if product.update(product_params)
      render json: ProductSerializer.new(product).serializable_hash
    else
      render json: { errors: product.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # DELETE /api/v1/products/:id
  def destroy
    Product.find(params[:id]).destroy
    head :no_content
  end

  private

  def product_params
    params.require(:product).permit(:name, :description, :price, :stock, :category_id)
  end
end
