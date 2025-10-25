# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "🌱 Starting seed process..."

# Create admin user for testing
puts "\n👤 Creating admin user..."
admin = User.find_or_initialize_by(email: "admin@aurora16.com")
if admin.new_record?
  admin.password = "password123"
  admin.password_confirmation = "password123"
  admin.admin = true
  admin.skip_confirmation!
  admin.save!
  puts "✅ Admin user created: #{admin.email}"
else
  puts "✅ Admin user already exists: #{admin.email}"
end

# Create regular user for testing
puts "\n👤 Creating regular user..."
regular_user = User.find_or_initialize_by(email: "user@aurora16.com")
if regular_user.new_record?
  regular_user.password = "password123"
  regular_user.password_confirmation = "password123"
  regular_user.admin = false
  regular_user.skip_confirmation!
  regular_user.save!
  puts "✅ Regular user created: #{regular_user.email}"
else
  puts "✅ Regular user already exists: #{regular_user.email}"
end

# Create Organizations
puts "\n🏢 Creating organizations..."

org1 = Organization.find_or_create_by!(name: "Instituto Superior Tecnológico Aurora") do |org|
  org.description = "Instituto líder en formación tecnológica con más de 20 años de experiencia en educación superior."
end
puts "✅ Created: #{org1.name}"

org2 = Organization.find_or_create_by!(name: "Universidad Nacional de Ingeniería") do |org|
  org.description = "Universidad pública especializada en ciencias e ingeniería, formando profesionales de excelencia desde 1876."
end
puts "✅ Created: #{org2.name}"

org3 = Organization.find_or_create_by!(name: "Instituto de Educación Superior Pedagógico") do |org|
  org.description = "Institución dedicada a la formación de docentes con enfoque en pedagogía moderna y tecnología educativa."
end
puts "✅ Created: #{org3.name}"

# Create Academic Programs
puts "\n📚 Creating academic programs..."

# Programs for org1
prog1 = AcademicProgram.find_or_create_by!(code: "DS-2024") do |prog|
  prog.name = "Desarrollo de Software"
  prog.description = "Programa profesional técnico en desarrollo de aplicaciones web y móviles con tecnologías modernas."
  prog.organization = org1
  prog.active = true
end
puts "✅ Created: #{prog1.name} (#{prog1.code})"

prog2 = AcademicProgram.find_or_create_by!(code: "RS-2024") do |prog|
  prog.name = "Redes y Comunicaciones"
  prog.description = "Programa técnico especializado en administración de redes, seguridad informática y telecomunicaciones."
  prog.organization = org1
  prog.active = true
end
puts "✅ Created: #{prog2.name} (#{prog2.code})"

# Programs for org2
prog3 = AcademicProgram.find_or_create_by!(code: "IS-2024") do |prog|
  prog.name = "Ingeniería de Sistemas"
  prog.description = "Carrera universitaria enfocada en el diseño, desarrollo e implementación de sistemas de información empresariales."
  prog.organization = org2
  prog.active = true
end
puts "✅ Created: #{prog3.name} (#{prog3.code})"

prog4 = AcademicProgram.find_or_create_by!(code: "IA-2024") do |prog|
  prog.name = "Inteligencia Artificial"
  prog.description = "Programa de pregrado en IA, machine learning y ciencia de datos aplicada."
  prog.organization = org2
  prog.active = true
end
puts "✅ Created: #{prog4.name} (#{prog4.code})"

# Programs for org3
prog5 = AcademicProgram.find_or_create_by!(code: "ED-2024") do |prog|
  prog.name = "Educación Digital"
  prog.description = "Formación docente especializada en tecnologías educativas y pedagogía digital."
  prog.organization = org3
  prog.active = true
end
puts "✅ Created: #{prog5.name} (#{prog5.code})"

# Create Curriculum Plans
puts "\n📋 Creating curriculum plans..."

# Plan for Desarrollo de Software
plan1 = CurriculumPlan.find_or_create_by!(name: "Plan Curricular 2024 - Desarrollo de Software") do |plan|
  plan.academic_program = prog1
  plan.duration_years = 3
  plan.total_credits = 120
  plan.active_from = Date.new(2024, 3, 1)
  plan.active_until = Date.new(2027, 12, 31)
  plan.active = true
  plan.approved_by = "Consejo Directivo IST Aurora"
  plan.approval_date = Date.new(2024, 2, 15)
end
puts "✅ Created: #{plan1.name}"

# Historical plan for Desarrollo de Software
plan1_old = CurriculumPlan.find_or_create_by!(name: "Plan Curricular 2021 - Desarrollo de Software") do |plan|
  plan.academic_program = prog1
  plan.duration_years = 3
  plan.total_credits = 110
  plan.active_from = Date.new(2021, 3, 1)
  plan.active_until = Date.new(2024, 2, 29)
  plan.active = false
  plan.approved_by = "Consejo Directivo IST Aurora"
  plan.approval_date = Date.new(2021, 1, 20)
end
puts "✅ Created: #{plan1_old.name} (historical)"

# Plan for Ingeniería de Sistemas
plan2 = CurriculumPlan.find_or_create_by!(name: "Plan Curricular 2024 - Ingeniería de Sistemas") do |plan|
  plan.academic_program = prog3
  plan.duration_years = 5
  plan.total_credits = 200
  plan.active_from = Date.new(2024, 3, 1)
  plan.active_until = Date.new(2029, 12, 31)
  plan.active = true
  plan.approved_by = "Consejo Universitario UNI"
  plan.approval_date = Date.new(2024, 1, 10)
end
puts "✅ Created: #{plan2.name}"

# Plan for Educación Digital
plan3 = CurriculumPlan.find_or_create_by!(name: "Plan Curricular 2024 - Educación Digital") do |plan|
  plan.academic_program = prog5
  plan.duration_years = 4
  plan.total_credits = 160
  plan.active_from = Date.new(2024, 3, 1)
  plan.active_until = Date.new(2028, 12, 31)
  plan.active = true
  plan.approved_by = "Dirección Regional de Educación"
  plan.approval_date = Date.new(2024, 2, 1)
end
puts "✅ Created: #{plan3.name}"

# Create Modular Certifications and Didactic Units for Plan 1 (Desarrollo de Software)
puts "\n📦 Creating modules and units for Desarrollo de Software..."

# Módulo 1: Fundamentos de Programación
mod1 = ModularCertification.find_or_create_by!(curriculum_plan: plan1, position: 1) do |mod|
  mod.name = "Fundamentos de Programación"
  mod.duration_hours = 480
  mod.competencies = "Desarrollar algoritmos y programas básicos utilizando estructuras de control y datos fundamentales."
end
puts "  📦 Module 1: #{mod1.name}"

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "FP-101") do |unit|
  unit.name = "Introducción a la Programación"
  unit.modular_certification = mod1
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 1
  unit.learning_outcomes = "Comprender conceptos básicos de programación, variables, tipos de datos y estructuras de control."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "FP-102") do |unit|
  unit.name = "Algoritmos y Estructuras de Datos"
  unit.modular_certification = mod1
  unit.credits = 5
  unit.total_hours = 96
  unit.recommended_semester = 1
  unit.learning_outcomes = "Diseñar e implementar algoritmos eficientes utilizando estructuras de datos apropiadas."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "FP-103") do |unit|
  unit.name = "Programación Orientada a Objetos"
  unit.modular_certification = mod1
  unit.credits = 5
  unit.total_hours = 96
  unit.recommended_semester = 2
  unit.learning_outcomes = "Aplicar principios de POO: encapsulamiento, herencia, polimorfismo y abstracción."
end

# Módulo 2: Desarrollo Web
mod2 = ModularCertification.find_or_create_by!(curriculum_plan: plan1, position: 2) do |mod|
  mod.name = "Desarrollo Web Full Stack"
  mod.duration_hours = 640
  mod.competencies = "Diseñar y desarrollar aplicaciones web completas utilizando tecnologías frontend y backend modernas."
end
puts "  📦 Module 2: #{mod2.name}"

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DW-201") do |unit|
  unit.name = "HTML, CSS y JavaScript"
  unit.modular_certification = mod2
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 2
  unit.learning_outcomes = "Crear interfaces web responsivas utilizando HTML5, CSS3 y JavaScript vanilla."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DW-202") do |unit|
  unit.name = "Frameworks Frontend (React/Vue)"
  unit.modular_certification = mod2
  unit.credits = 5
  unit.total_hours = 96
  unit.recommended_semester = 3
  unit.learning_outcomes = "Desarrollar aplicaciones web SPA utilizando frameworks modernos de JavaScript."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DW-203") do |unit|
  unit.name = "Backend con Node.js y Express"
  unit.modular_certification = mod2
  unit.credits = 5
  unit.total_hours = 96
  unit.recommended_semester = 3
  unit.learning_outcomes = "Implementar APIs RESTful y servicios backend escalables con Node.js."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DW-204") do |unit|
  unit.name = "Bases de Datos SQL y NoSQL"
  unit.modular_certification = mod2
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 4
  unit.learning_outcomes = "Diseñar y gestionar bases de datos relacionales y no relacionales."
end

# Módulo 3: Desarrollo Móvil
mod3 = ModularCertification.find_or_create_by!(curriculum_plan: plan1, position: 3) do |mod|
  mod.name = "Desarrollo de Aplicaciones Móviles"
  mod.duration_hours = 480
  mod.competencies = "Crear aplicaciones móviles nativas y multiplataforma para iOS y Android."
end
puts "  📦 Module 3: #{mod3.name}"

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DM-301") do |unit|
  unit.name = "Desarrollo Android con Kotlin"
  unit.modular_certification = mod3
  unit.credits = 5
  unit.total_hours = 96
  unit.recommended_semester = 4
  unit.learning_outcomes = "Desarrollar aplicaciones nativas para Android utilizando Kotlin y Android Studio."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DM-302") do |unit|
  unit.name = "Desarrollo iOS con Swift"
  unit.modular_certification = mod3
  unit.credits = 5
  unit.total_hours = 96
  unit.recommended_semester = 5
  unit.learning_outcomes = "Crear aplicaciones nativas para iOS utilizando Swift y Xcode."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DM-303") do |unit|
  unit.name = "React Native / Flutter"
  unit.modular_certification = mod3
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 5
  unit.learning_outcomes = "Desarrollar aplicaciones móviles multiplataforma con frameworks modernos."
end

# Módulo 4: DevOps y Cloud
mod4 = ModularCertification.find_or_create_by!(curriculum_plan: plan1, position: 4) do |mod|
  mod.name = "DevOps y Computación en la Nube"
  mod.duration_hours = 400
  mod.competencies = "Implementar prácticas DevOps y desplegar aplicaciones en plataformas cloud."
end
puts "  📦 Module 4: #{mod4.name}"

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DC-401") do |unit|
  unit.name = "Git y Control de Versiones"
  unit.modular_certification = mod4
  unit.credits = 3
  unit.total_hours = 64
  unit.recommended_semester = 2
  unit.learning_outcomes = "Gestionar código fuente utilizando Git y plataformas de colaboración."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DC-402") do |unit|
  unit.name = "Docker y Contenedores"
  unit.modular_certification = mod4
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 5
  unit.learning_outcomes = "Containerizar aplicaciones y gestionar contenedores con Docker."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DC-403") do |unit|
  unit.name = "CI/CD y Automatización"
  unit.modular_certification = mod4
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 6
  unit.learning_outcomes = "Implementar pipelines de integración y despliegue continuo."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DC-404") do |unit|
  unit.name = "AWS / Azure Cloud Services"
  unit.modular_certification = mod4
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 6
  unit.learning_outcomes = "Desplegar y gestionar aplicaciones en plataformas cloud."
end

# Create Modules and Units for Plan 2 (Ingeniería de Sistemas)
puts "\n📦 Creating modules and units for Ingeniería de Sistemas..."

# Módulo 1: Fundamentos de Ingeniería
mod5 = ModularCertification.find_or_create_by!(curriculum_plan: plan2, position: 1) do |mod|
  mod.name = "Fundamentos de Ingeniería de Sistemas"
  mod.duration_hours = 800
  mod.competencies = "Comprender los principios fundamentales de la ingeniería de sistemas y el pensamiento sistémico."
end
puts "  📦 Module 1: #{mod5.name}"

DidacticUnit.find_or_create_by!(curriculum_plan: plan2, code: "IS-101") do |unit|
  unit.name = "Introducción a la Ingeniería de Sistemas"
  unit.modular_certification = mod5
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 1
  unit.learning_outcomes = "Comprender el rol del ingeniero de sistemas en la sociedad moderna."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan2, code: "IS-102") do |unit|
  unit.name = "Matemática Discreta"
  unit.modular_certification = mod5
  unit.credits = 5
  unit.total_hours = 96
  unit.recommended_semester = 1
  unit.learning_outcomes = "Aplicar conceptos de lógica, conjuntos, grafos y teoría de números."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan2, code: "IS-103") do |unit|
  unit.name = "Cálculo I"
  unit.modular_certification = mod5
  unit.credits = 5
  unit.total_hours = 96
  unit.recommended_semester = 1
  unit.learning_outcomes = "Resolver problemas utilizando límites, derivadas e integrales."
end

# Módulo 2: Arquitectura de Software
mod6 = ModularCertification.find_or_create_by!(curriculum_plan: plan2, position: 2) do |mod|
  mod.name = "Arquitectura y Diseño de Software"
  mod.duration_hours = 640
  mod.competencies = "Diseñar arquitecturas de software escalables y mantenibles aplicando patrones de diseño."
end
puts "  📦 Module 2: #{mod6.name}"

DidacticUnit.find_or_create_by!(curriculum_plan: plan2, code: "IS-201") do |unit|
  unit.name = "Patrones de Diseño"
  unit.modular_certification = mod6
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 5
  unit.learning_outcomes = "Aplicar patrones de diseño GoF en soluciones de software."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan2, code: "IS-202") do |unit|
  unit.name = "Arquitecturas de Microservicios"
  unit.modular_certification = mod6
  unit.credits = 5
  unit.total_hours = 96
  unit.recommended_semester = 6
  unit.learning_outcomes = "Diseñar sistemas distribuidos basados en microservicios."
end

# Create Modules and Units for Plan 3 (Educación Digital)
puts "\n📦 Creating modules and units for Educación Digital..."

# Módulo 1: Pedagogía Digital
mod7 = ModularCertification.find_or_create_by!(curriculum_plan: plan3, position: 1) do |mod|
  mod.name = "Pedagogía y Tecnología Educativa"
  mod.duration_hours = 560
  mod.competencies = "Integrar tecnologías digitales en procesos de enseñanza-aprendizaje de manera efectiva."
end
puts "  📦 Module 1: #{mod7.name}"

DidacticUnit.find_or_create_by!(curriculum_plan: plan3, code: "ED-101") do |unit|
  unit.name = "Fundamentos de Pedagogía Digital"
  unit.modular_certification = mod7
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 1
  unit.learning_outcomes = "Comprender teorías del aprendizaje aplicadas al entorno digital."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan3, code: "ED-102") do |unit|
  unit.name = "Herramientas Digitales para la Educación"
  unit.modular_certification = mod7
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 1
  unit.learning_outcomes = "Utilizar plataformas LMS y herramientas colaborativas en educación."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan3, code: "ED-103") do |unit|
  unit.name = "Diseño Instruccional Digital"
  unit.modular_certification = mod7
  unit.credits = 5
  unit.total_hours = 96
  unit.recommended_semester = 2
  unit.learning_outcomes = "Diseñar experiencias de aprendizaje digital efectivas y motivadoras."
end

puts "\n✅ Seed data created successfully!"
puts "\n📊 Summary:"
puts "  - #{User.count} users"
puts "  - #{Organization.count} organizations"
puts "  - #{AcademicProgram.count} academic programs"
puts "  - #{CurriculumPlan.count} curriculum plans"
puts "  - #{ModularCertification.count} modular certifications"
puts "  - #{DidacticUnit.count} didactic units"
puts "\n🎉 Done!"
