# CV drop folder

The CV served by the hero's "Download CV" button lives here:

```
assets/docs/Athar_Hasan_Senior_Flutter_Resume_Updated.pdf
```

To publish a new version, add the PDF here and update `profile.cvAssetPath`
in `assets/data/portfolio.json` to match. A new filename also avoids serving
a stale cached CV. The button hides itself when the configured file is missing.

The visitor downloads it under this exact filename, so keep the name presentable.

On Android a bundled asset cannot be handed to an external PDF viewer. Set
`profile.cvUrl` in `assets/data/portfolio.json` to a public link (Drive, Dropbox, GitHub
raw) and the Android build uses that, while the web build keeps serving the bundled file.
