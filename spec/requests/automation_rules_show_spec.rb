require_relative "../spec_helper"

describe "Automation rule show page", type: :request, null: true do
  let(:admin) { FactoryBot.create(:user, language: "en", admin: true) }
  let(:automation_rule) { FactoryBot.create(:automation_rule, name: "Editor Rule", is_for_all: true) }

  before do
    automation_rule
    post "/login", params: { username: admin.login, password: "password" }
    get "/automation_rules/#{automation_rule.id}"
  end

  it "renders the editor mount point with the rule payload" do
    expect(response).to have_http_status(:ok)
    expect(response.body).to include('id="my-plugin-root"')
    expect(response.body).to include('data-automation-rule=')
    expect(response.body).to include("&quot;name&quot;:&quot;Editor Rule&quot;")
  end

  it "loads the editor bundle" do
    expect(response.body).to include("redmine_automation_bundle")
  end

  it "exposes the contextual actions menu" do
    expect(response.body).to include('class="contextual"')
    expect(response.body).to include("icon-actions")
    expect(response.body).to include("data-cm-url")
  end
end
