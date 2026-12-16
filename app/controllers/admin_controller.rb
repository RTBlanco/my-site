class AdminController < ApplicationController
  before_action :authenticate_admin, only: [ :dashboard, :update ]

  def dashboard
    projectIds = current_admin.projects_order

    projects = Project.where(id: projectIds).in_order_of(:id, projectIds).map do |project|
      ProjectSerializer.new(project).as_hash
    end

    blogs = Blog.all.map do |blog|
      BlogSerializer.new(blog).as_hash
    end

    qrCodes = QrCode.all.map do |qr_code|
      QrSerializer.new(qr_code).as_hash
    end

    resume = current_admin.resume
    if resume&.file&.attached?
      resumeFile = {
        filename: resume.file.filename.to_s,
        created_at: resume.file.attachment.created_at,
        full_name: resume.full_name
      }
    end

    render inertia: "containers/admin/Admin", props: { blogs:, projects:, qrCodes:, resumeFile: }
  end

  def sign_admin_in
    @admin = Admin.find_by(email: params[:email])

    if @admin && @admin.valid_password?(params[:password])
      sign_in(@admin)
      redirect_to dashboard_path
    else
      redirect_to login_path, inertia: { errors: "Incorrect Login" }
    end
  end

  def logout
    sign_out current_admin

    redirect_to root_path
  end

  def login
    return redirect_to dashboard_path unless !admin_signed_in?

    render inertia: "containers/admin/AdminLogin"
  end

  def update
    attributes = admin_params
    upload = attributes.delete(:resume)

    if upload
      resume = current_admin.resume || current_admin.build_resume
      unless resume.import_pdf(upload)
        return redirect_to dashboard_path, inertia: { errors: { resume: resume.errors.full_messages.to_sentence } }
      end
    end

    current_admin.update(attributes) if attributes.present?
    redirect_to dashboard_path, status: :see_other
  end

  private

  def admin_params
    params.require(:admin).permit(:resume, projects_order: [])
  end
end
