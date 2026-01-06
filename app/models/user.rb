class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :confirmable, :omniauthable, omniauth_providers: [ :google_oauth2 ]

  # Associations
  has_many :teaching_assignments, dependent: :destroy
  belongs_to :last_active_course, class_name: "TeachingAssignment", optional: true

  # Scopes
  scope :admins, -> { where(admin: true) }
  scope :non_admins, -> { where(admin: false) }

  # OAuth user creation method
  # Handles user creation or retrieval based on provider and uid
  def self.from_omniauth(auth)
    where(provider: auth.provider, uid: auth.uid).first_or_create do |user|
      user.email = auth.info.email
      user.password = Devise.friendly_token[0, 20]
      user.skip_confirmation! # OAuth users are pre-verified
    end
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

  # Updates the last active course for quick access after login
  def update_last_active_course!(teaching_assignment)
    return if last_active_course_id == teaching_assignment.id
    update_column(:last_active_course_id, teaching_assignment.id)
  end
end
