class ResumeSerializer
  MONTH_YEAR = /(?:(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\.?\s+)?(?:19|20)\d{2}/i
  DATES = /\b#{MONTH_YEAR}(?:\s*(?:[-–—]|to)\s*(?:#{MONTH_YEAR}|present|current))?\z/i

  def initialize(resume)
    @resume = resume
  end

  def as_hash
    {
      experience: timeline(@resume.experience),
      education: timeline(@resume.education),
      skills: @resume.skills
    }
  end

  private

  # The PDF lists the employer/school immediately before the dated role or program.
  def timeline(lines)
    lines = Array(lines).select { |line| line.is_a?(String) && line.present? }
    entries = []
    while (line = lines.shift)
      dates = line[DATES]
      if !dates && !line.start_with?("●", "•") && (next_dates = lines.first&.[](DATES))
        detail = lines.shift.delete_suffix(next_dates).strip
        entries << { title: line, dates: next_dates, details: [ detail ].compact_blank }
      elsif dates && !line.start_with?("●", "•")
        title = line.delete_suffix(dates).strip
        entries << { title: title.presence || dates, dates: title.present? ? dates : nil, details: [] }
      elsif entries.empty?
        entries << { title: line, dates: nil, details: [] }
      else
        entries.last[:details] << line
      end
    end
    entries
  end
end
