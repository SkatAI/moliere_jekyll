# Reusable slugify utility for the entire site
module Slugify
  def self.slugify(text)
    return '' if text.nil? || text.empty?
    
    # Remove any HTML tags
    text = text.gsub(/<[^>]*>/, '')
    
    # Convert to lowercase
    text = text.downcase
    
    # Replace accented characters with their non-accented equivalents
    replacements = {
      'à' => 'a', 'á' => 'a', 'â' => 'a', 'ã' => 'a', 'ä' => 'a', 'å' => 'a',
      'è' => 'e', 'é' => 'e', 'ê' => 'e', 'ë' => 'e',
      'ì' => 'i', 'í' => 'i', 'î' => 'i', 'ï' => 'i',
      'ò' => 'o', 'ó' => 'o', 'ô' => 'o', 'õ' => 'o', 'ö' => 'o',
      'ù' => 'u', 'ú' => 'u', 'û' => 'u', 'ü' => 'u',
      'ñ' => 'n', 'ç' => 'c',
      'œ' => 'oe', 'æ' => 'ae'
    }
    
    replacements.each do |accented, plain|
      text = text.gsub(accented, plain)
    end
    
    # Replace any non-alphanumeric character with a hyphen
    text = text.gsub(/[^a-z0-9]+/, '-')
    
    # Remove leading and trailing hyphens
    text = text.gsub(/^-+|-+$/, '')
    
    # Replace multiple consecutive hyphens with a single one
    text = text.gsub(/-+/, '-')
    
    text
  end
  
  # Convenience method to be included in classes
  module Mixin
    def slugify(text)
      Slugify.slugify(text)
    end
  end
end