#!/usr/bin/env python3
"""Build local Magisk ZIPs or unsigned APKs from the source tree."""

import argparse
from pathlib import Path
import shlex
import struct
import subprocess
import tempfile
import zipfile

from manifest import manifest


ROOT = Path(__file__).resolve().parents[1]
APK_PROFILES = {
    'region': ('local.interconnect.region', 'Xiaomi Interconnect Region Compatibility',
               'Phone-only Xiaomi continuity region compatibility for OS4.0.3.0.XOMMIXM'),
    'cellular': ('local.interconnect.cellular', 'Xiaomi Cellular Sharing Compatibility',
                 'Phone-only EasyTether v2 transport for OS4.0.3.0.XOMMIXM'),
    'display': ('local.xiaoai.displayfix', 'XiaoAi Display Context Fix',
                'Refresh-rate Context fix for XiaoAi 8.2.65.4714 only'),
}


def write_apk(output, target, dex, native=None):
    package, label, description = APK_PROFILES[target]
    with zipfile.ZipFile(output, 'x', compression=zipfile.ZIP_DEFLATED) as archive:
        archive.writestr('AndroidManifest.xml', manifest(package, label, description))
        archive.write(dex, 'classes.dex')
        archive.writestr('assets/xposed_init', package + '.Entry\n')
        if native is not None:
            archive.writestr('assets/native_init', native.name + '\n')
            info = zipfile.ZipInfo('lib/arm64-v8a/' + native.name)
            offset = archive.fp.tell() + 30 + len(info.filename)
            padding = -offset % 16384
            if 0 < padding < 4:
                padding += 16384
            if padding:
                info.extra = struct.pack('<HH', 0xd935, padding - 4) + bytes(padding - 4)
            archive.writestr(info, native.read_bytes())


def build_magisk(output):
    for name in ('permissions', 'assistant'):
        source = ROOT / 'xiaoai/modules' / name
        with zipfile.ZipFile(output / f'xiaoai-{name}.zip', 'x', zipfile.ZIP_DEFLATED) as archive:
            for file in sorted(source.rglob('*')):
                if file.is_file():
                    info = zipfile.ZipInfo(file.relative_to(source).as_posix())
                    info.create_system = 3
                    info.external_attr = (0o100755 if file.suffix == '.sh' else 0o100644) << 16
                    info.compress_type = zipfile.ZIP_DEFLATED
                    archive.writestr(info, file.read_bytes())


def build_interconnect(args, temp):
    source = ROOT / 'hyperconnect'
    dex = temp / 'classes.dex'
    subprocess.run([args.java, '-cp', args.smali_jar, 'com.android.tools.smali.smali.Main',
                    'assemble', str(source / (args.target + '-smali')), '-o', dex], check=True)
    native = None
    if args.target == 'region':
        for library in ('libdl.so', 'liblog.so', 'libc.so'):
            if not (args.link_libs / library).is_file():
                raise ValueError(f'Missing ARM64 Android link library {library}')
        obj = temp / 'region.o'
        native = temp / 'liblocalhyperregion.so'
        subprocess.run([args.clang, '--target=aarch64-linux-android24', '-ffreestanding',
                        '-fPIC', '-fvisibility=hidden', '-fno-stack-protector', '-O2',
                        '-Wall', '-Wextra', '-Werror', '-c', source / 'region_module.c',
                        '-o', obj], check=True)
        subprocess.run([*shlex.split(args.linker), '--shared', '--soname=' + native.name,
                        '--no-undefined', '-z', 'max-page-size=16384', '-o', native,
                        obj, '-L', args.link_libs, '-ldl', '-llog', '-lc'], check=True)
    write_apk(args.output / f'{args.target}-unsigned.apk', args.target, dex, native)


def build_display(args, temp):
    source = ROOT / 'xiaoai/display-fix'
    classes = temp / 'classes'
    stubs = temp / 'stubs'
    classes.mkdir()
    stubs.mkdir()
    if args.ecj_jar:
        compiler = [args.java, '-jar', args.ecj_jar, '-1.8']
    else:
        compiler = [args.javac, '--release', '8']
    subprocess.run([*compiler, '-proc:none', '-d', stubs,
                    *sorted((source / 'stubs').rglob('*.java'))], check=True)
    subprocess.run([*compiler, '-proc:none', '-classpath', stubs, '-d', classes,
                    *sorted((source / 'src').rglob('*.java'))], check=True)
    built = sorted((classes / 'local/xiaoai/displayfix').rglob('*.class'))
    subprocess.run([args.java, '-cp', args.r8_jar, 'com.android.tools.r8.D8',
                    '--min-api', '26', '--classpath', stubs, '--output', temp, *built], check=True)
    write_apk(args.output / 'display-unsigned.apk', 'display', temp / 'classes.dex')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, default=ROOT / 'build')
    groups = parser.add_subparsers(dest='target', required=True)
    groups.add_parser('magisk')
    for name in ('cellular', 'region'):
        sub = groups.add_parser(name)
        sub.add_argument('--java', default='java')
        sub.add_argument('--smali-jar', required=True)
        if name == 'region':
            sub.add_argument('--clang', default='clang')
            sub.add_argument('--linker', default='ld.lld')
            sub.add_argument('--link-libs', type=Path, required=True)
    sub = groups.add_parser('display')
    sub.add_argument('--java', default='java')
    sub.add_argument('--javac', default='javac')
    sub.add_argument('--ecj-jar')
    sub.add_argument('--r8-jar', required=True)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    try:
        with tempfile.TemporaryDirectory() as directory:
            if args.target == 'magisk':
                build_magisk(args.output)
            elif args.target == 'display':
                build_display(args, Path(directory))
            else:
                build_interconnect(args, Path(directory))
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        parser.exit(1, f'{error}\n')


if __name__ == '__main__':
    main()
