# Brand source artwork

Build inputs, not app assets. Nothing here is declared in `pubspec.yaml`, so none of it
ships in the app bundle — it exists to generate the icons that do.

| File | What it is |
|---|---|
| `logo_full.png` | The complete lockup: emblem, wordmark, tagline, tech glyphs |
| `app_icon.png` | 1024×1024 emblem on the dark canvas — favicon, PWA, iOS |
| `app_icon_foreground.png` | 1024×1024 emblem, transparent, inset for Android adaptive masking |

`app_icon.png` and `app_icon_foreground.png` are **generated**. Do not hand-edit them.

## Regenerating

After replacing `logo_full.png`:

```bash
dart run tool/generate_brand_icons.dart
```

```bash
dart run flutter_launcher_icons
```

The first script finds the emblem inside the lockup automatically (it prints the bounds it
detected) and crops a square around it, skipping the wordmark below and the `< />` brackets
either side — both are wider than the ring, and including them would force the square crop
to grow vertically until it swallowed the text. If new artwork places the emblem somewhere
unusual, adjust the search window constants at the top of the script.

The second writes `web/favicon.png`, `web/icons/*`, `android/.../mipmap-*/*` and the iOS
`AppIcon.appiconset`. Those generated files are committed — they are what actually ships.
