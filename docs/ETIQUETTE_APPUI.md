# Dire de quoi parle l'appui d'un code : l'œuvre, une mention, ou on ne sait pas (spécification 1.3, 1/1, option désactivée)

**Origine.** Arbitrages de la propriétaire du 31/12, § 6 : deux périmètres, le contenu et l'œuvre, et la simple mention à part. Comme filtre, l'option `discours` a
échoué (`docs/mesures/DISCOURS_0101.md`) : elle perdait des codes justes. **Hypothèse nouvelle, question nouvelle.** On ne demande plus « peut-on retirer ce code ? », mais
« sait-on dire de quoi parle le mot qui l'appuie ? ». L'échec du filtre demeure, et cette option ne permet pas de le rejouer : elle ne retire rien.

**État (1/1/2027) : non qualifiée.** Sur des notices neuves, aucune étiquette n'atteint le critère, ni en français ni en anglais (`docs/mesures/ETIQUETTES_0101.md`). L'option reste désactivée ; ne pas s'appuyer sur ses valeurs.

## 1. Ce que dit l'étiquette

Elle porte sur l'**appui**, non sur la justesse du code. « Pierre noire sur papier » appuie à tort le code de l'apôtre Pierre ; l'étiquette dit seulement, et avec raison, que
« pierre » parle ici de la technique. Trois valeurs :

| étiquette | le mot d'appui désigne |
|---|---|
| `oeuvre` | l'œuvre décrite, son type, sa matière, sa technique |
| `mention` | quelqu'un ou quelque chose que le texte cite sans le dire montré |
| `indetermine` | l'un des deux sans qu'on sache lequel, ou peut-être ce que l'image montre |

Pas d'étiquette : le moteur n'a rien reconnu. **Cela ne veut pas dire que l'appui est du contenu.**

## 2. L'étiquette d'une assertion

Option `etiquettes` de `OEDIPAMAAS_SURETE`, désactivée par défaut, sur le chemin du noyau, quand l'ancrage est acquis par construction ; sans effet sinon. Les noms reconnus sont ceux
de D2, D3 et D4 (`docs/DISCOURS_SUR_L_OEUVRE.md`, § 2), inchangés, avec les mêmes assertions (entité, `nom/4`, propriétés), la même cession devant une ancre (D2, D3) et la
même exception pour une assertion niée. Seules les assertions de portée `represente` en reçoivent une. Elle se calcule avant le retrait de `discours`, si les deux options sont demandées.

**Règles de base.** D3 et D4 donnent `oeuvre` ; D2 donne `mention`. Chacun des doutes suivants change la valeur en `indetermine` ; ils se cumulent. Pour retirer, `discours` pouvait se contenter d'un
indice ; une étiquette affirme, et doute donc plus volontiers.

*Doutes sur `oeuvre` (D3, D4) :*
- **E-pluriel.** Un nom au pluriel (`Number=Plur`) que seules D3-b ou D3-d reconnaissent : « les tableaux », « her sculptures », « in the photographs » peuvent être d'autres œuvres.
  Le démonstratif (D3-a : « these prints ») et la fiche technique (D4) désignent bien l'œuvre décrite : un nom que D3-a ou D4
  reconnaît aussi y échappe.
- **E-sens.** Un nom reconnu par D3-a ou D3-d qui n'est pas un nom d'œuvre. Un **nom d'œuvre** nomme une œuvre (D3-b), ou a un lien lexical certain avec la création, la représentation ou l'art (X2), ou est le nom même de l'œuvre
  (classe lexicale `nom_de_l_oeuvre` : work, artwork, œuvre). La liste des mots de l'objet de X2 (state, title, frame, état, titre, cadre…) ne suffit pas. Douteux : « this period », « this way », « dans cet état », « ce titre de
  noblesse », et « this cup », qu'on ne sait pas distinguer d'un objet montré. Un nom que D4 reconnaît aussi y échappe (« laine et cette soie »).
- **E-complement.** Le complément d'un nom d'œuvre en « of », « de », « du », « des », dans une fiche (D4) comme après une désignation (D3-c), peut être le sujet de l'image : « dessin d'une plume », « this photograph of a
  sculpture ». Le doute s'étend à ce qui dépend de ce complément (« gravure d'une femme avec un pinceau »). De même, un composé
  reconnu par D3-c, ou par D4 sous un nom d'œuvre (« flower drawings »), qui n'est pas un nom d'œuvre ou qui dépend d'un tel complément (« this set of lion paintings »). « Dessin à la plume », « fusain sur papier », « this bronze sculpture » gardent `oeuvre`.
- **E-reprise.** Un nom défini ou démonstratif dont le lemme est déjà apparu avec un déterminant indéfini ou un numéral : « a man looks at a painting. The painting shows a ship ».

*Doutes sur `mention` (D2) :* le texte donne un signe qu'un praticien est figuré, et le doute, **E-sujet**, vaut alors pour tous les noms de D2 du texte. Un **nom de praticien** est un nom commun de la classe `praticien`, reconnu ou non par D2.
Signes :
- S1 : un nom de la classe `autoportrait` (synset self-portrait et ses hyponymes) ;
- S2 : un nom de la classe `portrait` (synset du portrait comme image d'une personne, et ses hyponymes), ou un nom d'œuvre, dont un complément est un nom de praticien, ou partage un nom propre avec le groupe d'un nom de D2. Pour
  `portrait`, tout complément compte (`nmod`, `compound`, `appos`, `flat`, possessif, et leurs conjoints) ; pour un autre nom d'œuvre, le seul complément en « of » / « de » (« photograph of the painter », mais non « drawing by the painter ») ;
- S3 : un nom de praticien est objet d'un verbe de figuration de X2 (représenter, montrer, `represent`, `depict`…), sujet de son passif, complété par son participe passé ou une relative passive, ou complément en « as » / « comme » /
  « en » de l'un d'eux, ou apposé ou conjoint à un tel nom ; ou ce verbe, ou `present` / `présenter`, a un objet réfléchi ; ou un nom de praticien est sujet d'un verbe dont l'objet direct est un réfléchi anglais en -self, -selves
  (« the artist has painted himself »). Le réfléchi se reconnaît au trait ou à la forme : se, s', -self, -selves ;
- S4 : le titre déclaré contient un nom propre du groupe d'un nom de D2 (titre « Paul Signac », texte « Paul Signac, peintre… »), ou un mot des classes `autoportrait` ou `portrait`. Le titre n'est ni analysé ni tenu pour une
  preuve (F-37) : on compare ses mots, et il ne peut que faire douter ;
- S5 : un nom de praticien est introduit par un déterminant indéfini sans être attribut, apposé ni complément en « as » / « comme » (« a painter sits at an easel. The painter wears a hat ») ;
- S6 : un nom de D2 est l'attribut d'un sujet nom commun, ou l'apposé d'un nom commun (« the man in the red hat is the artist », « une femme, l'artiste, est assise »).

Le **groupe** d'un nom de D2 est formé des noms propres que D2 lui rattache (apposition, `flat`, `compound`, sujet de l'attribut ou du complément en « as »), avec leurs `flat` et `compound`.
Les mots des classes et les noms d'œuvre se cherchent par le lemme, la forme et leur singulier (« Photographs of the artist. », dont le lemme garde parfois le pluriel).
La comparaison se fait sur les formes, sans casse ni accents, pour les mots d'au moins trois lettres.

- **E-coref.** Le noyau ne garde qu'un appui par atome et par référent. Si le lecteur pose que l'entité étiquetée et une autre entité sont la même (attribut, apposition, coréférence), et que l'autre n'a pas d'étiquette, l'autre pourrait
  seule appuyer le code sans qu'aucune preuve le montre : `indetermine`. De même si l'autre a une étiquette différente.
  Un nom propre sans titre ne compte pas comme autre entité : « Tovan, the painter » et « le peintre Delorme » ne désignent qu'une fois le praticien. Mais l'identité se suit à travers lui
  (« l'homme au chapeau est Delorme, le peintre »), et un titre compte (« saint Luc est peintre » : « saint Luc » appuie seul le code du
  saint).
- **Conflit.** Une assertion qui reçoit `oeuvre` et `mention` est `indetermine`.

Aucune notation n'entre dans la règle : ni 48B, ni 48C. Aucune liste de mots pleins dans le moteur : les deux classes nouvelles sont des synsets racines de
`oedipamaas/k/figuration_lexique.pl`. Une ressource absente est une erreur, comme pour `discours`.

## 3. L'étiquette d'un code

Elle se lit sur ses preuves acceptées. Une preuve est étiquetée si l'un de ses témoins au moins l'est.
- Une preuve sans étiquette : le code n'en a pas, car il a un appui dont on ne sait rien dire de tel.
- Toutes les preuves étiquetées, et tous leurs témoins étiquetés disent `oeuvre` : `oeuvre`. Tous disent `mention` : `mention`. Sinon : `indetermine`.
- Un code incomplet (preuves non vérifiées, délai) n'en a pas.
- `oeuvre` veut donc dire qu'un des mots nécessaires à chaque preuve parle de l'œuvre, non que tous en parlent.

**Sortie.** Un champ additif du code, `perimetre_appui` : `{"etiquette": …, "regles": […], "version": "1.3"}`, `regles` étant la liste triée des règles en jeu parmi `D2`, `D3-a`, `D3-b`,
`D3-c`, `D3-d`, `D4`, `E-complement`,
`E-coref`, `E-pluriel`, `E-reprise`, `E-sens`, `E-sujet` ; une règle E s'ajoute à la règle D qu'elle corrige, et D3-d ne figure que si D3-a et D3-b ne s'appliquent pas. Il est absent du code sans étiquette. Le témoin étiqueté porte de même `perimetre` (une valeur). La version est celle de cette spécification. Le validateur du protocole connaît les deux champs, les refuse quand
`versions.reglages.surete` ne contient pas `etiquettes`, et refuse une étiquette de code `oeuvre` ou `mention` dont un témoin étiqueté dit autre chose.

## 4. Invariants et tests

- **Sans l'option**, sortie identique à l'octet.
- **Avec l'option**, la sortie privée de `perimetre_appui`, de `perimetre` et du réglage `surete` est identique à la sortie sans l'option : mêmes codes, même ordre, mêmes rangs, statuts et preuves. Seule réserve : le calcul (quelques dizaines
  de millisecondes) compte dans le délai du document, qui peut donc s'interrompre à une limite voisine. Aucune assertion
  ne change.
- Les étiquettes ne sont lues par aucun composant du raisonnement.
- Les tests viennent d'un autre agent que l'implémenteur, sur des phrases construites, dans les deux langues : pour chaque règle et chaque signe, un cas étiqueté et un cas voisin.

## 5. Mise au point, et ce qu'elle a montré

Sur les 549 codes que D2 à D4 touchent dans la meilleure case des notices du 1/1, devenues notices de développement (jugements par modèle, sur les codes et non sur les mots) :
- en anglais, 214 des 221 codes appuyés par D2 seule sont cités ou ne valent que pour l'œuvre, et 6 sont justes : l'artiste y est le sujet, d'où E-sujet ;
- D3 et D4 : les codes faux pour une « autre » raison (22 en anglais, 51 en français) viennent presque tous d'un mot qui parle bien de l'œuvre, pris dans un sens étranger (« sheet » lu drap, « pierre noire » lu l'apôtre) ;
- « period », « way », « islands », « bombardments » étaient pris pour l'œuvre par D3-a, d'où E-sens ;
- des noms au pluriel sous D3-b et D3-d désignent d'autres œuvres, d'où E-pluriel.

Avec la 1.3, sur les 549 codes (« rapport à l'œuvre » : le code ne vaut que pour l'œuvre elle-même) :

| | codes | le juge dit : citation | le juge dit : œuvre | code faux, autre raison | code juste |
|---|---|---|---|---|---|
| anglais, `mention` | 204 | 172 | 29 | 0 | 3 |
| anglais, `oeuvre` | 113 | 3 | 88 | 16 | 6 |
| anglais, `indetermine` | 76 | 12 | 49 | 6 | 7 |
| français, `mention` | 6 | 4 | 2 | 0 | 0 |
| français, `oeuvre` | 114 | 6 | 68 | 38 | 2 |
| français, `indetermine` | 36 | 2 | 18 | 13 | 2 |

Un code `indetermine` restant a été jugé indécidable ou appuyé par le titre dans chaque langue (deux en anglais, un en français). Les codes « œuvre » sous `mention` sont des notations sur l'art
ou l'artiste qui conviennent à l'œuvre, alors que le mot cite bien son auteur : le code n'est pas l'unité qui convient pour juger l'étiquette d'un mot.

Ces notices ont servi à écrire la règle : rien de cela ne la qualifie.

**Limites.** L'article défini (D3-d) peut désigner une autre œuvre, ou une œuvre montrée, qu'un verbe ordinaire introduit (« the postcard mimics the sculpture », « captures both sides of the sculpture ») : rien ne le signale, et c'est
la principale cause des étiquettes `oeuvre` fausses sur les textes de réglage. L'étiquette ne couvre que ce que D2 à D4 reconnaissent : la plupart des mentions (lieux, propriétaires, événements, comparaisons) restent sans étiquette. Un objet sujet de la
phrase et montré par l'image (« the statue stands in a garden ») peut être étiqueté `oeuvre` à tort, de même qu'une autre œuvre au singulier (« the original painting is lost ») ou une énumération d'objets montrés
(« gold and silver in a chest »). Sans aucun signe, « the artist sits » reste `mention` ; en français, « l'artiste se peint » aussi. Échappent encore aux doutes « buste du sculpteur » (« buste » n'a que son sens corporel dans
WOLF), une apposition que l'analyseur lit comme une coordination (« a woman, the artist, sits at a table »), un sujet pronom (« this is the artist ») et une tournure figée (« this frame of mind »).
À l'inverse, des matières sans lien avec l'art deviennent douteuses (« ink drawing »), et « les tableaux du peintre X » fait douter de tout le texte : `mention` sera rare en français.

**Mesure** : sur des notices neuves, critère et tailles préinscrits avant le tirage,
langue par langue et étiquette par étiquette.
