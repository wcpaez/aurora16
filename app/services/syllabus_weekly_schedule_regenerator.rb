# frozen_string_literal: true

class SyllabusWeeklyScheduleRegenerator
  attr_reader :syllabus, :didactic_unit, :indicators, :indicator_distribution, :user_context

  def initialize(syllabus, user_context: nil)
    @syllabus = syllabus
    @didactic_unit = syllabus.teaching_assignment.didactic_unit
    @indicators = @didactic_unit.indicators || []
    @indicator_distribution = {}
    @user_context = user_context.presence
  end

  def generate
    distribute_indicators
    generate_regular_weeks
    generate_recovery_weeks
    build_section_metadata
  end

  private

  def distribute_indicators
    return if @indicators.empty?
    total = @indicators.size
    if total >= 16
      per_week = (total / 16.0).ceil
      @indicators.each_with_index do |ind, i|
        wk = [ (i / per_week) + 1, 16 ].min
        @indicator_distribution[wk] ||= []
        @indicator_distribution[wk] << ind
      end
    else
      weeks_per = 16.0 / total
      @indicators.each_with_index do |ind, i|
        s = (i * weeks_per).floor + 1
        e = [ ((i + 1) * weeks_per).floor, 16 ].min
        (s..e).each { |w| (@indicator_distribution[w] ||= []) << ind }
      end
      (1..16).each { |w| @indicator_distribution[w] ||= [ @indicators.last ] }
    end
  end

  def generate_regular_weeks
    (1..16).each do |wk|
      ws = @syllabus.start_date + ((wk - 1) * 7).days
      we = ws + 6.days
      inds = @indicator_distribution[wk] || []
      c = generate_week_content(wk, inds)
      week = @syllabus.syllabus_weeks.create!(
        week_number: wk, week_type: :regular, start_date: ws, end_date: we,
        capacity_indicator: format_indicators(inds),
        learning_session: c[:learning_session],
        content_description: c[:content_description],
        session_indicators: c[:session_indicators],
        evaluation_instrument: c[:evaluation_instrument]
      )
      broadcast_week_update(week)
    end
  end

  def generate_recovery_weeks
    s17 = @syllabus.start_date + (16 * 7).days
    @syllabus.syllabus_weeks.create!(
      week_number: 17, week_type: :recovery_process,
      start_date: s17, end_date: s17 + 6.days,
      capacity_indicator: "Proceso de recuperación",
      learning_session: "Proceso de Recuperación",
      content_description: "Revisión de contenidos. Retroalimentación personalizada.",
      session_indicators: "Identifica áreas de mejora",
      evaluation_instrument: "Rúbrica de seguimiento"
    )
    s18 = @syllabus.start_date + (17 * 7).days
    @syllabus.syllabus_weeks.create!(
      week_number: 18, week_type: :recovery_evaluation,
      start_date: s18, end_date: s18 + 6.days,
      capacity_indicator: "Evaluación de recuperación",
      learning_session: "Evaluación de Recuperación",
      content_description: "Evaluación integral de competencias no logradas.",
      session_indicators: "Demuestra logro de competencias",
      evaluation_instrument: "Prueba de recuperación"
    )
    @syllabus.update!(end_date: s18 + 6.days)
  end

  def generate_week_content(wk, inds)
    prompt = build_prompt(wk, inds)
    response = call_llm(prompt)
    parse_response(response, wk)
  rescue StandardError => e
    Rails.logger.error("Week #{wk} error: #{e.message}")
    default_content(wk)
  end

  def build_prompt(wk, inds)
    cp = @didactic_unit.curriculum_plan
    ap = cp&.academic_program
    mc = @didactic_unit.modular_certification
    ind_txt = inds.map do |i|
      d = i["description"] || i[:description]
      c = i["contents"] || i[:contents]
      c.present? ? "Indicador: #{d}\nContenidos: #{c}" : "Indicador: #{d}"
    end.join("\n\n")

    base = <<~P
      Genera contenido para Semana #{wk} de un sílabo de educación técnica en Perú.

      CURSO: #{@didactic_unit.name}
      Programa: #{ap&.name || "N/A"} | Módulo: #{mc&.name || "N/A"}
      Capacidad: #{@didactic_unit.capacity_description || "N/A"}
      Horas: T#{@didactic_unit.theoretical_hours || 0} P#{@didactic_unit.practical_hours || 0}

      INDICADOR DE LOGRO:
      #{ind_txt}

      GENERA:
      1. learning_session: "Actividad #{format("%02d", wk)}: [Título técnico específico]"
      2. content_description: Temas separados por guiones, basados en Contenidos
      3. session_indicators: Verbo tercera persona + acción observable
      4. evaluation_instrument: Lista de cotejo, Rúbrica, o Prueba práctica

      RESPONDE SOLO JSON:
      {"learning_session":"Actividad #{format("%02d", wk)}: ...","content_description":"...","session_indicators":"...","evaluation_instrument":"..."}
    P
    base += "\n\nINSTRUCCIONES DEL DOCENTE:\n#{@user_context}" if @user_context.present?
    base
  end

  def parse_response(resp, wk)
    m = resp.to_s.match(/\{[^}]+\}/)
    return default_content(wk) unless m
    p = JSON.parse(m[0])
    { learning_session: p["learning_session"], content_description: p["content_description"],
      session_indicators: p["session_indicators"], evaluation_instrument: p["evaluation_instrument"] }
  rescue JSON::ParserError
    default_content(wk)
  end

  def default_content(wk)
    { learning_session: "Sesión #{wk}", content_description: "Por definir",
      session_indicators: "Por definir", evaluation_instrument: "Por definir" }
  end

  def format_indicators(inds)
    inds.map { |i| i["description"] || i[:description] }.join("; ")
  end

  def build_section_metadata
    { total_weeks: 18, regular_weeks: 16, recovery_weeks: 2,
      start_date: @syllabus.start_date.to_s,
      end_date: (@syllabus.start_date + 125.days).to_s,
      indicators_distributed: @indicators.size,
      regenerated_at: Time.current.to_s }.to_json
  end

  def call_llm(prompt)
    chat = RubyLLM.chat(model: RubyLLM.config.default_model)
    chat.ask(prompt).content
  end

  def broadcast_week_update(week)
    Turbo::StreamsChannel.broadcast_append_to(
      @syllabus, target: "syllabus_weeks",
      partial: "app/syllabus/week_card", locals: { week: week }
    )
  end
end
