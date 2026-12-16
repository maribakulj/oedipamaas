# Lot 06 : difficultés de la lecture première (arbitre A6)

Lecture première, écrite d'après la feuille seule (GUIDE_ADJUDICATION § 3), guide v2.1, errata E-1 à E-8, journal R-1 à R-27
(sha256 58e44c51…f7f, vérifié). 52 fiches dans `premiere/`, toutes validées : schéma 2.1 (Draft 2020-12), contrôles croisés
du § 10, R-F1 (validateur : brouillon `arbitre_A6/valider.py`). Aucune escalade bloquante : chaque feuille était complète
et lisible, et chaque fiche a pu être écrite valide. Rien n'est scellé ici.

## 1. Critères généraux adoptés que ni le guide ni le journal ne donnent

Ce sont des choix de lecture première, pas des règles : ils sont à juger au second temps.

- **G1. « 's » ou possessif devant un nom d'action ou d'état.** Le D4 est relevé à la lettre du 2.1 (« 's » sans restriction),
  comme R-19 le fait pour « of ». Dans Φ, il n'y a pas de possession : le rôle du 5.6 (agent ; patient pour un état).
  Unités : 613fc969, 98305b41, ddcdde56, 01697854, 422a42cb (« son choix »).
- **G2. Le rattachement fixé par le parent qualifié, sans mot du libellé** (lettres doublées) : une relation ou un rôle sans
  `mots`, marqué `herite: true` et `non_distinctif`. Unités : c413af08 (lex:en, mot du parent 25II15), e9595039 (lex:of),
  995aa293 (rôle agent).
- **G3. Le lemme d'un adjectif** est au masculin singulier (lex:traversier, lex:juif, lex:monumental) ; R-1 l'exclut, et le
  guide ne dit rien.
- **G4. Un enfant qu'aucune lecture admise ne couvre** n'exclut rien (pratique de R-19 et de E-8). Le renvoi est hors de Φ,
  et un mot hors de la liste du 4.9 n'est pas une rubrique. Unités : 1337690d, 45080d52, 01697854.
- **G5. Un ordre religieux nommé** (« l'ordre des Servants », « the Franciscan Order », « un Ordre ») est une institution,
  non une figure : pas de D4, mais une relation lex:de / lex:of. Unités : bc1df206, 96e81815, 8166caf9.
- **G6. Une suite de titres séparés par des virgules seules** (« ermite, pèlerin, prince breton ») relève de R-15 (des
  appositions, des types). Avec « et » / « and », c'est un D1 `epithetes_coordonnees` (3.12). Unités : 459c9758 (R-15),
  fe460a60, 5a9c8e15, 96e81815 (3.12).
- **G7. Le gabarit « aspects spécifiques ~ saint » ou « aspects spécifiques ~ St X »** donne un seul `theme` : sujet la figure
  nommée, conjointe, et aspect les aspects spécifiques. Le schéma « X ~ Y » à la lettre du 4.3 mettrait la figure dans
  l'aspect. Unités : fe460a60, 8166caf9.
- **G8. Le contenu d'un ordre ou d'une parole à objet nominal**, et le but introduit par « pour » ou « for », sont un
  concept d'un seul type composé, sans participants. C'est R-13 étendu à un objet nominal, avec R-25 et R-27. Unités :
  d643ec03, 33b4c485, 50fcee28, 95978174 (but), dcd7f4da (sorte seulement).

## 2. Unités en difficulté (une phrase chacune)

- **613fc969** (73F2147) : « after the discovery of Peter's escape » est écrit en `source_texte`, partie du récit désignée par le
  temps (3.10), ce qui rend non représentable une scène par ailleurs exprimable ; c'est un choix fort.
- **553e4dd1** (45B433) : « autres » renvoie aux termes coordonnés, non aux sœurs ; le résidu, absorbé par l'union, n'est
  pas écrit (lecture équivalente), contre la lettre du 4.5 (qui donnerait L4) ; par la règle du 3.2, ce sont des synonymes
  (l'anglais a deux termes).
- **50fcee28** (83(OVID, Metamorphoses V:385-424)) : « Calliope sings: … » est lu comme un discours rapporté (5.6), et
  l'épisode chanté n'est pas figuré. Toutes les sœurs suggèrent pourtant des épisodes figurés ; seule la règle du 5.6
  écarte cette lecture.
- **95978174** (98B(JUBELLIUS TAUREA, T.)68) :
  - « et puis » est écrit comme un élément `autre` de succession, ce qui rend la lecture non représentable (limite
    `autre`) ;
  - la clé à virgule est refusée par cle_nom (E-3) : « JUBELLIUS TAUREA T. » à la manière de R-2, puis la forme du
    libellé ;
  - le D1 de deux verbes a la fonction `autre`.
- **9e44861d** (71F21882) : « Abimélek a la tête fracassée » ; l'appartenance dite par « avoir » est écrite en relation
  lex:avoir, et pas de D2 à la lettre (chaque verbe n'a qu'une figure).
- **422a42cb** (33CC333) : le D1 « richesse et jeunesse » (options d'un choix, toutes deux exigées) n'a pas de fonction dans
  la liste, d'où `autre` ; le rôle theme des options est un choix personnel.
- **f3ec2395** (31A26212) : le D1 « une jambe devant l'autre, un genou plié » (deux traits de posture) a la fonction `autre` ;
  la figure qui « allonge une botte » n'est pas écrite.
- **6759a39b** (48AA98312) : « stylisé » est rattaché à l'ornement (accord français), dans l'aspect ; l'anglais ne tranche
  pas.
- **d53531ba** (92C35) : « activités et relations … de Diane » est lu comme un nom d'action, ce qui donne un rôle et pas
  de D4 ; « relations » rend ce choix douteux.
- **9af1b315** (92I7117) :
  - « as patron of » est mis en disjonction avec le theme des aspects ; l'enfant « triumph » exclut la conjonction ;
  - le « of » partitif de « one of the Gorgons » est relevé en D4 à la lettre.
- **8633f989** (26F22) : « 'Pruina' » est lu comme un nom (5.3), alors qu'on pourrait y voir un concept marqué (5.4).
- **a295911a** (98C(CORNELIA)51) :
  - « Tiberius and Gaius S. Gracchus » donne un D13 `autre` (le nom de famille restitué) ;
  - « two » s'écrit par deux référents distincts, sans collection ;
  - la relative au plus-que-parfait est écrite dans Φ.
- **2cd3ddd5** (94L3322) : les Hespérides sont lues comme des figures (D4), alors que la sœur 94L3321 emploie le nom comme un
  lieu.
- **e9595039** (41AA193) : le D9 « civic architecture: inside » est lu en `contexte_restrictif` ; l'intérieur devient un
  référent relié sans mot.
- **5645ea4f** (43C941) : « en groupe » n'est pas un D5 ; le rattachement de « de gens » (à « danses » ou à « groupe »)
  reste douteux.
- **45080d52, 1337690d, 01697854** : des enfants ne sont pas couverts par la lecture littérale (G4).

## 3. Escalades

Aucune au sens de la consigne de délégation : aucune feuille incomplète, et aucune contradiction du guide n'a empêché une fiche
valide. Un seul cas de clé `cle_nom` refusée, 95978174 : j'ai appliqué la pratique de R-2.

Points de principe à signaler à l'orchestrateur, sans les trancher :
- **(a)** Le libellé d'épisode dont les enfants sont des sous-scènes (G4).
- **(b)** Le cadre « X sings: » des Métamorphoses (50fcee28).
- **(c)** La succession « et puis » (95978174).
- **(d)** Le « autres » relatif aux termes coordonnés (553e4dd1).
