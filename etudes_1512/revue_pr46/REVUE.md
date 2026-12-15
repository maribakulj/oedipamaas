# Revue ciblée de la PR #46 (docs : F-12, F-19, F-21), 15/12

Rôle : semantic-auditor (revue ciblée, lecture seule). Branche `origin/claude/project-thread-fg1g4c-docs` (commit 0057e76),
diff `origin/main...HEAD` : 6 fichiers de `docs/`, aucun fichier de code. Aucune référence scellée, aucun jeu indépendant,
aucun script interdit n'a été ouvert. Rien n'a été modifié dans le dépôt.

**Verdict : accepter avec corrections précises** (6 groupes ci-dessous ; une non-conformité exécutable, dans NOYAU § 4.3).

Fichiers produits (brouillon, hors dépôt) :
- `ce_incompletude_sortie.txt` (ce dossier) : sortie du contre-exemple de la proposition 2 bis, rejoué sur le code de la
  branche (identique à main pour le code).
- `/tmp/scratch_revue46/verif_stats.py` : recalcul des intervalles, allocations et charges de `CONTRE_ANNOTATION_HUMAINE.md`.
- `/tmp/scratch_revue46/sim_dispositif_A.py` : calcul exact du biais du dispositif A.

---

## 1. FONDEMENTS § 3.2 (F-12)

### 1.1 Fidélité à la décision et au code : conforme, avec trois précisions

- **Ancien texte conservé** : la ligne « classe » du tableau garde sa parenthèse, marquée « remplacée le 15/12 (F-12) ».
  Conforme à la règle « rien ne s'efface ».
- **Code** : `requetes_iconclass.pl`, `compiler_/7` (branche `classe`), compile toujours l'union `ou(...)` des segments
  (`definitions:segments_complets/3`), puis `garde(c1, fidelite:union_non_resolue/4, coordination_non_resolue(Termes))`
  la rend `partielle` si C1 ne la reconnaît pas. C11 (`groupe_lu_comme_union`) vaut pour individu et récit. Les
  séparateurs cités (« , », « ; », and, or, et, ou) sont ceux de C1 (c). Les exemples (Scylla and Charybdis, flint and
  steel, Christ and prayer, Mercury and his children, four or six wings, cup and saucer) sont ceux de l'en-tête de
  `fidelite.pl`. Le texte est fidèle.
- **Imprécision** : « Le code ne le fait plus depuis le 14/12 ». Le code compile encore l'union ; depuis le 14/12, C1 la
  rend non exploitable (`partielle`). Correction proposée : « Le code ne la rend plus exploitable depuis le 14/12 : il
  compile l'union, et C1 la déclare `partielle` quand la fonction n'est pas reconnue ».
- **FONDEMENTS_SEMANTIQUES** : pas de contradiction. Le § 3.2 de ce document (« l'énumération et la disjonction : une
  affaire de type de libellé, non de virgule ») va dans le même sens. Le § 2.8 (« pour une classe, l'union des
  alternatives ») porte sur Q_n, la condition nécessaire, qui ne réfute rien (INV-NEC).
- **Décision Q1-bis du 14/12** (`DECISION_Q1_EXHAUSTIVITE.md`, l. 75-82) : « pas de règle générale de conjonction ; chantier
  A d'abord ». Fidèlement repris.

### 1.2 La lecture « union = énumération ou alternative reconnue par C1 ; A3 = suffisante renforcée distincte »

**Défendable, mais à confirmer par la propriétaire, et à corriger sur deux points.**

- *Pourquoi elle est défendable.* Le bilan (F-6, *Conséquences*) dit que A3 (a) « regagne une bonne part de C1, **en
  requêtes renforcées** ». F-28.Q1 (a) régit les suffisantes renforcées (`renforcee(Regle)`, au plus `etablissable`). La
  rencontre implique chaque lecture admissible (Q ⊑ Φ pour toute Φ). Dès que la coprésence ou la paire est admissible, la
  rencontre est plus forte que l'union. La lire comme une union contredirait donc le bilan.
- *Pourquoi il faut une confirmation.* Le texte de la décision, « union seulement pour les énumérations reconnues, A3 »,
  et l'option du bilan, « l'union seulement pour les énumérations reconnues (A3) », peuvent se lire « reconnues par A3 ».
  C'est une interprétation d'une décision de la propriétaire. Le journal des délégations la dit « à confirmer ». Le
  registre, lui, la présente comme retenue, sans la marque « *(glose de l'orchestrateur)* », et déclare F-12
  « exécutée » (voir le § 4).
- **Correction A, à faire : le C1 normatif est C1 sans (d3).** Le texte dit « Ce critère est C1, avec ses révisions R3
  et R4 », sans réserve. Or F-6 (d3) (c) remplace l'indice (d3) par la rencontre. Le texte le dit plus bas (« Elle
  remplace l'indice (d3) … (d3) est encore dans le code »), mais la puce sur l'union légitime en l'état les 208 unions qui
  ne tiennent qu'à (d3) (bilan, F-6), dont le témoin 41B2, « hearth and stove ». C'est l'exemple même de la ligne
  « classe ». Il faut écrire : « C1 **sans l'indice (d3)**, que F-6 (d3) (c) remplace par la rencontre ; tant que la
  rencontre n'est pas implémentée, le code garde (d3) : écart déclaré, 208 unions dont 41B2 ». Il faudrait aussi le
  noter dans l'entrée F-6 du registre (non exécutée, (d3) encore actif).
- **Correction B, à faire : la condition de sûreté de la rencontre.** Les quatre conditions énumérées omettent celle du
  bilan, F-6 : « Elle n'est sûre que si l'exclusion du thème, de l'objet composé et de la possession est complète, ce que
  le banc doit mesurer en premier ». C'est elle qui garantit que les lectures admissibles sont bien dans le périmètre. À
  ajouter comme cinquième condition.
- **Précisions recommandées.**
  - « Ailleurs, la compilation est `partielle` » : préciser « sauf la rencontre (A3, ci-dessous), quand elle sera
    réalisée ». La puce range la coprésence et la paire en `partielle` sans réserve, alors que A3 les vise.
  - « C'est une requête renforcée, pas une union » : écrire « en général ». Si toutes les lectures admissibles sont des
    unions (énumération, alternative), la rencontre est l'union elle-même.
  - Pour la coprésence, la rencontre a en pratique la forme d'une conjonction. Le dire, pour qu'on ne la confonde pas
    avec une « règle générale de conjonction » : elle est restreinte et établie usage par usage.
  - La ligne « classe » dit aussi « sous l'une des têtes », ce qui est la même sémantique d'union. On peut la marquer
    comme la parenthèse.
  - FONDEMENTS § 3.3 (ligne « alternative » : « or », « and/or » sans condition) reste en contradiction avec C1. Le
    registre le relève, à traiter. Un renvoi marqué vers la révision du § 3.2 suffirait.

## 2. Minimisation locale : POLITIQUE_PREFERENCE § 6.1 ter et NOYAU § 4.3 (F-19)

### 2.1 L'énoncé formel du § 6.1 ter : conforme, avec deux imprécisions

Vérifié dans `satisfaction.pl` :
- `retenus_conjoints/8` = `maplist(candidats_d_atome)` puis
  `once((choix_conjoint(...), \+ inc6_violee(...)))` ;
- `choix_conjoint/7` = `member` dans l'ordre de Cs, élagage par `compatibles/5` (INC-1 à INC-5), puis INC-6 sur la
  feuille, avec retour arrière sous `once`.

Le premier succès est donc le minimum lexicographique de V (combinaisons atteignables qui passent INC-6) pour la suite des
ordres des Cᵢ. Les Cᵢ sont calculés avant le parcours, et la clé de `cle_candidat/4` ne dépend pas du préfixe. L'énoncé
« c*ₖ minimal tel qu'une combinaison de V prolonge le préfixe » est exact. Hs = Hc ∪ ⋃ H(c*ᵢ) l'est aussi
(`certifiable/5`).

- **Contre-exemple kA vérifié par exécution.** Les tests de `tests/plunit/test_preference_spec.pl` passent (3/3) :
  - `pf_t4_t5:historique_n_est_pas_equivariant_3_contre_2` ;
  - `pf_t4_t5:inverse_fait_passer_kA_de_3_a_2_et_kB_de_2_a_3` ;
  - `pf_choix:t6_la_combinaison_non_rendue_de_kA_est_acceptee`, où (s2, s2) a 2 hypothèses et est acceptée.

  Les valeurs (1, 2), somme 3, |Hs| = 3 contre (1, 1), somme 2, |Hs| = 2 sont exactes : H(s1, A₂) =
  {sens_suppose(e1, W, t2), connaissance(sous(s1, t2))}.
- **Imprécision 1.** « (L, clé de la politique, H, Appui) quand l'interface demande une clé pour Aᵢ, et (L, H, Appui)
  sinon ». Sur main, la clé est demandée pour **tout** atome dès que la politique n'est pas `historique`, y compris les
  atomes `nom`. G1 (F-26) n'est que sur la branche `claude/project-thread-fg1g4c`, non fusionnée. Écrire : « sous une
  politique autre que `historique`, pour tout atome (pour tout atome hors `nom` après G1) ».
- **Imprécision 2.** Le dernier départage est `Appui-Atome de la clé` (`(L-Hs)-(Ap-Ai2)`), pas l'appui seul. C'est sans
  effet hors des atomes `nom` à plusieurs clés.

### 2.2 NOYAU § 4.3 : **non conforme** sur une phrase

Le texte ajouté dit : « En calcul complet, le statut ne change pas d'une politique à l'autre (`POLITIQUE_PREFERENCE.md`,
propositions 1 à 3) ». Les propositions 2 et 3 ne valent que pour une politique qui garde L en clé primaire **et range les
candidats des atomes `nom` dans l'ordre historique**. La proposition 2 bis donne un contre-exemple, et le registre
(F-12, « contradictions relevées ») note déjà que « NOYAU § 4.3 omet la clé de politique et l'exception G1 ». Le
paragraphe ajouté reproduit cette omission.

**Contre-exemple exécuté** sur le code de la branche :
`swipl /tmp/wt-donnees/etudes_formelles/formel_classe_pref/scripts/ce_incompletude.pl /tmp/wt-docs`. Sortie :
`ce_incompletude_sortie.txt`.
- La requête est `et([type(v(x),t1), nom(v(x),['AAA','BBB']), nom(v(x),['CCC','DDD'])])`, sous `budget(inf)`, donc en
  calcul complet.
- `historique` → `etablie_sous_hypotheses`, hypothèse `designation_supposee(n4,'DDD',['DDD'])`.
- `prefere_n2` (politique enregistrée par `preference:politique/3`, acceptée par l'interface) → `etablie`.
- Toutes les preuves sont acceptées par le vérificateur.

**Correction** : « En calcul complet, le statut ne change pas sous une politique qui garde L en clé primaire et range les
candidats des atomes `nom` dans l'ordre historique, comme `rang_traduction_cumule` (propositions 1 à 3) ; une politique
qui range les noms peut le changer (proposition 2 bis) ; G1 (F-26) l'interdira structurellement ». Autre possibilité :
fusionner G1 d'abord et citer G1.

Le reste du paragraphe est exact : la minimisation est locale ; le total dépend des identifiants et de la politique ;
l'existence d'une certification n'en dépend pas (proposition 1).

### 2.3 Chiffres de M3 : fidèles

Le tableau (fr : 59 / 19 / 40 / 59 ; en : 12 / 7 / 5 / 13) reprend exactement le bilan, F-20, « Constat 1 confirmé ».
Le texte n'ajoute aucun chiffre. Les lacunes (nombre de solutions comparées, régime, sens) sont déclarées.
- « La lecture attendue est une hausse sous R par rapport à H » est une supposition. On peut la garder, marquée « non
  vérifiée ».
- **À corriger** : le renvoi à `…/mesure_preference_c5f8ca7/RESULTATS.md` doit dire que ce dossier est absent de
  l'environnement et de la branche de données (bilan, « Constat de conservation »). Je l'ai vérifié : il n'est ni sous
  `/home/user/donnees/` ni sous `/tmp/wt-donnees/bancs_phase1/v3/`.
- Le rappel de la recommandation (« (b) seulement si M3 montre des hausses ») et de la décision ((a), provisoire) est
  exact.

## 3. CONTRE_ANNOTATION_HUMAINE.md (F-21)

### 3.1 Conformité à la décision : conforme

- 10 à 15 % stratifiés, par campagne : conforme.
- Accords inclus (strate dure accord/désaccord ; quota de désaccords d'au plus 25 %, repondéré) : conforme.
- Aveugle (§ 3.1, contrôles du § 2.6) : conforme. La limite du mode V (l'humain voit la lecture Φ des agents) est déclarée
  et renvoyée à la propriétaire (Q6).
- « Non réalisée » en tête, en capitales, et au § 3.5 : conforme.
- Aucune affirmation de validation. Seule réserve : le titre du § 0, « Ce qui est mesuré », gagnerait à devenir « Ce qui
  sera mesuré ».
- Les décisions sont formulées avec leurs options (Q1 à Q11), aucune n'est prise. Aucun nom de personne.

### 3.2 Statistiques : correctes

Recalcul (`verif_stats.py`) :
- le tableau de Wilson du § 4.3 est exact à 0,1 point près, pour les 15 cases ;
- les bornes de Clopper-Pearson à 0 erreur (16,8 ; 10,0 ; 5,8 ; 3,9 ; 2,6 %) sont exactes, ainsi que 7,7 % pour
  n_eff = 46 ;
- la formule 1 − 0,025^(1/n) est exacte ;
- l'effet de plan 1 + (m̄ − 1)ρ et ses exemples (84, 61, 46) sont exacts, ainsi que Kish 1 + CV²(w) ;
- les allocations (370 et 553), les poids (11,9 ; 4,0 ; etc.) et toutes les charges des § 7.2 et 7.3, plancher et
  couverture totale compris, sont exacts ;
- les intervalles c5 du bilan (17/40, 2/60, 4/60) sont cohérents avec la reconstitution déclarée.

### 3.3 Effectifs : aucun n'est inventé, quelques attributions sont à corriger

Repris exactement du bilan :
- P1 915 / 823 / 92 ; P2a 687 / 643 / 44 ; P2b 613 / 550 / 63 (D-5) ;
- G0 251 sens et 41 désaccords (D-4) ;
- c5 200 et 6 adjudiqués ; X7.1, 82 adjudiqués ;
- les κ, 56,6 % et 599 / 84 / 4.

Les effectifs déduits sont marqués comme tels : G0 210, X7.1 ≈ 341, c5 S1/S2 40/60, banc 660.

À corriger :
1. **§ 7.4** : « banc de développement, toutes strates (23 × 2 × 30) | 1 440 » est faux : 23 × 2 × 30 = 1 380. Écrire
   « 23 × 2 × 30 + 60 = 1 440 ».
2. **Lignes 11 et 160** : « F-24 demande au moins 10 % par strate de phase 1 ». C'est la *recommandation* du bilan pour
   F-24, et elle porte sur le scellé. La décision F-24 du registre ne la reprend pas. Écrire « le bilan recommandait ».
3. **La population du banc.** La campagne de développement compte 1 440 lignes (23 strates). Le plan n'en contre-annote
   que 660 (phase 1 et voisinage), soit 66 lignes, 4,6 % de la campagne, au lieu de 10 à 15 % « par campagne » (F-21).
   La restriction peut se défendre, mais c'est un choix de mise en œuvre : il faut le soumettre à la propriétaire
   (dans Q6 ou une nouvelle question). Sinon, prendre N = 1 440, ce qui donne 144 et 216 éléments, et environ 6 à 9 h
   de plus pour un lecteur.
4. **§ 1.2.** G0 (`critere_iconographique_1412/`) n'est pas dans la liste du constat de conservation (D-10). Il est bien
   absent, je l'ai vérifié, mais l'attribution à D-10 est trop large. Écrire « absent (vérifié le 15/12) ».
5. **X7.1.** 341 vient de G0 (53 corrects et 288 erronés appariés). D-4 cite « 53 sur 54 » corrects pour X7.1 : la
   population X7.1 est donc d'au moins 54 corrects. La borne de travail est un peu basse. Le dire, ou écrire « ≥ 342 ».

### 3.4 Méthode : deux points à compléter avant toute mise en œuvre (non bloquants pour un document de préparation)

1. **Dispositif A : un cas non couvert, et un biais à déclarer.**
   - *Le cas non couvert.* La règle d'adjudication (§ 3.2) ne dit rien du cas « H1 = étiquette des agents ≠ H2 », qui
     survient dans les 20 % de contrôles relus par H2.
   - *Le biais.* La référence finale dépend de l'étiquette des agents. Avec des étiquettes binaires et des erreurs
     indépendantes, l'erreur mesurée vaut e(1−h)² + (1−e)h² plus la part du cas non couvert. Calcul exact
     (`sim_dispositif_A.py`) :
     - e = 0,30, h = 0,10 : on mesure 0,250 si le cas non couvert revient aux agents, 0,268 s'il revient à H2, pour une
       vraie valeur de 0,300 ;
     - e = 0,10, h = 0,15 : on mesure 0,0925 ou 0,118, pour 0,100.

     Il faut fixer la règle de ce cas (troisième lecteur à l'aveugle, de préférence), déclarer le biais vers les agents
     et publier aussi l'erreur selon H1 seul.
2. **Tirage à deux degrés et cellules.** Le § 2.4 (préfixe des éléments par clé dans chaque cellule) et le § 2.5
   (grappes rangées par clé, k = 3, π_i = (g_h/G_h)·(min(k, m_g)/m_g)) ne décrivent pas le même plan. Une grappe (un
   lemme, un texte) peut aussi couvrir plusieurs cellules, accord et désaccord. Il faut définir l'unité primaire comme
   « grappe ∩ cellule », et montrer que l'emboîtement 10 % ⊂ 15 % se conserve sous le tirage à deux degrés.

Mineurs :
- le seuil de 0,67 vient du α de Krippendorff de `QUALIFICATION_HUMAINE.md` ; il est ici appliqué aussi au κ ;
- la prévalence de c5 dans l'échantillon (19 à 21 % de justes) n'est pas celle de la population (4,5 %).

## 4. Registre et journal

- **F-12.**
  - « exécutée » doit citer la PR (règle du registre : « exécutée (avec la PR) »). Écrire « exécutée (PR #46) ».
  - La « lecture retenue par l'orchestrateur » doit porter la marque « *(glose de l'orchestrateur)* ». Comme le journal
    la dit « à confirmer », il faut l'inscrire aussi dans les questions ouvertes (par exemple F-12.Q1 : « A3 produit-elle
    une union ou une suffisante renforcée ? »).
  - La ligne « NOYAU § 4.3 omet la clé de politique et l'exception G1 » touche F-19 et F-26 plus que F-12. Elle reste
    vraie après cette PR (voir le § 2.2).
- **F-19.** Il y a deux lignes « État » (« décidée. », puis « documentée … »), et « documentée » n'est pas un état du
  registre (décidée, en cours d'exécution, exécutée, remplacée). Écrire une seule ligne : « État : exécutée (PR #46 :
  POLITIQUE_PREFERENCE § 6.1 ter, NOYAU § 4.3) ; la règle « pas de second parcours sans intérêt démontré » reste en
  vigueur ».
- **F-21.** L'état décrit est exact (préparé, non réalisé, CAH.Q1 à CAH.Q11 ouvertes), mais il n'est pas canonique.
  Écrire « en cours d'exécution (préparation : PR #46 ; contre-annotation non réalisée) ». La ligne CAH des questions
  ouvertes est juste.
- **F-6.** L'entrée gagnerait à noter que (d3) est encore actif dans le code (voir le § 1.2, correction A).
- **ORGANISATION_AGENTS.** Après l'ajout de deux lignes au journal, la phrase « Les délégations du 15/12 antérieures à ces
  deux lignes » désigne les mauvaises lignes. Écrire « antérieures aux lignes O3 et licences ». Les identifiants de
  modèle n'apparaissent que dans le journal, ce qui est permis.

## 5. Synthèse des corrections demandées

| n° | fichier | nature | gravité |
|---|---|---|---|
| 1 | NOYAU § 4.3 | statut « inchangé d'une politique à l'autre » sans domaine ; contre-exemple exécuté | **non conforme** (à corriger avant fusion) |
| 2 | FONDEMENTS § 3.2 | C1 normatif sans (d3) ; écart déclaré (208 unions, 41B2) | à corriger avant fusion |
| 3 | FONDEMENTS § 3.2 | condition de sûreté de A3 (exclusion du thème, de l'objet composé et de la possession, mesurée d'abord) | à corriger avant fusion |
| 4 | REGISTRE | F-12 (PR, glose, question ouverte), F-19 (état en double), F-21 (état canonique) | à corriger avant fusion |
| 5 | CONTRE_ANNOTATION_HUMAINE | population du banc (660 contre 1 440) à soumettre ; « F-24 demande » ; formule 1 440 | à corriger avant fusion |
| 6 | CONTRE_ANNOTATION_HUMAINE | dispositif A (cas non couvert, biais) ; tirage à deux degrés | avant la mise en œuvre |
| 7 | POLITIQUE § 6.1 ter | clé « quand l'interface demande » (G1 non fusionnée) ; Appui-Atome ; RESULTATS.md absent | recommandée |
| 8 | divers | « Le code ne le fait plus » ; « ces deux lignes » ; G0 et D-10 ; X7.1 ≥ 54 corrects | recommandée |

**À décider (propriétaire)** : la lecture de F-12, « A3 = suffisante renforcée distincte de l'union ». Elle est
défendable d'après le bilan (F-6, « en requêtes renforcées ») et F-28.Q1, mais c'est une interprétation de sa décision.
