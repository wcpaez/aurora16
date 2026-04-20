# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SyllabusServices::Prompts, type: :service do
  let(:organization) { create(:organization, name: "Instituto Superior Tecnológico") }
  let(:academic_program) { create(:academic_program, organization: organization, name: "Desarrollo de Software") }
  let(:curriculum_plan) { create(:curriculum_plan, academic_program: academic_program) }
  let(:modular_certification) { create(:modular_certification, curriculum_plan: curriculum_plan, name: "Desarrollo Web") }
  let(:didactic_unit) do
    create(:didactic_unit,
           curriculum_plan: curriculum_plan,
           modular_certification: modular_certification,
           name: "Programación Web Avanzada",
           capacity_description: "Desarrollar aplicaciones web modernas",
           indicators: [
             {
               "description" => "Implementa componentes reactivos",
               "contents" => "React, Hooks, State Management"
             },
             {
               "description" => "Desarrolla APIs RESTful",
               "contents" => "Node.js, Express, MongoDB"
             }
           ])
  end
  let(:academic_period) { create(:academic_period, organization: organization, status: :active) }
  let(:course_offering) { create(:course_offering, didactic_unit: didactic_unit, academic_period: academic_period) }
  let(:user) { create(:user) }
  let(:teaching_assignment) { create(:teaching_assignment, course_offering: course_offering, user: user) }
  let(:syllabus) { create(:syllabus, teaching_assignment: teaching_assignment) }
  let(:prompts) { described_class.new(syllabus) }

  describe '#didactic_sequence' do
    let(:syllabus_week) do
      SyllabusWeek.create!(
        syllabus: syllabus,
        week_number: 5,
        start_date: Date.current,
        end_date: Date.current + 7.days,
        learning_session: "Actividad 05: Implementación de componentes React",
        capacity_indicator: "Implementa componentes reactivos con hooks",
        session_indicators: "Crea componentes funcionales usando useState y useEffect",
        content_description: "Hooks de React - useState - useEffect - Custom Hooks"
      )
    end

    let(:prompt) { prompts.didactic_sequence(syllabus_week) }

    context 'when generating prompt for didactic sequence' do
      it 'includes academic program information' do
        expect(prompt).to include("Programa de estudios: #{academic_program.name}")
      end

      it 'includes modular certification information' do
        expect(prompt).to include("Módulo formativo: #{modular_certification.name}")
      end

      it 'includes didactic unit information' do
        expect(prompt).to include("Unidad didáctica: #{didactic_unit.name}")
      end

      it 'includes capacity description' do
        expect(prompt).to include("Capacidad: #{didactic_unit.capacity_description}")
      end

      it 'includes week number' do
        expect(prompt).to include("Semana #{syllabus_week.week_number}")
      end

      it 'includes learning session title' do
        expect(prompt).to include(syllabus_week.learning_session)
      end

      it 'includes capacity indicator' do
        expect(prompt).to include("Indicador de capacidad: #{syllabus_week.capacity_indicator}")
      end

      it 'includes session indicators' do
        expect(prompt).to include("Indicadores de sesión: #{syllabus_week.session_indicators}")
      end

      it 'includes content description' do
        expect(prompt).to include("Descripción de contenido: #{syllabus_week.content_description}")
      end

      it 'includes unit indicators with contents' do
        expect(prompt).to include("INDICADORES DE LOGRO DE LA UNIDAD:")
        expect(prompt).to include("Indicador 1: Implementa componentes reactivos")
        expect(prompt).to include("Contenidos: React, Hooks, State Management")
        expect(prompt).to include("Indicador 2: Desarrolla APIs RESTful")
        expect(prompt).to include("Contenidos: Node.js, Express, MongoDB")
      end
    end

    context 'pedagogical instructions for INICIO moment' do
      it 'includes instruction for motivation' do
        expect(prompt).to include("En INICIO incluye motivación")
      end

      it 'includes instruction for prior knowledge recovery' do
        expect(prompt).to include("recuperación de saberes previos")
      end

      it 'includes instruction for cognitive conflict' do
        expect(prompt).to include("conflicto cognitivo")
      end
    end

    context 'pedagogical instructions for PROCESO moment' do
      it 'includes instruction for knowledge construction' do
        expect(prompt).to include("En PROCESO incluye construcción del aprendizaje")
      end

      it 'includes instruction for activity development' do
        expect(prompt).to include("desarrollo de actividades")
      end

      it 'includes instruction for teacher accompaniment' do
        expect(prompt).to include("acompañamiento docente")
      end
    end

    context 'pedagogical instructions for CIERRE moment' do
      it 'includes instruction for reflection' do
        expect(prompt).to include("En CIERRE incluye reflexión")
      end

      it 'includes instruction for metacognition' do
        expect(prompt).to include("metacognición")
      end

      it 'includes instruction for learning synthesis' do
        expect(prompt).to include("síntesis del aprendizaje")
      end
    end

    context 'table structure instructions' do
      it 'specifies three pedagogical moments' do
        expect(prompt).to include("Debe incluir siempre estos 3 momentos:")
        expect(prompt).to include("- INICIO")
        expect(prompt).to include("- PROCESO")
        expect(prompt).to include("- CIERRE")
      end

      it 'specifies four columns' do
        expect(prompt).to include("La tabla debe tener estas columnas:")
        expect(prompt).to include("1. MOMENTOS")
        expect(prompt).to include("2. ESTRATEGIAS DE ENSEÑANZA – APRENDIZAJE")
        expect(prompt).to include("3. RECURSOS / HERRAMIENTAS")
        expect(prompt).to include("4. TIEMPO")
      end

      it 'includes HTML table format with Tailwind classes' do
        expect(prompt).to include('<table class="w-full border-collapse border border-neutral-300">')
        expect(prompt).to include('class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold"')
        expect(prompt).to include('class="border border-neutral-300 px-3 py-2 bg-neutral-50 font-semibold"')
      end

      it 'includes table header structure' do
        expect(prompt).to include("<thead>")
        expect(prompt).to include("<th")
        expect(prompt).to include("MOMENTOS</th>")
        expect(prompt).to include("ESTRATEGIAS DE ENSEÑANZA – APRENDIZAJE</th>")
        expect(prompt).to include("RECURSOS / HERRAMIENTAS</th>")
        expect(prompt).to include("TIEMPO</th>")
      end

      it 'includes table body structure with three moments' do
        expect(prompt).to include("<tbody>")
        expect(prompt).to include("<td")
        expect(prompt).to include("INICIO</td>")
        expect(prompt).to include("PROCESO</td>")
        expect(prompt).to include("CIERRE</td>")
      end
    end

    context 'output format instructions' do
      it 'instructs to return only HTML table' do
        expect(prompt).to include("Devuelve solo una tabla HTML simple")
        expect(prompt).to include("Genera ÚNICAMENTE la tabla HTML, sin texto adicional")
      end

      it 'instructs not to include evaluation activities' do
        expect(prompt).to include("No generes actividades de evaluación ni lista de cotejo")
      end

      it 'instructs not to add text outside the table' do
        expect(prompt).to include("No agregues texto fuera de la tabla")
      end

      it 'instructs to use pedagogical tone' do
        expect(prompt).to include("Usa tono pedagógico, claro y operativo")
      end

      it 'instructs to base on syllabus context' do
        expect(prompt).to include("Basa la respuesta principalmente en el propósito de aprendizaje, competencias, capacidades")
      end
    end

    context 'when didactic unit has no indicators' do
      let(:didactic_unit_without_indicators) do
        create(:didactic_unit,
               curriculum_plan: curriculum_plan,
               modular_certification: modular_certification,
               name: "Unidad sin indicadores",
               indicators: [])
      end
      let(:course_offering_without_indicators) do
        create(:course_offering, didactic_unit: didactic_unit_without_indicators, academic_period: academic_period)
      end
      let(:teaching_assignment_without_indicators) do
        create(:teaching_assignment, course_offering: course_offering_without_indicators, user: user)
      end
      let(:syllabus_without_indicators) do
        create(:syllabus, teaching_assignment: teaching_assignment_without_indicators)
      end
      let(:prompts_without_indicators) { described_class.new(syllabus_without_indicators) }
      let(:prompt_without_indicators) { prompts_without_indicators.didactic_sequence(syllabus_week) }

      it 'includes fallback message for missing indicators' do
        expect(prompt_without_indicators).to include("No hay indicadores de logro definidos para esta unidad didáctica")
      end
    end

    context 'when week has minimal information' do
      let(:minimal_week) do
        SyllabusWeek.create!(
          syllabus: syllabus,
          week_number: 1,
          start_date: Date.current,
          end_date: Date.current + 7.days,
          learning_session: "Actividad 01: Introducción",
          capacity_indicator: "Conoce los fundamentos",
          session_indicators: "Identifica conceptos básicos",
          content_description: "Conceptos básicos"
        )
      end

      it 'generates valid prompt with minimal data' do
        minimal_prompt = prompts.didactic_sequence(minimal_week)

        expect(minimal_prompt).to include("Semana 1")
        expect(minimal_prompt).to include("Actividad 01: Introducción")
        expect(minimal_prompt).to include("Conoce los fundamentos")
        expect(minimal_prompt).to include("Identifica conceptos básicos")
        expect(minimal_prompt).to include("Conceptos básicos")
      end
    end
  end

  describe '#evaluation_activities' do
    let(:syllabus_week) do
      SyllabusWeek.create!(
        syllabus: syllabus,
        week_number: 7,
        start_date: Date.current,
        end_date: Date.current + 7.days,
        learning_session: "Actividad 07: Evaluación de componentes React",
        capacity_indicator: "Implementa componentes reactivos con hooks",
        session_indicators: "Evalúa componentes funcionales usando useState y useEffect",
        content_description: "Testing de Hooks - React Testing Library - Jest",
        evaluation_instrument: "Rúbrica"
      )
    end

    let(:prompt) { prompts.evaluation_activities(syllabus_week) }

    context 'when generating prompt for evaluation activities' do
      it 'includes academic program information' do
        expect(prompt).to include("Programa de estudios: #{academic_program.name}")
      end

      it 'includes modular certification information' do
        expect(prompt).to include("Módulo formativo: #{modular_certification.name}")
      end

      it 'includes didactic unit information' do
        expect(prompt).to include("Unidad didáctica: #{didactic_unit.name}")
      end

      it 'includes capacity description' do
        expect(prompt).to include("Capacidad: #{didactic_unit.capacity_description}")
      end

      it 'includes capacity type label' do
        expect(prompt).to include("Tipo de capacidad:")
      end

      it 'includes week learning session' do
        expect(prompt).to include("Semana #{syllabus_week.week_number}")
        expect(prompt).to include(syllabus_week.learning_session)
      end

      it 'includes capacity indicator' do
        expect(prompt).to include("Indicador de capacidad: #{syllabus_week.capacity_indicator}")
      end

      it 'includes session indicators' do
        expect(prompt).to include("Indicadores de sesión: #{syllabus_week.session_indicators}")
      end

      it 'includes content description' do
        expect(prompt).to include("Descripción de contenido: #{syllabus_week.content_description}")
      end

      it 'includes evaluation instrument suggested by the week' do
        expect(prompt).to include("Instrumento de evaluación sugerido: #{syllabus_week.evaluation_instrument}")
      end

      it 'includes unit indicators with contents' do
        expect(prompt).to include("INDICADORES DE LOGRO DE LA UNIDAD:")
        expect(prompt).to include("Indicador 1: Implementa componentes reactivos")
        expect(prompt).to include("Contenidos: React, Hooks, State Management")
        expect(prompt).to include("Indicador 2: Desarrolla APIs RESTful")
        expect(prompt).to include("Contenidos: Node.js, Express, MongoDB")
      end
    end

    context 'table structure instructions' do
      it 'specifies five columns' do
        expect(prompt).to include("La tabla debe tener exactamente estas 5 columnas:")
        expect(prompt).to include("1. INDICADOR DE LOGRO")
        expect(prompt).to include("2. TÉCNICAS")
        expect(prompt).to include("3. INSTRUMENTOS")
        expect(prompt).to include("4. PESO/PORCENTAJE")
        expect(prompt).to include("5. MOMENTO")
      end

      it 'instructs between 2 and 5 evaluation activities' do
        expect(prompt).to include("Genera entre 2 y 5 actividades de evaluación")
      end

      it 'instructs percentages must sum 100%' do
        expect(prompt).to include("Los porcentajes deben sumar 100% en total")
      end

      it 'specifies pedagogical moments' do
        expect(prompt).to include("Los momentos deben ser: INICIO, PROCESO, o CIERRE")
      end

      it 'includes HTML table format with Tailwind classes' do
        expect(prompt).to include('<table class="w-full border-collapse border border-neutral-300">')
        expect(prompt).to include('class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold"')
      end

      it 'includes table header with the five column titles' do
        expect(prompt).to include("<thead>")
        expect(prompt).to include("INDICADOR DE LOGRO</th>")
        expect(prompt).to include("TÉCNICAS</th>")
        expect(prompt).to include("INSTRUMENTOS</th>")
        expect(prompt).to include("PESO/PORCENTAJE</th>")
        expect(prompt).to include("MOMENTO</th>")
      end
    end

    context 'output format instructions' do
      it 'instructs to return only HTML table' do
        expect(prompt).to include("Devuelve solo una tabla HTML simple")
        expect(prompt).to include("Genera ÚNICAMENTE la tabla HTML, sin texto adicional")
      end

      it 'instructs not to add text outside the table' do
        expect(prompt).to include("No agregues texto fuera de la tabla")
      end

      it 'instructs to use pedagogical tone' do
        expect(prompt).to include("Usa tono pedagógico, claro y operativo")
      end

      it 'instructs to base response on syllabus indicators and contents' do
        expect(prompt).to include("Basa la respuesta principalmente en los indicadores de logro, capacidades y contenidos del sílabo")
      end
    end

    context 'when didactic unit has no indicators' do
      let(:didactic_unit_without_indicators) do
        create(:didactic_unit,
               curriculum_plan: curriculum_plan,
               modular_certification: modular_certification,
               name: "Unidad sin indicadores",
               indicators: [])
      end
      let(:course_offering_without_indicators) do
        create(:course_offering, didactic_unit: didactic_unit_without_indicators, academic_period: academic_period)
      end
      let(:teaching_assignment_without_indicators) do
        create(:teaching_assignment, course_offering: course_offering_without_indicators, user: user)
      end
      let(:syllabus_without_indicators) do
        create(:syllabus, teaching_assignment: teaching_assignment_without_indicators)
      end
      let(:prompts_without_indicators) { described_class.new(syllabus_without_indicators) }
      let(:prompt_without_indicators) { prompts_without_indicators.evaluation_activities(syllabus_week) }

      it 'includes fallback message for missing indicators' do
        expect(prompt_without_indicators).to include("No hay indicadores de logro definidos para esta unidad didáctica")
      end
    end
  end

  describe '#checklist' do
    let(:syllabus_week) do
      SyllabusWeek.create!(
        syllabus: syllabus,
        week_number: 9,
        start_date: Date.current,
        end_date: Date.current + 7.days,
        learning_session: "Actividad 09: Evaluación con lista de cotejo",
        capacity_indicator: "Implementa componentes reactivos con hooks",
        session_indicators: "Aplica criterios observables en la evaluación de componentes",
        content_description: "Criterios de evaluación - Observación - Verificación"
      )
    end

    let(:didactic_sequence_content) do
      "<table><tr><td>INICIO</td><td>Motivación con caso real</td></tr></table>"
    end

    let(:evaluation_activities_content) do
      "<table><tr><td>Demostración</td><td>Lista de cotejo</td><td>50%</td></tr></table>"
    end

    let(:prompt) do
      prompts.checklist(
        syllabus_week,
        didactic_sequence_content: didactic_sequence_content,
        evaluation_activities_content: evaluation_activities_content
      )
    end

    context 'syllabus context' do
      it 'includes academic program information' do
        expect(prompt).to include("Programa de estudios: #{academic_program.name}")
      end

      it 'includes modular certification information' do
        expect(prompt).to include("Módulo formativo: #{modular_certification.name}")
      end

      it 'includes didactic unit information' do
        expect(prompt).to include("Unidad didáctica: #{didactic_unit.name}")
      end

      it 'includes capacity description' do
        expect(prompt).to include("Capacidad: #{didactic_unit.capacity_description}")
      end

      it 'includes capacity type label' do
        expect(prompt).to include("Tipo de capacidad:")
      end

      it 'includes week learning session' do
        expect(prompt).to include("Semana #{syllabus_week.week_number}")
        expect(prompt).to include(syllabus_week.learning_session)
      end

      it 'includes capacity indicator' do
        expect(prompt).to include("Indicador de capacidad: #{syllabus_week.capacity_indicator}")
      end

      it 'includes session indicators' do
        expect(prompt).to include("Indicadores de sesión: #{syllabus_week.session_indicators}")
      end

      it 'includes content description' do
        expect(prompt).to include("Descripción de contenido: #{syllabus_week.content_description}")
      end

      it 'includes unit indicators of logro' do
        expect(prompt).to include("INDICADORES DE LOGRO DE LA UNIDAD:")
        expect(prompt).to include("Indicador 1: Implementa componentes reactivos")
        expect(prompt).to include("Indicador 2: Desarrolla APIs RESTful")
      end
    end

    context 'previous sections context' do
      it 'includes didactic sequence content when available' do
        expect(prompt).to include("SECUENCIA DIDÁCTICA YA GENERADA:")
        expect(prompt).to include(didactic_sequence_content)
      end

      it 'includes evaluation activities content when available' do
        expect(prompt).to include("ACTIVIDADES DE EVALUACIÓN YA GENERADAS:")
        expect(prompt).to include(evaluation_activities_content)
      end

      it 'omits didactic sequence context when blank' do
        prompt_without_didactic = prompts.checklist(
          syllabus_week,
          didactic_sequence_content: nil,
          evaluation_activities_content: evaluation_activities_content
        )
        expect(prompt_without_didactic).not_to include("SECUENCIA DIDÁCTICA YA GENERADA:")
        expect(prompt_without_didactic).to include("ACTIVIDADES DE EVALUACIÓN YA GENERADAS:")
      end

      it 'omits evaluation activities context when blank' do
        prompt_without_activities = prompts.checklist(
          syllabus_week,
          didactic_sequence_content: didactic_sequence_content,
          evaluation_activities_content: nil
        )
        expect(prompt_without_activities).to include("SECUENCIA DIDÁCTICA YA GENERADA:")
        expect(prompt_without_activities).not_to include("ACTIVIDADES DE EVALUACIÓN YA GENERADAS:")
      end

      it 'works with both previous sections missing' do
        minimal_prompt = prompts.checklist(
          syllabus_week,
          didactic_sequence_content: nil,
          evaluation_activities_content: nil
        )
        expect(minimal_prompt).not_to include("SECUENCIA DIDÁCTICA YA GENERADA:")
        expect(minimal_prompt).not_to include("ACTIVIDADES DE EVALUACIÓN YA GENERADAS:")
        expect(minimal_prompt).to include("CRITERIOS DE EVALUACIÓN")
      end
    end

    context 'table structure instructions' do
      it 'specifies three columns' do
        expect(prompt).to include("La tabla debe tener exactamente estas 3 columnas:")
        expect(prompt).to include("1. CRITERIOS DE EVALUACIÓN")
        expect(prompt).to include("2. SÍ")
        expect(prompt).to include("3. NO")
      end

      it 'instructs between 5 and 12 criteria' do
        expect(prompt).to include("Genera entre 5 y 12 criterios de evaluación")
      end

      it 'instructs criteria to be observable and verifiable' do
        expect(prompt).to include("observables, verificables, concretos y medibles")
      end

      it 'instructs binary answer verification' do
        expect(prompt).to include("respuesta binaria (SÍ o NO)")
      end

      it 'instructs SÍ and NO columns to stay empty' do
        expect(prompt).to include("Las columnas SÍ y NO deben estar vacías")
      end

      it 'instructs to use observable action verbs' do
        expect(prompt).to include("verbos de acción observables")
        expect(prompt).to include("identifica, explica, demuestra, aplica, elabora, resuelve")
      end

      it 'instructs to avoid ambiguous terms' do
        expect(prompt).to include("Evita términos ambiguos o subjetivos")
      end

      it 'includes HTML table format with Tailwind classes' do
        expect(prompt).to include('<table class="w-full border-collapse border border-neutral-300">')
        expect(prompt).to include('class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold"')
      end

      it 'includes table header with three column titles' do
        expect(prompt).to include("<thead>")
        expect(prompt).to include("CRITERIOS DE EVALUACIÓN</th>")
        expect(prompt).to include("SÍ</th>")
        expect(prompt).to include("NO</th>")
      end
    end

    context 'output format instructions' do
      it 'instructs to return only HTML table' do
        expect(prompt).to include("Devuelve solo una tabla HTML simple")
        expect(prompt).to include("Genera ÚNICAMENTE la tabla HTML, sin texto adicional")
      end

      it 'instructs not to add text outside the table' do
        expect(prompt).to include("No agregues texto fuera de la tabla")
      end

      it 'instructs to use pedagogical tone' do
        expect(prompt).to include("Usa tono pedagógico, claro y operativo")
      end

      it 'instructs criteria to be aligned with syllabus indicators' do
        expect(prompt).to include("alineados con los indicadores de logro del sílabo")
      end

      it 'instructs coherence with generated evaluation activities' do
        expect(prompt).to include("coherentes con las actividades de evaluación ya generadas")
      end

      it 'instructs criteria to evaluate what was taught in the didactic sequence' do
        expect(prompt).to include("evaluar lo que se enseñó en la secuencia didáctica")
      end
    end

    context 'when didactic unit has no indicators' do
      let(:didactic_unit_without_indicators) do
        create(:didactic_unit,
               curriculum_plan: curriculum_plan,
               modular_certification: modular_certification,
               name: "Unidad sin indicadores",
               indicators: [])
      end
      let(:course_offering_without_indicators) do
        create(:course_offering, didactic_unit: didactic_unit_without_indicators, academic_period: academic_period)
      end
      let(:teaching_assignment_without_indicators) do
        create(:teaching_assignment, course_offering: course_offering_without_indicators, user: user)
      end
      let(:syllabus_without_indicators) do
        create(:syllabus, teaching_assignment: teaching_assignment_without_indicators)
      end
      let(:prompts_without_indicators) { described_class.new(syllabus_without_indicators) }
      let(:prompt_without_indicators) do
        prompts_without_indicators.checklist(
          syllabus_week,
          didactic_sequence_content: nil,
          evaluation_activities_content: nil
        )
      end

      it 'includes fallback message for missing indicators' do
        expect(prompt_without_indicators).to include("No hay indicadores de logro definidos para esta unidad didáctica")
      end
    end
  end
end
