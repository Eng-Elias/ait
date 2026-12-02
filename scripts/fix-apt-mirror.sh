#!/bin/sh
# apt on GitHub-hosted runners resolves through
# mirror+file:/etc/apt/apt-mirrors.txt plus explicit *.ubuntu.com
# sources — and every ubuntu.com host can fail DNS resolution at
# once: on 2026-11-11 azure.archive.ubuntu.com, archive.ubuntu.com and
# security.ubuntu.com all returned "Temporary failure resolving" for
# 2h+, while packages.microsoft.com, crates.io and github.com resolved
# fine. That outage killed the v1.0.0 musl release leg twice
# (`apt-get install musl-tools`) and the dev→main promotion CI's
# `apt-get install zsh fish` in both the check and e2e jobs.
#
# This repoints the main-archive apt sources — mirror list, one-line
# .list and deb822 .sources entries — at kernel.org's Ubuntu archive
# mirror, a different domain carrying the same suites (the /ubuntu
# path tail is preserved; ports sources stay on ports.ubuntu.com —
# kernel.org mirrors no ubuntu-ports tree), then warms the indexes
# with retries. Afterwards a plain `apt-get install` hits a working
# mirror — or is already a no-op.
#
#   scripts/fix-apt-mirror.sh
#
# Used by ci.yml's shell installs, release.yml's dist-injected musl
# build-setup step, and verify-install.sh's container preamble (the
# script is catted into that file's container.sh — it must end by
# falling through, not `exit 0`). Runs as root inside the container;
# sudo is only used when needed. Idempotent; no-op off apt systems.
set -eu

[ -d /etc/apt ] || exit 0

if [ "$(id -u)" -eq 0 ]; then
    SUDO=
else
    SUDO=sudo
fi

# Scheme: https where the CA bundle already exists — the ubuntu-26.04
# runner image's egress fails every plain-http mirror fetch
# ("Downloading mirror file failed" on every entry, twice on the
# v2.0.0 promote runs). A bare ubuntu:24.04 container has no
# ca-certificates yet, so https fetches fail the handshake before
# apt can install them — http is correct there (apt still verifies
# Release signatures; the scheme only transports them).
if [ -s /etc/ssl/certs/ca-certificates.crt ]; then
    apt_scheme=https
else
    apt_scheme=http
fi

# Country mirrors too ([a-z]+\.) — but not esm.ubuntu.com, whose
# token-gated trees kernel.org does not mirror; and not
# ports.ubuntu.com — kernel.org carries no ubuntu-ports tree at all
# (v2.0.0's aarch64 release leg: repointing it 404'd every noble
# suite), so ARM sources have no alternative host to fail over to.
for f in /etc/apt/sources.list \
         /etc/apt/sources.list.d/*.list \
         /etc/apt/sources.list.d/*.sources; do
    [ -f "$f" ] || continue
    $SUDO sed -i -E \
        "s#https?://([a-z]+\\.)?(archive|security)\\.ubuntu\\.com/#${apt_scheme}://mirrors.edge.kernel.org/#g" \
        "$f"
done

# mirror+file: sources resolve through this list. Repoint /ubuntu
# entries' host at kernel.org — nothing else: kernel.org carries no
# /ubuntu-ports tree, so a ports entry must stay on its original host
# (the originals also remain as fallbacks for the repointed entries).
if [ -f /etc/apt/apt-mirrors.txt ]; then
    {
        sed -nE "s#^https?://[^/[:space:]]+(/ubuntu/?)[[:space:]]*\$#${apt_scheme}://mirrors.edge.kernel.org\\1#p" /etc/apt/apt-mirrors.txt
        cat /etc/apt/apt-mirrors.txt
    } | awk '!seen[$0]++' | $SUDO tee /etc/apt/apt-mirrors.txt >/dev/null
fi

# Warm the index cache with retries.
attempt=1
until $SUDO apt-get -o Acquire::Retries=3 update; do
    attempt=$((attempt + 1))
    if [ "$attempt" -gt 3 ]; then
        echo "fix-apt-mirror: apt-get update failed after 3 attempts" >&2
        exit 1
    fi
    sleep 10
done
