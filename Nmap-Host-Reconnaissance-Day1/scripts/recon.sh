#!/usr/bin/env bash
set -euo pipefail

# Nmap Level 1 reconnaissance for one RFC1918 private IPv4 lab host only.
# Authorized lab use only.

usage() {
  echo "Usage: $0 <private-lab-ipv4>"
  echo "Example: $0 192.168.56.101"
}

if [[ $# -ne 1 ]]; then
  usage
  exit 1
fi

TARGET="$1"

python3 - "$TARGET" <<'PY'
import ipaddress, sys
try:
    ip = ipaddress.ip_address(sys.argv[1])
except ValueError:
    print("Error: target must be a valid IPv4 address.")
    sys.exit(1)
if ip.version != 4 or not ip.is_private:
    print("Error: this script accepts only RFC1918 private IPv4 addresses.")
    sys.exit(1)
# Exclude special-purpose ranges that Python may classify as private.
allowed = any(ip in ipaddress.ip_network(n) for n in (
    "10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"
))
if not allowed:
    print("Error: target must be in 10/8, 172.16/12, or 192.168/16.")
    sys.exit(1)
PY

if ! command -v nmap >/dev/null 2>&1; then
  echo "Error: Nmap is not installed. On Kali: sudo apt update && sudo apt install nmap"
  exit 1
fi

echo "Target: $TARGET"
echo "This tool is intended only for your own isolated lab."
read -r -p "Confirm you own or are authorized to test this lab VM (yes/no): " CONFIRM
if [[ "$CONFIRM" != "yes" ]]; then
  echo "Cancelled."
  exit 1
fi

STAMP="$(date +%Y%m%d_%H%M%S)"
OUTDIR="results/scan_${STAMP}"
mkdir -p "$OUTDIR"

echo
echo "[1/2] Host discovery..."
nmap -sn "$TARGET" -oN "$OUTDIR/host-discovery.txt"

echo
echo "[2/2] Top 1000 TCP ports, service versions, and OS fingerprint..."
if [[ "${EUID}" -eq 0 ]]; then
  nmap -sV -O --top-ports 1000 "$TARGET" \
    -oN "$OUTDIR/tcp-service-os.txt" \
    -oG "$OUTDIR/tcp-service-os.gnmap" \
    -oX "$OUTDIR/tcp-service-os.xml"
else
  echo "Running Nmap with sudo for SYN/OS detection; enter your password if prompted."
  sudo nmap -sV -O --top-ports 1000 "$TARGET" \
    -oN "$OUTDIR/tcp-service-os.txt" \
    -oG "$OUTDIR/tcp-service-os.gnmap" \
    -oX "$OUTDIR/tcp-service-os.xml"
fi

echo
echo "Finished. Results saved in: $OUTDIR"
echo "Review the output carefully; service and OS identification are estimates."
