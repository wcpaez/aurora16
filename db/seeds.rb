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
  prog.graduation_profile = "El egresado del programa de Desarrollo de Software es un profesional técnico competente en el diseño, desarrollo e implementación de soluciones de software. Posee sólidos conocimientos en programación, bases de datos, desarrollo web y móvil, así como en metodologías ágiles."
  prog.specific_competencies = [
    "Desarrollar aplicaciones web responsivas utilizando frameworks modernos de frontend y backend",
    "Diseñar e implementar bases de datos relacionales y no relacionales optimizadas",
    "Crear aplicaciones móviles nativas y multiplataforma para iOS y Android",
    "Implementar prácticas DevOps y desplegar aplicaciones en plataformas cloud",
    "Aplicar metodologías ágiles en el desarrollo de proyectos de software"
  ]
  prog.employability_competencies = [
    { "title" => "Comunicación efectiva", "description" => "Comunicar ideas técnicas de manera clara y precisa a diferentes audiencias." },
    { "title" => "Trabajo en equipo", "description" => "Colaborar eficientemente en equipos multidisciplinarios." },
    { "title" => "Resolución de problemas", "description" => "Analizar situaciones complejas e identificar soluciones innovadoras." },
    { "title" => "Aprendizaje continuo", "description" => "Mantenerse actualizado en tecnologías emergentes." },
    { "title" => "Ética profesional", "description" => "Actuar con integridad y responsabilidad en el ejercicio profesional." }
  ]
  prog.performance_scopes = [
    "Empresas de desarrollo de software y consultoría tecnológica",
    "Startups y emprendimientos tecnológicos",
    "Áreas de TI de empresas de diversos sectores",
    "Instituciones públicas y gubernamentales",
    "Freelance y trabajo remoto internacional"
  ]
end
puts "✅ Created: #{prog1.name} (#{prog1.code})"

prog2 = AcademicProgram.find_or_create_by!(code: "RS-2024") do |prog|
  prog.name = "Redes y Comunicaciones"
  prog.description = "Programa técnico especializado en administración de redes, seguridad informática y telecomunicaciones."
  prog.organization = org1
  prog.active = true
  prog.graduation_profile = "El egresado del programa de Redes y Comunicaciones es un profesional técnico capacitado para diseñar, implementar y administrar infraestructuras de red empresariales."
  prog.specific_competencies = [
    "Diseñar e implementar redes LAN, WAN y WLAN según estándares internacionales",
    "Administrar servidores y servicios de red en entornos Windows y Linux",
    "Implementar políticas de seguridad informática y gestionar incidentes de ciberseguridad",
    "Configurar y mantener equipos de telecomunicaciones y sistemas VoIP",
    "Gestionar infraestructura cloud y servicios de virtualización"
  ]
  prog.employability_competencies = [
    { "title" => "Pensamiento analítico", "description" => "Diagnosticar problemas de red complejos mediante análisis sistemático." },
    { "title" => "Gestión del tiempo", "description" => "Priorizar tareas y gestionar múltiples incidentes bajo presión." },
    { "title" => "Documentación técnica", "description" => "Elaborar documentación clara de configuraciones y procedimientos." }
  ]
  prog.performance_scopes = [
    "Proveedores de servicios de internet (ISP)",
    "Empresas de telecomunicaciones",
    "Centros de datos y hosting",
    "Departamentos de TI corporativos",
    "Empresas de seguridad informática"
  ]
end
puts "✅ Created: #{prog2.name} (#{prog2.code})"

# Programs for org2
prog3 = AcademicProgram.find_or_create_by!(code: "IS-2024") do |prog|
  prog.name = "Ingeniería de Sistemas"
  prog.description = "Carrera universitaria enfocada en el diseño, desarrollo e implementación de sistemas de información empresariales."
  prog.organization = org2
  prog.active = true
  prog.graduation_profile = "El Ingeniero de Sistemas es un profesional con sólida formación científica y tecnológica, capaz de liderar proyectos de transformación digital."
  prog.specific_competencies = [
    "Diseñar arquitecturas de software empresariales aplicando patrones de diseño",
    "Liderar equipos de desarrollo utilizando metodologías ágiles y DevOps",
    "Modelar y optimizar procesos de negocio mediante técnicas de ingeniería de software",
    "Desarrollar soluciones de inteligencia de negocios y análisis de datos",
    "Gestionar proyectos de TI aplicando estándares PMI y SCRUM"
  ]
  prog.employability_competencies = [
    { "title" => "Liderazgo", "description" => "Dirigir equipos técnicos y gestionar conflictos de manera constructiva." },
    { "title" => "Pensamiento estratégico", "description" => "Alinear soluciones tecnológicas con objetivos de negocio." },
    { "title" => "Negociación", "description" => "Gestionar expectativas de stakeholders y negociar alcances de proyectos." },
    { "title" => "Innovación", "description" => "Proponer soluciones creativas que generen valor para la organización." }
  ]
  prog.performance_scopes = [
    "Gerencias y jefaturas de TI",
    "Consultoras de tecnología y transformación digital",
    "Empresas de desarrollo de software",
    "Banca y sector financiero",
    "Sector público y gobierno digital",
    "Emprendimiento tecnológico"
  ]
end
puts "✅ Created: #{prog3.name} (#{prog3.code})"

prog4 = AcademicProgram.find_or_create_by!(code: "IA-2024") do |prog|
  prog.name = "Inteligencia Artificial"
  prog.description = "Programa de pregrado en IA, machine learning y ciencia de datos aplicada."
  prog.organization = org2
  prog.active = true
  prog.graduation_profile = "El profesional en Inteligencia Artificial domina técnicas avanzadas de machine learning, deep learning y procesamiento de datos."
  prog.specific_competencies = [
    "Desarrollar modelos de machine learning supervisado y no supervisado",
    "Implementar redes neuronales profundas para visión por computadora y NLP",
    "Diseñar pipelines de datos y arquitecturas de MLOps",
    "Aplicar técnicas de análisis estadístico y visualización de datos",
    "Desarrollar sistemas de IA responsable considerando ética y sesgos algorítmicos"
  ]
  prog.employability_competencies = [
    { "title" => "Pensamiento científico", "description" => "Aplicar el método científico en la validación de modelos de IA." },
    { "title" => "Comunicación de insights", "description" => "Traducir resultados técnicos en recomendaciones accionables." },
    { "title" => "Curiosidad intelectual", "description" => "Explorar continuamente nuevas técnicas y avances en IA." }
  ]
  prog.performance_scopes = [
    "Equipos de Data Science y Analytics",
    "Laboratorios de investigación en IA",
    "Empresas de tecnología y Big Tech",
    "Sector salud y biotecnología",
    "Fintech y trading algorítmico",
    "Industria automotriz y robótica"
  ]
end
puts "✅ Created: #{prog4.name} (#{prog4.code})"

# Programs for org3
prog5 = AcademicProgram.find_or_create_by!(code: "ED-2024") do |prog|
  prog.name = "Educación Digital"
  prog.description = "Formación docente especializada en tecnologías educativas y pedagogía digital."
  prog.organization = org3
  prog.active = true
  prog.graduation_profile = "El docente especializado en Educación Digital integra pedagogía y tecnología para crear experiencias de aprendizaje innovadoras."
  prog.specific_competencies = [
    "Diseñar experiencias de aprendizaje digital aplicando principios de diseño instruccional",
    "Implementar y administrar plataformas de gestión del aprendizaje (LMS)",
    "Crear contenidos educativos multimedia interactivos y accesibles",
    "Evaluar el aprendizaje utilizando herramientas digitales y analíticas educativas",
    "Facilitar comunidades de aprendizaje virtual y trabajo colaborativo en línea"
  ]
  prog.employability_competencies = [
    { "title" => "Adaptabilidad tecnológica", "description" => "Aprender y adoptar rápidamente nuevas herramientas educativas." },
    { "title" => "Empatía digital", "description" => "Comprender las necesidades de estudiantes en entornos virtuales." },
    { "title" => "Creatividad pedagógica", "description" => "Diseñar actividades innovadoras que motiven a los estudiantes." },
    { "title" => "Gestión del aula virtual", "description" => "Moderar espacios de aprendizaje en línea de manera efectiva." }
  ]
  prog.performance_scopes = [
    "Instituciones educativas de todos los niveles",
    "Empresas de e-learning y EdTech",
    "Áreas de capacitación corporativa",
    "Organismos gubernamentales de educación",
    "Consultoría en transformación educativa",
    "Creación de contenidos educativos freelance"
  ]
end
puts "✅ Created: #{prog5.name} (#{prog5.code})"


# Update existing programs with competency data
puts "\n🔄 Updating academic programs with competency data..."
[ prog1, prog2, prog3, prog4, prog5 ].each do |prog|
  prog.save! if prog.changed?
  puts "  ✅ Updated: #{prog.name}"
end

# Create Curriculum Plans
puts "\n📋 Creating curriculum plans..."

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

# Create Modular Certifications and Didactic Units for Plan 1
puts "\n📦 Creating modules and units for Desarrollo de Software..."

mod1 = ModularCertification.find_or_create_by!(curriculum_plan: plan1, position: 1) do |mod|
  mod.name = "Fundamentos de Programación"
  mod.duration_hours = 480
  mod.competencies = "Desarrollar algoritmos y programas básicos utilizando estructuras de control y datos fundamentales."
end
puts "  📦 Module 1: #{mod1.name}"

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "FP-101") do |unit|
  unit.name = "Introducción a la Programación"
  unit.modular_certification = mod1
  unit.capacity_type = :technical
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 1
  unit.capacity_description = "Comprender conceptos básicos de programación, variables, tipos de datos y estructuras de control."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "FP-102") do |unit|
  unit.name = "Algoritmos y Estructuras de Datos"
  unit.modular_certification = mod1
  unit.capacity_type = :technical
  unit.credits = 5
  unit.total_hours = 96
  unit.recommended_semester = 1
  unit.capacity_description = "Diseñar e implementar algoritmos eficientes utilizando estructuras de datos apropiadas."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "FP-103") do |unit|
  unit.name = "Programación Orientada a Objetos"
  unit.modular_certification = mod1
  unit.capacity_type = :technical
  unit.credits = 5
  unit.total_hours = 96
  unit.recommended_semester = 2
  unit.capacity_description = "Aplicar principios de POO: encapsulamiento, herencia, polimorfismo y abstracción."
end

mod2 = ModularCertification.find_or_create_by!(curriculum_plan: plan1, position: 2) do |mod|
  mod.name = "Desarrollo Web Full Stack"
  mod.duration_hours = 640
  mod.competencies = "Diseñar y desarrollar aplicaciones web completas utilizando tecnologías frontend y backend modernas."
end
puts "  📦 Module 2: #{mod2.name}"

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DW-201") do |unit|
  unit.name = "HTML, CSS y JavaScript"
  unit.modular_certification = mod2
  unit.capacity_type = :technical
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 2
  unit.capacity_description = "Crear interfaces web responsivas utilizando HTML5, CSS3 y JavaScript vanilla."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DW-202") do |unit|
  unit.name = "Frameworks Frontend (React/Vue)"
  unit.modular_certification = mod2
  unit.capacity_type = :technical
  unit.credits = 5
  unit.total_hours = 96
  unit.recommended_semester = 3
  unit.capacity_description = "Desarrollar aplicaciones web SPA utilizando frameworks modernos de JavaScript."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DW-203") do |unit|
  unit.name = "Backend con Node.js y Express"
  unit.modular_certification = mod2
  unit.capacity_type = :technical
  unit.credits = 5
  unit.total_hours = 96
  unit.recommended_semester = 3
  unit.capacity_description = "Implementar APIs RESTful y servicios backend escalables con Node.js."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DW-204") do |unit|
  unit.name = "Bases de Datos SQL y NoSQL"
  unit.modular_certification = mod2
  unit.capacity_type = :technical
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 4
  unit.capacity_description = "Diseñar y gestionar bases de datos relacionales y no relacionales."
end


mod3 = ModularCertification.find_or_create_by!(curriculum_plan: plan1, position: 3) do |mod|
  mod.name = "Desarrollo de Aplicaciones Móviles"
  mod.duration_hours = 480
  mod.competencies = "Crear aplicaciones móviles nativas y multiplataforma para iOS y Android."
end
puts "  📦 Module 3: #{mod3.name}"

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DM-301") do |unit|
  unit.name = "Desarrollo Android con Kotlin"
  unit.modular_certification = mod3
  unit.capacity_type = :technical
  unit.credits = 5
  unit.total_hours = 96
  unit.recommended_semester = 4
  unit.capacity_description = "Desarrollar aplicaciones nativas para Android utilizando Kotlin y Android Studio."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DM-302") do |unit|
  unit.name = "Desarrollo iOS con Swift"
  unit.modular_certification = mod3
  unit.capacity_type = :technical
  unit.credits = 5
  unit.total_hours = 96
  unit.recommended_semester = 5
  unit.capacity_description = "Crear aplicaciones nativas para iOS utilizando Swift y Xcode."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DM-303") do |unit|
  unit.name = "React Native / Flutter"
  unit.modular_certification = mod3
  unit.capacity_type = :technical
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 5
  unit.capacity_description = "Desarrollar aplicaciones móviles multiplataforma con frameworks modernos."
end

mod4 = ModularCertification.find_or_create_by!(curriculum_plan: plan1, position: 4) do |mod|
  mod.name = "DevOps y Computación en la Nube"
  mod.duration_hours = 400
  mod.competencies = "Implementar prácticas DevOps y desplegar aplicaciones en plataformas cloud."
end
puts "  📦 Module 4: #{mod4.name}"

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DC-401") do |unit|
  unit.name = "Git y Control de Versiones"
  unit.modular_certification = mod4
  unit.capacity_type = :employability
  unit.credits = 3
  unit.total_hours = 64
  unit.recommended_semester = 2
  unit.capacity_description = "Gestionar código fuente utilizando Git y plataformas de colaboración."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DC-402") do |unit|
  unit.name = "Docker y Contenedores"
  unit.modular_certification = mod4
  unit.capacity_type = :technical
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 5
  unit.capacity_description = "Containerizar aplicaciones y gestionar contenedores con Docker."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DC-403") do |unit|
  unit.name = "CI/CD y Automatización"
  unit.modular_certification = mod4
  unit.capacity_type = :employability
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 6
  unit.capacity_description = "Implementar pipelines de integración y despliegue continuo."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan1, code: "DC-404") do |unit|
  unit.name = "AWS / Azure Cloud Services"
  unit.modular_certification = mod4
  unit.capacity_type = :technical
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 6
  unit.capacity_description = "Desplegar y gestionar aplicaciones en plataformas cloud."
end

# Create Modules and Units for Plan 2 (Ingeniería de Sistemas)
puts "\n📦 Creating modules and units for Ingeniería de Sistemas..."

mod5 = ModularCertification.find_or_create_by!(curriculum_plan: plan2, position: 1) do |mod|
  mod.name = "Fundamentos de Ingeniería de Sistemas"
  mod.duration_hours = 800
  mod.competencies = "Comprender los principios fundamentales de la ingeniería de sistemas y el pensamiento sistémico."
end
puts "  📦 Module 1: #{mod5.name}"

DidacticUnit.find_or_create_by!(curriculum_plan: plan2, code: "IS-101") do |unit|
  unit.name = "Introducción a la Ingeniería de Sistemas"
  unit.modular_certification = mod5
  unit.capacity_type = :employability
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 1
  unit.capacity_description = "Comprender el rol del ingeniero de sistemas en la sociedad moderna."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan2, code: "IS-102") do |unit|
  unit.name = "Matemática Discreta"
  unit.modular_certification = mod5
  unit.capacity_type = :technical
  unit.credits = 5
  unit.total_hours = 96
  unit.recommended_semester = 1
  unit.capacity_description = "Aplicar conceptos de lógica, conjuntos, grafos y teoría de números."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan2, code: "IS-103") do |unit|
  unit.name = "Cálculo I"
  unit.modular_certification = mod5
  unit.capacity_type = :technical
  unit.credits = 5
  unit.total_hours = 96
  unit.recommended_semester = 1
  unit.capacity_description = "Resolver problemas utilizando límites, derivadas e integrales."
end

mod6 = ModularCertification.find_or_create_by!(curriculum_plan: plan2, position: 2) do |mod|
  mod.name = "Arquitectura y Diseño de Software"
  mod.duration_hours = 640
  mod.competencies = "Diseñar arquitecturas de software escalables y mantenibles aplicando patrones de diseño."
end
puts "  📦 Module 2: #{mod6.name}"

DidacticUnit.find_or_create_by!(curriculum_plan: plan2, code: "IS-201") do |unit|
  unit.name = "Patrones de Diseño"
  unit.modular_certification = mod6
  unit.capacity_type = :technical
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 5
  unit.capacity_description = "Aplicar patrones de diseño GoF en soluciones de software."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan2, code: "IS-202") do |unit|
  unit.name = "Arquitecturas de Microservicios"
  unit.modular_certification = mod6
  unit.capacity_type = :technical
  unit.credits = 5
  unit.total_hours = 96
  unit.recommended_semester = 6
  unit.capacity_description = "Diseñar sistemas distribuidos basados en microservicios."
end


# Create Modules and Units for Plan 3 (Educación Digital)
puts "\n📦 Creating modules and units for Educación Digital..."

mod7 = ModularCertification.find_or_create_by!(curriculum_plan: plan3, position: 1) do |mod|
  mod.name = "Pedagogía y Tecnología Educativa"
  mod.duration_hours = 560
  mod.competencies = "Integrar tecnologías digitales en procesos de enseñanza-aprendizaje de manera efectiva."
end
puts "  📦 Module 1: #{mod7.name}"

DidacticUnit.find_or_create_by!(curriculum_plan: plan3, code: "ED-101") do |unit|
  unit.name = "Fundamentos de Pedagogía Digital"
  unit.modular_certification = mod7
  unit.capacity_type = :employability
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 1
  unit.capacity_description = "Comprender teorías del aprendizaje aplicadas al entorno digital."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan3, code: "ED-102") do |unit|
  unit.name = "Herramientas Digitales para la Educación"
  unit.modular_certification = mod7
  unit.capacity_type = :technical
  unit.credits = 4
  unit.total_hours = 80
  unit.recommended_semester = 1
  unit.capacity_description = "Utilizar plataformas LMS y herramientas colaborativas en educación."
end

DidacticUnit.find_or_create_by!(curriculum_plan: plan3, code: "ED-103") do |unit|
  unit.name = "Diseño Instruccional Digital"
  unit.modular_certification = mod7
  unit.capacity_type = :technical
  unit.credits = 5
  unit.total_hours = 96
  unit.recommended_semester = 2
  unit.capacity_description = "Diseñar experiencias de aprendizaje digital efectivas y motivadoras."
end

# ============================================
# TERM DELIVERY SEED DATA
# ============================================

puts "\n📅 Creating academic periods..."

period1_org1 = AcademicPeriod.find_or_create_by!(organization: org1, code: "2026-I") do |period|
  period.name = "Semestre 2026-I"
  period.start_date = Date.new(2026, 3, 1)
  period.end_date = Date.new(2026, 7, 31)
  period.status = :active
  period.description = "Primer semestre académico 2026"
end
puts "  ✅ Created: #{period1_org1.name} (#{period1_org1.code}) - #{period1_org1.status}"

period2_org1 = AcademicPeriod.find_or_create_by!(organization: org1, code: "2025-II") do |period|
  period.name = "Semestre 2025-II"
  period.start_date = Date.new(2025, 8, 1)
  period.end_date = Date.new(2025, 12, 20)
  period.status = :finished
  period.description = "Segundo semestre académico 2025"
end
puts "  ✅ Created: #{period2_org1.name} (#{period2_org1.code}) - #{period2_org1.status}"

period3_org1 = AcademicPeriod.find_or_create_by!(organization: org1, code: "2026-II") do |period|
  period.name = "Semestre 2026-II"
  period.start_date = Date.new(2026, 8, 1)
  period.end_date = Date.new(2026, 12, 20)
  period.status = :planned
  period.description = "Segundo semestre académico 2026 (planificado)"
end
puts "  ✅ Created: #{period3_org1.name} (#{period3_org1.code}) - #{period3_org1.status}"

period1_org2 = AcademicPeriod.find_or_create_by!(organization: org2, code: "2026-1") do |period|
  period.name = "Ciclo Académico 2026-1"
  period.start_date = Date.new(2026, 3, 15)
  period.end_date = Date.new(2026, 7, 15)
  period.status = :active
  period.description = "Primer ciclo académico universitario 2026"
end
puts "  ✅ Created: #{period1_org2.name} (#{period1_org2.code}) - #{period1_org2.status}"

period2_org2 = AcademicPeriod.find_or_create_by!(organization: org2, code: "2025-2") do |period|
  period.name = "Ciclo Académico 2025-2"
  period.start_date = Date.new(2025, 8, 15)
  period.end_date = Date.new(2025, 12, 15)
  period.status = :finished
  period.description = "Segundo ciclo académico universitario 2025"
end
puts "  ✅ Created: #{period2_org2.name} (#{period2_org2.code}) - #{period2_org2.status}"

period1_org3 = AcademicPeriod.find_or_create_by!(organization: org3, code: "2026-A") do |period|
  period.name = "Periodo Académico 2026-A"
  period.start_date = Date.new(2026, 3, 1)
  period.end_date = Date.new(2026, 6, 30)
  period.status = :active
  period.description = "Primer periodo académico 2026"
end
puts "  ✅ Created: #{period1_org3.name} (#{period1_org3.code}) - #{period1_org3.status}"

puts "\n📚 Creating course offerings..."

units_plan1 = DidacticUnit.where(curriculum_plan: plan1)
units_plan2 = DidacticUnit.where(curriculum_plan: plan2)
units_plan3 = DidacticUnit.where(curriculum_plan: plan3)

# Course Offerings for period1_org1
if units_plan1.any?
  unit_fp101 = units_plan1.find_by(code: "FP-101")
  if unit_fp101
    CourseOffering.find_or_create_by!(academic_period: period1_org1, didactic_unit: unit_fp101, section_code: "A") do |o|
      o.capacity = 30
      o.modality = :in_person
    end
    puts "    ✅ #{unit_fp101.code}-A"

    CourseOffering.find_or_create_by!(academic_period: period1_org1, didactic_unit: unit_fp101, section_code: "B") do |o|
      o.capacity = 25
      o.modality = :hybrid
    end
    puts "    ✅ #{unit_fp101.code}-B"
  end

  unit_fp102 = units_plan1.find_by(code: "FP-102")
  if unit_fp102
    CourseOffering.find_or_create_by!(academic_period: period1_org1, didactic_unit: unit_fp102, section_code: "A") do |o|
      o.capacity = 28
      o.modality = :in_person
    end
    puts "    ✅ #{unit_fp102.code}-A"
  end

  unit_fp103 = units_plan1.find_by(code: "FP-103")
  if unit_fp103
    CourseOffering.find_or_create_by!(academic_period: period1_org1, didactic_unit: unit_fp103, section_code: "A") do |o|
      o.capacity = 30
      o.modality = :in_person
    end
    puts "    ✅ #{unit_fp103.code}-A"

    CourseOffering.find_or_create_by!(academic_period: period1_org1, didactic_unit: unit_fp103, section_code: "B") do |o|
      o.capacity = 40
      o.modality = :virtual
    end
    puts "    ✅ #{unit_fp103.code}-B"
  end

  unit_dw201 = units_plan1.find_by(code: "DW-201")
  if unit_dw201
    CourseOffering.find_or_create_by!(academic_period: period1_org1, didactic_unit: unit_dw201, section_code: "A") do |o|
      o.capacity = 35
      o.modality = :hybrid
    end
    puts "    ✅ #{unit_dw201.code}-A"
  end

  unit_dc401 = units_plan1.find_by(code: "DC-401")
  if unit_dc401
    CourseOffering.find_or_create_by!(academic_period: period1_org1, didactic_unit: unit_dc401, section_code: "A") do |o|
      o.capacity = 40
      o.modality = :virtual
    end
    puts "    ✅ #{unit_dc401.code}-A"
  end
end


# Course Offerings for period1_org2
if units_plan2.any?
  unit_is101 = units_plan2.find_by(code: "IS-101")
  if unit_is101
    CourseOffering.find_or_create_by!(academic_period: period1_org2, didactic_unit: unit_is101, section_code: "01") do |o|
      o.capacity = 50
      o.modality = :in_person
    end
    puts "    ✅ #{unit_is101.code}-01"

    CourseOffering.find_or_create_by!(academic_period: period1_org2, didactic_unit: unit_is101, section_code: "02") do |o|
      o.capacity = 50
      o.modality = :in_person
    end
    puts "    ✅ #{unit_is101.code}-02"
  end

  unit_is102 = units_plan2.find_by(code: "IS-102")
  if unit_is102
    CourseOffering.find_or_create_by!(academic_period: period1_org2, didactic_unit: unit_is102, section_code: "01") do |o|
      o.capacity = 45
      o.modality = :in_person
    end
    puts "    ✅ #{unit_is102.code}-01"
  end

  unit_is201 = units_plan2.find_by(code: "IS-201")
  if unit_is201
    CourseOffering.find_or_create_by!(academic_period: period1_org2, didactic_unit: unit_is201, section_code: "01") do |o|
      o.capacity = 35
      o.modality = :hybrid
    end
    puts "    ✅ #{unit_is201.code}-01"
  end
end

# Course Offerings for period1_org3
if units_plan3.any?
  unit_ed101 = units_plan3.find_by(code: "ED-101")
  if unit_ed101
    CourseOffering.find_or_create_by!(academic_period: period1_org3, didactic_unit: unit_ed101, section_code: "A") do |o|
      o.capacity = 30
      o.modality = :hybrid
    end
    puts "    ✅ #{unit_ed101.code}-A"
  end

  unit_ed102 = units_plan3.find_by(code: "ED-102")
  if unit_ed102
    CourseOffering.find_or_create_by!(academic_period: period1_org3, didactic_unit: unit_ed102, section_code: "A") do |o|
      o.capacity = 25
      o.modality = :virtual
    end
    puts "    ✅ #{unit_ed102.code}-A"
  end

  unit_ed103 = units_plan3.find_by(code: "ED-103")
  if unit_ed103
    CourseOffering.find_or_create_by!(academic_period: period1_org3, didactic_unit: unit_ed103, section_code: "A") do |o|
      o.capacity = 28
      o.modality = :in_person
    end
    puts "    ✅ #{unit_ed103.code}-A"
  end
end

puts "\n👨‍🏫 Creating teacher users and teaching assignments..."

teacher1 = User.find_or_initialize_by(email: "profesor.garcia@aurora16.com")
if teacher1.new_record?
  teacher1.password = "password123"
  teacher1.password_confirmation = "password123"
  teacher1.admin = false
  teacher1.skip_confirmation!
  teacher1.save!
  puts "  ✅ Teacher created: #{teacher1.email}"
else
  puts "  ✅ Teacher already exists: #{teacher1.email}"
end

teacher2 = User.find_or_initialize_by(email: "profesor.martinez@aurora16.com")
if teacher2.new_record?
  teacher2.password = "password123"
  teacher2.password_confirmation = "password123"
  teacher2.admin = false
  teacher2.skip_confirmation!
  teacher2.save!
  puts "  ✅ Teacher created: #{teacher2.email}"
else
  puts "  ✅ Teacher already exists: #{teacher2.email}"
end

teacher3 = User.find_or_initialize_by(email: "profesor.lopez@aurora16.com")
if teacher3.new_record?
  teacher3.password = "password123"
  teacher3.password_confirmation = "password123"
  teacher3.admin = false
  teacher3.skip_confirmation!
  teacher3.save!
  puts "  ✅ Teacher created: #{teacher3.email}"
else
  puts "  ✅ Teacher already exists: #{teacher3.email}"
end

teacher4 = User.find_or_initialize_by(email: "profesor.rodriguez@aurora16.com")
if teacher4.new_record?
  teacher4.password = "password123"
  teacher4.password_confirmation = "password123"
  teacher4.admin = false
  teacher4.skip_confirmation!
  teacher4.save!
  puts "  ✅ Teacher created: #{teacher4.email}"
else
  puts "  ✅ Teacher already exists: #{teacher4.email}"
end

puts "\n  📝 Assigning teachers to course offerings..."

offerings_org1 = CourseOffering.joins(:academic_period).where(academic_periods: { id: period1_org1.id })
offerings_org1.each_with_index do |offering, index|
  next if index.even? && index > 2
  teacher = [ teacher1, teacher2, teacher3, teacher4 ][index % 4]
  assignment = TeachingAssignment.find_or_initialize_by(course_offering: offering)
  if assignment.new_record?
    assignment.user = teacher
    assignment.assigned_at = Time.current
    assignment.save!
    puts "    ✅ #{offering.full_code} → #{teacher.email}"
  end
end

offerings_org2 = CourseOffering.joins(:academic_period).where(academic_periods: { id: period1_org2.id })
offerings_org2.limit(2).each_with_index do |offering, index|
  teacher = [ teacher3, teacher4 ][index % 2]
  assignment = TeachingAssignment.find_or_initialize_by(course_offering: offering)
  if assignment.new_record?
    assignment.user = teacher
    assignment.assigned_at = Time.current
    assignment.save!
    puts "    ✅ #{offering.full_code} → #{teacher.email}"
  end
end

offerings_org3 = CourseOffering.joins(:academic_period).where(academic_periods: { id: period1_org3.id })
if offerings_org3.any?
  offering = offerings_org3.first
  assignment = TeachingAssignment.find_or_initialize_by(course_offering: offering)
  if assignment.new_record?
    assignment.user = teacher1
    assignment.assigned_at = Time.current
    assignment.save!
    puts "    ✅ #{offering.full_code} → #{teacher1.email}"
  end
end

# ============================================
# DISEÑO Y PROGRAMACIÓN WEB - INSTITUTO AURORA
# ============================================

puts "\n🎨 Creating Diseño y Programación Web program..."

prog_dpw = AcademicProgram.find_or_create_by!(code: "DPW-2024") do |prog|
  prog.name = "Diseño y Programación Web"
  prog.description = "Programa profesional técnico en diseño y desarrollo de sitios web responsivos con tecnologías modernas."
  prog.organization = org1
  prog.active = true
  prog.graduation_profile = "El egresado del programa de Diseño y Programación Web es un profesional técnico competente en el diseño, maquetación e implementación de sitios web responsivos y aplicaciones web modernas."
  prog.specific_competencies = [
    "Diseñar interfaces web responsivas utilizando HTML5, CSS3 y frameworks de frontend",
    "Desarrollar sitios web interactivos aplicando principios de UX/UI",
    "Implementar sistemas de información web siguiendo estándares internacionales de TI",
    "Aplicar buenas prácticas de programación y políticas de seguridad",
    "Gestionar proyectos de desarrollo web utilizando metodologías ágiles"
  ]
  prog.employability_competencies = [
    { "title" => "Comunicación visual", "description" => "Comunicar ideas de diseño de manera clara y efectiva." },
    { "title" => "Trabajo colaborativo", "description" => "Colaborar eficientemente en equipos de desarrollo web." },
    { "title" => "Creatividad", "description" => "Proponer soluciones de diseño innovadoras y funcionales." },
    { "title" => "Adaptabilidad tecnológica", "description" => "Mantenerse actualizado en frameworks y tendencias web." }
  ]
  prog.performance_scopes = [
    "Agencias de diseño y desarrollo web",
    "Empresas de marketing digital",
    "Áreas de TI y comunicaciones de empresas",
    "Startups y emprendimientos digitales",
    "Freelance y trabajo remoto"
  ]
end
puts "✅ Created: #{prog_dpw.name} (#{prog_dpw.code})"

puts "\n📋 Creating curriculum plan for Diseño y Programación Web..."

plan_dpw = CurriculumPlan.find_or_create_by!(name: "Plan Curricular 2024 - Diseño y Programación Web") do |plan|
  plan.academic_program = prog_dpw
  plan.duration_years = 3
  plan.total_credits = 120
  plan.active_from = Date.new(2024, 3, 1)
  plan.active_until = Date.new(2027, 12, 31)
  plan.active = true
  plan.approved_by = "Consejo Directivo IST Aurora"
  plan.approval_date = Date.new(2024, 2, 15)
end
puts "✅ Created: #{plan_dpw.name}"

puts "\n📦 Creating module: Construcción de Sistemas de Información y Manejo de TICs..."

mod_construccion_tics = ModularCertification.find_or_create_by!(curriculum_plan: plan_dpw, position: 1) do |mod|
  mod.name = "Construcción de Sistemas de Información y Manejo de TICs"
  mod.duration_hours = 480
  mod.competencies = "Desarrollar la construcción de programas de los sistemas de información, de acuerdo con el diseño funcional, estándares internacionales de TI, buenas prácticas de programación y políticas de seguridad de la organización."
end
puts "  📦 Module 1: #{mod_construccion_tics.name}"

puts "\n📖 Creating didactic unit: Maquetación y Diseño Web..."

unit_maquetacion = DidacticUnit.find_or_create_by!(curriculum_plan: plan_dpw, code: "MDW-101") do |unit|
  unit.name = "Maquetación y Diseño Web"
  unit.modular_certification = mod_construccion_tics
  unit.capacity_type = :technical
  unit.theoretical_credits = 2
  unit.practical_credits = 2
  unit.theoretical_hours = 32
  unit.practical_hours = 64
  unit.recommended_semester = 2
  unit.capacity_description = "Construir sitios web responsivos utilizando plantillas y componentes de un framework de desarrollo front-end."
  unit.indicators = [
    {
      "description" => "Creación de páginas web utilizando HTML5 y Bootstrap de manera correcta.",
      "contents" => "Introducción a HTML5: estructura básica, etiquetas semánticas, formularios. Introducción a Bootstrap: sistema de grillas, clases utilitarias, configuración inicial."
    },
    {
      "description" => "Organiza y estructura el contenido de una página web utilizando HTML5 y Bootstrap de manera correcta.",
      "contents" => "Estructura semántica HTML5: header, nav, main, section, article, aside, footer. Sistema de grillas Bootstrap: containers, rows, columns, breakpoints responsivos."
    },
    {
      "description" => "Utiliza elementos de Bootstrap para el diseño web de manera profesional.",
      "contents" => "Tipografía y colores en Bootstrap. Tablas responsivas. Imágenes y figuras. Utilidades de espaciado, display y flexbox. Formularios y validación."
    },
    {
      "description" => "Utiliza componentes de Bootstrap para el diseño web de manera profesional.",
      "contents" => "Componentes de navegación: navbar, breadcrumbs, pagination. Componentes de contenido: cards, carousel, accordion, modals. Componentes de feedback: alerts, toasts, progress bars, spinners."
    },
    {
      "description" => "Implementa la interactividad del usuario con el sitio web utilizando el framework de desarrollo de manera correcta.",
      "contents" => "JavaScript y Bootstrap: inicialización de componentes, eventos. Interactividad con modals, tooltips, popovers, collapse. Validación de formularios con JavaScript. Integración con APIs y fetch para contenido dinámico."
    }
  ]
end
puts "  ✅ Created: #{unit_maquetacion.name} (#{unit_maquetacion.code})"
puts "     - Créditos: #{unit_maquetacion.credits} (#{unit_maquetacion.theoretical_credits}T + #{unit_maquetacion.practical_credits}P)"
puts "     - Horas: #{unit_maquetacion.total_hours} (#{unit_maquetacion.theoretical_hours}T + #{unit_maquetacion.practical_hours}P)"
puts "     - Indicadores de logro: #{unit_maquetacion.indicators.count}"

puts "\n📅 Creating academic period 2025-II for Diseño y Programación Web..."

period_dpw_2025_ii = AcademicPeriod.find_or_create_by!(organization: org1, code: "2025-II-DPW") do |period|
  period.name = "Periodo Lectivo 2025-II"
  period.start_date = Date.new(2025, 8, 25)
  period.end_date = Date.new(2025, 12, 26)
  period.status = :active
  period.description = "Periodo Lectivo 2025-II - Periodo Académico II"
end
puts "  ✅ Created: #{period_dpw_2025_ii.name} (#{period_dpw_2025_ii.code})"

puts "\n📚 Creating course offering for Maquetación y Diseño Web..."

offering_maquetacion = CourseOffering.find_or_create_by!(
  academic_period: period_dpw_2025_ii,
  didactic_unit: unit_maquetacion,
  section_code: "A"
) do |o|
  o.capacity = 30
  o.modality = :in_person
end
puts "  ✅ Created: #{offering_maquetacion.full_code}"

puts "\n✅ Seed data created successfully!"
puts "\n📊 Summary:"
puts "  - #{User.count} users (#{User.admins.count} admins, #{User.non_admins.count} regular)"
puts "  - #{Organization.count} organizations"
puts "  - #{AcademicProgram.count} academic programs"
puts "  - #{CurriculumPlan.count} curriculum plans"
puts "  - #{ModularCertification.count} modular certifications"
puts "  - #{DidacticUnit.count} didactic units"
puts "  - #{AcademicPeriod.count} academic periods"
puts "  - #{CourseOffering.count} course offerings"
puts "  - #{TeachingAssignment.count} teaching assignments"
puts "\n🎉 Done!"

# Create sample payments for regular user
puts "\n💰 Creating sample payments..."
if regular_user.persisted?
  # Update user with subscription fields
  regular_user.update!(
    active_courses_limit: 3,
    access_expires_at: 3.months.from_now
  )

  # Create some payment records
  [
    { amount: 150.00, payment_method: "yape", payment_date: 2.months.ago, notes: "Pago inicial - 3 meses" },
    { amount: 150.00, payment_method: "efectivo", payment_date: 1.month.ago, notes: "Renovación mensual" },
    { amount: 150.00, payment_method: "transferencia", payment_date: Date.current, notes: "Pago del mes actual" }
  ].each do |payment_data|
    payment = regular_user.payments.find_or_initialize_by(
      payment_date: payment_data[:payment_date]
    )
    if payment.new_record?
      payment.assign_attributes(payment_data)
      payment.save!
      puts "  ✅ Payment created: #{payment.formatted_amount} on #{payment.payment_date}"
    end
  end

  puts "✅ Sample payments created for #{regular_user.email}"
  puts "  - Active courses limit: #{regular_user.active_courses_limit}"
  puts "  - Access expires: #{regular_user.access_expires_at}"
  puts "  - Total payments: #{regular_user.payments.count}"
end
