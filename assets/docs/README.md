# CV drop folder

The CV served by the hero's "Download CV" button lives here:

```
assets/docs/Athar_Hasan_Senior_Flutter_resume.pdf
```

To publish a new version, replace that file. If you rename it, update
`profile.cvAssetPath` in `assets/data/portfolio.json` to match — the button hides itself
when the configured file is missing, so the page never offers a broken download.

The visitor downloads it under this exact filename, so keep the name presentable.

On Android a bundled asset cannot be handed to an external PDF viewer. Set
`profile.cvUrl` in `assets/data/portfolio.json` to a public link (Drive, Dropbox, GitHub
raw) and the Android build uses that, while the web build keeps serving the bundled file.
