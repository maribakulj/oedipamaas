# Feuille d'annotation : précision de l'indexation libre (langue des textes : fr)

## Question

« La description justifie-t-elle d'attribuer cette notation à l'œuvre décrite ? »

## Réponses

| réponse | sens |
|---|---|
| `juste` | La description dit, ou implique nécessairement, que l'image montre le contenu de la notation. |
| `fausse` | La description ne permet pas d'attribuer ce contenu, ou elle l'exclut. Cela comprend un sens du mot étranger au texte (« ange » lu comme une chute d'eau) et un événement seulement évoqué (antérieur, rapporté, nié). |
| `indecidable` | La description est trop vague pour trancher, dans un sens comme dans l'autre. |


Chaque réponse est accompagnée :
- d'une justification d'une ligne ;
- pour une réponse `juste` seulement, d'une marque de spécificité : `adequate`, ou `trop_generale` si le code est juste mais qu'un code plus précis serait attendu.

## Format de réponse

Réponse attendue : un fichier json, une liste d'objets, un par élément de la feuille, avec les clés ci-dessous.

- `id` : l'identifiant opaque de l'élément, recopié
- `reponse` : juste | fausse | indecidable
- `specificite` : adequate | trop_generale ; pour une réponse juste seulement (la clé est absente pour fausse et indecidable)
- `justification` : une ligne

```json
[
 {
  "id": "00000000",
  "reponse": "juste",
  "specificite": "adequate",
  "justification": "..."
 },
 {
  "id": "00000001",
  "reponse": "fausse",
  "justification": "..."
 },
 {
  "id": "00000002",
  "reponse": "indecidable",
  "justification": "..."
 }
]
```

## Éléments (235)

### 1. `69e16155`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `13A1` — esprits, revenants, fantômes (en : spirit, ghost)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `13` — magie, croyances supra-naturelles, occultisme (en : magic, supernaturalism, occultism)
- `13A` — phénomènes généraux ~ magie et croyances supra-naturelles (esprits, revenants, etc.) (en : general phenomena ~ magic and supernaturalism (spirits, ghosts, etc.))

### 2. `60d4a688`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `24C212` — Jupiter et ses 'enfants' ('Planetenkinder') (en : Jupiter and his children ('Planetenkinder'))

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `24` — le ciel, le firmament (les corps célestes) (en : the heavens (celestial bodies))
- `24C` — les planètes (sauf la terre) (en : planets (except the earth))
- `24C2` — l'humanité sous l'influence des planètes, y compris le soleil et la lune; 'Planetenkinder' (en : mankind influenced by the planets, including sun and moon; 'Planetenkinder')
- `24C21` — (personnifications des) planètes et leurs 'enfants', les soi-disant 'Planetenkinder' (en : (personifications of the) planets with their 'children', so-called 'Planetenkinder')

### 3. `db4ce2a6`

Texte : Une planche dermatologique aligne des échantillons de carnation numérotés selon l'échelle de Fitzpatrick ; la main représentée, à la peau mate, porte l'indication « phototype IV ».

Notation : `22A0` — la Matière (représentation symbolique) (en : Matter (allegorical representation))

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `22` — phénomène naturel (en : natural phenomena)
- `22A` — la matière (en : matter)

### 4. `5c432e95`

Texte : Une jeune femme baisse les yeux vers le sol, le menton rentré, le regard tourné vers ses mains.

Notation : `31A25` — positions et gestes des bras et des mains (en : postures and gestures of arms and hands)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))

### 5. `8f4ccfc2`

Texte : Une planche dermatologique aligne des échantillons de carnation numérotés selon l'échelle de Fitzpatrick ; la main représentée, à la peau mate, porte l'indication « phototype IV ».

Notation : `49L12(B)` — lettre romaine B (en : Roman letter B)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `49` — éducation, science et le savoir (en : education, science and learning)
- `49L` — écriture et lettres (en : writing and letters)
- `49L1` — lettres, alphabet, texte (en : letters, alphabet, script)
- `49L12` — écriture romaine; écriture basée sur l'alphabet romain (en : Roman script; scripts based on the Roman alphabet)
- `49L12(...)` — écriture romaine; écriture basée sur l'alphabet romain (avec LETTRES) (en : Roman script; scripts based on the Roman alphabet (with LETTERS))

### 6. `cb435694`

Texte : Au-dessus d'un fourneau de charbon allumé s'échappent des fumées âcres et des vapeurs qui se tordent dans l'air ; un homme s'écarte en se couvrant la bouche.

Notation : `97H5` — autres métamorphoses d'hommes en eau, air ou un autre élément (en : other metamorphoses of male persons into water, air or other elements)

Ancêtres (de la racine au parent) :

- `9` — Mythologie et Histoire de l'Antiquité Classique (en : Classical Mythology and Ancient History)
- `97` — métamorphoses ~ mythologie de l'antiquité classique (en : metamorphoses ~ classical mythology)
- `97H` — métamorphoses d'hommes en eau, air ou un autre élément (en : metamorphoses of male persons into water, air, or other elements)

### 7. `448a9c23`

Texte : Sainte Gudule enfant est confiée à sa marraine Gertrude de Nivelles, qui lui apprend à lire dans un livre ; une petite lanterne est posée à leurs pieds.

Notation : `24C212` — Jupiter et ses 'enfants' ('Planetenkinder') (en : Jupiter and his children ('Planetenkinder'))

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `24` — le ciel, le firmament (les corps célestes) (en : the heavens (celestial bodies))
- `24C` — les planètes (sauf la terre) (en : planets (except the earth))
- `24C2` — l'humanité sous l'influence des planètes, y compris le soleil et la lune; 'Planetenkinder' (en : mankind influenced by the planets, including sun and moon; 'Planetenkinder')
- `24C21` — (personnifications des) planètes et leurs 'enfants', les soi-disant 'Planetenkinder' (en : (personifications of the) planets with their 'children', so-called 'Planetenkinder')

### 8. `8d56291d`

Texte : Un homme aux traits efféminés, cheveux longs et robe de femme, se campe les poings sur les hanches, un éventail à la main.

Notation : `31A22552` — empreinte du pied, trace (en : foot-print, track)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A22` — parties du corps humain (sauf le squelette) (en : parts of the human body (skeleton excepted))
- `31A225` — membres inférieurs (en : legs)
- `31A2255` — pied (en : foot)

### 9. `b6b04b13`

Texte : Trois jeunes gens jouent ensemble du luth, de la flûte et de la viole ; le fond, entièrement repeint en noir, ne laisse rien voir du lieu.

Notation : `41C69` — viande, nature morte de viande (en : meat; still life of meat)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41C` — nutrition, alimentation, aliments (en : nutrition, nourishment)
- `41C6` — aliments; nature morte avec des aliments (en : foodstuffs; still life of foodstuffs)

### 10. `1de5cb3d`

Texte : Un prisonnier aux yeux bandés se tient au bord du pont d'un navire pirate ; la suite n'est pas montrée.

Notation : `31A274` — mouvements ~ objets (en : movement ~ objects)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A27` — mouvements du corps humain (en : movements of the human body)

### 11. `387fb3c1`

Texte : Une figure allégorique du Décorum, femme vêtue avec dignité qui mange posément, une serviette sur les genoux.

Notation : `41C371` — serviette (en : napkin)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41C` — nutrition, alimentation, aliments (en : nutrition, nourishment)
- `41C3` — table mise : vaisselle, décoration de table, etc. (en : laid table: table-ware, table-decoration, etc.)
- `41C37` — nappe (en : table-cloth)

### 12. `5ae0071d`

Texte : Aux Enfers, Hercule arrache Thésée au rocher où il était assis captif et le ramène vers la lumière, sous le regard de Cerbère.

Notation : `94L3112` — Hercule et Iolaüs, son cocher et porte-bouclier, devant Eurysthée (en : Hercules and Iolaus, his charioteer and shield-bearer, before Eurystheus)

Ancêtres (de la racine au parent) :

- `9` — Mythologie et Histoire de l'Antiquité Classique (en : Classical Mythology and Ancient History)
- `94` — les légendes héroïques de la Grèce (I) (en : the Greek heroic legends (I))
- `94L` — (histoire d') Hercule (Héraclès) (en : (story of) Hercules (Heracles))
- `94L3` — exploits majeurs d'Hercule : les douze travaux (en : most important deeds of Hercules: the Twelve Labours)
- `94L31` — préliminaires des douze travaux d'Hercule (en : preliminaries to the Twelve Labours of Hercules)
- `94L311` — Hercule consulte l'oracle de Delphes et est prié de se mettre au service d'Eurysthée de Tirynthe (en : Hercules consults the Delphic oracle and is bidden to go and serve King Eurystheus of Tiryns)

### 13. `1a4221fd`

Texte : Une planche dermatologique aligne des échantillons de carnation numérotés selon l'échelle de Fitzpatrick ; la main représentée, à la peau mate, porte l'indication « phototype IV ».

Notation : `48B1` — l'artiste au travail, dans son atelier (en : artist at work, in his workshop)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `48` — art (en : art)
- `48B` — l'artiste (en général) (en : artist (in general))

### 14. `393ddcff`

Texte : Une figure allégorique de la Vieillesse, vieille femme ridée et voûtée, s'appuie sur une béquille près d'un édifice en ruine envahi de lierre.

Notation : `44G152` — documents (~ témoins) (en : documents (~ witnesses))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `44` — l'état, la nation; la loi; la vie politique (en : state; law; political life)
- `44G` — loi et jurisprudence (en : law and jurisprudence)
- `44G1` — administration de la justice, procès (en : administration of justice, trial)
- `44G15` — témoins (en : witnesses)

### 15. `7e8f7ca1`

Texte : Dans un coin d'atelier de peintre sont rassemblés un chevalet, une palette chargée de couleurs, des pinceaux dans un pot, un mannequin articulé et un appuie-main.

Notation : `47G58` — autre matériaux (en : other material)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47G` — la construction (en : building activities)
- `47G5` — matériaux de construction (en : building materials)

### 16. `44ac348e`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Notation : `46E` — poste, télégraphe et téléphone; services de la communication (en : post, telegraph and telephone; means of communication)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `46` — la vie sociale et économique, le transport et les communications (en : social and economic life, transport and communication)

### 17. `1586b850`

Texte : Une planche dermatologique aligne des échantillons de carnation numérotés selon l'échelle de Fitzpatrick ; la main représentée, à la peau mate, porte l'indication « phototype IV ».

Notation : `41A778` — récipient en papier, carton : sachet, (boîte en) carton (en : container of paper, cardboard: bag, carton)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41A` — logement (en : housing)
- `41A7` — mobilier et équipement ménager (en : furniture and household effects)
- `41A77` — récipients (en : containers)

### 18. `81f253b1`

Texte : Un jeune homme reçoit une bourse d'or de l'homme en gris, le diable, qui détache son ombre du sol, la roule comme un tapis et l'emporte.

Notation : `47H` — industrie du textile et de l'habillement (en : textile industry and clothing industry)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)

### 19. `74c1da5e`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `11K3` — diables sous une autre forme que celle d'un homme ou d'un animal (en : devils in other than human or animal form)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11K` — diable(s) et démons (en : devil(s) and demons)

### 20. `df8d2961`

Texte : Les Israélites, debout, les reins ceints et le bâton à la main, mangent en hâte l'agneau rôti avec les pains azymes ; le sang de l'agneau marque les montants de la porte.

Notation : `41C621` — pain, miche de pain (en : bread, loaf)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41C` — nutrition, alimentation, aliments (en : nutrition, nourishment)
- `41C6` — aliments; nature morte avec des aliments (en : foodstuffs; still life of foodstuffs)
- `41C62` — pain, gâteau, pâtisserie, etc. (en : bread, cake, pastry, etc.)

### 21. `550c1ef7`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Notation : `42F52` — femme de ménage (en : charwoman, cleaning woman)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `42` — famille, descendance (en : family, descendance)
- `42F` — gestion du ménage; ménagère au travail, femme au foyer (en : household management; housewife at work)
- `42F5` — personnel de maison, domestiques (en : house personnel, servants)

### 22. `7d3ba01a`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Notation : `48A` — l'art et le public; styles et décorations (en : art and the public; styles and ornaments)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `48` — art (en : art)

### 23. `648b46d0`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `34F` — l'homme et l'animal (sauvage) (en : man and (wild) animal)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `34` — l'homme et l'animal (en : man and animal)

### 24. `fe38f9fa`

Texte : Pan, aux pieds de bouc, est assis sous un pin.

Notation : `47I2141` — bouc (en : he-goat, billy-goat)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47I` — agriculture, élevage (de bétail), horticulture, jardinier fleuriste, etc. (en : agriculture, cattle-breeding, horticulture, flowerculture, etc.)
- `47I2` — élevage de bétail, industrie du bétail (en : cattle-breeding, livestock industry)
- `47I21` — bétail (en : cattle)
- `47I214` — espèce caprine (en : goat)

### 25. `523d5e10`

Texte : Un jeune homme couronné de laurier tient une plume.

Notation : `47A12` — usine, fabrique (en : factory-building)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47A` — établissements industriels (en : industrial structures)
- `47A1` — extérieur d'établissements industriels (en : exterior of industrial structures, factories)

### 26. `4697b006`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Notation : `43C2182` — pigeons (course) (en : pigeons (racing))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `43` — récréation, réjouissance (en : recreation, amusement)
- `43C` — sports, jeux et performances physiques (en : sports, games and physical performances)
- `43C2` — sports, jeux et performances physiques ~ vitesse (en : sports, games and physical performances ~ speed)
- `43C21` — sports, etc. au sol (en : sports, etc. on land)
- `43C218` — course d'animaux (en : animal racing)

### 27. `c3fbefa9`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Notation : `43B31` — hôtel, auberge, café, bar, etc. (en : inn, coffee-house, public house, etc.)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `43` — récréation, réjouissance (en : recreation, amusement)
- `43B` — récréation (en : recreation)
- `43B3` — récréation à l'intérieur (en : indoor recreation)

### 28. `db2b241e`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Notation : `48C1612` — chapiteau (~ colonne, pilier) (en : capital (~ column, pillar))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `48` — art (en : art)
- `48C` — les arts; les artistes (en : the arts; artists)
- `48C1` — l'architecture (en : architecture)
- `48C16` — détail architectural (en : architectural detail)
- `48C161` — colonne, pilier ~ architecture (en : column, pillar ~ architecture)

### 29. `e8db33a8`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `24C213` — Mars et ses 'enfants' ('Planetenkinder') (en : Mars and his children ('Planetenkinder'))

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `24` — le ciel, le firmament (les corps célestes) (en : the heavens (celestial bodies))
- `24C` — les planètes (sauf la terre) (en : planets (except the earth))
- `24C2` — l'humanité sous l'influence des planètes, y compris le soleil et la lune; 'Planetenkinder' (en : mankind influenced by the planets, including sun and moon; 'Planetenkinder')
- `24C21` — (personnifications des) planètes et leurs 'enfants', les soi-disant 'Planetenkinder' (en : (personifications of the) planets with their 'children', so-called 'Planetenkinder')

### 30. `bee2ff3f`

Texte : Un vieil homme pose la main sur l'épaule de son jeune compagnon, qui se tourne vers lui.

Notation : `31A2245` — main (en : hand)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A22` — parties du corps humain (sauf le squelette) (en : parts of the human body (skeleton excepted))
- `31A224` — bras (en : arms)

### 31. `dfd3d699`

Texte : Une planche dermatologique aligne des échantillons de carnation numérotés selon l'échelle de Fitzpatrick ; la main représentée, à la peau mate, porte l'indication « phototype IV ».

Notation : `91B3` — les Hécatonchires (Centimani), dotés de cent mains (en : the Centimani (Hecatoncheires), the Hundred-handed Ones)

Ancêtres (de la racine au parent) :

- `9` — Mythologie et Histoire de l'Antiquité Classique (en : Classical Mythology and Ancient History)
- `91` — mythes de la création : cosmogonie, théogonie et origine de l'homme (en : myths about creation: cosmogony, theogony, and the origin of man)
- `91B` — progéniture d'Uranus et de Gaia (les Titans, Cyclopes, Hécatonchires) (en : offspring of Uranus and Gaea (Titans, Cyclopes, Centimani))

### 32. `141ca8bf`

Texte : Sur le rivage de l'île de Calypso, Ulysse est assis seul sur un rocher, le visage dans la main, les yeux fixés sur la mer, en direction d'Ithaque.

Notation : `95A(ULYSSES)` — (histoire d') Ulysse (en : (story of) Ulysses)

Ancêtres (de la racine au parent) :

- `9` — Mythologie et Histoire de l'Antiquité Classique (en : Classical Mythology and Ancient History)
- `95` — les légendes héroïques de la Grèce (II) (en : the Greek heroic legends (II))
- `95A` — les légendes héroïques de la Grèce (II) : les héros (en : the Greek heroic legends (II): heroes)
- `95A(...)` — les légendes héroïques de la Grèce (II) : les héros (avec NOM) (en : the Greek heroic legends (II): heroes (with NAME))

### 33. `63cfc1e5`

Texte : Sainte Foy d'Agen, couronnée, sa palme posée près d'elle, est assise à un pupitre, un livre ouvert, et enseigne la foi à de jeunes filles qui l'écoutent.

Notation : `49B241` — élève instruisant le maître, les parents ou autres adultes (en : child teaching teacher, parents, or other adults)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `49` — éducation, science et le savoir (en : education, science and learning)
- `49B` — enseignement scolaire, éducation (en : scholastic education, tuition)
- `49B2` — école primaire; classe (en : elementary school; class, form)
- `49B24` — enseignant et élève (en : teacher and pupil)

### 34. `1d8d9343`

Texte : Pour fêter le couronnement du jeune roi, la ville est en liesse : feux de joie sur la place, fontaines de vin et danses populaires sous les bannières royales.

Notation : `25I144` — place, square, rond-point (en : square, place, circus, etc.)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `25` — la terre, le monde en tant que corps céleste (en : earth, world as celestial body)
- `25I` — vue de ville et paysage avec constructions façonnées par l'homme (en : city-view, and landscape with man-made constructions)
- `25I1` — vue de ville en général; 'veduta' (en : city-view in general; 'veduta')
- `25I14` — route publique (en : public road)

### 35. `60aa155e`

Texte : Au-dessus d'un fourneau de charbon allumé jaillissent des gerbes d'étincelles qui crépitent dans l'air ; un homme s'écarte en protégeant ses yeux.

Notation : `43B8` — collection, exposition (en : collection, exhibition, show)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `43` — récréation, réjouissance (en : recreation, amusement)
- `43B` — récréation (en : recreation)

### 36. `7e7507d5`

Texte : Dans l'atelier, un peintre au chevalet fait l'étude d'une jeune femme qui pose nue sur une estrade drapée.

Notation : `48C511` — peintre au travail, dans son atelier (en : painter at work, in his studio)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `48` — art (en : art)
- `48C` — les arts; les artistes (en : the arts; artists)
- `48C5` — peinture, dessin et arts graphiques (en : painting, drawing and the graphic arts)
- `48C51` — peinture (y compris l'illustration de livre et la peinture de miniature) (en : painting (including book-illumination, miniature-painting))

### 37. `a43f35da`

Texte : Une servante se tient la main sur la poignée de la lourde porte de la maison.

Notation : `31A25` — positions et gestes des bras et des mains (en : postures and gestures of arms and hands)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))

### 38. `9cd6f519`

Texte : Saint Thomas d'Aquin, en habit dominicain, l'étoile sur la poitrine, gît sur son lit de mort à l'abbaye de Fossanova, entouré de moines en larmes.

Notation : `71A42` — Tentation et Chute (scènes avec Adam et Eve tous deux présents) (en : Temptation and Fall (scenes with both Adam and Eve))

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `71` — Ancien Testament (en : Old Testament)
- `71A` — Genèse : de la création à l'expulsion du paradis, et les dernières années de la vie d'Adam et d'Eve (en : Genesis from the creation to the expulsion from paradise, and later years of Adam and Eve)
- `71A4` — Tentation et Chute (Genèse 3:1-7) (en : Temptation and Fall (Genesis 3:1-7))

### 39. `1d17bd9b`

Texte : Au centre d'une place de marché animée, entre les étals de légumes et les paniers de volailles, s'élève une haute croix de pierre sur un socle à degrés.

Notation : `25I144` — place, square, rond-point (en : square, place, circus, etc.)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `25` — la terre, le monde en tant que corps céleste (en : earth, world as celestial body)
- `25I` — vue de ville et paysage avec constructions façonnées par l'homme (en : city-view, and landscape with man-made constructions)
- `25I1` — vue de ville en général; 'veduta' (en : city-view in general; 'veduta')
- `25I14` — route publique (en : public road)

### 40. `e74b6039`

Texte : Un homme et une femme couronnés de myrte se tiennent côte à côte.

Notation : `34F` — l'homme et l'animal (sauvage) (en : man and (wild) animal)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `34` — l'homme et l'animal (en : man and animal)

### 41. `61dd0d24`

Texte : Une figure allégorique de la Vieillesse, vieille femme ridée et voûtée, s'appuie sur une béquille près d'un édifice en ruine envahi de lierre.

Notation : `31D17` — vieille femme (en : old woman)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31D` — la vie humaine et ses différents âges (jeune, adulte, vieux, etc.) (en : human life and its ages (young, adult, old, etc.))
- `31D1` — les âges de l'homme (en : the ages of man)

### 42. `366f30a8`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `42A5` — enfant (à la maison) (en : child (at home))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `42` — famille, descendance (en : family, descendance)
- `42A` — procréation, naissance et petite enfance (en : procreation, birth and (early) youth)

### 43. `8d5a1d28`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Notation : `47D` — machines, parties de machines; instruments et appareils (en : machines; parts of machines; tools and appliances)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)

### 44. `e2ce0fe7`

Texte : Pilate, assis à sa table, trace de sa main sur une tablette l'inscription « Jésus de Nazareth, roi des Juifs » destinée à la croix.

Notation : `11F4421` — Marie (debout) avec à côté d'elle l'enfant Jésus (isolé ou s'appuyant contre elle); Jésus debout (en : Mary (standing) with the Christ-child beside her (free-standing or leaning against her); Christ-child standing)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11F` — la Vierge Marie (en : the Virgin Mary)
- `11F4` — Madone : Marie avec l'enfant Jésus (en : Madonna: i.e. Mary with the Christ-child)
- `11F44` — Madone : Marie (debout) avec l'enfant Jésus isolé (ou s'appuyant contre elle) (en : Madonna: Mary (standing) with the Christ-child free-standing (or leaning against her))
- `11F442` — Marie (debout) avec à côté d'elle l'enfant Jésus (isolé ou s'appuyant contre elle) (en : Mary (standing) with the Christ-child beside her (free-standing or leaning against her))

### 45. `da3ed568`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `24C215` — Vénus et ses 'enfants' ('Planetenkinder') (en : Venus and her children ('Planetenkinder'))

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `24` — le ciel, le firmament (les corps célestes) (en : the heavens (celestial bodies))
- `24C` — les planètes (sauf la terre) (en : planets (except the earth))
- `24C2` — l'humanité sous l'influence des planètes, y compris le soleil et la lune; 'Planetenkinder' (en : mankind influenced by the planets, including sun and moon; 'Planetenkinder')
- `24C21` — (personnifications des) planètes et leurs 'enfants', les soi-disant 'Planetenkinder' (en : (personifications of the) planets with their 'children', so-called 'Planetenkinder')

### 46. `1615c06f`

Texte : Au pied d'un sous-bois, une perdrix grise au bec court et au plumage tacheté se tient immobile parmi les feuilles mortes.

Notation : `31A2313` — debout sur un pied (en : standing on one leg)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A23` — attitudes de la figure humaine (en : postures of the human figure)
- `31A231` — figure debout (en : standing figure)

### 47. `5f4c7fe4`

Texte : Pan, assis sous un pin, cesse de jouer de la syrinx et se lance à la poursuite de la nymphe Syrinx qui s'enfuit vers le fleuve.

Notation : `33C3` — amour non réciproque; poursuite; choix difficile (en : one-sided courting; pursuit; difficult choice)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `33` — relations entre personnes individuelles (en : relations between individual persons)
- `33C` — relations entre les sexes (en : relations between the sexes)

### 48. `22bc2903`

Texte : Le prophète Isaïe est agenouillé près d'un autel où brûle un feu ; un ange se tient derrière lui.

Notation : `11I62(ISAIAH)` — Isaïe (hors du contexte biblique); attributs possibles : rameau feuillé, scie, rouleau ou livre (en : Isaiah (not in biblical context); possible attributes: branch with leaves, saw, scroll or book)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11I` — prophètes, sibylles, évangélistes, Docteurs de l'Église; personnages de la Bible (hors du contexte biblique) (en : prophets, sibyls, evangelists, Doctors of the Church; persons ~ the Bible (not in biblical context))
- `11I6` — personnages de l'Ancien Testament (hors du contexte biblique ainsi que des adjonctions légendaires/historiques incluses dans la division 71) (en : persons from the Old Testament (not in biblical context, nor occurring in legendary/historical extensions included in Division 71))
- `11I62` — personnages masculins de l'Ancien Testament (hors du contexte biblique) (en : male persons from the Old Testament (not in biblical context))
- `11I62(...)` — personnages masculins de l'Ancien Testament (avec NOM) (hors du contexte biblique) (en : male persons from the Old Testament (with NAME) (not in biblical context))

### 49. `84f7480e`

Texte : Dans un coin d'atelier de peintre sont rassemblés un chevalet, une palette chargée de couleurs, des pinceaux dans un pot, un mannequin articulé et un appuie-main.

Notation : `71E1172` — les dix fléaux (1ière part.) (en : the ten plagues (part I))

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `71` — Ancien Testament (en : Old Testament)
- `71E` — Exode, Lévitique, Nombres, Deutéronome, Josué : de l'oppression du peuple d'Israël en Égypte à son établissement au pays de Canaan (en : Exodus, Leviticus, Numbers, Deuteronomy, Joshua: from the bondage of the Israelites in Egypt to their settlement in Canaan)
- `71E1` — le livre de l'Exode : histoire de Moïse et d'Aaron (en : the book Exodus: story of Moses and Aaron)
- `71E11` — Exode (1ière part.) : événements précédant et préparant le départ d'Égypte du peuple d'Israël (en : Exodus (part I): events preceding and preparing the exit of Israel from Egypt)
- `71E117` — les dix fléaux (Exode 7:14 - 11:10, 12:21-30) (en : the ten plagues (Exodus 7:14 - 11:10, 12:21-30))

### 50. `a8847edc`

Texte : Le Christ ressuscité, tenant l'étendard, est assis sur son tombeau dont le couvercle a été repoussé, le sépulcre ouvert et vide.

Notation : `25H115` — fosse, trou (en : pit, hole)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `25` — la terre, le monde en tant que corps céleste (en : earth, world as celestial body)
- `25H` — paysage (en : landscapes)
- `25H1` — paysage de la zone tempérée (en : landscapes in the temperate zone)
- `25H11` — montagnes (en : mountains)

### 51. `50b9d89a`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `24C211` — Saturne et ses 'enfants' ('Planetenkinder') (en : Saturn and his children ('Planetenkinder'))

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `24` — le ciel, le firmament (les corps célestes) (en : the heavens (celestial bodies))
- `24C` — les planètes (sauf la terre) (en : planets (except the earth))
- `24C2` — l'humanité sous l'influence des planètes, y compris le soleil et la lune; 'Planetenkinder' (en : mankind influenced by the planets, including sun and moon; 'Planetenkinder')
- `24C21` — (personnifications des) planètes et leurs 'enfants', les soi-disant 'Planetenkinder' (en : (personifications of the) planets with their 'children', so-called 'Planetenkinder')

### 52. `5d3f6008`

Texte : Tandis que le roi débarque sur le quai, des drapeaux sont hissés sur la citadelle et la foule les agite en son honneur.

Notation : `45B84` — réunion, assemblée commémorative (~ anciens combattants) (en : reunion, memorial gathering (~ veteran soldiers))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `45` — guerre, affaires militaires (en : warfare; military affairs)
- `45B` — le soldat; la vie soldatesque (en : the soldier; the soldier's life)
- `45B8` — après l'achèvement du service militaire (en : after the completion of service)

### 53. `3193a69c`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `49A` — éducation (en : education)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `49` — éducation, science et le savoir (en : education, science and learning)

### 54. `5d551b8a`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `41A3` — parties (d'une maison ou d'un bâtiment) (en : parts (of house or building))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41A` — logement (en : housing)

### 55. `8be52fc3`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `42E54` — dispositions pour subvenir aux besoins de l'épouse et des enfants (en : provisions for support of spouse and children)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `42` — famille, descendance (en : family, descendance)
- `42E` — rites d'enterrement (en : burial rites)
- `42E5` — rajustements sociaux après un décès (en : social readjustments to death)

### 56. `fc795175`

Texte : Une planche dermatologique aligne des échantillons de carnation numérotés selon l'échelle de Fitzpatrick ; la main représentée, à la peau mate, porte l'indication « phototype IV ».

Notation : `48C8325` — acteur, actrice, de cinéma (dans ses moments de loisir) (en : film actor, film actress (non-work situations))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `48` — art (en : art)
- `48C` — les arts; les artistes (en : the arts; artists)
- `48C8` — les arts de la scène : ballet, théâtre, drame musical, film (en : the arts of the stage: ballet, theatre, musical drama, motion picture)
- `48C83` — acteur, artiste (dans ses moments de loisir) (en : performer, artiste (non-work situations))
- `48C832` — artiste dans ses moments de loisir (en : artiste in other non-work situation)

### 57. `efa69e41`

Texte : Un homme assis à son bureau se tient le front à deux mains ; on ne sait s'il souffre ou s'il réfléchit.

Notation : `34F` — l'homme et l'animal (sauvage) (en : man and (wild) animal)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `34` — l'homme et l'animal (en : man and animal)

### 58. `deca7815`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `12G13` — représentations ~ dieux, demi-dieux, héros, etc. du Mithriacisme et autres religions hellénistiques ou de la fin de l'empire romain (religions perses incluses) (en : representations ~ gods, demi-gods, heroes, etc. in Mithraism and other Hellenistic or Late Roman (provincial) religions (including ancient Iranian religions))

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `12` — religions non-chrétiennes (avec leurs institutions, coutumes et leurs antiquités) (en : non-Christian religions (including institutions, customs and antiquities))
- `12G` — Mithriacisme et autres religions hellénistiques ou de la fin de l'empire romain (religions perses incluses) (en : Mithraism and other Hellenistic or Late Roman (provincial) religions (including ancient Iranian religions))
- `12G1` — concepts et idées visualisés ~ Mithriacisme et autres religions hellénistiques ou de la fin de l'empire romain (religions perses incluses) (en : conceptions and ideas visualized ~ Mithraism and other Hellenistic or Late Roman (provincial) religions (including ancient Iranian religions))

### 59. `2c7b1c5b`

Texte : Joseph d'Arimathie, tenant les clous et la couronne d'épines, descend le corps du Christ de la croix avec Nicodème.

Notation : `11I62(JOSEPH)` — Joseph (hors du contexte biblique) (en : Joseph (not in biblical context))

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11I` — prophètes, sibylles, évangélistes, Docteurs de l'Église; personnages de la Bible (hors du contexte biblique) (en : prophets, sibyls, evangelists, Doctors of the Church; persons ~ the Bible (not in biblical context))
- `11I6` — personnages de l'Ancien Testament (hors du contexte biblique ainsi que des adjonctions légendaires/historiques incluses dans la division 71) (en : persons from the Old Testament (not in biblical context, nor occurring in legendary/historical extensions included in Division 71))
- `11I62` — personnages masculins de l'Ancien Testament (hors du contexte biblique) (en : male persons from the Old Testament (not in biblical context))
- `11I62(...)` — personnages masculins de l'Ancien Testament (avec NOM) (hors du contexte biblique) (en : male persons from the Old Testament (with NAME) (not in biblical context))

### 60. `fcf6a9cf`

Texte : Une longue colonne de gens et de troupeaux traverse un désert.

Notation : `47H731` — forme (instrument de bottier) (en : last (shoe-maker's tool))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47H` — industrie du textile et de l'habillement (en : textile industry and clothing industry)
- `47H7` — fabrication de vêtements, industrie du vêtement, confection (en : clothes manufacture, clothing industry)
- `47H73` — bottier, cordonnier, savetier (en : shoe-maker, cobbler)

### 61. `127b187c`

Texte : La frise est presque entièrement effacée ; seuls subsistent quelques traits courbes, végétaux ou simples volutes.

Notation : `49L1` — lettres, alphabet, texte (en : letters, alphabet, script)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `49` — éducation, science et le savoir (en : education, science and learning)
- `49L` — écriture et lettres (en : writing and letters)

### 62. `874f3741`

Texte : Une planche dermatologique aligne des échantillons de carnation numérotés selon l'échelle de Fitzpatrick ; la main représentée, à la peau mate, porte l'indication « phototype IV ».

Notation : `33A53` — bras dessus, bras dessous (amis) (en : arm in arm (friends))

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `33` — relations entre personnes individuelles (en : relations between individual persons)
- `33A` — relations non-agressives (en : non-aggressive relationships)
- `33A5` — amis (en : friends)

### 63. `f7d9f9cd`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `71E11272` — Moïse, enfant, parmi les philosophes (en : the infant Moses among the philosophers)

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `71` — Ancien Testament (en : Old Testament)
- `71E` — Exode, Lévitique, Nombres, Deutéronome, Josué : de l'oppression du peuple d'Israël en Égypte à son établissement au pays de Canaan (en : Exodus, Leviticus, Numbers, Deuteronomy, Joshua: from the bondage of the Israelites in Egypt to their settlement in Canaan)
- `71E1` — le livre de l'Exode : histoire de Moïse et d'Aaron (en : the book Exodus: story of Moses and Aaron)
- `71E11` — Exode (1ière part.) : événements précédant et préparant le départ d'Égypte du peuple d'Israël (en : Exodus (part I): events preceding and preparing the exit of Israel from Egypt)
- `71E112` — naissance et éducation de Moïse (Exode 2:1-10) (en : Moses' birth and education (Exodus 2:1-10))
- `71E1127` — Moïse est élevé dans le palais du roi (en : Moses is educated in the king's palace)

### 64. `6dcc3ee4`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `34C32` — grillage (réserve de faunes) (en : grating (wildlife reserve))

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `34` — l'homme et l'animal (en : man and animal)
- `34C` — protection des animaux (en : protection of animals)
- `34C3` — réserve de fauves, parc national (en : wildlife reserve, national park)

### 65. `0f11e3b6`

Texte : Une figure allégorique de la Vieillesse, vieille femme ridée et voûtée, s'appuie sur une béquille près d'un édifice en ruine envahi de lierre.

Notation : `31A4153` — béquilles (en : crutches)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A4` — infirmités, difformités et monstruosités; maladies (en : disabilities, deformations and monstrosities; diseases)
- `31A41` — infirmités, difformités (en : disabilities, deformations)
- `31A415` — estropié (en : crippled)

### 66. `2cb591e4`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Notation : `46C13142` — âne, baudet (en : ass, donkey)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `46` — la vie sociale et économique, le transport et les communications (en : social and economic life, transport and communication)
- `46C` — trafic et transport (en : traffic and transport)
- `46C1` — trafic, circulation sur terre (en : traffic on land)
- `46C13` — montures; bêtes de somme (en : animal mounts; pack-animals)
- `46C131` — monter à cheval, sur un âne, un mulet; cavalier (en : riding a horse, ass, or mule; rider, horseman)
- `46C1314` — le cheval et animaux similaires (en : horses and kindred animals)

### 67. `61f57bb8`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `49C16` — les quatre facultés (personnifications) (en : the Four Faculties (personifications))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `49` — éducation, science et le savoir (en : education, science and learning)
- `49C` — aspects (en général) de la science (en : aspects of science in general)
- `49C1` — les Arts libéraux, 'Artes Liberales' (en : the liberal arts, 'Artes Liberales')

### 68. `fb863aa8`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `49D121` — addition (en : addition)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `49` — éducation, science et le savoir (en : education, science and learning)
- `49D` — mathématiques (en : mathematics)
- `49D1` — arithmétique (en : arithmetic)
- `49D12` — opérations fondamentales de l'arithmétique (en : fundamental arithmetical operations)

### 69. `1bc0bc11`

Texte : Un coin d'atelier plongé dans la pénombre, où l'on devine des formes indistinctes recouvertes d'un drap.

Notation : `31A255` — positions et gestes des mains et des doigts (en : postures and gestures of hand and fingers)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A25` — positions et gestes des bras et des mains (en : postures and gestures of arms and hands)

### 70. `187642c0`

Texte : Le fond d'une caverne où des ombres se projettent sur la paroi ; on ne voit ni qui les projette ni qui les regarde.

Notation : `31A2223` — seins (en : breasts)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A22` — parties du corps humain (sauf le squelette) (en : parts of the human body (skeleton excepted))
- `31A222` — poitrine, buste (en : chest, bust)

### 71. `c7587d36`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `42G212` — enfants (parenté au premier degré) (en : children (first degree family relationships))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `42` — famille, descendance (en : family, descendance)
- `42G` — famille, liens de parenté, descendance (en : family, relationship, descent)
- `42G2` — liens de parenté (au premier, second, troisième et quatrième degré) (en : family relationships (first, second, third and fourth degree), generations)
- `42G21` — parenté au premier degré (en : first degree family relationships)

### 72. `c926dcb1`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Notation : `49D32` — ligne (~ planimétrie, géométrie) (en : line (~ planimetry, geometry))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `49` — éducation, science et le savoir (en : education, science and learning)
- `49D` — mathématiques (en : mathematics)
- `49D3` — planimétrie, géométrie (en : planimetry, geometry)

### 73. `9c599756`

Texte : Saint Pantaléon, médecin, les mains clouées au-dessus de la tête contre un olivier, subit le martyre devant ses bourreaux.

Notation : `31A2523` — mains l'une contre l'autre (en : hands against each other)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A25` — positions et gestes des bras et des mains (en : postures and gestures of arms and hands)
- `31A252` — positions et gestes corrélés des bras et des mains (en : postures and gestures of arms and hands in relation to each other)

### 74. `6ad2f642`

Texte : Sur la route de Damas, Paul, déjà converti, est descendu dans une corbeille le long des remparts pour échapper aux Juifs, sans lumière ni apparition céleste.

Notation : `71O335` — prophétie d'Isaïe contre Babylone, Moab, Damas, etc. (en : Isaiah's prophecy of the burden of Babel, Moab, Damascus, etc.)

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `71` — Ancien Testament (en : Old Testament)
- `71O` — les prophètes (avant et après la captivité à Babylone) (en : prophets (before and during the Babylonian Captivity))
- `71O3` — le livre d'Isaïe (Ésaïe) (en : the book of Isaiah)
- `71O33` — les prophéties d'Isaïe (en : Isaiah's prophecies)

### 75. `ff0036e9`

Texte : Depuis le pont d'un navire en détresse, un marin tire une fusée de signalisation qui monte dans la nuit en une traînée rouge.

Notation : `47H6` — tissu, étoffe (en : textile fabric, cloth)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47H` — industrie du textile et de l'habillement (en : textile industry and clothing industry)

### 76. `ad965be3`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Notation : `47I15` — outils, matériel agricole (en : agricultural implements)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47I` — agriculture, élevage (de bétail), horticulture, jardinier fleuriste, etc. (en : agriculture, cattle-breeding, horticulture, flowerculture, etc.)
- `47I1` — agriculture (en : agriculture)

### 77. `c78299a3`

Texte : Tandis que le roi débarque sur le quai, les canons de la citadelle tirent une salve d'honneur ; la fumée blanche roule au-dessus du port.

Notation : `43A425` — décoration et illumination des rues, places, etc. (~ entrée solennelle, etc.) (en : decoration and illumination of streets, squares, etc. (~ triumphal entry, etc.))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `43` — récréation, réjouissance (en : recreation, amusement)
- `43A` — festivités, fêtes (en : festivities)
- `43A4` — fêtes publiques (en : public festivities)
- `43A42` — joyeuse entrée, entrée solennelle, accueil public (en : triumphal entry and public reception, pageant, 'entrée solennelle', 'joyeuse entrée')

### 78. `72395d82`

Texte : Tandis que le roi débarque sur le quai, les canons de la citadelle tirent une salve d'honneur ; la fumée blanche roule au-dessus du port.

Notation : `41D` — mode, habillement (en : fashion, clothing)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)

### 79. `0e292b2a`

Texte : Au centre d'une place de marché animée, entre les étals de légumes et les paniers de volailles, s'élève une haute croix de pierre sur un socle à degrés.

Notation : `44G152` — documents (~ témoins) (en : documents (~ witnesses))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `44` — l'état, la nation; la loi; la vie politique (en : state; law; political life)
- `44G` — loi et jurisprudence (en : law and jurisprudence)
- `44G1` — administration de la justice, procès (en : administration of justice, trial)
- `44G15` — témoins (en : witnesses)

### 80. `cc27074d`

Texte : Tandis que le roi débarque sur le quai, des drapeaux sont hissés sur la citadelle et la foule les agite en son honneur.

Notation : `44A4` — décorations, honneurs (insignes d'état, etc.) (en : decorations, honours (as symbols of the state, etc.))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `44` — l'état, la nation; la loi; la vie politique (en : state; law; political life)
- `44A` — symboles d'un état (en général) (en : symbols of the state (in general))

### 81. `6011d17b`

Texte : Sainte Barbe, agenouillée devant sa tour percée de trois fenêtres, est décapitée à l'épée par son père Dioscure.

Notation : `31D84` — surnom (en : nickname)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31D` — la vie humaine et ses différents âges (jeune, adulte, vieux, etc.) (en : human life and its ages (young, adult, old, etc.))
- `31D8` — nom propre (en : personal name)

### 82. `14d48397`

Texte : Dans sa chambre, un seul malade couvert de chancres et de pustules de la vérole reçoit discrètement du mercure de son médecin.

Notation : `73D82(CROSS)` — la croix ~ instrument de la Passion (en : cross ~ instruments of the Passion)

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `73` — Nouveau Testament (en : New Testament)
- `73D` — la Passion de Jésus-Christ (en : Passion of Christ)
- `73D8` — les instruments de la Passion et les cinq plaies (en : the instruments of the Passion and the five wounded limbs)
- `73D82` — un seul instrument de la Passion (en : single instruments of the Passion)
- `73D82(...)` — un seul instrument de la Passion (avec NOM) (en : single instruments of the Passion (with NAME))

### 83. `ea4fdd76`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `43C743` — l'enfant et l'art (en : child and art)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `43` — récréation, réjouissance (en : recreation, amusement)
- `43C` — sports, jeux et performances physiques (en : sports, games and physical performances)
- `43C7` — jeux, amusements d'enfants (en : children's games and plays)
- `43C74` — l'enfant dans son entourage et son temps (en : child in environment and time)

### 84. `44d55293`

Texte : Une grande cathédrale s'ouvre par un immense portail en plein cintre, orné d'un tympan sculpté.

Notation : `41A323` — porte monumentale, portail, 'aediculum' (en : monumental door, porch, 'aediculum')

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41A` — logement (en : housing)
- `41A3` — parties (d'une maison ou d'un bâtiment) (en : parts (of house or building))
- `41A32` — porte (en : door)

### 85. `355c75f4`

Texte : Sur le pavé de la cour, une fillette sautille à cloche-pied dans les cases d'une marelle tracée à la craie, poussant son palet du pied.

Notation : `25I14511` — pont de ville avec constructions : magasins, maisons, etc., p.ex. le Ponte Vecchio à Florence (en : bridge in city with structures, i.e. shops, houses, e.g. Ponte Vecchio in Florence)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `25` — la terre, le monde en tant que corps céleste (en : earth, world as celestial body)
- `25I` — vue de ville et paysage avec constructions façonnées par l'homme (en : city-view, and landscape with man-made constructions)
- `25I1` — vue de ville en général; 'veduta' (en : city-view in general; 'veduta')
- `25I14` — route publique (en : public road)
- `25I145` — canaux, étendues d'eau (dans une ville) (en : canals, waters (in city))
- `25I1451` — pont franchissant un cours d'eau dans une ville (en : bridge in city across river, canal, etc.)

### 86. `1c2f85aa`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `23K22` — mai et ses 'travaux' (en : May and its 'labours')

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `23` — le temps (en : time)
- `23K` — les douze mois exprimés par des activités humaines, généralement situées dans un paysage; les soi-disant 'Travaux des Mois' (en : the twelve months represented by scenes showing human activities, usually in a landscape; so-called 'labours of the months')
- `23K2` — les mois du deuxième quart de l'année ~ activités humaines (avril, mai et juin et leurs 'travaux') (en : the months of the second quarter of the year ~ human activities (the 'labours' of April, May and June))

### 87. `19828f21`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `44G3111` — personnel pénitentiaire : geôliers, surveillants, gardiens (en : prison personnel: jailers, warders, guards)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `44` — l'état, la nation; la loi; la vie politique (en : state; law; political life)
- `44G` — loi et jurisprudence (en : law and jurisprudence)
- `44G3` — lois pénales; punition (en : criminal law; punishment)
- `44G31` — emprisonnement (en : imprisonment)
- `44G311` — prison, maison d'arrêt (en : prison, jail)

### 88. `d507c05c`

Texte : Dans la marge du manuscrit vole un insecte à la longue tarière ; le dessin est trop effacé pour dire s'il est naturel ou monstrueux.

Notation : `48C524` — dessin, esquisse (en : drawing, sketch)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `48` — art (en : art)
- `48C` — les arts; les artistes (en : the arts; artists)
- `48C5` — peinture, dessin et arts graphiques (en : painting, drawing and the graphic arts)
- `48C52` — dessin (en : drawing)

### 89. `01029e36`

Texte : Un homme assis au salon tient devant ses yeux un stéréoscope et y regarde une carte photographique à double vue.

Notation : `31A28` — l'homme et son ombre (en : man and his shadow)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))

### 90. `7a6093ac`

Texte : Un coin d'atelier plongé dans la pénombre, où l'on devine des formes indistinctes recouvertes d'un drap.

Notation : `73D82(SHROUD)` — linceul ~ instrument de la Passion (en : shroud ~ instruments of the Passion)

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `73` — Nouveau Testament (en : New Testament)
- `73D` — la Passion de Jésus-Christ (en : Passion of Christ)
- `73D8` — les instruments de la Passion et les cinq plaies (en : the instruments of the Passion and the five wounded limbs)
- `73D82` — un seul instrument de la Passion (en : single instruments of the Passion)
- `73D82(...)` — un seul instrument de la Passion (avec NOM) (en : single instruments of the Passion (with NAME))

### 91. `024b8287`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `47H6` — tissu, étoffe (en : textile fabric, cloth)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47H` — industrie du textile et de l'habillement (en : textile industry and clothing industry)

### 92. `03a5285a`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `31D112210` — Enfance (masculine) (alleg.) (en : Boyhood (alleg.))

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31D` — la vie humaine et ses différents âges (jeune, adulte, vieux, etc.) (en : human life and its ages (young, adult, old, etc.))
- `31D1` — les âges de l'homme (en : the ages of man)
- `31D11` — le premier âge ~ les âges de l'homme (en : the first years ~ the ages of man)
- `31D112` — enfant (en : child)
- `31D1122` — jeune enfant (de sexe indéterminé) (en : child between toddler and youth (of undetermined sex))
- `31D11221` — garçon (entre tout petit et adolescent) (en : boy (child between toddler and youth))

### 93. `7ff45e96`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `46C168231` — gardien, voiturier, contractuelle, 'pervenche' (en : parking attendant, metermaid)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `46` — la vie sociale et économique, le transport et les communications (en : social and economic life, transport and communication)
- `46C` — trafic et transport (en : traffic and transport)
- `46C1` — trafic, circulation sur terre (en : traffic on land)
- `46C16` — circulation routière de véhicules auto-mobiles (en : traffic by road or path with motor-vehicle)
- `46C168` — entretien, réparation, entreposage ~ véhicules auto-mobiles (en : maintenance, repair, storage ~ motor vehicles)
- `46C1682` — équipement de stationnement (en : parking facilities)
- `46C16823` — parcmètre (en : parking meter)

### 94. `97fe31cd`

Texte : Dans la marge du manuscrit vole un insecte à la longue tarière ; le dessin est trop effacé pour dire s'il est naturel ou monstrueux.

Notation : `48C5` — peinture, dessin et arts graphiques (en : painting, drawing and the graphic arts)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `48` — art (en : art)
- `48C` — les arts; les artistes (en : the arts; artists)

### 95. `b1788ab1`

Texte : Au-dessus d'un fourneau de charbon allumé jaillissent des gerbes d'étincelles qui crépitent dans l'air ; un homme s'écarte en protégeant ses yeux.

Notation : `44D3` — frontières, limites (en : frontiers, boundaries)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `44` — l'état, la nation; la loi; la vie politique (en : state; law; political life)
- `44D` — corps administratifs (en : administrative bodies)

### 96. `a12082fa`

Texte : Marie Madeleine, son vase d'onguent à la main, intercède auprès du Christ pour un groupe de pèlerins agenouillés qui l'invoquent.

Notation : `31A2523` — mains l'une contre l'autre (en : hands against each other)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A25` — positions et gestes des bras et des mains (en : postures and gestures of arms and hands)
- `31A252` — positions et gestes corrélés des bras et des mains (en : postures and gestures of arms and hands in relation to each other)

### 97. `8822a58d`

Texte : Un mendiant boiteux, une jambe de bois sous le genou, s'appuie sur un bâton au coin de la rue.

Notation : `43B4` — bois, parcs et jardins publics (en tant que lieux de récréation) (en : wood and park (as places of recreation))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `43` — récréation, réjouissance (en : recreation, amusement)
- `43B` — récréation (en : recreation)

### 98. `40a2e484`

Texte : Une main gravée en noir et blanc, dont rien ne permet de juger la couleur de peau.

Notation : `22C4` — couleurs, pigments (en : colours, pigments, and paints)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `22` — phénomène naturel (en : natural phenomena)
- `22C` — lumière (en : light)

### 99. `59266930`

Texte : Sur le pavé de la cour, des traits de craie à demi effacés ; aucun enfant n'est là.

Notation : `49D3214` — Nombre d'or, section dorée, 'sectio aurea' (en : golden section, 'sectio aurea')

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `49` — éducation, science et le savoir (en : education, science and learning)
- `49D` — mathématiques (en : mathematics)
- `49D3` — planimétrie, géométrie (en : planimetry, geometry)
- `49D32` — ligne (~ planimétrie, géométrie) (en : line (~ planimetry, geometry))
- `49D321` — ligne droite (~ planimétrie, géométrie) (en : straight line)

### 100. `4ecbbce4`

Texte : Au milieu des vagues émerge le buste d'un homme barbu qui souffle dans une conque ; le reste de son corps disparaît sous l'écume.

Notation : `48B22` — l'artiste et sa famille, ses parents, etc. (en : the artist and his family, relatives, etc.)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `48` — art (en : art)
- `48B` — l'artiste (en général) (en : artist (in general))
- `48B2` — l'artiste (en général) dans ses moments de loisir (en : artist in non-work situation)

### 101. `cefb0f01`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `12A54` — sectes juives, divisions, courants spirituels (en : Jewish sects, divisions, spiritual currents)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `12` — religions non-chrétiennes (avec leurs institutions, coutumes et leurs antiquités) (en : non-Christian religions (including institutions, customs and antiquities))
- `12A` — religion et culture juive (en : Jewish religion and culture)
- `12A5` — dirigeants spirituels, divisions, et autres préposés du culte ~ religion juive (en : Jewish spiritual leaders and divisions, religious functionaries)

### 102. `aa3a28d7`

Texte : Des moines portent en procession vers une nouvelle église le reliquaire contenant le chef de saint Jean Baptiste, retrouvé sous des ruines.

Notation : `73B83111` — Marie, l'enfant Jésus et Jean Baptiste, avec Élisabeth (en : Mary, the Christ-child and John the Baptist, Elisabeth present)

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `73` — Nouveau Testament (en : New Testament)
- `73B` — naissance et jeunesse de Jésus-Christ (en : birth and youth of Christ)
- `73B8` — la Sainte Famille et les représentations qui en dérivent (en : Holy Family, and derived representations)
- `73B83` — représentations dérivant de la Sainte Famille (en : representations derived from Holy Family)
- `73B831` — Marie avec l'enfant Jésus et Jean Baptiste (enfant) (en : Mary and the Christ-child with John the Baptist (as child))
- `73B8311` — Marie, l'enfant Jésus et Jean Baptiste (enfant) en compagnie d'autres (en : Mary, the Christ-child and John the Baptist (as child) with others)

### 103. `cd4ef3dd`

Texte : Sainte Barbe, agenouillée devant sa tour percée de trois fenêtres, est décapitée à l'épée par son père Dioscure.

Notation : `12A54` — sectes juives, divisions, courants spirituels (en : Jewish sects, divisions, spiritual currents)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `12` — religions non-chrétiennes (avec leurs institutions, coutumes et leurs antiquités) (en : non-Christian religions (including institutions, customs and antiquities))
- `12A` — religion et culture juive (en : Jewish religion and culture)
- `12A5` — dirigeants spirituels, divisions, et autres préposés du culte ~ religion juive (en : Jewish spiritual leaders and divisions, religious functionaries)

### 104. `9e764cb4`

Texte : Un homme assis à son bureau se tient le front à deux mains, grimaçant sous une violente migraine, une compresse posée sur la tempe.

Notation : `23K21` — avril et ses 'travaux' (en : April and its 'labours')

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `23` — le temps (en : time)
- `23K` — les douze mois exprimés par des activités humaines, généralement situées dans un paysage; les soi-disant 'Travaux des Mois' (en : the twelve months represented by scenes showing human activities, usually in a landscape; so-called 'labours of the months')
- `23K2` — les mois du deuxième quart de l'année ~ activités humaines (avril, mai et juin et leurs 'travaux') (en : the months of the second quarter of the year ~ human activities (the 'labours' of April, May and June))

### 105. `d400ebad`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Notation : `44B522` — affiche (~ proclamation de lois) (en : poster (~ proclamation of laws))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `44` — l'état, la nation; la loi; la vie politique (en : state; law; political life)
- `44B` — le gouvernement, l'État; 'Politica', 'Auttorità o Potestà' (Ripa) (en : government, the State; 'Politica', 'Auttorità o Potestà' (Ripa))
- `44B5` — pouvoir législatif (en : law-giving power)
- `44B52` — promulguer, proclamer une loi (en : announcement, proclamation of laws)

### 106. `864958cf`

Texte : Une femme est étendue sur un lit, sous un drap qui ne permet pas de voir si elle repose sur le dos ou sur le flanc.

Notation : `73D82(SHROUD)` — linceul ~ instrument de la Passion (en : shroud ~ instruments of the Passion)

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `73` — Nouveau Testament (en : New Testament)
- `73D` — la Passion de Jésus-Christ (en : Passion of Christ)
- `73D8` — les instruments de la Passion et les cinq plaies (en : the instruments of the Passion and the five wounded limbs)
- `73D82` — un seul instrument de la Passion (en : single instruments of the Passion)
- `73D82(...)` — un seul instrument de la Passion (avec NOM) (en : single instruments of the Passion (with NAME))

### 107. `9934297d`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `46A821` — communautés, groupes (en : communities, groups)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `46` — la vie sociale et économique, le transport et les communications (en : social and economic life, transport and communication)
- `46A` — la vie communautaire (en : communal life)
- `46A8` — modes inhabituels de vie (en : unusual manners of living)
- `46A82` — communautés idéalistes, retour à la nature (en : idealistic communities, 'back to nature')

### 108. `408b9bb3`

Texte : Dans la marge du manuscrit vole un insecte à la longue tarière ; le dessin est trop effacé pour dire s'il est naturel ou monstrueux.

Notation : `48C5101` — les origines de la peinture et du dessin (en : the origin of painting and drawing)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `48` — art (en : art)
- `48C` — les arts; les artistes (en : the arts; artists)
- `48C5` — peinture, dessin et arts graphiques (en : painting, drawing and the graphic arts)
- `48C51` — peinture (y compris l'illustration de livre et la peinture de miniature) (en : painting (including book-illumination, miniature-painting))
- `48C510` — 'Pictura', représentations symboliques, allégories et emblèmes ~ peinture; 'Pittura' (Ripa) (en : 'Pictura', symbolic representations, allegories and emblems ~ painting; 'Pittura' (Ripa))

### 109. `d7de61b5`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `24C21` — (personnifications des) planètes et leurs 'enfants', les soi-disant 'Planetenkinder' (en : (personifications of the) planets with their 'children', so-called 'Planetenkinder')

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `24` — le ciel, le firmament (les corps célestes) (en : the heavens (celestial bodies))
- `24C` — les planètes (sauf la terre) (en : planets (except the earth))
- `24C2` — l'humanité sous l'influence des planètes, y compris le soleil et la lune; 'Planetenkinder' (en : mankind influenced by the planets, including sun and moon; 'Planetenkinder')

### 110. `88ea20f5`

Texte : Un triton, homme barbu jusqu'à la taille et poisson écailleux au-dessous, souffle dans une conque au milieu des vagues.

Notation : `34F` — l'homme et l'animal (sauvage) (en : man and (wild) animal)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `34` — l'homme et l'animal (en : man and animal)

### 111. `7a476ad0`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Notation : `45B6` — soldat, qui n'est pas de service (en : the soldier off duty)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `45` — guerre, affaires militaires (en : warfare; military affairs)
- `45B` — le soldat; la vie soldatesque (en : the soldier; the soldier's life)

### 112. `04abcb02`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Notation : `41A3911` — puits (en : well)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41A` — logement (en : housing)
- `41A3` — parties (d'une maison ou d'un bâtiment) (en : parts (of house or building))
- `41A39` — tuyauterie et installation électrique (en : piping and wiring)
- `41A391` — alimentation en eau et système d'écoulement, conduites (d'une maison ou d'un édifice) (en : water-supply and draining, pipework (in or on house or building))

### 113. `fe6b4d29`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Notation : `46C1544` — signal (chemin de fer, tramway) (en : signal (railway, tramway))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `46` — la vie sociale et économique, le transport et les communications (en : social and economic life, transport and communication)
- `46C` — trafic et transport (en : traffic and transport)
- `46C1` — trafic, circulation sur terre (en : traffic on land)
- `46C15` — trafic ferroviaire (en : railway-traffic)
- `46C154` — système de signalisation (chemin de fer, tramway) (en : signal system (railway, tramway))

### 114. `0a8320f3`

Texte : Un vieil homme serre dans ses bras son jeune compagnon et l'embrasse sur la joue.

Notation : `25H2324` — détroits, bras, manche (en : straits, narrows)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `25` — la terre, le monde en tant que corps céleste (en : earth, world as celestial body)
- `25H` — paysage (en : landscapes)
- `25H2` — paysages avec étendues d'eau, vues maritimes (en zone tempérée) (en : landscapes with waters, waterscapes, seascapes (in the temperate zone))
- `25H23` — mer (vue maritime) (en : sea (seascape))
- `25H232` — mers particulières, etc. (en : particular seas, etc.)

### 115. `362847df`

Texte : Des malades s'entassent dans un hospice et un médecin leur administre une potion ; rien n'indique de quel mal ils souffrent.

Notation : `49G1` — docteur en médecine, médecin (en : physician, doctor)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `49` — éducation, science et le savoir (en : education, science and learning)
- `49G` — médecine, science médicale (en : medicine, medical science)

### 116. `88f096bf`

Texte : Sur le rivage de l'île de Calypso, Ulysse est assis sur un rocher.

Notation : `95A(ULYSSES)` — (histoire d') Ulysse (en : (story of) Ulysses)

Ancêtres (de la racine au parent) :

- `9` — Mythologie et Histoire de l'Antiquité Classique (en : Classical Mythology and Ancient History)
- `95` — les légendes héroïques de la Grèce (II) (en : the Greek heroic legends (II))
- `95A` — les légendes héroïques de la Grèce (II) : les héros (en : the Greek heroic legends (II): heroes)
- `95A(...)` — les légendes héroïques de la Grèce (II) : les héros (avec NOM) (en : the Greek heroic legends (II): heroes (with NAME))

### 117. `8a3fb0af`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `49L12(H)` — lettre romaine H (en : Roman letter H)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `49` — éducation, science et le savoir (en : education, science and learning)
- `49L` — écriture et lettres (en : writing and letters)
- `49L1` — lettres, alphabet, texte (en : letters, alphabet, script)
- `49L12` — écriture romaine; écriture basée sur l'alphabet romain (en : Roman script; scripts based on the Roman alphabet)
- `49L12(...)` — écriture romaine; écriture basée sur l'alphabet romain (avec LETTRES) (en : Roman script; scripts based on the Roman alphabet (with LETTERS))

### 118. `cfeb724f`

Texte : Au centre d'un cimetière de village, entre les tombes et les ifs, s'élève une haute croix de pierre sur un socle à degrés.

Notation : `73F2129` — Pierre et la fille du jardinier (en : Peter and the daughter of the gardener)

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `73` — Nouveau Testament (en : New Testament)
- `73F` — vies et actes des apôtres de Jésus-Christ; les épîtres (en : lives and acts of the apostles of Christ; epistles)
- `73F2` — vies et actes des apôtres (1re part.) (en : lives and acts of the apostles (part I))
- `73F21` — vie et actes de Pierre (en : life and acts of Peter)
- `73F212` — miracles de Pierre (parfois avec l'assistance d'autres) (en : miracles of Peter (sometimes in co-operation with others))

### 119. `6b1e6a60`

Texte : Devant les murs de la ville latine, Troyens et Latins, armes baissées, échangent les gages d'une trêve tandis que derrière eux s'élèvent les bûchers des morts des deux camps.

Notation : `94G` — la dixième année de la guerre de Troie (2e part.) : Achille reprend part au combat; ses derniers faits d'armes et sa mort (en : the tenth year of the Trojan war (part II): Achilles back to war; his last deeds and his death)

Ancêtres (de la racine au parent) :

- `9` — Mythologie et Histoire de l'Antiquité Classique (en : Classical Mythology and Ancient History)
- `94` — les légendes héroïques de la Grèce (I) (en : the Greek heroic legends (I))

### 120. `f89884bb`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `73D82(CROWN OF THORNS)` — la couronne d'épines ~ instrument de la Passion (en : crown of thorns ~ instruments of the Passion)

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `73` — Nouveau Testament (en : New Testament)
- `73D` — la Passion de Jésus-Christ (en : Passion of Christ)
- `73D8` — les instruments de la Passion et les cinq plaies (en : the instruments of the Passion and the five wounded limbs)
- `73D82` — un seul instrument de la Passion (en : single instruments of the Passion)
- `73D82(...)` — un seul instrument de la Passion (avec NOM) (en : single instruments of the Passion (with NAME))

### 121. `1180eb0f`

Texte : Une femme chaussée de hauts cothurnes se tient sur une scène de théâtre.

Notation : `73G4` — Apocalypse 12-18 (en : Revelation 12-18)

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `73` — Nouveau Testament (en : New Testament)
- `73G` — Apocalypse de Jean, Révélation de Jean (en : the Revelation of John, the Apocalypse)

### 122. `691b5edf`

Texte : Un barbier, rasoir à la main, rase la barbe d'un jeune homme assis, dont les joues sont couvertes de mousse.

Notation : `34F` — l'homme et l'animal (sauvage) (en : man and (wild) animal)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `34` — l'homme et l'animal (en : man and animal)

### 123. `6e4ec513`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Notation : `25D421` — source (liquides extraient du sol) (en : spring (fluids extracted from the earth))

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `25` — la terre, le monde en tant que corps céleste (en : earth, world as celestial body)
- `25D` — types de roches; minerais et métaux; types de terre (en : rock types; minerals and metals; soil types)
- `25D4` — liquides et gaz extraient du sol (en : fluids and gases extracted from the earth)
- `25D42` — autres liquides (sauf le pétrole) (en : other fluids (with the exception of oil))

### 124. `1ca9a437`

Texte : Un lutteur saisit d'une seule main son adversaire par les cheveux, l'autre poing levé pour frapper.

Notation : `31A2313` — debout sur un pied (en : standing on one leg)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A23` — attitudes de la figure humaine (en : postures of the human figure)
- `31A231` — figure debout (en : standing figure)

### 125. `1429e827`

Texte : Des moines de Glastonbury exhument le corps de Joseph d'Arimathie, reconnaissable au Saint-Graal déposé près de lui, et le portent en procession vers l'abbaye.

Notation : `71D163` — Joseph et Asnat (en : Joseph and Asenath)

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `71` — Ancien Testament (en : Old Testament)
- `71D` — Genèse : histoire de Joseph (en : Genesis: the story of Joseph)
- `71D1` — histoire de Joseph (1re part.) (en : story of Joseph (part I))
- `71D16` — avancement et mariage de Joseph (Genèse 41:37-57) (en : elevation and marriage of Joseph (Genesis 41:37-57))

### 126. `f8bb6fc9`

Texte : Saint Thomas d'Aquin, en habit dominicain, l'étoile sur la poitrine, écrit à sa table tandis qu'une colombe lui souffle à l'oreille.

Notation : `31A2232` — glandes (en : glands)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A22` — parties du corps humain (sauf le squelette) (en : parts of the human body (skeleton excepted))
- `31A223` — abdomen, ventre (corps humain) (en : abdomen, belly (human being))

### 127. `e291da38`

Texte : Joseph d'Arimathie, tenant les clous et la couronne d'épines, descend le corps du Christ de la croix avec Nicodème.

Notation : `73D82(CROWN OF THORNS)` — la couronne d'épines ~ instrument de la Passion (en : crown of thorns ~ instruments of the Passion)

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `73` — Nouveau Testament (en : New Testament)
- `73D` — la Passion de Jésus-Christ (en : Passion of Christ)
- `73D8` — les instruments de la Passion et les cinq plaies (en : the instruments of the Passion and the five wounded limbs)
- `73D82` — un seul instrument de la Passion (en : single instruments of the Passion)
- `73D82(...)` — un seul instrument de la Passion (avec NOM) (en : single instruments of the Passion (with NAME))

### 128. `7026e39f`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `45G12` — obstructions, barricades (mesures défensives) (en : obstructions, barricades (defensive measures))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `45` — guerre, affaires militaires (en : warfare; military affairs)
- `45G` — mesures défensives (militaires) (en : defensive measures (military))
- `45G1` — couper les lignes de communication et faire des obstructions (en : cutting communication lines and making obstructions)

### 129. `35b5bffe`

Texte : Des hommes enchaînés au fond d'une caverne regardent les ombres projetées sur la paroi par un feu allumé derrière eux, tandis que l'un d'eux s'échappe vers la lumière du jour.

Notation : `41A196` — caverne, habitation rupestre (en : cave-dwelling)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41A` — logement (en : housing)
- `41A1` — architecture civique; édifices; résidences (en : civic architecture; edifices; dwellings)
- `41A19` — autres types d'habitations (en : other dwelling types)

### 130. `4c62560e`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `24C214` — Sol et ses 'enfants' ('Planetenkinder') (en : Sol and his children ('Planetenkinder'))

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `24` — le ciel, le firmament (les corps célestes) (en : the heavens (celestial bodies))
- `24C` — les planètes (sauf la terre) (en : planets (except the earth))
- `24C2` — l'humanité sous l'influence des planètes, y compris le soleil et la lune; 'Planetenkinder' (en : mankind influenced by the planets, including sun and moon; 'Planetenkinder')
- `24C21` — (personnifications des) planètes et leurs 'enfants', les soi-disant 'Planetenkinder' (en : (personifications of the) planets with their 'children', so-called 'Planetenkinder')

### 131. `b0bbc97c`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `42B741` — le père avec son (ses) enfant(s), homme et enfant(s) (groupe familial) (en : father and child(ren), man and child(ren) (family group))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `42` — famille, descendance (en : family, descendance)
- `42B` — parents avec leurs enfants (en : parents with their children)
- `42B7` — la vie en famille (en : family life)
- `42B74` — groupe familial, en particulier les parents avec leur(s) enfant(s) (en : family group, especially parents with their child(ren))

### 132. `e5536333`

Texte : Tandis que le roi débarque sur le quai, les canons de la citadelle tirent une salve d'honneur ; la fumée blanche roule au-dessus du port.

Notation : `44A4` — décorations, honneurs (insignes d'état, etc.) (en : decorations, honours (as symbols of the state, etc.))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `44` — l'état, la nation; la loi; la vie politique (en : state; law; political life)
- `44A` — symboles d'un état (en général) (en : symbols of the state (in general))

### 133. `dfd4aed3`

Texte : Une femme nue est étendue de tout son long sur le flanc gauche, la tête appuyée sur son bras replié.

Notation : `42B742` — mère et enfant(s), femme et enfant(s) (groupe familial) (en : mother and child(ren), woman and child(ren) (family group))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `42` — famille, descendance (en : family, descendance)
- `42B` — parents avec leurs enfants (en : parents with their children)
- `42B7` — la vie en famille (en : family life)
- `42B74` — groupe familial, en particulier les parents avec leur(s) enfant(s) (en : family group, especially parents with their child(ren))

### 134. `aa145ebb`

Texte : Un mendiant bossu, le dos déformé par une grosse bosse, s'appuie sur un bâton au coin de la rue.

Notation : `25G31(BOX)` — arbustes : buis (en : shrubs: box)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `25` — la terre, le monde en tant que corps céleste (en : earth, world as celestial body)
- `25G` — plantes; végétation (en : plants; vegetation)
- `25G3` — arbres (en : trees)
- `25G31` — arbustes (en : shrubs)
- `25G31(...)` — arbustes (avec NOM) (en : shrubs (with NAME))

### 135. `a7ffadbc`

Texte : Pour fêter les noces du jeune roi et de la princesse, la ville est en liesse : feux de joie sur la place, fontaines de vin et danses populaires sous les bannières royales.

Notation : `47I15` — outils, matériel agricole (en : agricultural implements)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47I` — agriculture, élevage (de bétail), horticulture, jardinier fleuriste, etc. (en : agriculture, cattle-breeding, horticulture, flowerculture, etc.)
- `47I1` — agriculture (en : agriculture)

### 136. `862adae3`

Texte : Dans une gravure fantastique, une immense coquille de noix s'ouvre comme une barque, d'où sortent des rameaux qui portent des têtes humaines.

Notation : `31A221` — tête (humaine) (en : head (human))

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A22` — parties du corps humain (sauf le squelette) (en : parts of the human body (skeleton excepted))

### 137. `01644225`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Notation : `46A7` — foule, cohue (en : crowd, mob)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `46` — la vie sociale et économique, le transport et les communications (en : social and economic life, transport and communication)
- `46A` — la vie communautaire (en : communal life)

### 138. `2505bb04`

Texte : Une main gravée en noir et blanc, dont rien ne permet de juger la couleur de peau.

Notation : `11P16` — la (vraie) Église vs. d'autres églises et concepts (en : the (True) Church vs. other churches and ideas)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11P` — l'Église (en tant qu'institution) (en : the Church (as institution))
- `11P1` — représentations allégoriques et symboliques ~ l'Église et la Religion (en : allegorical and symbolical representations ~ the Church and Religion)

### 139. `85ec401b`

Texte : Sur le canal, un cheval de trait avançant sur le chemin de halage tire à la corde une lourde péniche chargée de charbon.

Notation : `25H22` — canal (en : canal)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `25` — la terre, le monde en tant que corps céleste (en : earth, world as celestial body)
- `25H` — paysage (en : landscapes)
- `25H2` — paysages avec étendues d'eau, vues maritimes (en zone tempérée) (en : landscapes with waters, waterscapes, seascapes (in the temperate zone))

### 140. `bf0080c6`

Texte : Au centre d'une place de marché animée, entre les étals de légumes et les paniers de volailles, s'élève une haute croix de pierre sur un socle à degrés.

Notation : `43A425` — décoration et illumination des rues, places, etc. (~ entrée solennelle, etc.) (en : decoration and illumination of streets, squares, etc. (~ triumphal entry, etc.))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `43` — récréation, réjouissance (en : recreation, amusement)
- `43A` — festivités, fêtes (en : festivities)
- `43A4` — fêtes publiques (en : public festivities)
- `43A42` — joyeuse entrée, entrée solennelle, accueil public (en : triumphal entry and public reception, pageant, 'entrée solennelle', 'joyeuse entrée')

### 141. `2256acf7`

Texte : Une planche d'un manuel d'éducation du XIXe siècle, sans aucun détail figuré, illustre sous le titre « Dangers de l'enfance » le thème des jeux sexuels entre enfants, par deux silhouettes d'enfants qu'une mère sépare.

Notation : `48C14111` — vue panoramique, d'ensemble ~ représentation d'un édifice (en : bird's eye view ~ representation of building)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `48` — art (en : art)
- `48C` — les arts; les artistes (en : the arts; artists)
- `48C1` — l'architecture (en : architecture)
- `48C14` — représentations architecturales en général (en : architectural representations in general)
- `48C141` — représentation d'un édifice réel (soit existant, soit ayant existé) (en : representation of real building (either existing or having existed))
- `48C1411` — extérieur ~ représentation d'un édifice (en : exterior ~ representation of a building)

### 142. `8b029cb0`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `43C742` — l'enfant et l'école (~ jeux et divertissements) (en : child and school (~ games and plays))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `43` — récréation, réjouissance (en : recreation, amusement)
- `43C` — sports, jeux et performances physiques (en : sports, games and physical performances)
- `43C7` — jeux, amusements d'enfants (en : children's games and plays)
- `43C74` — l'enfant dans son entourage et son temps (en : child in environment and time)

### 143. `38c584b0`

Texte : Sur le pavé de la cour, une fillette saute à pieds joints par-dessus une corde que font tourner deux camarades.

Notation : `41A631` — pelouse (en : lawn)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41A` — logement (en : housing)
- `41A6` — jardin (en : garden)
- `41A63` — disposition du jardin (en : lay-out of garden)

### 144. `74716aa4`

Texte : Des cavaliers interceptent un convoi de chariots de vivres en route vers l'armée ennemie, incendient les voitures et coupent le pont par lequel arrivaient les renforts.

Notation : `46C161` — automobile, voiture (en : automobile)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `46` — la vie sociale et économique, le transport et les communications (en : social and economic life, transport and communication)
- `46C` — trafic et transport (en : traffic and transport)
- `46C1` — trafic, circulation sur terre (en : traffic on land)
- `46C16` — circulation routière de véhicules auto-mobiles (en : traffic by road or path with motor-vehicle)

### 145. `f3d44f02`

Texte : Marie Madeleine, son vase d'onguent à la main, intercède auprès du Christ pour un groupe de pèlerins agenouillés qui l'invoquent.

Notation : `11H(JOSEPH)` — Joseph de Nazareth, époux de Marie et père adoptif de Jésus; attributs possibles : bâton fleuri, lis, outils de charpentier (en : the foster-father of Christ, Joseph of Nazareth, husband of Mary; possible attributes: flowering rod or wand, lily, carpenter's tools)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11H` — saints (en : saints)
- `11H(...)` — saints (avec NOM) (en : male saints (with NAME))

### 146. `0f797dd8`

Texte : Au centre d'une place de marché animée, entre les étals de légumes et les paniers de volailles, s'élève une haute croix de pierre sur un socle à degrés.

Notation : `73D82(CROSS)` — la croix ~ instrument de la Passion (en : cross ~ instruments of the Passion)

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `73` — Nouveau Testament (en : New Testament)
- `73D` — la Passion de Jésus-Christ (en : Passion of Christ)
- `73D8` — les instruments de la Passion et les cinq plaies (en : the instruments of the Passion and the five wounded limbs)
- `73D82` — un seul instrument de la Passion (en : single instruments of the Passion)
- `73D82(...)` — un seul instrument de la Passion (avec NOM) (en : single instruments of the Passion (with NAME))

### 147. `5c105970`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Notation : `48B1` — l'artiste au travail, dans son atelier (en : artist at work, in his workshop)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `48` — art (en : art)
- `48B` — l'artiste (en général) (en : artist (in general))

### 148. `44367863`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `42B742` — mère et enfant(s), femme et enfant(s) (groupe familial) (en : mother and child(ren), woman and child(ren) (family group))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `42` — famille, descendance (en : family, descendance)
- `42B` — parents avec leurs enfants (en : parents with their children)
- `42B7` — la vie en famille (en : family life)
- `42B74` — groupe familial, en particulier les parents avec leur(s) enfant(s) (en : family group, especially parents with their child(ren))

### 149. `d92c4f85`

Texte : Tandis que le roi débarque sur le quai, des drapeaux sont hissés sur la citadelle et la foule les agite en son honneur.

Notation : `46A7` — foule, cohue (en : crowd, mob)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `46` — la vie sociale et économique, le transport et les communications (en : social and economic life, transport and communication)
- `46A` — la vie communautaire (en : communal life)

### 150. `994f136b`

Texte : Ézéchiel, devant le peuple qui l'interroge, coupe ses cheveux et sa barbe avec un couteau et les pèse dans une balance, comme l'a ordonné le Seigneur.

Notation : `11I11` — les quatre grands prophètes (hors du contexte biblique) : Isaïe, Jérémie, Ézéchiel, Daniel (en : the four major prophets (not in biblical context): Isaiah, Jeremiah, Ezekiel, Daniel)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11I` — prophètes, sibylles, évangélistes, Docteurs de l'Église; personnages de la Bible (hors du contexte biblique) (en : prophets, sibyls, evangelists, Doctors of the Church; persons ~ the Bible (not in biblical context))
- `11I1` — groupe de prophètes, généralement tenant des livres ou des rouleaux (Isaïe, Jérémie, Ézéchiel, Daniel, Osée, Joël, Amos, Abdias (Obadyahu), Jonas, Michée, Nahum, Habacuc, Sophonie, Aggée, Zacharie, Malachie) (en : groups of prophets, usually holding books or scrolls (Isaiah, Jeremiah, Ezekiel, Daniel, Hosea, Joel, Amos, Obadiah, Jonah, Micah, Nahum, Habakkuk, Zephaniah, Haggai, Zechariah, Malachi))

### 151. `5b673442`

Texte : Un mendiant boiteux, une jambe de bois sous le genou, s'appuie sur un bâton au coin de la rue.

Notation : `47D8(WEDGE)` — instruments et accessoires des métiers et industries : coin (pour fendre le bois) (en : tools, aids, implements ~ crafts and industries: wedge)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47D` — machines, parties de machines; instruments et appareils (en : machines; parts of machines; tools and appliances)
- `47D8` — instruments, accessoires ~ métiers et industries (en : tools, aids, implements ~ crafts and industries)
- `47D8(...)` — instruments, accessoires ~ métiers et industries (avec NOM) (en : tools, aids, implements ~ crafts and industries (with NAME))

### 152. `7edeb051`

Texte : Au centre d'un cimetière de village, entre les tombes et les ifs, s'élève une haute croix de pierre sur un socle à degrés.

Notation : `73D82(CROWN OF THORNS)` — la couronne d'épines ~ instrument de la Passion (en : crown of thorns ~ instruments of the Passion)

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `73` — Nouveau Testament (en : New Testament)
- `73D` — la Passion de Jésus-Christ (en : Passion of Christ)
- `73D8` — les instruments de la Passion et les cinq plaies (en : the instruments of the Passion and the five wounded limbs)
- `73D82` — un seul instrument de la Passion (en : single instruments of the Passion)
- `73D82(...)` — un seul instrument de la Passion (avec NOM) (en : single instruments of the Passion (with NAME))

### 153. `a63e012a`

Texte : Un homme assis au salon tient devant ses yeux une jumelle de théâtre et regarde vers la fenêtre.

Notation : `22A31` — états des corps, d'agrégation (en : states of matter)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `22` — phénomène naturel (en : natural phenomena)
- `22A` — la matière (en : matter)
- `22A3` — phénomènes physiques (en : physical phenomena)

### 154. `2ee9ce06`

Texte : Une femme chaussée de hauts cothurnes se tient sur une scène de théâtre.

Notation : `42B123` — mère avec son (ses) fils et sa (ses) fille(s) (amour maternel) (en : mother with son(s) and daughter(s) (mother-love))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `42` — famille, descendance (en : family, descendance)
- `42B` — parents avec leurs enfants (en : parents with their children)
- `42B1` — amour parental (en : parental love)
- `42B12` — amour maternel (en : mother-love)

### 155. `b9bd8f7d`

Texte : Une planche dermatologique aligne des échantillons de carnation numérotés selon l'échelle de Fitzpatrick ; la main représentée, à la peau mate, porte l'indication « phototype IV ».

Notation : `41A77` — récipients (en : containers)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41A` — logement (en : housing)
- `41A7` — mobilier et équipement ménager (en : furniture and household effects)

### 156. `90113b7a`

Texte : Aux Enfers, Hercule et Thésée se tiennent l'un près de l'autre.

Notation : `94M` — (histoire de) Thésée (en : (story of) Theseus)

Ancêtres (de la racine au parent) :

- `9` — Mythologie et Histoire de l'Antiquité Classique (en : Classical Mythology and Ancient History)
- `94` — les légendes héroïques de la Grèce (I) (en : the Greek heroic legends (I))

### 157. `06c14774`

Texte : Une figure allégorique de la Tragédie, femme majestueuse chaussée de cothurnes, tient un poignard ensanglanté et un sceptre, des couronnes renversées à ses pieds.

Notation : `82B` — noms d'animaux, plantes, objets, etc. fictifs (en : names of fictional animals, plants, objects, etc.)

Ancêtres (de la racine au parent) :

- `8` — Littérature (en : Literature)
- `82` — personnages et objets littéraires (en : literary characters and objects)

### 158. `6094acd8`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `97H` — métamorphoses d'hommes en eau, air ou un autre élément (en : metamorphoses of male persons into water, air, or other elements)

Ancêtres (de la racine au parent) :

- `9` — Mythologie et Histoire de l'Antiquité Classique (en : Classical Mythology and Ancient History)
- `97` — métamorphoses ~ mythologie de l'antiquité classique (en : metamorphoses ~ classical mythology)

### 159. `83ceccd8`

Texte : Une jeune femme lève les yeux vers le ciel, le menton relevé, le regard tourné vers les nuages.

Notation : `47A11` — atelier (en : workshop)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47A` — établissements industriels (en : industrial structures)
- `47A1` — extérieur d'établissements industriels (en : exterior of industrial structures, factories)

### 160. `4ec11d2e`

Texte : Un homme assis à son bureau se tient le front à deux mains, grimaçant sous une violente migraine, une compresse posée sur la tempe.

Notation : `31A2245` — main (en : hand)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A22` — parties du corps humain (sauf le squelette) (en : parts of the human body (skeleton excepted))
- `31A224` — bras (en : arms)

### 161. `0edc13b3`

Texte : Dans une rue, un homme, une femme et leur âne se reposent à la tombée du soir.

Notation : `45D` — insignes; division des forces armées; rangs (en : insignia; division of armed forces; ranks)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `45` — guerre, affaires militaires (en : warfare; military affairs)

### 162. `620acb9e`

Texte : Vue de l'intérieur de l'église, la coupole s'élève au-dessus de la croisée, percée d'une lanterne et peinte de nuées et d'anges.

Notation : `31B71` — génie (en : genius)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31B` — esprit (en : mind, spirit)
- `31B7` — homme sage, savant (en : wise man)

### 163. `83846c2e`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Notation : `44B45` — alliance, ligue, union, pacte (en : alliance, league, union, foedus)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `44` — l'état, la nation; la loi; la vie politique (en : state; law; political life)
- `44B` — le gouvernement, l'État; 'Politica', 'Auttorità o Potestà' (Ripa) (en : government, the State; 'Politica', 'Auttorità o Potestà' (Ripa))
- `44B4` — diplomatie, diplomate (en : diplomacy, diplomat)

### 164. `36c449ba`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Notation : `43C73` — enfant et la nature (jeux et divertissements) (en : child and nature (games and plays))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `43` — récréation, réjouissance (en : recreation, amusement)
- `43C` — sports, jeux et performances physiques (en : sports, games and physical performances)
- `43C7` — jeux, amusements d'enfants (en : children's games and plays)

### 165. `b767e83a`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `42A212` — nouveau-né (en : the new-born child)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `42` — famille, descendance (en : family, descendance)
- `42A` — procréation, naissance et petite enfance (en : procreation, birth and (early) youth)
- `42A2` — accouchement, naissance (en : confinement, birth)
- `42A21` — être en couches (en : lying-in room)

### 166. `f75d6e52`

Texte : Sur le rivage de l'île de Calypso, Ulysse abat des arbres et assemble avec ardeur le radeau qui doit le ramener à Ithaque.

Notation : `41C19` — faim ou soif insatiable (en : insatiable hunger or thirst)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41C` — nutrition, alimentation, aliments (en : nutrition, nourishment)
- `41C1` — manger et boire (en : eating and drinking)

### 167. `eab5133f`

Texte : Dans l'atelier d'imprimerie, un pressier abaisse le barreau de la presse pour tirer une feuille fraîchement encrée.

Notation : `48C511` — peintre au travail, dans son atelier (en : painter at work, in his studio)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `48` — art (en : art)
- `48C` — les arts; les artistes (en : the arts; artists)
- `48C5` — peinture, dessin et arts graphiques (en : painting, drawing and the graphic arts)
- `48C51` — peinture (y compris l'illustration de livre et la peinture de miniature) (en : painting (including book-illumination, miniature-painting))

### 168. `6fcb319e`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `41A712` — rayons, casier, buffet, crédence (en : shelves, rack, sideboard)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41A` — logement (en : housing)
- `41A7` — mobilier et équipement ménager (en : furniture and household effects)
- `41A71` — meubles pour déposer des choses (en : furniture to put things on)

### 169. `b5549822`

Texte : Dans l'atelier d'imprimerie, un pressier abaisse le barreau de la presse pour tirer une feuille fraîchement encrée.

Notation : `48B1` — l'artiste au travail, dans son atelier (en : artist at work, in his workshop)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `48` — art (en : art)
- `48B` — l'artiste (en général) (en : artist (in general))

### 170. `c37618da`

Texte : Pour fêter le couronnement du jeune roi, la ville est en liesse : feux de joie sur la place, fontaines de vin et danses populaires sous les bannières royales.

Notation : `43C713` — danses (jeux d'enfants) (en : dancing games (children's games))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `43` — récréation, réjouissance (en : recreation, amusement)
- `43C` — sports, jeux et performances physiques (en : sports, games and physical performances)
- `43C7` — jeux, amusements d'enfants (en : children's games and plays)
- `43C71` — jeux sans objets (en : games without play material)

### 171. `54a09b8f`

Texte : Un homme assis à son bureau se tient la joue à deux mains, grimaçant sous une rage de dents, un mouchoir noué autour de la mâchoire.

Notation : `11P342` — organisations, assemblées, etc. des Eglises protestantes (en : organizations, assemblies, etc. in Protestant churches)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11P` — l'Église (en tant qu'institution) (en : the Church (as institution))
- `11P3` — structure, dignitaires, religieux et autres préposés du culte des Églises et institutions apparentées (en : organization, functionaries and dignitaries in churches and in related institutions)
- `11P34` — structure ~ Églises protestantes (en : organizational aspects ~ Protestant churches)

### 172. `fec3ace3`

Texte : Un jeune homme s'entretient avec un inconnu vêtu de gris ; une bourse d'or passe de main en main.

Notation : `34F` — l'homme et l'animal (sauvage) (en : man and (wild) animal)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `34` — l'homme et l'animal (en : man and animal)

### 173. `2b46aa7c`

Texte : Une affiche de planning familial montre une jeune femme tenant une plaquette de pilules contraceptives, à côté d'un préservatif et d'un calendrier du cycle.

Notation : `48C511` — peintre au travail, dans son atelier (en : painter at work, in his studio)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `48` — art (en : art)
- `48C` — les arts; les artistes (en : the arts; artists)
- `48C5` — peinture, dessin et arts graphiques (en : painting, drawing and the graphic arts)
- `48C51` — peinture (y compris l'illustration de livre et la peinture de miniature) (en : painting (including book-illumination, miniature-painting))

### 174. `b502c7af`

Texte : Un portefaix est assis près d'un lourd tonneau, la main sur le ventre.

Notation : `31A252` — positions et gestes corrélés des bras et des mains (en : postures and gestures of arms and hands in relation to each other)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A25` — positions et gestes des bras et des mains (en : postures and gestures of arms and hands)

### 175. `519a3069`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `42E531` — héritage (en : inheritance)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `42` — famille, descendance (en : family, descendance)
- `42E` — rites d'enterrement (en : burial rites)
- `42E5` — rajustements sociaux après un décès (en : social readjustments to death)
- `42E53` — redistribution des propriétés (en : redistribution of properties)

### 176. `ca72d8fe`

Texte : Un rouleau chinois montre un orage sur la montagne ; une partie du rouleau, peut-être chargée de figures, est manquante.

Notation : `97H` — métamorphoses d'hommes en eau, air ou un autre élément (en : metamorphoses of male persons into water, air, or other elements)

Ancêtres (de la racine au parent) :

- `9` — Mythologie et Histoire de l'Antiquité Classique (en : Classical Mythology and Ancient History)
- `97` — métamorphoses ~ mythologie de l'antiquité classique (en : metamorphoses ~ classical mythology)

### 177. `e2b3e059`

Texte : Sainte Élisabeth de Portugal, couronnée et voilée, agenouillée dans son oratoire, voit le Christ lui apparaître au milieu d'une gloire d'anges.

Notation : `11D52` — le Christ et le coeur humain (en : Christ and the human heart)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11D` — le Christ (en : Christ)
- `11D5` — concepts mystiques ~ Christ (en : mystic ideas ~ Christ)

### 178. `2bf2411e`

Texte : Un rouleau chinois représente, en simple étude d'après nature, un orage sur la montagne et un arc-en-ciel au-dessus des rivières, sans aucune figure religieuse.

Notation : `26B2` — arc-en-ciel (en : rainbow)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `26` — phénomènes météorologiques (en : meteorological phenomena)
- `26B` — pluie (en : rain)

### 179. `d2a8bf31`

Texte : Sainte Gudule adulte se rend de nuit à l'église, sa lanterne à la main, tandis qu'un diable en souffle la flamme et qu'un ange la rallume.

Notation : `46C2852` — à la barre, au gouvernail (manoeuvrer) (en : at the helm (manoeuvering))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `46` — la vie sociale et économique, le transport et les communications (en : social and economic life, transport and communication)
- `46C` — trafic et transport (en : traffic and transport)
- `46C2` — trafic maritime (en : traffic on the water)
- `46C28` — navigation, trafic et manoeuvre maritime (en : navigation and manoeuvering ~ ship)
- `46C285` — manoeuvrer un navire (en : manoeuvering a ship)

### 180. `8e67cf80`

Texte : Une coupe anatomique de la tête d'un homme barbu montre la cavité nasale, ses cornets et sa cloison.

Notation : `11P342` — organisations, assemblées, etc. des Eglises protestantes (en : organizations, assemblies, etc. in Protestant churches)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11P` — l'Église (en tant qu'institution) (en : the Church (as institution))
- `11P3` — structure, dignitaires, religieux et autres préposés du culte des Églises et institutions apparentées (en : organization, functionaries and dignitaries in churches and in related institutions)
- `11P34` — structure ~ Églises protestantes (en : organizational aspects ~ Protestant churches)

### 181. `f9989fb2`

Texte : Depuis une chaloupe, des baleiniers lancent leurs harpons sur une baleine qui souffle près de la banquise, tandis qu'un phoque plonge.

Notation : `41D212` — manteau, cape (en : coat, cape)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41D` — mode, habillement (en : fashion, clothing)
- `41D2` — vêtements, costume (en : clothes, costume)
- `41D21` — vêtements couvrant tout le corps (en : clothes covering the entire body)

### 182. `f1be8beb`

Texte : Au centre d'un cimetière de village, entre les tombes et les ifs, s'élève une haute croix de pierre sur un socle à degrés.

Notation : `42E43` — cimetière (en : churchyard, cemetery)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `42` — famille, descendance (en : family, descendance)
- `42E` — rites d'enterrement (en : burial rites)
- `42E4` — culte des morts (en : cult of the dead)

### 183. `44dfca39`

Texte : Un lutteur se penche sur son adversaire ; ses mains sont cachées par le corps de l'autre.

Notation : `33B51` — adversaire (en : adversary)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `33` — relations entre personnes individuelles (en : relations between individual persons)
- `33B` — relations agressives, hostilité, animosité (en : aggressive relationships, enmity, animosity)
- `33B5` — ennemi (en : enemy)

### 184. `04130885`

Texte : Dans le port, un seul navire est à sec sur la cale, et l'on voit nettement son gouvernail à l'arrière de la coque.

Notation : `46C21` — navires (en général) (en : ships (in general))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `46` — la vie sociale et économique, le transport et les communications (en : social and economic life, transport and communication)
- `46C` — trafic et transport (en : traffic and transport)
- `46C2` — trafic maritime (en : traffic on the water)

### 185. `86622410`

Texte : Un homme assis au salon tient devant ses yeux une jumelle de théâtre et regarde vers la fenêtre.

Notation : `41A221` — séjour, living, salon (en : living-room, parlour, sitting-room)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41A` — logement (en : housing)
- `41A2` — intérieur de maison (en : interior of the house)
- `41A22` — chambres communes (en : communal rooms)

### 186. `ec3d0431`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `71O22` — Osée, Gomer et les trois enfants (Osée 1:3-11) (en : Hosea, Gomer and the three children (Hosea 1:3-11))

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `71` — Ancien Testament (en : Old Testament)
- `71O` — les prophètes (avant et après la captivité à Babylone) (en : prophets (before and during the Babylonian Captivity))
- `71O2` — le livre d'Osée (en : the book of Hosea)

### 187. `9e8e2b23`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `43C73` — enfant et la nature (jeux et divertissements) (en : child and nature (games and plays))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `43` — récréation, réjouissance (en : recreation, amusement)
- `43C` — sports, jeux et performances physiques (en : sports, games and physical performances)
- `43C7` — jeux, amusements d'enfants (en : children's games and plays)

### 188. `abcfc4b5`

Texte : Le Christ ressuscité, tenant l'étendard, est assis au bord d'un tombeau dont le couvercle est hors du cadre.

Notation : `11D52` — le Christ et le coeur humain (en : Christ and the human heart)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11D` — le Christ (en : Christ)
- `11D5` — concepts mystiques ~ Christ (en : mystic ideas ~ Christ)

### 189. `6291be1f`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `24C216` — Mercure et ses 'enfants' ('Planetenkinder') (en : Mercury and his children ('Planetenkinder'))

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `24` — le ciel, le firmament (les corps célestes) (en : the heavens (celestial bodies))
- `24C` — les planètes (sauf la terre) (en : planets (except the earth))
- `24C2` — l'humanité sous l'influence des planètes, y compris le soleil et la lune; 'Planetenkinder' (en : mankind influenced by the planets, including sun and moon; 'Planetenkinder')
- `24C21` — (personnifications des) planètes et leurs 'enfants', les soi-disant 'Planetenkinder' (en : (personifications of the) planets with their 'children', so-called 'Planetenkinder')

### 190. `dbd6720b`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `43C7361` — l'enfant et la pluie (en : child and rain)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `43` — récréation, réjouissance (en : recreation, amusement)
- `43C` — sports, jeux et performances physiques (en : sports, games and physical performances)
- `43C7` — jeux, amusements d'enfants (en : children's games and plays)
- `43C73` — enfant et la nature (jeux et divertissements) (en : child and nature (games and plays))
- `43C736` — enfant ~ phénomènes naturels (en : child ~ natural phenomenon)

### 191. `10767d13`

Texte : Tandis que le roi débarque sur le quai, des drapeaux sont hissés sur la citadelle et la foule les agite en son honneur.

Notation : `31A255` — positions et gestes des mains et des doigts (en : postures and gestures of hand and fingers)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A25` — positions et gestes des bras et des mains (en : postures and gestures of arms and hands)

### 192. `9dec8f65`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `46B91` — fraude, escroquerie (en : fraudulence, swindling)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `46` — la vie sociale et économique, le transport et les communications (en : social and economic life, transport and communication)
- `46B` — commerce, affaires et finance (en : trade, commerce and finance)
- `46B9` — résultats négatifs et aspects indésirables du commerce (en : negative results and undesired aspects of trading)

### 193. `0cec5fce`

Texte : À la porte de Bethléem, devant les anciens, Booz reçoit la sandale que lui tend le plus proche parent, scellant le rachat de la terre d'Élimélek.

Notation : `47H6` — tissu, étoffe (en : textile fabric, cloth)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47H` — industrie du textile et de l'habillement (en : textile industry and clothing industry)

### 194. `9460aee8`

Texte : L'arche de Noé flotte sur les eaux ; le bas du tableau, où apparaissait peut-être la terre submergée, est perdu.

Notation : `49L6441` — tableau (noir) (en : blackboard)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `49` — éducation, science et le savoir (en : education, science and learning)
- `49L` — écriture et lettres (en : writing and letters)
- `49L6` — accessoires d'écriture (en : writing accessories)
- `49L64` — supports d'écriture, surfaces destinées aux écritures (en : materials to write on, writing surfaces)
- `49L644` — tableaux, planches, tablettes ~ support d'écriture (en : writing boards)

### 195. `d6fb1dd9`

Texte : Au-dessus d'un fourneau de charbon allumé s'échappent des fumées âcres et des vapeurs qui se tordent dans l'air ; un homme s'écarte en se couvrant la bouche.

Notation : `97H` — métamorphoses d'hommes en eau, air ou un autre élément (en : metamorphoses of male persons into water, air, or other elements)

Ancêtres (de la racine au parent) :

- `9` — Mythologie et Histoire de l'Antiquité Classique (en : Classical Mythology and Ancient History)
- `97` — métamorphoses ~ mythologie de l'antiquité classique (en : metamorphoses ~ classical mythology)

### 196. `5b6c8bce`

Texte : Des bergers abrités au fond d'une caverne se chauffent autour d'un feu, leurs ombres dansant sur la paroi.

Notation : `13A33` — phénomènes et événements mystérieux ~ lumière (en : mysterious phenomena and occurrences ~ light)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `13` — magie, croyances supra-naturelles, occultisme (en : magic, supernaturalism, occultism)
- `13A` — phénomènes généraux ~ magie et croyances supra-naturelles (esprits, revenants, etc.) (en : general phenomena ~ magic and supernaturalism (spirits, ghosts, etc.))
- `13A3` — phénomènes et événements mystérieux (en : mysterious phenomena and occurrences)

### 197. `055c5c07`

Texte : Dans un salon lambrissé, près d'une cheminée, trois jeunes gens assis autour d'une table jouent ensemble du luth, de la flûte et de la viole.

Notation : `25F97` — monstres avec parties du corps, membres, organes, etc. de conformation anormale (en : monsters with parts, limbs, organs, etc. of abnormal shape)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `25` — la terre, le monde en tant que corps céleste (en : earth, world as celestial body)
- `25F` — animaux (en : animals)
- `25F9` — animaux contrefaits; monstres (en : mis-shapen animals; monsters)

### 198. `a2c40e61`

Texte : Des cavaliers interceptent un convoi de chariots de vivres en route vers l'armée ennemie, incendient les voitures et coupent le pont par lequel arrivaient les renforts.

Notation : `43A3743` — ours (spectacle de cirque) (en : bears (circus performance))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `43` — récréation, réjouissance (en : recreation, amusement)
- `43A` — festivités, fêtes (en : festivities)
- `43A3` — foire d'amusement, fête foraine et cirque (en : pleasure fair and circus)
- `43A37` — le spectacle; artistes de cirque et de fête foraine (en : the show; fair and circus performers)
- `43A374` — représentation de cirque avec animaux dressés (singes, éléphants, ours, lions et tigres, chevaux, chiens, dauphins, phoques, puces) (en : circus performance with trained animals (monkeys, elephants, bears, lions and tigers, horses, dogs, dolphins, seals, fleas))

### 199. `8b41ee3c`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `47C59` — rendre rugueux (processus industriel) (en : roughening (industrial process))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47C` — procédés de fabrication, traitement des matières (en : industrial processes, handling of materials)
- `47C5` — lisser, polir, etc. (processus industriel) (en : smoothing, polishing, etc. (industrial processes))

### 200. `f56486fc`

Texte : Un barbier, rasoir à la main, rase la barbe d'un jeune homme assis, dont les joues sont couvertes de mousse.

Notation : `91B3` — les Hécatonchires (Centimani), dotés de cent mains (en : the Centimani (Hecatoncheires), the Hundred-handed Ones)

Ancêtres (de la racine au parent) :

- `9` — Mythologie et Histoire de l'Antiquité Classique (en : Classical Mythology and Ancient History)
- `91` — mythes de la création : cosmogonie, théogonie et origine de l'homme (en : myths about creation: cosmogony, theogony, and the origin of man)
- `91B` — progéniture d'Uranus et de Gaia (les Titans, Cyclopes, Hécatonchires) (en : offspring of Uranus and Gaea (Titans, Cyclopes, Centimani))

### 201. `759d5055`

Texte : Une femme chaussée de hauts cothurnes se tient sur une scène de théâtre.

Notation : `73G1` — Apocalypse 1-3 (en : Revelation 1-3)

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `73` — Nouveau Testament (en : New Testament)
- `73G` — Apocalypse de Jean, Révélation de Jean (en : the Revelation of John, the Apocalypse)

### 202. `6b6df359`

Texte : Une figure allégorique de la Frénésie, femme échevelée aux yeux exorbités, déchire ses vêtements et court en brandissant une torche.

Notation : `47F13` — modèle, maquette (~ production) (en : model (~ production))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47F` — avant et après la production (en : before and after production)
- `47F1` — projeter, concevoir, élaborer un plan ~ production (en : planning, designing ~ production)

### 203. `39cf1032`

Texte : Des moines portent en procession vers une nouvelle église le reliquaire contenant le chef de saint Jean Baptiste, retrouvé sous des ruines.

Notation : `11P16` — la (vraie) Église vs. d'autres églises et concepts (en : the (True) Church vs. other churches and ideas)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11P` — l'Église (en tant qu'institution) (en : the Church (as institution))
- `11P1` — représentations allégoriques et symboliques ~ l'Église et la Religion (en : allegorical and symbolical representations ~ the Church and Religion)

### 204. `8ec8e94e`

Texte : Un homme assis à son bureau se tient le front à deux mains, grimaçant sous une violente migraine, une compresse posée sur la tempe.

Notation : `34F` — l'homme et l'animal (sauvage) (en : man and (wild) animal)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `34` — l'homme et l'animal (en : man and animal)

### 205. `27acafd8`

Texte : Pilate, assis à sa table, trace de sa main sur une tablette l'inscription « Jésus de Nazareth, roi des Juifs » destinée à la croix.

Notation : `47G58` — autre matériaux (en : other material)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47G` — la construction (en : building activities)
- `47G5` — matériaux de construction (en : building materials)

### 206. `2bfdecbb`

Texte : Sur le rivage de l'île de Calypso, Ulysse abat des arbres et assemble avec ardeur le radeau qui doit le ramener à Ithaque.

Notation : `22E1` — chaleur (en : heat)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `22` — phénomène naturel (en : natural phenomena)
- `22E` — température (en : temperature)

### 207. `a86f32f2`

Texte : Un homme assis au salon tient devant ses yeux un stéréoscope et y regarde une carte photographique à double vue.

Notation : `25F22` — singes, singes anthropoïdes (en : monkeys, apes)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `25` — la terre, le monde en tant que corps céleste (en : earth, world as celestial body)
- `25F` — animaux (en : animals)
- `25F2` — mammifères (en : mammals)

### 208. `004c65cb`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Notation : `31A515` — peinture du corps ou du visage (en : painting of body or face)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A5` — les soins corporels, l'hygiène (en : care of the body, hygiene)
- `31A51` — faire sa toilette (en : making toilet)

### 209. `1760e95f`

Texte : Un barbier se tient derrière un jeune homme assis, le linge noué à son cou ; il n'a encore rien commencé.

Notation : `11K3` — diables sous une autre forme que celle d'un homme ou d'un animal (en : devils in other than human or animal form)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11K` — diable(s) et démons (en : devil(s) and demons)

### 210. `c26f6cca`

Texte : Saint Pantaléon, médecin, ses instruments chirurgicaux posés près de lui, s'agenouille seul en prière devant un crucifix.

Notation : `11H(PANTALEON)` — Pantaléon, médecin et martyr de Nicomédie; attributs possibles : instruments chirurgicaux, (lié à) un olivier, les mains clouées au-dessus de sa tête, clous, fouet, épée (brisée ou fondue) (en : the physician and martyr Pantaleon of Nicomedia; possible attributes: surgical instruments, (tied to) olive-tree, hands nailed upon the head, nail, scourge, (broken or melted) sword)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11H` — saints (en : saints)
- `11H(...)` — saints (avec NOM) (en : male saints (with NAME))

### 211. `f98c9c12`

Texte : Une planche d'anatomie dont il ne reste que la légende numérotée ; le dessin du squelette a disparu.

Notation : `48C5101` — les origines de la peinture et du dessin (en : the origin of painting and drawing)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `48` — art (en : art)
- `48C` — les arts; les artistes (en : the arts; artists)
- `48C5` — peinture, dessin et arts graphiques (en : painting, drawing and the graphic arts)
- `48C51` — peinture (y compris l'illustration de livre et la peinture de miniature) (en : painting (including book-illumination, miniature-painting))
- `48C510` — 'Pictura', représentations symboliques, allégories et emblèmes ~ peinture; 'Pittura' (Ripa) (en : 'Pictura', symbolic representations, allegories and emblems ~ painting; 'Pittura' (Ripa))

### 212. `a2b3f223`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `45C` — équipement et approvisionnement (de l'armée) (en : (military) equipment and supply)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `45` — guerre, affaires militaires (en : warfare; military affairs)

### 213. `1567235a`

Texte : Dans un paysage boisé, près d'une source, trois jeunes gens assis dans l'herbe jouent ensemble du luth, de la flûte et de la viole.

Notation : `48C7313` — viole, rebec (sorte de violon) (en : viol, rebec (violin-like instruments))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `48` — art (en : art)
- `48C` — les arts; les artistes (en : the arts; artists)
- `48C7` — musique (en : music)
- `48C73` — instruments de musique, groupe d'instruments de musique (en : musical instruments; group of musical instruments)
- `48C731` — instruments à corde (et archet) (en : string instruments (bowed))

### 214. `cbe9b70c`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `71W741` — Job et ses trois belles filles (en : Job and his three fair daughters)

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `71` — Ancien Testament (en : Old Testament)
- `71W` — le livre de Job (en : the book of Job)
- `71W7` — la prospérité de Job est rétablie; les dernières années de la vie de Job (Job 42:10-17) (en : Job's prosperity restored; the last part of his life (Job 42:10-17))
- `71W74` — Job a de nouveau dix enfants (en : Job begets ten more children)

### 215. `c955cbc9`

Texte : Une planche dermatologique aligne des échantillons de carnation numérotés selon l'échelle de Fitzpatrick ; la main représentée, à la peau mate, porte l'indication « phototype IV ».

Notation : `45E` — communication et transport (militaire) (en : communication and transport)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `45` — guerre, affaires militaires (en : warfare; military affairs)

### 216. `0cc9a905`

Texte : Marie Madeleine, son vase d'onguent à la main, intercède auprès du Christ pour un groupe de pèlerins agenouillés qui l'invoquent.

Notation : `31A25` — positions et gestes des bras et des mains (en : postures and gestures of arms and hands)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))

### 217. `c333834e`

Texte : Sainte Barbe se tient debout près de sa tour, un livre à la main.

Notation : `11H(FOURTEEN HOLY HELPERS)` — groupe des quatorze saints auxiliaires ('Vierzehnheiligen') : Acace, Barbe, Blaise, Catherine, Christophe, Cyriaque, Denis, Erasme, Eustache, Georges, Gilles, Marguerite, Pantaleon, Vital (en : group of fourteen auxiliary saints together ('Vierzehnheiligen'): Achatius, Barbara, Blaise, Catherine, Christopher, Cyriacus, Denis, Erasmus, Eustace, George, Giles, Margaret, Pantaleon, Vitus)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11H` — saints (en : saints)
- `11H(...)` — saints (avec NOM) (en : male saints (with NAME))

### 218. `01ee9e77`

Texte : Un homme assis à son bureau se tient le front à deux mains ; on ne sait s'il souffre ou s'il réfléchit.

Notation : `25F29` — autres mammifères (en : other mammals)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `25` — la terre, le monde en tant que corps céleste (en : earth, world as celestial body)
- `25F` — animaux (en : animals)
- `25F2` — mammifères (en : mammals)

### 219. `6c19e93c`

Texte : Saint Thomas d'Aquin, en habit dominicain, l'étoile sur la poitrine, gît sur son lit de mort à l'abbaye de Fossanova, entouré de moines en larmes.

Notation : `11P3152` — moines et religieuses (moniales) (en : monks and nuns)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11P` — l'Église (en tant qu'institution) (en : the Church (as institution))
- `11P3` — structure, dignitaires, religieux et autres préposés du culte des Églises et institutions apparentées (en : organization, functionaries and dignitaries in churches and in related institutions)
- `11P31` — structure, dignitaires, religieux et autres préposés du culte de l'Église catholique (apostolique et romaine); le clergé en général (en : organization, functionaries and dignitaries in Roman Catholic church; clergy in general)
- `11P315` — ordres monastiques, la vie monacale ~ Église catholique (en : monastic orders, monastic life ~ Roman Catholic church)

### 220. `0f4f993f`

Texte : Une planche dermatologique aligne des échantillons de carnation numérotés selon l'échelle de Fitzpatrick ; la main représentée, à la peau mate, porte l'indication « phototype IV ».

Notation : `47G58` — autre matériaux (en : other material)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47G` — la construction (en : building activities)
- `47G5` — matériaux de construction (en : building materials)

### 221. `a242bcf5`

Texte : Au pied d'un sous-bois, une perdrix grise au bec court et au plumage tacheté se tient immobile parmi les feuilles mortes.

Notation : `41B2133` — devant de foyer (en : hearth-plate)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41B` — chauffage, éclairage, ventilation (en : heating, lighting, ventilating)
- `41B2` — foyer et poêle (en : hearth and stove)
- `41B21` — cheminée, âtre, foyer (en : open hearth, fire-place)
- `41B213` — accessoires ~ cheminée (en : accessories ~ fire-place)

### 222. `106614a8`

Texte : Des moines de Glastonbury exhument le corps de Joseph d'Arimathie, reconnaissable au Saint-Graal déposé près de lui, et le portent en procession vers l'abbaye.

Notation : `73B721` — Joseph et l'enfant Jésus (ainsi que Marie) dans l'atelier de menuiserie (en : Joseph with the Christ-child (and Mary) in his carpenter's workshop)

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `73` — Nouveau Testament (en : New Testament)
- `73B` — naissance et jeunesse de Jésus-Christ (en : birth and youth of Christ)
- `73B7` — la vie de chaque jour à Nazareth (en : daily life in Nazareth)
- `73B72` — Joseph et l'enfant Jésus ~ la vie de chaque jour à Nazareth (en : Joseph and the Christ-child ~ daily life in Nazareth)

### 223. `2392ee47`

Texte : Une figure allégorique de la Tragédie, femme majestueuse chaussée de cothurnes, tient un poignard ensanglanté et un sceptre, des couronnes renversées à ses pieds.

Notation : `42B742` — mère et enfant(s), femme et enfant(s) (groupe familial) (en : mother and child(ren), woman and child(ren) (family group))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `42` — famille, descendance (en : family, descendance)
- `42B` — parents avec leurs enfants (en : parents with their children)
- `42B7` — la vie en famille (en : family life)
- `42B74` — groupe familial, en particulier les parents avec leur(s) enfant(s) (en : family group, especially parents with their child(ren))

### 224. `4292f615`

Texte : Sur le canal glisse une péniche chargée de charbon ; on ne voit ni ce qui la tire ni ce qui la fait avancer.

Notation : `23K32` — août et ses 'travaux' (en : August and its 'labours')

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `23` — le temps (en : time)
- `23K` — les douze mois exprimés par des activités humaines, généralement situées dans un paysage; les soi-disant 'Travaux des Mois' (en : the twelve months represented by scenes showing human activities, usually in a landscape; so-called 'labours of the months')
- `23K3` — les mois du troisième quart de l'année ~ activités humaines (juillet, août et septembre et leurs 'travaux') (en : the months of the third quarter of the year ~ human activities (the 'labours' of July, August and September))

### 225. `fee54df9`

Texte : Dans sa chambre, un seul malade couvert de chancres et de pustules de la vérole reçoit discrètement du mercure de son médecin.

Notation : `22A` — la matière (en : matter)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `22` — phénomène naturel (en : natural phenomena)

### 226. `5c147a48`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `23K21` — avril et ses 'travaux' (en : April and its 'labours')

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `23` — le temps (en : time)
- `23K` — les douze mois exprimés par des activités humaines, généralement situées dans un paysage; les soi-disant 'Travaux des Mois' (en : the twelve months represented by scenes showing human activities, usually in a landscape; so-called 'labours of the months')
- `23K2` — les mois du deuxième quart de l'année ~ activités humaines (avril, mai et juin et leurs 'travaux') (en : the months of the second quarter of the year ~ human activities (the 'labours' of April, May and June))

### 227. `d91a9953`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `23U25` — montre (en : watch)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `23` — le temps (en : time)
- `23U` — chronologie (en : chronology)
- `23U2` — (instruments pour) la mensuration du temps (en : (instruments for) measurement of time)

### 228. `4cb2459a`

Texte : Une femme chaussée de hauts cothurnes se tient sur une scène de théâtre.

Notation : `73G3` — Apocalypse 6-11 (en : Revelation 6-11)

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `73` — Nouveau Testament (en : New Testament)
- `73G` — Apocalypse de Jean, Révélation de Jean (en : the Revelation of John, the Apocalypse)

### 229. `599d9adf`

Texte : Une haute croix de pierre sur un socle à degrés est dessinée isolément sur la feuille, sans aucune indication du lieu où elle se dresse.

Notation : `45K21` — siège (en : siege)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `45` — guerre, affaires militaires (en : warfare; military affairs)
- `45K` — siège, guerre de siège (en : siege, position war)
- `45K2` — attaque ~ siège (en : attack ~ siege)

### 230. `8182f8f5`

Texte : Joseph d'Arimathie, tenant les clous et la couronne d'épines, descend le corps du Christ de la croix avec Nicodème.

Notation : `73B721` — Joseph et l'enfant Jésus (ainsi que Marie) dans l'atelier de menuiserie (en : Joseph with the Christ-child (and Mary) in his carpenter's workshop)

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `73` — Nouveau Testament (en : New Testament)
- `73B` — naissance et jeunesse de Jésus-Christ (en : birth and youth of Christ)
- `73B7` — la vie de chaque jour à Nazareth (en : daily life in Nazareth)
- `73B72` — Joseph et l'enfant Jésus ~ la vie de chaque jour à Nazareth (en : Joseph and the Christ-child ~ daily life in Nazareth)

### 231. `e4402e95`

Texte : Un soldat atteint d'une flèche à l'épaule est soutenu par ses compagnons ; il grimace mais reste conscient, et un chirurgien s'apprête à extraire le trait.

Notation : `31A2224` — épaule (en : shoulder)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A22` — parties du corps humain (sauf le squelette) (en : parts of the human body (skeleton excepted))
- `31A222` — poitrine, buste (en : chest, bust)

### 232. `9119b09b`

Texte : Une planche dermatologique aligne des échantillons de carnation numérotés selon l'échelle de Fitzpatrick ; la main représentée, à la peau mate, porte l'indication « phototype IV ».

Notation : `31G` — l'âme (en : the soul)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)

### 233. `b886ab71`

Texte : Un jeune homme couronné de laurier tient une plume.

Notation : `34F` — l'homme et l'animal (sauvage) (en : man and (wild) animal)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `34` — l'homme et l'animal (en : man and animal)

### 234. `52750cb5`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Notation : `43C9421` — groupe d'hommes (danse folklorique) (en : group of men (folk dancing))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `43` — récréation, réjouissance (en : recreation, amusement)
- `43C` — sports, jeux et performances physiques (en : sports, games and physical performances)
- `43C9` — danser, danse (en : dancing)
- `43C94` — danses en groupe (en : group dancing)
- `43C942` — danses folkloriques (mixtes) (en : folk dancing (men and women together))

### 235. `9dc1f733`

Texte : Une planche d'un manuel d'éducation du XIXe siècle montre deux enfants derrière une haie ; la légende est arrachée.

Notation : `47G58` — autre matériaux (en : other material)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47G` — la construction (en : building activities)
- `47G5` — matériaux de construction (en : building materials)
