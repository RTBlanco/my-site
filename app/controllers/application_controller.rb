class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  include Devise::Controllers::Helpers
  allow_browser versions: :modern

  def index
    render inertia: "containers/About"
  end

  def contact
    contact = contact_params

    ContactMailer.contact_email(contact[:email], contact[:message], contact[:full_name]).deliver_now
    redirect_to "/Contact"
  end

  def authenticate_admin
    unless admin_signed_in?
      redirect_to :root
    end
  end

  def resume
    resume = Resume.joins(:file_attachment).order("active_storage_attachments.created_at DESC, active_storage_attachments.id DESC").first
    render inertia: "containers/Resume", props: {
      resume: resume && ResumeSerializer.new(resume).as_hash,
      fileURL: resume && rails_blob_path(resume.file)
    }
  end


  private

  def contact_params
    params.permit(:full_name, :email, :message)
  end
end
