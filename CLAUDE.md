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
- **Hosting**: DigitalOcean App Platform (Docker-based automatic deployment)
- **Containerization**: Docker (both local development and production)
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
└── _site/                 # Generated site (committed to Git for deployment)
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
The deployment process uses Docker containers both locally and in production:

1. **Build for production**:
   ```bash
   JEKYLL_ENV=production bundle exec jekyll build
   # Or use the Makefile shortcut:
   make jekyll_build_prod
   ```

2. **Deploy**:
   ```bash
   git add .
   git commit -m "Your commit message"
   git push origin master
   ```

3. **Automatic DigitalOcean Deployment**:
   - DigitalOcean App Platform detects the push to master
   - Uses the local `Dockerfile` to build a production container
   - The Dockerfile copies the custom `nginx.conf` and `_site` folder to an nginx container
   - Automatically deploys the containerized site with optimized nginx configuration

**Important**: The `_site` folder must be committed to Git (it's not gitignored) because DigitalOcean's build process relies on the pre-built Jekyll site.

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

## Dual Compliance Mode System

The website supports two compliance modes for testing the impact of GDPR requirements on analytics collection:

### Compliance Modes

#### Full Mode (Default - `compliance_mode: 'full'`)
- **Complete GDPR compliance** with user consent banners
- **Cookie consent required** before analytics loading
- **AdSense enabled** (when user consents)
- **Granular cookie controls** (Accept/Reject/Customize options)
- **User choice persistence** with localStorage
- **Settings modal** for preference management
- **Footer settings link** for changing preferences

#### Simple Mode (`compliance_mode: 'simple'`)
- **Basic informational notice** about cookie usage
- **No consent required** - analytics load automatically
- **AdSense completely disabled** (no ad scripts loaded)
- **Simple dismissible notice** with "Compris" button
- **Analytics granted by default** for maximum data collection
- **Minimal user friction** for comparison testing

### Switching Between Modes

**1. Edit Configuration** (Primary Method):
```yaml
# In _config.yml, change this line:
compliance_mode: 'full'    # Full GDPR compliance
# OR
compliance_mode: 'simple'  # Simple mode for testing
```

**2. Rebuild Site**:
```bash
# For local testing:
make jekyll_build_watch

# For production deployment:
make jekyll_build_prod
```

### Files Affected by Mode Switch

**Core Implementation Files** (automatically switch based on config):
- `_includes/tracking-header.html` - Analytics loading logic
- `_includes/cookie-consent.html` - Cookie banner/notice display  
- `_layouts/default.html` - AdSense script inclusion + footer links

**Protected GDPR Code**:
All GDPR compliance code is wrapped with protective comments:
```html
<!-- *** PROTECTED GDPR CODE - DO NOT DELETE *** -->
[GDPR implementation code]
<!-- *** END PROTECTED GDPR CODE *** -->
```

### Testing & Validation

**Testing Simple Mode**:
- Analytics should load immediately on page load
- Simple dismissible notice should appear
- No consent buttons should be visible  
- No AdSense scripts should load
- Google Analytics data collection should be automatic

**Testing Full Mode**:
- Cookie consent banner should appear
- Analytics only load after user consent
- All three consent options should work (Accept/Reject/Customize)
- AdSense should load after consent (if enabled)
- Settings modal should be functional
- Footer settings link should appear after consent

**Reset Testing**:
Both modes support URL parameters for testing:
- `?reset-cookies=true` - Clears consent/notice preferences
- Useful for testing both modes from fresh state

### Analytics Impact Testing

**Purpose**: Compare analytics data collection between modes:

1. **Baseline Period**: Run in simple mode for X days
2. **Comparison Period**: Switch to full mode for X days  
3. **Analysis**: Compare user numbers, session data, bounce rates
4. **Decision**: Keep mode that best balances compliance and data quality

### Important Notes

⚠️ **Before Switching to Production**:
- Test both modes locally first
- Clear browser data when switching for testing
- Verify analytics tracking in both modes
- Check that ads are properly disabled in simple mode

⚠️ **Code Protection**:
- All GDPR code is preserved when in simple mode
- Protected comments prevent accidental deletion
- Easy to switch back to full compliance
- No code rewriting required for mode switches

⚠️ **Legal Considerations**:
- Simple mode may not be GDPR compliant for EU traffic
- Use only for temporary testing periods
- Consider geographic analytics data when evaluating
- Consult legal advice for compliance requirements

## Future Plans
- Complete rewrite in React + TypeScript (planned but not immediate)
- Modernization of the build process
- Addition of more Molière plays

## Commands Reference
```bash
make help                 # Show available commands
make jekyll_build_prod    # Build for production (JEKYLL_ENV=production)
make jekyll_build_watch   # Build and watch for changes
make jekyll_serve_local   # Run Jekyll server locally
make build               # Build Docker image (for local nginx testing)
make run                 # Run with Docker (serves _site via nginx)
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