#!/usr/bin/env bash
# Installiert AdGuard Home in Docker, ohne die FRITZ!Box oder Host-DNS zu ändern.
set -euo pipefail
name=heimnetz-adguard
if ! command -v docker >/dev/null || ! command -v ip >/dev/null; then
  echo "Docker Engine und iproute2 werden benötigt." >&2; exit 1
fi
if ! docker info >/dev/null 2>&1; then
  echo "Docker läuft nicht oder es fehlen Berechtigungen. Ggf. mit sudo starten." >&2; exit 1
fi
if docker container inspect "$name" >/dev/null 2>&1; then
  echo "Container $name existiert bereits. Status: docker ps -a --filter name=$name"
  exit 1
fi
echo "Verfügbare IPv4-Adressen:"
ip -o -4 addr show scope global
LAN_IP="${1:-}"
if [[ -z "$LAN_IP" ]]; then read -r -p "Feste lokale IPv4-Adresse dieses Servers: " LAN_IP; fi
if ! ip -o -4 addr show scope global | awk '{split($4,a,"/");print a[1]}' | grep -Fxq -- "$LAN_IP"; then
  echo "Die Adresse ist nicht auf diesem Rechner konfiguriert." >&2; exit 1
fi
case "$LAN_IP" in
  10.*|192.168.*|172.1[6-9].*|172.2[0-9].*|172.3[01].*) ;;
  *) echo "Nur private LAN-Adressen werden akzeptiert." >&2; exit 1 ;;
esac
docker pull adguard/adguardhome:latest
docker run -d --name "$name" --restart unless-stopped \
  -v heimnetz-adguard-work:/opt/adguardhome/work \
  -v heimnetz-adguard-conf:/opt/adguardhome/conf \
  -p "$LAN_IP:53:53/tcp" -p "$LAN_IP:53:53/udp" \
  -p "$LAN_IP:3000:3000/tcp" -p "$LAN_IP:8080:80/tcp" \
  adguard/adguardhome:latest
printf '\nEinrichtung: http://%s:3000\n' "$LAN_IP"
printf 'Danach Verwaltung: http://%s:8080 (im Assistenten Port 80 einstellen).\n' "$LAN_IP"
echo "Die FRITZ!Box ist unverändert. Erst testen, dann DNS umstellen."
echo "Bei Portkonflikten: docker rm heimnetz-adguard (Datenvolumes bleiben erhalten)."
