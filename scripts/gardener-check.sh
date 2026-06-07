#!/usr/bin/env bash
# gardener-check.sh — Scan Obsidian vault for structural violations
# Usage:
#   bash gardener-check.sh              # full report
#   bash gardener-check.sh --orphans    # list orphan notes only
#   bash gardener-check.sh --no-moc     # list notes without parent MOC
#   bash gardener-check.sh --tidy       # auto-move notes to correct folders

set -euo pipefail

VAULT="${OBSIDIAN_VAULT_PATH:-$HOME/Documents/Obsidian Vault}"
MODE="${1:---report}"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

info() { echo -e "${BLUE}[INFO]${NC} $*"; }
ok()   { echo -e "${GREEN}[OK]${NC}   $*"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
err()  { echo -e "${RED}[ERR]${NC}  $*"; }

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

get_all_notes() {
    find "$VAULT" -name "*.md" -not -path "*/.obsidian/*" | sort
}

get_note_title() {
    local file="$1"
    grep -m1 "^# " "$file" 2>/dev/null | sed 's/^# //' || basename "$file" .md
}

has_backlinks() {
    local file="$1"
    local name=$(basename "$file" .md)
    grep -r "\[\[${name}\]\]" "$VAULT" --include="*.md" -l 2>/dev/null | grep -v "$file" | head -1 | wc -l
}

has_moc_link() {
    local file="$1"
    grep -E "^parent_moc:|上级:|parent:" "$file" 2>/dev/null | head -1
}

is_in_root() {
    local file="$1"
    local dir=$(dirname "$file")
    [[ "$dir" == "$VAULT" ]]
}

# ---------------------------------------------------------------------------
# Checks
# ---------------------------------------------------------------------------

check_orphans() {
    info "Checking for orphan notes (no backlinks)..."
    local count=0
    while IFS= read -r file; do
        local links=$(has_backlinks "$file")
        if [ "$links" -eq 0 ]; then
            warn "Orphan: $(get_note_title \"$file\") ($(basename \"$file\"))"
            count=$((count + 1))
        fi
    done < <(get_all_notes)
    
    if [ "$count" -eq 0 ]; then
        ok "No orphan notes found"
    else
        err "$count orphan note(s) found"
    fi
    echo "$count"
}

check_no_moc() {
    info "Checking for notes without MOC parent..."
    local count=0
    while IFS= read -r file; do
        if ! has_moc_link "$file"; then
            warn "No MOC: $(get_note_title \"$file\") ($(basename \"$file\"))"
            count=$((count + 1))
        fi
    done < <(get_all_notes)
    
    if [ "$count" -eq 0 ]; then
        ok "All notes have MOC parents"
    else
        err "$count note(s) without MOC parent"
    fi
    echo "$count"
}

check_root_notes() {
    info "Checking for notes in root directory..."
    local count=0
    while IFS= read -r file; do
        if is_in_root "$file"; then
            warn "Root note: $(basename \"$file\")"
            count=$((count + 1))
        fi
    done < <(get_all_notes)
    
    if [ "$count" -eq 0 ]; then
        ok "No notes in root"
    else
        err "$count note(s) in root directory"
    fi
    echo "$count"
}

show_stats() {
    info "Vault Statistics"
    echo "  Total notes: $(get_all_notes | wc -l)"
    echo "  Orphan notes: $(check_orphans | tail -1)"
    echo "  Notes without MOC: $(check_no_moc | tail -1)"
    echo "  Notes in root: $(check_root_notes | tail -1)"
    echo "  MOC pages: $(find \"$VAULT/00-MOC索引\" -name '*.md' 2>/dev/null | wc -l)"
}

# ---------------------------------------------------------------------------
# Auto-tidy (move root notes to 碎片收集箱)
# ---------------------------------------------------------------------------

auto_tidy() {
    info "Auto-tidying root notes to 碎片收集箱..."
    local count=0
    while IFS= read -r file; do
        if is_in_root "$file"; then
            local dest="$VAULT/99-碎片收集箱/$(basename \"$file\")"
            mv "$file" "$dest"
            ok "Moved: $(basename \"$file\") → 99-碎片收集箱/"
            count=$((count + 1))
        fi
    done < <(get_all_notes)
    
    if [ "$count" -eq 0 ]; then
        ok "Nothing to tidy"
    else
        ok "Moved $count note(s) to 碎片收集箱"
    fi
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

case "$MODE" in
    --orphans)
        check_orphans
        ;;
    --no-moc)
        check_no_moc
        ;;
    --root)
        check_root_notes
        ;;
    --tidy)
        auto_tidy
        ;;
    --report|*)
        show_stats
        ;;
esac
