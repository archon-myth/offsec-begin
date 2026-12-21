#!/usr/bin/env bash
# =============================================================================
# nmap-parse.sh — Offline Nmap Output Parser (Text Processing Utility)
# =============================================================================
# Parses saved Nmap normal (-oN) or grepable (-oG) output files and extracts
# host IPs alongside open ports/services into a clean readable table or CSV.
# No network activity is performed.
#
# Notes reference: ../notes/linux-internals-and-security.md (Module 06)
# =============================================================================

set -euo pipefail

FORMAT="table"
INPUT_FILE=""

usage() {
    cat <<EOF
Usage:
  $(basename "$0") [-f table|csv] <nmap_output_file>

Arguments:
  <nmap_output_file>  Saved Nmap file in normal (-oN) or grepable (-oG) format

Options:
  -f <format>         Output format: table (default) or csv
  -h                  Show this help message

Examples:
  $(basename "$0") scan.nmap
  $(basename "$0") -f csv scan.gnmap > open_ports.csv
EOF
}

while getopts ":f:h" opt; do
    case "$opt" in
        f) FORMAT="$OPTARG" ;;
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

shift $((OPTIND - 1))

if [[ $# -ne 1 ]]; then
    echo "[-] Error: please provide exactly one input file." >&2
    usage >&2
    exit 1
fi

INPUT_FILE="$1"

if [[ ! -f "$INPUT_FILE" ]]; then
    echo "[-] Error: file not found: $INPUT_FILE" >&2
    exit 1
fi

if [[ "$FORMAT" != "table" && "$FORMAT" != "csv" ]]; then
    echo "[-] Error: invalid format '$FORMAT' (expected 'table' or 'csv')." >&2
    exit 1
fi

parse_gnmap() {
    awk -v fmt="$FORMAT" '
        BEGIN {
            if (fmt == "csv") {
                print "host,port,protocol,state,service"
            } else {
                printf "%-18s %-8s %-6s %-8s %s\n", "HOST", "PORT", "PROTO", "STATE", "SERVICE"
                printf "%-18s %-8s %-6s %-8s %s\n", "----", "----", "-----", "-----", "-------"
            }
        }
        /^Host: / && /Ports: / {
            host = $2
            idx = index($0, "Ports: ")
            ports_str = substr($0, idx + 7)
            sub(/\t.*/, "", ports_str)
            n = split(ports_str, entries, /, /)
            for (i = 1; i <= n; i++) {
                split(entries[i], f, /\//)
                port = f[1]; state = f[2]; proto = f[3]; service = f[5]
                if (state == "open") {
                    if (fmt == "csv") {
                        printf "%s,%s,%s,%s,%s\n", host, port, proto, state, service
                    } else {
                        printf "%-18s %-8s %-6s %-8s %s\n", host, port, proto, state, service
                    }
                }
            }
        }
    ' "$INPUT_FILE"
}

parse_normal() {
    awk -v fmt="$FORMAT" '
        BEGIN {
            if (fmt == "csv") {
                print "host,port,protocol,state,service"
            } else {
                printf "%-18s %-8s %-6s %-8s %s\n", "HOST", "PORT", "PROTO", "STATE", "SERVICE"
                printf "%-18s %-8s %-6s %-8s %s\n", "----", "----", "-----", "-----", "-------"
            }
        }
        /^Nmap scan report for / {
            host = $NF
            gsub(/[()]/, "", host)
            next
        }
        /^[0-9]+\/(tcp|udp)[[:space:]]+open/ {
            split($1, p, "/")
            port = p[1]; proto = p[2]; state = $2; service = $3
            if (fmt == "csv") {
                printf "%s,%s,%s,%s,%s\n", host, port, proto, state, service
            } else {
                printf "%-18s %-8s %-6s %-8s %s\n", host, port, proto, state, service
            }
        }
    ' "$INPUT_FILE"
}

if grep -qE '^Host: .*Ports: ' "$INPUT_FILE"; then
    parse_gnmap
elif grep -qE '^Nmap scan report for ' "$INPUT_FILE"; then
    parse_normal
else
    echo "[-] Error: unrecognized Nmap format (expected -oN or -oG output)." >&2
    exit 1
fi
