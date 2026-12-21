#!/usr/bin/env bash
# =============================================================================
# ping-sweep.sh — Host Reachability Checker (Authorized Lab Use Only)
# =============================================================================
# Checks which hosts respond to ICMP echo requests using either:
#   1) A /24 IPv4 prefix (e.g., 192.168.56)
#   2) A text file containing one host/IP per line (ignores blank & # lines)
#
# Notes reference: ../notes/bash-scripting-mastery.md (Modules 02, 04, 05)
# =============================================================================

set -euo pipefail

COUNT=1
TIMEOUT=1
LOG_FILE=""

usage() {
    cat <<EOF
Usage:
  $(basename "$0") -p <prefix> [-c <count>] [-W <timeout>] [-o <outfile>]
  $(basename "$0") -f <targets_file> [-c <count>] [-W <timeout>] [-o <outfile>]

Options:
  -p <prefix>   IPv4 /24 prefix without trailing dot (e.g., 192.168.56)
  -f <file>     File with one host/IP per line (skips empty and '#' comments)
  -c <count>    ICMP packets per host (default: ${COUNT})
  -W <seconds>  Timeout per ping in seconds (default: ${TIMEOUT})
  -o <outfile>  Optional file to save responsive hosts
  -h            Show this help message

Examples:
  $(basename "$0") -p 192.168.56
  $(basename "$0") -f targets.txt -c 2 -W 1 -o live_hosts.txt
EOF
}

is_valid_prefix() {
    local prefix="$1"
    if [[ ! "$prefix" =~ ^([0-9]{1,3})\.([0-9]{1,3})\.([0-9]{1,3})$ ]]; then
        return 1
    fi
    local octet
    for octet in "${BASH_REMATCH[1]}" "${BASH_REMATCH[2]}" "${BASH_REMATCH[3]}"; do
        if (( octet < 0 || octet > 255 )); then
            return 1
        fi
    done
    return 0
}

check_host() {
    local host="$1"
    if ping -q -c "$COUNT" -W "$TIMEOUT" "$host" > /dev/null 2>&1; then
        echo "[+] $host is UP"
        if [[ -n "$LOG_FILE" ]]; then
            printf '%s\n' "$host" >> "$LOG_FILE"
        fi
        return 0
    else
        return 1
    fi
}

PREFIX=""
TARGET_FILE=""

while getopts ":p:f:c:W:o:h" opt; do
    case "$opt" in
        p) PREFIX="$OPTARG" ;;
        f) TARGET_FILE="$OPTARG" ;;
        c) COUNT="$OPTARG" ;;
        W) TIMEOUT="$OPTARG" ;;
        o) LOG_FILE="$OPTARG" ;;
        h)
            usage
            exit 0
            ;;
        :)
            echo "[-] Error: option -$OPTARG requires an argument." >&2
            usage >&2
            exit 1
            ;;
        \?)
            echo "[-] Error: invalid option -$OPTARG." >&2
            usage >&2
            exit 1
            ;;
    esac
done

if [[ -n "$PREFIX" && -n "$TARGET_FILE" ]]; then
    echo "[-] Error: use either -p or -f, not both." >&2
    usage >&2
    exit 1
fi

if [[ -z "$PREFIX" && -z "$TARGET_FILE" ]]; then
    echo "[-] Error: missing required option (-p or -f)." >&2
    usage >&2
    exit 1
fi

if [[ ! "$COUNT" =~ ^[0-9]+$ ]] || (( COUNT < 1 )); then
    echo "[-] Error: -c must be a positive integer." >&2
    exit 1
fi

if [[ ! "$TIMEOUT" =~ ^[0-9]+$ ]] || (( TIMEOUT < 1 )); then
    echo "[-] Error: -W must be a positive integer." >&2
    exit 1
fi

if ! command -v ping > /dev/null 2>&1; then
    echo "[-] Error: 'ping' command not found." >&2
    exit 1
fi

if [[ -n "$LOG_FILE" ]]; then
    : > "$LOG_FILE"
fi

up_count=0
total_count=0

if [[ -n "$PREFIX" ]]; then
    if ! is_valid_prefix "$PREFIX"; then
        echo "[-] Error: invalid /24 prefix '$PREFIX' (expected e.g. 192.168.56)." >&2
        exit 1
    fi

    echo "[*] Checking ${PREFIX}.1-254 (count=${COUNT}, timeout=${TIMEOUT}s)..."
    for host_id in {1..254}; do
        target="${PREFIX}.${host_id}"
        ((total_count++)) || true
        if check_host "$target"; then
            ((up_count++)) || true
        fi
    done
else
    if [[ ! -f "$TARGET_FILE" ]]; then
        echo "[-] Error: target file not found: $TARGET_FILE" >&2
        exit 1
    fi

    echo "[*] Checking hosts from ${TARGET_FILE} (count=${COUNT}, timeout=${TIMEOUT}s)..."
    # Preserve whitespace, keep backslashes literal, handle missing trailing newline
    while IFS= read -r target || [[ -n "$target" ]]; do
        # Skip blank lines and comment lines starting with '#'
        [[ -z "$target" || "$target" == \#* ]] && continue
        ((total_count++)) || true
        if check_host "$target"; then
            ((up_count++)) || true
        fi
    done < "$TARGET_FILE"
fi

echo "[*] Done: ${up_count}/${total_count} host(s) responded."
if [[ -n "$LOG_FILE" ]]; then
    echo "[*] Saved responsive hosts to: $LOG_FILE"
fi
