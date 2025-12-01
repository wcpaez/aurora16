#!/usr/bin/env ruby
# frozen_string_literal: true

# SEO Validation Script
# Validates HTML structure, meta descriptions, heading hierarchy, and structured data

require "nokogiri"
require "json"

class SEOValidator
  PAGES_TO_VALIDATE = [
    { path: "/", name: "Landing Page" },
    { path: "/confianza/cumplimiento", name: "Cumplimiento Page" },
    { path: "/confianza/gobernanza", name: "Gobernanza Page" },
    { path: "/confianza/acreditacion", name: "Acreditación Page" }
  ].freeze

  def initialize
    @errors = []
    @warnings = []
    @success = []
  end

  def validate_all
    puts "=" * 80
    puts "SEO VALIDATION REPORT"
    puts "=" * 80
    puts

    PAGES_TO_VALIDATE.each do |page_info|
      validate_page(page_info)
    end

    print_summary
  end

  private

  def validate_page(page_info)
    puts "Validating: #{page_info[:name]} (#{page_info[:path]})"
    puts "-" * 80

    # In a real scenario, you would fetch the rendered HTML
    # For now, we'll validate the view templates
    html = load_page_html(page_info[:path])
    
    if html.nil?
      @errors << "#{page_info[:name]}: Could not load HTML"
      puts "❌ Could not load HTML"
      puts
      return
    end

    doc = Nokogiri::HTML(html)

    validate_meta_description(doc, page_info[:name])
    validate_heading_hierarchy(doc, page_info[:name])
    validate_structured_data(doc, page_info[:name])
    validate_image_attributes(doc, page_info[:name])

    puts
  end

  def load_page_html(path)
    # This is a placeholder - in production, you'd render the actual page
    # For now, return nil to indicate manual validation needed
    nil
  end

  def validate_meta_description(doc, page_name)
    meta_desc = doc.at_css('meta[name="description"]')
    
    if meta_desc.nil?
      @warnings << "#{page_name}: No meta description found"
      puts "⚠️  No meta description found"
      return
    end

    content = meta_desc["content"]
    length = content.length

    if length < 80
      @warnings << "#{page_name}: Meta description too short (#{length} chars, minimum 80)"
      puts "⚠️  Meta description too short: #{length} characters (minimum 80)"
    elsif length > 150
      @warnings << "#{page_name}: Meta description too long (#{length} chars, maximum 150)"
      puts "⚠️  Meta description too long: #{length} characters (maximum 150)"
    else
      @success << "#{page_name}: Meta description length OK (#{length} chars)"
      puts "✅ Meta description length: #{length} characters"
    end
  end

  def validate_heading_hierarchy(doc, page_name)
    h1_tags = doc.css("h1")
    
    if h1_tags.empty?
      @errors << "#{page_name}: No h1 heading found"
      puts "❌ No h1 heading found"
    elsif h1_tags.length > 1
      @errors << "#{page_name}: Multiple h1 headings found (#{h1_tags.length})"
      puts "❌ Multiple h1 headings found: #{h1_tags.length}"
    else
      @success << "#{page_name}: Exactly one h1 heading"
      puts "✅ Exactly one h1 heading"
    end

    # Check heading hierarchy
    headings = doc.css("h1, h2, h3, h4, h5, h6")
    previous_level = 0
    
    headings.each do |heading|
      level = heading.name[1].to_i
      
      if level > previous_level + 1
        @warnings << "#{page_name}: Heading hierarchy skip from h#{previous_level} to h#{level}"
        puts "⚠️  Heading hierarchy skip: h#{previous_level} to h#{level}"
      end
      
      previous_level = level
    end
  end

  def validate_structured_data(doc, page_name)
    scripts = doc.css('script[type="application/ld+json"]')
    
    if scripts.empty?
      @warnings << "#{page_name}: No structured data found"
      puts "⚠️  No structured data (JSON-LD) found"
      return
    end

    scripts.each_with_index do |script, index|
      begin
        data = JSON.parse(script.content)
        @success << "#{page_name}: Valid JSON-LD structured data (block #{index + 1})"
        puts "✅ Valid JSON-LD structured data (block #{index + 1})"
        
        # Validate required fields based on type
        validate_schema_type(data, page_name, index + 1)
      rescue JSON::ParserError => e
        @errors << "#{page_name}: Invalid JSON in structured data (block #{index + 1})"
        puts "❌ Invalid JSON in structured data: #{e.message}"
      end
    end
  end

  def validate_schema_type(data, page_name, block_num)
    type = data["@type"]
    
    case type
    when "Review"
      validate_review_schema(data, page_name, block_num)
    when "Article"
      validate_article_schema(data, page_name, block_num)
    when "BreadcrumbList"
      validate_breadcrumb_schema(data, page_name, block_num)
    end
  end

  def validate_review_schema(data, page_name, block_num)
    required_fields = ["author", "reviewBody", "itemReviewed"]
    missing = required_fields.reject { |field| data.key?(field) }
    
    if missing.any?
      @errors << "#{page_name}: Review schema missing fields: #{missing.join(', ')}"
      puts "❌ Review schema missing fields: #{missing.join(', ')}"
    else
      puts "  ✓ Review schema has all required fields"
    end
  end

  def validate_article_schema(data, page_name, block_num)
    required_fields = ["headline", "description", "author", "publisher"]
    missing = required_fields.reject { |field| data.key?(field) }
    
    if missing.any?
      @errors << "#{page_name}: Article schema missing fields: #{missing.join(', ')}"
      puts "❌ Article schema missing fields: #{missing.join(', ')}"
    else
      puts "  ✓ Article schema has all required fields"
    end
  end

  def validate_breadcrumb_schema(data, page_name, block_num)
    if data["itemListElement"].nil? || data["itemListElement"].empty?
      @errors << "#{page_name}: BreadcrumbList has no items"
      puts "❌ BreadcrumbList has no items"
    else
      puts "  ✓ BreadcrumbList has #{data['itemListElement'].length} items"
    end
  end

  def validate_image_attributes(doc, page_name)
    images = doc.css("img")
    
    images.each_with_index do |img, index|
      # Check alt attribute
      if img["alt"].nil? || img["alt"].strip.empty?
        @warnings << "#{page_name}: Image #{index + 1} missing alt text"
        puts "⚠️  Image #{index + 1} missing alt text"
      end
      
      # Check width and height attributes
      if img["width"].nil? || img["height"].nil?
        @warnings << "#{page_name}: Image #{index + 1} missing width/height attributes"
        puts "⚠️  Image #{index + 1} missing width/height attributes (may cause layout shift)"
      end
      
      # Check lazy loading
      if img["loading"] && img["loading"] == "lazy"
        puts "  ✓ Image #{index + 1} uses lazy loading"
      end
    end
  end

  def print_summary
    puts "=" * 80
    puts "VALIDATION SUMMARY"
    puts "=" * 80
    puts
    
    puts "✅ Successes: #{@success.length}"
    @success.each { |msg| puts "  - #{msg}" }
    puts
    
    puts "⚠️  Warnings: #{@warnings.length}"
    @warnings.each { |msg| puts "  - #{msg}" }
    puts
    
    puts "❌ Errors: #{@errors.length}"
    @errors.each { |msg| puts "  - #{msg}" }
    puts
    
    if @errors.empty?
      puts "🎉 Validation completed with no errors!"
    else
      puts "⚠️  Validation completed with #{@errors.length} error(s)"
      exit 1
    end
  end
end

# Run validation if executed directly
if __FILE__ == $PROGRAM_NAME
  validator = SEOValidator.new
  validator.validate_all
end
