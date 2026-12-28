require "test_helper"

class AdminControllerTest < ActionDispatch::IntegrationTest
  self.fixture_table_names = %w[admins resumes]

  test "uploads a PDF and saves its extracted fields on the admin's resume" do
    admin = admins(:two)
    sign_in_as(admin)

    assert_difference "Resume.count", 1 do
      upload_resume(example_pdf)
    end

    assert_redirected_to dashboard_path
    assert_response :see_other

    resume = admin.reload.resume
    assert resume.file.attached?
    assert_equal "application/pdf", resume.file.content_type
    assert resume.full_name.present?
    assert resume.email.present?
    assert resume.phone.present?
    assert_includes resume.summary, "Full-stack Software Engineer"
    assert resume.experience.any? { |line| line.include?("Software Developer") }
    assert resume.education.any? { |line| line.include?("Flatiron School") }
    assert_equal({
      "languages" => %w[JavaScript TypeScript Ruby Python C C++ C# SQL HTML CSS SASS],
      "FrameWorksAndLibs" => [ "React.js", "React Native", "Redux", "Rails", "Stimulus JS/Hotwire",
        "Sinatra", "Flask", "Bootstrap", "Express", "Tailwind" ],
      "testing" => %w[RSpec Capybara Selenium],
      "Databases" => %w[ActiveRecord SQLAlchemy Peewee PostgreSQL MongoDB Redis],
      "ToolsAndTech" => %w[Arduino PyGame Tkinter Docker REST]
    }, resume.skills)
    refute resume.experience.any? { |line| line.include?("Virtual Menu") }
  end

  test "public resume shows the latest upload with grouped timelines and skills" do
    get "/Resume", headers: inertia_headers
    assert_nil response.parsed_body.dig("props", "resume")
    assert_nil response.parsed_body.dig("props", "fileURL")

    admin = Admin.last
    sign_in_as(admin)
    upload_resume(example_pdf)
    saved = admin.reload.resume

    get "/Resume", headers: inertia_headers
    props = response.parsed_body.fetch("props")
    assert_equal rails_blob_path(saved.file), props.fetch("fileURL")
    resume = props.fetch("resume")
    assert_equal %w[education experience skills], resume.keys.sort
    assert_equal saved.skills, resume.fetch("skills")
    jobs = resume.fetch("experience")
    assert_equal 2, jobs.size
    assert_equal "Dec 2021 – Jul 2025", jobs.first.fetch("dates")
    assert_includes jobs.first.fetch("details"), "Full-stack Software Developer"
    assert_includes jobs.last.fetch("details"), "Software QA Engineer"
    school = resume.fetch("education").sole
    assert_includes school.fetch("title"), "Flatiron School"
    assert_equal "July 2021", school.fetch("dates")
  end

  test "replaces a valid resume but keeps it when a malformed PDF is uploaded" do
    admin = Admin.first
    sign_in_as(admin)
    upload_resume(example_pdf)
    resume = admin.reload.resume
    original_blob = resume.file.blob

    assert_no_difference "Resume.count" do
      upload_resume(example_pdf)
    end
    assert_redirected_to dashboard_path
    saved_blob = resume.reload.file.blob
    refute_equal original_blob, saved_blob

    invalid_pdf = Rack::Test::UploadedFile.new(StringIO.new("%PDF-1.4\nnot a PDF"),
      "application/pdf", original_filename: "broken.pdf")
    upload_resume(invalid_pdf)

    assert_redirected_to dashboard_path
    follow_redirect!(headers: inertia_headers)
    assert_includes response.parsed_body.dig("props", "errors", "resume"), "could not be read"
    assert_equal saved_blob, resume.reload.file.blob

    get "/Resume", headers: inertia_headers
    assert_equal rails_blob_path(saved_blob), response.parsed_body.dig("props", "fileURL")
  end

  private

  def sign_in_as(admin)
    post "/admin/login", params: { email: admin.email, password: "fixture-password" }
    assert_redirected_to dashboard_path
  end

  def inertia_headers
    { "X-Inertia" => "true", "X-Inertia-Version" => ViteRuby.digest }
  end

  def example_pdf
    path = Rails.root.join("app/javascript/pages/containers/Ronny Toribio Resume -1.pdf")
    Rack::Test::UploadedFile.new(path, "application/pdf", true)
  end

  def upload_resume(file)
    post "/admin", params: { _method: "patch", admin: { resume: file } }, headers: inertia_headers
  end
end
