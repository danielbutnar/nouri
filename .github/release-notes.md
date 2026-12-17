Test builds of Nouri from commit {SHA}. Free and unpublished, not from any app store, so each system asks once whether you trust Nouri.

## Windows: `nouri-windows-setup.exe`
1. Download `nouri-windows-setup.exe`. If the browser says it isn't commonly downloaded: in Edge, **…** › **Keep** › **Show more** › **Keep anyway**; in Chrome, **Keep**. Then open it.
2. Windows says "Windows protected your PC": click **More info**, then **Run anyway**. (Nouri is not code-signed; signing costs money.)
3. Click through the installer (no administrator password needed) and leave **Launch Nouri** ticked. Nouri is in the Start menu from then on. To update, run a newer setup file; your data stays. Each new version asks steps 1–2 again.

*RO: Descarcă `nouri-windows-setup.exe`. Dacă browserul spune că fișierul nu este descărcat frecvent, alege să-l păstrezi („Keep”). Deschide-l; dacă Windows avertizează, apasă „Mai multe informații”, apoi butonul care îl rulează oricum („Run anyway”), și instalează.*

Advanced: `nouri-windows-x64.zip` is the same app without an installer. Right-click it › **Extract All** first, then open `Nouri\nouri.exe` from the extracted folder (Windows asks More info › Run anyway the first time). Opening it from inside the zip does not work.

## Android: `nouri-android.apk`
1. Download `nouri-android.apk` on the phone. If Chrome warns the file might be harmful, tap **Download anyway**. Then open it.
2. Allow your browser or Files app to **install unknown apps** when Android asks (Settings opens; turn it on, go back).
3. Tap **Install**. If Play Protect asks, tap **Install without scanning** (or **More details › Install anyway**).

{ANDROID_SIGNING}

*RO: Descarcă `nouri-android.apk` pe telefon și deschide-l. Permite instalarea aplicațiilor din surse necunoscute când îți cere telefonul, apoi instalează. O singură dată: dacă ai deja un Nouri de test mai vechi, dezinstalează-l întâi (datele lui de pe telefon se pierd).*

## Linux: `nouri-x86_64.AppImage`
1. Download `nouri-x86_64.AppImage`.
2. Make it runnable: right-click › Properties › turn on **Executable as Program** (GNOME) or **Is executable** (KDE), or run `chmod +x nouri-x86_64.AppImage`.
3. Double-click it, or run `./nouri-x86_64.AppImage`. If it says FUSE is missing, install the `fuse3` package, or run `./nouri-x86_64.AppImage --appimage-extract-and-run`.

Runs on Ubuntu 22.04, Debian 12, Fedora 36, Linux Mint 21 or newer (glibc 2.35+), with GTK 3.

*RO: Descarcă fișierul, permite-i să ruleze ca program, apoi deschide-l cu dublu clic.*

Advanced: `nouri-linux-x64.tar.gz` holds the plain bundle; unpack it and run `bundle/nouri`. Needs GTK 3.

## macOS: `nouri-macos.dmg`
1. Open `nouri-macos.dmg` and drag **Nouri** onto **Applications**.
2. Open Nouri from Applications. macOS says it cannot check it: click **Done** (or **OK**), then open **System Settings › Privacy & Security** and click **Open Anyway** next to Nouri. On macOS 14 or older you can instead right-click Nouri › **Open** › **Open**.

*RO: Deschide `nouri-macos.dmg` și trage Nouri în Applications. La prima pornire, deschide-l oricum din setările de confidențialitate și securitate ale sistemului.*

Advanced: `nouri-macos.zip` holds the same `Nouri.app`.

## iPhone
Use the web app: https://danielbutnar.github.io/nouri/ (Safari › Share › Add to Home Screen).
