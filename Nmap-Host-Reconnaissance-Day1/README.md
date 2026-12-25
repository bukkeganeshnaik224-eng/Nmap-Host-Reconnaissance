# Nmap Host Reconnaissance – Level 1

A beginner-friendly Nmap project for discovering and documenting hosts, open-port states, service versions, and OS fingerprinting **inside an authorized private lab**.

## Scope and safety

Use this only against virtual machines you own or have explicit permission to assess. This project is designed for a private VMware lab such as Kali Linux + Metasploitable 2 on the same isolated `CyberLab` LAN Segment.

Do not scan public IP addresses, college/work networks, or other systems without written authorization. Keep Metasploitable 2 off Bridged networking.

## What the script does

`scripts/recon.sh` performs two stages against one private IPv4 target:

1. Host discovery (`nmap -sn`) to check whether the target responds to discovery probes.
2. A limited TCP scan of the top 1000 ports with service-version detection (`-sV`) and OS detection (`-O`), saving normal, grepable, and XML output files.

The script validates that the target is in an RFC1918 private IPv4 range and asks for confirmation before scanning.

## Requirements

- Kali Linux (or another Linux system)
- Nmap installed
- A private lab target that you own or are authorized to test
- Kali and target connected to the same isolated virtual network

Check Nmap:

```bash
nmap --version
```

If Nmap is missing on Kali:

```bash
sudo apt update
sudo apt install nmap
```

## How to run

1. Save or clone this repository on Kali.
2. Open a terminal in the repository directory.
3. Make the script executable:

```bash
chmod +x scripts/recon.sh
```

4. Find the target VM's IP address from its own console.
5. Run the script with that private IP:

```bash
./scripts/recon.sh 192.168.XX.XX
```

Replace the example with the actual private IP address shown by your own Metasploitable 2 VM. Do not guess the address.

The script may ask for your Kali sudo password because SYN and OS detection can require elevated privileges. It stores results in a timestamped folder under `results/`.

## Manual Nmap commands

Use only for your authorized lab target:

```bash
# Host discovery
nmap -sn 192.168.XX.XX

# Port-state overview (top 1000 TCP ports)
nmap 192.168.XX.XX

# Service and version detection
nmap -sV 192.168.XX.XX

# OS fingerprinting (usually requires elevated privileges)
sudo nmap -O 192.168.XX.XX
```

## Understanding the output

- `open`: an application is accepting connections on the port.
- `closed`: the host responded, but no application is listening on that port.
- `filtered`: a firewall or network control prevents Nmap from determining the state.
- Service/version results are best-effort guesses, not guaranteed identification.
- OS detection is an estimate and may be inconclusive, especially when few ports are available.

## Results and evidence

The script creates a folder such as `results/scan_YYYYMMDD_HHMMSS/` containing:

- `host-discovery.txt`
- `tcp-service-os.txt`
- `tcp-service-os.gnmap`
- `tcp-service-os.xml`

Add a short summary of your own scan to `results/scan-notes-template.md`. Do not commit passwords, tokens, or unrelated personal information.

## Limitations

A host may not respond to discovery probes even when it is running. If the authorized lab target is known to be powered on, verify both VMs are on the same isolated segment and inspect their IP configuration before changing scan options. Do not use this script to scan networks or ranges.
