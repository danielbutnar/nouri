# Linux packaging

Files for the one-file Linux download, `nouri-x86_64.AppImage`, built by
`.github/workflows/native.yml` (job `linux`, appimagetool 1.9.0 and
type2-runtime 20251108, both pinned by sha256):

- `AppRun`: starts the Flutter bundle, which is copied whole into `usr/bin`.
  `--add-to-menu` / `--remove-from-menu` add or remove a menu entry for the
  current user, pointing at the AppImage file.
- `app.nouri.nouri.desktop`: the menu entry. Its name is the app id GTK
  reports (`APPLICATION_ID` in `linux/CMakeLists.txt`), so Wayland desktops
  match the window to it.
- `app.nouri.nouri.png`: the 256 px icon, rendered by `tool/render_app_icons.mjs`.
