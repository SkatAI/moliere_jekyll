# Moliere.love

## Run Locally

### Option 1: Docker (matches production)
```bash
make jekyll_build_prod  # Build with production settings
make build             # Build Docker image
make run               # Run nginx container
```
Go to http://0.0.0.0/

### Option 2: Jekyll development server
```bash
make jekyll_serve_local  # Live reload on port 4000
```
Go to http://0.0.0.0:4000/

### Option 3: Build and watch
```bash
make jekyll_build_watch  # Watch for changes and rebuild
```

## Deploy New Content

1. **Build for production**:
   ```bash
   make jekyll_build_prod
   # This runs: JEKYLL_ENV=production bundle exec jekyll build
   ```

2. **Commit and push** (including the built `_site` folder):
   ```bash
   git add .
   git commit -m "Your changes"
   git push origin master
   ```

3. **Automatic deployment**: DigitalOcean App Platform automatically:
   - Detects the push to master
   - Uses the `Dockerfile` to build a production container
   - Copies the `_site` folder to nginx
   - Deploys the site


## URL Parameters for Testing

### App Banner
- `?show-banner=true` - Forces the app store banner to show (resets user dismissal)

### Cookie Consent
- `?reset-cookies=true` - Resets cookie consent and shows cookie banner again



## New play

* Content in  _data_
   - <play>.json
   - personnages- <play>.json
   - structure- <play>.json

* images in assets/images/<play>
   - play image
   - characters
   - scenes

* Folders in
   - assets/images/<play>
   - posts/<play>

* pages:
   - posts/<play>/ 1 file per scene with summary
   - posts/<play>.md


### Documentation

[How to install & use](https://bootstrapstarter.com/bootstrap-templates/mundana-theme-jekyll/)

