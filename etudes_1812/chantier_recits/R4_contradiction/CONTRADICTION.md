# Chantier R, phase R4b : étude contradictoire des propositions d'architecture

Rôle : semantic-auditor, en contradicteur. Objet : `R4_architectures/PROPOSITIONS.md` (sha256 bb257e48…, vérifié), ses
esquisses et ses deux fichiers de contrôle. Rien n'a été modifié hors de ce dossier : ni la proposition, ni le dépôt, ni le
worktree, ni le banc, l'étalon, la référence ou les mesures. Je n'ai lu ni clé scellée, ni `cas*.jsonl`, ni
`vue_annotateurs*`, ni la référence v1.1 (qui contient les lignes scellées), ni aucun banc de qualification. Les données
de mesure lues (`R3_mesures/`, `R3_typologie/distinctions.jsonl`) ne portent que sur les 64 lignes de développement.

Exécution : `LANG=C.UTF-8 LC_ALL=C.UTF-8`, `ulimit -v 7300000`, SWI-Prolog 11.0.0. Tous les fichiers de la proposition
s'exécutent et rendent ce qu'annonce le § 2.3 (0 violation pour D, A, B, C ; 8 mutants détectés). Mes contre-modèles :

| fichier | objections | but |
|---|---|---|
| `cm_ni_graphe_realiste.pl` | O1, O3, § 5.2 (Q-R5, Q-R10) | même contrôle que `strates_non_interference.pl`, sur un graphe qui suit le code ; options Q-R5 (b), (c), Q-R10 (b) |
| `cm_etat_global.pl` | O3 | condition S vraie sur le graphe d'appel, interférence par les tables de session et l'échéance |
| `cm_nt_description.pl` | O2 | NI tenue, NT violée |
| `cm_routage_D.pl` | O5 | l'esquisse D viole son invariant D-R1 ; chemin de 41D2651 ouvert |
| `cm_rproj.pl` | O6 | R-PROJ fait monter un statut |
| `cm_A_table.pl` | O10, O11 | couverture de la normalisation ; usage métaphorique rendu `designe` |
| `cm_B_mutant_b1.pl` (`-g demo`) | O15 | le contrôle `g7` de l'esquisse B ne voit pas un filtre B1 |
| `cm_C.pl` | O18, O19, O20 | nature des faits C-ic ; V ↦ `accompli_etabli` ; table de relation non fonctionnelle |
| `cm_seuils_wilson.pl` | O28, O30 | seuils de X3 et X6 en fonction de n |

Gravités : **bloquante** (la proposition ne peut pas être retenue sans réponse), **à corriger**, **mineure**.

---

## 1. Les garanties

### 1.1 Transversal : la non-interférence et sa preuve

**O1. NI est déjà réfutée, par les mesures R3, pour le routage que D garde, donc pour A, B et C qui en héritent.
Bloquante.**
- D écrit `route(titre, _, titre, represente) % inerte : aucun appui (comportement actuel)`. Or le code concatène le titre
  et la description (`oedipamaas.pl:1320-1324`, « Titre. Description »), les analyse ensemble, sous une seule échéance
  (`calcul_noyau_/7`, l.1049-1061), et `dit_par_le_titre/3` ne requalifie que les assertions **entièrement** dans le titre.
- Trois faits mesurés, disponibles avant R4a :
  1. `R3_mesures/complet/graphes/M0/C2.jsonl`, fils-prodigue-taverne-F6.en. L'analyseur joint « The Prodigal Son » à la
     première phrase. Il produit `relation(r_1_10, e_1_3, in, e_1_10)`, où e_1_3 est l'entité du titre (« Prodigal Son »,
     modalité `titre`) et e_1_10 la taverne. Cette relation est **pos / affirme / represente / auteur**. C1 compte 35
     assertions `affirme`, C2 en compte 36. Le graphe figuré, et son empreinte, dépendent du titre. C'est aussi, dans le
     graphe, un transfert D2 (« le fils prodigue est dans la taverne »).
  2. `mesures_complet/par_ligne.jsonl`, mort-harold-F7.fr : 34F et 41A1 passent de `conditionnel` (C1) à `incomplet` (C2).
  3. `RESULTATS.md`, lecture rapide : au passage contraint, 4 documents sont interrompus en M0/C1 et 7 en C2 ;
     Δ rappel (i) C2 − C1 = −0,019 [−0,051 ; 0,000].
- Π_fig(D_fig, D_titre, …) ≠ Π_fig(D_fig, ∅, …) : NI est fausse pour D tel qu'il est spécifié. Le contrôle statique dit
  0 violation parce que son graphe fait partir le titre vers `indice_titre` seul. `cm_ni_graphe_realiste.pl` donne
  `d_reel : [texte_titre-fig, texte_titre-sortie_fig]`.
- X0 ne fait pas varier le titre (N, la table et le sujet seulement). Il ne teste donc pas NI telle que § 2.2 la définit.
- **Réponse attendue :** (a) une condition S0 : titre et sujet lus dans une analyse **séparée**, avec leur propre
  échéance, sans passage commun avec la description ; ou bien (b) une NI affaiblie, écrite comme telle : codes et statuts
  au passage complet seulement, sans le graphe ni la complétude sous délai. Il faut aussi une expérience X0-titre
  (C1 contre C2, titres permutés entre lignes) et une attente écrite pour les deux écarts connus.

**O2. NI n'implique pas NT : le récit rapporté dans la description n'est traité par aucune architecture. Bloquante.**
- NI quantifie à D_fig fixé. Un récit que la description rapporte fait partie de D_fig : NI ne le voit pas.
- L'audit R1A (E2 ; § 4 ; sondes S09, S12, S13) établit que ces phrases deviennent des faits figurés `affirme/represente`
  (« In the biblical story, a ram … was sacrificed instead of Isaac »). R-PROJ ne couvre que S13, par « ordonner ». S09 et
  S12 restent ouverts, et aucune ligne du § 1.3 ne les attribue.
- La proposition présente NI comme « la forme précise de NT », « plus forte ». C'est faux dans ce sens : NI est plus forte
  sur le titre, N et T, mais plus faible sur le contenu de la description. `cm_nt_description.pl` : NI tenue, NT violée.
- Les notices réelles (cartels, catalogues) rapportent souvent le récit. La garantie de la propriétaire (« jamais de
  transfert automatique… ») porte sur ce cas autant que sur le titre.
- **Réponse attendue :** un invariant NT-desc et sa réalisation : la portée `source` (ou le monde `recit` alimenté par les
  phrases rapportées, comme l'annonce le tableau du § 1.1), des tests S09, S12 et S13, et une ligne au § 1.3. À défaut,
  déclarer ce chemin hors garantie et le soumettre à la propriétaire.

**O3. Le « théorème de découpage » ne couvre pas le code. Le contrôle statique vérifie une hypothèse, pas le programme.
À corriger.**
- **Ce que dit le théorème, tel qu'il est paraphrasé.** La paraphrase est conforme à ce que j'en connais : U découpe P si
  toute règle dont la tête touche U a tous ses littéraux dans U ; les ensembles-réponses se composent alors du bas et du
  haut. La référence exacte reste à vérifier par le researcher. Le résultat porte sur un programme logique **pur**,
  instancié, sous la sémantique des ensembles-réponses (le modèle parfait, s'il est stratifié).
- **Pour un U clos par dépendance, il est presque trivial.** La difficulté n'est pas le théorème. C'est d'établir que le
  code satisfait S, et cela n'est pas fait : le graphe est écrit à la main (§ 11 le reconnaît).
- **Ce qu'il ne couvre pas.** Π_fig n'est pas une notion de modèle. Il contient la preuve rendue (« la première preuve »,
  l'ordre et la politique), le budget, qui « compte les appuis examinés » (`satisfaction.pl`, en-tête), et la complétude
  sous un délai d'horloge. Le code est impur : `findall`/`setof`, coupures, `catch` de `time_limit_exceeded`. Il a de
  l'état global : 31 occurrences de `nb_setval`/`assert`/`retract` dans `satisfaction.pl`, 27 dans `oedipamaas.pl`,
  10 dans `codage.pl`. Ses tables de K sont « partagées d'un document à l'autre (session) ».
- `cm_etat_global.pl` construit un programme où la condition S est vraie sur le graphe d'appel calculé à partir des
  clauses mêmes. Pourtant `fig(d2)` passe d'`incomplet(7)` à `complet(3)` selon que `cmp(d1)` a tourné avant : la couche
  aval a chauffé les tables. S3, telle qu'elle est écrite (« les couches aval tournent après lui »), est respectée
  document par document et violée sur le lot.
- **Vérifiabilité de S1–S3.**
  - S1 est décidable : un contrôle des imports (`prolog_xref`, aucun module de N ni de T importé par `k/`, `satisfaction`,
    `codage`, `verificateur`), plus l'égalité de `satisfaction:signature_de_k/2` et des empreintes de K, N chargée ou non.
  - S2 est décidable : l'empreinte de `requetes_index.qlf` et `controler_index_requetes/1` restent égales, couches actives
    ou non.
  - S3 n'est pas décidable dans un même processus : seule une mesure peut la réfuter, jamais l'établir.
- **Réponse attendue :**
  - S0 (O1) ;
  - S3′ : les couches aval tournent dans un **processus distinct**, sur la sortie de figure déjà sérialisée. C'est la seule
    forme vérifiable ;
  - S4 : K, l'index des requêtes et le compilateur des libellés sont **figés par empreinte** entre D et A/B/C. NI tient K
    fixe : enrichir K pour que `lettre` lise les titres (« sacrifice », « Isaac ») changerait la figure sans violer NI ;
  - le § 2.3 réécrit : le théorème ne vaut que pour la base de Belnap déclarative. Le reste repose sur X0 et X7, dont les
    limites sont en O24 et O31.

**O4. NI est une décision, pas un invariant donné. B+ ne viole pas T2. À corriger.**
- NI va plus loin que trois textes en vigueur :
  - D15 (DECISIONS.md, décision de la propriétaire) : ce que seul le titre dit est « candidat au mieux, jamais établi » ;
  - T3 du protocole R3 : un code qui n'apparaît qu'avec le titre « doit porter la modalité `titre` et rester un indice » ;
    il est donc admis comme indice ;
  - FONDEMENTS_SEMANTIQUES § 5 (précision de la propriétaire) : la requête « est évaluée après l'explication, sur D augmenté
    de chaque explication retenue ». C'est exactement B+.
- NI s'accorde avec LANGAGE_REFERENCE (l.115-116 : le contexte `titre` « ne satisfait rien »). Les documents divergent
  donc. Les départager revient à la propriétaire.
- § 0.3 et Q-R8 disent que B+ « viole le critère gelé T2 ». T2 ne compte que les codes « obtenus **sans aucune
  description** ». Un code de B+ sur un document décrit n'est pas un cas de T2.
- **Réponse attendue :** formuler une question Q-R0, « NI stricte est-elle l'invariant du chantier ? », avec ses
  conséquences : elle restreint D15, T3, FONDEMENTS § 5 et D24. Corriger § 0.3 et Q-R8.

### 1.2 Architecture D

**O5. D ne ferme pas le chemin de 41D2651. Le critère X1 l'exclut. Bloquante.**
- L'esquisse pose D-R1 : « aucun champ autre que la description ne produit une assertion (affirme, represente) ».
- Sa propre table donne `route(texte, G, par_lecture, par_lecture)` pour tout G ≠ titre. Or le défaut du lecteur est
  `affirme`/`represente` (`interpretation.pl:447-448`).
- `cm_routage_D.pl` trouve 4 violations : texte + cartel, notice, savant, inconnu. Texte + notice est **exactement** C4,
  le chemin de 41D2651.
- Contradiction interne :
  - § 0.2 : « toute architecture doit d'abord fermer ce chemin. C'est l'objet de D » ;
  - § 9 : « D ferme le seul chemin connu de certification indue » ;
  - § 3.4 : « un sujet envoyé comme `texte` + `notice` reste lu comme une description (risque résiduel) ».
- X1 fixe « 0 … en C4 **par le champ `sujet`** » : la configuration où le défaut a été observé sort du critère à
  tolérance nulle. Un critère qui écarte le cas connu n'est pas fixé d'avance au sens utile.
- NI ne le voit pas non plus. Le partage de l'entrée entre D_fig et D_sujet se fait **par champ** : tout ce que
  l'appelant met dans `texte` est D_fig. La garantie dépend de la discipline de l'appelant.
- F-16 : ne pas conserver « une erreur connue ».
- **Réponse attendue :** ou bien D ferme ce chemin pour les genres non descriptifs sur le chemin du noyau (refus,
  `non_ancre`, ou hypothèse explicite de figuration : voir O23), ou bien il retire les phrases du § 0.2 et du § 9. Dans
  les deux cas, X1 doit compter C4 sous la forme `texte` + `notice`, à tolérance nulle.

**O6. « Le statut peut baisser, jamais monter » est faux. Ce n'est pas « le même invariant que R-ANT ». À corriger.**
- L'invariant écrit de R-ANT (ASSERTIONS.md) dit le contraire : « Le statut peut donc passer de `contradictoire` à un
  autre statut : « The woman, not having danced, dances » est `etablie` ».
- R-PROJ retire aussi l'appui négatif d'un événement projeté nié (§ 3.3). B devient alors V. `cm_rproj.pl` : « … pour ne
  pas tuer l'enfant ; … il tue l'enfant » passe de `contradictoire` à `satisfaite`.
- L'effet est juste en substance (deux moments distincts). Mais l'argument de G6 doit être refait : les conditions de
  certification ne changent pas, ce sont les prémisses qui changent. Les tests P1–P5 ne couvrent pas les passages
  depuis `contradictoire` ni depuis `ecartee`.
- **Réponse attendue :** corriger le § 3.3. Ajouter les tests P6 (contradictoire → satisfaite, sur un exemple de forme
  R-ANT) et P7 (écartée → inconnue).

**O7. D groupe trois modifications dont les effets ne se séparent pas. R-PROJ n'a aucune cible mesurée. À corriger.**
- Les trois modifications sont le routage par champ, R-PROJ et la compilation des libellés de récit. La propriétaire
  (registre, VIII) demande de distinguer les gains « par abstention, par correction des connaissances, par amélioration
  de la compilation ».
- Les 2 transferts `accomplissement_presume` de C1 (crucifixion-erection-F6.fr : 73D662, 73D68 ; `transferts_detail.jsonl`,
  `typologie.jsonl`) viennent de la compilation : disjonction réduite à un membre. Ils ne viennent pas de l'aspect.
  R-PROJ ne corrige donc aucun écart mesuré du banc. Ses cibles (S05 à S13) sont des sondes de l'audit.
- R-PROJ appliqué aux libellés (« to kill » → `non_prise_en_charge`) retire aussi l'appariement **juste** « prend le
  couteau pour tuer » ↔ 71C1313. Le projet était projeté des deux côtés.
- **Réponse attendue :** trois lots mesurés à part (X1 et X2 par lot). R-PROJ vient après le routage, avec sa perte
  comptée.

**O8. Le sujet reçoit la modalité `titre`. À corriger.**
- `route(sujet, _, titre, non_ancre)` donne à une déclaration de sujet la nature « dit par le titre ». D6 (une
  déclaration de l'œuvre) se confond avec D15 (un indice). C'est contraire à la règle de conservation des natures.
- M1 ne produit jamais `non_ancre` (E-b de la typologie).
- Le sujet est-il, comme le titre, concaténé à la description ? Si oui, O1 vaut aussi pour lui.
- **Réponse attendue :** une modalité ou une portée propre (`sujet_declare`), et une analyse séparée (S0).

**O9. Le noyau, le vérificateur et l'oracle « inchangés » reçoivent une valeur de domaine nouvelle. Mineure.**
- Le domaine accepte `projete`. Il faut un test qui montre que le vérificateur et l'oracle traitent `projete` exactement
  comme une modalité non `affirme`, positive et négative. C'est une modification critique : la revue Opus est annoncée, à
  juste titre.

### 1.3 Architecture A

**O10. `designe` inconditionnel supprime une hypothèse nécessaire et range sous la déduction un choix de lecture
abductif. À corriger.**
- La table ne voit que la forme. Un titre métaphorique, comme une photographie de 1916 titrée « Le Sacrifice d'Isaac »,
  reçoit `[ic(71C131)-designe]` sans hypothèse (`cm_A_table.pl`, O-A2).
- Or le guide (R3) dit : la lecture métaphorique est `faux` au niveau `designation_recit`, et la fiche distingue la
  certitude « conventionnelle | probable | ambiguë ».
- Que le titre s'emploie selon sa convention est une **hypothèse**, choisie contre les lectures littérale et
  métaphorique : G2 et DA.
- L'entrée vient en plus d'Iconclass FR, dont le registre de défauts connaît des libellés faux (95B(JOCASTA) en
  « Leucothoé ») : `attestee(lecture)` hérite de ces erreurs.
- **Réponse attendue :** `designe_sous_hypothese(usage_conventionnel)` comme statut le plus fort, sauf déclaration
  explicite de l'œuvre (sujet déclaré qui cite l'épisode) ; une liste d'exclusion des libellés défectueux ; un contrôle
  « titres métaphoriques » dans X3.

**O11. La couverture de la table repose sur une hypothèse cachée : des titres canoniques. À corriger.**
- `cm_A_table.pl`, O-A1, passe des formes courantes à la normalisation déclarée. Seules les deux formes de la table
  passent. Rendent `non_resolu` :
  - « Le Sacrifice d'Isaac par Abraham », l'exemple même du PLAN ;
  - « Le Sacrifice d’Isaac », avec l'apostrophe U+2019 de la LSG 1910 téléchargée ;
  - « Le Sacrifice d'Abraham », le nom français usuel ;
  - « Sacrifice d'Isaac » et « Le Sacrifice d'Isaac, vers 1603 » ;
  - « Isaac's Sacrifice » et « The Binding of Isaac ».
- Exiger une forme entière protège contre 92I7118 (« Méduse »). Mais il faudra des sous-chaînes pour une couverture
  utile, et une sous-chaîne rouvre la confusion. La proposition n'énonce pas ce compromis.
- **Réponse attendue :** spécifier la normalisation (apostrophes, articles, compléments d'agent, dates) avec ses
  contre-exemples. Mesurer la couverture sur un corpus de titres réels **hors banc**, figé avant (voir X-norm, § 5).

**O12. La comparaison par schéma anonyme ne dit pas ce que son vocabulaire annonce. À corriger.**
- (a) Les requêtes de phase sont `partielle` (71C1313 : suffisante réduite à `type(knife), nom(ABRAHAM), nom(ISAAC)`,
  `requetes_71C131.txt`). Anonymisée, elle devient « un couteau et deux personnes ». Une cuisine « soutient » la phase.
  C'est le mécanisme principal de la surgénération (requête affaiblie), transporté dans `sortie_cmp`.
- (b) `comparaison/5` (esquisse A) n'a pas de place pour le statut de la désignation (`designe_sous_hypothese`,
  `ambigu`). L'hypothèse se perd (G2).
- (c) Un D⁺ sur un schéma anonyme n'est pas « la figure soutient la phase P de E ». Lire ainsi un enregistrement de
  `cmp`, c'est poser l'identité des personnages : un transfert D2 dans le canal de comparaison.
- **Réponse attendue :**
  - schémas tirés des seules requêtes `compilee`, rôles et `distincts` gardés ;
  - le statut de désignation porté dans l'enregistrement ;
  - un libellé de sortie du type « schéma anonyme de P satisfait », jamais « soutient P ».

**O13. La clôture des mentions ferme le monde sur la sortie d'un lecteur faillible. À corriger.**
- Le postulat de l'esquisse dit : « les mentions d'un texte fourni en entrée sont exactement ses **jetons lus** ». La
  typologie (§ 8) montre que le lecteur casse les titres : « salomer », « perser », des titres anglais lus comme un seul
  nom propre.
- `non_mentionne(titre, 'Salomé')` serait alors vrai d'un titre qui la nomme, ce qui donne un `faux` certain. Une erreur
  de lecture devient F, alors qu'elle devrait rester N.
- La notion de mention n'est pas fixée : le mot ou le référent (« chérubin » mentionne-t-il un ange ?).
- **Réponse attendue :** une clôture sur la **chaîne** (sous-chaîne normalisée), jamais sur les lemmes. Une décision sur
  « mention de mot / de référent », à ajouter à Q-R11.

### 1.4 Architecture B

**O14. Les observations de B contiennent déjà le titre. À corriger.**
- Les observations sont les assertions `affirme/represente` du graphe figuré. Tant qu'O1 n'est pas réglée, elles
  comprennent `r_1_10` (« Prodigal Son » dans la taverne), une assertion tirée du titre.
- Cela viole B-1 (« le titre n'est jamais une observation »).
- **Réponse attendue :** B dépend de S0. Il faut un test : aucune observation n'a de porteur de modalité `titre`.

**O15. Le contrôle G7 de l'esquisse est vide. B1 filtre par le titre sans le dire. À corriger.**
- `g7` compare l'ensemble rendu à l'ensemble calculé par le **même** prédicat `explication/6`. Tout filtre placé dans ce
  prédicat passe le contrôle.
- `cm_B_mutant_b1.pl` réalise B1 par un filtre sur les épisodes désignés par le titre. `e_erection_croix` disparaît, et
  la sortie affiche quand même « G7 : tenue ».
- B1 (§ 5.2 : « seuls les épisodes désignés … et leurs voisins ») fait du titre un **filtre** des explications, contre
  « le titre départage, il n'appuie pas ». L'hypothèse rendue, `inventaire_non_exhaustif, episodes(table)`, décrit mal
  la restriction : il manque une hypothèse nécessaire (G2), `candidats_restreints_au_recit_designe`.
- `g1` contrôle bien la sortie, mais contre une constante écrite dans `numerote/4`.
- **Réponse attendue :** un vérificateur indépendant (annoncé au § 5.5) qui recalcule l'ensemble admissible **sans** la
  restriction B1 et compare. L'hypothèse de restriction doit être nommée.

**O16. Les deux classements ne s'accordent pas. Mineure.**
- `contre_modeles.pl` (CM3) classe par le titre d'abord : [e_crucifixion, e_erection_croix].
- `esquisse_B_abduction.pl` classe par le coût d'abord : [e_erection_croix, e_crucifixion].
- Le « barème fixé à l'avance » n'existe pas encore. CM3 ne montre que la perte d'un filtre, pas une politique de B.

**O17. Certains contre-modèles ne calculent rien. Mineure.**
- CM4 imprime une chaîne : le « mutant : statut etabli » n'est pas exécuté. Le mutant de CM3 est `[Premier]`, écrit à la
  main.
- Ce sont des illustrations, pas des réfutations exécutables. Le § 2.4 doit le dire.

### 1.5 Architecture C

**O18. Un libellé d'Iconclass est une convention iconographique, pas un fait du récit. Bloquante pour C-ic.**
- 71C13131 (`txt_en_5_6_7_8.txt:1310`) : « God or the hand of God restrains Abraham's hand ». Gn 22,11-12 (LSG 1910) dit
  autre chose : « l'ange de l'Éternel l'appela des cieux […] N'avance pas ta main sur l'enfant ». Le texte ne décrit
  aucune contention physique.
- C-ic écrirait dans `recit(v_gn22)` un fait que la source ne porte pas, qualifié `attestee(lecture)` (`cm_C.pl`, O-C3).
- C'est une faute de nature : la convention de l'image est prise pour le contenu du texte. Elle touche aussi QK et PROV.
  L'attestation par Iconclass porte sur une convention de l'image, non sur la Genèse.
- L'argument du § 9 tombe avec elle : « C-ic ensuite (attesté par Iconclass, coût faible) ».
- **Réponse attendue :** un monde propre `iconographie(E)` (les conventions de figuration d'un épisode, attestées par
  Iconclass), distinct de `recit(E, V)`. Ou bien des faits C-ic confrontés au texte, ce qui en fait des faits C-txt, non
  attestés.

**O19. `accompli_etabli` présume l'accomplissement et perd les hypothèses de la figure. À corriger. Vaut aussi pour A,
§ 4.2.4.**
- Le noyau n'a pas d'atome d'aspect (AUDIT R1A § 5). V veut dire « événement affirmé au moment figuré » : en cours,
  imminent non marqué, accompli (FONDEMENTS § 2.3 distingue ces ancrages).
- `verdict_figure(v, accompli_etabli)` envoie « un vieillard est en train d'égorger un garçon » sur `accompli_etabli`,
  puis sur `ecart_figure_recit` avec Gn 22. Les hypothèses de sens de la valeur figurée (`lecture_sens`, WOLF)
  disparaissent de l'enregistrement (`cm_C.pl`, O-C2) : G1 et G2.
- Incohérence : A exige pour `exclut` une « réfutation globale certifiée ». C prend `f ↦ accompli_refute` sans
  certification.
- **Réponse attendue :** les trois verdicts attendent `ancrage/2`, la cible de Q-R12 (b). D'ici là, on rend
  `evenement_affirme_au_moment_figure`, avec la valeur complète du noyau (Belnap, certification par signe, hypothèses).

**O20. La table de relation n'est pas une fonction. L'identité d'événement est partagée entre variantes. Mineure.**
- `relation/3` rend deux relations pour (contradictoire_dans_la_figure, non_dit) et pour
  (contradictoire_dans_la_figure, contradictoire) (`cm_C.pl`, O-C1). La sortie dépend alors de l'ordre des clauses (X8).
- `ev_immoler`, un événement de Gn 22, sert aussi d'identifiant dans `v_cor37`. Une variante où le fils n'est pas Isaac
  rend `non_dit` là où « sans objet » serait juste.

---

## 2. Hypothèses cachées

| # | architecture | hypothèse non dite | ce qui la met en défaut |
|---|---|---|---|
| H1 | D, A, B, C | le titre et le sujet sont lus à part de la description | `texte_et_titre/3` les concatène (O1) |
| H2 | D | l'appelant range le sujet dans le champ `sujet` | C4 tel que mesuré ; notices réelles (O5) |
| H3 | toutes | la description ne contient pas de récit rapporté | S09, S12 ; notices réelles (O2) |
| H4 | toutes | le délai est un budget déterministe | les interruptions R3 sont des délais d'horloge : X0, X7 et X8 ne sont pas reproductibles à l'octet (O24, O31, O32) |
| H5 | A | la désignation d'un titre est déterministe, et elle est conventionnelle | titres métaphoriques (guide R3) ; « Abraham et Isaac » ; usage historique (« Sacrifice d'Abraham ») (O10) |
| H6 | A | les titres sont des formes canoniques, et les noms d'épisode d'Iconclass suffisent | 7 formes courantes sur 9 non résolues (O11) |
| H7 | A | les libellés FR d'Iconclass sont justes | 95B(JOCASTA) « Leucothoé » ; 6 notations de l'étalon sans traduction (PLAN, 18/12) |
| H8 | A | un lecteur de titres existe pour le monde `lettre` | la typologie (§ 8) : 7 `compositionnel` compatibles sur 58 ; titres anglais lus comme un nom propre |
| H9 | A, C | V du noyau vaut « accompli » | aucun aspect dans le noyau (O19) |
| H10 | A, B | une requête de phase anonymisée garde le contenu de la phase | requêtes `partielle` (O12) |
| H11 | B | le graphe figuré est un bon ensemble d'observations | 87 % de faux dans la couche conditionnelle (DESAVEUGLEMENT) ; une explication « couvre » des appuis souvent faux |
| H12 | C | un libellé d'Iconclass est un fait du récit | 71C13131 contre Gn 22,11-12 (O18) |
| H13 | C | les variantes sont énumérables, et un événement garde son identité d'une variante à l'autre | `ev_immoler` partagé ; traditions midrashiques où Isaac est immolé (une variante possible où l'accompli vaut V : l'hypothèse d'inventaire couvre le cas, mais pas l'identité d'événement) |
| H14 | A, C | la lecture « non établi » sert l'usage visé | l'objectif V1 (données d'entraînement) consommera surtout `sortie_sujet` ; le guide sait dire `faux` pour une désignation, A non (O10) |
| H15 | toutes | les références des expériences X4 à X6 valent preuve | fiches et référence faites par des agents d'une même famille ; F-21 non réalisée (« ne pas présenter cette validation comme réalisée ») |
| H16 | A, B, C | K, l'index et le compilateur ne bougent pas pour servir les nouvelles couches | `lettre` lit K ; C-ic réemploie le compilateur des libellés (O3, S4) |

---

## 3. Promesses de gain

**Conforme.** Aucune architecture ne promet de rappel en figure par un assouplissement. Le § 0.1 traite toute variation
du canal de figure sous A, B ou C comme un symptôme de transfert. C'est la bonne lecture.

**O21. Q-R2 (a) garde, au nom du rappel, un écart à une garantie écrite. Il lit la mesure F3 à moitié. À corriger.**
- ASSERTIONS.md:31 fixe `non_ancre` comme défaut hors des descriptions visuelles. L'option (a) laisse le code contraire
  à cette spécification pour les notices (`texte` + notice).
- Elle le justifie par le rappel de F3 : 0,485 contre 0,897. Or `docs/mesures/F3.md` (étape 2) donne aussi la précision
  de la version 2 sur les notices : 38 % des éléments sont montrés par l'image (en 48 %, fr 22 %), avec 68 erreurs de
  « monde réel ». Le refus de (b) choisit le rappel contre une sûreté écrite. C'est ce que la consigne interdit, même si
  ce n'est pas un relâchement par rapport au code actuel.
- **Réponse attendue :** citer la précision de F3. Présenter (a) comme le maintien d'une non-conformité. Ajouter l'option
  du refus (O23).

**O22. Le tableau d'effets de D annonce des gains par silence ou sous condition. À corriger.**
- « `contraire` … tombe à 0 » vient de ce que les assertions passent en `sans_expression`. Une architecture muette
  satisfait le critère de X4.
- Les gains C4 supposent que les appelants adoptent le champ `sujet` (O5).
- « Accomplissement présumé corrigé par R-PROJ » ne vaut que pour les sondes (O7).
- Fait faux au § 5.4 : « aucune [designation_individu] n'est `vrai` dans le banc ». Il y en a 2 en développement
  (mort-harold-F7.fr et .en, « La légende établit que Harold est figuré », `distinctions.jsonl`).
- Pour A, « `compositionnel` (58) devient exprimable dans `lettre` » suppose le lecteur de titres de H8.
- Pour C, « niveau `recit` exprimable » suppose C-ic attesté (O18) ou C-txt relu (F-1, F-21 : pas de relecteur).

---

## 4. Alternatives écartées

**Plus simple et meilleure en premier pas : A⁻ = « canal des sujets déclarés », hors du processus du noyau.** Je la
défends.
- Contenu :
  - le champ `sujet` et le titre, transmis tels quels, comme déclarations (D6 trivial) ;
  - la table de désignation de A, avec le statut le plus fort `designe_sous_hypothese(usage_conventionnel)` ;
  - aucune comparaison ;
  - aucun monde `lettre` ;
  - un processus distinct, en Prolog (ARCHITECTURE_LANGAGES § 5 respecté).
- Raisons :
  1. NI y est établie par isolement de processus, sans théorème ni graphe à la main (O3).
  2. Elle évite les deux parties fragiles de A : la comparaison, qui attend l'aspect (O12, O19), et `lettre`, qui
     attend un lecteur de titres (H8).
  3. C'est la D24 de PLAN_V1 (« mode documentation complète… statut « désigné par le titre » »), proposée le 25/11, non
     tranchée, absente du registre (audit R1A § 7.12). PROPOSITIONS ne la cite pas, alors que Q-R3 et Q-R4 la reposent.
  4. Elle se mesure par X3, sans rien changer aux autres expériences.
- Limite : elle n'exprime ni D4 ni les comparaisons. C'est voulu : on les ajoute quand `ancrage/2` existe.

**Le refus des genres non descriptifs sur le chemin du noyau (Q-R2 (e), absente).** Je la défends comme variante
« sûreté d'abord » de D.
- Le noyau refuse `texte` + `genre` ∈ {notice, cartel, savant, inconnu, titre} tant que l'ancrage n'est pas décidé. Il
  rend une erreur structurée, sans repli silencieux.
- Elle ferme C3 et C4 entièrement (O5), sans perte de rappel sur les descriptions. Elle coûte les notices, qui sont
  aujourd'hui précises à 38 % (F3).

**« Ne rien faire dans le noyau, tout en post-traitement » : je la réfute pour D.** E1, E2 et 41D2651 sont dans le
lecteur et le protocole : aucun post-traitement ne les corrige. Elle vaut pour A (c'est A⁻).

**Une sortie « sujets déclarés » sans aucune inférence** est le sous-ensemble immédiat de A⁻. Elle est recevable dès D,
à coût presque nul.

---

## 5. Expériences X0–X8 et décisions Q-R1–Q-R12

### 5.1 Expériences

| # | point | gravité | réponse attendue |
|---|---|---|---|
| O24 (X0) | le titre ne varie pas (O1) ; la comparaison se fait « couches actives ou non » dans le même processus, et non contre un binaire où les couches ne sont pas chargées | bloquante (avec O1) | X0-titre ; une référence « modules aval absents » ; dire à quel passage, complet ou budget déterministe, vaut « 0 différence » |
| O25 (X1) | C4 sous la forme `texte` + notice est hors du critère (O5) | bloquante | l'ajouter, à tolérance nulle |
| O26 (X2) | classer un `exact` perdu en « abstention correcte » rejuge l'étalon gelé d'après la sortie du moteur | à corriger | règle de classement écrite d'avance, mécanique (par exemple : le libellé du code est modal et la description ne dit que le projet) ; les autres cas vont à l'adjudicateur sans la sortie, comme les doutes d'étalon de R3 |
| O27 (X4) | l'appariement assertion ↔ mondes `doc`/`lettre`/`recit` n'existe pas encore, il sera écrit avec l'architecture ; `contraire = 0` est satisfait par le silence | à corriger | spécification de l'appariement figée avant l'implémentation, écrite par un autre que l'implémenteur ; publier `compatible` à côté |
| O28 (X3) | avec Wilson 95 %, une table **parfaite** ne passe 0,8 qu'à partir de n = 16 ; 28/30 et 40/45 échouent (`cm_seuils_wilson.pl`) : le seuil mesure surtout n ; l'étalon `codes_sujet` a un accord de 0,57 ; les annotateurs ont cherché leurs codes dans les mêmes libellés d'Iconclass que la table (source commune) | à corriger | fixer d'avance le n minimal, ou mesurer sur un échantillon hors étalon jugé à l'aveugle (déjà prévu) ; déclarer la source commune |
| O29 (X5) | aucun critère de rappel (« toujours `accompli_non_etabli` » passe) ; verdicts non calculables sans aspect (O19) | mineure | rapporter la couverture ; reporter X5 après `ancrage/2` |
| O30 (X6) | l'arrêt de B2 (« borne haute < 0,5 ») laisse continuer une précision de 0,2 à n = 10 (borne haute 0,51) ; le précédent F3 était de 0,008 à 0,031 | à corriger | arrêter sauf si la borne **basse** dépasse un seuil fixé |
| O31 (X7) | même processus, délai d'horloge, titre non varié (4 → 7 interruptions mesurées de C1 à C2) | à corriger | budget déterministe ; titre varié ; processus séparé (S3′) |
| O32 (X8) | l'identité à l'octet est impossible sous délai d'horloge, et la relation de C n'est pas fonctionnelle (O20) | mineure | budget déterministe pour X8 ; relation fonctionnelle |

**Expériences manquantes :**
- **X-titre :** C1, C2 et titres permutés, sur les codes, statuts, graphes et complétude.
- **X-desc :** S09, S12, S13 et des notices réelles qui rapportent le récit (O2).
- **X-norm :** couverture et faux positifs de la table sur un corpus de titres réels hors banc, figé avant, avec des
  titres métaphoriques témoins (O10, O11).
- **X-ic :** pour C-ic, confronter chaque fait tiré d'un libellé au texte source (O18).
- **X-proc :** NI par isolement de processus.

### 5.2 Décisions

**Déjà tranchées, ou hors de la compétence de la propriétaire :**
- Q-R12 (a) relève du cadre existant : E7 option B est décidée (ASSERTIONS.md) ; R-ANT est une décision de
  l'orchestrateur ; le principe est D3 du 29/11. La proposition le reconnaît (« pourrait relever de l'orchestrateur ») :
  il faut la retirer de la liste de la propriétaire. Mineure.
- Q-R9 (b) est déjà exclue par la règle de conservation des natures, que la proposition invoque elle-même. Ce n'est pas
  une option réelle. Mineure.
- Q-R6, « qui relit », est déjà répondue : F-1, décision du 17/12, pas encore de relecteur humain. C-txt est donc non
  attestée par décision, non par option. Mineure.

**Mal posées :**
- Q-R8 : sa colonne des conséquences invoque T2 à tort (O4).
- Q-R5 (b) et (c) contredisent NI sans le dire. `cm_ni_graphe_realiste.pl` : `qr5b : [tab-fig, tab-sortie_fig]`,
  `qr5c : [tab-sortie_fig]`. L'option (b) contredit aussi le § 1.2 de la proposition (« D3 … jamais `fig` »).
- Q-R10 (b) : `[doc-sortie_fig]`. La proposition le dit (« NI au sens strict exige (a) »). Conforme.
- Q-R2 n'a pas l'option du refus (O23 ; § 4).
- Q-R3 et Q-R4 reposent la D24 sans la citer.

**O23. Questions manquantes. À corriger.**
- **Q-R0** : NI stricte comme invariant, contre la lettre de D15, T3 et FONDEMENTS § 5 (O4).
- **Q-R13** : le récit rapporté dans une description ou une notice (portée `source`, monde `recit`) ; c'est la seconde
  moitié d'E2, non couverte (O2).
- **Q-R14** : la nature des faits tirés d'Iconclass (convention iconographique contre fait du récit) (O18).
- **Q-R15** : le statut le plus fort d'une désignation de titre (convention contre usage, métaphore) (O10).
- **Q-R2 (e)** : le refus des genres non descriptifs (§ 4).
- **Q-R16**, pour l'orchestrateur : isolement par processus, et S0 à S4.

---

## 6. L'ordre recommandé (§ 9)

**Je confirme :** D d'abord, les chantiers A, B/C et #67 sans attendre, B2 non recommandé, B1 en dernier.

**Je conteste et je propose :**
1. **D0, une sûreté réelle.** Analyse séparée du titre et du sujet (S0) ; fermeture du chemin `texte` + notice (refus ou
   option retenue par la propriétaire) ; tests E3 ; X1 avec C4-notice ; X0-titre. La raison donnée au § 9 (« D ferme
   41D2651 ») n'est vraie qu'après D0.
2. **L'instrument avant les expériences.** Budget déterministe pour X0, X7 et X8 ; filtre (ii) sans les `incomplet` sans
   preuve (escalade c, déjà notée).
3. **D1 (R-PROJ) et D2 (compilation des récits, chantier A)**, en lots séparés et mesurés (O7).
4. **A⁻** (§ 4) à la place de A complet. `lettre` attend un lecteur de titres. `cmp` attend `ancrage/2`.
5. **C-ic : pas avant Q-R14.** Sous sa forme actuelle, il est faux par nature (O18). C-txt et `cmp` récit/figure viennent
   après `ancrage/2` et Q-R6.
6. **B1** en dernier, avec un vérificateur indépendant (O15). **B+** est une question pour la propriétaire (Q-R0 et
   Q-R8 corrigée), non un refus de principe.

---

## 7. Verdicts

| architecture | verdict | conditions |
|---|---|---|
| **D** | **recevable sous conditions** | O1 (S0 et X0-titre) ; O5 (C4-notice fermé ou garanti hors contrat, X1 corrigé) ; O2 (récit rapporté : traité ou déclaré hors garantie) ; O6 (énoncé et tests de R-PROJ) ; O7 (trois lots) ; O8 |
| **A** | **recevable sous conditions, réduite d'abord à A⁻** | O10 (`designe` sous hypothèse d'usage) ; O11 (normalisation spécifiée, X-norm hors banc) ; S3′ (processus séparé) ; `cmp` seulement après O12 et O19 ; `lettre` seulement avec un lecteur de titres (H8) ; O13 pour la clôture des mentions |
| **B** | **B1 recevable comme expérience, sous conditions ; B2 à rejeter ; B+ à décider** | O14 (après S0) ; O15 (vérificateur indépendant, hypothèse de restriction nommée) ; barème fixé avant (O16) ; X6 avec un arrêt sur la borne basse (O30) |
| **C** | **C-ic à rejeter sous sa forme actuelle ; C-txt recevable sous conditions** | O18 (monde `iconographie` distinct, ou C-ic traité comme C-txt) ; O19 (aspect et valeur complète du noyau) ; O20 (relation fonctionnelle) ; Q-R6, licences ; C-txt reste `connaissance_non_attestee` (F-1, F-21) |

**Ce qui reste vrai de l'étude quoi qu'il arrive :**
- E1, E2 et 41D2651 sont des défauts du lecteur et du protocole, pas du noyau. Ils doivent être réglés avant toute mesure
  d'architecture.
- Aucun gain de rappel en figure n'est à attendre ni à accepter de A, B ou C (§ 0.1).
- La main retenue donne `accompli_non_etabli`, non une réfutation. Tirer F du récit est un transfert (§ 0.4, CM1).
- N n'est pas une espèce de K (S1, CM1). Il n'y a ni inertie ni négation par l'échec dans le récit (CM5). Une valeur
  par variante est assortie de l'hypothèse d'inventaire (CM6).
- `partie_de_recit` n'est pas une subsomption (CM11, F-25, I11). Aucune notation hors index (F-29).
- B en mode libre refait F3. Une base N rédigée par des agents reste non attestée.
- La séparation des canaux, avec une mesure de figure qui ne lit que `sortie_fig`, est juste et doit être gardée.
  C'est sa **réalisation** (S0, S3′, S4) qui manque, non son principe.
