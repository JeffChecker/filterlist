# Heimnetz Werbeblocker 2.0

Ergänzung der bestehenden FRITZ!Box Filterliste. Keine Änderung der bisherigen URL oder der GitHub Actions.

## Voraussetzungen
Ein dauerhaft laufender Linux-Rechner (z. B. Mini-PC, Raspberry Pi oder vorhandener PC) mit Docker Engine und einer festen privaten LAN-IPv4-Adresse. In der FRITZ!Box für den Rechner eine DHCP-Reservierung einrichten. Kein Portforwarding ins Internet; Zugriff auf die Verwaltung und DNS nur aus dem vertrauenswürdigen Heimnetz zulassen. Bei VLANs und Gastnetz die Erreichbarkeit separat prüfen.

## Installation
Docker Engine nach https://docs.docker.com/engine/install/ installieren, falls noch nicht vorhanden. Auf dem Linux-Rechner:

```bash
curl -fL https://raw.githubusercontent.com/JeffChecker/filterlist/main/heimnetz/install.sh -o install-werbeblocker.sh
less install-werbeblocker.sh
bash install-werbeblocker.sh
```

Der Installer fragt nach der lokalen IPv4-Adresse, verwendet persistente Docker-Volumes und ändert weder die FRITZ!Box noch die DNS-Einstellungen des Hosts. Bei fehlenden Docker-Rechten kann er nach Prüfung mit sudo ausgeführt werden. Bei einem Konflikt mit Port 53 oder 8080 nicht blind Systemdienste abschalten; zunächst den Konflikt untersuchen. Nach einem fehlgeschlagenen Containerstart kann der nicht laufende Container mit `docker rm heimnetz-adguard` entfernt werden.

## AdGuard Home konfigurieren
1. Im Browser http://SERVER-IP:3000 öffnen. Im Assistenten Verwaltung auf allen Container-Schnittstellen, Port 80, DNS auf allen Container-Schnittstellen, Port 53 belassen. Starkes lokales Passwort wählen. Danach http://SERVER-IP:8080 verwenden.
2. Unter Einstellungen > DNS-Einstellungen Upstream-DNS konfigurieren, z. B. https://dns.quad9.net/dns-query mit Bootstrap-DNS 9.9.9.9 und 149.112.112.112. Keinen Upstream verwenden, der seinerseits auf AdGuard Home zurückverweist. Lokale Namen ggf. per gezielter Weiterleitung an die FRITZ!Box auflösen.
3. Unter Filter > DNS-Sperrlisten > Sperrliste hinzufügen > Eigene Liste hinzufügen die bisherige Domainliste abonnieren:
   https://raw.githubusercontent.com/JeffChecker/filterlist/main/Streaming_Werbeblocker_Amazon_Disney_YouTube.txt
4. In den Filtereinstellungen automatische Aktualisierung aktiv lassen bzw. auf täglich setzen. Zunächst keine zusätzlichen riesigen Listen aktivieren. Bei Fehlblockierungen nur konkret benötigte Domains freigeben. Die Domainliste ist für DNS gedacht und enthält keine uBlock-Inhaltsregeln.
5. Unter Einstellungen > Allgemeine Einstellungen Abfrageprotokoll möglichst kurz aufbewahren, beispielsweise 24 Stunden, oder nach dem Test abschalten. Keine Protokolle unbeteiligter Personen weitergeben.

## Erst testen, dann umstellen
Test auf einem einzelnen Rechner mit manuell eingestelltem DNS:
```bash
nslookup example.org SERVER-IP
nslookup doubleclick.net SERVER-IP
```
SERVER-IP jeweils durch die tatsächliche IP ersetzen. Die erste Abfrage muss funktionieren, die zweite sollte bei aktivem Filter als blockiert erscheinen. Im AdGuard-Abfrageprotokoll nachsehen. Die normale Website- und Video-Wiedergabe, Anmeldungen und App-Updates ebenfalls testen. Falls der DNS des Routers zuvor durch eine Filterliste eingeschränkt wurde, kann diese bei direkter Nutzung von AdGuard Home umgangen werden; AdGuard übernimmt dann die zentrale Filterung.

## FRITZ!Box verbinden
Heimnetz > Netzwerk > Netzwerkeinstellungen > IPv4-Einstellungen > Lokaler DNS-Server: feste IPv4 des Linux-Rechners. Die FRITZ!Box bleibt DHCP-Server. Clients neu mit dem WLAN verbinden. IPv6 separat beachten: dieser Installer veröffentlicht DNS nur auf IPv4. Ein zusätzlich verteilter ungefilterter IPv6-DNS kann die Filterung umgehen. Für vollständige IPv6-Abdeckung AdGuard auf einer stabilen LAN-IPv6-Adresse bereitstellen, testen und diese als lokalen DNSv6-Server in der FRITZ!Box verteilen; nicht pauschal IPv6 im gesamten Heimnetz deaktivieren. Private DNS, Browser-DoH und VPNs können lokalen DNS umgehen; bei eigenen Testgeräten entsprechend prüfen. Für Ausfallsicherheit kann später ein zweiter gefilterter DNS-Server eingerichtet werden. Ein ungefilterter Zweitserver kann jederzeit statt des Filters genutzt werden.

## Inhaltsfilter auf Endgeräten
- Android und Desktop: Firefox mit uBlock Origin (https://addons.mozilla.org/de/firefox/addon/ublock-origin/). YouTube im Browser öffnen; Erweiterung wirkt nicht in der offiziellen YouTube-App.
- Android: alternative Clients/Patches nur aus ihren offiziellen Quellen und nach eigener Prüfung beziehen, z. B. https://revanced.app/. Kompatibilität und Funktionsfähigkeit können sich ändern.
- Android-basierte Fire TV Geräte: https://github.com/yuliskov/SmartTube als optionale Alternative; nicht für VegaOS.
- Amazon: automatische Video- und Audiowiedergabe auf dem Startbildschirm nach Möglichkeit in den Geräteeinstellungen deaktivieren.

YouTube, Prime Video und andere integrierte Anzeigen können weiterhin erscheinen. DNS kann keine Werbung vom regulären Inhalt auf derselben Domain unterscheiden. Kein heimweiter TLS-MITM-Proxy, keine Installation einer eigenen Stamm-CA auf Familiengeräten.

## Rückgängig machen
Zuerst in der FRITZ!Box den bisherigen lokalen DNS (in der Regel die FRITZ!Box selbst) und die vorherigen IPv6-DNS-Einstellungen wiederherstellen, Clients neu verbinden, dann optional `docker stop heimnetz-adguard` ausführen. Die Docker-Volumes bleiben erhalten. Zum Aktualisieren Container mit `docker stop heimnetz-adguard && docker rm heimnetz-adguard` entfernen und Installer erneut mit derselben Adresse starten; Daten und Konfiguration bleiben erhalten. Vor Updates Sicherung der Volumes erstellen. Keine automatischen ungeprüften Softwareupdates.

## Quellen
- https://adguard-dns.io/kb/adguard-home/docker/
- https://adguard-dns.io/kb/adguard-home/getting-started/
- https://github.com/AdguardTeam/AdGuardHome/wiki/FAQ
- https://fritz.com/apps/knowledge-base/FRITZ-Box-7590-AX/165_Andere-DNS-Server-in-FRITZ-Box-einrichten/
- https://docs.mitmproxy.org/stable/concepts/certificates/
