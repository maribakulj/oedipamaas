| langue / strate | docs | R : codes >= cond. | R : docs avec codes | D : codes >= cond. | D : docs avec codes | communs | propres à R | propres à D |
|---|---|---|---|---|---|---|---|---|
| en/cartel | 40 | 691 | 15 | 4080 | 40 | 691 | 0 | 3389 |
| en/notice | 40 | 546 | 14 | 6202 | 40 | 546 | 0 | 5656 |
| en/mixte | 40 | 767 | 22 | 7701 | 40 | 767 | 0 | 6934 |
| fr/cartel | 40 | 1874 | 31 | 5220 | 40 | 1874 | 0 | 3346 |
| fr/notice | 40 | 1398 | 31 | 6635 | 40 | 1398 | 0 | 5237 |
| fr/mixte | 40 | 2440 | 32 | 10216 | 40 | 2440 | 0 | 7776 |
| **en (total)** | 120 | 2004 | 51 | 17983 | 120 | 2004 | 0 | 15979 |
| **fr (total)** | 120 | 5712 | 94 | 22071 | 120 | 5712 | 0 | 16359 |
| **total** | 240 | 7716 | 145 | 40054 | 240 | 7716 | 0 | 32338 |

Distribution de `lecture.marqueurs_sans_portee` (nombre de documents par valeur) :

| cellule | R | D |
|---|---|---|
| en/cartel | {0: 40} | {0: 40} |
| en/notice | {0: 40} | {0: 40} |
| en/mixte | {0: 39, 1: 1} | {0: 39, 1: 1} |
| fr/cartel | {0: 40} | {0: 40} |
| fr/notice | {0: 39, 1: 1} | {0: 39, 1: 1} |
| fr/mixte | {0: 38, 1: 1, 2: 1} | {0: 38, 1: 1, 2: 1} |
| total | {0: 236, 1: 3, 2: 1} | {0: 236, 1: 3, 2: 1} |

Documents en erreur / incomplets / interrompus :

| cond. | en erreur | incomplets (`complet` faux) | `interruption` non nul |
|---|---|---|---|
| R | 0 | 0 | 0 |
| D | 0 | 0 | 0 |

Réserves de `CHANTIER_R.md` § 4.4 (motifs figés de `motifs_reserves.txt`) : textes portant la forme, par cellule, et codes >= cond. de ces textes :

| forme | textes | par cellule | codes R >= cond. | docs avec codes R | codes D >= cond. |
|---|---|---|---|---|---|
| a | 10 | {'en/cartel': 3, 'en/mixte': 5, 'fr/cartel': 1, 'fr/mixte': 1} | 428 | 7 | 1693 |
| b | 0 | {} | 0 | 0 | 0 |
| d | 0 | {} | 0 | 0 | 0 |
| e | 1 | {'fr/notice': 1} | 52 | 1 | 231 |
| f | 0 | {} | 0 | 0 | 0 |
| e_large | 1 | {'fr/notice': 1} | 52 | 1 | 231 |
| union a,b,d,e,f | 11 | | 480 | 8 | |

Détail par ligne de motif (forme.langue.rang) :

| motif | textes | codes R >= cond. | docs avec codes R |
|---|---|---|---|
| a.fr.1 | 0 | 0 | 0 |
| a.fr.2 | 2 | 230 | 2 |
| a.fr.3 | 0 | 0 | 0 |
| a.en.1 | 0 | 0 | 0 |
| a.en.2 | 6 | 198 | 5 |
| a.en.3 | 2 | 0 | 0 |
| b.fr.1 | 0 | 0 | 0 |
| b.en.1 | 0 | 0 | 0 |
| d.fr.1 | 0 | 0 | 0 |
| e.fr.1 | 1 | 52 | 1 |
| e.en.1 | 0 | 0 | 0 |
| e.en.2 | 0 | 0 | 0 |
| e_large.fr.1 | 1 | 52 | 1 |
| e_large.en.1 | 0 | 0 | 0 |
| f.fr.1 | 0 | 0 | 0 |
| f.en.1 | 0 | 0 | 0 |
