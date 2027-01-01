# Dire de quoi parle l'appui d'un code : l'œuvre, une mention, ou on ne sait pas (spécification 1.2, 1/1, option désactivée)

**Origine.** Arbitrages de la propriétaire du 31/12, § 6 : deux périmètres, le contenu et l'œuvre, et la simple mention à part. Comme filtre, l'option `discours` a
échoué (`docs/mesures/DISCOURS_0101.md`) : elle perdait des codes justes. **Hypothèse nouvelle, question nouvelle.** On ne demande plus « peut-on retirer ce code ? », mais
« sait-on dire de quoi parle le mot qui l'appuie ? ». L'échec du filtre demeure, et cette option ne permet pas de le rejouer : elle ne retire rien.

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

- **E-oeuvre.** D3 et D4 donnent `oeuvre`.
- **E-pluriel.** Un nom au pluriel (`Number=Plur`) que seules D3-b ou D3-d reconnaissent donne `indetermine` : « les tableaux », « her sculptures », « in the photographs » peuvent être d'autres œuvres.
  Le démonstratif (D3-a : « these prints »), ses compléments (D3-c) et la fiche technique (D4) désignent bien l'œuvre décrite : `oeuvre`.
- **E-sens.** Pour retirer, un seul sens d'artefact ou d'écrit suffisait ; pour affirmer, non. Un nom reconnu par D3-a ou D3-d qui ne **nomme** pas **une œuvre** (D3-b) et n'est pas une œuvre certaine
  (`l_oeuvre_certaine/1`) donne `indetermine` : « this period », « those bombardments », « this way », et aussi « this cup », qu'on ne sait pas distinguer d'un objet montré. Un nom que D4 reconnaît y échappe.
- **E-mention.** D2 donne `mention`.
- **E-sujet.** D2 suppose que le praticien nommé est l'auteur. Si le texte donne un signe qu'un praticien est **figuré**, D2 donne `indetermine` pour tout le texte. Un signe est :
  - S1 : un nom de la classe `autoportrait` (synset self-portrait et ses hyponymes) ;
  - S2 : un nom de la classe `portrait` (synset du portrait comme image d'une personne, et ses hyponymes) dont un complément (`nmod`, `compound`, `appos`, `flat`, `nmod:poss`) est un nom de D2, ou partage un nom propre avec
    le groupe d'un nom de D2 ;
  - S3 : un nom commun de la classe `praticien`, reconnu ou non par D2, est objet d'un verbe de figuration de X2 (représenter, montrer, `represent`, `depict`…), sujet de son passif, ou complément en « as » / « comme » de l'un d'eux, quel que soit le sujet
    (« the face represents the artist ») ; ou ce verbe, ou `present` / `présenter`, a un objet réfléchi (« he presents himself as », « il se représente ») ;
  - S4 : le titre déclaré contient un nom propre du groupe d'un nom de D2 (titre « Paul Signac », texte « Paul Signac, peintre… »). Le titre n'est ni analysé ni tenu pour une
    preuve (F-37) : on compare ses mots, et il ne peut que faire douter.

  Le **groupe** d'un nom de D2 est formé des noms propres que D2 lui rattache (apposition, `flat`, `compound`, sujet de l'attribut ou du complément en « as »), avec leurs `flat` et `compound`.
  La comparaison se fait sur les formes, sans casse ni accents, pour les mots d'au moins trois lettres.
- **Conflit.** Une assertion qui reçoit `oeuvre` et `mention` est `indetermine`.

Aucune notation n'entre dans la règle : ni 48B, ni 48C. Aucune liste de mots pleins dans le moteur : les deux classes nouvelles sont des synsets racines de
`oedipamaas/k/figuration_lexique.pl`. Une ressource absente est une erreur, comme pour `discours`.

## 3. L'étiquette d'un code

Elle se lit sur ses preuves acceptées. Une preuve est étiquetée si l'un de ses témoins au moins l'est.
- Une preuve sans étiquette : le code n'en a pas, car il a un appui dont on ne sait rien dire de tel.
- Toutes les preuves étiquetées, et tous leurs témoins étiquetés disent `oeuvre` : `oeuvre`. Tous disent `mention` : `mention`. Sinon : `indetermine`.

**Sortie.** Un champ additif du code, `perimetre_appui` : `{"etiquette": …, "regles": […], "version": "1.0"}`, `regles` étant la liste triée des règles en jeu parmi `D2`, `D3-a`, `D3-b`,
`D3-c`, `D3-d`, `D4`, `E-pluriel`, `E-sens`, `E-sujet` ; une règle E s'ajoute à la règle D qu'elle corrige, et D3-d ne figure que si D3-a et D3-b ne s'appliquent pas. Il est absent du code sans étiquette. Le témoin étiqueté porte de même `perimetre` (une valeur). Le validateur du protocole les connaît.

## 4. Invariants et tests

- **Sans l'option**, sortie identique à l'octet.
- **Avec l'option**, la sortie privée de `perimetre_appui`, de `perimetre` et du réglage `surete` est identique à la sortie sans l'option : mêmes codes, même ordre, mêmes rangs, statuts et preuves. Aucune assertion
  ne change.
- Les étiquettes ne sont lues par aucun composant du raisonnement.
- Les tests viennent d'un autre agent que l'implémenteur, sur des phrases construites, dans les deux langues : pour chaque règle et chaque signe, un cas étiqueté et un cas voisin.

## 5. Mise au point, et ce qu'elle a montré

Sur les 549 codes que D2 à D4 touchent dans la meilleure case des notices du 1/1, devenues notices de développement (jugements par modèle, sur les codes et non sur les mots) :
- en anglais, 214 des 221 codes appuyés par D2 seule sont cités ou ne valent que pour l'œuvre, et 6 sont justes : l'artiste y est le sujet, d'où E-sujet ;
- D3 et D4 : les codes faux pour une « autre » raison (22 en anglais, 51 en français) viennent presque tous d'un mot qui parle bien de l'œuvre, pris dans un sens étranger (« sheet » lu drap, « pierre noire » lu l'apôtre) ;
- « period », « way », « islands », « bombardments » étaient pris pour l'œuvre par D3-a, d'où E-sens ;
- des noms au pluriel sous D3-b et D3-d désignent d'autres œuvres, d'où E-pluriel.

Ces notices ont servi à écrire la règle : rien de cela ne la qualifie.

**Limites.** L'étiquette ne couvre que ce que D2 à D4 reconnaissent : la plupart des mentions (lieux, propriétaires, événements, comparaisons) restent sans étiquette. Un objet sujet de la
phrase et montré par l'image (« the statue stands in a garden ») peut être étiqueté `oeuvre` à tort. **Mesure** : sur des notices neuves, critère et tailles préinscrits avant le tirage,
langue par langue et étiquette par étiquette.
