require_relative "../spec_helper"

describe "Automation nodes endpoint", type: :request, null: true do
  let(:admin) { FactoryBot.create(:user, language: "en", admin: true) }
  let(:automation_rule) { FactoryBot.create(:automation_rule, is_for_all: true) }

  def sign_in(user)
    post "/login", params: { username: user.login, password: "password" }
    expect(session[:user_id]).to eq(user.id)
  end

  it "serves nodes to a session-authenticated user without an API key" do
    automation_rule
    sign_in(admin)

    get "/automation_rules/#{automation_rule.id}/automation_nodes.json"

    expect(response).to have_http_status(:ok)
    expect(JSON.parse(response.body)).to eq([])
  end

  it "does not answer with a Basic auth challenge" do
    automation_rule
    sign_in(admin)

    get "/automation_rules/#{automation_rule.id}/automation_nodes.json"

    expect(response.headers["WWW-Authenticate"]).to be_nil
  end
end
