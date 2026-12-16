import { User, Clock, FileText, X, Upload } from 'lucide-react'
import { useState, useRef } from 'react';
import { router } from '@inertiajs/react';

const Resume = ({resumeFile}) => { 
 
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [pendingFile, setPendingFile] = useState(null);
  const [isDragging, setIsDragging] = useState(false);
  const fileInputRef = useRef(null);
 
  const [isUploading, setIsUploading] = useState(false);
  const [uploadError, setUploadError] = useState(null);
  const resume = resumeFile;

  const formattedDate = resume
    ? new Date(resume.created_at).toLocaleString("en-US", {
        month: "short",
        day: "numeric",
        year: "numeric",
        hour: "numeric",
        minute: "2-digit",
      })
    : null;
 
  const openModal = () => {
    setUploadError(null);
    setPendingFile(null);
    setIsModalOpen(true);
  };
 
  const closeModal = () => {
    setIsModalOpen(false);
    setPendingFile(null);
    setIsDragging(false);
  };
 
  const handleFileSelect = (file) => {
    if (!file || isUploading) return;
    setUploadError(null);
    setPendingFile(file);
  };
 
  const handleConfirmUpload = () => {
    if (!pendingFile || isUploading) return;

    setUploadError(null);
    setIsUploading(true);
    router.post('/admin', { _method: 'patch', admin: { resume: pendingFile } }, {
      forceFormData: true,
      onSuccess: closeModal,
      onError: (errors) => setUploadError(errors.resume || 'The resume could not be uploaded.'),
      onFinish: () => setIsUploading(false),
    });
  };
 
  return (
    <div className="resumeCard-wrapper">
      {/* LEFT: resume preview tile, click to open upload modal */}
      <button onClick={openModal} className="resumeCard-preview">
        <div className="resumeCard-previewInner">
          <div className="resumeCard-iconSquare">
            <FileText size={28} color="#ffffff" strokeWidth={1.75} />
          </div>
          <div className="resumeCard-previewText">
            <p className="resumeCard-fileName">
              {resume ? resume.filename : "No resume uploaded"}
            </p>
            <p className="resumeCard-hint">Click to upload a new version</p>
          </div>
        </div>
        <div className="resumeCard-previewOverlay" />
      </button>
 
      {/* RIGHT: info panel */}
      <div className="resumeCard-info">
        <div className="resumeCard-infoRow">
          <div className="resumeCard-infoIcon">
            <User size={16} strokeWidth={1.75} />
          </div>
          <div>
            <p className="resumeCard-infoLabel">Name</p>
            <p className="resumeCard-infoValue">{resume?.full_name || '—'}</p>
          </div>
        </div>
        <div className="resumeCard-infoRow">
          <div className="resumeCard-infoIcon">
            <Clock size={16} strokeWidth={1.75} />
          </div>
          <div>
            <p className="resumeCard-infoLabel">Latest upload</p>
            <p className="resumeCard-infoValue">{formattedDate || "Never uploaded"}</p>
          </div>
        </div>
      </div>
 
      {/* MODAL */}
      {isModalOpen && (
        <div className="resumeCard-modalOverlay" onClick={closeModal}>
          <div className="resumeCard-modal" onClick={(e) => e.stopPropagation()}>
            <div className="resumeCard-modalHeader">
              <h2 className="resumeCard-modalTitle">Upload resume</h2>
              <button
                onClick={closeModal}
                className="resumeCard-closeBtn"
                aria-label="Close"
              >
                <X size={20} />
              </button>
            </div>
 
            <div
              onDragOver={(e) => {
                e.preventDefault();
                setIsDragging(true);
              }}
              onDragLeave={() => setIsDragging(false)}
              onDrop={(e) => {
                e.preventDefault();
                setIsDragging(false);
                handleFileSelect(e.dataTransfer.files?.[0]);
              }}
              onClick={() => fileInputRef.current?.click()}
              className={`resumeCard-dropzone${isDragging ? " is-dragging" : ""}`}
            >
              <Upload size={24} color="rgba(255,255,255,0.4)" strokeWidth={1.75} />
              <div className="resumeCard-dropzoneText">
                <p>
                  Drag and drop a file, or <span className="browse">browse</span>
                </p>
                <p className="resumeCard-dropzoneSubtext">PDF only, up to 5 MB</p>
              </div>
              <input
                ref={fileInputRef}
                type="file"
                accept=".pdf,application/pdf"
                className="resumeCard-fileInput"
                onChange={(e) => handleFileSelect(e.target.files?.[0])}
              />
            </div>
 
            {pendingFile && (
              <div className="resumeCard-pendingFile">
                <FileText size={16} className="resumeCard-pendingFileIcon" />
                <span>{pendingFile.name}</span>
              </div>
            )}
 
            {uploadError && <p role="alert">{uploadError}</p>}
            <div className="resumeCard-modalActions">
              <button onClick={closeModal} className="resumeCard-btn resumeCard-btnCancel">
                Cancel
              </button>
              <button
                onClick={handleConfirmUpload}
                disabled={!pendingFile || isUploading}
                className="resumeCard-btn resumeCard-btnUpload"
              >
                Upload
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
 
export default Resume;
