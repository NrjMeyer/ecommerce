class JsonWebToken
  SECRET = ENV['JWT_SECRET']
  EXPIRATION = 24.hours.from_now

  def self.encode(payload)
    payload[:exp] = EXPIRATION.to_i
    JWT.encode(payload, SECRET, 'HS256')
  end

  def self.decode(token)
    decoded = JWT.decode(token, SECRET, true, { algorithm: 'HS256' })[0]
    HashWithIndifferentAccess.new(decoded)
  rescue JWT::DecodeError, JWT::ExpiredSignature => e
    raise ExceptionHandler::InvalidToken, e.message
  end
end