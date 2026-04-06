require 'rails_helper'

RSpec.describe GenerateSyllabusDocumentJob, type: :job do
  let(:organization) { create(:organization) }
  let(:academic_program) { create(:academic_program, organization: organization) }
  let(:curriculum_plan) { create(:curriculum_plan, academic_program: academic_program) }
  let(:modular_certification) { create(:modular_certification, curriculum_plan: curriculum_plan) }
  let(:didactic_unit) { create(:didactic_unit, curriculum_plan: curriculum_plan, modular_certification: modular_certification) }
  let(:academic_period) { create(:academic_period, organization: organization, status: :active) }
  let(:course_offering) { create(:course_offering, academic_period: academic_period, didactic_unit: didactic_unit) }
  let(:user) { create(:user) }
  let(:teaching_assignment) { create(:teaching_assignment, course_offering: course_offering, user: user) }
  let(:syllabus) { create(:syllabus, teaching_assignment: teaching_assignment) }

  describe '#perform' do
    context 'template resolution' do
      context 'when academic program has a syllabus template' do
        let(:program_template_file) { fixture_file_upload('spec/fixtures/files/valid_template.docx', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document') }

        before do
          academic_program.syllabus_template.attach(program_template_file)
        end

        it 'uses the academic program template' do
          allow(Rails.logger).to receive(:info)
          allow(Rails.logger).to receive(:error)

          # Mock the template resolution to avoid actual file processing
          job = described_class.new
          allow(job).to receive(:perform).and_call_original

          # We expect the job to log that it's using the Academic Program template
          expect(Rails.logger).to receive(:info).with(/Using Academic Program template for syllabus #{syllabus.id}/)

          # Mock the rest of the job to avoid Python script execution
          allow_any_instance_of(described_class).to receive(:system).and_return(true)
          allow(File).to receive(:exist?).and_return(true)
          allow(File).to receive(:size).and_return(1000)
          allow(Open3).to receive(:capture3).and_return([ '', '', double(success?: true, exitstatus: 0) ])

          job.perform(syllabus.id)
        end

        it 'prioritizes academic program template over organization template' do
          org_template_file = fixture_file_upload('spec/fixtures/files/valid_template.docx', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document')
          organization.syllabus_template.attach(org_template_file)

          job = described_class.new
          template = job.send(:resolve_template, academic_program, organization)

          expect(template).to eq(academic_program.syllabus_template)
        end
      end

      context 'when only organization has a syllabus template' do
        let(:org_template_file) { fixture_file_upload('spec/fixtures/files/valid_template.docx', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document') }

        before do
          organization.syllabus_template.attach(org_template_file)
        end

        it 'falls back to organization template' do
          allow(Rails.logger).to receive(:info)
          allow(Rails.logger).to receive(:error)

          # We expect the job to log that it's using the Organization template
          expect(Rails.logger).to receive(:info).with(/Using Organization template for syllabus #{syllabus.id}/)

          # Mock the rest of the job to avoid Python script execution
          allow_any_instance_of(described_class).to receive(:system).and_return(true)
          allow(File).to receive(:exist?).and_return(true)
          allow(File).to receive(:size).and_return(1000)
          allow(Open3).to receive(:capture3).and_return([ '', '', double(success?: true, exitstatus: 0) ])

          described_class.new.perform(syllabus.id)
        end

        it 'uses organization template when academic program has no template' do
          job = described_class.new
          template = job.send(:resolve_template, academic_program, organization)

          expect(template).to eq(organization.syllabus_template)
        end
      end

      context 'when neither academic program nor organization has a template' do
        it 'logs an error and returns early' do
          allow(Rails.logger).to receive(:error)
          allow(Rails.logger).to receive(:info)

          expect(Rails.logger).to receive(:error).with("No syllabus template found for syllabus #{syllabus.id}")

          # Mock broadcaster to avoid actual broadcast
          broadcaster = instance_double(SyllabusServices::Broadcaster)
          allow(SyllabusServices::Broadcaster).to receive(:new).and_return(broadcaster)
          allow(broadcaster).to receive(:toast)

          expect(broadcaster).to receive(:toast).with(anything, variant: :error)

          described_class.new.perform(syllabus.id)
        end

        it 'returns nil when no template is available' do
          job = described_class.new
          template = job.send(:resolve_template, academic_program, organization)

          expect(template).to be_nil
        end

        it 'does not attempt to generate document' do
          allow(Rails.logger).to receive(:error)
          allow(Rails.logger).to receive(:info)

          broadcaster = instance_double(SyllabusServices::Broadcaster)
          allow(SyllabusServices::Broadcaster).to receive(:new).and_return(broadcaster)
          allow(broadcaster).to receive(:toast)

          # Ensure Open3.capture3 is never called (which would mean document generation was attempted)
          expect(Open3).not_to receive(:capture3)

          described_class.new.perform(syllabus.id)
        end
      end

      context 'logging template source' do
        it 'logs Academic Program when using program template' do
          program_template_file = fixture_file_upload('spec/fixtures/files/valid_template.docx', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document')
          academic_program.syllabus_template.attach(program_template_file)

          allow(Rails.logger).to receive(:info)
          allow(Rails.logger).to receive(:error)

          expect(Rails.logger).to receive(:info).with("Using Academic Program template for syllabus #{syllabus.id}")

          # Mock the rest of the job
          allow(Open3).to receive(:capture3).and_return([ '', '', double(success?: true, exitstatus: 0) ])
          allow(File).to receive(:exist?).and_return(true)
          allow(File).to receive(:size).and_return(1000)

          described_class.new.perform(syllabus.id)
        end

        it 'logs Organization when using organization template' do
          org_template_file = fixture_file_upload('spec/fixtures/files/valid_template.docx', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document')
          organization.syllabus_template.attach(org_template_file)

          allow(Rails.logger).to receive(:info)
          allow(Rails.logger).to receive(:error)

          expect(Rails.logger).to receive(:info).with("Using Organization template for syllabus #{syllabus.id}")

          # Mock the rest of the job
          allow(Open3).to receive(:capture3).and_return([ '', '', double(success?: true, exitstatus: 0) ])
          allow(File).to receive(:exist?).and_return(true)
          allow(File).to receive(:size).and_return(1000)

          described_class.new.perform(syllabus.id)
        end
      end
    end
  end
end
