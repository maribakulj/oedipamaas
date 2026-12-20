# Prototype narratif N : schéma (orchestrateur, 20/12)

Q-R6 : une vingtaine d'épisodes, versions et sources explicites ; faits `recit(E, V)` (monde du récit, Q-R14) ;
statut `connaissance_non_attestee` (pas de relecteur humain). Aucun lien avec le moteur à ce stade.

Fichier `faits.tsv`, une ligne par fait, colonnes (tabulation) :

| colonne | contenu |
|---|---|
| id | `N<episode>-<version>-<nnn>`, par exemple `N73D6-kjv1769-001` |
| episode | notation Iconclass de l'épisode (liste figée `etudes_s9/E3/EPISODES.tsv`) |
| version | identifiant de version de la source : `lsg1910`, `kjv1769`, `ovide_lat_magnus1892`, `ovide_fr_nisard1850`, `ovide_en_more1922` |
| reference | référence exacte du passage qui porte le fait (Mt 27:35 ; Mét. IV, 706-720) |
| sorte | `participant`, `evenement`, `role`, `ordre`, `lieu`, `temps`, `objet`, `accomplissement` |
| terme | terme Prolog sans variable, sur le vocabulaire ci-dessous |
| citation | les mots du passage qui portent le fait (au plus 25) |
| statut | toujours `connaissance_non_attestee` |

Vocabulaire des termes (anglais, minuscules, atomes entre apostrophes si besoin) :
- `participant(P)` : P est un participant nommé ou décrit (`christ`, `'roman soldiers'`).
- `evenement(Ev, Type)` : un événement du passage, Ev identifiant local (`e1`, `e2`…), Type un lemme anglais.
- `role(Ev, Role, P)` : Role parmi `agent`, `patient`, `theme`, `beneficiaire`, `instrument`, `lieu`, `temps`, `destinataire`.
- `ordre(Ev1, Ev2)` : Ev1 précède Ev2 dans le récit.
- `lieu(Ev, L)`, `temps(Ev, T)`, `objet(O)`.
- `accomplissement(Ev, accompli | non_accompli | tente | annonce | indetermine)` : seulement ce que le passage dit ;
  jamais présumé du nom de l'épisode. Un événement annoncé au futur est `annonce`.

Règles : un fait n'est écrit que si le passage le dit ; une variante entre versions donne deux faits, un par version
(c'est voulu : « variantes et versions explicites ») ; pas de connaissance extérieure (tradition, autre texte, Iconclass).
