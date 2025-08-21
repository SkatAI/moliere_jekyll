# Moliere.love

## run on local
> make jekyll_build_watch
> make run
goto http://0.0.0.0/


## deploy new content

> make jekyll_build_local
> git commit ... ; git push ...


## URL Parameters for Testing

### App Banner
- `?show-banner=true` - Forces the app store banner to show (resets user dismissal)

### Cookie Consent
- `?reset-cookies=true` - Resets cookie consent and shows cookie banner again


## cookies consent

https://manage.cookiebot.com/en/manage

see also: https://www.osano.com/cookieconsent/download/
https://gist.github.com/Chuvisco88/2b446a5c9190b77b41eaafab358223ec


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

