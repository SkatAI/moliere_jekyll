require_relative 'database_connection'

class DatabaseQueries
  def self.db
    DatabaseConnection.instance
  end
  
  # Play queries
  def self.get_play(play_key)
    db.get_first_row("SELECT * FROM plays WHERE play_key = ?", [play_key])
  end
  
  def self.get_all_plays
    db.execute("SELECT * FROM plays ORDER BY play_key")
  end
  
  # Character queries
  def self.get_characters(play_key)
    db.execute("SELECT * FROM characters WHERE play_key = ? ORDER BY name", [play_key])
  end
  
  def self.get_featured_characters(play_key)
    db.execute("SELECT * FROM characters WHERE play_key = ? AND featured = 1 ORDER BY name", [play_key])
  end
  
  def self.get_character(play_key, name)
    db.get_first_row("SELECT * FROM characters WHERE play_key = ? AND name = ?", [play_key, name])
  end
  
  # Scene queries
  def self.get_scenes(play_key)
    db.execute("SELECT * FROM scenes WHERE play_key = ? ORDER BY act, scene", [play_key])
  end
  
  def self.get_scene(play_key, act, scene)
    db.get_first_row("SELECT * FROM scenes WHERE play_key = ? AND act = ? AND scene = ?", [play_key, act, scene])
  end
  
  def self.get_scenes_by_act(play_key, act)
    db.execute("SELECT * FROM scenes WHERE play_key = ? AND act = ? ORDER BY scene", [play_key, act])
  end
  
  # Verse queries
  def self.get_verses(play_key, act = nil, scene = nil)
    if act && scene
      db.execute("SELECT * FROM verses WHERE play_key = ? AND act = ? AND scene = ? ORDER BY verse_id", [play_key, act, scene])
    elsif act
      db.execute("SELECT * FROM verses WHERE play_key = ? AND act = ? ORDER BY verse_id", [play_key, act])
    else
      db.execute("SELECT * FROM verses WHERE play_key = ? ORDER BY verse_id", [play_key])
    end
  end
  
  def self.get_verse(play_key, verse_id)
    db.get_first_row("SELECT * FROM verses WHERE play_key = ? AND verse_id = ?", [play_key, verse_id])
  end
  
  def self.get_verses_by_character(play_key, character_name)
    db.execute("SELECT * FROM verses WHERE play_key = ? AND char = ? ORDER BY verse_id", [play_key, character_name])
  end
  
  # Statistics queries
  def self.get_play_stats(play_key)
    {
      total_verses: db.get_first_value("SELECT COUNT(*) FROM verses WHERE play_key = ?", [play_key]),
      total_scenes: db.get_first_value("SELECT COUNT(*) FROM scenes WHERE play_key = ?", [play_key]),
      total_characters: db.get_first_value("SELECT COUNT(DISTINCT char) FROM verses WHERE play_key = ?", [play_key]),
      acts: db.get_first_value("SELECT COUNT(DISTINCT act) FROM scenes WHERE play_key = ?", [play_key])
    }
  end
  
  def self.get_scene_verse_count(play_key, act, scene)
    db.get_first_value("SELECT COUNT(*) FROM verses WHERE play_key = ? AND act = ? AND scene = ?", [play_key, act, scene])
  end
  
  # Search queries
  def self.search_verses(play_key, search_term, search_modern = true)
    column = search_modern ? "modern" : "original"
    db.execute("SELECT * FROM verses WHERE play_key = ? AND #{column} LIKE ? ORDER BY verse_id", [play_key, "%#{search_term}%"])
  end
  
  def self.search_all_plays(search_term, search_modern = true)
    column = search_modern ? "modern" : "original"
    db.execute("SELECT v.*, p.title as play_title FROM verses v JOIN plays p ON v.play_key = p.play_key WHERE v.#{column} LIKE ? ORDER BY v.play_key, v.verse_id", ["%#{search_term}%"])
  end
end