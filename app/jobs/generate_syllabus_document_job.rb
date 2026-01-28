class GenerateSyllabusDocumentJob < ApplicationJob
  queue_as :default

  def perform(syllabus_id)
    syllabus = Syllabus.find(syllabus_id)
    organization = syllabus.organization

    # Check if organization has a template
    unless organization.syllabus_template.attached?
      Rails.logger.error("Organization #{organization.id} does not have a syllabus template")
      return
    end

    # Create temporary files
    template_file = Tempfile.new([ "template", ".docx" ])
    output_file = Tempfile.new([ "syllabus", ".docx" ])
    data_file = Tempfile.new([ "data", ".json" ])

    begin
      # Download template to temp file
      template_file.binmode
      organization.syllabus_template.download do |chunk|
        template_file.write(chunk)
      end
      template_file.close

      # Write data to JSON file
      data_file.write(syllabus.to_document_data.to_json)
      data_file.close

      # Call Python script
      python_script = Rails.root.join("lib", "python", "generate_syllabus_document.py")
      command = "python3 #{python_script} #{template_file.path} #{data_file.path} #{output_file.path}"

      result = system(command)

      if result && File.exist?(output_file.path)
        # Attach generated document to syllabus
        syllabus.generated_document.attach(
          io: File.open(output_file.path),
          filename: "silabo_#{syllabus.didactic_unit.code}_#{syllabus.course_offering.section_code}.docx",
          content_type: "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
        )
        Rails.logger.info("Successfully generated syllabus document for syllabus #{syllabus.id}")
      else
        Rails.logger.error("Failed to generate syllabus document for syllabus #{syllabus.id}")
      end
    ensure
      # Clean up temp files
      template_file.unlink
      output_file.unlink
      data_file.unlink
    end
  end
end
