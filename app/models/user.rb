class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :confirmable, :omniauthable, omniauth_providers: [ :google_oauth2 ]

  # Role enum (only for regular users, not admins)
  enum :role, { profesor: 0, coordinator: 1 }, default: :profesor

  # Associations
  has_many :teaching_assignments, dependent: :destroy
  has_many :payments, dependent: :destroy
  belongs_to :last_active_course, class_name: "TeachingAssignment", optional: true
  has_one :coordinated_program, class_name: "AcademicProgram", foreign_key: :coordinator_id, dependent: :nullify

  # Scopes
  scope :admins, -> { where(admin: true) }
  scope :non_admins, -> { where(admin: false) }
  scope :coordinators, -> { where(admin: false, role: :coordinator) }
  scope :profesores, -> { where(admin: false, role: :profesor) }
  scope :coordinators_with_program, -> { coordinators.joins(:coordinated_program) }
  scope :coordinators_without_program, -> { coordinators.left_joins(:coordinated_program).where(academic_programs: { id: nil }) }

  # Validations
  validates :active_courses_limit, numericality: { greater_than: 0, only_integer: true }

  # OAuth user creation method
  # Handles user creation or retrieval based on provider and uid
  def self.from_omniauth(auth)
    user = where(provider: auth.provider, uid: auth.uid).first_or_initialize do |u|
      u.email = auth.info.email
      u.password = Devise.friendly_token[0, 20]
      u.skip_confirmation! # OAuth users are pre-verified
    end

    # Update name fields from OAuth (even for existing users if blank)
    if user.first_name.blank? && auth.info.first_name.present?
      user.first_name = auth.info.first_name
    end
    if user.last_name.blank? && auth.info.last_name.present?
      user.last_name = auth.info.last_name
    end

    user.save!
    user
  end

  # Full name helper
  def full_name
    [ first_name, last_name ].compact_blank.join(" ").presence
  end

  def display_name
    full_name || email.split("@").first
  end

  # Admin helper methods
  def admin?
    admin
  end

  def make_admin!
    update!(admin: true)
  end

  def revoke_admin!
    update!(admin: false)
  end

  # Role helper methods (only for regular users)
  def coordinator?
    role == "coordinator"
  end

  def profesor?
    role == "profesor"
  end

  def display_role
    return "Administrador" if admin?
    role == "coordinator" ? "Coordinador" : "Profesor"
  end

  # Coordinated program helper methods
  def has_coordinated_program?
    coordinated_program.present?
  end

  def coordinated_program_name
    coordinated_program&.name
  end

  # Updates the last active course for quick access after login
  def update_last_active_course!(teaching_assignment)
    return if last_active_course_id == teaching_assignment.id
    update_column(:last_active_course_id, teaching_assignment.id)
  end

  # Access control methods
  def active_courses_count
    teaching_assignments.active.count
  end

  def can_create_more_courses?
    active_courses_count < active_courses_limit
  end

  def remaining_course_slots
    [ active_courses_limit - active_courses_count, 0 ].max
  end

  # Payment tracking helpers (informational only)
  def access_expires_soon?
    access_expires_at.present? && access_expires_at < 7.days.from_now && access_expires_at > Time.current
  end

  def access_expired?
    access_expires_at.present? && access_expires_at <= Time.current
  end
end
