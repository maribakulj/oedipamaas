# Chantier R : connaissances culturelles implicites et résolution référentielle des sujets iconographiques

Ouvert le 17/12 sur instruction de la propriétaire. Étude seulement : le noyau 0.4 n'est pas modifié. Aucune implémentation
substantielle avant l'étude contradictoire, les mesures, la typologie et les propositions d'architecture.

## Problème

« Le Sacrifice d'Isaac par Abraham » désigne conventionnellement un épisode (Gn 22) dont l'événement nommé n'est pas
accompli. L'interprétation suppose une connaissance narrative absente de la chaîne linguistique.

## Six distinctions (consigne de la propriétaire)

1. Satisfaction compositionnelle d'une description.
2. Résolution d'une désignation d'individu.
3. Résolution d'une désignation de sujet ou de récit.
4. Connaissances internes au récit de référence.
5. Assertions sur la situation effectivement figurée.
6. Assertions documentaires sur le sujet déclaré de l'œuvre.

## Garanties (non négociables)

- Jamais de transfert automatique d'une connaissance du récit vers le graphe des faits figurés.
- Provenance préservée ; monde ouvert ; qualification des connaissances ; déduction et abduction séparées.
- D15 et I2 restent en vigueur (un titre n'est pas une preuve de figuration).
- Aucune garantie existante n'est assouplie pour le rappel. Les mesures défavorables sont gardées.

## Phases

| Phase | Travail | Rôle | Dépend de |
|---|---|---|---|
| R1-A | Audit formel : F3, D15, SPECIFICATION_K, ONTOLOGIE_EVENTUALITES, LANGAGE_REFERENCE, modules du chemin du noyau | formal-architect | — |
| R1-B | Ressources (Getty IA, Wikidata, Iconclass, textes sources) et formalismes narratifs : contenu, licences, hors ligne | researcher | — |
| R1-C | Constitution des cas du banc FR/EN, sans étiquettes de référence | researcher (distinct de R1-B) | — |
| R2 | Guide d'annotation par niveaux (1 à 6), puis double annotation indépendante, puis adjudication | orchestrateur ; 2 semantic-annotator ; semantic-auditor | R1-A, R1-C |
| R3 | Partition (graine fixée avant l'annotation), mesures du moteur actuel sur la partie de développement | python-engineer ou prolog-engineer | R2 |
| R4 | Typologie des échecs ; plusieurs propositions d'architecture ; étude contradictoire | formal-architect ; semantic-auditor | R1, R3 |
| R5 | Synthèse et décisions formulées pour la propriétaire | orchestrateur | R4 |

## Indépendance du banc

Les cas sont écrits sans voir les sorties du moteur ni les propositions d'architecture. Les auteurs des cas ne proposent pas
d'architecture. Les annotateurs travaillent chacun dans son dossier. La partition développement/scellée se fait par groupe
(un sujet narratif et ses variantes FR/EN forment un groupe), par h(graine, groupe) mod 100 < 50 → développement ; la graine
est tirée et inscrite avant l'annotation. La partie scellée n'est ni lue ni jugée par les concepteurs.

## Fichiers

- Dossier d'étude : /home/user/donnees/etudes/chantier_recits/
- Brouillons des agents : /home/user/scratch/<rôle>_recits_<tâche>/

## Journal

- 17/12. R1-B rendu (R1B_ressources/ETUDE.md). Licences à formuler pour la propriétaire (§ 8 : Iconclass CC0/ODbL,
  Getty CC0 annoncée vs ODC-By, KJV, Perseus BY-SA, Fordham NC, diaporama Getty non distribuable, gardé en brouillon).
- 17/12. R1-A rendu (R1A_audit/AUDIT.md). Escalades vérifiées dans le code par l'orchestrateur :
  E1 `genre: "titre"` sur le chemin du noyau fait du texte une prémisse `affirme`/`represente` (D15/I2 contournés au niveau
  de la modalité) ; E2 la portée par défaut est `represente` (interpretation.pl:448), l'ancrage n'agit que sous
  OEDIPAMAAS_REFONTE=1 « en attendant la décision » (aucune décision au registre) ; ASSERTIONS.md:31 annonce `non_ancre`.
  E3 aucun test de D15/I2 sur le chemin du noyau. Décisions formulées pour la propriétaire ; aucune modification du noyau.
- 17/12. R1-C rendu : banc/cas.jsonl (60 groupes, 63 cas, 126 lignes, 1 044 assertions, sans étiquettes). Graine tirée et
  partition faite AVANT l'annotation (banc/GRAINE_PARTITION.txt, banc/partition.tsv : 28 groupes développement, 32 scellés ;
  F6 n'a que 3 cas en développement contre 8 scellés : déséquilibre du tirage, gardé tel quel, pas de nouveau tirage).
  Empreintes : banc/EMPREINTES_GEL.txt. Guide d'annotation écrit par l'orchestrateur avant toute sortie du moteur
  (banc/GUIDE_ANNOTATION.md, b68d78b4). Vue sans notes de l'auteur pour les annotateurs. Deux annotateurs indépendants lancés.
- 18/12. Double annotation rendue (A et B, même modèle). Accord : niveau kappa 0,988 ; valeur kappa 0,960 ; piège kappa 0,828 ;
  34 désaccords de niveau ou de valeur (R2_accord/). Précisions P1–P6 ajoutées au guide APRÈS annotation et AVANT adjudication,
  sans sortie du moteur (guide 6031670b). Limites notées : deux annotateurs du même modèle (biais commun possible) ; aucune
  `designation_individu` n'est `vrai` dans le banc. Adjudication confiée au semantic-auditor. Base de mesure R3 en
  construction depuis main 16e54e6 (/home/user/donnees/base_mesure_r3), sans toucher à la base existante.
- 18/12. Adjudication rendue (R2_reference/). Escalade P2 : la première rédaction de P2 contredisait le § 3 et l'exemple de P4.
  Décision de l'orchestrateur (aucune sortie du moteur vue) : option (b), P2 borné aux valeurs qui dépendent de
  l'identification ; un nom inerte laisse `faux`. Guide réécrit en ce sens. Défauts du banc relevés (assertion pivot ambiguë
  sacrifice-isaac.a4, extrait de Platon pris dans l'introduction de Jowett, description d'oedipe-jocaste contradictoire,
  aucune désignation de récit positive, aucun compositionnel vrai, aucune identification par inscription, F4 sans
  `selon_variante`, FR/EN annotés d'une seule décision). Correction du banc (v1.1) AVANT toute mesure du moteur.
- 18/12. Base de mesure construite (base_mesure_r3, contrôle « chaîne à jour », registre C14 1.0.1). Protocole R3 écrit avant
  toute exécution sur le banc (R3_PROTOCOLE.md). Banc v1.1 (cas_v1_1.jsonl : 71 cas, 68 groupes, F7 identification par
  l'image ; DELTA_V1_1.jsonl) ; partition étendue avec la même graine (partition_v1_1.tsv : F7 2 en développement, 6 scellés).
  Delta (402 assertions) en annotation par A et B, FR et EN en passes séparées ; étalon Iconclass des 32 cas de développement
  par deux annotateurs nouveaux (C, D). Outil de mesure R3 en écriture (essai sur les sondes de l'audit seulement).
- 18/12. Outil de mesure R3 rendu (37 tests ; essai sur les 15 sondes, identique à l'audit). Décisions de l'orchestrateur :
  (1) le lecteur de graphe hors dépôt `lire_graphe.pl` (lecture seule, refait calcul_noyau_ jusqu'à valider/2) est accepté,
  sa fidélité étant contrôlée par l'égalité de l'empreinte du graphe avec celle des preuves (38/38) ; (2) M1 (REFONTE=1)
  actif mais sans effet sur les portées de C3–C5 (mondes.pl range un texte sans verbe dans le monde figuré) : ce n'est pas une
  panne de l'outil, c'est un constat à mesurer et à verser à la typologie ; (3) lectures de T2 (conditionnel_par_derivation à
  part) et de T3 (mesure principale et stricte) acceptées. Étalon D rendu ; A delta rendu ; B delta et étalon C en cours.

### 18/12 : annotations v1.1 et étalon rendus, accords, adjudications lancées
- Delta v1.1 : A et B ont rendu les 402 couples ; clés identiques à A_ANNOTER_V1_1.tsv. Accord (R2_accord/accord_v1_1.py, ACCORD_V1_1.txt) : niveau 0,983 (κ 0,978), valeur 0,968 (κ 0,932), piège 0,836 (κ 0,450). 20 désaccords niveau ou valeur (desaccords_v1_1.jsonl, sha b6d5fca1…). L'accord sur le piège est faible : la typologie ne pourra s'appuyer que sur des pièges adjugés.
- Étalon Iconclass : C et D rendus (32 cas). Accord faible en figure : Jaccard 0,23 (toutes entrées comme notations de base) ; en tolérance hiérarchique, 29/83 (C) et 29/55 (D) seulement. Sujet 0,57 (base), interdits 0,49 ; 5 notations figure chez l'un, interdites chez l'autre (ecarts_etalon.jsonl, sha e44dbac5…). Constat retenu : un étalon de figure en notations Iconclass est peu reproductible sans règle de profondeur et d'ancêtres explicite. La mesure R3 de précision/rappel sur la figure ne sera publiée qu'avec l'accord de chaque annotateur à l'étalon adjugé, et la règle de comparaison sera gelée avant la mesure.
- Adjudications lancées en parallèle (semantic-auditor), sans sortie du moteur : delta → reference_v1_1 (scratch semantic-auditor_recits_v1_1) ; étalon → etalon_adjuge + REGLE_ETALON (scratch semantic-auditor_recits_etalon).

### 18/12 : référence v1.1 adjugée (semantic-auditor)
- 1412 lignes (1010 v1.0 reprises, 402 delta : 380 accords, 20 désaccords adjugés, 2 accords modifiés), 142 fiches ; contrôle 0 erreur, 9 mutations détectées. Écarts FR/EN : 0 (6 signalés, tous jugés non légitimes). Développement 644 lignes, scellé 768 (comptes seulement).
- Règle des pièges proposée P7 (non portée au guide) : identification_par_titre si le titre/sujet nomme l'individu ; transfert_recit_vers_figure si le nom vient du seul récit ; autre pour mention, métatexte, transferts vers récit/document ; lecture_litterale pour « à la lettre, X » faux en substance.
- Décision de l'orchestrateur : navire-etat a8, l'auditeur avait changé un accord A=B (indetermine → faux) sur le fondement du § 3. La consigne n'autorise la modification d'un accord que pour contradiction avec le § 8 : retour à l'accord, dépendance D2, motif « faux » conservé en remarque. Renvoyé à l'auditeur pour reconstruction et contrôle.
- Dépendances nommées, lectures retenues conformes au guide, à présenter à la propriétaire au bilan : D6 (banderole issue de la bouche = parole ; 4 lignes scellées), D7 (sens des mots d'une inscription : compositionnel ; 16), D8 (un nom écrit fonde « vrai » même contre le titre ou un attribut ; 16 ; alternative indetermine), D9 (le récit ne fixe pas le référent d'un nom écrit ambigu ; 4), D10 (« X suffit à établir P » évalué sur P ; 10 + 82 lignes v1.0 non marquées). D1 close (option (b) du guide).
- Vigilance : A, B et l'auditeur sont de même famille de modèle ; D6–D10 et P7 relèvent de la relecture d'autre origine déjà recommandée. decisions_v1_1.py contient des motifs sur des cas scellés : statut de référence, non publiable.

### 18/12 : étalon adjugé, vérification à l'aveugle, gel du protocole, lancement des mesures
- Référence v1.1 archivée : R2_reference/v1_1/ (reference_v1_1.jsonl e52f7429…, 1412 lignes ; fiches e7677e67…, 142 ; contrôle 0 erreur). La fiche scellée corrigée par l'auditeur au titre du § 5 revient aussi à l'accord (dépendance D11), même règle que navire-etat a8.
- Étalon adjugé (scratch semantic-auditor_recits_etalon, etalon_adjuge.jsonl 2e18a7de…) : 176 bases de figure (62 thèmes, 114 motifs) + 304 ancêtres calculés, 45 sujets, 203 interdits avec portée, 37 entrées basses. Diagnostic : 61 % des écarts C/D viennent de la politique d'ancêtres ; objets/animaux codés par C seul ; formes de mort affirmées par C sans mort dite. Accord avec l'étalon adjugé : précision stricte C 0,898 / D 0,989 ; rappel thèmes 0,462 / 0,558.
- Dépendances de l'étalon (lecture conforme au guide appliquée) : D-TYP (scène typique n'établit pas l'épisode : non), D-TYPE (type par attribut : oui, basse), D-INSCR (inscription qui nomme sans désigner : basse), D-EE (forme de mort sans EE implique la mort : oui).
- D-ORIG (84 bases + 42 interdits posés par l'auditeur seul) : choix de l'orchestrateur, option (b) : vérification à l'aveugle par un annotateur neuf (R3_etalon_verif/ : 156 items dont 30 témoins C+D, graine 20261218 ; items 7fba13f0…, clés 7915d219… non communiquées ; règle aveugle sans exemples de cas 5d167f0f… ; textes des 32 cas de développement seulement f6c7c2f6…). Règle de sortie fixée d'avance dans R3_PROTOCOLE § 3 bis.
- Incident déclaré par l'auditeur de l'étalon : un affichage de vue_annotateurs_v1_1.jsonl a montré le début de [groupe scellé] (groupe scellé) ; non utilisé. Compté comme exposition (lecture par un adjudicateur, pas par un concepteur du moteur) ; signalé avec toute mesure sur ce groupe scellé.
- Iconclass local : libellé FR de 95B(JOCASTA) faux (« Leucothoé ») ; 6 notations de l'étalon à libellé FR non traduit ; 45k32 dans txt mais absent de notations.txt. À reporter au registre des défauts de ressource.
- R3_PROTOCOLE.md amendé (§ 3 bis, sha 2a4a3f77…) avant toute exécution sur le banc : option (A) de comparaison gelée, (B) et (C) en complément.
- Entrée des mesures : R3_mesures/entree_developpement.jsonl (64 lignes dev, 85a693af… ; les 78 lignes scellées non copiées), lancement avec --refuser-scelle-present, code 16e54e6, base base_mesure_r3. Passage « complet » (budget 300000, délai 30000 ms, défauts) ; un passage « contraint » suivra (délai 5000 ms, budget 50000), conformément à la consigne du 16/12 sur les effets sous délai et budget.
- Vérification à l'aveugle rendue : accord 122/126 sur les entrées « auditeur » (0,968), 30/30 sur les témoins C+D. Règle § 3 bis appliquée par script (R3_etalon_verif/appliquer_verification.py) : 4 entrées abaissées en certitude basse (3 figure, 1 interdit ; abaissees.jsonl 33c0d345…). **Étalon gelé : R3_etalon/etalon_gele.jsonl, sha 1ca215a5…**, avant toute lecture des sorties du moteur.

### 18/12 : premières mesures mécaniques (passage complet, M0/M1, 64 lignes dev)
- Exécution : 640 documents exécutés, 0 refus, 0 anomalie ; empreinte du graphe vérifiée 480/480 (160 sans preuve) ; R3_mesures/complet, mesures_complet/T.md.
- T2 : C1 donne 12 644 codes pour 64 documents (≈ 200 par document), dont 12 424 conditionnels ; C3 (titre seul, genre titre) 1 017 codes conditionnels sur 51/64 documents (E1 confirmé à l'échelle) ; C4 (sujet déclaré, genre notice) 2 033 codes sur 62/64 ; C5 (champ titre seul) 0 code.
- T3 : C2 = C1 à 2 paires près (F7, statut incomplet) : le champ titre n'apporte aucun code et ne retire rien.
- T4 : M1 retire environ 9 % des assertions et 1 060 codes en C1 ; aucune assertion non_ancre en M1 ; en C3, M1 ajoute 180 codes conditionnels.
- Comparaison à l'étalon gelé : déléguée (python-engineer), avec échantillon de hors-étalon jugé à l'aveugle (règle d'échantillonnage fixée dans la délégation avant lecture des classes).
- Règle d'échantillonnage des hors-étalon, fixée dans la délégation avant toute lecture des classes : passage complet, M0, C1, statut ≥ conditionnel, classe hors_etalon, dédoublonné (cas, notation), tirage simple de 150 (graine 20261219), + 40 témoins de l'étalon gelé (20 figure, 20 interdits), mélangés ; jugement à l'aveugle par un annotateur neuf (figure / interdit / neutre), précision des hors-étalon estimée avec intervalle de Wilson.

### 18/12 : comparaison à l'étalon gelé (python-engineer, 31 tests), copiée dans R3_mesures/comparaison/
- C1 M0 complet, statut ≥ conditionnel, micro, IC bootstrap par groupe : 12 433 codes dont 12 113 hors étalon. Précision stricte 0,020 [0,016 ; 0,024] ; sur jugés 0,787 [0,724 ; 0,852] (244 justes, 45 surspécifications, 21 interdits sur 310) ; rappel 0,494 [0,426 ; 0,559] ; rappel thèmes 0,183 [0,104 ; 0,269] (19/104). Option B exacte : P 0,012, R 0,468 ; option C : hP 0,020, hR 0,612.
- Transferts (M0) : C1 21 (19 identification_par_titre, 2 accomplissement_presume) sur 11/64 lignes ; C3 82 sur 28 lignes ; C4 121 sur 32 lignes. Tous conditionnels. C5 : 0 code.
- C2 − C1 : nul. M1 − M0 en C1 : précision +0,001, rappel −0,003 [−0,028 ; +0,030] (indistinct). Contraint : 4 documents interrompus en M0/C1 (délai, phase de vérification), leurs codes passent à incomplet (−604 codes du filtre ≥ conditionnel, dont 21 justes), rappel −0,032 [−0,093 ; 0,000] ; aucun code ne disparaît ; C3/C4 identiques.
- Dépendances de l'étalon : aucun code du moteur n'en dépend. 9 doutes d'étalon (codes de statut fort hors étalon) : envoyés à l'adjudicateur sans la sortie ; l'étalon n'est pas modifié.
- Lancés : jugement à l'aveugle de l'échantillon hors-étalon (190 items, R3_hors_etalon/, items 27e47d73…, clés 68782b02… non communiquées) ; typologie sur la trace (formal-architect).
- 9 doutes d'étalon jugés sans la sortie par l'adjudicateur (R3_mesures/doutes_etalon/) : 4 vrais hors périmètre E8 (41D2666 ×2 cas… parure), 4 omissions basses (44B1911, 46A121, D-TYPE), 1 omission haute (41D2665), 2 faux non-interdits (41D2643 contresens lexical ; 41A773, l'étalon aurait dû porter 41A772). Décision de l'orchestrateur : l'étalon gelé n'est pas modifié ni relu avant la fin de R3 ; ces jugements sont publiés en liste à part avec la variante de mesure qui les intègre. L'exhaustivité incomplète d'E8 est déjà couverte par le jugement à l'aveugle de l'échantillon hors-étalon, qui estime la précision des codes non étalonnés. Une relecture E8 systématique, sans sorties, est notée comme travail d'un étalon v2, pour une mesure future et non pour celle-ci.

### 18/12 : désaveuglement de l'échantillon hors-étalon (R3_hors_etalon/DESAVEUGLEMENT.txt, 93b056e9…)
- Calibration : 40/40 témoins de l'étalon retrouvés (20 figure, 20 interdits).
- 150 codes hors étalon (C1, M0, complet, tous conditionnels) : faux 130 (0,867 [0,803 ; 0,912]), figure 9 (0,060 [0,032 ; 0,110]), neutre 11 (0,073), interdit 0 (≤ 0,025). Extrapolé au pool de 10 111 couples : ≈ 8 800 faux [8 100 ; 9 200], ≈ 600 justes [320 ; 1 100].
- Lecture : la surgénération est faite à près de 87 % de codes faux (homonymie, sens sans rapport), non de vérités non étalonnées. Précision effective des codes ≥ conditionnel en C1 de l'ordre de 0,07 (244 justes étalonnés + ≈ 600 justes hors étalon, sur 12 433). Ces codes sont tous conditionnels : la garantie (rien d'affirmé sans hypothèse) tient ; l'utilité de la sortie conditionnelle, non. Constat convergent avec l'étude #57 (sens absurdes des hypothèses K).
- Aucun interdit dans l'échantillon hors étalon : les transferts observés sont ceux que l'étalon prévoyait.

### 18/12 : typologie sur la trace (formal-architect), archivée dans R3_typologie/ (TYPOLOGIE.md a9ded1be…)
- Transferts C1 (22) : aucun ne vient du titre ni d'un récit ; 21 d'une requête affaiblie à la compilation (libellés tronqués, disjonctions satisfaites par un membre), 1 d'un sens polysémique de K. C3 (82) / C4 (121) : cause principale la portée (E1/E2) ; récit réduit à un nom 49/73, identification par le titre 23/32, requête affaiblie 5/7, épisode réduit à un mot 4/4. Aucun transfert ne vient d'un K narratif (K n'en contient pas).
- Omissions (157) : compilation 118, K 17, lecture 12, inférence de scène 8 (N), interruption par délai 2 (N) ; connaissance narrative 0 et garantie 0 (par construction de l'étalon, R1/E5 : l'étalon de figure ne mesure pas le gain narratif ; celui-ci se mesure sur la référence d'assertions).
- Surgénération (12 113, médiane 189/ligne) : disjonction satisfaite par un membre 6 069, chemin d'hyperonymie sous lecture_sens 5 196, libellé tronqué 354, appui direct 251, WOLF non attesté 235.
- D1–D6 sur les 644 assertions de référence (développement) : la figure lue dans une description est bien exprimée ; la désignation est confondue avec la figuration (D2 contraire 40/76, D5 7/50) ; le récit comme monde distinct n'est pas exprimable (294/304 sans expression), ni le documentaire, ni les méta-assertions négatives.
- Escalades : (1) C4, mort-harold-F7.fr, 41D2651 « embroidery » au statut candidat, preuve sans hypothèse, tirée du seul sujet déclaré lu affirme/represente (E2) ; pas de violation du noyau, mais une conclusion inconditionnelle sans figuration ; (2) M1 (mondes.pl v2) ne produit jamais non_ancre, contrairement à interpretation.pl:891-896 et ASSERTIONS.md:31 ; (3) artefact de mesure : codes incomplet sans preuve comptés par le filtre (ii) au passage contraint. Le filtre (i), mesure principale, n'est pas touché ; rien n'est changé au protocole, les deux sont publiés.
- Lancés : vérification à l'aveugle de 30 écarts + contrôle des trois escalades (semantic-auditor) ; propositions d'architecture R4a (formal-architect, instance neuve). L'étude contradictoire R4b sera confiée à un autre agent sur les propositions.

### 18/12 : vérification de la typologie (semantic-auditor), R3_typologie/verification/
- Accord classe 21/30 (23 au niveau famille), composant 14/30 (26/30 sous la règle « première faute ») ; sur les 16 items vraiment aveugles : 9/16 et 2/16. Le composant « portée » des 3 050 codes C3/C4 est posé par règle du classeur, pas établi sur la trace (contre-exemple 73D68 : C1, 60/64 lignes, appui sur le seul membre type(event) d'une disjonction). Avis : typologie fiable sur les mécanismes, pas encore sur le composant à corriger d'abord.
- Escalades confirmées : (a) 41D2651 candidat sans hypothèse en C4 (portée par défaut represente + égalité de mot hors WOLF ; les 2 032 autres codes C4 ne sont conditionnels que par leurs hypothèses de sens, jamais parce que le texte ne décrit pas l'image) ; (b) M1 ne produit jamais non_ancre ; ASSERTIONS.md contredit aussi le code sur la valeur par défaut ; (c) incomplet sans preuve : plus étendu (le filtre (ii) gonfle le rappel du contraint, 0,5097 > 0,5065).
- Escalade nouvelle (d) : 61 codes « individu + attribut » compilés en nom seul au statut compilee sans raison déclarée (« David penitent », « St. Barnabas preaching », requetes_index.pl:17895), contraire à definitions.pl:57-60 (« jamais trop faible ») et à la règle « pas de repli silencieux ». Relève du chantier A ; la correction conservatrice (statut partielle avec raison) est couverte par l'autorisation du 14/12 ; à traiter dans un lot du chantier A, hors chantier R (le chantier R ne modifie pas le noyau).
- Décisions de méthode de l'orchestrateur : (1) composant : publier deux comptes, la convention déclarée « première faute de la chaîne » et l'ensemble des fautes suffisantes (composants dont la seule correction supprimerait l'écart), établis sur la trace ou par sonde, sans règle de classeur ; renvoyé à l'architecte pour révision. (2) filtre (ii) : publié tel quel et en variante excluant les codes sans terme de preuve ; la mesure principale (i) n'est pas concernée ; le protocole n'est pas modifié.

### 18/12 : propositions d'architecture R4a (formal-architect), R4_architectures/ (PROPOSITIONS.md bb257e48…)
- Quatre architectures : D minimale (modalité/portée fixées par champ, règle R-PROJ sur le modèle de R-ANT, récit non compilé en nom) ; A mondes séparés (désignation de récit en fait documentaire par table figée, monde « lettre », canal des sujets) ; B abduction nommée ; C base narrative externe par variante et source, hors K et noyau.
- Garantie de non-transfert formulée en non-interférence (canal de figure fonction de la description et de K seuls), appuyée sur le théorème de découpage « cité de mémoire », sous conditions S1–S3 ; contrôle statique sur un graphe abstrait (0 violation, 6 mutants détectés), contre-modèles exécutables.
- Points : aucun gain de rappel en figure attendu de A/B/C (toute variation du canal de figure serait un transfert) ; « non accompli » démontrable seulement par appui négatif, sinon « non établi » ; B en mode libre referait F3 (précision 0,008–0,031) ; une base N rédigée par des agents reste non attestée (F-1, F-21).
- Huit expériences X0–X8 (développement, critères fixés d'avance), douze décisions formulées Q-R1–Q-R12, ordre recommandé : D (après Q-R1/Q-R2), chantiers A, B/C, #67 en parallèle, puis A, puis C limité à Iconclass, B en dernier.
- Lancés : étude contradictoire R4b (semantic-auditor, contradicteur) ; vérification des références, en priorité l'énoncé exact du théorème de découpage et son applicabilité à Prolog/SLDNF (researcher).
- Tâche #91 ouverte pour le défaut (d) des 61 codes (chantier A).
- Références vérifiées (researcher, R4_architectures/REFERENCES_VERIFIEES.md) : théorème de découpage exact (Lifschitz & Turner, ICLP 1994, p. 23-37 ; énoncé relu dans deux reprises, l'article lui-même non lu), mais il porte sur les ensembles réponses, pas sur SLDNF ; le corollaire « modèle restreint = modèle de la partie basse » tient de la stratification, pas du théorème. Le code lu n'est pas un programme pur (assert/retract, variables globales, limites de temps, tabulation). Recommandation : séparer le théorème (spécification) d'un lemme de pertinence SLDNF (code), à démontrer ; ajouter S4–S6 (pas d'état global, graphe d'appel extrait du code, pas de règle non sûre) ; X0 reste le critère qui fait foi. Corrections : FrameNet 1.7 « Attribution-Only » (non « 3.0 Unported ») ; Kowalski-Sergot 1986 déductif, non abductif ; contrainte Perseus (offrir les modifications) à ajouter à L5 ; URL Fordham redirigée.

### 18/12 : typologie révisée (formal-architect), R3_typologie/ (v1 conservée : typologie_v1.jsonl, et tableaux avant/après dans TYPOLOGIE.md)
- Deux comptes par écart : (a) première faute (convention) ; (b) fautes suffisantes, par sonde contrefactuelle. Portée suffisante dans 3 249/3 249 codes C3/C4 (réécriture en non_ancre) ; compilation suffisante aussi pour 43/82 transferts C3 et 69/121 C4, et pour 73D68 sur 59 lignes C1 ; K présumée (indice de sens non dominant, 14/15 sur échantillon).
- Omissions révisées : compilation 77, inférence de scène 39, lecture 26, K 13, délai 2 ; (b) établi 37, présumé 113, indéterminé 7.
- Filtre (ii′) sans codes sans preuve : le passage contraint n'est plus meilleur que le complet (R 0,4839 contre 0,5065).
- Accord avec l'auditeur après révision (non indépendant) : classe 27/30, (b) 27/30 ; 14/16 sur les items aveugles.
- Défaut (d) étendu : 61 requêtes « individu » anglaises et 57 françaises de forme X(NOM)n compilées en nom/2 sans raison (tâche #91).
- R3_etalon/__pycache__/ : cache Python créé par l'import de comparaison.py/ic.py ; sans effet sur l'étalon (etalon_gele.jsonl inchangé, sha vérifiée ci-dessous).

### 18/12 : étude contradictoire R4b (semantic-auditor), R4_contradiction/
- 32 objections, 6 bloquantes. O1 : le titre modifie déjà le canal de figure (titre et description lus comme un seul texte : fils-prodigue-taverne-F6.en, relation « Prodigal Son in tavern » affirmée/figurée ; mort-harold-F7.fr ; 4 → 7 documents interrompus au contraint). O2 : NI n'implique pas le non-transfert : un récit rapporté dans la description entre dans le graphe figuré (sondes S09, S12) ; aucune architecture ne le traite. O5 : D ne ferme pas le chemin de 41D2651 (texte + notice). O18 : C-ic prend une convention d'image pour un fait du récit (71C13131 « Dieu retient la main » contre Gn 22,11-12 « l'ange appelle des cieux »). O24/O25 : X0 ne fait pas varier le titre, X1 exclut la configuration notice.
- Autres : théorème de découpage limité à la partie pure ; S3 non établissable dans un même processus ; conditions manquantes S0 (titre et sujet lus à part) et S4 (K, index, compilateur figés par empreinte) ; R-PROJ « un statut ne monte jamais » faux ; table de désignation : 7/9 formes courantes non résolues, titre métaphorique désigné sans hypothèse ; seuil X3 dominé par la taille d'échantillon.
- Questions manquantes pour la propriétaire : Q-R0 (NI va plus loin que D15, le critère T3 et FONDEMENTS § 5 ; touche D24) ; récit rapporté dans une description ou une notice ; nature des faits tirés d'Iconclass ; statut le plus fort d'une désignation de titre ; Q-R2 (e) refuser les genres non descriptifs sur le chemin du noyau.
- Verdicts : D recevable sous conditions ; A recevable réduite d'abord à A⁻ ; B1 expérience sous conditions, B2 à rejeter, B+ à décider ; C-ic à rejeter en l'état, C-txt sous conditions. Ordre contre-proposé : D0 (lecture séparée titre/sujet, chemin notice fermé), correction de l'instrument (budget déterministe), R-PROJ et compilation des récits, A⁻ (canal des sujets en processus séparé), C après décision sur les faits Iconclass et l'aspect, B1 en dernier.
- Correction de ma lecture de T3 : « C2 = C1 à 2 paires près » masquait un effet du titre sur le graphe figuré (O1). Les deux paires et la relation ajoutée sont des transferts titre → figure en C2.
- Suite : réponse de l'auteur aux objections (acceptée/réfutée, PROPOSITIONS v2 sans effacer v1), puis synthèse R5.
- 18/12. R5 : SYNTHESE.md rédigée par l'orchestrateur (décisions Q-R0, Q-R1, Q-R2, Q-R13 bloquantes pour D0).
