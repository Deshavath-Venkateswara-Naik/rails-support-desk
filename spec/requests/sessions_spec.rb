require "rails_helper"

RSpec.describe "Sessions", type: :request do
  let!(:user) { create(:user) }

  it "redirects anonymous visitors to the sign-in page" do
    get tickets_path
    expect(response).to redirect_to(new_session_path)
  end

  it "signs in with valid credentials" do
    sign_in_as(user)
    expect(response).to redirect_to(root_url)
    follow_redirect!
    expect(response).to have_http_status(:ok)
  end

  it "rejects a wrong password" do
    sign_in_as(user, password: "wrong")
    expect(response).to redirect_to(new_session_path)
    get tickets_path
    expect(response).to redirect_to(new_session_path)
  end

  it "signs out" do
    sign_in_as(user)
    delete session_path
    get tickets_path
    expect(response).to redirect_to(new_session_path)
  end
end
