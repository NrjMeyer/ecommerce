class ApplicationController < ActionController::API
  include ExceptionHandler

  rescue_from ExceptionHandler::AuthenticationError, with: :unauthorized
  rescue_from ExceptionHandler::InvalidToken,        with: :unauthorized
  rescue_from ExceptionHandler::MissingToken,        with: :unauthorized

  private

  def authenticate_request!
    @current_user = JsonWebToken.decode(http_auth_token)
                                .then { |decoded| User.find(decoded[:user_id]) }
  rescue ActiveRecord::RecordNotFound
    raise ExceptionHandler::AuthenticationError, "Utilisateur introuvable"
  end

  def require_admin!
    authenticate_request!
    raise ExceptionHandler::AuthenticationError, "Accès refusé" unless @current_user.admin?
  end

  def http_auth_token
    raise ExceptionHandler::MissingToken, "Token manquant" unless request.headers['Authorization']
    request.headers['Authorization'].split(' ').last
  end

  def unauthorized(e)
    render json: { error: e.message }, status: :unauthorized
  end

  def pagination_meta(collection)
    {
      current_page: collection.current_page,
      total_pages: collection.total_pages,
      total_count: collection.total_count,
      per_page: collection.limit_value
    }
  end
end
