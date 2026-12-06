# Filterliste fuer FRITZ!Box

Verschaerfte DNS Sperrliste gegen normale Werbung, Tracking, Telemetrie und uebliche schadhafte Werbeziele. Die Datei ist fuer die neue DNS Filterfunktion in FRITZ!OS 8.40 / 8.50 und kompatible DNS Filter konzipiert.

## Unveraenderte Filteradresse

```text
https://raw.githubusercontent.com/JeffChecker/filterlist/main/Streaming_Werbeblocker_Amazon_Disney_YouTube.txt
```

Der Dateiname und die RAW URL bleiben bestehen. Eine FRITZ!Box, die die Liste bereits abonniert hat, braucht **keine neue Adresse**.

## Was wird gesperrt?

* Klassische Werbe- und Trackerdomains, auch auf vielen Mobilgeraeten und Streamingboxen
* Analytik, Telemetrie und einige bekannte schadhafte Domains
* Gezielt bekannte Amazon, Disney und Google Werbedomains

Kein zusaetzlicher Kategorienfilter fuer soziale Netzwerke, Shopping, Jugendschutz oder VPN. Pro++ kann Affiliate Links, einzelne Websites und Geraetefunktionen beeintraechtigen. Wichtige Basisdomains und ausgewaehlte Update-, Anmelde- und Videodienste werden vor einer direkten oder uebergeordneten Sperre geschuetzt. Die Kompatibilitaet ist nicht garantiert.

**Wichtige Grenze:** DNS Filter koennen keine Werbung entfernen, die ueber dieselbe Domain wie der Film / das Video ausgeliefert wird. Das betrifft besonders Prime Video, Disney+ und YouTube.

## Einrichten

FRITZ!Box: **Internet > Filter > DNS-Filter** (je nach FRITZ!OS). DNS Filter aktivieren, *Filterliste hinzufuegen* und die obige RAW Adresse eintragen. Die FRITZ!Box ruft die Datei in ihren Aktualisierungsintervallen ab. Es ist weder AdGuard DNS noch ein Pi-hole erforderlich.

## Wartung

Die Liste wird aus drei strengeren, regelmaessig gepflegten Quellen mit entferntem Duplikatbestand erstellt:

* [HaGeZi Multi Pro++ Mini](https://github.com/hagezi/dns-blocklists) (GPL-3.0): strenger, groessenoptimierter Schutz, auch gegen viele native Geraetetracker.
* [OISD Big](https://oisd.nl/) ([GitHub](https://github.com/sjhgvr/oisd), GPL-3.0): breitere Werbe-, Tracking- und Schadsoftwareabdeckung.
* [HaGeZi Native Amazon](https://github.com/hagezi/dns-blocklists): Amazon Geraetetracker und spezielle Videoanzeigen, mit lokalen Ausnahmen.

Die Mini-Variante begrenzt die Listengroesse gegenueber dem vollen Pro++. Die Liste kann dennoch je nach FRITZ!Box und freiem Speicher zu gross sein. Bei Problemen den vorherigen Commit als voruebergehende Filteradresse verwenden. Ultimate und kategorische Sperrlisten werden nicht zusaetzlich geladen.

* `custom-domains.txt`: zusaetzliche bekannte Werbe- und Trackingdomains
* `ausnahmen.txt`: Domains, die nicht blockiert werden duerfen
* `scripts/aktualisieren.py`: fuehrt alle drei Listen zusammen, validiert Domains und entfernt Duplikate
* `.github/workflows/update-filterlist.yml`: fuehrt die Aktualisierung taeglich in GitHub Actions aus

Bei fehlgeschlagenem Download oder stark abweichender Groesse ueberschreibt der Generator die bisherige Liste nicht. Wenn GitHub Actions deaktiviert oder gesperrt sind, erfolgt die Aktualisierung nicht automatisch.

## Falls eine App nicht funktioniert

Zunaechst in der FRITZ!Box unter DNS Filter eine Ausnahme fuer die **konkret betroffene Domain** eintragen. Nicht pauschal komplette Anbieter oder CDN Domains freigeben. Falls der Fehler durch die Sperrliste verursacht wird, einen Eintrag unter `ausnahmen.txt` pflegen, damit er beim naechsten GitHub Lauf dauerhaft aus der Liste entfernt wird.

## Lizenz / Herkunft

Abgeleitete Liste unter [GPL-3.0](LICENSE) entsprechend den Lizenzen von HaGeZi und OISD. Quelle und Hinweise der Originalprojekte beachten. Keine Garantie, dass alle Dienste funktionieren oder jede Werbung erkannt wird.
