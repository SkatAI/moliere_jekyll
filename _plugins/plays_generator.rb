require_relative '../lib/database_connection'

module Jekyll
  class PlaysGenerator < Generator
    safe true
    priority :highest

    def generate(site)
      # Load plays from database
      db = DatabaseConnection.instance
      plays = db.execute("SELECT play_key, title, slug FROM plays ORDER BY title ASC")
      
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
      
      plays.each do |play|
        play['button_color'] = button_colors[play['play_key']] || 'primary'
      end
      
      # Make plays available to templates
      site.data['plays'] = plays
    end
  end
end