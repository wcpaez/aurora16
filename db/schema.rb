# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_04_19_000600) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "academic_periods", force: :cascade do |t|
    t.string "code", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.date "end_date", null: false
    t.string "name", null: false
    t.bigint "organization_id", null: false
    t.date "start_date", null: false
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id", "code"], name: "index_academic_periods_on_organization_id_and_code", unique: true
    t.index ["organization_id", "status"], name: "index_academic_periods_on_organization_id_and_status"
    t.index ["organization_id"], name: "index_academic_periods_on_organization_id"
    t.index ["start_date"], name: "index_academic_periods_on_start_date"
  end

  create_table "academic_programs", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.string "code", null: false
    t.bigint "coordinator_id"
    t.datetime "created_at", null: false
    t.text "description"
    t.jsonb "employability_competencies", default: []
    t.text "graduation_profile"
    t.string "name", null: false
    t.bigint "organization_id", null: false
    t.jsonb "performance_scopes", default: []
    t.jsonb "specific_competencies", default: []
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_academic_programs_on_code", unique: true
    t.index ["coordinator_id"], name: "index_academic_programs_on_coordinator_id"
    t.index ["organization_id", "active"], name: "index_academic_programs_on_organization_id_and_active"
    t.index ["organization_id"], name: "index_academic_programs_on_organization_id"
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "course_offerings", force: :cascade do |t|
    t.bigint "academic_period_id", null: false
    t.integer "capacity"
    t.datetime "created_at", null: false
    t.bigint "didactic_unit_id", null: false
    t.integer "modality", default: 0, null: false
    t.string "section_code", null: false
    t.datetime "updated_at", null: false
    t.index ["academic_period_id", "didactic_unit_id", "section_code"], name: "idx_course_offerings_unique", unique: true
    t.index ["academic_period_id"], name: "index_course_offerings_on_academic_period_id"
    t.index ["didactic_unit_id"], name: "index_course_offerings_on_didactic_unit_id"
  end

  create_table "curriculum_plans", force: :cascade do |t|
    t.bigint "academic_program_id", null: false
    t.boolean "active", default: false, null: false
    t.date "active_from", null: false
    t.date "active_until", null: false
    t.date "approval_date"
    t.string "approved_by"
    t.datetime "created_at", null: false
    t.integer "duration_years", null: false
    t.string "name", null: false
    t.integer "total_credits", null: false
    t.datetime "updated_at", null: false
    t.index ["academic_program_id", "active"], name: "index_curriculum_plans_on_academic_program_id_and_active"
    t.index ["academic_program_id"], name: "index_curriculum_plans_on_academic_program_id"
  end

  create_table "didactic_units", force: :cascade do |t|
    t.text "capacity_description"
    t.integer "capacity_type", default: 0, null: false
    t.string "code", null: false
    t.datetime "created_at", null: false
    t.integer "credits"
    t.bigint "curriculum_plan_id", null: false
    t.jsonb "indicators", default: []
    t.bigint "modular_certification_id", null: false
    t.string "name", null: false
    t.integer "practical_credits", default: 0
    t.integer "practical_hours", default: 0
    t.integer "recommended_semester"
    t.integer "theoretical_credits", default: 0
    t.integer "theoretical_hours", default: 0
    t.integer "total_hours"
    t.datetime "updated_at", null: false
    t.index ["curriculum_plan_id", "code"], name: "index_didactic_units_on_curriculum_plan_id_and_code", unique: true
    t.index ["curriculum_plan_id"], name: "index_didactic_units_on_curriculum_plan_id"
    t.index ["modular_certification_id"], name: "index_didactic_units_on_modular_certification_id"
  end

  create_table "learning_session_sections", force: :cascade do |t|
    t.text "content"
    t.datetime "created_at", null: false
    t.datetime "edited_at"
    t.text "error_message"
    t.datetime "generated_at"
    t.bigint "learning_session_id", null: false
    t.integer "position", null: false
    t.integer "section_type", null: false
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["learning_session_id", "position"], name: "index_learning_session_sections_on_session_and_position"
    t.index ["learning_session_id", "section_type"], name: "index_learning_session_sections_on_session_and_type", unique: true
    t.index ["learning_session_id"], name: "index_learning_session_sections_on_learning_session_id"
  end

  create_table "learning_sessions", force: :cascade do |t|
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.integer "generation_duration_seconds"
    t.string "llm_model"
    t.integer "review_status", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.bigint "syllabus_week_id", null: false
    t.datetime "updated_at", null: false
    t.text "user_context"
    t.index ["syllabus_week_id"], name: "index_learning_sessions_on_syllabus_week_id", unique: true
  end

  create_table "modular_certifications", force: :cascade do |t|
    t.text "competencies"
    t.datetime "created_at", null: false
    t.bigint "curriculum_plan_id", null: false
    t.integer "duration_hours"
    t.string "name", null: false
    t.integer "position", null: false
    t.datetime "updated_at", null: false
    t.index ["curriculum_plan_id", "position"], name: "idx_on_curriculum_plan_id_position_93f1780ba1", unique: true
    t.index ["curriculum_plan_id"], name: "index_modular_certifications_on_curriculum_plan_id"
  end

  create_table "organizations", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_organizations_on_active"
    t.index ["name"], name: "index_organizations_on_name", unique: true
  end

  create_table "payments", force: :cascade do |t|
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.datetime "created_at", null: false
    t.text "notes"
    t.date "payment_date", null: false
    t.string "payment_method", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["payment_date"], name: "index_payments_on_payment_date"
    t.index ["user_id"], name: "index_payments_on_user_id"
  end

  create_table "syllabus_sections", force: :cascade do |t|
    t.text "content"
    t.datetime "created_at", null: false
    t.datetime "edited_at"
    t.text "error_message"
    t.datetime "generated_at"
    t.integer "position", null: false
    t.integer "section_type", null: false
    t.integer "status", default: 0, null: false
    t.bigint "syllabus_id", null: false
    t.datetime "updated_at", null: false
    t.index ["syllabus_id", "position"], name: "index_syllabus_sections_on_syllabus_id_and_position"
    t.index ["syllabus_id", "section_type"], name: "index_syllabus_sections_on_syllabus_id_and_section_type", unique: true
    t.index ["syllabus_id"], name: "index_syllabus_sections_on_syllabus_id"
  end

  create_table "syllabus_weeks", force: :cascade do |t|
    t.text "capacity_indicator"
    t.text "content_description"
    t.datetime "created_at", null: false
    t.text "didactic_sequence"
    t.datetime "didactic_sequence_edited_at"
    t.datetime "didactic_sequence_generated_at"
    t.integer "didactic_sequence_status", default: 0
    t.datetime "edited_at"
    t.date "end_date", null: false
    t.string "evaluation_instrument"
    t.string "learning_session"
    t.text "session_indicators"
    t.date "start_date", null: false
    t.bigint "syllabus_id", null: false
    t.datetime "updated_at", null: false
    t.integer "week_number", null: false
    t.integer "week_type", default: 0, null: false
    t.index ["syllabus_id", "week_number"], name: "index_syllabus_weeks_on_syllabus_id_and_week_number", unique: true
    t.index ["syllabus_id"], name: "index_syllabus_weeks_on_syllabus_id"
  end

  create_table "syllabuses", force: :cascade do |t|
    t.text "academic_approach"
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.date "end_date"
    t.integer "generation_duration_seconds"
    t.string "llm_model"
    t.integer "review_status", default: 0, null: false
    t.date "start_date", null: false
    t.integer "status", default: 0, null: false
    t.bigint "teaching_assignment_id", null: false
    t.datetime "updated_at", null: false
    t.index ["teaching_assignment_id"], name: "index_syllabuses_on_teaching_assignment_id", unique: true
  end

  create_table "teaching_assignments", force: :cascade do |t|
    t.datetime "assigned_at", null: false
    t.bigint "course_offering_id", null: false
    t.datetime "created_at", null: false
    t.boolean "finished", default: false, null: false
    t.string "formal_name"
    t.string "shift"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.string "work_email"
    t.index ["course_offering_id", "user_id"], name: "index_teaching_assignments_on_offering_user_active", unique: true, where: "(finished = false)"
    t.index ["user_id"], name: "index_teaching_assignments_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "access_expires_at"
    t.integer "active_courses_limit", default: 1, null: false
    t.boolean "admin", default: false, null: false
    t.datetime "confirmation_sent_at"
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "first_name"
    t.bigint "last_active_course_id"
    t.string "last_name"
    t.string "provider"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "role", default: 0, null: false
    t.string "uid"
    t.string "unconfirmed_email"
    t.datetime "updated_at", null: false
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["last_active_course_id"], name: "index_users_on_last_active_course_id"
    t.index ["provider", "uid"], name: "index_users_on_provider_and_uid", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
  end

  add_foreign_key "academic_periods", "organizations"
  add_foreign_key "academic_programs", "organizations"
  add_foreign_key "academic_programs", "users", column: "coordinator_id", on_delete: :nullify
  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "course_offerings", "academic_periods"
  add_foreign_key "course_offerings", "didactic_units"
  add_foreign_key "curriculum_plans", "academic_programs"
  add_foreign_key "didactic_units", "curriculum_plans"
  add_foreign_key "didactic_units", "modular_certifications"
  add_foreign_key "learning_session_sections", "learning_sessions"
  add_foreign_key "learning_sessions", "syllabus_weeks"
  add_foreign_key "modular_certifications", "curriculum_plans"
  add_foreign_key "payments", "users"
  add_foreign_key "syllabus_sections", "syllabuses"
  add_foreign_key "syllabus_weeks", "syllabuses"
  add_foreign_key "syllabuses", "teaching_assignments"
  add_foreign_key "teaching_assignments", "course_offerings"
  add_foreign_key "teaching_assignments", "users"
  add_foreign_key "users", "teaching_assignments", column: "last_active_course_id", on_delete: :nullify
end
