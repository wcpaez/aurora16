# frozen_string_literal: true

class CourseService
  # Result class for service operations
  class Result
    attr_reader :course, :error

    def initialize(success:, course: nil, error: nil)
      @success = success
      @course = course
      @error = error
    end

    def success?
      @success
    end

    def failure?
      !@success
    end
  end

  class << self
    # Lists all courses (teaching assignments) for a user
    # @param user [User] the user to list courses for
    # @return [ActiveRecord::Relation<TeachingAssignment>]
    def list_user_courses(user)
      TeachingAssignment
        .for_user(user.id)
        .includes(course_offering: [ :academic_period, :didactic_unit, { academic_period: :organization } ])
        .joins(course_offering: :academic_period)
        .order("academic_periods.start_date DESC")
    end

    # Creates a new course for a user by assigning them to a course offering
    # @param user [User] the user creating the course
    # @param organization_id [Integer] the organization ID
    # @param academic_period_id [Integer] the academic period ID
    # @param didactic_unit_id [Integer] the didactic unit ID
    # @return [Result] result object with course or error
    def create_course(user:, organization_id:, academic_period_id:, didactic_unit_id:)
      # Validate inputs
      period = AcademicPeriod.find_by(id: academic_period_id)
      return Result.new(success: false, error: "Periodo académico no encontrado") unless period
      return Result.new(success: false, error: "El periodo académico no está activo") unless period.active?

      unit = DidacticUnit.find_by(id: didactic_unit_id)
      return Result.new(success: false, error: "Unidad didáctica no encontrada") unless unit

      # Find the course offering for this unit and period
      course_offering = CourseOffering.find_by(
        academic_period_id: academic_period_id,
        didactic_unit_id: didactic_unit_id
      )

      return Result.new(success: false, error: "No existe una oferta de curso para esta unidad didáctica en este periodo") unless course_offering

      ActiveRecord::Base.transaction do
        # Create TeachingAssignment
        teaching_assignment = TeachingAssignment.create!(
          user: user,
          course_offering: course_offering,
          assigned_at: Time.current
        )

        Result.new(success: true, course: teaching_assignment)
      end
    rescue ActiveRecord::RecordInvalid => e
      Result.new(success: false, error: e.record.errors.full_messages.join(", "))
    end


    # Returns all active organizations with logos for course creation
    # @return [ActiveRecord::Relation<Organization>]
    def available_organizations
      Organization.active.with_attached_logo.order(:name)
    end

    # Returns active academic periods for an organization
    # @param organization [Organization] the organization
    # @return [ActiveRecord::Relation<AcademicPeriod>]
    def active_periods_for(organization)
      organization.academic_periods.active_periods.recent_first.distinct
    end

    # Returns available didactic units for a period
    # Units from curriculum plans of the organization
    # @param period [AcademicPeriod] the academic period
    # @return [ActiveRecord::Relation<DidacticUnit>]
    def available_units_for(period)
      DidacticUnit
        .joins(curriculum_plan: :academic_program)
        .where(academic_programs: { organization_id: period.organization_id })
        .includes(:curriculum_plan)
        .order("curriculum_plans.name, didactic_units.name")
    end

    # Returns available curriculum plans for a period's organization
    # @param period [AcademicPeriod] the academic period
    # @return [ActiveRecord::Relation<CurriculumPlan>]
    def available_curriculum_plans_for(period)
      CurriculumPlan
        .joins(:academic_program)
        .where(academic_programs: { organization_id: period.organization_id })
        .includes(:academic_program)
        .order("academic_programs.name, curriculum_plans.name")
    end

    # Returns available academic programs for a period's organization
    # @param period [AcademicPeriod] the academic period
    # @return [ActiveRecord::Relation<AcademicProgram>]
    def available_academic_programs_for(period)
      AcademicProgram
        .where(organization_id: period.organization_id)
        .active
        .order(:name)
    end

    # Returns available academic programs for an organization
    # @param organization [Organization] the organization
    # @return [ActiveRecord::Relation<AcademicProgram>]
    def available_academic_programs_for_organization(organization)
      AcademicProgram
        .where(organization_id: organization.id)
        .active
        .order(:name)
    end

    # Returns available didactic units for a specific curriculum plan
    # @param curriculum_plan [CurriculumPlan] the curriculum plan
    # @return [ActiveRecord::Relation<DidacticUnit>]
    def available_units_for_plan(curriculum_plan)
      DidacticUnit
        .where(curriculum_plan_id: curriculum_plan.id)
        .order(:name)
    end

    # Returns available didactic units for an academic program, grouped by curriculum plan
    # @param academic_program [AcademicProgram] the academic program
    # @return [Hash<CurriculumPlan, Array<DidacticUnit>>]
    def available_units_for_program(academic_program)
      DidacticUnit
        .joins(:curriculum_plan)
        .where(curriculum_plans: { academic_program_id: academic_program.id })
        .includes(:curriculum_plan)
        .order("curriculum_plans.name, didactic_units.name")
        .group_by(&:curriculum_plan)
    end

    # Returns available didactic units for an academic program in a specific period, grouped by curriculum plan
    # Only returns units that have course offerings in the specified period
    # @param academic_program [AcademicProgram] the academic program
    # @param period [AcademicPeriod] the academic period
    # @return [Hash<CurriculumPlan, Array<DidacticUnit>>]
    def available_units_for_program_and_period(academic_program:, period:)
      DidacticUnit
        .joins(:curriculum_plan, :course_offerings)
        .where(curriculum_plans: { academic_program_id: academic_program.id })
        .where(course_offerings: { academic_period_id: period.id })
        .includes(:curriculum_plan)
        .distinct
        .order("curriculum_plans.name, didactic_units.name")
        .group_by(&:curriculum_plan)
    end

    # Returns IDs of didactic units already taken by user in a specific period (only active courses)
    # @param user [User] the user
    # @param period [AcademicPeriod] the academic period
    # @return [Array<Integer>] array of didactic_unit_ids
    def taken_unit_ids_for(user:, period:)
      TeachingAssignment
        .for_user(user.id)
        .where(finished: false)
        .joins(:course_offering)
        .where(course_offerings: { academic_period_id: period.id })
        .pluck("course_offerings.didactic_unit_id")
    end

    private

    # No longer needed - users register directly to course offerings
  end
end
