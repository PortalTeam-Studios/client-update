#!/usr/bin/env python3
import argparse, base64, gzip, hashlib, json, os, shutil, subprocess, sys, time

REPO_URL = "https://github.com/PortalTeam-Studios/client-update"
RAW_URL = "https://raw.githubusercontent.com/PortalTeam-Studios/client-update/refs/heads/main"
REL_URL = REPO_URL + "/releases/download/v{ver}"

def sha256_file(p):
    h = hashlib.sha256()
    with open(p, 'rb') as f:
        for chunk in iter(lambda: f.read(1 << 20), b''):
            h.update(chunk)
    return h.hexdigest()

def sri(p):
    d = hashlib.sha256(open(p, 'rb').read()).digest()
    return "sha256-" + base64.b64encode(d).decode()

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--version', required=True)
    ap.add_argument('--dist', required=True)
    ap.add_argument('--repo', default=os.getcwd())
    a = ap.parse_args()
    ver = a.version
    repo = a.repo
    dist = a.dist
    files = {
        'windows': ('Fengus-Windows-x86-Setup.exe', 'Fengus-Windows-x86-Setup.exe'),
        'appimage': ('Fengus-Linux-x86_64.AppImage', 'Fengus-Linux-x86_64.AppImage'),
        'deb': ('Fengus-Debian-Ubuntu-x86_64.deb', 'Fengus-Debian-Ubuntu-x86_64.deb'),
        'rpm': ('Fengus-Fedora-RHEL-x86_64.rpm', 'Fengus-Fedora-RHEL-x86_64.rpm'),
        'apk': ('Fengus-Android.apk', 'Fengus-Android.apk'),
    }
    assets = {}
    for key, (fn, _) in files.items():
        p = os.path.join(dist, fn)
        if not os.path.isfile(p):
            sys.exit("missing artifact: " + p)
        assets[key] = {
            'file': fn,
            'url': REL_URL.format(ver=ver) + '/' + fn,
            'sha256': sha256_file(p),
            'size': os.path.getsize(p),
        }
    latest = {
        'version': ver,
        'androidVersionCode': int(ver.replace('.', '')) * 10 if False else 0,
        'released': time.strftime('%Y-%m-%d'),
        'assets': assets,
    }
    # Android versionCode matches gradle scheme: major*100000 + minor*1000 + patch
    parts = [int(x) for x in ver.split('.')[:3]]
    latest['androidVersionCode'] = parts[0] * 100000 + parts[1] * 1000 + parts[2]
    with open(os.path.join(repo, 'latest.json'), 'w') as f:
        json.dump(latest, f, indent=2)
        f.write('\n')
    with open(os.path.join(repo, 'VERSION'), 'w') as f:
        f.write(ver + '\n')

    # AUR
    aur = os.path.join(repo, 'aur')
    os.makedirs(aur, exist_ok=True)
    shutil.copy(os.path.join(repo, 'packaging/linux/fengus-wrapper.sh'), os.path.join(aur, 'fengus-wrapper.sh'))
    shutil.copy(os.path.join(repo, 'packaging/linux/fengus.desktop'), os.path.join(aur, 'fengus.desktop'))
    shutil.copy(os.path.join(repo, 'packaging/linux/icon.png'), os.path.join(aur, 'fengus.png'))
    shutil.copy(os.path.join(repo, 'LICENSE'), os.path.join(aur, 'LICENSE'))
    apkimg = os.path.join(dist, 'Fengus-Linux-x86_64.AppImage')
    wrapper = os.path.join(aur, 'fengus-wrapper.sh')
    pkgsrc = [
        ('Fengus-Linux-x86_64.AppImage', REL_URL.format(ver=ver) + '/Fengus-Linux-x86_64.AppImage'),
        ('fengus-wrapper.sh', None),
        ('fengus.desktop', None),
        ('fengus.png', None),
        ('LICENSE', None),
    ]
    pkgbuild = f'''pkgname=fengus
pkgver={ver}
pkgrel=1
pkgdesc="Fengus client launcher with automatic updates"
arch=('x86_64')
url="{REPO_URL}"
license=('custom:Proprietary')
depends=('fuse2')
provides=('fengus')
conflicts=('fengus')
noextract=('Fengus-Linux-x86_64.AppImage')
options=('!strip')
source=('Fengus-Linux-x86_64.AppImage::https://github.com/PortalTeam-Studios/client-update/releases/download/v${{pkgver}}/Fengus-Linux-x86_64.AppImage'
        'fengus-wrapper.sh'
        'fengus.desktop'
        'fengus.png'
        'LICENSE')
sha256sums=('{sha256_file(apkimg)}'
            '{sha256_file(wrapper)}'
            '{sha256_file(os.path.join(aur, "fengus.desktop"))}'
            '{sha256_file(os.path.join(aur, "fengus.png"))}'
            '{sha256_file(os.path.join(aur, "LICENSE"))}')

package() {{
  install -Dm755 "$srcdir/Fengus-Linux-x86_64.AppImage" "$pkgdir/opt/fengus/game.AppImage"
  install -Dm755 "$srcdir/fengus-wrapper.sh" "$pkgdir/usr/bin/fengus"
  install -Dm644 "$srcdir/fengus.desktop" "$pkgdir/usr/share/applications/com.portalteam.fengus.launcher.desktop"
  install -Dm644 "$srcdir/fengus.png" "$pkgdir/usr/share/icons/hicolor/256x256/apps/fengus.png"
  install -Dm644 "$srcdir/LICENSE" "$pkgdir/usr/share/licenses/fengus/LICENSE"
}}
'''
    with open(os.path.join(aur, 'PKGBUILD'), 'w') as f:
        f.write(pkgbuild)
    srcinfo = f'''pkgbase = fengus
\tpkgdesc = Fengus client launcher with automatic updates
\tpkgver = {ver}
\tpkgrel = 1
\turl = {REPO_URL}
\tarch = x86_64
\tlicense = custom:Proprietary
\tprovides = fengus
\tconflicts = fengus
\tdepends = fuse2
\toptions = !strip
\tnoextract = Fengus-Linux-x86_64.AppImage
\tsource = Fengus-Linux-x86_64.AppImage::https://github.com/PortalTeam-Studios/client-update/releases/download/v{ver}/Fengus-Linux-x86_64.AppImage
\tsource = fengus-wrapper.sh
\tsource = fengus.desktop
\tsource = fengus.png
\tsource = LICENSE
\tsha256sums = {sha256_file(apkimg)}
\tsha256sums = {sha256_file(wrapper)}
\tsha256sums = {sha256_file(os.path.join(aur, "fengus.desktop"))}
\tsha256sums = {sha256_file(os.path.join(aur, "fengus.png"))}
\tsha256sums = {sha256_file(os.path.join(aur, "LICENSE"))}

pkgname = fengus
'''
    with open(os.path.join(aur, '.SRCINFO'), 'w') as f:
        f.write(srcinfo)

    # Nix hash file
    nixdir = os.path.join(repo, 'packaging/nix')
    os.makedirs(nixdir, exist_ok=True)
    with open(os.path.join(nixdir, 'release.nix'), 'w') as f:
        f.write('{\n')
        f.write(f'  version = "{ver}";\n')
        f.write(f'  appimageUrl = "{REL_URL.format(ver=ver)}/Fengus-Linux-x86_64.AppImage";\n')
        f.write(f'  appimageHash = "{sri(apkimg)}";\n')
        f.write('}\n')

    # APT repo
    docs = os.path.join(repo, 'docs')
    apt = os.path.join(docs, 'apt')
    pooldir = os.path.join(apt, 'pool/main/f/fengus')
    os.makedirs(pooldir, exist_ok=True)
    deb = os.path.join(dist, 'Fengus-Debian-Ubuntu-x86_64.deb')
    debname = f'fengus_{ver}_amd64.deb'
    shutil.copy(deb, os.path.join(pooldir, debname))
    pkgs = f'''Package: fengus
Version: {ver}
Architecture: amd64
Maintainer: PortalTeam Studios <noreply@portalteam.invalid>
Filename: pool/main/f/fengus/{debname}
Size: {os.path.getsize(deb)}
SHA256: {sha256_file(deb)}
Section: games
Priority: optional
Description: Fengus client launcher with automatic updates
 Fengus launcher bundle. Game files are not included.
'''
    dists = os.path.join(apt, 'dists/stable')
    os.makedirs(os.path.join(dists, 'main/binary-amd64'), exist_ok=True)
    open(os.path.join(dists, 'main/binary-amd64/Packages'), 'w').write(pkgs)
    with gzip.GzipFile(os.path.join(dists, 'main/binary-amd64/Packages.gz'), 'wb', mtime=0) as gz:
        gz.write(pkgs.encode())
    rel_lines = [
        'Origin: Fengus', 'Label: Fengus', 'Suite: stable', 'Codename: stable',
        'Architectures: amd64', 'Components: main',
        'Date: ' + time.strftime('%a, %d %b %Y %H:%M:%S UTC', time.gmtime()),
    ]
    for relpath in ['main/binary-amd64/Packages', 'main/binary-amd64/Packages.gz']:
        data = open(os.path.join(dists, relpath), 'rb').read()
        rel_lines.append(f' {hashlib.md5(data).hexdigest()} {len(data)} {relpath}')
    rel_lines.append('SHA256:')
    for relpath in ['main/binary-amd64/Packages', 'main/binary-amd64/Packages.gz']:
        data = open(os.path.join(dists, relpath), 'rb').read()
        rel_lines.append(f' {hashlib.sha256(data).hexdigest()} {len(data)} {relpath}')
    open(os.path.join(dists, 'Release'), 'w').write('\n'.join(rel_lines) + '\n')
    open(os.path.join(docs, '.nojekyll'), 'w').write('')

    # RPM repo (minimal repodata)
    rpmdir = os.path.join(docs, 'rpm')
    os.makedirs(os.path.join(rpmdir, 'x86_64'), exist_ok=True)
    os.makedirs(os.path.join(rpmdir, 'repodata'), exist_ok=True)
    rpm = os.path.join(dist, 'Fengus-Fedora-RHEL-x86_64.rpm')
    rpmname = f'fengus-{ver}-1.x86_64.rpm'
    shutil.copy(rpm, os.path.join(rpmdir, 'x86_64', rpmname))
    rpm_sha = sha256_file(rpm)
    rpm_size = os.path.getsize(rpm)
    primary = f'''<?xml version="1.0" encoding="UTF-8"?>
<metadata xmlns="http://linux.duke.edu/metadata/common" xmlns:rpm="http://linux.duke.edu/metadata/rpm" packages="1">
<package type="rpm">
  <name>fengus</name>
  <arch>x86_64</arch>
  <version epoch="0" ver="{ver}" rel="1"/>
  <checksum type="sha256" pkgid="{rpm_sha}">{rpm_sha}</checksum>
  <summary>Fengus client launcher with automatic updates</summary>
  <description>Fengus launcher bundle. Game files are not included.</description>
  <packager>PortalTeam Studios</packager>
  <url>{REPO_URL}</url>
  <time file="0" build="{int(time.time())}"/>
  <size package="{rpm_size}" installed="{rpm_size}" archive="{rpm_size}"/>
  <location href="x86_64/{rpmname}"/>
  <format>
    <rpm:license>Proprietary</rpm:license>
    <rpm:group>Applications/System</rpm:group>
    <rpm:buildhost>portalteam</rpm:buildhost>
    <rpm:sourcerpm>fengus-{ver}-1.src.rpm</rpm:sourcerpm>
    <rpm:provides><rpm:entry name="fengus" flags="EQ" epoch="0" ver="{ver}" rel="1"/></rpm:provides>
  </format>
</package>
</metadata>
'''
    empty = '''<?xml version="1.0" encoding="UTF-8"?>
<filelists xmlns="http://linux.duke.edu/metadata/filelists" packages="0"></filelists>
'''
    other = '''<?xml version="1.0" encoding="UTF-8"?>
<otherdata xmlns="http://linux.duke.edu/metadata/other" packages="0"></otherdata>
'''
    def wgz(name, text):
        with gzip.GzipFile(os.path.join(rpmdir, 'repodata', name), 'wb', mtime=0) as gz:
            gz.write(text.encode())
    wgz('primary.xml.gz', primary)
    wgz('filelists.xml.gz', empty)
    wgz('other.xml.gz', other)
    def gzsha(name):
        d = open(os.path.join(rpmdir, 'repodata', name), 'rb').read()
        return hashlib.sha256(d).hexdigest(), len(d), name
    entries = [gzsha('primary.xml.gz'), gzsha('filelists.xml.gz'), gzsha('other.xml.gz')]
    repomd = ['<?xml version="1.0" encoding="UTF-8"?>', '<repomd xmlns="http://linux.duke.edu/metadata/repo">']
    for typ, name in [('primary', 'primary.xml.gz'), ('filelists', 'filelists.xml.gz'), ('other', 'other.xml.gz')]:
        s, n, fn = next(e for e in entries if e[2] == name)
        repomd.append(f'<data type="{typ}"><checksum type="sha256">{s}</checksum><location href="repodata/{name}"/><size>{n}</size></data>')
    repomd.append('</repomd>')
    open(os.path.join(rpmdir, 'repodata', 'repomd.xml'), 'w').write('\n'.join(repomd) + '\n')
    print('published repo metadata for', ver)

if __name__ == '__main__':
    main()
