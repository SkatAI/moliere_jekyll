#!/bin/bash

echo "=== Starting character image conversion to WebP ==="
echo "Current directory: $(pwd)"

# Process each play directory
for play_dir in assets/images/*/characters; do
    if [ -d "$play_dir" ]; then
        echo ""
        echo "--- Processing directory: $play_dir ---"
        
        # Extract play slug from path
        play_slug=$(basename $(dirname "$play_dir"))
        echo "Play slug: $play_slug"

        # Get play_key from database
        play_key=$(sqlite3 assets/db/moliere.db "SELECT play_key FROM plays WHERE slug='$play_slug';" 2>/dev/null)
        
        if [ ! -z "$play_key" ]; then
            echo "Found play_key: $play_key"
            
            # Convert play_key to lowercase
            play_key_lower=$(echo "$play_key" | tr '[:upper:]' '[:lower:]')
            echo "Lowercase play_key: $play_key_lower"

            # Count PNG files
            png_count=$(ls "$play_dir"/*-circle.png 2>/dev/null | wc -l)
            echo "Found $png_count PNG files to convert"

            # Process each circle PNG file
            for png_file in "$play_dir"/*-circle.png; do
                if [ -f "$png_file" ]; then
                    echo ""
                    echo "  Processing: $(basename "$png_file")"
                    
                    # Extract character name from filename
                    base_name=$(basename "$png_file" -circle.png)
                    echo "  Base name: $base_name"

                    # Remove accents and special characters, convert to lowercase
                    # This handles French accents like é→e, è→e, à→a, etc.
                    char_slug=$(echo "$base_name" | iconv -f UTF-8 -t ASCII//TRANSLIT | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9-]//g')
                    echo "  Character slug: $char_slug"

                    # Construct new filename
                    new_file="${play_dir}/${play_key_lower}_char_${char_slug}.webp"
                    echo "  Target file: $(basename "$new_file")"

                    # Convert PNG to WebP maintaining quality and dimensions
                    echo "  Converting..."
                    if magick "$png_file" -quality 90 "$new_file"; then
                        echo "  ✓ Success: Created $new_file"
                    else
                        echo "  ✗ Error: Failed to convert $png_file"
                    fi
                fi
            done
        else
            echo "WARNING: No play_key found for slug: $play_slug"
        fi
    else
        echo "Skipping non-directory: $play_dir"
    fi
done

echo ""
echo "=== Conversion complete ==="