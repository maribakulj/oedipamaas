# Contre-annotation humaine P1 et c5 (19/12), version 2 : dispositif prêt à remettre (préparation du 20/12)

> **LA CONTRE-ANNOTATION HUMAINE N'EST PAS RÉALISÉE.** Rien dans ce dossier n'a été annoté par un humain. Aucune mesure n'existe : la justesse des annotations des agents
> reste **non mesurée** (D-6). Ne citer aucun effectif de ce dossier comme un résultat : ce sont des tailles de plan.
> Spécification : `docs/CONTRE_ANNOTATION_HUMAINE.md` (dépôt). Cette version met le dispositif du 19/12 (`/home/user/donnees/campagnes_1912/cah_p1_c5/`, **conservé intact**, c'est la « v1 »)
> en conformité avec les décisions de la propriétaire du 20/12 (CAH.Q1 à Q14). Les choix de mise en œuvre et les écarts sont au `JOURNAL.md` (entrées 3, 4 et 7) ; **ils ne sont pas des décisions de la propriétaire** ; l'entrée 7 (choix techniques de l'orchestrateur du 20/12) est à faire valider par elle.

## Ce qui change par rapport à la v1

- **Mise à jour du 20/12 (entrée 7 du `JOURNAL.md`)** : minimum de 6 accords par cellule d'accord (c5 : 12 accords `juste` au lieu de 6 ; le cœur passe de 40 à 48) ; critère Q10 lu en bilatéral (l'unilatéral est rapporté à côté) ; colonne `specificite` dans les feuilles de c5 ;
  graine confirmée ; H4 gardé ; **programme d'analyse complet** (`scripts/10_analyse.py`), testé sur des feuilles synthétiques seulement.
- **Population c5 : la campagne du 19/12** (334 couples annotés dont 1 réemploi du 14/12 qui garde sa référence ; tous les textes sont disponibles), et non plus la baseline du 14/12 (200 couples, 70 textes anglais perdus). P1 est inchangé (915).
- **Plan de tirage à probabilités d'inclusion exactes** : stratifié simple, π = n_h/N_h, emboîtement 10 % ⊂ 15 % exact, plancher de 40 garanti. Le tirage à deux degrés de la v1 (π approchée, 8 à 12 % d'écart) est abandonné ; ce que cela coûte est dit au `JOURNAL.md` (entrée 2).
- **Dispositif** : H1 externe, H2 second lecteur ciblé, H3 troisième lecteur à l'aveugle (CAH.Q13), H4 dernier recours ; résultats de H1 seul publiés à part.
- **Protocole d'analyse fixé d'avance** (`PROTOCOLE_ANALYSE.md`) avec le critère CAH.Q10 et la variance en grappes (texte, lemme, synset, famille de notations).
- **Conditions de l'annotateur** (`CONDITIONS_ANNOTATEUR.md`) : profil, charge et durée, licences des textes, options de rémunération sans montant, aveugle incomplet.

## Contenu

| dossier ou fichier | rôle | à remettre à l'annotateur ? |
|---|---|---|
| `consignes/CONSIGNE_P1.md`, `CONSIGNE_C5.md` | cadre de remise (§ 5.0) + consigne gelée reproduite mot pour mot | **oui** |
| `feuilles/p1/`, `feuilles/c5/` | feuilles TSV vides, un fichier par lot (`coeur` = 10 %, `extension` = jusqu'à 15 %) ; c5 a une colonne `specificite` (écart à l'annexe A.5) | **oui**, lot par lot |
| `pilote/P1_pilote.tsv`, `C5_pilote.tsv` | pilote de 10 éléments par consigne, hors échantillon | **oui**, en premier |
| `cle/` | clés de tirage (π exacte, poids, cellule), clés du pilote, éléments en attente de texte | **jamais** |
| `population/` | populations gelées (`id, statut, étiquette finale, strates, grappe`), contenus, poids de la campagne c5, empreintes | non |
| `tirage/` | effectifs, couverture, équilibrage, dépendances, charge (`charge_v2.md`), pouvoir du critère Q10 (`pouvoir_q10.tsv`, `pouvoir_q10_plan.tsv`), journaux, contrôle | non |
| `scripts/` | `lancer.sh` (refait tout), `01` à `10` (`10_analyse.py` : analyse des feuilles remplies), modules `cah_*.py`, `test_cah_v2.py`, `test_cah_resultats.py` | non |
| `PROTOCOLE_ANALYSE.md`, `CONDITIONS_ANNOTATEUR.md`, `JOURNAL.md` | analyse fixée d'avance ; conditions (CAH.Q4) ; décisions et écarts (ajout seulement) | non |
| `SHA256SUMS` | somme de contrôle de chaque fichier | non |

**Refaire tout depuis les sources :** `sh scripts/lancer.sh [SRC_P1 [SRC_C5 [OUT]]]` (défauts : `…/sources_1412`, `…/c5_ablations`, ce dossier). Déterministe : deux exécutions donnent les mêmes octets. **Tests :**
`python3 -m pytest -q -p no:cacheprovider scripts/test_cah_v2.py scripts/test_cah_resultats.py` (50 tests : reproductibilité, π exactes contre une simulation, emboîtement, plancher, minimum de 6 accords par cellule, colonnes interdites, aveugle,
estimateur en grappes sur des cas calculés à la main, règle de référence finale, critère Q10 (bilatéral, unilatéral rapporté), intervalles contre le tableau du § 4.3, sélection de H2 et de H3, charge, et l'analyse complète sur des feuilles synthétiques). **Contrôle seul :** `python3 -I scripts/06_controle.py .` ; à la réception d'une feuille remplie :
`python3 -I scripts/06_controle.py . --rempli P1 gabarit.tsv rempli.tsv`. **Après le retour de H1 :** `python3 -I scripts/08_feuilles_h2.py . P1 DEST h1_lot*.tsv` ; **après celui de H2 :** `python3 -I scripts/09_feuilles_h3.py . P1 DEST --h1 h1_lot*.tsv --h2 h2_lot*.tsv` ;
**analyse :** `python3 -I scripts/10_analyse.py . P1 DEST --h1 h1_lot*.tsv [--h2 …] [--h3 …] [--h4 …]` (`PROTOCOLE_ANALYSE.md` § 9 ; arrêt sur toute irrégularité).

## Effectifs réels et poids (recalculés par `scripts/02_tirage.py` ; `tirage/*_effectifs.tsv`, `*_couverture.tsv`)

| campagne | N | accords | adjudiqués | n à 10 % (adjudiqués) | n à 15 % (adjudiqués) | poids d'un accord à 15 % | poids d'un adjudiqué à 15 % | cellules |
|---|---|---|---|---|---|---|---|---|
| P1 | 915 | 823 | 92 | 92 (23) | 138 (35) | 7,99 | 2,63 | 4 |
| c5 (19/12) | 334 | 319 | 15 | 48 (12) | 51 (13) | 8,39 | 1,15 | 8 |

c5 : le plancher de 40 lie à 10 % (⌈0,10 × 334⌉ = 34) et ne lie pas à 15 % (51) ; **le minimum de 6 accords par cellule d'accord** (6 cellules, 36 accords au minimum) porte le cœur de 40 à **48** (12 adjudiqués + 36 accords : le strict nécessaire) et laisse 51 à 15 %
(13 + 38). Cellules de c5 à 15 % (N_h → n_h ; π = n_h/N_h exacte) : accord, anglais, S1, `fausse + indécidable` 40 → 6 (3/20) ; accord, anglais, S1, `juste` 15 → 6 (2/5) ;
accord, anglais, S2, toutes étiquettes 38 → 6 (3/19) ; accord, français, S1, `fausse + indécidable` 77 → 6 (6/77) ; accord, français, S1, `juste` 25 → 6 (6/25) ; accord, français, S2, `fausse` 124 → 8 (2/31) ;
adjudiqués anglais S1 6 → 5 (5/6) ; adjudiqués français S1 + S2 9 → 8 (8/9). Cellules de P1 à 15 % (inchangées) : accord × `non + indécidable` 371 → 46 ; accord × `oui` 452 → 57 ; adjudiqué × `non` 71 → 27 ; adjudiqué × `oui` 21 → 8.
Les fusions de cellules (§ 2.3) suivent la règle de la v1 (`JOURNAL.md`, entrée 3) ; **aucun accord `indecidable` de c5 n'est échantillonné** (7 en population, fusionnés avec `fausse`).

**Remise.** P1 : cœur 92 éléments + 10 doublons de retest (lots de 50 et 51 lignes ; 1 élément tiré sans texte, réservé) ; extension 46 + 5 (26 et 25) ; pilote 10. c5 : cœur 48 + 5 (18, 18 et 17) ; extension 3 + 1 (2 et 2 : l'extension de c5 est réduite à 3 éléments) ; pilote 10.
Les lots sont inférieurs aux plafonds du § 6 (60 pour P1, 25 pour c5).

## Charge et durée (`tirage/charge_v2.md`, `CONDITIONS_ANNOTATEUR.md` § 3)

Estimation de plan, non mesurée (temps unitaires du § 7.1). À 15 % : **H1 9,7 h** (7,8–14,3), **H2 5,6 h** (5,1–7,0), **H3 4,5 h** (4,3–4,9), soit **19,8 h** pour les trois lecteurs (17,2–26,1), coûts fixes de 4 h par personne compris ;
à 10 % : 18,5 h. Contraintes de calendrier : dernier lot de chaque groupe au moins 7 jours après les précédents ; trois phases successives (H1, H2, H3).

## Ce qui reste vraiment ouvert

Réglé par l'orchestrateur le 20/12 (choix techniques, `JOURNAL.md` entrée 7 ; **à faire valider par la propriétaire**) : minimum de 6 par cellule d'accord (point 1), lecture bilatérale de Q10 (2), graine (3), colonne `specificite` (4), H4 gardé (5), programme d'analyse (6).

1. **Pouvoir du critère Q10 sur c5 (CAH.Q3, CAH.Q10).** Le minimum de 6 double les accords `juste` (12 sur 43) mais, à total égal, **ne relève pas** le pouvoir du critère agrégé : il le réduit un peu (poids plus inégaux ; simulation sur le plan réel,
   `tirage/pouvoir_q10_plan.tsv`). c5 à 15 % ne distingue toujours pas 5 % de 10 % d'erreur sur les accords (pouvoir de 0,10 à 10 %) ; il détecte des erreurs d'au moins 30 % environ. Aucun accord `indecidable` n'est échantillonné. Reste ouvert, **décision de la propriétaire** :
   accepter cette limite, ou couvrir c5 en entier (334 couples, environ 20 h pour un lecteur), ou renoncer à lire le critère Q10 sur c5 seul.
2. **Réannotation au déclenchement de Q10** : ses modalités ne sont pas fixées (`PROTOCOLE_ANALYSE.md` § 6). La lecture bilatérale est retenue ; l'unilatérale est rapportée à côté.
3. **Outil de recherche Iconclass** (§ 5.5) : non fourni, non prévu par la consigne gelée.
4. **P1 : 11 textes manquants** (lot_04 de la série A et lot_01 de la série B absents de la copie locale) ; 1 est tiré (`HP1-0003`, `cle/p1_attente_texte.tsv`) : P1 compte donc 137 lignes de feuille au lieu de 138 (plus 15 doublons) tant que son texte n'est pas retrouvé ;
   le retrouver plus tard ne change ni l'échantillon ni les identifiants.
5. **Variables d'équilibrage absentes des sources** (P1) : les 11 strates d'origine, la source (DBnary, WOLF) et la polysémie du pivot ; seules la catégorie (P1) et le type de texte et la division du code (c5) sont contrôlées.
6. **Conditions (CAH.Q4)** : nombre de personnes, montants et forme de la rémunération, régime de remise des textes de c5 (écrits par un agent : aucune licence tierce connue), notice d'attribution des ressources de P1, rôle de H4 : à décider ou à chiffrer par la propriétaire
   (`CONDITIONS_ANNOTATEUR.md` § 9). Aucun tiers n'a été contacté.
7. **Programme d'analyse** : construit et testé **sur des feuilles synthétiques seulement** ; il n'a jamais lu une feuille réelle et sa première utilisation réelle est à surveiller. Non construit : la seconde lecture de H3 après avis (F-22 (b)) ; la comparaison du motif (P1) et de la spécificité (c5)
   avec ceux des agents (la population et la clé ne portent que l'étiquette finale : il faudrait les y ajouter avant toute remise) ; la publication groupée n'est volontairement pas faite.
8. **Format TSV** : à ouvrir sans traitement des guillemets (certaines gloses en contiennent) ; sinon un tableur configuré en texte pour toutes les colonnes (CAH.Q5).
9. **Calendrier du test-retest** : livrer le dernier lot de chaque groupe au moins 7 jours après les lots précédents (§ 3.2) ; l'orchestrateur tient le calendrier. **Extension de c5** : réduite à 3 éléments par le minimum de 6 (deux lots de 2 lignes, retest compris) ; son découpage en deux groupes est à revoir par l'orchestrateur : non modifié ici.

## Garanties et limites

- Aucune feuille ne porte de colonne interdite (§ 6) ; les colonnes sont exactement celles de la liste blanche (écarts à l'annexe A au `JOURNAL.md`, entrées 4 et 7) ; la clé est dans `cle/`, séparée ; `tirage/controle.md` donne les contrôles du § 2.6 (0 échec).
- L'humain voit la catégorie du lemme (P1) et la langue du texte (c5), qui font partie de la question ; il ne voit ni statut, ni étiquette, ni motif, ni justification d'agent, ni strate, ni source, ni poids. **Les situations où l'aveugle est incomplet** sont listées dans `CONDITIONS_ANNOTATEUR.md` § 8.
- Ce dossier ne mesure ni le rappel, ni la qualité de K, ni la fidélité de la compilation (§ 0). La population est celle des campagnes (P1 ; c5 du 19/12), pas celle du moteur.
- Les sources sont des copies locales (`sources_1412`, `c5_ablations`), lues en lecture seule ; aucune annotation ni adjudication source n'a été modifiée. Aucune référence scellée, aucun jeu indépendant n'a été ouvert.
- La c5 du 14/12 (200 couples) n'est pas reprise ici : son dossier v1 est conservé, ses données perdues sont documentées (`JOURNAL.md`, entrée 6).
