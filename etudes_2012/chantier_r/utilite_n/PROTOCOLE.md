# Mesure d'utilité du prototype narratif N : protocole (figé le 22/12, avant toute mesure)

Décisions de la propriétaire : N reste limité à une vingtaine d'épisodes ; aucun enrichissement massif avant mesure
d'utilité (20/12) ; le canal des sujets déclarés et N restent des composants distincts, sans transfert automatique de
faits entre les couches (22/12). Ce protocole dit ce qu'on mesure, sur quoi, et ce qui décidera, avant de regarder.

## 1. Ce que « utile » veut dire

N ne fournit jamais un fait à la figure ni au canal A⁻. Son utilité ne peut donc être que **consultative**, dans le
canal exploratoire (statut ≤ `candidat`, jamais fusionné dans la sortie de figure). Trois usages candidats :

- **U1, reconnaissance d'épisode.** Une description dont les événements et rôles recouvrent ceux d'un épisode de N
  rend cet épisode candidat. Gain mesuré par rapport au moteur sans N : épisodes justes ajoutés, faux ajoutés.
- **U2, signalement d'écart.** Une description qui affirme d'un épisode un fait que N donne autrement (agent, issue,
  ordre) ou que la typologie X-ic bis classe comme convention ou absence de composition reçoit une mention
  « non narratif » (information, jamais un retrait ni une baisse de statut).
- **U3, choix entre sous-notations.** N aide-t-il à choisir la bonne sous-notation d'un épisode reconnu ? X-ic bis
  prédit que non (36 % des faits des sous-notations sont sans appui narratif) : la mesure le vérifie.

## 2. Population (développement seulement)

Documents du banc R de développement et des 240 notices réelles du 20/12 dont l'étalon de **développement** contient
une des 20 notations d'épisode de N ou une de leurs sous-notations ; plus 20 témoins négatifs tirés (graine
`utilite_n_2212`) parmi les documents qui n'en contiennent aucune. Aucune référence scellée, aucun jeu indépendant.
Si la population compte moins de 30 documents positifs, la mesure est rapportée comme exploratoire et aucun seuil
n'est appliqué (on ne complète pas la population d'après les résultats).

## 3. Procédé

- Appariement texte → N par un script expérimental hors moteur (Python, justification : expérimentation sans effet
  sur le moteur ; l'éventuel composant retenu serait réécrit en Prolog), qui ne lit que les lemmes et relations du
  lecteur déjà produits par le moteur et `faits.tsv` ; règle d'appariement écrite et figée avant la mesure, versions
  de N et du moteur notées par empreinte.
- Licence : les faits issus des versions Perseus (Ovide, latin et anglais) ne sont utilisés que si la décision de la
  propriétaire sur leur licence le permet ; sinon la mesure porte sur les versions LSG, KJV et Nisard seules, et le dit.
- Jugement des épisodes ajoutés (U1) et des mentions (U2) par deux annotateurs à l'aveugle (sans la sortie de l'autre
  ni le score), désaccords adjugés ; κ publié.

## 4. Critères de décision (fixés ici)

- **U1 utile** si les épisodes justes ajoutés sont au moins 5 et la précision des ajouts au moins 0,8 (borne basse de
  Wilson ≥ 0,6). Sinon : pas d'extension de N pour U1.
- **U2 utile** si au moins 70 % des mentions sont jugées pertinentes (borne basse ≥ 0,5) et que leur nombre dépasse 10.
- **U3** : rapporté sans seuil (hypothèse nulle attendue).
- Coût : temps de l'appariement par document et mémoire, à rapporter avec la mesure.
- Quel que soit le résultat, aucune extension au-delà d'une vingtaine d'épisodes sans nouvelle décision ; un résultat
  favorable autorise seulement à proposer, avec son coût, une extension bornée.

## 5. Sorties

`utilite_n/` : règle d'appariement figée (avec empreinte), sorties, jugements, adjudication, `RESULTATS.md` avec les
résultats défavorables gardés.
