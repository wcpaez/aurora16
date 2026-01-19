# frozen_string_literal: true

class DidacticUnitImporterService
  attr_reader :errors, :imported_count, :skipped_count

  def initialize(file_path, modular_certification)
    @file_path = file_path
    @modular_certification = modular_certification
    @curriculum_plan = modular_certification.curriculum_plan
    @errors = []
    @imported_count = 0
    @skipped_count = 0
  end

  def import
    xlsx = Roo::Spreadsheet.open(@file_path)

    # Leer unidades didácticas
    units_data = read_units_sheet(xlsx)
    return false if units_data.empty?

    # Leer indicadores
    indicators_data = read_indicators_sheet(xlsx)

    # Importar unidades con sus indicadores
    import_units(units_data, indicators_data)

    @errors.empty?
  rescue StandardError => e
    @errors << "Error al procesar el archivo: #{e.message}"
    false
  end

  private

  def read_units_sheet(xlsx)
    xlsx.default_sheet = "UnidadDidactica"
    units = []

    (2..xlsx.last_row).each do |row_num|
      row = xlsx.row(row_num)
      next if row[0].blank? # Skip if no code

      units << {
        code: row[0].to_s.strip,
        name: row[1].to_s.strip,
        recommended_semester: row[2].to_i,
        theoretical_credits: row[3].to_i,
        practical_credits: row[4].to_i,
        theoretical_hours: row[5].to_i,
        practical_hours: row[6].to_i,
        capacity_type: parse_capacity_type(row[7]),
        capacity_description: row[8].to_s.strip
      }
    end

    units
  end

  def read_indicators_sheet(xlsx)
    xlsx.default_sheet = "Indicadores"
    indicators = Hash.new { |h, k| h[k] = [] }

    (2..xlsx.last_row).each do |row_num|
      row = xlsx.row(row_num)
      next if row[0].blank? # Skip if no unit code

      unit_code = row[0].to_s.strip
      indicators[unit_code] << {
        number: row[1].to_i,
        description: row[2].to_s.strip,
        contents: row[3].to_s.strip
      }
    end

    indicators
  end

  def import_units(units_data, indicators_data)
    units_data.each do |unit_data|
      # Check if unit already exists
      existing_unit = DidacticUnit.find_by(
        curriculum_plan: @curriculum_plan,
        code: unit_data[:code]
      )

      if existing_unit
        @skipped_count += 1
        @errors << "Unidad #{unit_data[:code]} ya existe, se omitió"
        next
      end

      # Get indicators for this unit
      unit_indicators = indicators_data[unit_data[:code]] || []

      # Create unit
      unit = DidacticUnit.new(
        modular_certification: @modular_certification,
        curriculum_plan: @curriculum_plan,
        code: unit_data[:code],
        name: unit_data[:name],
        recommended_semester: unit_data[:recommended_semester],
        theoretical_credits: unit_data[:theoretical_credits],
        practical_credits: unit_data[:practical_credits],
        theoretical_hours: unit_data[:theoretical_hours],
        practical_hours: unit_data[:practical_hours],
        capacity_type: unit_data[:capacity_type],
        capacity_description: unit_data[:capacity_description],
        indicators: unit_indicators
      )

      if unit.save
        @imported_count += 1
      else
        @errors << "Error al importar #{unit_data[:code]}: #{unit.errors.full_messages.join(', ')}"
      end
    end
  end

  def parse_capacity_type(type_string)
    return :technical if type_string.blank?

    normalized = type_string.to_s.upcase.strip
    if normalized.include?("TÉCNICA") || normalized.include?("ESPECÍFICA")
      :technical
    elsif normalized.include?("EMPLEABILIDAD")
      :employability
    else
      :technical # default
    end
  end
end
