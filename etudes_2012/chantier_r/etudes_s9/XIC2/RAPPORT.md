# X-ic bis : nature des écarts entre libellés Iconclass et récits sources

Chercheur (agent « chercheur », Sonnet), 22/12/2026. Analyse des résultats de X-ic (20/12), sans nouvelle annotation de
masse. Les jugements X-ic, `FAITS_ICONO.tsv` et N ne sont pas modifiés. **Toute la classification et tout l'appariement
sont de moi, seul, non aveugle** (les jugements et motifs X-ic étaient sous mes yeux) : ce sont des lectures à
éprouver, pas des mesures validées.

## Synthèse

1. **Les 59 faits sans appui ne forment pas une seule catégorie.** 37 ajoutent un contenu que le passage ne porte pas,
   8 retirent un personnage ou un attribut de l'image, 7 parlent de la représentation et non du récit, 7 ont un appui
   hors du passage retenu.

   | classe | faits |
   |---|---|
   | attribut, geste ou figure d'accompagnement conventionnels | 13 |
   | tradition ou autre source (dont noms : Salomé ; motifs : taon, Méduse montrée) | 8 |
   | interprétation théologique ou dévotionnelle | 5 |
   | instant ou état non narré (presque tout à la descente de croix) | 5 |
   | rôle complété par inférence | 4 |
   | lieu ajouté ; imprécision du libellé | 1 + 1 |
   | absence de composition (« Marie seule », « Ève seule »…) | 8 |
   | énoncé sur la représentation | 7 |
   | appui hors du passage retenu | 7 |

2. **Les 6 contradictions de X-ic sont toutes des absences de composition.** Le libellé décrit ce que l'image omet, pas
   une version différente du récit. Transférer ces négations dans N y créerait des faits faux.
3. **Une partie du taux de 31,1 % vient du protocole.** Sept faits ont un appui hors des bornes du passage (5 nets, 2
   partiels). Cas le plus clair : le libellé 73D28 cite Jean 17, qui n'est pas dans le passage fourni aux annotateurs.
   Lecture de sensibilité : 54/190 = 28,4 % [22,5 ; 35,2] avec les 5 appuis nets ; 46/182 = 25,3 % [19,5 ; 32,1] en
   retirant en outre les énoncés de catégorie « représentation ». Le chiffre publié reste le chiffre de X-ic.
4. **L'écart se concentre dans les sous-notations :** 54/150 faits (36,0 %) contre 5/40 (12,5 %) pour la notation de
   l'épisode. 19 des 75 sous-notations n'ont aucun fait appuyé. Ce qui distingue une variante iconographique est souvent
   ce que le texte ne dit pas.
5. **Relation avec N :** 113 des 131 faits appuyés ont un correspondant (86,3 % [79,3 ; 91,1]), dont 44 seulement
   exact. 13 faits appuyés n'en ont aucun (lacunes ou limites de schéma de N). Sur 43 divergences entre versions, 15
   touchent un fait Iconclass (4 son appui, 11 sa seule désignation).
6. **Point à arbitrer :** X-ic et N n'appliquent pas la même exigence d'accomplissement. « Le sanglier est tué » et
   « Persée tue le monstre » sont jugés appuyés par X-ic et `indetermine` dans N, dans les trois versions.
7. **Fiabilité (ajout du 22/12) :** un second classement à l'aveugle (annotateur sans ce rapport ni les motifs, avec
   les 10 classes et la règle de priorité) s'accorde avec le premier sur 48 des 59 faits, κ de Cohen = 0,78. Les 11
   désaccords ont été adjugés (`ADJUDICATION_TYPOLOGIE.tsv`) ; la typologie à citer est `TYPOLOGIE_FINALE.tsv` (§ 8).

## 1. Méthode (reproductible)

- Entrées : listées avec leur sha256 dans `EMPREINTES.tsv`. Les 48 passages ont le sha256 inscrit dans `SOURCES.tsv`.
- Population : les 59 faits dont le jugement final X-ic n'est pas `appuye` (42 `non_appuye`, 6 `contredit`, 11
  `indetermine`). **Seuls 11 d'entre eux ont un motif d'adjudication** ; pour les 48 autres, les notes des deux
  annotateurs ne figurent pas dans les entrées, et le motif est ma lecture du passage.
- Classement manuel : `scripts/classement_manuel.tsv`. Appariement avec N : `scripts/appariement_manuel.tsv`. Le script
  `scripts/analyse.py` les contrôle (les 59 et les 190 faits sont couverts), les croise et écrit les sorties :
  `python3 -I scripts/analyse.py DOSSIER`.
- Lecture des passages : français (LSG, Nisard), latin pour Ovide aux points décisifs, anglais (More) par sondage. Le
  grec, et les évangiles hors des versets cités, n'ont pas été relus.
- Règle de priorité quand deux classes conviennent : (1) énoncé sur la représentation ; (2) absence de composition ;
  (3) appui ailleurs dans la même œuvre ; (4) sinon, la nature du contenu ajouté. Une seule classe par fait ; les
  intervalles de Wilson sur les parts (`CROISEMENTS.md`) supposent des faits indépendants, ce qui est faux (faits d'un
  même libellé ou épisode) : ils sont donc trop étroits.

## 2. Typologie

### Amendements aux classes proposées, et pourquoi

| classe proposée | devenue | raison tirée des données |
|---|---|---|
| attribut ou motif conventionnel | conservée (13) | |
| tradition extra-canonique ou apocryphe | « tradition ou autre source » (8) | Ovide n'a pas de canon ; le taon (F153) vient d'Eschyle, la pétrification (F178) de Lucien |
| harmonisation de récits | **0 fait** | par construction : la consigne accepte tout récit parallèle fourni (F060, Nicodème, n'est appuyé que par Jean) |
| ajout de contexte ou de lieu | 1 (F185) | les autres lieux et moments sont dits juste hors du passage |
| interprétation théologique ou allégorique | étendue au dévotionnel (5) | « les bergers adorent » (F044, F047) |
| condensation temporelle | « instant ou état non narré » (5) | on ne trouve pas deux moments réunis, mais un instant intermédiaire figé (un bras encore cloué) |
| écart de la source choisie | « appui hors du passage retenu » (7) | même œuvre, bornes différentes ; jamais une autre version |
| erreur du libellé | 1 imprécision (F142), aucune erreur établie | Vénus met en garde contre les fauves, elle n'empêche pas la chasse |
| (nouvelle) | absence de composition (8) | 6 contradictions sur 6 |
| (nouvelle) | énoncé sur la représentation (7) | ni vrai ni faux dans le récit |
| (nouvelle) | rôle complété par inférence (4) | agent d'un passif (F183), témoin rendu visible (F164), officiant (F191) |

### Croisements (détail dans `CROISEMENTS.md`)

- **Catégorie :** les 8 faits `representation` sont tous sans appui (7 méta-énoncés, et l'allégorie F039) ; `objet` 6/9 ;
  `circonstance` 13/41 (31,7 %) ; `action` 31/110 (28,2 %) ; `participant` 0/15.
- **Corpus :** Bible 44/133 (33,1 % [25,7 ; 41,5]), Ovide 15/57 (26,3 % [16,6 ; 39,0]). Les intervalles se recouvrent.
  Les profils diffèrent : absences (8), méta-énoncés (7), instants (5) et interprétations (5) sont tous bibliques ;
  Ovide porte 5 des 8 traditions et 3 des 4 rôles inférés.
- **Épisode :** 73D71 7/10, 73B25 4/6, 73A5 10/17, 94P21 8/17 ; 94N32, 97C1, 96A1821, 92C35211 : aucun écart. Effectifs
  trop petits pour comparer deux épisodes.

### Ce que disent les sources, ce que j'en conclus, ce qui reste incertain

- **Dit par la source :** voir `TYPOLOGIE.tsv` (référence par fait) et `HORS_PASSAGE.tsv` (versets et vers hors
  passage, avec leur texte). Aucun taon chez Ovide : latin « Erinyn … stimulos » (I, 724-727), More « Fury … Stings »,
  Nisard « Érinnys … aiguillon ».
- **Ma conclusion :** la plupart des écarts sont des conventions de figuration ou des choix de classement, pas des
  désaccords sur ce qui s'est passé.
- **Incertain :** la frontière entre convention et tradition (F028 « Marie lit » peut relever des deux) ; F043 (Matthieu
  1:19 n'appuie le « soupçon d'adultère » qu'implicitement) ; l'origine de F143 (non identifiée) ; l'attribution aux
  apocryphes, que je n'ai pas vérifiée.

## 3. Relation avec N

`CORRESPONDANCES_N.tsv` couvre les 190 faits. Appariement par épisode : je compare l'assertion aux événements de N d'une
version pivot (LSG ; Nisard ; anglais pour F150), sur le type d'événement et les participants ; le script reporte le même
identifiant d'événement sur les autres versions, signale les types différents et copie les accomplissements. Types :
`exact` (même prédicat, mêmes participants principaux), `partiel` (participant ou circonstance manquant ou autre),
`composite` (plusieurs faits N nécessaires), `statut_different` (N : annoncé, tenté ou indéterminé), `voisin` (fait
proche qui n'affirme pas l'assertion), `aucun`.

| X-ic | exact | partiel | composite | statut différent | voisin | aucun | total |
|---|---|---|---|---|---|---|---|
| appuyé | 44 | 46 | 23 | 5 | 1 | 12 | 131 |
| sans appui | 0 | 2 | 0 | 1 | 12 | 44 | 59 |

- **Les 3 faits sans appui « appariés »** (F111, F114 partiels ; F041 à statut `annonce`) portent exactement l'écart :
  destinataire ajouté, nom ajouté, annonce prise pour un accomplissement.
- **Composites (23) :** surtout des noms d'épisode (« Cène », « Tentation », « Chute », « Annonciation », « procession »)
  qui n'ont pas d'événement propre dans N.
- **13 faits appuyés sans correspondant :** la dispute des apôtres (Lc 22:24, dans le passage) manque dans N (F086,
  F087) ; de même les flambeaux (F079), le discours après la Cène (F095, F096), le but de la métamorphose d'Io (F145 ; le
  schéma n'a pas de relation de cause), la musique qui endort Argus (F152) et le rôle de chasseur d'Actéon (F157).
  Les autres (F008, F011, F040, F073, F133) sont des moments de représentation ou des états. N n'est donc pas une référence complète : une absence dans N ne vaut pas « non dit ».
- **Statut différent (F056, F093, F138, F139, F177).** Pour F138 et F177, X-ic admet une mort que le texte fait
  comprendre (sanglier « iacentem », VIII, 422 ; « the great boar's death » chez More) et N la laisse `indetermine`.
  C'est une divergence entre deux annotations du même texte, non tranchée ici.
- **Divergences entre versions** (`DIVERGENCES_FAITS.tsv`) : l'appui change pour 4 (F094 paiement ou convention ; F150
  porté par le seul anglais, plus long, avec F151 ; F144 agent absent en français ; F174 perception des nymphes absente
  en anglais) ; 11 ne changent qu'une désignation (Crâne et Calvary pour Golgotha, Atalante non nommée en latin…).

## 4. Conséquences pour une annotation fiable (constats et questions, sans décision)

1. **Absences de composition.** Constat : « seul », « sans » portent sur l'image. Question : ces négations doivent-elles
   n'être confrontées qu'à la description de la figure, et jamais à N ?
2. **Attributs, instants, rôles.** Constat : une description peut légitimement dire « échelle », « bannière », « un bras
   encore cloué », que le récit ne dit pas ; exiger un fait N rejetterait un code correct, et c'est souvent ce trait qui
   choisit la sous-notation. Question : l'annotation doit-elle porter, par trait, la couche qui l'atteste ?
3. **Récit attendu d'une description.** Constat : un libellé ne garantit pas que la figure montre ou que le texte dise
   l'événement nommé ; « adorer » (F044), « tenter d'empêcher » (F142), « concevoir » (F041) sont des qualifications.
   Question : un verbe de libellé peut-il être compilé en type d'événement sans statut propre (lien avec Q-R5) ?
4. **Noms.** Constat : Salomé, Adam, Ève, Golgotha ou Atalante peuvent manquer au passage ou à une version. X-ic a jugé
   « Adam est présent » appuyé (le passage dit « son mari ») et « Salomé danse » indéterminé. Question : quelle règle
   d'identification nominale, et à quelle couche appartient-elle ?
5. **Méta-énoncés.** Question : les sortir du dénominateur d'une mesure « texte contre iconographie » (catégorie déjà
   marquée à la découpe) ?
6. **Accomplissement.** Question : quelle norme commune à X-ic et N pour un événement compris mais non dit ?
7. **Bornes des passages.** Constat : F081 manque de peu (le verset suivant), F097 cite un chapitre absent. Question,
   pour une étude future seulement : ajouter aux bornes les références citées par les libellés, écrites avant tout
   jugement ?

## 5. Littérature et sources externes

Textes non consultés directement sauf mention : les apports viennent de notices et de sources secondaires.

| référence | vérification | apport |
|---|---|---|
| E. Panofsky, *Studies in Iconology: Humanistic Themes in the Art of the Renaissance*, New York, Oxford University Press, 1939. [notice](https://biblio.ub.uni-heidelberg.de/cranach/Record/KXP-PPN1131254864) | notice vue en résultat de recherche | distingue sujet naturel, sujet conventionnel (iconographie) et signification ([synthèse secondaire](https://en.wikipedia.org/wiki/Erwin_Panofsky)) ; nos faits conventionnels relèvent du deuxième niveau (ma conclusion) |
| M. Schapiro, *Words and Pictures: On the Literal and the Symbolic in the Illustration of a Text*, La Haye, Mouton, 1973, 108 p. [notice](https://ci.nii.ac.jp/ncid/BA03521885) | notice consultée | objet même de la question (l'illustration d'un texte, littéral et symbolique) ; contenu non vérifié |
| K. Weitzmann, *Illustrations in Roll and Codex: A Study of the Origin and Method of Text Illustration*, Princeton University Press, 1947. [recension](https://core-cms.cambridgecore.org/core/journals/traditio/article/kurt-weitzmann-illustrations-in-roll-and-codex-a-study-of-the-origin-and-method-of-text-illustration-studies-in-manuscript-illumination-2-princeton-university-press-1947-pp-viii-219-205-plates-1200/7637D66F8EA943F4BD513214F270020C) | notices et recensions vues en résultats | méthode reliant les cycles d'images à des textes ; contestée ensuite, d'après des sources secondaires |
| S. Shatford, « Analyzing the Subject of a Picture: A Theoretical Approach », *Cataloging & Classification Quarterly*, 6(3), 1986, p. 39-62. [notice](https://synapsesocial.com/papers/W2142468277) | notice vue en résultat ; DOI non vérifié | d'après des sources secondaires, sépare ce que l'image montre (générique, spécifique) de ce qu'elle évoque : parallèle utile à la couche « figure » |
| H. Brandhorst et E. Posthumus, « Iconclass: a key to collaboration in the digital humanities », dans C. Hourihane (dir.), *The Routledge Companion to Medieval Iconography*, Routledge, 2016 (mention 2017 chez l'éditeur), p. 201-218, doi 10.4324/9781315298375 (ouvrage). [notice](https://open-epihub.cnr.it/bibliography/SET9PGIQ) | notice consultée | histoire d'Iconclass et de son usage ; je n'y ai rien vérifié sur le rapport aux sources textuelles |

Sources des traditions citées dans la typologie :

- Eschyle, *Prométhée enchaîné*, trad. H. W. Smyth (Loeb) : le taon d'Io. [page consultée](https://www.theoi.com/Text/AeschylusPrometheus.html).
- Lucien, *Dialogues marins*, 14, trad. Fowler : le monstre pétrifié. [texte](https://sacred-texts.com/cla/luc/wl1/wl144.htm), vu en extrait de recherche seulement.
- Flavius Josèphe, *Antiquités juives*, XVIII, 5, 4 : le nom de Salomé, d'après [une source secondaire](https://en.wikipedia.org/wiki/Salome).
- Distribution des présents aux pauvres (F026) : une notice de manuscrit de la traduction de Nicholas Love des
  *Meditationes* la mentionne (extrait de recherche, page fermée) : **non vérifiée**.

Non retenu faute de vérification : l'article de L. D. Couprie (*Art Libraries Journal*, 1983) ; l'hôte
`core-prod.cambridgecore.org` n'est pas accessible depuis cette session.

## 6. Second annotateur : nécessité et coût (non lancé)

La classe d'un fait dépend d'un jugement (convention, tradition, interprétation). Proposition : un annotateur aveugle
(sans ce classement ni les jugements X-ic détaillés), avec la liste des 10 classes et la règle de priorité, sur les 59
faits et les passages des 16 épisodes (environ 110 Ko, soit de l'ordre de 40 000 jetons en entrée et 5 000 en sortie) ;
quelques minutes d'exécution, puis adjudication des désaccords par l'orchestrateur ; publier l'accord et κ. Même chose
pour l'appariement avec N (190 faits), moins urgent.

## 7. Limites et licences

- Un seul lecteur, non aveugle ; 20 épisodes choisis par fréquence Wikidata, très centrés sur la Passion ; libellés
  découpés par un seul lecteur (X-ic). Rien ici ne mesure ce que montrent des œuvres réelles ni ce que disent leurs
  descriptions.
- « Aucun » dans l'appariement est une absence de ma recherche dans N, pas une preuve.
- Licences : libellés Iconclass (`iconclass-data`), CC0 1.0 ; Louis Segond 1910 et KJV, domaine public (eBible.org ;
  lettres patentes pour la KJV au Royaume-Uni) ; Ovide latin et anglais (Perseus), CC BY-SA 3.0 US d'après la page,
  mention non commerciale dans l'en-tête TEI (**non arbitré**) ; Nisard (Wikisource), CC BY-SA 4.0. `HORS_PASSAGE.tsv`
  contient des extraits LSG et Perseus et hérite de ces conditions. Aucune ressource nouvelle téléchargée.

## Fichiers

`TYPOLOGIE.tsv`, `CORRESPONDANCES_N.tsv`, `DIVERGENCES_FAITS.tsv`, `HORS_PASSAGE.tsv`, `CROISEMENTS.md`,
`EMPREINTES.tsv`, `scripts/`.

## 8. Second classement, adjudication et typologie finale (22/12)

Classement B à l'aveugle : `classement_B/` (consigne `CLASSES.md`, sortie `CLASSEMENT_B.tsv`). Accord brut 48/59
(81,4 %), κ = 0,78 (les intervalles supposent des faits indépendants, ce qui est faux, cf. § 1). Adjudication des 11
désaccords et examen de 4 accords fragiles (F063, F066, F068, F151) par un auditeur distinct des deux annotateurs.

| classe finale | faits | écart avec le premier classement |
|---|---|---|
| attribut, geste ou figure conventionnels | 15 | +2 |
| absence de composition | 8 | = |
| tradition ou autre source | 7 | −1 |
| énoncé sur la représentation | 7 | = |
| appui hors du passage retenu | 7 | F041 entre, F043 sort |
| instant ou état non narré | 6 | +1 |
| interprétation théologique ou dévotionnelle | 4 | −1 |
| rôle complété par inférence | 2 | −2 |
| imprécision du libellé | 2 | +1 |
| ajout de lieu | 1 | = |

Frontières qui restent fragiles : attribut conventionnel contre autre source (F143, F188, F189 : aucune provenance
vérifiée ; classés par la nature du contenu, ce qui sépare F188 de F189, deux faits d'un même motif) ; instant non
narré contre fait appuyé (F063, F066, F068, F134 : dépend de la norme d'accomplissement et d'état résultant, question
6 du § 4, non tranchée) ; F151 dépend des bornes de la version anglaise.

Sensibilité recalculée sur la classe 3 finale : en tenant pour appuyés les 7 faits « appui hors du passage retenu »,
52/190 = 27,4 % [21,5 ; 34,1]. La lecture du § Synthèse, point 3 (5 nets, 2 partiels) portait sur la composition
antérieure de la classe. Le chiffre publié de X-ic (59/190 = 31,1 %) reste inchangé.

**F066, limite du protocole X-ic (décision de l'orchestrateur).** L'assertion découpée « Christ is laid down. » est dite
dans le passage (mise au tombeau), mais le libellé complet (« ~ descent from the cross ») la situe au pied de la croix,
et l'adjudication de X-ic a jugé ce sens (`indetermine`). La règle de découpe retire ce qui suit `~` et peut donc
priver l'assertion du contexte qui fixe son sens. Le jugement de X-ic est conservé (il suit le sens du libellé, qui est
ce que la notation affirme) ; si on le comptait appuyé, le taux serait 58/190 = 30,5 % [24,4 ; 37,4]. Pour une reprise
de X-ic, la règle de découpe devrait garder le renvoi `~` comme contexte de l'assertion.

**Point 6 de la synthèse (exigence d'accomplissement).** Constat retenu, sans transfert : X-ic juge si le récit appuie
l'assertion ; N n'écrit un accomplissement que si le texte l'affirme (consigne du 20/12 : ne pas présumer un
accomplissement). Les deux jugements restent dans leurs couches ; la divergence est une relation documentée
(`CORRESPONDANCES_N.tsv`), pas une correction à propager.


## Archive (branche donnees/banc-graphes)

Dans cette copie archivée, les citations des versions Perseus d'Ovide (latin et anglais) sont remplacées par une
mention, tant que leur licence n'est pas tranchée ; les empreintes de `EMPREINTES.tsv` sont celles des fichiers de
travail complets (hors archive).
