class ResumePdf
  class Unreadable < StandardError; end

  HEADINGS = {
    /\A(?:(?:professional|career) )?(?:summary|profile|objective)\z/i => :summary,
    /\A(?:(?:professional|work|relevant) )?(?:experience|employment(?: history)?)\z/i => :experience,
    /\Aeducation(?: & training)?\z/i => :education,
    /\A(?:(?:technical|core) )?skills(?: & tools)?\z/i => :skills,
    /\A(?:(?:technical|personal|selected) )?projects\z|\A(?:certifications|awards|languages|references|volunteer(?: experience)?)\z/i => :other
  }.freeze
  SKILL_CATEGORIES = {
    "languages" => /\A(?:programming )?languages\z/i,
    "FrameWorksAndLibs" => /\Aframeworks?(?: (?:&|and) (?:libraries|libs))?\z/i,
    "testing" => /\Atesting(?: tools)?\z/i,
    "Databases" => /\Adatabases?(?: (?:&|and) orms)?\z/i,
    "ToolsAndTech" => /\A(?:other )?tools(?: (?:&|and) (?:technologies|tech))?\z/i
  }.freeze
  EMAIL = /[\w.%+-]+@[\w.-]+\.[a-z]{2,}/i
  PHONE = /(?<!\w)(?:\+\d{1,3}[ .-]?)?(?:\(\d{3}\)|\d{3})[ .-]?\d{3}[ .-]?\d{4}(?!\w)/

  def initialize(io)
    @io = io
  end

  def attributes
    @io.rewind
    raise Unreadable, "must be a PDF" unless @io.read(5) == "%PDF-"

    @io.rewind
    lines = PDF::Reader.new(@io).pages.flat_map { |page| page_lines(page) }
    raise Unreadable, "has no selectable text to import" if lines.empty?

    sections = Hash.new { |hash, key| hash[key] = [] }
    section = :intro
    lines.each do |line|
      heading = HEADINGS.find { |pattern, _| pattern.match?(line.delete_suffix(":")) }
      if heading && !(section == :skills && line.match?(/\Alanguages:?\z/i))
        section = heading.last
      else
        sections[section] << line
      end
    end

    name, *intro = sections[:intro]
    contacts = sections[:intro].join(" ")
    summary = sections[:summary].presence || intro.reject do |line|
      line.match?(EMAIL) || line.match?(PHONE) || line.match?(%r{https?://}i)
    end

    {
      full_name: name,
      email: contacts[EMAIL],
      phone: contacts[PHONE],
      summary: summary.join(" ").presence,
      experience: sections[:experience],
      education: sections[:education],
      skills: grouped_skills(sections[:skills])
    }
  rescue PDF::Reader::MalformedPDFError, PDF::Reader::UnsupportedFeatureError, PDF::Reader::InvalidPageError
    raise Unreadable, "could not be read as a PDF"
  end

  private

  def grouped_skills(lines)
    groups = SKILL_CATEGORIES.transform_values { [] }
    category = "ToolsAndTech"

    lines.each do |line|
      label, separator, values = line.sub(/\A[•●-]\s*/, "").partition(":")
      key = SKILL_CATEGORIES.find { |_, pattern| pattern.match?(label.strip) }&.first
      if key || separator.present?
        category = key || "ToolsAndTech"
      else
        # A wrapped list continues under the preceding heading.
        values = label
      end
      groups[category].concat(values.split(/[,;•●|]/).map(&:strip).reject(&:empty?))
    end

    groups.transform_values(&:uniq)
  end

  def page_lines(page)
    # PDF::Reader's default merge drops narrow inter-word gaps in the bundled résumé.
    rows = page.runs(merge: false).group_by { |glyph| glyph.y.round }.sort_by { |y, _| -y }
    rows.filter_map do |_, glyphs|
      previous = nil
      line = glyphs.sort_by(&:x).each_with_object(+"") do |glyph, text|
        if previous && glyph.x - previous.endx > [ previous.font_size, glyph.font_size ].min * 0.15
          text << " "
        end
        text << glyph.text
        previous = glyph
      end
      line.delete("\u200B\uFEFF").squish.presence
    end
  end
end
