# Rappel R-B de E7, partie P-comp (PROTOCOLE_C5_SUIVANTE_RAPPEL.md, §§ 10.2 et 10.3)

> **À lire d'abord.** La référence est celle de la **phase 1 seule** (annotation ouverte, aveugle, adjugée). La phase 2 (jugement
> du regroupement des couples) **n'est pas faite**. La « précision sur la référence » ci-dessous est **indicative seulement** : un couple
> de E7 absent de la référence n'est **pas** prouvé faux. Le rappel est relatif à ce que les annotateurs ont trouvé (§ 13).
> Partie P-comp seule (60 textes) ; P-réel n'a pas encore de sorties. Aucune comparaison entre états.

Rôle : `python-engineer` (délégation rb-rappel-e7). Python justifié : outil de mesure hors moteur (§ 12 du protocole). Détail et nombres :
`rappel_rb_e7.json` (un élément par code de référence dans `codes`). Commandes : `LISEZMOI.md`.

## 1. Population et contrôles

| langue | textes | codes de référence | textes vides | textes interrompus en E7 | couples E7 par texte |
|---|---|---|---|---|---|
| fr | 40 | 147 | 0 | 0 | 234,5 |
| en | 20 | 73 | 0 | 0 | 49,2 |

- Poids de sondage par texte (population / tirés) : pcomp_en_indetermine 5,00, pcomp_fr_indetermine 7,69, pcomp_fr_negatif 7,69, pcomp_fr_positif 7,14.
- Texte de la feuille d'annotation, des entrées et de E7 : identiques pour les 60 textes (contrôle bloquant).
- Accord entre le codage libre de E7 et la requête fermée, sur les codes de référence : omis / inconnue : 95, omis / sans_requete : 29, omis / sans_requete_en_base : 6, produit / conclut : 90. Aucun code omis n'est conclu par la requête fermée, aucun code produit n'est refusé : **la cause 5 « génération » est vide**.
- Requête fermée (code du 22/12, PR #82) contre `complement.pl` avec le code de E7 (853b607a), mêmes base, K et requêtes, 214 paires :
  aucun écart (statut, complétude, détail, champs des atomes des paires `inconnue`) ; `scripts/controle_croise.py`. Rejeu de la requête fermée : sortie identique à l'octet.

## 2. Rappel

« Exact » : la notation de référence est produite par E7 (tout statut ; en E7, tous les couples sont conditionnels). « En amont seul » :
elle ne l'est pas mais un ancêtre strict l'est. « Principal » : moyenne pondérée des parts par texte (poids de sondage, grappe = texte,
bootstrap des textes dans chaque strate, 10^4, graine 20261222). « Rapport » : Σ w·produits / Σ w·codes. « Brut » : sur les codes, sans
poids ni grappe ; Clopper-Pearson **à lire comme tel** (il ignore la dépendance entre les codes d'un même texte).

| langue | rappel | codes | principal [IC 95 %] | rapport pondéré [IC 95 %] | brut [Clopper-Pearson] |
|---|---|---|---|---|---|
| fr | exact | 58/147 | 0,410 [0,322 ; 0,498] | 0,397 [0,320 ; 0,478] | 0,395 [0,315 ; 0,478] |
| fr | en amont seul | 31/147 | 0,199 [0,131 ; 0,272] | 0,211 [0,149 ; 0,275] | 0,211 [0,148 ; 0,286] |
| fr | exact ou en amont | 89/147 | 0,609 [0,522 ; 0,689] | 0,608 [0,541 ; 0,676] | 0,605 [0,522 ; 0,685] |
| en | exact | 32/73 | 0,438 [0,330 ; 0,542] | 0,438 [0,321 ; 0,551] | 0,438 [0,322 ; 0,559] |
| en | en amont seul | 8/73 | 0,117 [0,046 ; 0,196] | 0,110 [0,043 ; 0,187] | 0,110 [0,049 ; 0,205] |
| en | exact ou en amont | 40/73 | 0,554 [0,459 ; 0,644] | 0,548 [0,434 ; 0,653] | 0,548 [0,427 ; 0,665] |

Distance de l'ancêtre produit le plus proche, fr, « en amont seul » : 1 pas : 12, 2 pas : 4, 3+ pas : 15.
Distance de l'ancêtre produit le plus proche, en, « en amont seul » : 1 pas : 2, 2 pas : 3, 3+ pas : 3.
Un ancêtre produit n'est pas le code : « en amont » ne dit rien de la spécificité atteinte.

### Ventilations (rappel exact ; « amont » = exact ou en amont)

Familles : premier chiffre ; les notations à nom et à clé sont des familles à part (§ 9). Une cellule de moins de 20 codes est publiée
**sans commentaire comparatif** (§ 9 ; marquée `*`). Pour le type de texte, le domaine est l'ensemble des textes de ce type.

**Origine de la notation dans la référence**

| langue | origine | exact | principal [IC 95 %] | brut Clopper-Pearson | amont | amont principal |
|---|---|---|---|---|---|---|
| fr | adjugee | 16/43 | 0,345 [0,190 ; 0,508] | [0,230 ; 0,533] | 24/43 | 0,495 |
| fr | commune | 42/100 | 0,396 [0,282 ; 0,512] | [0,322 ; 0,523] | 65/100 | 0,639 |
| fr | precisee* | 0/4 | 0,000 [0,000 ; 0,000] | [0,000 ; 0,602] | 0/4 | 0,000 |
| en | adjugee | 7/25 | 0,289 [0,100 ; 0,500] | [0,121 ; 0,494] | 9/25 | 0,389 |
| en | commune | 25/48 | 0,479 [0,333 ; 0,625] | [0,372 ; 0,667] | 31/48 | 0,629 |

**Type de texte P-comp**

| langue | type | exact | principal [IC 95 %] | brut Clopper-Pearson | amont | amont principal |
|---|---|---|---|---|---|---|
| fr | indetermine | 17/36 | 0,513 [0,327 ; 0,699] | [0,304 ; 0,645] | 24/36 | 0,699 |
| fr | negatif | 23/51 | 0,432 [0,290 ; 0,579] | [0,311 ; 0,597] | 34/51 | 0,661 |
| fr | positif | 18/60 | 0,284 [0,154 ; 0,417] | [0,188 ; 0,432] | 31/60 | 0,467 |
| en | indetermine | 32/73 | 0,438 [0,330 ; 0,542] | [0,322 ; 0,559] | 40/73 | 0,554 |

**Famille N1**

| langue | famille | exact | principal [IC 95 %] | brut Clopper-Pearson | amont | amont principal |
|---|---|---|---|---|---|---|
| fr | 1* | 2/5 | 0,370 [0,000 ; 1,000] | [0,053 ; 0,853] | 3/5 | 0,611 |
| fr | 2* | 13/14 | 0,928 [0,781 ; 1,000] | [0,661 ; 0,998] | 13/14 | 0,928 |
| fr | 3 | 9/47 | 0,238 [0,104 ; 0,379] | [0,091 ; 0,333] | 18/47 | 0,375 |
| fr | 4 | 27/54 | 0,583 [0,421 ; 0,741] | [0,361 ; 0,639] | 42/54 | 0,821 |
| fr | 7* | 0/5 | 0,000 [0,000 ; 0,000] | [0,000 ; 0,522] | 2/5 | 0,412 |
| fr | 9* | 0/7 | 0,000 [0,000 ; 0,000] | [0,000 ; 0,410] | 3/7 | 0,403 |
| fr | cle* | 0/1 | 0,000 [0,000 ; 0,000] | [0,000 ; 0,975] | 0/1 | 0,000 |
| fr | nom* | 7/14 | 0,586 [0,295 ; 0,853] | [0,230 ; 0,770] | 8/14 | 0,673 |
| en | 1* | 0/1 | 0,000 [0,000 ; 0,000] | [0,000 ; 0,975] | 0/1 | 0,000 |
| en | 2* | 4/5 | 0,750 [0,000 ; 1,000] | [0,284 ; 0,995] | 5/5 | 1,000 |
| en | 3 | 7/24 | 0,250 [0,107 ; 0,406] | [0,126 ; 0,511] | 7/24 | 0,250 |
| en | 4 | 16/30 | 0,545 [0,350 ; 0,732] | [0,343 ; 0,717] | 20/30 | 0,667 |
| en | 7* | 0/1 | 0,000 [0,000 ; 0,000] | [0,000 ; 0,975] | 0/1 | 0,000 |
| en | 9* | 1/1 | 1,000 [1,000 ; 1,000] | [0,025 ; 1,000] | 1/1 | 1,000 |
| en | cle* | 0/1 | 0,000 [0,000 ; 0,000] | [0,000 ; 0,975] | 0/1 | 0,000 |
| en | nom* | 4/10 | 0,438 [0,111 ; 0,786] | [0,122 ; 0,738] | 7/10 | 0,750 |

**Deux premiers caractères, familles d'au moins 20 codes**

| langue | famille | exact | principal [IC 95 %] |
|---|---|---|---|
| fr | 31 | 9/46 | 0,249 [0,109 ; 0,394] |
| en | 31 | 6/22 | 0,233 [0,088 ; 0,400] |

## 3. Précision « sur la référence » — **indicative seulement** (phase 2 non faite)

Part des couples de E7 dont la notation est dans la référence du texte, ou est un ancêtre strict d'une notation de la référence
(lecture retenue de « ou en est un ancêtre » ; un descendant d'une notation de référence n'est pas compté).

| langue | part | couples | principal [IC 95 %] | rapport pondéré [IC 95 %] | Clopper-Pearson brut |
|---|---|---|---|---|---|
| fr | dans la référence ou ancêtre | 137/9379 | 0,0154 [0,0128 ; 0,0178] | 0,0146 [0,0118 ; 0,0175] | [0,0123 ; 0,0172] |
| fr | dont notation exacte | 58/9379 | 0,0068 [0,0054 ; 0,0082] | 0,0062 [0,0049 ; 0,0076] | [0,0047 ; 0,0080] |
| fr | dont ancêtre strict | 79/9379 | 0,0085 [0,0066 ; 0,0105] | 0,0084 [0,0062 ; 0,0107] | [0,0067 ; 0,0105] |
| en | dans la référence ou ancêtre | 50/984 | 0,0568 [0,0415 ; 0,0732] | 0,0508 [0,0373 ; 0,0659] | [0,0379 ; 0,0664] |
| en | dont notation exacte | 32/984 | 0,0375 [0,0239 ; 0,0533] | 0,0325 [0,0229 ; 0,0440] | [0,0223 ; 0,0456] |
| en | dont ancêtre strict | 18/984 | 0,0192 [0,0112 ; 0,0276] | 0,0183 [0,0104 ; 0,0271] | [0,0109 ; 0,0288] |

## 4. Perte de rappel des lectures filtrées (codes de référence produits par E7 puis écartés)

A-c : appui lexical direct (`s1_b2`). A-pref : rang de traduction cumulé (la politique historique est donnée pour mémoire). A-lex :
français seulement. Un `null` de filtre compte comme non retenu (règle du 20/12) et est compté à part. Effectifs petits : lire les codes.

| lecture | langue | codes perdus / produits | dont null | part perdue, principal [IC 95 %] | brut [Clopper-Pearson] | rappel exact après filtre [IC 95 %] |
|---|---|---|---|---|---|---|
| A-c | fr | 19/58 | 0 | 0,323 [0,199 ; 0,459] | 0,328 [0,210 ; 0,463] | 0,269 [0,197 ; 0,349] |
| A-c | en | 8/32 | 0 | 0,284 [0,111 ; 0,471] | 0,250 [0,115 ; 0,434] | 0,316 [0,208 ; 0,429] |
| A-lex | fr | 56/58 | 0 | 0,954 [0,884 ; 1,000] | 0,966 [0,881 ; 0,996] | 0,009 [0,000 ; 0,022] |
| A-lex | en | — | — | — | — | — |
| A-lex (vacuité vraie) | fr | 56/58 | 0 | 0,954 [0,884 ; 1,000] | 0,966 [0,881 ; 0,996] | 0,009 [0,000 ; 0,022] |
| A-lex (vacuité vraie) | en | — | — | — | — | — |
| A-pref | fr | 15/58 | 0 | 0,250 [0,142 ; 0,366] | 0,259 [0,153 ; 0,390] | 0,301 [0,225 ; 0,384] |
| A-pref | en | 4/32 | 3 | 0,113 [0,017 ; 0,250] | 0,125 [0,035 ; 0,290] | 0,388 [0,285 ; 0,487] |
| A-pref (historique) | fr | 45/58 | 0 | 0,772 [0,650 ; 0,882] | 0,776 [0,647 ; 0,875] | 0,072 [0,036 ; 0,113] |
| A-pref (historique) | en | 11/32 | 3 | 0,304 [0,139 ; 0,482] | 0,344 [0,186 ; 0,532] | 0,292 [0,199 ; 0,386] |

Le texte fr-156-positif, interrompu dans le rejeu de A-pref, ne porte aucun code de référence produit par E7 : les `null` de A-pref ne viennent
pas de lui (fr : 0, en : 0) :
ce sont les `null` de vacuité de `E7_pref` (première preuve sans aucun appui lexical).

## 5. Attribution des omissions exactes (§ 10.3)

Omission : code de référence non produit exactement (les « en amont » compris). Outil : `outils/mesure/requete_fermee.pl` (PR #82),
base et K de E7, `OEDIPAMAAS_INDEX_PERIME=accepter` déclaré. Ordre : hors portée, compilation, K, lecteur, noyau, sélection.
Règles de la PR #82 : jamais « lecteur » pour un atome à candidats `null` ou plus stricts que le noyau (il va en « non attribuée ») ;
une cause K seulement pour un atome non satisfait. « Mixte » : plusieurs causes différentes pour des atomes manquants.
Une notation **absente de `requetes_index.pl`** (clé, nom libre) n'a aucune requête à poser : classée « hors portée » (règle 0 : pas de
définition compilable), motif à part.

### Première cause

| langue | lecture K | groupe | n | hors portée | compilation | K lexicalisation | K connaissances | lecteur | noyau | sél. génération | sél. budget/délai | mixte | non attribuée |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| fr | litterale | toutes | 89 | 26 | 42 | 9 | 7 | 0 | 0 | 0 | 0 | 5 | 0 |
| fr | litterale | omis | 58 | 24 | 21 | 6 | 3 | 0 | 0 | 0 | 0 | 4 | 0 |
| fr | litterale | en_amont | 31 | 2 | 21 | 3 | 4 | 0 | 0 | 0 | 0 | 1 | 0 |
| fr | litterale | commune | 58 | 14 | 29 | 5 | 7 | 0 | 0 | 0 | 0 | 3 | 0 |
| fr | litterale | adjugee | 27 | 10 | 11 | 4 | 0 | 0 | 0 | 0 | 0 | 2 | 0 |
| fr | stricte | toutes | 89 | 26 | 42 | 1 | 15 | 0 | 0 | 0 | 0 | 5 | 0 |
| en | litterale | toutes | 41 | 7 | 18 | 6 | 3 | 0 | 0 | 0 | 0 | 7 | 0 |
| en | litterale | omis | 33 | 4 | 14 | 5 | 3 | 0 | 0 | 0 | 0 | 7 | 0 |
| en | litterale | en_amont | 8 | 3 | 4 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| en | litterale | commune | 23 | 4 | 8 | 3 | 2 | 0 | 0 | 0 | 0 | 6 | 0 |
| en | litterale | adjugee | 18 | 3 | 10 | 3 | 1 | 0 | 0 | 0 | 0 | 1 | 0 |
| en | stricte | toutes | 41 | 7 | 18 | 0 | 9 | 0 | 0 | 0 | 0 | 7 | 0 |

### Ensemble des causes (une omission compte dans chacune)

| langue | lecture K | groupe | n | hors portée | compilation | K lexicalisation | K connaissances | lecteur | noyau | sél. génération | sél. budget/délai | non attribuée |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| fr | litterale | toutes | 89 | 26 | 42 | 42 | 29 | 5 | 0 | 0 | 0 | 6 |
| fr | litterale | omis | 58 | 24 | 21 | 26 | 15 | 2 | 0 | 0 | 0 | 5 |
| fr | litterale | en_amont | 31 | 2 | 21 | 16 | 14 | 3 | 0 | 0 | 0 | 1 |
| fr | litterale | commune | 58 | 14 | 29 | 25 | 23 | 3 | 0 | 0 | 0 | 5 |
| fr | litterale | adjugee | 27 | 10 | 11 | 15 | 5 | 2 | 0 | 0 | 0 | 1 |
| fr | stricte | toutes | 89 | 26 | 42 | 16 | 56 | 5 | 0 | 0 | 0 | 6 |
| en | litterale | toutes | 41 | 7 | 18 | 17 | 21 | 6 | 0 | 0 | 0 | 1 |
| en | litterale | omis | 33 | 4 | 14 | 14 | 17 | 5 | 0 | 0 | 0 | 0 |
| en | litterale | en_amont | 8 | 3 | 4 | 3 | 4 | 1 | 0 | 0 | 0 | 1 |
| en | litterale | commune | 23 | 4 | 8 | 9 | 12 | 4 | 0 | 0 | 0 | 1 |
| en | litterale | adjugee | 18 | 3 | 10 | 8 | 9 | 2 | 0 | 0 | 0 | 0 |
| en | stricte | toutes | 41 | 7 | 18 | 4 | 32 | 6 | 0 | 0 | 0 | 1 |

Lecture « littérale » : un seul mot candidat sans sens suffit à la lexicalisation ; « stricte » : tous les candidats sans sens.
L'écart entre les deux est la sensibilité de l'attribution K.

### Détail

- fr : hors portée par motif : [lettres_doublees] 19, [type(concept)] 4, absente_de_l_index 3. Compilation (première cause) par statut : non_prise_en_charge 1, partielle 41. 132 atomes manquants (requêtes partielles comprises) ;
  atomes dont la cause « lecteur » est refusée (vers « non attribuée ») : 2 (omissions concernées : 2) ; « mixtes » contenant « non attribuée » : 1 ;
  causes K données à un atome marqué « plus strict que le noyau » (permis par le texte du § 10.3, mais moins sûr) : 12.
- en : hors portée par motif : [lettres_doublees] 3, [type(attribut)] 1, absente_de_l_index 3. Compilation (première cause) par statut : invalide 2, partielle 16. 65 atomes manquants (requêtes partielles comprises) ;
  atomes dont la cause « lecteur » est refusée (vers « non attribuée ») : 1 (omissions concernées : 1) ; « mixtes » contenant « non attribuée » : 0 ;
  causes K données à un atome marqué « plus strict que le noyau » (permis par le texte du § 10.3, mais moins sûr) : 9.
- Une cause 1 (compilation) masque souvent aussi des causes K : voir l'ensemble des causes.
- Cause 5, budget ou délai : aucun des 60 textes n'est interrompu en E7. « r hors des 200 fiches » est sans objet : le codage libre de E7
  prend ses candidats dans tout l'index (`codage:candidates/5`, mode indexé).
- Les omissions de cause 4 ou 5 (il n'y en a aucune) n'appellent donc pas de relecture. Aucun contrefactuel n'a été fait (§ 10.3).

## 6. Contrôle de l'hypothèse de R-A1 : la notation de fiche des textes positifs est-elle dans la référence R-B ?

14 textes positifs (tous français) de la partie P-comp : absente 1, exacte 12, référence plus générale (ancêtre de la fiche) 1.

| texte | rb | notation de fiche | dans la référence | origine | E7 sur la fiche | notations de référence apparentées |
|---|---|---|---|---|---|---|
| fr-136-positif | rb-087 | `31AA2363` | exacte | commune | omis | `31AA2363` |
| fr-150-positif | rb-098 | `94M6121` | exacte | commune | en amont | `94M6121` |
| fr-154-positif | rb-032 | `94I2111` | référence plus générale (ancêtre de la fiche) | — | omis | `94I2` |
| fr-156-positif | rb-110 | `71O925` | exacte | commune | omis | `71O925` |
| fr-158-positif | rb-115 | `92L55` | exacte | commune | en amont | `92L55` |
| fr-160-positif | rb-053 | `71F522` | exacte | commune | omis | `71F522` |
| fr-174-positif | rb-056 | `51FF51` | absente | — | omis | — |
| fr-178-positif | rb-101 | `48C85450` | exacte | adjugee | en amont | `48C85450` |
| fr-44-positif | rb-085 | `31AA22152` | exacte | adjugee | omis | `31AA22152` |
| fr-46-positif | rb-086 | `31A46331` | exacte | commune | omis | `31A46331` |
| fr-66-positif | rb-054 | `31AA5339` | exacte | commune | omis | `31AA5339` |
| fr-72-positif | rb-107 | `11HH(BARBARA)32` | exacte | commune | omis | `11HH(BARBARA)32` |
| fr-74-positif | rb-105 | `11HH(GUDULA)2` | exacte | commune | omis | `11HH(GUDULA)2` |
| fr-98-positif | rb-039 | `11HH(ELISABETH OF PORTUGAL)34` | exacte | commune | omis | `11HH(ELISABETH OF PORTUGAL)34` |

E7 sur ces 14 notations de fiche : en amont 3, omis 11 (accord avec `rappel_ra/ra1/ra1.json`).

Observations, sans modifier la référence : `fr-154-positif` (fiche `94I2111`, « Ulysse a le mal du pays ») porte dans la référence
l'ancêtre `94I2` ; `fr-174-positif` (fiche `51FF51`, « Ancienneté, Vieillesse ») n'a ni la fiche ni un parent, alors que le texte dit
« une figure allégorique de la Vieillesse ». Le second cas peut être un manque de la phase 1 (à examiner en phase 2 ou par un annotateur,
jamais d'après le moteur).

## 7. Limites

- Phase 1 seule : **le sens du biais n'est pas connu**. La phase 2 ajoutera des codes justes tirés des couples des états (donc souvent
  produits par E7), ce qui tend à relever le rappel par rapport à celui-ci ; les codes que personne ne trouve abaisseraient le rappel vrai
  (§ 13 : même la référence complète surestime). La part trouvée par une seule des deux phases (§ 10.2) n'est pas calculable.
- 40 textes fr et 20 en, P-comp seulement (textes courts, construits pour des fiches) ; l'anglais est la seule strate indéterminée. Aucune
  extrapolation à P-réel. Les strates fr se combinent avec des poids presque égaux.
- Intervalles : bootstrap percentile sur 13 à 20 textes par strate, sans validation de couverture par simulation (contrairement au § 5,
  qui ne porte que sur la précision) ; aux bords (0 ou 1) il dégénère : voir alors le Clopper-Pearson brut.
- L'attribution est une règle d'ordre ; les candidats des atomes suivent la définition de la mesure 0.4, non celle du noyau.
- Le code qui lit les textes dans la requête fermée est postérieur à E7 ; le contrôle croisé (§ 1) ne montre aucun écart sur ces paires.
- Contre-annotation humaine (CAH v2) non faite. Les scripts et leurs tests sont d'un seul auteur (§ 12.1 demande des agents distincts).
