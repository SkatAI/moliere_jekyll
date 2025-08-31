require 'liquid'

module Jekyll
  module ReferenceLinksFilter
    def transform_references(text, play_slug)
      return text if text.nil? || text.empty?
      
      # Match both [I.2.456] and (I.2.456) patterns, with or without verse numbers
      pattern = /[\[\(]([IVX]+)\.(\d+)(?:\.(\d+))?[\]\)]/
      
      text.gsub(pattern) do |match|
        act_roman = $1
        scene = $2
        verse = $3
        
        # Convert Roman numerals to Arabic
        act_arabic = roman_to_arabic(act_roman)
        
        # Build URL path
        url_path = "/#{play_slug}/acte-#{act_arabic}-scene-#{scene}/"
        url_path += "#v#{verse}" if verse
        
        # Return the link with the original reference as link text
        "<a href=\"#{url_path}\">#{match}</a>"
      end
    end

    def to_roman(number)
      return number.to_s unless number.is_a?(Integer)
      
      case number
      when 1 then 'I'
      when 2 then 'II'
      when 3 then 'III'
      when 4 then 'IV'
      when 5 then 'V'
      when 6 then 'VI'
      when 7 then 'VII'
      when 8 then 'VIII'
      when 9 then 'IX'
      when 10 then 'X'
      else number.to_s
      end
    end

    private

    def roman_to_arabic(roman)
      case roman.upcase
      when 'I' then '1'
      when 'II' then '2' 
      when 'III' then '3'
      when 'IV' then '4'
      when 'V' then '5'
      when 'VI' then '6'
      when 'VII' then '7'
      when 'VIII' then '8'
      when 'IX' then '9'
      when 'X' then '10'
      else roman # fallback to original if not recognized
      end
    end
  end
end

Liquid::Template.register_filter(Jekyll::ReferenceLinksFilter)