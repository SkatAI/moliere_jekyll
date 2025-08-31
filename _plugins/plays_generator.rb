require_relative '../lib/database_connection'

module Jekyll
  class PlaysGenerator < Generator
    safe true
    priority :highest

    def generate(site)
      # Load plays from database
      db = DatabaseConnection.instance
      plays = db.execute("SELECT play_key, title, subtitle, slug, quote FROM plays ORDER BY slug ASC")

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

      # Make plays available to templates
      site.data['plays'] = plays

      # Load individual play data with joined extra table for play pages
      play_details = {}
      db.execute(
        "SELECT p.play_key, p.slug, p.presentation, p.detailed_summary, e.right_text, e.personnages
        FROM plays p
        LEFT JOIN extra e ON p.play_key = e.play_key"
        ).each do |row|
          play_details[row['slug']] = {
            'play_key' => row['play_key'],
            'presentation' => row['presentation'],
            'detailed_summary' => row['detailed_summary'],
            'right_text' => row['right_text'],
            'personnages' => row['personnages'],
            'graph_network' => 'graph-characters.png'
        }
      end

      # Make individual play details available to templates
      site.data['play_details'] = play_details

      # Load featured scenes for each play
      featured_scenes = {}
      db.execute(
        "SELECT p.slug, s.act, s.scene, s.title, s.subtitle, s.summary
         FROM plays p
         JOIN scenes s ON p.play_key = s.play_key
         WHERE s.featured = 1
         ORDER BY p.slug, s.act, s.scene"
      ).each do |row|
        play_slug = row['slug']
        featured_scenes[play_slug] ||= []
        featured_scenes[play_slug] << {
          'act' => row['act'],
          'scene' => row['scene'],
          'title' => row['title'],
          'subtitle' => row['subtitle'],
          'summary' => row['summary']
        }
      end

      # Make featured scenes available to templates
      site.data['featured_scenes'] = featured_scenes

      # Load all scenes for resume pages (scene by scene)
      scenes_by_play = {}
      db.execute(
        "SELECT p.slug, s.act, s.scene, s.title, s.subtitle, s.summary, s.featured
         FROM plays p
         JOIN scenes s ON p.play_key = s.play_key
         ORDER BY p.slug, s.act, s.scene"
      ).each do |row|
        play_slug = row['slug']
        scenes_by_play[play_slug] ||= []
        scenes_by_play[play_slug] << {
          'act' => row['act'],
          'scene' => row['scene'],
          'title' => row['title'],
          'subtitle' => row['subtitle'],
          'summary' => row['summary'],
          'featured' => row['featured']
        }
      end

      # Make scenes by play available to templates
      site.data['scenes_by_play'] = scenes_by_play

      # Charaters

      characters = {}

      db.execute(
        "SELECT c.*, p.slug as play_slug FROM characters c
        join plays p on c.play_key = p.play_key
        ORDER BY c.play_key, c.principal desc, c.featured desc, c.slug ASC"
      ).each do |row|
        characters[row['play_slug']] ||= []
        characters[row['play_slug']] << {
          'char_slug' => row['slug'],
          'name' => row['name'],
          'principal' => row['principal'],
          'featured' => row['featured'],
          'bio' => row['bio'],
          'long_bio' => row['long_bio'],
          'avatar' => "/assets/images/#{row['play_slug']}/characters/#{row['slug']}.webp"
        }
      end
      site.data['characters'] = characters

      # Load individual scenes with verses and character data for scene pages
      individual_scenes = {}

      # Load scenes with their metadata
      db.execute(
        "SELECT p.slug as play_slug, s.act, s.scene, s.title, s.subtitle, s.summary, s.character_slugs
         FROM plays p
         JOIN scenes s ON p.play_key = s.play_key"
      ).each do |scene_row|
        scene_key = "#{scene_row['play_slug']}-act-#{scene_row['act']}-scene-#{scene_row['scene']}"

        # Parse character slugs and link to character data
        scene_characters = []
        if scene_row['character_slugs'] && !scene_row['character_slugs'].empty?
          character_slugs = scene_row['character_slugs'].split(',')
          character_slugs.each do |char_slug|
            char_slug = char_slug.strip
            # Find character in the characters data we already loaded
            play_chars = characters[scene_row['play_slug']] || []
            character = play_chars.find { |c| c['char_slug'] == char_slug }
            scene_characters << character if character
          end
        end

        # Load verses for this scene
        scene_verses = []
        db.execute(
          "SELECT verse_id, char_slug, char, modern, original
           FROM verses
           WHERE play_key = (SELECT play_key FROM plays WHERE slug = ?)
           AND act = ? AND scene = ?
           ORDER BY verse_id ASC",
          [scene_row['play_slug'], scene_row['act'], scene_row['scene']]
        ).each do |verse_row|
          scene_verses << {
            'verse_id' => verse_row['verse_id'],
            'char_slug' => verse_row['char_slug'],
            'char' => verse_row['char'],
            'modern' => verse_row['modern'],
            'original' => verse_row['original']
          }
        end

        individual_scenes[scene_key] = {
          'title' => scene_row['title'],
          'subtitle' => scene_row['subtitle'],
          'summary' => scene_row['summary'],
          'characters' => scene_characters,
          'verses' => scene_verses
        }
      end

      # Make individual scenes available to templates
      site.data['individual_scenes'] = individual_scenes
    end
  end
end