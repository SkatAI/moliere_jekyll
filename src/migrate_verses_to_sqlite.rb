#!/usr/bin/env ruby

require 'json'
require 'yaml'
require_relative 'lib/database_connection'
require_relative 'lib/slugify'

class VerseMigrator
  include Slugify::Mixin
  
  PLAY_MAPPINGS = {
    'FSC' => {
      name: 'Les Fourberies de Scapin',
      json_file: '_data/FSC/les-fourberies-de-scapin.json'
    },
    'MML' => {
      name: 'Le Médecin Malgré Lui',
      json_file: '_data/MML/le-medecin-malgre-lui.json'
    },
    'LMI' => {
      name: 'Le Malade Imaginaire',
      json_file: '_data/LMI/le-malade-imaginaire.json'
    },
    'AVR' => {
      name: "L'Avare",
      json_file: '_data/AVR/l-avare.json'
    },
    'DJP' => {
      name: 'Dom Juan',
      json_file: '_data/DJP/dom-juan.json'
    }
  }
  
  def initialize
    @db = DatabaseConnection.instance
    @verse_count = 0
    @error_count = 0
  end
  
  def run
    puts "Starting verse migration to SQLite database..."
    puts "=" * 60
    
    # Clear existing verses table
    if prompt_user("Do you want to clear existing verses before migration? (y/n): ")
      clear_verses_table
    end
    
    # Migrate each play
    PLAY_MAPPINGS.each do |play_key, play_info|
      migrate_play_verses(play_key, play_info)
    end
    
    puts "=" * 60
    puts "Migration completed!"
    puts "Total verses migrated: #{@verse_count}"
    puts "Total errors: #{@error_count}"
    
    # Show statistics
    show_statistics
  end
  
  private
  
  def prompt_user(message)
    print message
    response = gets.chomp.downcase
    response == 'y' || response == 'yes'
  end
  
  def clear_verses_table
    puts "\nClearing existing verses..."
    @db.execute("DELETE FROM verses")
    @db.execute("DELETE FROM sqlite_sequence WHERE name='verses'") # Reset autoincrement
    puts "Verses table cleared."
  end
  
  def migrate_play_verses(play_key, play_info)
    puts "\nMigrating #{play_info[:name]} (#{play_key})..."
    
    json_file_path = File.join(File.dirname(__FILE__), play_info[:json_file])
    
    unless File.exist?(json_file_path)
      puts "  ERROR: File not found: #{json_file_path}"
      @error_count += 1
      return
    end
    
    begin
      # Read and parse JSON file
      json_content = File.read(json_file_path, encoding: 'UTF-8')
      verses = JSON.parse(json_content)
      
      play_verse_count = 0
      
      # Begin transaction for better performance
      @db.transaction do
        verses.each do |verse|
          if insert_verse(play_key, verse)
            play_verse_count += 1
            @verse_count += 1
            
            # Show progress every 100 verses
            if play_verse_count % 100 == 0
              print "  #{play_verse_count} verses processed...\r"
              $stdout.flush
            end
          else
            @error_count += 1
          end
        end
      end
      
      puts "  ✓ Migrated #{play_verse_count} verses from #{play_info[:name]}"
      
    rescue JSON::ParserError => e
      puts "  ERROR: Failed to parse JSON file: #{e.message}"
      @error_count += 1
    rescue StandardError => e
      puts "  ERROR: Failed to migrate verses: #{e.message}"
      @error_count += 1
    end
  end
  
  def insert_verse(play_key, verse)
    begin
      # Extract fields from verse
      verse_id = verse['verse_id']
      act = verse['acte'] || verse['act']
      scene = verse['scene']
      character = verse['char']
      original_text = verse['text']
      modern_text = verse['modern']
      
      # Generate character slug
      char_slug = generate_char_slug(play_key, character)
      
      # Prepare SQL insert
      sql = <<-SQL
        INSERT INTO verses (
          play_key, verse_id, act, scene, 
          char, char_slug, original, modern
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
      SQL
      
      # Execute insert
      @db.execute(sql, [
        play_key,
        verse_id,
        act,
        scene,
        character,
        char_slug,
        original_text,
        modern_text
      ])
      
      true
    rescue StandardError => e
      puts "\n  ERROR inserting verse #{verse['verse_id']}: #{e.message}"
      false
    end
  end
  
  def generate_char_slug(play_key, character)
    return nil if character.nil? || character.empty?
    
    # Convert play_key to lowercase and combine with slugified character name
    "#{play_key.downcase}-#{slugify(character)}"
  end
  
  def show_statistics
    puts "\n" + "=" * 60
    puts "Database Statistics:"
    puts "-" * 60
    
    PLAY_MAPPINGS.each do |play_key, play_info|
      count = @db.get_first_value("SELECT COUNT(*) FROM verses WHERE play_key = ?", [play_key])
      puts "#{play_info[:name]} (#{play_key}): #{count} verses"
    end
    
    total = @db.get_first_value("SELECT COUNT(*) FROM verses")
    puts "-" * 60
    puts "Total verses in database: #{total}"
    
    # Show sample verses
    puts "\n" + "=" * 60
    puts "Sample verses (first 3):"
    puts "-" * 60
    
    samples = @db.execute("SELECT play_key, verse_id, act, scene, char, char_slug FROM verses LIMIT 3")
    samples.each do |verse|
      puts "Play: #{verse['play_key']}, Verse: #{verse['verse_id']}, " \
           "Act: #{verse['act']}, Scene: #{verse['scene']}, " \
           "Character: #{verse['char']}, Slug: #{verse['char_slug']}"
    end
  end
end

# Run the migration if this file is executed directly
if __FILE__ == $0
  migrator = VerseMigrator.new
  migrator.run
end