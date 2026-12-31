# Fengus client updates

Release artifacts and auto-update feed for the Fengus client (Windows, Linux, Android).

## Download

Latest release: <https://github.com/PortalTeam-Studios/client-update/releases/latest>

### Arch Linux / CachyOS

```bash
yay -S fengus
# or: paru -S fengus
```

### Debian / Ubuntu

```bash
echo 'deb [trusted=yes] https://raw.githubusercontent.com/PortalTeam-Studios/client-update/refs/heads/main/docs/apt stable main' | sudo tee /etc/apt/sources.list.d/fengus.list
sudo apt update && sudo apt install fengus
```

Or install the `.deb` directly: `sudo apt install ./Fengus-Debian-Ubuntu-x86_64.deb`

### Fedora / RHEL

```bash
sudo tee /etc/yum.repos.d/fengus.repo >/dev/null <<'EOF'
[fengus]
name=Fengus
baseurl=https://raw.githubusercontent.com/PortalTeam-Studios/client-update/refs/heads/main/docs/rpm
enabled=1
gpgcheck=0
EOF
sudo dnf install fengus
```

Or install the `.rpm` directly: `sudo dnf install ./Fengus-Fedora-RHEL-x86_64.rpm`

### Linux AppImage

```bash
chmod +x Fengus-Linux-x86_64.AppImage
./Fengus-Linux-x86_64.AppImage
```

### Windows

Download and run `Fengus-Windows-x86-Setup.exe`. If SmartScreen warns, choose **More info → Run anyway**.

### Android

Install `Fengus-Android.apk`.

## Auto update

Clients read `latest.json` from:

`https://raw.githubusercontent.com/PortalTeam-Studios/client-update/refs/heads/main/latest.json`

and verify the downloaded asset's SHA-256 before installing.

## License

Fengus is proprietary software; see [LICENSE](LICENSE).
