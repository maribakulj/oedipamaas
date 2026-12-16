#!/bin/bash
# écrit toutes les 30 s l'heure, la mémoire libre et la mémoire résidente des swipl (diagnostic des redémarrages du conteneur)
while true; do echo "$(date +%T) libre_Mo=$(free -m | awk '/Mem/{print $7}') swipl_rss_Mo=$(ps -eo rss,args | awk '/swipl/ && !/awk/{s+=$1} END{print int(s/1024)}') uptime=$(cut -d' ' -f1 /proc/uptime)" >> /home/user/donnees/bancs_phase1/v3/mesure_noyau04_6f09031/brut/surveillance_memoire.log; sleep 30; done
