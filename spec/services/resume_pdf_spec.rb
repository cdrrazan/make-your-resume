require "rails_helper"

RSpec.describe ResumePdf do
  let(:resume) { create(:resume, fname: "asha", mname: nil, lname: "gurung", skill: "Hotwire") }

  describe "#html" do
    it "renders the resume in the standalone PDF layout" do
      html = described_class.new(resume).html

      expect(html).to include("<!DOCTYPE html>")
      expect(html).to include("Asha Gurung")
      expect(html).to include("Hotwire")
    end

    it "inlines the Tailwind stylesheet, so Chrome needs no network access" do
      expect(described_class.new(resume).html).to include("<style>")
    end

    it "inlines a stylesheet with non-ASCII characters" do
      # Propshaft reads assets as binary; Tailwind's output can contain UTF-8.
      asset = instance_double(Propshaft::Asset, content: "li::marker{content:\"→\"}".b)
      allow(Rails.application.assets.load_path).to receive(:find).and_call_original
      allow(Rails.application.assets.load_path).to receive(:find).with("tailwind.css").and_return(asset)

      expect(described_class.new(resume).html).to include("→")
    end
  end

  describe "#render" do
    it "converts the HTML to an A4 PDF with Grover" do
      grover = instance_double(Grover, to_pdf: "%PDF-1.7")
      allow(Grover).to receive(:new).and_return(grover)

      expect(described_class.new(resume).render).to eq("%PDF-1.7")
      expect(Grover).to have_received(:new).with(a_string_including("Asha Gurung"), hash_including(format: "A4"))
    end
  end
end
