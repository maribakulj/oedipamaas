#!/usr/bin/env bash
# D2 : faits reproduits par la commande (voir repro_commande.sh)
B=${1:-/home/user/donnees/base_main_1912}; cd "$(dirname "$0")"
echo "# texte | langue | motif ; puis lignes : notation, compilation, satisfaction, exploitabilite, hypotheses"
for t in 'fr|Le Christ en croix.|^11H\(JOSEPH\)$' 'en|Christ on the cross.|^11H\(JOSEPH\)$' 'en|A view of Paris with a bridge.|^11H\(DENIS\)$' 'fr|La Vierge Marie et l enfant.|^11H\(JOACHIM\)$' 'en|Mary and the child.|^11H\(JOACHIM\)$' 'fr|Une vue de Paris avec un pont.|^11H\(DENIS\)$'; do
  IFS='|' read -r l tx re <<< "$t"; echo "## $tx | $l | $re"; ./repro_commande.sh "$B" "$l" "$tx" "$re"; done
