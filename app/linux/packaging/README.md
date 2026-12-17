# Linux packaging

Files for the one-file Linux download, `nouri-x86_64.AppImage`, built by
`.github/workflows/native.yml` (job `linux`):

- `AppRun`: starts the Flutter bundle, which is copied whole into `usr/bin`.
- `nouri.desktop`: the menu entry inside the AppImage.
- `nouri.png`: the 256 px icon, rendered by `tool/render_app_icons.mjs`.
