module AuthenticationHelpers
  # Signs in through the real sign-in endpoint, like a browser would.
  def sign_in_as(user, password: "password123")
    post session_path, params: { email_address: user.email_address, password: password }
  end
end

RSpec.configure do |config|
  config.include AuthenticationHelpers, type: :request
end
