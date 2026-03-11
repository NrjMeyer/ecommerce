class Api::V1::CategoriesController < ApplicationController
  before_action :require_admin!, only: [:create, :update, :destroy]
  # GET /api/v1/categories
  def index
    categories = Category.all
    render json: CategorySerializer.new(categories).serializable_hash
  end

  # GET /api/v1/categories/:id
  def show
    category = Category.find(params[:id])
    render json: CategorySerializer.new(category).serializable_hash
  end

  # GET /api/v1/categories/:id/products
  def products
    category = Category.find(params[:id])
    pagy_products = category.products.page(params[:page]).per(params[:per_page] || 10)
    render json: {
      data: ProductSerializer.new(pagy_products).serializable_hash[:data],
      meta: pagination_meta(pagy_products)
    }
  end

  # POST /api/v1/categories
  def create
    category = Category.new(category_params)
    if category.save
      render json: CategorySerializer.new(category).serializable_hash, status: :created
    else
      render json: { errors: category.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # PUT /api/v1/categories/:id
  def update
    category = Category.find(params[:id])
    if category.update(category_params)
      render json: CategorySerializer.new(category).serializable_hash
    else
      render json: { errors: category.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # DELETE /api/v1/categories/:id
  def destroy
    Category.find(params[:id]).destroy
    head :no_content
  end

  private

  def category_params
    params.require(:category).permit(:name)
  end
end
