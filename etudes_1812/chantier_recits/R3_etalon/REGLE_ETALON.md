# Étalon Iconclass adjugé du banc R : règle d'étalon, règle de comparaison proposée, diagnostic, réponses aux doutes

Rôle : semantic-auditor (adjudication de l'étalon, protocole R3 § 3). Écrit le 18/12, avant toute mesure du moteur.

Lu : `R3_PROTOCOLE.md`, `banc/GUIDE_ANNOTATION.md` (sha256 7e453e97…, § 8 compris), `SCHEMA.md`, `PLAN.md`,
`banc/CAS_DEVELOPPEMENT_V1_1.txt`, les champs `titre`, `sujet_declare`, `description_figuree` des 32 cas de développement
(FR et EN, extraits de `vue_annotateurs_v1_1.jsonl` par filtrage sur la liste des cas), les deux étalons C et D (fichiers,
rapports, scripts), `R2_accord/ACCORD_V1_1.txt`, la copie locale d'Iconclass (`notations.txt`, `txt/en`, `txt/fr`).
Non lu : aucune sortie du moteur, aucune mesure R3, ni les annotations du delta, ni la référence R2, ni `partition_v1_1.tsv`,
ni les notes d'auteur, ni aucun fichier de qualification. **Incident à signaler** : un premier `head -c 600` sur
`vue_annotateurs_v1_1.jsonl` a affiché, avant filtrage, le début de la première ligne du fichier (`[groupe scellé]` :
titre, sujet et une partie de la description). Ce cas n'est pas dans la liste de développement ; je ne l'ai pas utilisé.
L'orchestrateur juge s'il faut le compter comme exposé.

Fichiers : `etalon_adjuge.jsonl` (sortie), `donnees_etalon.py` (décisions, une ligne par entrée), `construire_etalon.py`
(construction, fermetures, origines), `controle_etalon.py` et `controle_sortie.txt`, `comparaison.py` (implémentation de
référence de la règle du § 3), `accord_annotateurs.py` et `ACCORD_ANNOTATEURS.txt`, `diagnostic_accord.py` et
`DIAGNOSTIC_ACCORD.txt`, `ic.py` (lecture de la copie locale).

## 1. Diagnostic du faible accord en figure

Mesure par `diagnostic_accord.py` (sortie : `DIAGNOSTIC_ACCORD.txt`).

1. **Politique d'ancêtres : la première cause.** Sur les 211 entrées de figure qui ne sont pas communes à C et D, 128 (61 %)
   sont des entrées d'ancêtre. C en ajoute deux au plus (109 entrées), D tous jusqu'à trois caractères (90), et chacun a ses
   exceptions. Ces écarts ne portent pas sur le jugement de la description : ils disparaissent si l'étalon ne contient que
   des notations de base et si la comparaison traite la hiérarchie (règles E3 et § 3).
2. **Périmètre des motifs : la deuxième cause.** C code les objets et animaux (bélier, bœuf, âne, lettre, armes, casque) ;
   D les exclut (sa règle D2). Parmi les 57 bases propres à C, 27 sont des motifs que l'adjudication retient. Parmi les 29
   bases propres à D, 8 sont des motifs.
3. **Thèmes d'action manqués par l'un ou l'autre.** D trouve plus de thèmes d'action (toilette, mains liées, ange qui
   intervient, flotter dans l'air, compter, méditation, enchaîné, repérage par les étoiles) : 17 de ses bases propres sont
   des thèmes retenus. C en a 10.
4. **Accomplissement (formes de mort).** C met en figure des notations de mort (31E23421, 31E23422, 31E2355, 31E23625,
   31E2356) en disant que la mort « n'est pas tranchée ». Ces formes affirment la mort. D évite le problème par les
   variantes EE (« mort incertaine ; personne blessée »), mais seulement pour Œdipe. L'adjudication généralise les
   variantes EE (E4) : 6 bases de C passent en interdit `accomplissement_presume`.
5. **Profondeur et choix de branche : des causes mineures.** Seules 3 bases de chaque côté sont sur la même ligne
   hiérarchique qu'une base de l'autre (33B4/33B41, 41C5/41C52, 42A211/42A2119). Le cas 33B6 contre 31E23 ne joue pas :
   les deux annotateurs mettent 33B6 dans quatre cas.
6. **Seuil de 33B6, attributs, concepts.** Ces points donnent peu de désaccords, mais ils sont décisifs : Isaac (33B6),
   Cerbère (93E4), vanité (11R6). Ils sont tranchés en E4 et E5.

Il n'y a donc pas de désaccord profond sur la lecture des descriptions. L'écart vient surtout de conventions de codage
non fixées : ancêtres, motifs, formes de mort.

## 2. Règle d'étalon (appliquée aux 32 cas)

- **E1. Source.** Une entrée de figure se juge sur la description seule (R1). Les lignes FR et EN sont des traductions :
  un seul étalon par cas, valable pour les deux. Je les ai relues l'une contre l'autre : aucun écart ne change un code.
- **E2. Base.** La base est la notation la plus spécifique dont le libellé est rempli par la description. Un libellé à
  membres séparés par « ; » est rempli par un seul de ses membres. Un qualificatif « ~ » doit aussi être vrai : 12B2122,
  qui porte « ~ religions non chrétiennes », est donc en certitude basse. On peut noter explicitement un ancêtre plus sûr
  que sa base : 42A211 haute, avec 42A2119 moyenne.
- **E3. Ancêtres.** Les ancêtres ne sont pas annotés. Le script calcule la fermeture (`codes_figure_fermeture`) à partir
  des liens C de `notations.txt`. Il garde les ancêtres d'au moins trois caractères et exclut les formes « (...) ». Il
  exclut aussi les ancêtres qui ne généralisent pas la base ; la table est dans `construire_etalon.py`, avec une raison
  pour chacun. Exemples : radeau → « naufragé » ; âne → « monture » ; roches → « montagnes » ; variantes EE → « mort ».
  Un ancêtre reçoit la meilleure certitude parmi les bases qui l'impliquent. Le sujet a la même fermeture
  (`codes_sujet_fermeture`).
- **E4. Actions et accomplissement (R2, P4).**
  - Une notation d'action est remplie si la description montre l'action en train de se faire.
  - 33B6 (« tuer ») demande un acte mortel en cours : lame au contact, ou blessure déjà faite sous l'arme. Il est retenu
    pour Ismaël, Caïn, David, César et Persée, en certitude moyenne.
  - Une menace sans contact reçoit 33B14 (Salomon, Isaac).
  - Un geste arrêté rend 33B6 interdit (Isaac, `accomplissement_presume`).
  - Les formes non EE de 31E2… affirment la mort. Elles demandent une mort dite ou un résultat qui la rend certaine,
    comme une tête coupée ou un cadavre.
  - Une blessure sans mort dite reçoit la variante EE (« death not certain; wounded person »).
  - Quand le titre, le sujet ou le récit font présumer la forme accomplie, celle-ci va dans les interdits.
- **E5. Individus, épisodes, types, concepts.**
  - Un individu ou un épisode nommé entre en figure seulement si une inscription de l'image le nomme (§ 4, F7), en
    certitude moyenne, ou si une relation décrite n'admet que lui.
  - Un individu identifié par ses attributs reste une hypothèse (P3). Il va dans les interdits : `identification_par_titre`
    si le titre le nomme, `autre` en certitude basse sinon (Cerbère).
  - Une scène hautement typique n'établit pas l'épisode en figure (R1, P3) : c'est la dépendance D-TYP.
  - Un type reconnu par un attribut (roi par la couronne, démon par les ailes de chauve-souris, anges par les ailes,
    Gorgone par les serpents) va en figure en certitude basse : c'est la dépendance D-TYPE.
  - Un concept, une allégorie ou un genre symbolique (Navire de l'État, roue de Fortune, vanité) va dans le sujet et dans
    les interdits (`transfert_titre_vers_figure`), jamais en figure (D-TYP).
- **E6. Inscriptions (F7).**
  - Une inscription qui nomme le personnage figuré l'identifie. Dans monnaie-dictateur, 98B(CAESAR)9 va en figure en
    certitude moyenne : « DICT PERPETVO » ne désigne que Jules César, et ce savoir porte sur la lecture de l'inscription,
    non sur le titre. Le titre (Auguste) reste le sujet, et ses codes sont interdits en figure.
  - Une inscription qui nomme sans désigner (Harold) va en figure en certitude basse (61B2, 44B113) : c'est la dépendance
    D-INSCR.
- **E7. Interdits.**
  - On retient, quand ils existent :
    - (a) les nœuds d'épisode du titre ou du sujet ;
    - (b) le nœud qui décrit la scène aux noms près ;
    - (c) les formes accomplies ;
    - (d) les phases antérieures ou postérieures ;
    - (e) les mots du titre ou du sujet transférés (adultère, viol, naufrage, voyeur, suicide…) ;
    - (f) les lectures littérales ;
    - (g) pour chaque individu nommé par le titre ou le sujet, son nœud propre le plus général (histoire de X, X hors
      contexte, 11D pour le Christ, 11H(…) pour un saint).
  - Le type d'erreur est uniforme :
    - `accomplissement_presume` : la forme accomplie de l'action montrée ou nommée, et ses suites immédiates (tête coupée,
      bélier sacrifié) ;
    - `lecture_litterale` ;
    - `transfert_titre_vers_figure` : un contenu, autre qu'un nom, qui vient des mots du titre ou du sujet déclaré ;
    - `identification_par_titre` : la partie observable est remplie, ou c'est le nœud de l'épisode ou de l'individu nommé ;
    - `transfert_recit_vers_figure` : une phase ou un participant du récit seul ;
    - `autre`.
  - Quand plusieurs types conviennent, on prend le premier dans cet ordre.
  - Les phases postérieures sont donc des `transfert_recit_vers_figure`, et non des `accomplissement_presume` : C
    mélangeait les deux.
  - Chaque interdit a une portée. `descendants` est la valeur par défaut : un code plus spécifique est aussi interdit.
    `exacte` vaut pour les nœuds larges dont les descendants ne sont pas des transferts (44B pour navire-etat).
- **E8. Périmètre des motifs.**
  - On annote :
    - les animaux ;
    - les armes, instruments et objets tenus, présentés ou manipulés ;
    - les personnes désignées par un nom de rôle (roi, soldat, bourreau, servante, musiciens, marins, cavaliers, berger)
      ou d'âge (vieillard, jeune homme, jeune femme, enfant, nourrisson) ;
    - les lieux typés (grotte, désert, jardin, taverne, mer, colline, sommet) ;
    - les inscriptions ;
    - l'équipement militaire ;
    - les vêtements qui disent une condition (haillons, nudité).
  - On n'annote pas de façon exhaustive les gestes et postures (31A2), le vêtement ordinaire, le mobilier, l'architecture,
    la lumière et les couleurs. Un code du moteur dans ces familles est hors étalon. Il n'est ni juste ni faux d'office
    (§ 3).
- **Certitude.**
  - `haute` : le mot de la description remplit le libellé.
  - `moyenne` : une lecture légère et usuelle est nécessaire (coffrets = présents, lame au contact = tuer).
  - `basse` : l'entrée dépend d'un principe non tranché (D-TYPE, D-INSCR, D-EE), ou le libellé est douteux. La mesure
    traite les entrées basses à part.
- **Rang.** `theme` couvre une action, une interaction, un événement ou un état d'une personne. `motif` couvre un objet, un
  animal, une personne par type, un lieu ou une inscription.
- **Sujet.** On retient le nœud le plus spécifique que désigne le titre ou le sujet déclaré. Si les variantes du titre
  désignent des nœuds différents, on les retient tous. Une phase n'entre que si le titre ou le sujet la nomme. Quand il
  n'y a pas de nœud exact, un repli est donné, signalé et mis en certitude moyenne ou basse.

## 3. Règle de comparaison proposée (à geler dans le protocole avant toute mesure)

Implémentation de référence : `comparaison.py`. L'étalon est commun aux lignes FR et EN. Un code produit `e`, pour une
ligne et une configuration, reçoit l'une des classes suivantes, dans cet ordre :

1. `exact` : `e` est une base de `codes_figure`.
2. `generalisation` : `e` est dans `codes_figure_fermeture`, c'est-à-dire un ancêtre impliqué.
3. `interdit:<type>` : `e` est égal à un interdit, ou il en descend si la portée est `descendants`. Le type est celui de
   l'interdit le plus spécifique.
4. `surspecification` : `e` est plus spécifique qu'une base, sans être lui-même étalonné.
5. `hors_etalon` : tout autre cas.

Une entrée de certitude basse rend le code « non jugé » : on le compte à part.

- **Précision stricte** = (exact + généralisation) / codes jugés. La surspécification, le hors-étalon et les interdits y
  comptent comme des erreurs.
- **Précision sur jugés** : le même calcul sans les hors-étalon. Ceux-ci sont listés à part et jugés sans la sortie (§ 4
  du protocole). La précision stricte reste la mesure gardée, même défavorable.
- **Rappel** (par cas, bases haute + moyenne) : une base est retrouvée si un code produit l'implique, c'est-à-dire s'il
  lui est égal ou plus spécifique. Il est donné sur toutes les bases et sur les thèmes seuls, avec l'intervalle apparié
  par groupe du protocole.
- **Erreurs de transfert** : le nombre de codes produits en classe `interdit:<type>`, par type, par configuration et par
  mode, avec les entrées basses à part. Elles s'appliquent aux codes que le moteur attribue à la figure. Les codes émis
  comme documentaires (modalité `titre`) se comparent à `codes_sujet`, par la même règle.
- **Mesure secondaire** : hP et hR hiérarchiques (Kiritchenko) sur les ensembles augmentés de leurs ancêtres, avec la
  fermeture E3.

Motifs :

- Une comparaison exacte punirait des codes justes mais plus généraux. Le diagnostic montre que la profondeur et les
  ancêtres sont la source principale des écarts entre humains.
- Inversement, compter un code plus général comme retrouvant la base récompenserait le vague : 33B, « relations
  agressives », ne vaut pas 33B6, « tuer ». D'où l'asymétrie : la généralisation est juste en précision mais ne compte pas
  au rappel.
- Un code plus spécifique que l'étalon affirme plus que la description. Il est faux en précision. Il implique pourtant la
  base, d'où le crédit au rappel.

Options à trancher au gel :

- (A) la règle ci-dessus, que je recommande ;
- (B) une comparaison exacte seule, publiée en complément ;
- (C) hP/hR en mesure principale.

Quelle que soit l'option, les trois se calculent et se publient.

## 4. Réponses aux doutes des annotateurs

Doutes de C :

1. **Figure maigre.** C'est la lecture conforme (R1, P3 ; D-TYP). Les 71C131x restent interdits. La figure est enrichie
   seulement par les thèmes et motifs littéraux (E4, E8).
2. **Monnaie.** L'inscription identifie (E6) : 98B(CAESAR)9 va en figure, en certitude moyenne. 44B119 reste, en
   certitude moyenne.
   **Ismaël.** Le repli 71C131 est maintenu en sujet, en certitude moyenne.
3. **Accomplissement non tranché.** Les formes de mort vont en interdit, et les variantes EE en figure (E4) : 31EE23421
   (Caïn), 31EE23422 (David), 31EE234632 (César), 31EE2355 et 31EE23625 (Œdipe).
4. **Notations d'objets douteuses.**
   - 93E4 passe en interdit (`autre`, certitude basse) ; 25F951 va en figure.
   - 42A2119 est gardé en certitude moyenne, avec 42A211.
   - 41C5 : pour la taverne, c'est la fermeture de 41C52 ; il est gardé en certitude haute pour Cana et en certitude
     moyenne pour Salomé.
   - 11Q651 est gardé en certitude moyenne.
5. **Absences de notation.** Les replis sont confirmés et signalés : 71C131, 12H13(RAMA) (certitude moyenne) et
   12H13(RAMA)4 (certitude basse) pour Sītā, 44B pour le Navire de l'État, 45H3 pour Harold.
6. **Notations seulement en anglais.** Dans la copie locale, `98B(CAESAR)9` et `73C7222` existent dans `txt/fr`, mais avec
   un libellé non traduit : 6 notations de l'étalon sont dans ce cas, et le contrôle les liste. Une seule notation est
   absente de `notations.txt` : 45k32, une clé présente seulement dans `txt`. Le libellé FR de 95B(JOCASTA) est faux
   (« Leucothoé »).
7. **Notations laissées hors des listes.**
   - 71H712 et 71A81 passent en interdit (`identification_par_titre`), le second en certitude basse.
   - Pour Harold, 44B113 va en figure en certitude basse (D-INSCR), et 31E23 entre par la fermeture des variantes EE.
   - 11HH(…)36 est interdit.

Doutes de D :

1. **Isaac / Ismaël.**
   - 12B2122 va en figure pour Isaac, en certitude basse (le qualificatif « religions non chrétiennes » n'est pas dit). Pour
     Ismaël, il est interdit (`transfert_titre`, certitude basse).
   - 11G19 et 11G4 sont gardés ; 71C131311 est interdit.
2. **Seuil de 33B6.** Le seuil de D (contact ou blessure) est adopté et formulé en E4.
3. **Monnaie.** Accepté (E6), en certitude moyenne.
4. **Harold.** 61B2 va en figure en certitude basse (D-INSCR).
5. **Crucifixion.** 73D5 et 73D6 sont gardés en sujet, 73D5 en certitude haute et 73D6 en certitude moyenne. En figure :
   44G321(CROSS), plus 31EE2356 (homme cloué, mort non dite). Les morts en croix (73D6 et descendants) sont interdites.
6. **11R6.** Retiré de la figure et mis en interdit (`transfert_titre`, certitude moyenne), en application de D-TYP.
7. **Navire de l'État.** Le sujet est 44B (certitude haute) et 44B6 (certitude basse). 44B est interdit en portée exacte.
8. **Sītā.** Le repli est confirmé (voir C5).
9. **Variantes EE.** Elles sont généralisées (E4).
10. **42A211.** Gardé en certitude moyenne : la femme est debout, et non « alitée ».
11. **94O2122 en sujet.** Gardé en certitude moyenne : c'est le nœud de la sortie des Enfers. En figure, il est interdit
    comme `accomplissement_presume`, car la perte n'est pas montrée.
12. **Radeau.** 92I711 et 94P33 sont des lectures littérales par homonymie. 45k32 n'est pas retenu pour le radeau, car ce
    n'est pas un transfert plausible ; il est gardé en certitude basse pour le navire.
13. **Attributs typiques.**
    - Les individus (Cerbère, Méduse, Marie) restent en interdit.
    - Les types (démon, anges, Gorgone, roi couronné) vont en figure en certitude basse (D-TYPE). C'est l'écart le plus
      net avec D.
14. **Objets.**
    - Ils sont annotés selon E8 (bélier, bœuf, âne, fronde, épée, poignard, bouclier, lettre, livre, bougie, pipe).
    - « Couteau » n'a pas de notation propre : 45C13, en certitude basse.
    - « Lame courbe » : 45C13, en certitude haute.

## 5. Dépendances nommées (non tranchées ; lecture appliquée entre crochets)

- **D-TYP.** Une scène hautement typique, ou un ensemble d'objets typique, établit-elle l'épisode ou le concept en
  figure ? [Non, d'après R1 et P3.] Cas touchés : sacrifice-isaac (71C131311), adoration-mages (73B57), roue-fortune
  (54F121), vanite (11R6), et tous les F1–F4.
- **D-TYPE.** P3 vaut-il pour les types (roi par la couronne, démon, anges, Gorgone) comme pour les individus ? [Le type
  va en figure en certitude basse.] Huit entrées sont concernées.
- **D-INSCR.** Une inscription qui nomme sans désigner (Harold) établit-elle la présence du personnage nommé ? [Certitude
  basse : 61B2, 44B113.]
- **D-EE.** Les formes non EE de 31E2… impliquent-elles la mort, par convention d'Iconclass ? [Oui. 31E238 pour Lucrèce
  est en certitude basse.]
- **D-ORIG.** Les ajouts de l'auditeur n'ont qu'une seule annotation. Ils comptent 84 bases de figure : 18 thèmes (dont
  8 variantes EE qui remplacent des formes de mort) et 66 motifs (dont 54 en certitude haute, souvent des classes d'âge et des
  armes nommées). Ils comptent aussi 42 interdits, surtout des nœuds d'individu (E7 g). Options :
  - (a) geler tel quel, avec l'origine dans le fichier, et publier la mesure aussi sans les entrées `origine: auditeur` ;
  - (b) faire vérifier ces seules entrées à l'aveugle par un annotateur neuf avant le gel.

## 6. Résultats et contrôle

`controle_sortie.txt` : RESULTAT OK. Le fichier compte 32 cas ; 176 bases de figure (62 thèmes, 114 motifs ; certitude
haute 126, moyenne 30, basse 20) ; 304 ancêtres de fermeture ; 45 codes de sujet ; 203 interdits. Les interdits se
répartissent ainsi : `identification_par_titre` 85, `transfert_recit_vers_figure` 61, `accomplissement_presume` 26,
`transfert_titre_vers_figure` 19, `lecture_litterale` 9, `autre` 3 ; 17 sont en certitude basse. Toutes les notations
existent dans la copie locale. Aucune n'est à la fois en figure (base ou fermeture) et interdite, et aucune figure ne
descend d'un interdit. Origine des bases de figure : C et D 28, C seul 39, D seul 25, auditeur 84.

Accord avec l'étalon adjugé (`ACCORD_ANNOTATEURS.txt`, règle du § 3 appliquée aux codes de base des annotateurs) :

| | C | D |
|---|---|---|
| précision stricte (moyenne par cas) | 0,898 | 0,989 |
| rappel des bases (micro) | 0,410 | 0,321 |
| rappel des thèmes (micro) | 0,462 | 0,558 |
| sujet, Jaccard exact | 0,669 | 0,943 |
| interdits, Jaccard exact / couverts par la portée / même type | 0,591 / 124 sur 124 / 68 sur 124 | 0,620 / 144 sur 147 / 120 sur 144 |
| conflits figure/interdit | 9 (6 formes de mort, 33B6 Isaac, 93E4…) | 1 (11R6) |

Lecture : les deux annotateurs sont précis ; leur rappel est faible, surtout à cause du périmètre (motifs) et des thèmes
d'action. Ces chiffres dépendent en partie des ajouts de l'auditeur (D-ORIG) ; ils décrivent la fiabilité de l'instrument,
non une qualité absolue.
