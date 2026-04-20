require "open3"

class GenerateLearningSessionDocumentJob < ApplicationJob
  queue_as :default

  def perform(learning_session_id)
    learning_session = LearningSession.find(learning_session_id)
    organization = learning_session.organization
    academic_program = learning_session.didactic_unit.curriculum_plan.academic_program
    broadcaster = LearningSessionServices::Broadcaster.new(learning_session)

    # Resolve template with priority: academic_program → organization → nil
    template = resolve_template(academic_program, organization)

    unless template
      Rails.logger.error("No template found for learning session #{learning_session_id}")
      broadcaster.toast(I18n.t("app.syllabus.document_no_template"), variant: :error)
      return
    end

    template_source = template == academic_program.syllabus_template ? "Academic Program" : "Organization"
    Rails.logger.info("Using #{template_source} template for learning session #{learning_session_id}")

    # Create temporary files
    template_file = Tempfile.new([ "template", ".docx" ])
    output_file = Tempfile.new([ "learning_session", ".docx" ])
    data_file = Tempfile.new([ "data", ".json" ])

    begin
      # Download template to temp file
      template_file.binmode
      template.download do |chunk|
        template_file.write(chunk)
      end
      template_file.close

      # Write data to JSON file
      data_file.write(learning_session.to_document_data.to_json)
      data_file.close

      # Call Python script
      # Security: Use array-based arguments to prevent command injection vulnerabilities.
      python_script = Rails.root.join("lib", "python", "generate_learning_session_document.py")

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
        learning_session.generated_document.attach(
          io: File.open(output_file.path),
          filename: "sesion_aprendizaje_#{learning_session.didactic_unit.code}_#{learning_session.course_offering.section_code}_semana_#{learning_session.week_number}.docx",
          content_type: "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
        )
        Rails.logger.info("Successfully generated learning session document for learning session #{learning_session.id}")

        broadcaster.update_header_actions
        broadcaster.toast(I18n.t("app.syllabus.document_generated"), variant: :info)
      else
        error_msg = "Failed to generate learning session document for learning session #{learning_session.id}. "
        error_msg += "Exit status: #{status.exitstatus}. "
        error_msg += "File exists: #{File.exist?(output_file.path)}. "
        error_msg += "File size: #{File.exist?(output_file.path) ? File.size(output_file.path) : 0} bytes. "
        error_msg += "Stderr: #{stderr}" if stderr.present?

        Rails.logger.error(error_msg)
        broadcaster.toast(I18n.t("app.syllabus.document_generation_failed"), variant: :error)
      end
    ensure
      template_file.unlink
      output_file.unlink
      data_file.unlink
    end
  end

  private

  def resolve_template(academic_program, organization)
    return academic_program.syllabus_template if academic_program.syllabus_template.attached?
    return organization.syllabus_template if organization.syllabus_template.attached?

    nil
  end
end
