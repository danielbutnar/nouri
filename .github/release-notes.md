Test builds of Nouri from commit {SHA}. Free and unpublished, not from any app store, so each system asks once whether you trust Nouri.

## Windows: `nouri-windows-setup.exe`
1. Download `nouri-windows-setup.exe` and open it.
2. Windows says "Windows protected your PC": click **More info**, then **Run anyway**. (Nouri is not code-signed; signing costs money.)
3. Click through the installer (no administrator password needed) and leave **Launch Nouri** ticked. Nouri is in the Start menu from then on. To update, run a newer setup file; your data stays.

*RO: Descarcă `nouri-windows-setup.exe` și deschide-l. Dacă Windows avertizează, apasă pe „Mai multe informații”, apoi pe butonul care rulează programul oricum, și instalează.*

Advanced: `nouri-windows-x64.zip` is the same app without an installer. Right-click it › **Extract All** first, then open `Nouri\nouri.exe` from the extracted folder. Opening it from inside the zip does not work.

## Android: `nouri-android.apk`
1. Download `nouri-android.apk` on the phone and open it.
2. Allow your browser or Files app to **install unknown apps** when Android asks (Settings opens; turn it on, go back).
3. Tap **Install**. Play Protect may warn about an unknown app: choose **Install anyway**.

{ANDROID_SIGNING}

*RO: Descarcă `nouri-android.apk` pe telefon și deschide-l. Permite instalarea aplicațiilor din surse necunoscute când îți cere telefonul, apoi instalează.*

## Linux: `nouri-x86_64.AppImage`
1. Download `nouri-x86_64.AppImage`.
2. Make it runnable: right-click › Properties › Permissions › **Allow executing as program** (or `chmod +x nouri-x86_64.AppImage`).
3. Double-click it. If it says FUSE is missing, run `./nouri-x86_64.AppImage --appimage-extract-and-run` or install `libfuse2`.

*RO: Descarcă fișierul, permite-i să ruleze ca program, apoi deschide-l cu dublu clic.*

Advanced: `nouri-linux-x64.tar.gz` holds the plain bundle; unpack it and run `bundle/nouri`. Needs GTK 3.

## macOS: `nouri-macos.dmg`
1. Open `nouri-macos.dmg` and drag **Nouri** onto **Applications**.
2. Open Nouri from Applications. macOS says it cannot check it: click **Done**, then open **System Settings › Privacy & Security** and click **Open Anyway** next to Nouri.

*RO: Deschide `nouri-macos.dmg` și trage Nouri în Applications. La prima pornire, deschide-l oricum din setările de confidențialitate și securitate ale sistemului.*

Advanced: `nouri-macos.zip` holds the same `Nouri.app`.

## iPhone
Use the web app: https://danielbutnar.github.io/nouri/ (Safari › Share › Add to Home Screen).
