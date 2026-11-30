#!/usr/bin/env python3
"""Copy the complete shared-library closure of ELF binaries into a directory.

This is used to bundle MKVToolNix's mkvmerge/mkvpropedit together with every
library they need. The glibc core and the dynamic linker are intentionally
left out: the AppImage targets glibc 2.35+ and must use the host's libc.
"""
import argparse
import os
import shutil
import subprocess
import sys

GLIBC_SKIP = {
    "linux-vdso.so.1",
    "ld-linux-x86-64.so.2",
    "ld-linux.so.2",
    "libc.so.6",
    "libm.so.6",
    "libpthread.so.0",
    "libdl.so.2",
    "librt.so.1",
    "libresolv.so.2",
    "libnsl.so.1",
    "libutil.so.1",
    "libanl.so.1",
}

NON_PATH_LINES = {
    "statically linked",
    "not a dynamic executable",
}


def parse_ldd(path: str, search_dirs: list[str]) -> list[tuple[str, str | None]]:
    env = os.environ.copy()
    env.pop("LD_PRELOAD", None)
    library_path = [item for item in search_dirs if item]
    if env.get("LD_LIBRARY_PATH"):
        library_path.append(env["LD_LIBRARY_PATH"])
    env["LD_LIBRARY_PATH"] = os.pathsep.join(library_path)

    result = subprocess.run(
        ["ldd", path],
        capture_output=True,
        text=True,
        env=env,
        check=False,
    )
    if result.returncode != 0 and "not a dynamic executable" not in result.stderr:
        print(result.stderr.strip(), file=sys.stderr)

    dependencies: list[tuple[str, str | None]] = []
    for raw_line in result.stdout.splitlines():
        line = raw_line.strip()
        if not line:
            continue
        if "=>" in line:
            name, rest = line.split("=>", 1)
            name = name.strip()
            rest = rest.strip()
            if rest.startswith("not found"):
                dependencies.append((name, None))
            elif rest in NON_PATH_LINES:
                continue
            else:
                resolved = rest.split(" (", 1)[0].strip()
                dependencies.append((name, resolved))
        else:
            # Dynamic linker and vDSO entries have no "=>".
            resolved = line.split(" (", 1)[0].strip()
            if resolved and resolved not in NON_PATH_LINES:
                dependencies.append((os.path.basename(resolved), resolved))
    return dependencies


def collect(binary: str, search_dirs: list[str], dest: str, visited: set[str]) -> None:
    real_binary = os.path.realpath(binary)
    if real_binary in visited:
        return
    visited.add(real_binary)

    for name, resolved in parse_ldd(binary, search_dirs):
        if name in GLIBC_SKIP or name.startswith("ld-linux"):
            continue
        if resolved is None:
            raise SystemExit(f"missing dependency {name!r} for {binary}")

        target = os.path.join(dest, name)
        if not os.path.exists(target):
            shutil.copy2(resolved, target)
            os.chmod(target, 0o755)
            source_note = ""
            if not any(resolved.startswith(os.path.join(item, "")) for item in search_dirs if item):
                source_note = " (from build host)"
            print(f"  + {name}{source_note}")
        collect(target, search_dirs, dest, visited)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--search-dir", action="append", default=[])
    parser.add_argument("--dest", required=True)
    parser.add_argument("binaries", nargs="+")
    args = parser.parse_args()

    os.makedirs(args.dest, exist_ok=True)
    visited: set[str] = set()
    for binary in args.binaries:
        print(f"Collecting dependencies for {binary}")
        collect(binary, args.search_dir + [args.dest], args.dest, visited)
    print(f"Collected {len(os.listdir(args.dest))} libraries in {args.dest}")


if __name__ == "__main__":
    main()
