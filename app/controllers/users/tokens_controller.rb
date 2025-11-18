module Users
  class TokensController < ApplicationController
    # POST /users/refresh
    def refresh
      # Try to decode current token from Authorization header and re-issue a new one
      auth = request.headers['Authorization'].to_s
      token_in = auth.split.last
      return head :unauthorized if token_in.blank?

      user = Warden::JWTAuth::UserDecoder.new.call(token_in, :user, nil)
      new_token, = Warden::JWTAuth::UserEncoder.new.call(user, :user, nil)
      render json: { token: new_token }, status: :ok
    end
  end
end
