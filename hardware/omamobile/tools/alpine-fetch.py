#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Written for Materiux (replaces Omamobile's unpinned alpine-fetch.py; same
# command line, so bin/omamobile calls it unchanged).
"""Fetch Alpine aarch64 packages for the initramfs, only as tools/alpine.lock pins them.

    alpine-fetch.py VERSION DIR PACKAGE...
        Download PACKAGE and its dependencies (closure from the lock, minus
        what the minirootfs already has) into DIR, check each file's SHA-256
        against the lock, print their paths. Refuses a package the lock does
        not list, and a VERSION other than the lock's.

    alpine-fetch.py --lock VERSION KEYDIR PACKAGE...
        Write tools/alpine.lock for PACKAGE... (and their dependencies):
        fetch main and community's APKINDEX, verify each index's RSA
        signature with the keys in KEYDIR (the pinned minirootfs's
        /etc/apk/keys), resolve the closure, download every .apk and check
        its control section's SHA-1 against the signed index (APKINDEX C:),
        then record each file's SHA-256. Needs openssl. Run it by hand and
        review the diff: this is when trust is established.
"""
import base64, hashlib, io, os, re, subprocess, sys, tarfile, tempfile, urllib.request, zlib
from pathlib import Path

LOCK = Path(__file__).resolve().parent / "alpine.lock"
REPOS = ("main", "community")
# Already in the minirootfs (Omamobile's list)
BASE = {"musl", "busybox", "busybox-binsh", "alpine-baselayout", "alpine-baselayout-data",
        "alpine-keys", "apk-tools", "ca-certificates-bundle", "libcrypto3", "libssl3",
        "ssl_client", "zlib", "scanelf", "musl-utils", "libc-utils", "alpine-release"}


def die(msg):
    sys.exit("alpine-fetch: " + msg)


def url(version, repo, name=""):
    branch = "v" + ".".join(version.split(".")[:2])
    return f"https://dl-cdn.alpinelinux.org/alpine/{branch}/{repo}/aarch64/{name}"


def get(u):
    if not u.startswith("https://"):
        die("refusing a non-HTTPS URL: " + u)
    with urllib.request.urlopen(u, timeout=120) as r:
        return r.read()


def gzip_members(data):
    """Split concatenated gzip members; returns [(raw_bytes, decompressed)]."""
    out, rest = [], data
    while rest:
        d = zlib.decompressobj(16 + zlib.MAX_WBITS)
        plain = d.decompress(rest)
        used = len(rest) - len(d.unused_data)
        out.append((rest[:used], plain))
        rest = d.unused_data
    return out


def requirement(dep):
    return None if dep.startswith("!") else re.split(r"[<>=~]", dep, maxsplit=1)[0]


def read_lock():
    if not LOCK.exists():
        die(f"no {LOCK}: create it with --lock")
    version, pkgs = None, {}
    for line in LOCK.read_text().splitlines():
        line = line.split("#", 1)[0].strip()
        if not line:
            continue
        f = line.split()
        if f[0] == "version":
            version = f[1]
            continue
        name, ver, repo, sha, deps = f[0], f[1], f[2], f[3], (f[4] if len(f) > 4 else "-")
        pkgs[name] = {"V": ver, "repo": repo, "sha256": sha,
                      "deps": [] if deps == "-" else deps.split(",")}
    return version, pkgs


def fetch(version, dest, wanted):
    lversion, pkgs = read_lock()
    if version != lversion:
        die(f"asked for Alpine {version}, the lock pins {lversion}")
    todo, seen = list(wanted), set()
    while todo:
        n = todo.pop()
        if n in seen or n in BASE:
            continue
        if n not in pkgs:
            die(f"{n} is not in {LOCK.name}: add it with --lock and review the diff")
        seen.add(n)
        todo += pkgs[n]["deps"]
    dest.mkdir(parents=True, exist_ok=True)
    for n in sorted(seen):
        p = pkgs[n]
        path = dest / f"{n}-{p['V']}.apk"
        if not (path.exists() and hashlib.sha256(path.read_bytes()).hexdigest() == p["sha256"]):
            data = get(url(version, p["repo"], path.name))
            got = hashlib.sha256(data).hexdigest()
            if got != p["sha256"]:
                die(f"{path.name}: sha256 {got}, the lock says {p['sha256']}")
            tmp = path.with_name(f".{path.name}.{os.getpid()}")
            tmp.write_bytes(data)
            tmp.replace(path)
        print(path)


def verified_index(version, repo, keydir):
    blob = get(url(version, repo, "APKINDEX.tar.gz"))
    (sig_raw, sig_tar), *_ = gzip_members(blob)
    signed = blob[len(sig_raw):]
    t = tarfile.open(fileobj=io.BytesIO(sig_tar + b"\0" * 1024), mode="r:")
    m = t.getmembers()[0]
    if not m.name.startswith(".SIGN.RSA."):
        die(f"{repo}: unexpected signature member {m.name}")
    key = Path(keydir) / m.name[len(".SIGN.RSA."):]
    if not key.is_file():
        die(f"{repo}: signed by {key.name}, which is not in {keydir}")
    with tempfile.TemporaryDirectory() as td:
        (Path(td) / "sig").write_bytes(t.extractfile(m).read())
        (Path(td) / "data").write_bytes(signed)
        r = subprocess.run(["openssl", "dgst", "-sha1", "-verify", str(key), "-signature",
                            str(Path(td) / "sig"), str(Path(td) / "data")], capture_output=True)
        if r.returncode != 0:
            die(f"{repo}: APKINDEX signature does not verify with {key.name}")
    text = tarfile.open(fileobj=io.BytesIO(zlib.decompress(signed, 16 + zlib.MAX_WBITS))).extractfile("APKINDEX").read().decode()
    print(f"alpine-fetch: {repo} index signature verified ({key.name})", file=sys.stderr)
    return text


def make_lock(version, keydir, wanted):
    pkgs, provides = {}, {}
    for repo in REPOS:
        for block in verified_index(version, repo, keydir).strip().split("\n\n"):
            p = dict(line.split(":", 1) for line in block.splitlines() if ":" in line)
            p["repo"] = repo
            pkgs.setdefault(p["P"], p)
            for prov in p.get("p", "").split():
                provides.setdefault(prov.split("=")[0], p["P"])
    todo, seen, missing, deps = [(w, "the command line") for w in wanted], set(), set(), {}
    while todo:
        name, by = todo.pop()
        name = provides.get(name, name)
        if name in seen or name in BASE:
            continue
        if name not in pkgs:
            missing.add(f"{name} (needed by {by})")
            continue
        seen.add(name)
        ds = sorted({provides.get(d, d) for d in map(requirement, pkgs[name].get("D", "").split()) if d} - BASE)
        deps[name] = ds
        todo += [(d, name) for d in ds]
    if missing:
        die("no package or provider for " + ", ".join(sorted(missing)))
    lines = [f"# SPDX-License-Identifier: CC0-1.0",
             f"# Alpine packages for the initramfs, pinned by tools/alpine-fetch.py --lock.",
             f"# Each file's control section was checked against main/community's APKINDEX,",
             f"# whose signature was verified with the pinned minirootfs's keys.",
             f"# Requested: {' '.join(wanted)}",
             f"# name version repo sha256 deps",
             f"version {version}"]
    for n in sorted(seen):
        p = pkgs[n]
        data = get(url(version, p["repo"], f"{n}-{p['V']}.apk"))
        members = gzip_members(data)
        # sig, control, data; an unsigned package would have no sig member
        control = members[1][0] if len(members) >= 3 else members[0][0]
        q1 = "Q1" + base64.b64encode(hashlib.sha1(control).digest()).decode()
        if q1 != p.get("C"):
            die(f"{n}-{p['V']}.apk: control hash {q1} does not match the signed index ({p.get('C')})")
        lines.append(f"{n} {p['V']} {p['repo']} {hashlib.sha256(data).hexdigest()} {','.join(deps[n]) or '-'}")
        print(f"alpine-fetch: {n}-{p['V']} checked against the signed index", file=sys.stderr)
    LOCK.write_text("\n".join(lines) + "\n")
    print(f"alpine-fetch: wrote {LOCK} ({len(seen)} packages)", file=sys.stderr)


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["--lock"]:
        if len(a) < 4:
            die("usage: --lock VERSION KEYDIR PACKAGE...")
        make_lock(a[1], a[2], a[3:])
    else:
        if len(a) < 3:
            die("usage: VERSION DIR PACKAGE...")
        fetch(a[0], Path(a[1]), a[2:])
