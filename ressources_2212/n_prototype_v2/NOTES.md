# Prototype narratif N : faits des versions du domaine public (Ovide, latin et anglais)

Annotateur sémantique, 22/12/2026. Huit épisodes d'Ovide. Versions : `lat_magnus1914` (Magnus 1914) et
`en_riley1851` (Riley 1851), fichiers `ovide_domaine_public/SOURCES/`. Schéma : `../SCHEMA.md`. Méthode : `../NOTES.md`.
`../faits.tsv` n'est pas modifié. Statut de tous les faits : `connaissance_non_attestee` (aucun relecteur humain).

## Fichiers

- `faits_lat_en.tsv` : 1941 faits, 8 colonnes comme `faits.tsv`.
- `DIVERGENCES_lat_en.tsv` : 29 lignes, entre ces deux versions et le français existant (`ovide_fr_nisard1850`).
- `ECARTS_ANCIENNES_VERSIONS.tsv` : 211 lignes. Faits perdus, nouveaux, et citations latines remplacées, avec la raison.

## Méthode, et ses limites pour l'indépendance

- **Latin : annotation par transfert, non à l'aveugle.** Chaque fait Perseus a été repris si sa citation se retrouve
  dans Magnus 1914 (casse, ponctuation, diacritiques et assimilations neutralisées pour la recherche ; la citation écrite
  est la sous-chaîne exacte du nouveau texte). Les anciens faits ont été relus en regard du nouveau texte. Les citations
  touchées par une leçon différente sont réécrites à la main. Une erreur de l'ancienne annotation passée inaperçue à la
  relecture est donc reconduite.
- **Anglais : annoté sur Riley,** terme par terme avec une citation choisie à la main. L'annotateur avait sous les yeux
  les faits français (identifiants, granularité) et les anciens faits More.
- Références : latin `Mét. <livre>, <vers>` d'après la marge de l'édition. Anglais :
  `Mét. <livre> (Riley 1851, non numérotée), paragraphe N du passage`. C'est un écart à l'ancienne forme « ligne N » :
  Riley est en prose, une ligne du fichier est un paragraphe, et les lignes vides ne sont pas comptées.
- Identifiants d'événements : ceux du français pour le même événement. **Aucun identifiant nouveau** n'a été nécessaire.
  e90-e100 (94P21), e24-e25 (97CC6), e26-e27 (92C35211) et e15 `restore_form` (97CC6), propres à More, disparaissent.
- Voix passive sans agent : aucun rôle `agent` n'est écrit à partir d'elle (92C421 e17 ; 94P21 e67 en latin et e71 en
  anglais), comme 97CC6 e9 en français dans l'ancienne annotation. Les autres passifs hérités n'ont pas tous été
  recontrôlés sur ce seul critère.

## Comptes par épisode et version

| épisode | fr (existant) | lat Perseus | lat Magnus 1914 | en More | en Riley |
|---|---|---|---|---|---|
| 94N32 | 142 | 141 | 141 | 142 | 142 |
| 92C421 | 78 | 78 | 77 | 78 | 77 |
| 97CC6 | 90 | 91 | 91 | 102 | 91 |
| 97C1 | 90 | 90 | 90 | 90 | 90 |
| 92B423 | 62 | 63 | 63 | 62 | 63 |
| 96A1821 | 77 | 77 | 77 | 77 | 77 |
| 92C35211 | 76 | 77 | 77 | 76 | 77 |
| 94P21 | 352 | 353 | 352 | 412 | 356 |

Total : latin 968, anglais 973. La granularité est celle du français de chaque épisode (94P21 reste plus fin que les
autres, comme dans l'ancienne annotation).

## Contrôles

Passés sur `faits_lat_en.tsv` : 8 colonnes partout ; ids uniques ; statut unique ; foncteur égal à la sorte ; chaque
citation figure dans le corps du fichier source de sa version (aux blancs près) ; aucune citation de plus de 25 mots ;
aucune citation présente deux fois dans son passage (la référence n'est donc pas ambiguë) ; chaque événement déclaré une
seule fois, avec exactement un `accomplissement` ; aucun rôle, ordre, lieu ou temps sur un événement non déclaré ; aucun
doublon de terme dans une version. `swipl`, `term_string` puis `ground/1` et `compound/1` : 1941 termes lus, 0 fautif
(contrôle vérifié sur un terme mal formé et un terme à variable, tous deux refusés).

Ces contrôles sont mécaniques. Ils ne montrent pas que la citation **porte** le fait : ce point n'a qu'un lecteur.

## Points à signaler

1. **Riley attribue à Jason le geste de Méléagre** (94N32, e33) : « {Jason} himself, placing his foot upon it ». Le mot
   est suppléé par le traducteur (accolades dans `brut/pg26073.txt`, retirées du fichier source). Le fait est écrit tel
   que le texte le dit. En conséquence, le meurtrier de Plexippe (e36) reste `'warlike prince'`. La suppression des
   accolades fait perdre au fichier source la marque d'un ajout du traducteur.
2. **Latin, 97C1 :** le fichier Magnus contient les vers 3.251-252 ; la mort d'Actéon (e20) passe de `indetermine` à
   `accompli`. La réserve de `../NOTES.md` sur le passage tronqué ne vaut plus pour cette version.
3. **Latin, 94P21, v. 4.749 :** « ut erant iactata » (passif) au lieu de « iterant iactata » ; l'agent de e67 disparaît.
4. **Anglais :** sur les 112 termes More non repris, 68 viennent des bornes du nouveau passage (94P21, 97CC6,
   92C35211) et 44 de la traduction ; la colonne `raison` les distingue (préfixe « Bornes »).

## Doutes (non lissés)

- **94N32 e27, anglais :** « his rash courage was the destruction of Ancæus » est codé `accompli` (mort dite). On peut
  soutenir `indetermine`, comme pour le latin « nocuit ».
- **92B423 e11, anglais :** « could fain wish » est codé `indetermine` ; on peut y lire un souhait effectif.
- **92C421 e14, anglais :** « half dead » ; la mort n'est tirée que de « the representation of thy death ».
- **94P21, anglais :** `theme` de e4 codé `sword` pour « crooked weapon » (« crooked sword » vient plus loin) ;
  « its wings » (e49) désigne grammaticalement le monstre.
- **94P21 e67, anglais :** l'agent `nymphs` repose sur « raise seed again from them scattered on the waves » ; les nymphes
  sont sujet de « raise », la dispersion n'est qu'un participe.
- **Identités non dites.** La convention de `../NOTES.md` écrit des identités tirées du contexte (« son of Œneus » =
  Méléagre, « Dictynna » et « Cynthia » = Diane, « Titanian Goddess » = Diane, « descendant of Abas » = Persée,
  « greatest of the Deities » = Jupiter, « warlike Virgin » = Minerve, « son of Cinyras » = Adonis). Le guide de
  référence les tiendrait pour des hypothèses d'`identite`. Le schéma de N n'a pas de colonne pour le marquer : la
  convention est conservée pour la comparabilité. Décision de schéma à prendre si N doit porter cette distinction.
- **Français :** l'alignement est fait sur la transcription `ovide_fr_nisard1850` actuelle. Si elle est retranscrite
  depuis un scan, les divergences sont à recontrôler.

## Assemblage de `faits_v2.tsv` et passage du français au scan de 1850 (22/12/2026)

Rôle : annotateur sémantique. Les sections ci-dessus sont inchangées ; là où elles parlent du français
`ovide_fr_nisard1850`, la présente section les remplace.

### Fichiers

- `faits_v2.tsv` : 4473 faits (bible 1565 : `lsg1910` 782, `kjv1769` 783 ; `ovide_fr_nisard1850scan` 967 ;
  `lat_magnus1914` 968 ; `en_riley1851` 973). Lignes bibliques et latin et anglais inchangées. Aucune ligne Perseus,
  More ou de la transcription Wikisource.
- `IDS_FR.tsv` : 967 correspondances. Seul le nom de version change dans l'identifiant ; le numéro est conservé.
- `CORRECTIONS_FR.tsv` : 42 lignes. 30 de la liste du contrôle mécanique, 5 de casse hors liste (« L’Hyménée » : ce
  contrôle ignorait la casse), 7 citations présentes plusieurs fois dans leur passage.
- `DIVERGENCES_v2.tsv` : 10 lignes bibliques inchangées, 29 lignes d'Ovide recontrôlées.
- `EMPREINTES.tsv` : sha256 des sources lues et des sorties.

### Décisions sur le français

- Aucun fait retiré, aucun terme modifié. Le paragraphe retiré de 97C1 (hors bornes) n'était cité par aucun fait.
- « envoie » devient « envoya » (94N32, e5) : présent de narration remplacé par un passé simple, même envoi accompli.
- « Pélagun » devient « Pélagon » : le terme ancien était déjà `pelagon`.
- « et » absent (96A1821, « elle rit de son amour, elle joint ») et « ta » devenu « la » (94P21, « la Gorgone à la
  tête ») : aucune citation de fait ne les contient.
- Autres leçons : capitales sans accent, ponctuation, « emblêmes », casse. Sans effet sur les faits.
- **Six références étaient fausses dans l'ancienne annotation** (règle « première occurrence ») : 92C421 e17 (« dit-elle »),
  97CC6 e21 (« s’écrie-t-il »), 92C35211 e13 (« Diane »), 94P21 e40 (« soudain »), e44 (« Persée ») et e51
  (« un rocher »). La citation est élargie et la référence corrigée. Une septième citation (e5, « les plaines de
  l’air ») est élargie sans changer de référence. Les 967 citations françaises sont maintenant uniques.
- Références : `Mét. <livre> (Nisard 1850), phrase P.S du passage`. P est le rang de la ligne du fichier source
  (un paragraphe imprimé par ligne), S le rang de la phrase, découpée automatiquement après « . ! ? … » (et un
  guillemet fermant) devant une majuscule ou un « « ». Ni page imprimée ni numéro de vers ; les anciens numéros de
  phrases Wikisource ne se comparent pas aux nouveaux. Un contrôle d'alignement entre les deux textes place les 961
  autres faits dans la même phrase qu'avant ; les six écarts sont les six corrections ci-dessus.

### Divergences recontrôlées

- Les 29 lignes latin, anglais, français de `DIVERGENCES_lat_en.tsv` tiennent avec le français du scan. Trois notes
  sont complétées (94N32 e19, 92C421 e17, 92B423 e11).
- Sur les 33 lignes d'Ovide de `../DIVERGENCES.tsv`, 17 subsistent, parfois sous une autre forme, et 16 tombent avec
  les nouvelles versions : `decree_offering` (e2), `choose` (e9), 92C421 e10, Mercure (97CC6 e24, e25), lettres du nom
  (e20), e13 et e15 de More, mort d'Actéon (e20), « lord of day », agent de 92B423 e11, 92C35211 e15, e12, e6, e26 et
  e27, 94P21 e42, « Aeous », et e90 à e100. La précision `lieu(e60, shore)` tombe aussi (ligne de e14, maintenue).

### Contrôles

Sur tout `faits_v2.tsv` : 8 colonnes ; ids uniques et formés comme au schéma ; statut unique ; foncteur égal à la
sorte ; citation retrouvée dans le fichier source de sa version (blancs et apostrophes neutralisés ; préfixes de verset
et de vers retirés) ; au plus 25 mots ; événements déclarés ; exactement un accomplissement par événement ; aucun
terme en double dans une version d'un épisode ; 4473 termes lus par `swipl`, tous sans variable (contrôle vérifié sur
deux lignes fautives). Aucune erreur. Ces contrôles sont mécaniques.

### Limites et doutes

- **Français non relu fait par fait.** Les 925 faits sans correction sont transférés parce que leur citation figure
  dans le nouveau texte. Une erreur de l'ancienne annotation est reconduite ; les six références fausses montrent
  qu'il en existe.
- **92C421, `role(e17, agent, venus)` (ancien n° 061) :** « dit-elle » dit que Vénus parle, non qu'elle transforme le
  sang. Le latin et l'anglais n'écrivent pas cet agent. Fait conservé ; retrait proposé.
- **92C421, `accomplissement(e14, accompli)` (n° 053) :** la citation (« solennités funèbres … mort ») ne porte la mort
  qu'indirectement ; « Adonis, glacé, qui nage dans les flots de son sang » est l'appui direct. Non modifié.
- **Bible :** 164 faits (`lsg1910` 105, `kjv1769` 59) ont une citation présente plusieurs fois dans leur passage
  (harmonies). Leur référence, prise à la première occurrence, n'a pas été recontrôlée ; le même défaut qu'en français
  est possible.
- **Noms de version :** `ovide_fr_nisard1850scan` porte le préfixe `ovide_`, `lat_magnus1914` et `en_riley1851` non.
  `SCHEMA.md` ne nomme que les anciennes versions. Rien n'a été renommé ; à harmoniser par qui décide du schéma.

Archive : dans ECARTS_ANCIENNES_VERSIONS.tsv, les citations des anciennes versions Perseus sont retirées (licence écartée par la propriétaire) ; EMPREINTES.tsv décrit les fichiers de travail complets.
