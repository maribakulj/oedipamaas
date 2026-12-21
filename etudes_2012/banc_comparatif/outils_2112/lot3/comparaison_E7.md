# Contrôle 3 : comparaison couple par couple avec E7 de c5 (853b607) ; exécution du lot 3 (6aabd9f4), délai de 300 s

Chiffres détaillés : `comparaison_E7.json` (par langue et type, par texte). Clé de comparaison : (langue, fiche, notation, type de texte) ; champs comparés : statut, nombre de
preuves, nombre d'hypothèses, s1_b2, exploitable, classe d'usage, certifié, note de renforcement. Aucun seuil, aucune correction : un constat.

## Résultat

| | E7 (c5) | lot 3 |
|---|---|---|
| couples conclus | 75 945 | 75 945 |
| clés communes | 75 945 | 75 945 |
| **égaux sur tous les champs** | **75 945** | |
| clés communes aux champs différents | 0 | |
| **ajoutés** | 0 | |
| **retirés** | 0 | |
| textes sans aucun écart | 396 sur 396 codés | |
| textes exclus à 300 s | fr 42, 70, 200 indéterminés ; fr 126 négatif | les mêmes 4 |

Par langue et type, les comptes sont ceux de E7 : en indéterminé 5 413, fr indéterminé 20 569, fr négatif 24 072, fr positif 25 891 couples ; 560, 618, 810 et 835 de vue (c) (s1_b2).
Les temps de mur de la tranche de c5 (E7, 4 morceaux : 147, 933, 1 127, 1 851 s) sont retrouvés (135, 923, 1 125, 1 823 s, mais deux processus à la fois, et le chargement de K compris).
La base reconstruite est identique à celle de c5 pour les trois maillons de la chaîne (libelles_lus, definitions_index, requetes_index : mêmes sha256 que `E7/passe.json`) ; le K a le même contenu que celui du 17/12 (k.pl identique à l'octet, sauf la ligne de provenance du fichier de configuration).

## Cause probable de l'absence d'écart (ce qui est vérifié et ce qui ne l'est pas)

PR fusionnées depuis 853b607 (`git log 853b607..6aabd9f4`) qui touchent le moteur (`oedipamaas/`) : #62 (D0, F-37 : le titre est une déclaration hors de la figure ; protocole 1.4), #63 (D0-b, D-r : ancrage requis
par genre, récit rapporté, protocole 1.5 ; `interpretation.pl`, `marqueurs_recit.pl`, `oedipamaas.pl`), #64 (Q-A3 : relevé des justifications des réfutations documentaires dans `satisfaction.pl`/`codage.pl`,
postulats des réfutations dans `sortie_noyau.pl`), #65 (garde C_E des alias réfutés, `alias_refutes.pl` ; Q-A1 (a) : relations d'individus non attestées compilées en mode complet, `compiler.pl`, `valider.pl`), #50 (prototypes O1 à O3-A,
`outils/k/`, hors moteur). #53, #66 à #69 : documents et registre.

- **Le lecteur** : le chemin du banc (comme celui de c5) appelle `interpretation:interpreter/6` sans option. Le commentaire de `interpretation.pl` dit que ce chemin « historique » est « celui d'avant » : l'ancrage requis
  (D0-b) et le récit rapporté (D-r) sont des **options** que seule la commande (`oedipamaas.pl`) pose, selon le genre du document. Le harnais de c5 ne passe pas par la commande ; D0 (titre), D0-b, D-r et le protocole 1.5 n'y sont donc pas exercés.
  **C'est une limite de ce que mesure O dans le banc, non un défaut de l'exécution** : O ici est le noyau et le lecteur historique sur des descriptions, comme c5, et non la commande avec son routage par genre.
- **Le noyau** : les changements de `satisfaction.pl` et de `codage.pl` ajoutent un relevé (réfutations documentaires) sans modifier résultat ni preuves (leur en-tête le dit). Le changement du constructeur de K (Q-A1 (a)) est sans effet sur ce K :
  reconstruit par le code de 6aabd9f4, `k.pl` est identique à l'octet près à celui du 17/12 (une seule ligne diffère : la provenance du fichier de configuration).
- **La traduction de sortie** (`sortie_noyau.pl`, appelée par l'adaptation A5 pour `usage`, `exploitable`) : les nouvelles raisons d'inexploitabilité (C_E, Q-A2, Q-A4) ne changent aucun champ sur ces 75 945 couples (classe d'usage et exploitable égaux ; aucun couple exploitable).

Aucun de ces constats n'a été obtenu par une exécution d'isolement (aucun PR n'a été retiré pour voir) : ils reposent sur la lecture des en-têtes et des diffs, et sur l'égalité observée. Hypothèse la plus économique : les changements fusionnés sont inertes sur ce chemin de mesure.
