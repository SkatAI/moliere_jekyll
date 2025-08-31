require_relative '../lib/database_connection'

module Jekyll
  class PlaysGenerator < Generator
    safe true
    priority :highest

    def generate(site)
      # Load plays from database
      db = DatabaseConnection.instance
      plays = db.execute("SELECT play_key, title, slug, quote FROM plays ORDER BY slug ASC")

      # Add button colors for each play
      button_colors = {
        'AVR' => 'purple',
        'DJP' => 'orange',
        'FSC' => 'cyan',
        'LMI' => 'indigo',
        'MIS' => 'success',  # Green for Le Misanthrope
        'MML' => 'salmon',
        'TTF' => 'warning'   # Yellow for Tartuffe
      }

      # Add image paths for each play
      image_paths = {
        'AVR' => 'assets/images/l-avare/lavare.png',
        'DJP' => 'assets/images/dom-juan/dom-juan.png',
        'FSC' => 'assets/images/les-fourberies-de-scapin/les-fourberies-de-scapin.png',
        'LMI' => 'assets/images/le-malade-imaginaire/le-malade-imaginaire.png',
        'MML' => 'assets/images/le-medecin-malgre-lui/scenes/acte-1-scene-1.png',
        'MIS' => '',  # Blank for new play
        'TTF' => ''   # Blank for new play
      }

      plays.each do |play|
        play['button_color'] = button_colors[play['play_key']] || 'primary'
        play['image'] = image_paths[play['play_key']] || ''
      end

      # Debug: Print plays array to terminal
      # puts "\n========== PLAYS FROM DATABASE =========="
      # plays.each do |play|
      #   puts "Play: #{play['play_key']} - #{play['title']}"
      #   puts "  Slug: #{play['slug']}"
      #   puts "  Button Color: #{play['button_color']}"
      #   puts "  Image: #{play['image']}"
      #   puts "  Quote: #{play['quote'][0..100]}..." if play['quote']
      #   puts "---"
      # end
      # puts "Total plays loaded: #{plays.length}"
      # puts "=========================================\n"

      # Make plays available to templates
      site.data['plays'] = plays

      # Load individual play data with joined extra table for play pages
      play_details = {}
      db.execute(
        "SELECT p.play_key, p.slug, p.presentation, e.right_text 
         FROM plays p 
         LEFT JOIN extra e ON p.play_key = e.play_key"
      ).each do |row|
        play_details[row['slug']] = {
          'play_key' => row['play_key'],
          'presentation' => row['presentation'],
          'right_text' => row['right_text']
        }
      end

      # Make individual play details available to templates
      site.data['play_details'] = play_details
    end
  end
end