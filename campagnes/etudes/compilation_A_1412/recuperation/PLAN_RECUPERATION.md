# Récupérer des `compilee` fidèles après les corrections conservatrices : plan argumenté (chantier A, 14/12)

Rôle : architecte formel (formal-architect). C'est un plan, pas une implémentation. Aucun fichier du dépôt n'a été modifié,
rien n'a été recompilé et le K Iconclass n'a pas été chargé. Les décisions de la propriétaire sont formulées avec leurs
options au § 6. Je n'en prends aucune.

**Demande.** La propriétaire veut regagner des `compilee` fidèles (Q_s ⊑ Φ), pas seulement de l'abstention en plus.
Les corrections C1 à C13 retirent des conclusions. Ce plan dit, pour chaque famille déclassée :
- ce qui est récupérable dans le langage actuel ;
- ce qui demande une extension, et laquelle ;
- ce qui doit rester `partielle` ;
- dans quel ordre récupérer, et comment mesurer que la récupération est fidèle.

Notations : celles de `fondements/TYPOLOGIE.md` § 1 (Φ, R(L), ⊑, les sortes (a), (b), (c) de § 1.4), et les pertes P1 à
P17. G1 à G5 sont les garanties de `docs/NOYAU_0_4.md` :
- G1 : une preuve sans hypothèse de connaissance n'emploie que des faits certains ;
- G2 : un fait non certain laisse son hypothèse ;
- G3 : une négation possible ne réfute rien ;
- G4 : aucune preuve ne réunit des hypothèses incompatibles ;
- G5 : le vérificateur.

Tranche 2 (§ 6 du même document) : `nom` est un atome d'identité, il y a des désignations supposées, et INV-K5, INC-5 et
INC-6 s'appliquent.

---

## 0. Sources, écarts, et ce que valent les chiffres

- **Passages C1 à C9** : `docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md` § 5 (worktree `oedipamaas-compil-wt`, 05fe45f).
  C'est la mesure officielle, par langue, en unités qui portent la raison.
- **R1 à R5 et C10 à C13** : en cours d'implémentation, pas encore mesurés. Les effectifs donnés ici sont **les estimations
  de la revue** (`auditeur_c1c9/RAPPORT.txt`). Ils sont à remplacer par la mesure de l'implémenteur.
- **Les `partielle` antérieures** : je les ai comptées sur l'index de la base, `/home/user/donnees/base/requetes_index.pl`.
  C'est l'index « avant », identique octet pour octet à celui du code 3cddcfc (§ 5 du document). On y compte
  46 695 `partielle` et 16 087 `non_prise_en_charge`. Scripts et sorties : `mesures/raisons.pl`, `raisons2.pl` →
  `raisons.tsv`, `raisons2.tsv`. Une unité **à raison seule** n'a qu'une raison bloquante (les notes `lemme_corrige` et
  `gerondif_non_reecrit` ne comptent pas). C'est la **borne supérieure** de ce qu'une famille rend à elle seule.
- **Caractérisation des constructions** : par `resultats/par_notation.tsv`, celui de l'inventaire. Ce sont des échantillons
  ciblés de 6 à 8 unités par raison, et des décomptes lexicaux (`mesures/*.py`, lus avec `python3 -I`, aucune écriture
  hors de ce dossier). Les sous-décomptes marqués « ≈ » sont des **indications**, pas des mesures de fonction.
- **Écart 1.** La demande annonçait dans `resultats/` « les index avant et après C1–C9, décomptes par raison ». Ce dossier
  n'a que la mesure de l'inventaire (avant). L'index « après » n'est pas sous `/home/user/donnees/`, et je n'ai lu aucun
  brouillon d'autre agent. La ventilation de C1 par sous-critère (a) à (e) et celle de C9 par motif (i) à (iii) **sur
  l'état après** ne sont donc pas disponibles. Le § 4.1 demande de les produire.
- **Écart 2.** `REVISION_FONDEMENTS.md` (§ 2, en tête) range parmi les arbitrages toute « règle qui **ajoute** des
  conclusions ». Toute récupération en ajoute (`partielle` → `compilee`). Il faut donc une décision de principe de la
  propriétaire sur les règles de récupération (D-R0, § 6), en plus des arbitrages A1 à A8.

---

## 1. Lemmes de sûreté employés par le plan

Ces lemmes portent sur les requêtes du fragment (∃, ∧, ∨, atomes, `meme`, `distincts`, `nombre`) et sur la relation ⊑ de
`NOYAU.md` § 8. Chacun se vérifie par l'homomorphisme du graphe canonique.

- **L1 (conjonction).** Q ∧ P ⊑ Q, pour tout P bien formé, lié ou non, si les variables de P sont neuves ou partagées.
  *Conséquence.* Ajouter un conjoint ne crée jamais d'affaiblissement. Si Q ⊑ Φ, alors Q ∧ P ⊑ Φ : c'est un
  renforcement, de sorte (a).
- **L2 (fusion de variables).** Q[y := x] ⊑ Q. Un homomorphisme de Q[y := x] en donne un de Q, qui envoie x et y sur la
  même image.
  *Conséquence.* « X as Y » sur une seule variable est plus fort que les deux variables séparées.
- **L3 (rencontre, S4).** Soit R(L) = {Φ₁, …, Φₖ} et des Q_j avec Q_j ⊑ Φ_j. Alors ∧ⱼ Q_j, aux variables renommées à
  part, est ⊑ Φ_j pour tout j.
  *Cas particulier.* Si R(L) ⊆ {énumération, alternative, coprésence, paire}, la conjonction avec `distincts` est
  ⊑ toutes ces lectures, car A ∧ B ∧ x≠y ⊑ A ∧ B ⊑ A ∨ B.
  *Limite.* L3 ne vaut que si **aucune** lecture admissible n'est la possession, le thème, l'objet composé, « as »,
  l'ellipse ou une relation. Ces lectures ne sont pas impliquées par une conjonction sans relation.
- **L4 (inter-langues).** Si Q_en ⊑ Φ **ou** Q_fr ⊑ Φ, alors Q_en ∧ Q_fr ⊑ Φ (L1). Le lemme demande qu'**au moins
  une** des deux compilations soit fidèle. C9 dit seulement « au moins une est infidèle ». Ces deux énoncés ne sont pas
  le complément l'un de l'autre.
- **L5 (renforcement et nécessaire, S3).** Un conjoint ajouté par L1 ou L3 ne doit jamais passer dans Q_n. Sinon une
  réfutation de N par Q_n devient fausse (CE22). Tout renforcement dépend donc de A7.
- **L6 (les détecteurs ne prouvent rien).** Le silence de C1 à C13 n'établit pas Q_s ⊑ Φ : les détecteurs ne font que
  retirer. Une compilation récupérée doit tirer sa fidélité **d'une règle prouvée** pour la construction (niveau 2 ou 4
  de TYPOLOGIE § 5.1). Elle passe en plus **tous** les détecteurs, qui ne l'ont jamais examinée tant qu'elle était
  `partielle` (invariant du § 1 des corrections).
- **L7 (contrôle mécanique de non-régression).** Pour une récupération par renforcement (L1, L2, L3), Q_new ⊑ Q_old se
  décide par `inclusion.pl`. Cela garantit que la récupération ne retire rien de ce que l'ancienne requête exigeait.
  Cela ne prouve pas Q_new ⊑ Φ.
  *Exceptions déclarées.* La lecture d'un nom comme `nom` au lieu de `type` (P15). L'abandon d'un renvoi, où la requête
  ne change pas.

---

## 2. Les familles déclassées : effectifs et construction (travail 1)

### 2.1 Les corrections conservatrices (passages `compilee` → `partielle` ou `non_prise_en_charge`)

| raison | en | fr | construction que la définition exprime | source de l'effectif |
|---|---|---|---|---|
| C1 `coordination_non_resolue` | 378 | 547 | coordination dont la fonction n'est pas reconnue : énumération ou variante sans indice positif ; coprésence (noms propres) ; possession ; « with » ; « as » ; numéral ; portée de « or » ; paire lexicalisée (objet composé) ; thème ; apposition | doc § 5 |
| R3 (C1 i) ellipse | ≈ 7 | ≈ 12 | complément partagé élidé (« tools and implements of pharmacist ») | revue |
| R4 (C1 ii) autre langue | 0 | 2 | paire lexicalisée vue dans l'autre langue (« chat et souris ») | revue |
| C2 `non_couvert`, `aspect_non_lu` | 356 | 295 | mot non couvert : numéral (quantification), adverbe (manière, lieu), étiquette fausse (INTJ, X : « Christ »), nom propre, titre cité | doc § 5 |
| R1 (C2 a) titre cité | 2 | 2 | titre ou métalangage contre contenu | revue |
| C12 mots restrictifs | ≈ 10 | ? | quantification exclusive ou universelle (only, alone, sole), dualité (both, two) | revue |
| C3 `sujet_du_genre_non_representable` | 198 | 198 | genre de l'œuvre **et son sujet** (« 'portraits' of Christ ») | doc § 5 |
| C4 `difference_non_lue` | 1 027 | 154 | subdivision d'une notation à nom : la différence spécifique (« Cadmus founding Thebes ») | doc § 5 |
| C5 `contexte_coupe` | 34 | 71 | contexte avant « : » (« Christ and his twelve apostles: calling… ») | doc § 5 |
| C13 (C5 étendue) | ≥ 1 | ? | contexte modifié (« the Olympian gods together: … ») | revue |
| C6 `exclusion_non_representee`, `residuel_non_represente` | 88 | 94 | exclusion (« not in biblical context ») ; classe résiduelle « (other) » | doc § 5 |
| C7 `reference_textuelle` (non prise en charge) | 7 | 7 | rubrique textuelle (« Judges 6-12 ») | doc § 5 |
| C8 `collision_de_soeurs` | 28 | 37 | aucune construction propre : un détecteur d'une différence perdue (P14, P1) | doc § 5 |
| C9 `divergence_des_langues` | 646 | 646 | aucune construction propre : un détecteur. Ventilation indicative **avant C1–C7**, sur 989 paires toutes deux `compilee` (`mesures/c9_indicatif.txt`) : nombre de variables seul 541 ; relation d'un côté et nombre de variables 372 ; `ou`/`et` 74. Il y a plus de variables en fr dans 653 paires : le français décompose les composés que l'anglais lexicalise (« musical box ») | doc § 5 ; mesure indicative |
| C10 `possessif_non_lie` | ≈ 210 (deux langues) | | possession, parenté (« tuer son père ») | revue |
| C11 `groupe_lu_comme_union` | ≥ 2 | ≥ 2 | groupe désigné (« Fourteen Holy Helpers », « Seven Sages ») | revue |
| R2 (C2 b), R5 | 0 | 0 | aucune famille | revue |

Population soumise à C1 (unions de classe `compilee` avant C1 ; `mesures/population_c1.txt`) : 682 en, 907 fr.
- sans contre-indice lexical ni noms propres seuls : 585 en, 770 fr ;
- noms et types mêlés (apposition probable) : 134 en, 186 fr ;
- possessif : 48 en, 50 fr ; « with », « avec » : 20 en, 29 fr ; numéral : 20 en, 28 fr ;
- « as », « en », « comme » : 3 en, 29 fr ; « or », « ou » : 20 en, 38 fr ; noms propres seuls : 22 en, 20 fr.

Il s'ensuit que la majorité des unités que C1 déclasse le sont **faute d'indice positif**, pas par un contre-indice.
Elles sont souvent de vraies énumérations, donc de l'abstention abusive possible, et c'est la plus grande réserve
récupérable de C1. Cette inférence reste à confirmer par la ventilation demandée au § 4.1.

### 2.2 Les `partielle` antérieures (index avant ; « portées » : unités qui portent la raison ; « seules » : raison unique)

| raison | portées en | portées fr | seules en | seules fr | construction (échantillon ciblé) |
|---|---|---|---|---|---|
| `aspect_non_lie_a_la_personne` | 12 167 | 12 231 | 5 756 | 5 859 | l'aspect d'un gabarit de personne (« - birth », « - love-affairs », « - portrait of male saint ») ou une queue « ~ » (contexte : « barricades ~ riot ») non reliée à la personne ou à la tête. Seules par type : récit 2 412 / 2 476, individu 2 097 / 1 677, classe 795 / 872, scène 452 / 834 |
| `non_lie` | 12 963 | 12 211 | 3 143 | 3 136 | graphe de lecture non connexe : composé nominal (« wine production »), complément prépositionnel non rattaché (« au berceau de Marie »), relative, coordination de scène. Une relation ou un rôle est perdu (P3, P5) |
| `personne_heritee_non_liee` | 4 565 | 3 823 | 547 | 542 | la personne du récit, héritée et non reliée (« birth of Ishmael » sous Abraham) |
| `parenthese_non_lue` | 2 137 | 2 367 | 1 128 | 1 227 | parenthèse classée « facultatif plein » : qualificatif ou facultatif (« (sur la porte) », « (écrivant ou lisant) ») ; **renvoi biblique mal classé** (« (Genesis 13) ») : 79 en, 86 fr parmi les unités seules (`mesures/parentheses_renvois.txt`, liste fermée des livres de C7) |
| `non_couvert` | 2 514 | 1 535 | 1 037 | 387 | composé ou lemme (« firemen », « back-bend »), contraste « vs. », adjectif composé, mots d'un segment écarté |
| `evenement_sans_participant` | 2 206 | 1 614 | 96 | 80 | verbe nu (« sowing », « chuchoter ») : l'événement **n'a pas** de participant dans le libellé ; ou un participant perdu (« giving an 'ex voto' ») |
| `metalangage` | 1 205 | 1 190 | 151 | 166 | « other », « autres » : la classe résiduelle (même construction que C6 `residuel`) |
| `nom_sans_traduction` | 0 | 1 561 | 0 | 1 494 | notation à nom en français : la clé du nom n'a pas de forme française (95 : 812, 83 : 263…). C'est la population française de C4 : sur 1 027 subdivisions anglaises de C4, 894 sont `partielle` en français par cette raison (`mesures/c4.py`) |
| `genre_du_gabarit_incompatible` | 381 | 360 | 381 | 293 | gabarit de chose (« plants and herbs: groundsel ») dont K ne relie pas le nom au genre du gabarit : 223 en, 196 fr sans aspect ; les autres ont un aspect ou un suffixe (`mesures/gabarits.txt`) |
| `pluralite`, `gerondif_reecrit`, `aspect_non_lu` | 41 + 181 + 2 | 61 + 0 + 2 | 3 + 2 + 2 | 18 + 0 + 2 | faibles effectifs, hors plan |

Combinaisons les plus fréquentes (`raisons2.tsv`) : aspect + non_lie (3 504 en, 4 179 fr) ; non_lie + personne_heritee
(1 652, 1 311) ; evenement_sans_participant + non_lie (685, 695). Une unité ne redevient `compilee` que si **toutes**
ses familles sont récupérées.

Les aspects sont concentrés sur une table fermée (`mesures/aspects_top60.txt`). Parmi les unités seules, **34
libellés d'aspect couvrent 80 % des 5 756 unités en**, et 38 libellés couvrent 80 % des fr. Ma classification
indicative des aspects fréquents (en / fr) :
- **(E)** un événement ou un état dont la personne est participante : birth, death, triumph, love-affairs, veneration,
  penitence, temptation, conversion, stigmatization, apotheosis, relics, maltreatment of corpse, Schutzmantel… ;
  ≈ 2 470 / ≈ 2 475 ;
- **(R)** un rôle (« as founder of Order ») : 117 / 109 ;
- **(Pd)** une période (« early life ») : ≈ 325 / ≈ 152 ;
- **(T)** un thème (« fabulous, clearly legendary extensions », « aggressive relationships », « most important
  deeds », « attributes », « post-mortem occurrences ») : ≈ 877 / ≈ 1 100 ;
- **(Po)** un portrait : 385 / 380 ;
- **(G)** un groupe (« represented in a group ») : 174 / 161 ;
- **(Cx)** un contexte (une religion, « ornament », « military service ») : ≈ 400 / ≈ 340.

### 2.3 Les `non_prise_en_charge` par conception, récupérables par une table

`lettres_doublees` : 4 782 en, 4 777 fr. Il y a 77 sections ; 11HH (saintes nommées) en fait 2 005 à elle seule, puis
31AA 617, 25FF 304 (`mesures/lettres_doublees_en.txt`). Le trait de la section (féminin, fabuleux…) n'est pas dans le
libellé (`requetes_iconclass.pl`, l. 132). `PLAN_V1.md` C8.3 prévoit déjà « le trait déclencheur exigé ». Les autres
`non_prise_en_charge` (rubrique, gabarit à remplir, clés, modal, négatif) sont hors du champ de ce plan.

---

## 3. Représentabilité, famille par famille (travail 2)

Les colonnes du tableau :
- **(a)** une compilation candidate dans le langage actuel, avec sa relation à Φ ;
- **(b)** l'extension minimale, son coût de sûreté, et la décision qu'elle demande ;
- **(c)** la part intrinsèquement ambiguë ou non représentable, qui reste `partielle`.

« Perte du compilateur » : R(L) a une seule lecture après les sources (TYPOLOGIE § 6), et la requête ne l'implique pas.
« Ambiguïté intrinsèque » : il reste plusieurs lectures (|V(p)| ≥ 2).

### 3.1 Familles récupérables dans le langage actuel (compilateur seul, en Prolog ; le noyau n'est pas touché)

| famille | (a) compilation candidate, et preuve | perte du compilateur ou ambiguïté | dépend de |
|---|---|---|---|
| **F1 renvois entre parenthèses** (parenthese_non_lue ⊃ renvoi biblique : 79 en, 86 fr seules) | Q inchangée. Le renvoi est hors définition (FONDEMENTS § 3.3, déjà décidé), donc Q ≡ Φ si le reste l'est. Critère : chaque parenthèse est entièrement « livre de `fidelite:livres/1` + numéros » | perte du compilateur (mauvais classement en facultatif) | D-R0 seulement |
| **F2 événement sans participant** (96 en, 80 fr seules) | `evenement(e, sow)` ≡ « sowing ». La raison n'est fondée que si un mot du libellé n'est pas un participant couvert. Garde affinée : tous les mots couverts, au sens strict de C2 et R1, et aucun nom dans le libellé | perte du compilateur (garde trop large). « giving an 'ex voto' » reste `partielle` | D-R0 |
| **F3 personne héritée non liée** (547 en, 542 fr seules) | Q_s = partie du libellé ∧ `nom(p, [X])`, sans lien. Par L1, Q_s ⊑ Φ dès que la partie du libellé est fidèle ; c'est un renforcement (sorte (a)). Q_n = partie du libellé seule. Le lien, quand il est connu (« battles of Alexander »), est un `meme` avec le nom du libellé, et c'est aussi L2 | ni perte ni ambiguïté : **abstention abusive pour le positif** (Q_s ⊑ Φ). Le seul risque est Q_n | **A7**, A2 (statut `renforcee`), D-R0 |
| **F4 parenthèse facultative ou qualificative** (parenthese_non_lue hors renvois : ≈ 1 049 en, ≈ 1 141 fr seules) | Lire la parenthèse **et l'exiger, rattachée à son ancre**. Elle est soit facultative (alors Q ⊑ Φ par L1), soit restrictive (alors Q ≡ Φ). Q_n l'exclut. Exemple : « auvent (sur la porte) » → `et([type(a,auvent), type(p,porte), relation(a,sur,p)])` | perte du compilateur. L'ancre de la parenthèse peut être ambiguë (portée) ; dans ce cas, prendre la rencontre des rattachements (L3) ou laisser `partielle` | **A7**, A2, D-R0 |
| **F5 gabarit de chose : genre incompatible** (223 en, 196 fr seules, sans aspect) | `et([type(x, groundsel), type(x, plant)])`. Le genre du gabarit sélectionne le sens, et Q ≡ Φ. Le rappel attend que K relie le nom au genre (chantier B), mais la fidélité n'en dépend pas | ce n'est pas une construction : **K** manque du lien (L6). L'abstention vient de K | D-R0 ; chantier B pour le rappel |
| **F6 étiquettes fausses** (C2 : « Christ » INTJ, X…) | corriger l'étiquette (`analyse_corrigee`) ; la couverture redevient effective | perte du compilateur (l'analyseur) | D-R0 |
| **F7 aspects des gabarits de personne, (E) et (R)** (≈ 2 470 + 117 en ; ≈ 2 475 + 109 fr, unités seules) | une **table fermée, écrite à la main**, une entrée par libellé d'aspect et par langue, chacune avec sa Φ et sa forme. Exemple pour « (story of) Laius - birth » : `et([nom(p,['LAIUS']), type(b,birth), relation(b,of,p)])`. Pour « as founder of Order » : `et([nom(p,[…]), type(p,founder), relation(p,of,o), type(o,order)])`, par L2. Pour la protection sous le manteau : `evenement(e,protect)`, `role(e,agent,p)`, `role(e,patient,d)`, `role(e,instrument,c)`, `type(c,cloak)`. La relation littérale « of » ne fait pas entrer d'ambiguïté dans Q : celle du « of » d'un texte est un point lexical du texte, supervalué comme d'habitude | perte du compilateur (l'aspect n'est pas relié). Le choix rôle ou relation se prouve entrée par entrée | D-R0, A1, A2 (famille par **règle** = entrée de table) ; **pas A4** si l'aspect est compilé en entier |
| **F8 aspect « groupe »** (174 en, 161 fr) | `et([nom(p,[X]), type(a,saint), type(b,saint), distincts(p,a), distincts(p,b), distincts(a,b)])`. C'est « au moins trois », donc Q ⊑ Φ si « group » veut dire au moins trois. Le seuil est une thèse à écrire dans l'entrée de table | perte du compilateur ; seuil à qualifier | D-R0, A1 ; tranche 2 : `distincts` entre noms donne `distinction_supposee` |
| **F9 subdivisions d'une notation à nom** (C4 : 1 027 en, 154 fr ; `nom_sans_traduction` : 1 494 fr ; 11HH : 2 005 en et 2 005 fr, `non_prise_en_charge`) | lire la clé de la parenthèse comme `nom`, une clé neutre quant à la langue, ce qui corrige P15 ; puis lire le libellé de la subdivision selon son type (scène, classe ou aspect par F7), lié à la personne. Exemple : 95A(CADMUS)3 → `et([nom(c,['CADMUS']), evenement(e,found), role(e,agent,c), type(t,city), nom(t,['THEBES']), role(e,patient,t)])`. Pour 11HH(NOM), « féminin » est redondant modulo K pour une sainte nommée (sorte (b)) ; il vaut mieux l'exiger (L1) | perte du compilateur (P14 et P15). **C4 et P15 se corrigent ensemble** (TYPOLOGIE § 7), sinon la présence du héros suffit | D-R0, **A4** (pour les subdivisions dont le libellé n'a pas de différence lisible), tranche 2 P-1 (désignations en français ; avant cela, la certification se fait sous `designation_supposee`) |
| **F10 possession** (C10 : ≈ 210 ; C1 possessif : population 48 en, 50 fr) | `et([nom(x,[M]), type(y,child), relation(y, R_poss, x)])`. Pour 42B541 : `et([evenement(e,tuer), role(e,agent,x), role(e,patient,y), type(y,père), relation(y,R_poss,x)])`. R_poss ≡ Φ | perte du compilateur. Exception : un sens non littéral (24C216 'Planetenkinder') reste `partielle` jusqu'à ce que K ait le concept (L6) | A1 ; **le lecteur** (I04 : un possessif ne donne aujourd'hui aucune relation) et la table des relations (décision 35) : R_poss doit être la même relation dans le graphe du texte et dans la requête ; c'est une décision de forme |
| **F11 « X as Y »** (C1 « as/comme/en » : 3 en, 29 fr ; série 11D32xx) | `et([nom(x,['CHRIST']), type(x,woman)])`, par L2. Q ≡ Φ pour l'apparence. Pour un groupe (« Trinity as three persons ») : `relation(t, as, p)` et `nombre(p,3)` | perte du compilateur. « X as symbol of Y » : L9, non pris en charge | A1 |
| **F12 coprésence, énumération non reconnue, paire** (C1 hors possession, thème et objet : majorité des 378 en et 547 fr) | règle de **rencontre** (L3) : `et([type(x,T1), type(y,T2), distincts(x,y)])` ⊑ énumération, coprésence et paire. Pour des noms propres : `nom` × 2 et `distincts`. Garder l'union seulement avec (d1) ou (d2) | **ambiguïté intrinsèque** entre énumération et paire (11Q73213), que L3 traite. La conjonction n'est pas fidèle si une lecture admissible est le thème, la possession, l'objet composé ou l'ellipse : ces cas doivent être exclus par des critères écrits, sinon l'unité reste `partielle` | **A3**, (d3), A6 (sources : autre langue, mots-clés, enfants pour exclure le thème), A1 |
| **F13 ellipse** (R3 : ≈ 19) | distribuer le complément partagé : `ou([et([type(x,tool), type(p,pharmacist), relation(x,of,p)]), et([type(x,implement), …])])`, ou sa rencontre (L3) si la fonction n'est pas reconnue | perte du compilateur si la reconstruction est unique ; sinon rencontre, ou `partielle` | A1, A3 |
| **F14 numéraux** (C2 NUM ; C11 groupes ; C12 « both », « two ») | « au moins k » s'écrit par k variables deux à deux `distincts`, ce qui est ⊑ « k figurés ». Le nombre dit s'écrit `nombre(x,k)`. Un groupe désigné s'écrit `nom(g,['FOURTEEN HOLY HELPERS'])` si K a l'individu-groupe (sorte (b)), sinon la conjonction des membres avec `distincts` | perte du compilateur. « exactement k » n'est pas représentable (L8). Un ensemble canonique (« the four evangelists ») est ⊑ modulo K (sorte (b)) | A1 ; K (individus-groupes) ; corriger la donnée 98B(SEVEN SAGES) à la source |
| **F15 lecture des scènes** (non_lie : 3 143 en, 3 136 fr seules ; non_couvert : 1 037 / 387 ; combinaisons) | des règles de grammaire des libellés, par construction : complément prépositionnel → `relation` ; relative → `role` ou `meme` ; composé nominal → `type` lexicalisé (K) ou relation ; « vs. » → coprésence et `distincts` | perte du compilateur et du lecteur, le plus souvent. Les rattachements ambigus (portée) sont une ambiguïté intrinsèque, à traiter par rencontre ou `partielle` | A1 par construction ; K (composés) |

### 3.2 Familles qui demandent une extension (b)

| famille | ce qui manque | extension minimale | coût pour la sûreté | décision |
|---|---|---|---|---|
| **F16 genre et sujet** (C3 : 198 et 198 ; aspects « portrait » : 385 en, 380 fr) | un lien entre l'œuvre et un référent (L3) ; `genre/1` est d'arité 0 | **E2a** : un atome `sujet(X)` (« X est le sujet principal de l'œuvre », FONDEMENTS § 4.3 et § 4.5). Q = `et([genre(portrait), sujet(x), nom(x,['CHRIST'])])` ≡ Φ | nouvel atome : `requetes.pl`, `satisfaction.pl`, `verificateur.pl` (G5), `inclusion.pl` (transmission de la négation à prouver), interpréteur de référence et oracle, protocole JSON. Appuis : positif, un pont dont le sujet est l'œuvre et dont le complément est dans σ(X) ; négatif, le sujet nié. G1 à G4 inchangés dans leur forme ; il faut des tests de l'oracle. Coût **moyen à élevé** (noyau, vérificateur, oracle : revue Opus ciblée) | **oui** (langage) |
| **F17 exclusions, résiduel, « other », « (in general) »** (C6 : 88 en, 94 fr ; metalangage : 151 / 166 seules, 1 205 / 1 190 portées) | la négation, ou le défaut en monde fermé (L4) | **E2b** : une nature d'hypothèse `defaut(exclusion(C))` ou `defaut(residuel(N))` (FONDEMENTS § 4.4 « énoncés comme tels »). Q_s = la partie positive ; la conclusion vaut au mieux `etablie_sous_hypotheses`. Nouvelle incompatibilité INC-7 : le défaut est incompatible avec l'établissement **positif**, dans le graphe, du contexte exclu ou de la requête d'une sœur nommée sur la même classe. Ce n'est pas une négation par échec, car le défaut est supposé et cité, jamais conclu | liste fermée des natures (NOYAU_0_4 § 2) et des incompatibilités (G4) étendues ; le vérificateur recalcule INC-7 (G5). G1 : une preuve avec un défaut n'est jamais sans hypothèse. G3 inchangé : un défaut ne réfute rien. Coût **moyen** (noyau, vérificateur). *Variante* : la négation propositionnelle gardée du langage de référence (§ 1.8, paraconsistante), appuyée seulement par une négation explicite du texte. Elle est fidèle, mais son rappel est presque nul | **oui** (FONDEMENTS § 4.4, liste fermée) ; « (in general) » : permission ou défaut |
| **F18 contexte et thème** (C5 : 34 / 71 ; C13 ; aspects (Cx) : ≈ 400 / ≈ 340 ; « ~ » en classe et en scène, seules : 795 + 452 en, 872 + 834 fr ; aspects (T) : ≈ 877 / ≈ 1 100 ; C7 : 7 / 7 ; thème de C1 ; période (Pd)) | un atome « au sujet de » ou de situation (L1, L2). Le langage de référence a `dans` et les situations ; le noyau ne les a pas | trois voies : **(i) A5(b)**, la clôture par les descendants au codage, en Prolog dans `codage.pl` (le noyau n'est pas touché). Elle est sûre si le lien hiérarchique est une inclusion (FONDEMENTS § 3.4, héritage typé). **(ii) R-ctx**, une règle déclarée « coprésence ⇒ contexte » (sorte (c)) pour « X ~ Y » et « contexte : termes ». La Q_s actuelle des « ~ » en classe et en scène est **déjà** la coprésence non liée : la règle ne change que le statut, et elle demande une qualification par entrée. **(iii)** un atome de situation dans le noyau : coût élevé, non recommandé | (i) aucun pour le noyau ; une preuve du parent qui cite celle de l'enfant (sortie). (ii) aucun pour le noyau ; risque empirique (une thèse sur l'usage d'Iconclass), à borner au banc. (iii) élevé | **oui** : A5 ; R-ctx (nouvelle, § 6) |
| **F19 divergence des langues** (C9 : 646 et 646) et collisions (C8 : 28 / 37) | aucune construction : une compilation au moins est infidèle | (i) corriger la construction de chaque côté (F7 à F15) ; (ii) lexicaliser les composés français dans K (chantier B), cause dominante (plus de variables en fr) ; (iii) **rencontre inter-langues** (L4), au codage, chaque requête évaluée dans sa langue, LQ ≠ LT étant permis par NOYAU 0.4 ; (iv) adjudication au banc | (iii) : aucun pour le noyau ; règle de codage ; sûre seulement si l'une des deux est fidèle (L4) | (iii) : **oui** (A6 et A3) ; (i), (ii) : non |

### 3.3 Ce qui reste `partielle` (c)

| part | pourquoi |
|---|---|
| C12 « only », « alone », « sole », « single » | quantification exclusive (L8) ou exclusion (« Mary alone » = sans enfant, L4). « exactement » et « seul » n'existent que dans le langage de référence, et ne s'appuient que sur un énoncé explicite du texte |
| sens non littéral hors de K (24C216 'Planetenkinder', 11G1 « choirs ») | L6 : récupérable par K (le concept), jamais par la compilation |
| réciprocité, rôles absents (« embracing », « dispute between ») | L5 ; une thèse lexicale à attester, sinon `partielle` |
| symbole, allégorie | L9 ; déjà `non_prise_en_charge` |
| ambiguïté intrinsèque dont une lecture n'est pas représentable (thème contre énumération, sans source qui tranche) | S4 : la rencontre n'est pas représentable |
| aspects (T) et (Pd) sans R-ctx ni A5 | L1 |

---

## 4. Ordre de récupération (travail 3)

### 4.1 Vague 0 : les préalables (aucune `compilee` gagnée)

1. **D-R0** (§ 6) : le principe des règles de récupération.
2. **A7, option (b), comme invariant écrit** : aucune réfutation par Q_n tant que Q_n n'est pas compilée à part. C'est
   la condition de tout renforcement (L5 ; F3, F4, F8, F12).
3. **L'instrumentation, sans effet sémantique** :
   - chaque raison porte le sous-critère qui l'a déclenchée (C1 (a)…(e), R3, R4 ; C9 (i), (ii), (iii)) ;
   - chaque `compilee` récupérée porte une note `recuperee(Regle)`. Une note ne rend pas la compilation partielle
     (`analyse_corrigee:note/1`), et elle permet la qualification par construction × règle × langue (A2) ;
   - les mesures du § 2 sont refaites sur l'index après C1 à C13.
4. **La partition de développement du banc indépendant** (`PROTOCOLE_BANC.md`), avec ses strates étendues (§ 5.2).
   Elle doit être construite et adjugée **avant** la première règle de récupération, pour que la mesure ne puisse pas
   être ajustée.
5. Le gel A8 reste en vigueur.

### 4.2 Les vagues

Le gain est une **borne supérieure** : le nombre d'unités à raison seule. Le gain réel est plus bas, parce que les
détecteurs C1 à C13 s'appliquent aux unités récupérées (L6), et parce que seules les unités jugées fidèles au banc
comptent.

| vague | familles | gain borné (en / fr) | risque | dépend de | tests à écrire d'abord (par un autre agent que l'implémenteur) |
|---|---|---|---|---|---|
| **V1** | F1 renvois, F2 événement nu, F6 étiquettes, F5 genre du gabarit | ≈ 400 / ≈ 360 | faible : Q inchangée (F1, F2) ou Q ≡ Φ par une sélection de sens (F5) | D-R0 | F1 : 71C115 « Abraham and Lot separating (Genesis 13) » doit garder sa scène, et le livre ne doit pas devenir un `type`. F2 : témoin 47I131 « sowing » ; contre-exemple 11Q61 « giving an 'ex voto' », G_min = un don sans ex-voto, qui ne doit pas établir. F5 : 25G4(GROUNDSEL), G_min = un séneçon non plante (s'il existe un tel sens) ; témoin : séneçon et plante |
| **V2** | F3 personne héritée, F4 parenthèses lues | ≈ 1 600 / ≈ 1 680 | faible pour le positif (L1). Le risque porte sur Q_n (A7) et sur le rattachement de la parenthèse | **A7**, A2, D-R0 | contre-exemples de type CE22 : un texte qui nie la personne héritée (« sans Abraham ») ou le contenu de la parenthèse ne doit produire **aucune** réfutation de N. Contrôle L7 : Q_new ⊑ Q_old par `inclusion.pl` sur toutes les unités récupérées. Témoins : 71C11941 « birth of Ishmael » ; 41A352 « auvent (sur la porte) » |
| **V3** | F7 table des aspects (E), (R) ; F8 groupe ; F9 subdivisions et clés de nom (C4, `nom_sans_traduction`, 11HH, avec P15) | ≈ 2 760 + 1 027 + 2 005 / ≈ 2 745 + 154 + 1 494 + 2 005 ; **la plus grande réserve** | moyen, concentré dans une table relisible : 34 à 38 entrées par langue pour 80 %. P14 et P15 se corrigent ensemble | D-R0, A1, A2 ; **A4** pour les subdivisions sans différence lisible ; tranche 2 P-1 | CE10, CE11 (Cadmus seul ne doit établir ni 95A(CADMUS)3 ni 95A(CADMUS)21). Pour chaque entrée de table, un G_min : la personne et l'aspect, non reliés (Laius présent, la naissance d'un autre), qui ne doit pas établir, et un G_full témoin. C8 sur les sœurs récupérées (les différences doivent rester distinctes). **Double écriture de la table** : un agent écrit Φ et la forme, un autre vérifie, sans voir la sortie du moteur |
| **V4** | F10 possession, F11 « as », F12 rencontre, F13 ellipse, F14 numéraux | ≈ 500 / ≈ 670 (C1, C10 réparti à parts égales faute de ventilation, R3, C11, C12 « both ») | moyen : la règle de rencontre repose sur l'exclusion **complète** des lectures non rencontrables (thème, objet composé, possession) | **A1, A3, (d3), A6** ; le lecteur (I04) et la relation de possession | CE1 à CE8, CE13 en T-fin et en T-statut, **non modifiés**. Témoins 41B2, 11P3152 : `compilee` sous la rencontre (renforcée), et l'on en note la perte de rappel. 11Q73213 : rencontre = paire. Contre-exemples à ajouter : 73C9 sous la rencontre (G_min = Christ, et la prière d'un moine, distincts) ne doit pas établir. Cela impose que le thème soit exclu avant toute rencontre |
| **V5** | F15 lecture des scènes, construction par construction | réserve ≈ 3 100 + 1 000 / ≈ 3 100 + 390 ; longue traîne | moyen à élevé : les erreurs de rattachement sont des erreurs de portée (P9) | A1 par construction ; K (composés) | pour chaque construction, un G_min où le rattachement est faux (« Joachim et Anne au berceau de Marie » : Anne près d'un berceau et Joachim ailleurs) |
| **V6** | F19 (composés de K, adjudication, rencontre inter-langues) | jusqu'à 646 / 646 et 28 / 37 | faible (adjudication, K) ; moyen pour (iii) | chantier B ; A6 et A3 pour (iii) | les paires adjugées de la partition de développement |
| **V7** | F18 (R-ctx ou A5), F17 (E2b), F16 (E2a) | R-ctx : ≈ 1 250 / ≈ 1 700 (« ~ » en classe et en scène, sans code nouveau) + (Cx) ; E2b : ≈ 240 / ≈ 260 unités seules ; E2a : ≈ 580 / ≈ 580 | R-ctx : empirique (une thèse) ; E2a, E2b : coût pour le noyau, le vérificateur et l'oracle | **décisions de la propriétaire** (§ 6) | R-ctx : « barricades ~ riot », G_min = barricades et une émeute dans deux scènes d'une même œuvre (une situation que la coprésence ne sépare pas : le cas qui réfute la thèse). E2b : CE19 (Daniel dans la fosse aux lions) ne doit pas établir 11I11 sans hypothèse `defaut`, et doit être incompatible (INC-7) si le contexte biblique est établi. E2a : CE16 à CE18 |

**Pourquoi cet ordre.**
- V1 et V2 ne demandent que D-R0 et A7, et leur preuve est générique (L1) : c'est le meilleur rapport entre le gain et
  le risque.
- V3 rapporte le plus. Son risque est concentré dans une table fermée et relisible, mais elle dépend de A4 et de la
  correction simultanée de P14 et P15.
- V4 dépend du plus grand nombre d'arbitrages (A1, A3, A6, (d3)) : elle vient après leur décision.
- V5 est une longue traîne de règles de grammaire.
- V7 demande des décisions sur le langage, ou une règle empirique.

V3 peut avancer en parallèle de V2, si A4 est décidée tôt.

---

## 5. Mesurer qu'une compilation récupérée est fidèle, et pas seulement `compilee` (travail 4)

### 5.1 Les contrôles mécaniques, à chaque modification (avant toute mesure au banc)

1. **Ciblage** : la différence d'index ne touche que des unités `partielle` (ou `non_prise_en_charge` pour F9, 11HH) qui
   passent à `compilee` avec `recuperee(R)`. Aucune autre ligne ne change.
2. **Détecteurs** : C1 à C13 et R1 à R5 s'appliquent aux unités récupérées (L6). Le nombre d'unités récupérées puis
   redéclassées est publié par règle.
3. **L7** : Q_new ⊑ Q_old (`inclusion.pl`) pour les règles de renforcement. Les exceptions déclarées (P15, F1) sont
   listées. Un verdict `non` ou `indetermine` bloque la règle.
4. **A7** : pour une unité `renforcee`, Q_n n'a aucun atome ajouté par la règle.
5. **Tests** : les contre-exemples (G_min) et les témoins (G_full) de la règle passent. Ils ont été écrits avant le code,
   par un autre agent, et ne s'ajustent pas. CE1 à CE22 restent en place.

### 5.2 Le banc indépendant de compilation (`fondements/PROTOCOLE_BANC.md`)

- **Les strates ajoutées** pour la récupération (détecteurs écrits sur le libellé seul) :
  - S19 aspect de gabarit de personne (par entrée de table) ;
  - S20 personne héritée ;
  - S21 parenthèse facultative ou qualificative ;
  - S22 lettres doublées ;
  - S23 « ~ » de contexte.

  La **raison de déclassement** actuelle sert de strate secondaire de tirage. Les annotateurs ne la voient pas, comme le
  statut.
- **Double annotation** de Φ (A, B), avec la source de chaque lecture écartée. **Adjudication** par un arbitre qui ne
  voit pas la requête. Les cas `indetermine` du comparateur vont à un juge de comparaison distinct. Seuil : κ ≥ 0,70
  sur la fonction, par strate.
- **La table des aspects (F7) est une règle** : chaque entrée est qualifiée comme une construction × règle × langue, sur
  les unités de S19 qui la portent.
- **Partition scellée** (75 %) : on n'en rapporte que des agrégats ; les règles ne s'ajustent jamais d'après elle.

### 5.3 Les métriques (par règle R × langue ; intervalles de Clopper-Pearson)

| métrique | définition | rôle |
|---|---|---|
| **récupération non sûre** | #{u ∈ Rec_R ∩ Banc : ∃j ¬(Q_s ⊑ Φ_j)} / #(Rec_R ∩ Banc) ; borne supérieure à 95 % | **critère d'acceptation de la règle** : ≤ b (5 % en développement, 1 % en production : seuils proposés, à décider) |
| récupération fidèle | 1 − la précédente ; ventilée en `equivalente` / `renforcee` | la qualité du gain |
| gain fidèle estimé | #Rec_R × (taux fidèle observé) ; borne inférieure à 95 % | le gain en **capacité**, rapporté seul |
| rappel perdu par renforcement | part des Rec_R `renforcee` ; témoins G_full non établis | le coût de L1 et L3 |
| sûreté de Q_n | #{u ∈ Rec_R : Q_n ⋣ Φ_j pour un j} | A7 |
| abstention évitable résiduelle | `PROTOCOLE_BANC` § 7, avant et après la vague | ce que la vague a récupéré parmi ce qui pouvait l'être |

**Abstention et capacité se mesurent séparément** (décision du 14/12, D-2).
- Le rapport donne d'un côté les mesures des corrections : abstention justifiée, abusive, compilee non sûre. De l'autre,
  il donne celles des récupérations : gain fidèle, récupération non sûre.
- Il ne donne jamais un solde net de `compilee`.
- La baisse de C1 à C13 et la hausse des vagues sont deux lignes distinctes, chacune avec son effectif et son intervalle.
- Les mesures anciennes et défavorables sont gardées.
- La précision de l'indexation libre (c5) se remesure à part. Une `compilee` fidèle n'est pas un code juste : il faut
  encore le sens (chantiers B et C) et la certification.

---

## 6. Les décisions de la propriétaire

| # | question | options | conséquences | recommandation de l'architecte |
|---|---|---|---|---|
| **D-R0** (nouvelle) | Une règle qui ajoute des conclusions (une récupération) est-elle admise ? À quelles conditions ? | (a) oui, règle par règle, si : sa preuve Q ⊑ Φ (ou sa sorte (a), (b) ou (c)) est écrite et revue ; ses tests sont écrits avant ; elle passe les contrôles du § 5.1 ; elle est mesurée sur la partition de développement ; le statut reste au plus `etablissable` jusqu'à sa qualification ; (b) chaque règle soumise à la propriétaire ; (c) aucune récupération avant le banc scellé | (a) V1 et V2 peuvent commencer ; (b) plus lent, même sûreté ; (c) aucune `compilee` regagnée avant le banc | (a) |
| **A7** | Q_n | (a) compilée à part ; (b) interdite pour réfuter, comme invariant | sans (b), tout renforcement (V2, V4) rend Q_n dangereuse (CE22) | (b) tout de suite, (a) ensuite |
| **A2** (partie minimale) | qualification par construction × règle | (a) la note `recuperee(R)` et la famille indexée par règle ; (b) les familles restent par forme | (b) : une justification obtenue sur une entrée de table s'étendrait à des aspects thématiques de même forme (TYPOLOGIE § 7) | (a) |
| **A3** | les libellés ambigus | (a) la rencontre (L3) ; (b) l'abstention | (a) : regagne une bonne part de C1 (énumérations non reconnues), en renforcée ; (b) : les laisse `partielle` | (a), limitée à {énumération, alternative, coprésence, paire} |
| **(d3)** | l'indice « l'autre langue énumère aussi » | (a) suffisant : l'union (208 unions en dépendent, dont « child and rain ») ; (b) retiré : 41B2 devient `partielle` ; (c) remplacé par la rencontre : `compilee` renforcée, 41B2 compris | (a) garde un affaiblissement probable ; (b) abstention abusive sur le témoin ; (c) sûr (L3) et récupérable, avec une perte de rappel | (c), si A3 (a) |
| **A1** | les formes positives (possession, « as », coprésence, numéraux, ellipse) | (a) fonction par fonction ; (b) seulement les atomes déjà produits ; (c) rien | V4 et F7 en dépendent | (b), puis (a). Une décision de forme liée : **la relation de possession** commune au lecteur (I04) et à la requête (table des relations, décision 35) |
| **A4** | désignation par le nom (sorte (c)) | (a) admise après qualification ; (b) `etablissable` au plus | V3 : les subdivisions sans différence lisible, et les individus à nom seul | (a), qualifiée sur S13 et S19 |
| **A5** | rubriques thématiques et textuelles | (a) non prises en charge ; (b) clôture par les descendants au codage ; (c) branche renforcée tirée d'un enfant | (b) touche C7, le thème de C1 et les aspects (T), sans toucher le noyau | (b), si l'héritage est typé (§ 3.4) |
| **A6** | sources de la lecture (autre langue, mots-clés, hiérarchie) | (a) admises, avec citation ; (b) libellé seul | (b) : plus de `partielle` dans C1, F12 et F19 ; le thème ne peut pas être exclu par les enfants | (a) |
| **R-ctx** (nouvelle) | « X ~ Y » et « contexte : termes » : la coprésence vaut-elle le contexte ? | (a) règle déclarée de sorte (c), qualifiée par entrée ; (b) non : `partielle` | (a) : ≈ 1 250 en et ≈ 1 700 fr sans code nouveau, avec un risque empirique ; (b) : rien | à décider sur la partition de développement : mesurer S23 d'abord |
| **E2b** (nouvelle) | les défauts (exclusion, « (other) », « autres ») comme hypothèses | (a) une nature `defaut` et INC-7 dans le noyau ; (b) la négation gardée du langage de référence ; (c) `partielle` | (a) : conclusions conditionnelles seulement, avec une modification du noyau et du vérificateur ; (b) : fidèle, mais un rappel presque nul ; (c) : rien | (c) jusqu'à V7, puis (a) |
| **« (in general) »** | une permission ou un défaut ? | (a) une permission (ignorée) ; (b) un défaut (comme « other ») | (a) : récupérable en V1 ; (b) : E2b | à trancher au banc (strate S15) |
| **E2a** (nouvelle) | un atome `sujet(X)` | (a) l'ajouter (langage, noyau, vérificateur, oracle) ; (b) `partielle` | (a) : C3 et les portraits ; coût moyen à élevé | (b) pour l'instant ; à reprendre après V3 |
| **A8** | le gel des familles | maintenu | aucune récupération ne lève le gel avant sa qualification | maintenu |

---

## 7. Doutes et limites

- Les sous-décomptes « ≈ » sont **indicatifs**. Ils viennent d'une classification lexicale et d'échantillons de 6 à 8
  unités, d'un seul lecteur, sans adjudication. La classification des aspects (E, R, Pd, T, Po, G, Cx) est une
  proposition, à refaire par les deux auteurs de la table.
- F3 et F4 tiennent pour fidèle la partie du libellé déjà compilée. Si elle ne l'est pas, les autres détecteurs et le
  banc le diront. L1 ne prouve rien de plus que « pas pire ».
- La relation littérale (`of`, `de`) des entrées de F7 transporte l'ambiguïté du « of » des textes. C'est un point
  lexical du texte, supervalué, pas une perte de la compilation. Si la propriétaire préfère des rôles d'événement, le
  rappel baisse.
- L3 n'est sûre que si l'exclusion du thème, de l'objet composé et de la possession est **complète**. Une exclusion
  manquée y redevient une perte P1 : c'est le premier point que le banc doit mesurer (strates S1, S3, S7, S8).
- L4 (rencontre inter-langues) suppose qu'au moins une des deux compilations est fidèle. La mesure de C9 ne le dit pas.
- Rien n'a été recompilé. Les effets réels de V1 à V7 sont à mesurer sur l'index **après C1 à C13**, que je n'ai pas
  eu.

## 8. Fichiers

- Ce plan : `PLAN_RECUPERATION.md`.
- Décomptes et scripts : `mesures/` :
  - `raisons.pl` et `raisons2.pl` (Prolog, sur l'index de la base) → `raisons.tsv`, `raisons2.tsv` ;
  - `aspects.py` → `aspects_top60.txt` ;
  - `paren2.py` → `parentheses_renvois.txt` ;
  - `pop_c1.py` → `population_c1.txt` ;
  - `c9.py` → `c9_indicatif.txt` ;
  - `ld.py` → `lettres_doublees_en.txt` ;
  - `ggi.py` → `gabarits.txt` ;
  - `c4.py` ;
  - `ech.py` (échantillons ciblés, graine `recup-1412`).

  Les scripts Python ne servent qu'à lire `par_notation.tsv`, l'inventaire déjà produit. C'est une extraction ponctuelle,
  pas un composant.
- Empreintes : `SHA256SUMS.txt`.
