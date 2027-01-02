#!/usr/bin/env bash
set -euo pipefail

dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

available() {
    for file in "$dir"/*.txt; do
        basename "$file" .txt
    done | paste -sd' '
}

usage() {
    echo "usage: packages/install.sh [--check] [group ...]"
    echo "groups: $(available)"
    echo "no group: core"
    echo "--check: only check repositories and yay, install nothing"
}

fail() {
    for line; do
        echo "install.sh: $line" >&2
    done
    exit 1
}

check_only=false
groups=()
for arg; do
    case $arg in
        -h | --help)
            usage
            exit 0
            ;;
        --check) check_only=true ;;
        -*)
            echo "install.sh: unknown option: $arg" >&2
            echo "See: packages/install.sh --help" >&2
            exit 2
            ;;
        *) groups+=("$arg") ;;
    esac
done
((${#groups[@]})) || groups=(core)

repos=(core extra)
files=()
for group in "${groups[@]}"; do
    [[ -f $dir/$group.txt ]] || fail "unknown group: $group" "available groups: $(available)"
    files+=("$dir/$group.txt")
    case $group in
        gaming | nvidia) [[ " ${repos[*]} " == *" multilib "* ]] || repos+=(multilib) ;;
    esac
done

enabled=$(pacman-conf --repo-list)
missing=()
unsynced=()
for repo in "${repos[@]}"; do
    if ! grep -qx "$repo" <<<"$enabled"; then
        missing+=("$repo")
    elif ! pacman -Sl "$repo" >/dev/null 2>&1; then
        unsynced+=("$repo")
    fi
done
if ((${#missing[@]} == 1)); then
    fail "repository not enabled: ${missing[0]}" \
        "enable it in /etc/pacman.conf, then run: sudo pacman -Syu"
elif ((${#missing[@]} > 1)); then
    fail "repositories not enabled: ${missing[*]}" \
        "enable them in /etc/pacman.conf, then run: sudo pacman -Syu"
fi
((${#unsynced[@]} == 0)) || fail "no package database for: ${unsynced[*]}" \
    "run: sudo pacman -Syu"

command -v yay >/dev/null || fail "yay not found" "install yay first (README.md, \"Install\"), then run this script again"

if [[ $check_only == true ]]; then
    echo "Ready. Repositories enabled: ${repos[*]}"
    exit 0
fi

mapfile -t packages < <(cat "${files[@]}" | sort -u)
exec yay -S --needed "${packages[@]}"
