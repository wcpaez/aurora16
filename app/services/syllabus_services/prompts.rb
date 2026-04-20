# frozen_string_literal: true

module SyllabusServices
  # Single source of truth for all syllabus-related prompts
  # Used by both generation and regeneration services
  class Prompts
    attr_reader :syllabus, :didactic_unit, :modular_certification,
                :curriculum_plan, :academic_program, :course_offering

    def initialize(syllabus)
      @syllabus = syllabus
      @teaching_assignment = syllabus.teaching_assignment
      @course_offering = @teaching_assignment.course_offering
      @didactic_unit = @course_offering.didactic_unit
      @modular_certification = @didactic_unit.modular_certification
      @curriculum_plan = @didactic_unit.curriculum_plan
      @academic_program = @curriculum_plan.academic_program
    end

    # ============================================
    # SECTION PROMPTS
    # ============================================

    def summary
      <<~PROMPT
        Actúa como un especialista en diseño curricular para Institutos de Educación Superior Tecnológicos del Perú.

        Redacta la SUMILLA de la Unidad Didáctica "#{@didactic_unit.name}", perteneciente al módulo formativo "#{@modular_certification.name}", del programa de estudios "#{@academic_program.name}".

        INDICADORES DE LOGRO Y CONTENIDOS (usa EXCLUSIVAMENTE esta información como base):
        #{indicators_with_contents}

        INSTRUCCIONES DE REDACCIÓN:
        - Usa EXCLUSIVAMENTE como base los INDICADORES DE LOGRO y sus CONTENIDOS proporcionados arriba.
        - Integra los contenidos de forma coherente y progresiva.
        - NO agregues temas, herramientas o tecnologías que no estén presentes en los indicadores.
        - Mantén carácter teórico-práctico.
        - Relaciona la unidad con el perfil del egresado del programa "#{@academic_program.name}".
        - Usa redacción formal, clara e institucional.
        - Extensión: 1 a 2 párrafos.
        - Redacta en prosa académica, sin listas ni viñetas.
        - Redacta en tercera persona.
        #{academic_approach_instruction}

        Genera ÚNICAMENTE el texto de la sumilla, sin títulos ni encabezados.
      PROMPT
    end

    def methodology
      <<~PROMPT
        Actúa como especialista en planificación curricular para Institutos de Educación Superior Tecnológicos del Perú.

        Redacta la sección METODOLOGÍA de la Unidad Didáctica "#{@didactic_unit.name}", perteneciente al módulo formativo "#{@modular_certification.name}", del programa de estudios "#{@academic_program.name}".

        CONTEXTO DE LA UNIDAD:
        - Tipo de capacidad: #{capacity_type_label}
        - Horas teóricas: #{@didactic_unit.theoretical_hours || 0}
        - Horas prácticas: #{@didactic_unit.practical_hours || 0}
        - Modalidad: #{@course_offering.modality}
        - Capacidad: #{@didactic_unit.capacity_description}
        #{academic_approach_instruction}

        INDICADORES DE LOGRO:
        #{indicators_list}

        LINEAMIENTOS:
        - Fundamentar en el enfoque por competencias
        - Priorizar aprendizaje activo, práctico y significativo
        - Articular con los contenidos de la unidad didáctica
        - Considerar rol activo del estudiante y rol orientador del docente

        ESTRUCTURA DEL TEXTO:
        1. Un párrafo introductorio que describa el enfoque metodológico general, mencionando el desarrollo progresivo de capacidades técnicas y procedimentales
        2. Un listado con viñetas de las estrategias metodológicas específicas (Aprendizaje Basado en Proyectos, Aula Invertida, Aprendizaje Colaborativo, Aprendizaje Basado en Problemas, Demostración y práctica guiada, Design Thinking, u otras pertinentes)
        3. Un párrafo de cierre que explique cómo estas metodologías contribuyen al logro de las competencias

        RESTRICCIONES:
        - NO describir sesiones, semanas ni actividades específicas
        - NO incluir criterios, técnicas ni instrumentos de evaluación
        - NO usar lenguaje excesivamente teórico o discursivo
        - Redacción formal, clara e institucional
        - Extensión: 2 párrafos breves + listado de viñetas

        Genera ÚNICAMENTE el texto de la metodología, sin títulos ni encabezados de sección.
      PROMPT
    end

    def resources
      <<~PROMPT
        Actúa como un especialista en planificación curricular para Institutos de Educación Superior Tecnológicos del Perú.

        Elabora el contenido de la sección "AMBIENTES Y RECURSOS" de la Unidad Didáctica "#{@didactic_unit.name}", perteneciente al módulo formativo "#{@modular_certification.name}", del programa de estudios "#{@academic_program.name}".

        CONTEXTO DE LA UNIDAD:
        - Tipo de capacidad: #{capacity_type_label}
        - Horas teóricas: #{@didactic_unit.theoretical_hours || 0}
        - Horas prácticas: #{@didactic_unit.practical_hours || 0}
        - Modalidad: #{@course_offering.modality}
        - Capacidad: #{@didactic_unit.capacity_description}

        INDICADORES DE LOGRO Y CONTENIDOS:
        #{indicators_with_contents}

        ESTRUCTURA REQUERIDA:

        1. AMBIENTES
        Listar los espacios físicos o virtuales donde se desarrollan las actividades:
        - Aulas (especificar equipamiento si aplica)
        - Laboratorios o talleres (según naturaleza de la unidad)
        - Entornos virtuales o plataformas institucionales

        2. RECURSOS DIDÁCTICOS Y TECNOLÓGICOS
        Listar los recursos organizados por tipo:
        - Herramientas de software y desarrollo (específicas para los contenidos)
        - Equipos y hardware necesarios
        - Recursos digitales (tutoriales, manuales, guías, videos)
        - Material de apoyo (archivos base, ejemplos, plantillas)

        LINEAMIENTOS OBLIGATORIOS:
        - Redacción clara, concisa y declarativa
        - Usar viñetas para cada elemento
        - Los recursos DEBEN estar alineados con los contenidos de la unidad
        - Considerar la modalidad #{@course_offering.modality}
        - Incluir recursos para clases presenciales y autoaprendizaje si aplica

        RESTRICCIONES:
        - NO describir actividades ni metodologías
        - NO incluir evaluación, técnicas ni instrumentos
        - NO usar párrafos extensos ni lenguaje discursivo
        - NO incorporar recursos genéricos que no estén alineados a los contenidos

        FORMATO DE SALIDA:
        Presenta la información con los subtítulos "Ambientes:" y "Recursos didácticos y tecnológicos:" seguidos de listas con viñetas. Usa redacción formal, clara e institucional.

        Genera ÚNICAMENTE el contenido de la sección, sin títulos principales ni encabezados de sección adicionales.
      PROMPT
    end

    def evaluation
      <<~PROMPT
        Genera la estrategia de evaluación para el siguiente curso:

        Curso: #{@didactic_unit.name}
        Duración: 18 semanas (16 regulares + 2 de recuperación)
        Indicadores de capacidad:
        #{indicators_list}

        Requisitos:
        - Incluir criterios de evaluación alineados con los indicadores
        - Proponer pesos/porcentajes para cada tipo de evaluación
        - Considerar evaluación formativa y sumativa
        - Incluir instrumentos de evaluación sugeridos
        - Alinear con la programación de 18 semanas
        - Mencionar evaluación de recuperación (semanas 17-18)
        - Idioma: Español formal académico
        - Formato: Puede incluir tablas o listas estructuradas
      PROMPT
    end

    def evaluation_instruments
      <<~PROMPT
        Genera las técnicas e instrumentos de evaluación para el siguiente curso:

        Curso: #{@didactic_unit.name}
        Tipo de capacidad: #{capacity_type_label}
        Descripción de capacidad: #{@didactic_unit.capacity_description}
        Indicadores de logro:
        #{indicators_list}

        Requisitos:
        - Listar técnicas de evaluación apropiadas (observación, pruebas, proyectos, etc.)
        - Especificar instrumentos para cada técnica (rúbricas, listas de cotejo, cuestionarios, etc.)
        - Relacionar técnicas/instrumentos con los indicadores de logro
        - Considerar el tipo de capacidad (#{capacity_type_label})
        - Idioma: Español formal académico
        - Formato: Lista estructurada o tabla
      PROMPT
    end

    def bibliography
      <<~PROMPT
        Actúa como un especialista en redacción académica y normalización bibliográfica para Institutos de Educación Superior Tecnológicos del Perú.

        Elabora el contenido de la sección "X. FUENTES DE INFORMACIÓN / BIBLIOGRAFÍAS" de la Unidad Didáctica "#{@didactic_unit.name}", perteneciente al módulo formativo "#{@modular_certification.name}", del programa de estudios "#{@academic_program.name}".

        CONTEXTO DE LA UNIDAD:
        - Capacidad: #{@didactic_unit.capacity_description}

        INDICADORES DE LOGRO Y CONTENIDOS:
        #{indicators_with_contents}

        LINEAMIENTOS OBLIGATORIOS:
        - Todas las referencias deben estar redactadas en formato APA, última edición vigente.
        - Las fuentes deben tener una antigüedad no mayor a cinco (5) años.
        - Deben estar relacionadas directamente con los contenidos de la unidad didáctica.
        - Incluye un mínimo de cinco (5) referencias bibliográficas.
        - Prioriza libros, manuales técnicos, artículos académicos, documentación especializada y fuentes digitales confiables.

        CRITERIOS DE SELECCIÓN:
        - Autores reconocidos o instituciones académicas y técnicas.
        - Contenido pertinente al área de estudio.
        - Publicaciones recientes y actualizadas.
        - Uso de enlaces web solo cuando corresponda a fuentes oficiales o especializadas.

        FORMATO DE SALIDA:
        - Presenta cada referencia como un ítem de lista usando viñetas (-)
        - Ordena las referencias alfabéticamente por apellido del autor
        - Cada referencia debe seguir el formato APA completo
        - Redacción clara, formal e institucional

        RESTRICCIONES:
        - No incluyas referencias fuera del rango de antigüedad establecido (máximo 5 años, desde 2021 en adelante).
        - No utilices blogs personales, foros ni fuentes no académicas.
        - No agregues comentarios, explicaciones ni encabezados adicionales.

        Genera ÚNICAMENTE la lista de referencias bibliográficas en formato de viñetas.
      PROMPT
    end

    # ============================================
    # DIDACTIC SEQUENCE PROMPT (Learning Session)
    # ============================================

    def didactic_sequence(week)
      <<~PROMPT
        Genera únicamente la sección II. SECUENCIA DIDÁCTICA de una sesión de aprendizaje, usando principalmente la información del sílabo.

        CONTEXTO DEL SÍLABO:
        - Programa de estudios: #{@academic_program.name}
        - Módulo formativo: #{@modular_certification.name}
        - Unidad didáctica: #{@didactic_unit.name}
        - Capacidad: #{@didactic_unit.capacity_description}
        - Semana #{week.week_number}: #{week.learning_session}
        - Indicador de capacidad: #{week.capacity_indicator}
        - Indicadores de sesión: #{week.session_indicators}
        - Descripción de contenido: #{week.content_description}

        INDICADORES DE LOGRO DE LA UNIDAD:
        #{indicators_with_contents}

        INSTRUCCIONES:
        - Devuelve solo una tabla HTML simple.
        - La tabla debe tener estas columnas:
           1. MOMENTOS
           2. ESTRATEGIAS DE ENSEÑANZA – APRENDIZAJE
           3. RECURSOS / HERRAMIENTAS
           4. TIEMPO
        - Debe incluir siempre estos 3 momentos:
          - INICIO
          - PROCESO
          - CIERRE
        - En cada momento redacta actividades claras, concretas y coherentes con el sílabo.
        - En INICIO incluye motivación, recuperación de saberes previos y conflicto cognitivo.
        - En PROCESO incluye construcción del aprendizaje, desarrollo de actividades y acompañamiento docente.
        - En CIERRE incluye reflexión, metacognición y síntesis del aprendizaje.
        - Usa tono pedagógico, claro y operativo.
        - Basa la respuesta principalmente en el propósito de aprendizaje, competencias, capacidades, desempeños, evidencias, tema y recursos del sílabo.
        - No generes actividades de evaluación ni lista de cotejo.
        - No agregues texto fuera de la tabla.
        - Usa clases de Tailwind CSS para el estilo: border border-neutral-300, px-3 py-2, bg-neutral-100 para encabezados.

        FORMATO DE SALIDA (HTML):
        <table class="w-full border-collapse border border-neutral-300">
          <thead>
            <tr>
              <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">MOMENTOS</th>
              <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">ESTRATEGIAS DE ENSEÑANZA – APRENDIZAJE</th>
              <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">RECURSOS / HERRAMIENTAS</th>
              <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">TIEMPO</th>
            </tr>
          </thead>
          <tbody>
            <tr>
              <td class="border border-neutral-300 px-3 py-2 bg-neutral-50 font-semibold">INICIO</td>
              <td class="border border-neutral-300 px-3 py-2">...</td>
              <td class="border border-neutral-300 px-3 py-2">...</td>
              <td class="border border-neutral-300 px-3 py-2">...</td>
            </tr>
            <tr>
              <td class="border border-neutral-300 px-3 py-2 bg-neutral-50 font-semibold">PROCESO</td>
              <td class="border border-neutral-300 px-3 py-2">...</td>
              <td class="border border-neutral-300 px-3 py-2">...</td>
              <td class="border border-neutral-300 px-3 py-2">...</td>
            </tr>
            <tr>
              <td class="border border-neutral-300 px-3 py-2 bg-neutral-50 font-semibold">CIERRE</td>
              <td class="border border-neutral-300 px-3 py-2">...</td>
              <td class="border border-neutral-300 px-3 py-2">...</td>
              <td class="border border-neutral-300 px-3 py-2">...</td>
            </tr>
          </tbody>
        </table>

        Genera ÚNICAMENTE la tabla HTML, sin texto adicional.
      PROMPT
    end

    # ============================================
    # EVALUATION ACTIVITIES PROMPT (Learning Session)
    # ============================================

    def evaluation_activities(week)
      <<~PROMPT
        Genera únicamente la sección III. ACTIVIDADES DE EVALUACIÓN de una sesión de aprendizaje, usando principalmente la información del sílabo.

        CONTEXTO DEL SÍLABO:
        - Programa de estudios: #{@academic_program.name}
        - Módulo formativo: #{@modular_certification.name}
        - Unidad didáctica: #{@didactic_unit.name}
        - Capacidad: #{@didactic_unit.capacity_description}
        - Tipo de capacidad: #{capacity_type_label}
        - Semana #{week.week_number}: #{week.learning_session}
        - Indicador de capacidad: #{week.capacity_indicator}
        - Indicadores de sesión: #{week.session_indicators}
        - Descripción de contenido: #{week.content_description}
        - Instrumento de evaluación sugerido: #{week.evaluation_instrument}

        INDICADORES DE LOGRO DE LA UNIDAD:
        #{indicators_with_contents}

        INSTRUCCIONES:
        - Devuelve solo una tabla HTML simple.
        - La tabla debe tener exactamente estas 5 columnas:
           1. INDICADOR DE LOGRO
           2. TÉCNICAS
           3. INSTRUMENTOS
           4. PESO/PORCENTAJE
           5. MOMENTO
        - Genera entre 2 y 5 actividades de evaluación.
        - Los indicadores de logro deben estar alineados con los indicadores de sesión y capacidad del sílabo.
        - Las técnicas deben ser pedagógicamente apropiadas: observación, prueba escrita, exposición oral, demostración práctica, portafolio, proyecto, etc.
        - Los instrumentos deben ser específicos y alineados con las técnicas: lista de cotejo, rúbrica, examen escrito, guía de observación, formulario de autoevaluación, etc.
        - Los porcentajes deben sumar 100% en total.
        - Los momentos deben ser: INICIO, PROCESO, o CIERRE (distribuidos según el tipo de evaluación).
        - Usa tono pedagógico, claro y operativo.
        - Basa la respuesta principalmente en los indicadores de logro, capacidades y contenidos del sílabo.
        - No agregues texto fuera de la tabla.
        - Usa clases de Tailwind CSS para el estilo: border border-neutral-300, px-3 py-2, bg-neutral-100 para encabezados.

        FORMATO DE SALIDA (HTML):
        <table class="w-full border-collapse border border-neutral-300">
          <thead>
            <tr>
              <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">INDICADOR DE LOGRO</th>
              <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">TÉCNICAS</th>
              <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">INSTRUMENTOS</th>
              <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">PESO/PORCENTAJE</th>
              <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">MOMENTO</th>
            </tr>
          </thead>
          <tbody>
            <tr>
              <td class="border border-neutral-300 px-3 py-2">...</td>
              <td class="border border-neutral-300 px-3 py-2">...</td>
              <td class="border border-neutral-300 px-3 py-2">...</td>
              <td class="border border-neutral-300 px-3 py-2">...</td>
              <td class="border border-neutral-300 px-3 py-2">...</td>
            </tr>
            <!-- 2 a 5 filas más -->
          </tbody>
        </table>

        Genera ÚNICAMENTE la tabla HTML, sin texto adicional.
      PROMPT
    end

    # ============================================
    # CHECKLIST PROMPT (Learning Session)
    # ============================================

    def checklist(week, didactic_sequence_content: nil, evaluation_activities_content: nil)
      <<~PROMPT
        Genera únicamente la sección IV. LISTA DE COTEJO de una sesión de aprendizaje, usando principalmente la información del sílabo y las secciones ya generadas.

        CONTEXTO DEL SÍLABO:
        - Programa de estudios: #{@academic_program.name}
        - Módulo formativo: #{@modular_certification.name}
        - Unidad didáctica: #{@didactic_unit.name}
        - Capacidad: #{@didactic_unit.capacity_description}
        - Tipo de capacidad: #{capacity_type_label}
        - Semana #{week.week_number}: #{week.learning_session}
        - Indicador de capacidad: #{week.capacity_indicator}
        - Indicadores de sesión: #{week.session_indicators}
        - Descripción de contenido: #{week.content_description}

        INDICADORES DE LOGRO DE LA UNIDAD:
        #{indicators_with_contents}

        #{previous_sections_context(didactic_sequence_content, evaluation_activities_content)}

        INSTRUCCIONES:
        - Devuelve solo una tabla HTML simple.
        - La tabla debe tener exactamente estas 3 columnas:
           1. CRITERIOS DE EVALUACIÓN
           2. SÍ
           3. NO
        - Genera entre 5 y 12 criterios de evaluación.
        - Los criterios deben ser observables, verificables, concretos y medibles.
        - Los criterios deben estar alineados con los indicadores de logro del sílabo.
        - Los criterios deben ser coherentes con las actividades de evaluación ya generadas.
        - Los criterios deben evaluar lo que se enseñó en la secuencia didáctica.
        - Usa verbos de acción observables: identifica, explica, demuestra, aplica, elabora, resuelve, etc.
        - Evita términos ambiguos o subjetivos: "bien", "adecuadamente", "correctamente".
        - Cada criterio debe describir un comportamiento o producto específico.
        - Cada criterio debe poder verificarse con una respuesta binaria (SÍ o NO).
        - Las columnas SÍ y NO deben estar vacías (para marcar manualmente).
        - Usa tono pedagógico, claro y operativo.
        - No agregues texto fuera de la tabla.
        - Usa clases de Tailwind CSS para el estilo: border border-neutral-300, px-3 py-2, bg-neutral-100 para encabezados.

        FORMATO DE SALIDA (HTML):
        <table class="w-full border-collapse border border-neutral-300">
          <thead>
            <tr>
              <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold">CRITERIOS DE EVALUACIÓN</th>
              <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold text-center w-20">SÍ</th>
              <th class="border border-neutral-300 px-3 py-2 bg-neutral-100 font-bold text-center w-20">NO</th>
            </tr>
          </thead>
          <tbody>
            <tr>
              <td class="border border-neutral-300 px-3 py-2">Criterio observable y verificable</td>
              <td class="border border-neutral-300 px-3 py-2"></td>
              <td class="border border-neutral-300 px-3 py-2"></td>
            </tr>
            <!-- 5 a 12 filas más -->
          </tbody>
        </table>

        Genera ÚNICAMENTE la tabla HTML, sin texto adicional.
      PROMPT
    end

    # ============================================
    # WEEKLY SCHEDULE PROMPT
    # ============================================

    def weekly_schedule(week_number, indicators_for_week, previous_weeks_context = [])
      indicators_text = indicators_for_week.map do |ind|
        description = ind["description"] || ind[:description]
        contents = ind["contents"] || ind[:contents]
        contents.present? ? "Indicador: #{description}\nContenidos: #{contents}" : "Indicador: #{description}"
      end.join("\n\n")

      previous_context = build_previous_weeks_context(previous_weeks_context)

      <<~PROMPT
        Genera contenido para Semana #{week_number} de un sílabo de educación técnica en Perú.

        CURSO: #{@didactic_unit.name}
        Programa: #{@academic_program&.name || "N/A"} | Módulo: #{@modular_certification&.name || "N/A"}
        Capacidad: #{@didactic_unit.capacity_description || "N/A"}
        Horas: T#{@didactic_unit.theoretical_hours || 0} P#{@didactic_unit.practical_hours || 0}

        INDICADOR DE LOGRO:
        #{indicators_text}
        #{previous_context}
        GENERA:
        1. learning_session: "Actividad #{format("%02d", week_number)}: [Título técnico específico]"
        2. content_description: Temas separados por guiones, basados en Contenidos
        3. session_indicators: Verbo tercera persona + acción observable
        4. evaluation_instrument: Lista de cotejo, Rúbrica, o Prueba práctica

        IMPORTANTE:
        - El contenido debe ser PROGRESIVO y SECUENCIAL
        - NO repitas temas ya cubiertos en semanas anteriores
        - Avanza hacia temas más complejos o aplicados
        - Si es la primera semana del indicador: conceptos básicos e introducción
        - Si es semana intermedia: profundización y práctica
        - Si es semana final del indicador: integración y evaluación

        RESPONDE SOLO JSON:
        {"learning_session":"Actividad #{format("%02d", week_number)}: ...","content_description":"...","session_indicators":"...","evaluation_instrument":"..."}
      PROMPT
    end

    # ============================================
    # PROMPT MODIFIERS (for regeneration)
    # ============================================

    def with_context(base_prompt, user_context: nil, previous_content: nil)
      parts = [ base_prompt ]

      if previous_content.present?
        parts << <<~CONTEXT

          CONTENIDO ANTERIOR (para referencia):
          #{previous_content}
        CONTEXT
      end

      if user_context.present?
        parts << <<~FEEDBACK

          INSTRUCCIONES ADICIONALES DEL DOCENTE:
          #{user_context}

          Considera estas instrucciones al regenerar el contenido. El docente quiere ajustes específicos.
        FEEDBACK
      end

      parts.join("\n")
    end

    private

    def build_previous_weeks_context(previous_weeks_context)
      return "" if previous_weeks_context.blank?

      context_lines = previous_weeks_context.map do |week_data|
        "Semana #{week_data[:week_number]}: #{week_data[:content][:content_description]}"
      end

      <<~CONTEXT

        CONTENIDO YA CUBIERTO EN SEMANAS ANTERIORES (NO REPETIR):
        #{context_lines.join("\n")}

      CONTEXT
    end

    def capacity_type_label
      @didactic_unit.capacity_type_technical? ? "técnica" : "empleabilidad"
    end

    def previous_sections_context(didactic_sequence_content, evaluation_activities_content)
      context = ""

      if didactic_sequence_content.present?
        context += <<~CONTEXT

          SECUENCIA DIDÁCTICA YA GENERADA:
          #{didactic_sequence_content}

          (Los criterios deben evaluar lo que se enseñó en esta secuencia)
        CONTEXT
      end

      if evaluation_activities_content.present?
        context += <<~CONTEXT

          ACTIVIDADES DE EVALUACIÓN YA GENERADAS:
          #{evaluation_activities_content}

          (Los criterios deben ser coherentes con estas actividades de evaluación)
        CONTEXT
      end

      context
    end

    def academic_approach_instruction
      return "" if @syllabus.academic_approach.blank?
      "Enfoque del docente: #{@syllabus.academic_approach}"
    end

    def indicators_list
      return "No hay indicadores definidos" if @didactic_unit.indicators.blank?

      @didactic_unit.indicators.map.with_index(1) do |indicator, index|
        description = indicator["description"] || indicator[:description]
        contents = indicator["contents"] || indicator[:contents]
        "#{index}. #{description}#{contents.present? ? " - Contenidos: #{contents}" : ""}"
      end.join("\n")
    end

    def indicators_with_contents
      return "No hay indicadores de logro definidos para esta unidad didáctica." if @didactic_unit.indicators.blank?

      @didactic_unit.indicators.map.with_index(1) do |indicator, index|
        description = indicator["description"] || indicator[:description]
        contents = indicator["contents"] || indicator[:contents]

        parts = [ "Indicador #{index}: #{description}" ]
        parts << "  Contenidos: #{contents}" if contents.present?
        parts.join("\n")
      end.join("\n\n")
    end
  end
end
