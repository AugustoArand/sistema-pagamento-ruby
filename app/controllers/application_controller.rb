class ApplicationController < ActionController::API
	include ActionController::MimeResponds
	include Devise::Controllers::Helpers

	before_action :authenticate_user!

	rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized if defined?(Pundit)

	private

	def user_not_authorized
		render json: { error: 'Not authorized' }, status: :forbidden
	end
end
