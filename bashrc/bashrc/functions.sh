# shellcheck shell=bash

nas-sync() {
    local source="${1:-$HOME/Music/musicbrainz-picard/output}"
    local dest="${NAS_MUSIC_DIR:?set NAS_MUSIC_DIR to the music folder on the NAS}"
    if [ ! -d "$dest" ]; then
        echo "nas-sync: $dest not found" >&2
        return 1
    fi
    if ! findmnt -no FSTYPE -T "$dest" | command grep -qxE 'nfs4?|cifs'; then
        echo "nas-sync: $dest is not on a mounted NFS or SMB share" >&2
        return 1
    fi
    rsync -avO --no-perms --no-owner --no-group --ignore-existing "$source/" "$dest/"
}

if command -v pacman >/dev/null 2>&1; then
    pacclean() {
        local orphans
        mapfile -t orphans < <(pacman -Qtdq)
        if [ ${#orphans[@]} -eq 0 ]; then
            echo "pacclean: no orphaned packages"
            return 0
        fi
        sudo pacman -Rns "${orphans[@]}"
    }
fi
