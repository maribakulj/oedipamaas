# Chantier R : synthèse (R5)

18/12. Orchestrateur. Étude seulement : le noyau 0.4 n'a pas été modifié. Toutes les pièces sont dans ce dossier ; le journal
détaillé est dans `PLAN.md`. Les mesures portent sur la partie de développement du banc (32 cas, 64 lignes FR/EN) ; la
partie scellée (39 cas, 78 lignes) n'a été ni exécutée ni lue par les concepteurs.

## 1. Question

« Le Sacrifice d'Isaac par Abraham » désigne par convention un épisode (Gn 22) dont l'événement nommé n'est pas accompli.
Le comprendre demande une connaissance narrative absente de la chaîne linguistique. La propriétaire a demandé de distinguer
six choses : D1 satisfaction compositionnelle d'une description ; D2 désignation d'individu ; D3 désignation de sujet ou de
récit ; D4 connaissances internes au récit ; D5 assertions sur la situation figurée ; D6 assertions documentaires sur le
sujet déclaré. Et de ne jamais transférer une connaissance du récit vers les faits figurés.

## 2. Ce qui a été fait

| Phase | Pièce | Résultat principal |
|---|---|---|
| R1-A audit formel | `R1A_audit/AUDIT.md` | E1 : `genre: "titre"` fait du titre une prémisse `affirme`/`represente`. E2 : portée par défaut `represente`. E3 : aucun test de D15/I2 sur le chemin du noyau. D3, D4, D6 sans expression ; aspect ignoré |
| R1-B ressources | `R1B_ressources/ETUDE.md` | Getty IA sans dump ni API ; Wikidata P921/P180 ; Iconclass (l'interruption n'est que dans des libellés de phase) ; CIDOC-CRM P129 contre P62/P138 ; licences L1–L9 à décider |
| R1-C, R2 banc | `banc/` (v1.1 : 71 cas, 142 lignes, 1 412 assertions ; 7 familles) ; `GUIDE_ANNOTATION.md` (P1–P6) | Double annotation : niveau κ 0,978–0,988, valeur κ 0,932–0,960, piège κ 0,45–0,83 |
| R2 référence | `R2_reference/v1_1/` | Adjugée, contrôle 0 erreur, 0 écart FR/EN. Deux accords A=B ramenés à l'accord par l'orchestrateur (règle « § 8 seulement ») |
| R3 étalon Iconclass | `R3_etalon/etalon_gele.jsonl` (1ca215a5…) | Accord initial faible (Jaccard figure 0,23, surtout par la politique d'ancêtres) ; règle E1–E8 ; vérification à l'aveugle des entrées à annotation unique 122/126, témoins 40/40 ; gelé avant toute sortie |
| R3 protocole | `R3_PROTOCOLE.md` (§ 3 bis gelé avant exécution) | C1–C5 × M0/M1 ; règle de comparaison (A) |
| R3 mesures | `R3_mesures/` | 640 documents, 0 anomalie ; passage complet et passage contraint (délai 5 s, budget 50 000) |
| R3 hors-étalon | `R3_hors_etalon/DESAVEUGLEMENT.txt` | 150 codes jugés à l'aveugle (règle fixée d'avance) |
| R3 typologie | `R3_typologie/` (révisée après vérification indépendante) | Mécanismes fiables ; fautes suffisantes par sonde contrefactuelle |
| R4 architectures | `R4_architectures/PROPOSITIONS.md`, `PROPOSITIONS_V2.md`, `REFERENCES_VERIFIEES.md` | Quatre architectures, puis v2 après contradiction |
| R4 contradiction | `R4_contradiction/CONTRADICTION.md` | 32 objections dont 6 bloquantes, toutes acceptées par l'auteur |

## 3. Mesures du moteur actuel (C1 = description seule, M0, passage complet, statut ≥ conditionnel)

| Mesure | Valeur [IC 95 %, apparié par groupe] |
|---|---|
| Codes produits | 12 433 pour 64 descriptions (médiane ≈ 190 par ligne), tous conditionnels sauf 9 |
| Précision sur les codes étalonnés (310) | 0,787 [0,724 ; 0,852] |
| Précision stricte (tous codes) | 0,020 [0,016 ; 0,024] |
| Part de faux parmi les codes hors étalon (échantillon aveugle de 150) | 0,867 [0,803 ; 0,912] ; justes 0,060 [0,032 ; 0,110] |
| Précision effective estimée | ≈ 0,07 |
| Rappel (bases de figure) | 0,494 [0,426 ; 0,559] |
| Rappel des thèmes (actions, scènes) | 0,183 [0,104 ; 0,269] (19/104) |
| Transferts vers la figure | C1 : 22 sur 11 lignes ; C3 (titre en genre « titre ») : 82 sur 28 lignes ; C4 (sujet en genre « notice ») : 121 sur 32 lignes ; C5 (titre dans son champ, sans description) : 0 code |

Effets : le titre ajouté à la description (C2) modifie le graphe figuré (une relation affirmée tirée du titre sur
fils-prodigue-taverne-F6.en ; deux codes changent de statut sur mort-harold-F7.fr ; plus de documents interrompus au passage
contraint). `OEDIPAMAAS_REFONTE=1` (M1) retire environ 900 codes en C1 sans effet mesurable sur précision et rappel, et ne
produit jamais d'assertion `non_ancre`. Sous délai et budget réduits, les codes des documents interrompus passent à
`incomplet` (rappel −0,032 [−0,093 ; 0,000]) ; aucun transfert ne s'ajoute.

## 4. Typologie des échecs (sur la trace)

1. **Titre et sujet lus comme description.** Faute suffisante pour 3 249/3 249 codes produits sans description (C3, C4).
   Le titre est aussi concaténé à la description en C2 (`oedipamaas.pl:1319-1324`). Une notice produit `41D2651`
   (« broderie ») au statut `candidat`, sans hypothèse (mort-harold-F7.fr) : conclusion inconditionnelle tirée d'un texte qui
   ne décrit pas l'image. Les autres codes C4 ne sont conditionnels que par leurs hypothèses de sens.
2. **Compilation des libellés affaiblie.** 21 des 22 transferts C1 ; faute suffisante aussi pour 43/82 (C3) et 69/121 (C4)
   transferts ; 77 des 157 omissions. Défaut associé : 118 requêtes « individu + attribut » (61 en, 57 fr) réduites au
   nom, au statut `compilee`, sans raison déclarée (contraire à `definitions.pl:57-60`).
3. **Surgénération par alternatives et hyperonymes.** Disjonction satisfaite par un seul membre (6 069), chemin
   d'hyperonymie sous hypothèse de sens (5 196). Rejoint l'étude #57 sur les sens absurdes.
4. **Récit inexprimable.** Sur les 304 assertions de référence de niveau `recit` (développement), 294 n'ont aucune
   expression dans le moteur ; le documentaire et les méta-assertions négatives non plus. La désignation est confondue
   avec la figuration (D2 contraire 40/76, D5 7/50).
5. **Récit rapporté dans une description.** Il entre dans le graphe figuré (sondes S09, S12 de l'audit).
6. **Omissions non narratives.** Inférence de scène (39), lecture (26), K (13), délai (2).

**Ce qui n'échoue pas par manque de connaissance narrative.** Aucune omission de figure ne vient d'un manque d'histoire,
et aucun transfert ne vient d'un K narratif (K n'en contient pas). Sur ce banc, le défaut principal n'est pas l'absence de
connaissance narrative, mais (i) la portée donnée aux textes qui ne décrivent pas l'image, (ii) la compilation des
libellés, (iii) l'impossibilité d'exprimer le récit et le document comme mondes distincts.

## 5. Architectures (v2, après contradiction)

| | Objet | Verdict contradictoire | Dépend de |
|---|---|---|---|
| **D0** | Titre et sujet analysés hors du processus de figure (S0) ; chemin `texte` + genre non descriptif fermé | recevable, préalable à tout | Q-R1, Q-R2 |
| **D-r** | Récit rapporté marqué (`source`) par une liste déclarée de marqueurs | recevable sous conditions | Q-R13 |
| **D-c** | Compilation des libellés de récit | relève du chantier A | — |
| **A⁻** | Canal des sujets déclarés, processus séparé ; désignation au plus `designe_sous_hypothese(usage_conventionnel)` | recevable sous conditions | D0, Q-R3, Q-R4, Q-R15 |
| **`ancrage/2`, puis R-PROJ** | Aspect : un acte projeté ou interrompu n'est pas lu comme accompli | différé (R-PROJ v1 faisait monter des statuts) | cadre existant |
| **C** | Mondes `iconographie(E)` (conventions d'Iconclass) et `recit` (textes, par variante) | C-ic à rejeter dans `recit` ; C-txt sous conditions | Q-R14, Q-R6, licences |
| **B1** | Identification par abduction nommée, en expérience | expérience seulement ; B2 rejeté | Q-R0, Q-R7, Q-R8 |

Garantie de non-transfert : formulée en non-interférence (la sortie de figure ne dépend que de la description et de K).
Le théorème de découpage (Lifschitz et Turner, ICLP 1994) ne vaut que pour la spécification (ensembles réponses), pas pour
le code Prolog (SLDNF, état global, délais) ; un lemme de pertinence reste à démontrer ; **l'expérience X0 (titre varié,
0 différence avec C1) et l'isolement par processus font foi.** La non-interférence ne couvre pas le récit rapporté dans la
description : il faut aussi D-r.

Ce qui reste vrai quoi qu'il arrive : aucun gain de rappel en figure n'est à attendre de A, B ou C (toute variation du
canal de figure serait un transfert) ; la main retenue d'Abraham donne « non établi », jamais « réfuté », sauf appui négatif
dans la description ; le récit n'entre pas dans K ; une base narrative rédigée par des agents reste non attestée (F-1,
F-21).

## 6. Ordre recommandé

1. Instrument de mesure : budget déterministe, filtre (ii) sans codes sans preuve (orchestrateur).
2. D0 puis D-r, avec X0-titre et X1-notice à tolérance nulle (critères fixés dans `PROPOSITIONS_V2.md` § 6).
3. En parallèle, sans attendre R : chantier A (dont la tâche #91, couverte par l'autorisation du 14/12), chantiers B/C et
   #67 (surgénération, sens absurdes).
4. A⁻, puis `ancrage/2` et R-PROJ, puis C et B1 selon les décisions.

Aucune implémentation n'est lancée : D0 dépend de Q-R1 et Q-R2.

## 7. Décisions pour la propriétaire

Pour lancer D0 (bloquantes) :

- **Q-R1 (E1)** Sens de `genre: "titre"` : (a) déclaration de titre, routée hors de la figure (recommandée) ; (b) genre sans
  effet, documenté ; (c) refus.
- **Q-R2 (E2)** Genres non descriptifs sur le chemin de figure : (a) champ `sujet` seul ; (b) `non_ancre` par défaut ;
  (c) hypothèse explicite de figuration ; (d) statu quo documenté ; (e) refus par erreur structurée. Sous-question : le
  genre `inconnu` est-il lu comme description ou refusé ? Seul le refus tient l'invariant pour tous les genres ; `non_ancre`
  le tient sauf pour `inconnu`.
- **Q-R0** La non-interférence stricte est-elle l'invariant du chantier ? (a) oui ; (b) sous-canal marqué, statut au plus
  `candidat`, sortie de figure stricte toujours rendue à part ; (c) la lettre de D15 et de FONDEMENTS § 5. (a) va plus loin
  que D15 et ferme B+.
- **Q-R13** Récit rapporté dans une description ou une notice : (a) portée `source` par marqueurs déclarés, le reste hors
  garantie déclarée ; (b) (a) + `non_ancre` pour le passé narratif sans ancrage visuel ; (c) statu quo (contraire à la
  consigne du 17/12).

Pour les étapes suivantes : Q-R3 (canaux de sortie, D24 non tranchée), Q-R4 (usage et seuil des codes de sujet), Q-R5
(nom d'épisode dans une description), Q-R6 (base narrative et sources), Q-R7 (abduction : hors noyau ou dans NOYAU 0.4),
Q-R8 (B+), Q-R10 (ordre de présentation), Q-R14 (nature des faits d'Iconclass : monde `iconographie`, recommandé), Q-R15
(statut le plus fort d'une désignation par le titre). Détail et conséquences : `PROPOSITIONS_V2.md` § 7.

Autres points : licences L1–L9 (`R1B_ressources/ETUDE.md` § 8 ; L5 Perseus demande aussi d'offrir les modifications) ; la
documentation de M1 (`mondes.pl` v2 ne produit pas `non_ancre`, contrairement à `ASSERTIONS.md:31`) ; les dépendances
d'annotation D6–D11 et d'étalon D-TYP, D-TYPE, D-INSCR, D-EE (lectures conformes au guide appliquées) ; une relecture
d'origine différente (A, B et les adjudicateurs sont de la même famille de modèles).

## 8. Limites

- 32 cas de développement : les intervalles sont larges ; la partie scellée attend une architecture figée.
- L'étalon de figure exclut par construction ce qui demande l'histoire : il mesure les transferts, pas un gain narratif.
  Le gain narratif se mesure sur la référence d'assertions (niveaux `recit`, `designation_recit`, `documentaire`).
- L'étalon n'annote pas tous les objets (E8) ; 9 doutes jugés sans sortie, publiés à part, étalon non modifié.
- Annotateurs, adjudicateurs, auteur et contradicteur sont des modèles de la même famille.
- Le filtre « tous codes » comptait des codes `incomplet` sans preuve ; la variante corrigée est publiée, la mesure
  principale n'était pas touchée.
- Une ligne scellée ([groupe scellé]) a été en partie vue par l'adjudicateur de l'étalon, sans usage ; comptée
  comme exposée.
