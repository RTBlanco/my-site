class Resume < ApplicationRecord
  belongs_to :admin
  has_one_attached :file

  def import_pdf(upload)
    unless upload.is_a?(ActionDispatch::Http::UploadedFile)
      errors.add(:file, "must be a PDF upload")
      return false
    end

    if upload.size > 5.megabytes
      errors.add(:file, "must be 5 MB or smaller")
      return false
    end

    io = upload.tempfile
    assign_attributes(ResumePdf.new(io).attributes)
    io.rewind
    self.file = { io:, filename: upload.original_filename, content_type: "application/pdf", identify: false }
    save
  rescue ResumePdf::Unreadable => error
    errors.add(:file, error.message)
    false
  end
end
