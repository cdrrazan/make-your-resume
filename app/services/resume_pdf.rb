# Renders a {Resume} as a PDF.
#
# The resume is rendered to a standalone HTML page (the +pdf+ layout with
# the Tailwind stylesheet inlined), then printed to A4 by headless Chrome
# through Grover and Puppeteer. Inlining the CSS means Chrome never has to
# fetch assets from the app, so it works the same in development, CI and
# production.
#
# @example
#   ResumePdf.new(current_user.resume).render #=> "%PDF-1.7 ..."
class ResumePdf
  # Grover / Puppeteer page options for every resume.
  PDF_OPTIONS = {
    format: "A4",
    print_background: true,
    margin: { top: "16mm", bottom: "16mm", left: "14mm", right: "14mm" }
  }.freeze

  # @param resume [Resume] the resume to render
  def initialize(resume)
    @resume = resume
  end

  # The PDF file's bytes.
  #
  # @return [String] binary PDF data
  # @raise [Grover::Error] if Chrome can't render the page
  def render
    Grover.new(html, **PDF_OPTIONS).to_pdf
  end

  # The standalone HTML page Chrome prints.
  #
  # @return [String]
  def html
    ApplicationController.render(
      template: "resumes/pdf",
      layout: "pdf",
      assigns: { resume: @resume, stylesheet: stylesheet }
    )
  end

  private

  # The compiled Tailwind CSS from the asset pipeline.
  #
  # Propshaft reads assets as binary, so the CSS is retagged as UTF-8 before
  # it's mixed into the UTF-8 template; non-ASCII bytes would raise otherwise.
  #
  # @return [String]
  def stylesheet
    Rails.application.assets.load_path.find("tailwind.css")&.content.to_s.dup.force_encoding(Encoding::UTF_8)
  end
end
