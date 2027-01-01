# Ce qu'une notice dit de l'œuvre sans le montrer (spécification 1.4, 1/1, options désactivées)

**Origine.** Une mesure sur 1 400 notices neuves (31/12, jugements par modèle, conventions de
`docs/PERIMETRES_INDEXATION.md`) a donné, pour la meilleure case du moteur, 19 % de codes justes en anglais et 31 % en
français. Sur 240 codes jugés par langue, 106 sont de simples mentions et 28 ne valent que pour l'œuvre en anglais ;
24 et 55 en français. Cause : une notice sans genre déclaré est lue comme la description d'une image. Ces notices servent au
réglage ; la qualification se fera sur d'autres.

**Deux options, indépendantes.** `discours` applique D2, D3 et D4 ; `recit_passe` applique D1 et ses corrections de grammaire. Elles ont
été séparées après avoir vu les notices de développement (§ 4) : D1 y fait quatre des cinq pertes et n'apporte presque rien en français. Elles se
qualifient séparément.

## 1. Le principe

Une proposition d'une notice parle de la scène, ou de l'objet : qui l'a fait, quand, avec quoi, à quoi il sert. La grammaire le dit
souvent : le temps du verbe, le groupe qui nomme une personne par son métier, le démonstratif qui montre l'objet décrit,
l'énumération sans verbe de matières et de techniques. Ce que le texte rattache à l'objet n'est pas figuré.

**Une règle ne fait que retirer.** Elle change `portee represente` en `portee non_ancre`, et rien d'autre. Elle n'écrit
jamais `oeuvre`, que l'atome `genre` accepterait. Elle ne touche pas une assertion de `polarite neg` (I-RETRAIT,
`docs/FIGURATION_ET_MENTION.md`, § 1).

**Une règle cède devant une ancre.** Si l'ancrage restreint en vigueur (`docs/CHANTIER_R.md`, § 4.1), appliqué au même texte,
donne `represente` à l'assertion, elle le garde (« This image depicts the performance artist X » : l'artiste est figuré). Seule D4 n'y regarde pas.

**Aucune liste de mots pleins dans le moteur.** Les classes sont des synsets racines de WordNet, fermés par hyponymie, lus par
WOLF en français, dans `oedipamaas/k/figuration_lexique.pl`. Un seul sens dans la classe suffit : la règle ne fait que retirer. Une
ressource absente est une erreur. Pour un nom commun, on lit les sens de son lemme et ceux de sa forme en minuscules :
l'analyseur donne « draw » pour lemme au nom « drawing ».

**Retirer un nom**, c'est retirer son entité, ses `nom/4` et ses propriétés.

## 2. Les règles

Options `discours` et `recit_passe` de `OEDIPAMAAS_SURETE`, désactivées par défaut, sur le chemin du noyau, quand l'ancrage est acquis par construction.
Elle ne change rien quand il est déjà requis.

**D1, le récit.** Une assertion d'une proposition au passé fini est retirée : c'est l'expérience `passe_narratif`, reprise telle quelle, avec
trois corrections de grammaire, qui valent sous `recit_passe` seulement. Une assertion niée n'est pas réécrite (le § 1 l'emporte) :
- en français, être + participe passé n'est un passé composé que pour les verbes qui se conjuguent avec être (classe grammaticale
  `auxiliaire_etre` du lexique de lecture) ou les pronominaux. « Elle est accompagnée d'un enfant » est un passif présent ;
- une forme en `-it` d'un infinitif en `-ir` ou `-ire` (« écrit », et « guérit » que l'analyseur ramène à « guérire »), à la troisième personne du singulier et sans auxiliaire, analysée au passé simple, est aussi un présent
  (« il bénit », « elle saisit »). Elle n'est pas tenue pour passée. « Partit » et « ouvrit » en bénéficient à tort : on retire moins ;
- en anglais, un nom commun sans déterminant ne suffit pas à établir une phrase au passé : la forme en `-ed` qui le suit est un
  participe de titre (« Nude seated on a bed », « Woman dressed in white », « Peasants gathered around a fire »). Un premier mot lu comme nom propre, seul, vaut
  nom commun s'il en est un dans la ressource. « Interest renewed » et « Artists worked »
  en bénéficient à tort : on retire moins.

**D2, le praticien nommé.** Un nom dont un sens est de la classe `praticien` (racines : painter, sculptor, photographer,
printmaker, engraver, draftsman, illustrator, plus le synset artist lui-même, sans ses hyponymes) est retiré :
- s'il est désigné (`designe/2` : règle X2 en vigueur, « the artist ») ou possédé (`nmod:poss`, « his painter ») ;
- ou s'il forme un groupe avec un nom propre : apposition ou `flat` dans un sens ou dans l'autre, `compound` d'un nom propre (« the British artist
  X », « X, a master draftsman »), attribut dont le sujet est un nom propre (« X is an artist »), ou complément en « as » /
  « comme » / « en tant que » d'un verbe sans objet dont le sujet est un nom propre.

« Un peintre à son chevalet » reste figuré, comme « a Paris painter » (le nom propre est le complément) et le modèle de « Anna paints
her brother as a sculptor ».

**D3, l'objet désigné.** Un nom commun `T`, qui n'est pas un nom de pont (`nom_de_pont/1`), est retiré :
- D3-a : s'il a un déterminant `PronType=Dem`, et un sens d'artefact ou d'écrit (fichiers `noun.artifact`,
  `noun.communication`) : « this cup », « cette assiette ». Il ne l'est pas si le même lemme est déjà apparu avec un déterminant indéfini,
  ni s'il a un sens de personne ou d'animal (`noun.person`, `noun.animal` : « this dog » a aussi un sens d'objet) ;
- D3-b : s'il **nomme une œuvre** : il est de la classe `oeuvre` (`support_ou_representation`, plus les racines art, printmaking) et n'a
  aucun sens de personne ni de lieu (`noun.person`, `noun.location` : la Vierge, le nu, le paysage disent le sujet) ; et s'il est sujet défini
  ou possédé (« the sculpture », « her sculptures ») ou précédé de « each » / « chaque » ;
- D3-c : si `T` relève de D3-a ou D3-b, ses compléments (`nmod` sans préposition de lieu, `compound`) qui nomment eux-mêmes une
  œuvre, et leurs `compound` (« this set of fan paintings ») ;
- D3-d : s'il est l'œuvre désignée de la règle X2 (`designe/2`, hors objet d'une action de figure), quand le lien avec l'œuvre est établi
  (`l_oeuvre_certaine/1`, ou il nomme une œuvre et n'est pas l'objet d'un verbe : « une femme ouvre la fenêtre ») : un sens seulement possible de création y rangerait les fruits, la colonne et le livre ; ou le
  sujet d'une figuration de X2 (« une affiche montre… »), s'il nomme une œuvre ou a un sens d'écrit (`noun.communication`) ; ou le contenant de la
  scène de X2 (« dans une photographie, … »). Ils sont écrits ici `non_ancre`.

**D4, la fiche technique.** Une phrase sans verbe conjugué hors d'une subordonnée ou d'une participiale, dont la racine n'a ni sujet, ni objet, ni auxiliaire, dont la racine n'a pas de déterminant et n'est pas un nom de pont. Sa
**liste** est faite de la racine et de ses `conj` ; ses **compléments**, des `nmod`, `appos`, `compound`, `flat` et `obl` nominaux
de la liste, avec leurs `conj` et `nmod`. Soit la classe `matiere_ou_outil` (racines : writing implement, nib, ink, pigment, coloring
material, paint, applicator, fabric, paper comme matière, metal, plant material, building material, plumbago). Un nom absent de la ressource est neutre ; il compte hors des deux classes. La phrase est une fiche
technique si :
- la racine nomme une œuvre (D3-b : « Dessin au crayon », et non « Vierge et Enfant ») ; ou
- deux noms au moins de la liste et des compléments sont de la classe `matiere_ou_outil`, ou un seul avec un nom neutre, et au plus la moitié de la liste est
  hors des deux classes (« Plume et encre brune », « Fusain sur papier »).

La carte à jouer et ses hyponymes (roi, reine, valet), que WordNet range sous la matière papier, sont hors de la classe ; de
même la danse, hors de la classe `oeuvre` : elle est un art et un sujet (« Danse paysanne »).
On retire alors, dans la liste, les noms qui sont de `matiere_ou_outil` ou qui nomment une œuvre ; dans les compléments, ceux de `matiere_ou_outil` seulement (« Projet
d'architecture » garde l'architecture). « Dessin d'un lion » garde le lion ; « Petites fleurs
jaunes » ne change pas. L'analyseur se trompe souvent sur la catégorie de la racine (« Fusain » en adjectif, « Lavis » en verbe) :
la règle accepte toute catégorie, pourvu qu'il n'y ait ni sujet, ni objet, ni auxiliaire.

## 3. Invariants et tests

- **Sans l'option**, la sortie est identique à l'octet.
- **Retrait seul** : aucune assertion ajoutée ni supprimée, aucun changement hors `represente` vers `non_ancre`.
- **Ancre** : pour D1 à D3, aucune assertion ancrée par l'ancrage restreint n'est retirée.
- Les tests viennent d'un autre agent que l'implémenteur, sur des phrases construites, dans les deux langues : pour chaque règle, un
  cas retiré, un cas voisin gardé et un cas ancré, avec les exemples ci-dessus.
- Un code peut encore se renforcer par la perte d'un concurrent positif (`docs/FIGURATION_ET_MENTION.md`, § 1) : la mesure compte ces transitions,
  et I-REFUTATION reste une condition de l'activation.

## 4. Ce qu'on en attend, et ses limites

Pertes connues, trouvées en revue et gardées :
- le peintre ou le sculpteur désigné est retiré même s'il est le sujet (« Le peintre travaille à son chevalet ») ou l'attribut iconographique
  d'un saint (« Saint Luc, peintre ») ; « tiroir » et « drawer » ont un sens de dessinateur ;
- un objet montré avec un démonstratif ou une statue sujet peut être dans l'image (« this church overlooks the river », « the statue stands in a
  garden ») ;
- « la feuille flotte sur l'eau » : « feuille » est un mot de l'objet dans X2 ;
- en anglais, un titre au participe dont le sujet est un nom propre (« John the Baptist seated in the wilderness »), que l'analyseur lit au passé ;
- en anglais, « put » et « lay » présents sont lus comme passés ;
- avec l'expérience `passe_narratif`, les corrections de D1 valent aussi pour elle : elle retire alors moins qu'elle seule.

Sur les 480 codes de développement jugés (jugements par modèle), au niveau de la lecture :

| codes retirés | anglais, justes (sur 46) | anglais, non justes (sur 194) | français, justes (sur 75) | français, non justes (sur 165) |
|---|---|---|---|---|
| D1 (`recit_passe`) | 2 | 54 | 2 | 6 |
| D2, praticien | 0 | 30 | 0 | 1 |
| D3, objet | 0 | 13 | 0 | 13 |
| D4, fiche technique | 0 | 0 | 1 | 21 |
| D1 à D4 | 2 | 83 | 3 | 38 |

Avec les deux options, la précision passe de 19 % à 28 % en anglais et de 31 % à 36 % en français. Ces notices ont servi à écrire les
règles et à les séparer : ces chiffres ne prouvent rien.

Restent hors de portée, et le sont dit : les vérités générales (« teabowls are important tools »), les comparaisons (« recalls
Song pieces »), les inscriptions recopiées, les sens étrangers au texte (53 et 65 des codes jugés, la première cause en français).

**Mesure.** Critère F1 à F5 de `docs/PERIMETRES_INDEXATION.md`, sur des notices neuves, préinscrit avant tout tirage. **Résultat du 1/1 :
`discours` 1.4 échoue dans les deux langues** (`docs/mesures/DISCOURS_0101.md`). Elle retire surtout des codes faux, mais perd trop de justes, le plus souvent
quand l'œuvre montre un artiste. L'option reste désactivée ; `recit_passe` n'a pas été mesurée.
