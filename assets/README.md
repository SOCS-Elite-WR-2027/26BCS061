# assets/ — documentation images

This folder stores screenshots and marketing images for BoundaryBuddy used in the project
README, changelog notes, and any store listing. The only committed file here is
`assets/screenshots/.gitkeep`; **no screenshots have been captured or committed yet**.

Documentation screenshots are captured from the running app on a real Android device or
emulator (or a web/desktop preview when needed). They should be PNG files saved in
`screenshots/` using sequential numbered names.

## Suggested screenshot set

These map to the app screens that currently exist and are reachable:

- `screenshots/01-home-dashboard.png` — Home tab: greeting, Start practice, reminders,
  adaptive practice card, progress summary, phrase library button, category cards.
- `screenshots/02-conversation-demo.png` — "Saying No - Warm-up" conversation with Sam,
  suggested responses, typed reply field, and feedback panel.
- `screenshots/03-personal-builder.png` — Personal practice builder with setting/goal/
  difficulty choices and editable preview.
- `screenshots/04-progress.png` — Progress tab: weekly practice, skills summary, and
  reflection summary cards.
- `screenshots/05-phrase-library.png` — Phrase library with search, filters, bookmarks,
  personal phrases, and safety notice.
- `screenshots/06-settings.png` — Settings tab: appearance, spoken practice, gentle
  reminders, data deletion controls, and privacy/support card.

The scenario catalogue screen (`ScenarioCatalogueScreen`) is implemented but not reachable
from the app's navigation yet, so a screenshot of it would require a temporary test harness
and is not part of the current suggested set.

## Capture guidance

- Use real screenshots from the built app; never fabricate or reuse older/placeholder images.
- Before capturing, dismiss dialogs/keyboards unless the screenshot is specifically about
  them, and avoid showing real personal data, private messages, notification contents, or
  microphone permission dialogs containing account details.
- Record which file corresponds to which checkpoint in `CHANGELOG.md` when a screenshot is
  actually captured. If capture fails, state "screenshot not captured" instead of inventing
  one.
- Keep filenames lowercase with two-digit ordering (`01-...`, `02-...`) and PNG format.

## Bundled app assets

This folder is for documentation only. The Flutter app does not currently bundle image or
font assets; it uses Material Icons and system fonts. If the app later needs bundled images
or fonts, place them in `Source-Code/assets/` and register them under `flutter: assets:` in
`Source-Code/pubspec.yaml`.
