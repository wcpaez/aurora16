# frozen_string_literal: true

module TermDelivery
  class TeachingAssignmentService
    class << self
      # Consulta ofertas disponibles para asignación docente
      # @param organization_id [Integer] ID de la organización
      # @param period_id [Integer, nil] opcional, filtra por periodo específico
      # @return [ActiveRecord::Relation<CourseOffering>]
      def available_offerings(organization_id:, period_id: nil)
        scope = CourseOffering
          .joins(:academic_period)
          .where(academic_periods: { organization_id: organization_id, status: :active })
          .includes(:didactic_unit, :academic_period)

        scope = scope.for_period(period_id) if period_id.present?
        scope
      end

      # Registra asignación docente a una oferta de curso
      # Llamado desde User Domain durante onboarding de docentes
      # @param course_offering_id [Integer] ID de la oferta de curso
      # @param user_id [Integer] ID del usuario docente
      # @return [TeachingAssignment, nil] La asignación creada o nil si falla
      def assign_teacher(course_offering_id:, user_id:)
        course_offering = CourseOffering.find_by(id: course_offering_id)
        return nil unless course_offering
        return nil unless course_offering.academic_period&.active?

        # Check if user is already assigned to this offering
        existing = TeachingAssignment.find_by(
          course_offering_id: course_offering_id,
          user_id: user_id
        )
        return existing if existing

        TeachingAssignment.create(
          course_offering: course_offering,
          user_id: user_id,
          assigned_at: Time.current
        )
      end

      # Verifica si una oferta está disponible para asignación docente
      # @param course_offering_id [Integer] ID de la oferta de curso
      # @return [Boolean] true si la oferta está disponible
      def offering_available?(course_offering_id:)
        offering = CourseOffering
          .joins(:academic_period)
          .where(academic_periods: { status: :active })
          .find_by(id: course_offering_id)

        offering.present?
      end
    end
  end
end
