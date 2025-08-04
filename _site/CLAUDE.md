# Molière en Français Moderne - Project Documentation

## Overview
This is a Jekyll-based website that presents Molière's classic plays in modern French, making them more accessible to contemporary readers. Each verse from the original plays has a modern French equivalent, facilitating understanding while preserving the essence of Molière's work.

**Live site**: https://moliere.love

## Key Features
- Modern French translations of Molière's plays presented verse-by-verse
- Responsive design for reading on various devices
- Character pages with visual representations
- Scene-by-scene navigation
- SEO-optimized for search visibility

## Technical Stack
- **Static Site Generator**: Jekyll (Ruby-based)
- **Hosting**: DigitalOcean (automatic deployment on push to master)
- **Containerization**: Docker & Docker Compose for local development
- **Plugins**: 
  - jekyll-feed
  - jekyll-sitemap
  - jekyll-paginate
  - jekyll-seo-tag
  - jekyll-last-modified-at

## Project Structure
```
moliere_jekyll/
├── _data/                  # Play data organized by play code
│   ├── AVR/               # L'Avare
│   ├── DJP/               # Dom Juan
│   ├── FSC/               # Les Fourberies de Scapin
│   ├── LMI/               # Le Malade Imaginaire
│   └── MML/               # Le Médecin Malgré Lui
├── _posts/                # Content files
│   ├── blog/              # Blog posts about Molière
│   └── [play-name]/       # Individual scene files
├── _layouts/              # Jekyll templates
├── _includes/             # Reusable components
├── assets/                # Static assets
│   ├── images/            # Images organized by play
│   ├── css/               # Stylesheets
│   └── js/                # JavaScript files
└── _site/                 # Generated site (gitignored)
```

## Development Workflow

### Local Development
1. **Build and watch for changes**:
   ```bash
   make jekyll_build_watch
   ```

2. **Run local server with Docker**:
   ```bash
   make run
   # Site available at http://0.0.0.0/
   ```

3. **Alternative: Jekyll serve directly**:
   ```bash
   make jekyll_serve_local
   # Site available at http://0.0.0.0:4000/
   ```

### Deployment
1. **Build for production**:
   ```bash
   make jekyll_build_local
   ```

2. **Deploy**:
   ```bash
   git add .
   git commit -m "Your commit message"
   git push origin master
   ```
   DigitalOcean automatically detects pushes to master and deploys the site.

## Content Structure

### Plays Currently Available
- **L'Avare** (AVR)
- **Dom Juan** (DJP)
- **Les Fourberies de Scapin** (FSC)
- **Le Malade Imaginaire** (LMI)
- **Le Médecin Malgré Lui** (MML)

### Data Files per Play
Each play requires three data files in `_data/[PLAY_CODE]/`:
1. `[play-name].json` - Complete play text with original and modern versions
2. `personnages-[play-name].yml` - Character information
3. `structure-[play-name].yml` - Play structure (acts and scenes)

### Post Structure
- Main play posts in `_posts/` (e.g., `2023-01-01-l-avare.md`)
- Individual scene posts in `_posts/[play-name]/` (e.g., `2023-07-08-acte-1-scene-1.md`)
- Character and summary pages

## Adding a New Play
See `ADD_NEW_PLAY.md` for detailed instructions. Key steps:
1. Create data files in `_data/[PLAY_CODE]/`
2. Add images in `assets/images/[play-name]/`
3. Create post files for the play and each scene
4. Update navigation in `_includes/menu-header.html`

## SEO Considerations
- Each page has meta descriptions
- Structured data for plays and scenes
- Clean URLs with meaningful slugs
- Sitemap generation via jekyll-sitemap
- Last modified dates tracked

## Important Notes
- **Legacy codebase**: Some parts may not follow modern best practices
- **No tests or linting**: Manual testing required
- **Docker-based development**: Use Docker commands for consistency
- **SEO is critical**: Always consider search optimization when making changes

## Future Plans
- Complete rewrite in React + TypeScript (planned but not immediate)
- Modernization of the build process
- Addition of more Molière plays

## Commands Reference
```bash
make help                 # Show available commands
make jekyll_build_local   # Build for production
make jekyll_build_watch   # Build and watch for changes
make jekyll_serve_local   # Run Jekyll server locally
make build               # Build Docker image
make run                 # Run with Docker
make clean               # Remove Docker image
```

## Troubleshooting
- If Jekyll build fails, check Ruby version compatibility
- For Docker issues, ensure Docker daemon is running
- Character encoding issues: Ensure UTF-8 throughout
- Image paths must be absolute from site root

## Contact
- Email: jean-baptiste@moliere.love
- Site: https://moliere.love