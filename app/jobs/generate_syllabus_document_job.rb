require "open3"

class GenerateSyllabusDocumentJob < ApplicationJob
  queue_as :default

  def perform(syllabus_id)
    syllabus = Syllabus.find(syllabus_id)
    organization = syllabus.organization
    academic_program = syllabus.didactic_unit.curriculum_plan.academic_program
    broadcaster = SyllabusServices::Broadcaster.new(syllabus)

    # Resolve template with priority: academic_program → organization → nil
    template = resolve_template(academic_program, organization)

    unless template
      Rails.logger.error("No syllabus template found for syllabus #{syllabus_id}")
      broadcaster.toast(I18n.t("app.syllabus.document_no_template"), variant: :error)
      return
    end

    # Log which template is being used
    template_source = template == academic_program.syllabus_template ? "Academic Program" : "Organization"
    Rails.logger.info("Using #{template_source} template for syllabus #{syllabus_id}")

    # Create temporary files
    template_file = Tempfile.new([ "template", ".docx" ])
    output_file = Tempfile.new([ "syllabus", ".docx" ])
    data_file = Tempfile.new([ "data", ".json" ])

    begin
      # Download template to temp file
      template_file.binmode
      template.download do |chunk|
        template_file.write(chunk)
      end
      template_file.close

      # Write data to JSON file
      data_file.write(syllabus.to_document_data.to_json)
      data_file.close

      # Call Python script
      # Security: Use array-based arguments to prevent command injection vulnerabilities.
      # Passing arguments as separate array elements ensures they are properly escaped
      # and prevents malicious input in file paths from being interpreted as shell commands.
      python_script = Rails.root.join("lib", "python", "generate_syllabus_document.py")

      # Capture stdout and stderr
      stdout, stderr, status = Open3.capture3(
        "python3",
        python_script.to_s,
        template_file.path,
        data_file.path,
        output_file.path
      )

      Rails.logger.info("Python script output: #{stdout}") if stdout.present?
      Rails.logger.error("Python script errors: #{stderr}") if stderr.present?
      Rails.logger.info("Python script exit status: #{status.exitstatus}")

      if status.success? && File.exist?(output_file.path) && File.size(output_file.path) > 0
        # Attach generated document to syllabus

        syllabus.generated_document.attach(
          io: File.open(output_file.path),
          filename: "silabo_#{syllabus.didactic_unit.code}_#{syllabus.course_offering.section_code}.docx",
          content_type: "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
        )
        Rails.logger.info("Successfully generated syllabus document for syllabus #{syllabus.id}")

        # Broadcast update to show download button
        broadcaster.update_header_actions
        broadcaster.toast(I18n.t("app.syllabus.document_generated"), variant: :info)
      else
        error_msg = "Failed to generate syllabus document for syllabus #{syllabus.id}. "
        error_msg += "Exit status: #{status.exitstatus}. "
        error_msg += "File exists: #{File.exist?(output_file.path)}. "
        error_msg += "File size: #{File.exist?(output_file.path) ? File.size(output_file.path) : 0} bytes. "
        error_msg += "Stderr: #{stderr}" if stderr.present?

        Rails.logger.error(error_msg)
        broadcaster.toast(I18n.t("app.syllabus.document_generation_failed"), variant: :error)
      end
    ensure
      # Clean up temp files
      template_file.unlink
      output_file.unlink
      data_file.unlink
    end
  end

  private

  def resolve_template(academic_program, organization)
    # Priority 1: Academic Program template
    return academic_program.syllabus_template if academic_program.syllabus_template.attached?

    # Priority 2: Organization template (fallback)
    return organization.syllabus_template if organization.syllabus_template.attached?

    # No template available
    nil
  end
end
