require_relative '../lib/database_connection'

module Jekyll
  class PlaysGenerator < Generator
    safe true
    priority :highest

    def generate(site)
      # Load plays from database
      db = DatabaseConnection.instance
      plays = db.execute("SELECT play_key, title, slug FROM plays ORDER BY play_key")
      
      # Make plays available to templates
      site.data['plays'] = plays
    end
  end
end