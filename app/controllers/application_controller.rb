class ApplicationController < ActionController::API
  JWT_SECRET = ENV.fetch('JWT_SECRET') { 'dev_fallback_secret_32chars_long!' }

  before_action :authenticate_request

  private

  def authenticate_request
    token = request.headers['Authorization']&.split(' ')&.last
    return render_error('Unauthorized — missing token', :unauthorized) unless token

    begin
      decoded = JWT.decode(token, JWT_SECRET, true, { algorithm: 'HS256' })
      @current_user_id    = decoded[0]['user_id']
      @current_user_role  = decoded[0]['role']
      @current_user_email = decoded[0]['email']
    rescue JWT::ExpiredSignature
      render_error('Token has expired', :unauthorized)
    rescue JWT::DecodeError
      render_error('Invalid token', :unauthorized)
    end
  end

  def current_user_id    = @current_user_id
  def current_user_role  = @current_user_role
  def current_user_email = @current_user_email

  def require_role(*roles)
    return if roles.map(&:to_s).include?(@current_user_role)

    render_error('Forbidden — insufficient permissions', :forbidden)
  end

  def render_success(data, status: :ok)
    render json: data, status: status
  end

  def render_error(message, status = :unprocessable_entity)
    render json: { error: message }, status: status
  end
end
