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

## Éléments (100)

### 1. `5f201a4c`

Texte : Une main gravée en noir et blanc, dont rien ne permet de juger la couleur de peau.

Notation : `31A25` — positions et gestes des bras et des mains (en : postures and gestures of arms and hands)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))

### 2. `1a801539`

Texte : L'apôtre Philippe, cloué la tête en bas sur une croix, est dressé par ses bourreaux devant le temple de Hiérapolis.

Notation : `73D82(CROSS)` — la croix ~ instrument de la Passion (en : cross ~ instruments of the Passion)

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `73` — Nouveau Testament (en : New Testament)
- `73D` — la Passion de Jésus-Christ (en : Passion of Christ)
- `73D8` — les instruments de la Passion et les cinq plaies (en : the instruments of the Passion and the five wounded limbs)
- `73D82` — un seul instrument de la Passion (en : single instruments of the Passion)
- `73D82(...)` — un seul instrument de la Passion (avec NOM) (en : single instruments of the Passion (with NAME))

### 3. `7ba76600`

Texte : Un vieil homme pose la main sur l'épaule de son jeune compagnon, qui se tourne vers lui.

Notation : `46C223` — port (en : harbour)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `46` — la vie sociale et économique, le transport et les communications (en : social and economic life, transport and communication)
- `46C` — trafic et transport (en : traffic and transport)
- `46C2` — trafic maritime (en : traffic on the water)
- `46C22` — entrer au port (en : harbouring)

### 4. `654aac20`

Texte : Un crieur des morts en habit noir, clochette à la main, va de porte en porte annoncer à voix haute le décès d'un habitant du village.

Notation : `11P3154` — habit, costume (en : habit, frock)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11P` — l'Église (en tant qu'institution) (en : the Church (as institution))
- `11P3` — structure, dignitaires, religieux et autres préposés du culte des Églises et institutions apparentées (en : organization, functionaries and dignitaries in churches and in related institutions)
- `11P31` — structure, dignitaires, religieux et autres préposés du culte de l'Église catholique (apostolique et romaine); le clergé en général (en : organization, functionaries and dignitaries in Roman Catholic church; clergy in general)
- `11P315` — ordres monastiques, la vie monacale ~ Église catholique (en : monastic orders, monastic life ~ Roman Catholic church)

### 5. `5cd39229`

Texte : Un brasero est posé dans la pièce ; on ne voit pas s'il est allumé.

Notation : `31A2757` — la roue (tourner latéralement sur soi-même) (en : the cartwheel (lateral somersault))

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A27` — mouvements du corps humain (en : movements of the human body)
- `31A275` — quelques autres mouvements (en : some other movements)

### 6. `0537c9d2`

Texte : Une figure allégorique de la Raison, femme calme et posée, tient une règle et un compas et regarde droit devant elle.

Notation : `43B5` — plage (comme lieu de récréation) (en : beach (as place of recreation))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `43` — récréation, réjouissance (en : recreation, amusement)
- `43B` — récréation (en : recreation)

### 7. `9b7a677f`

Texte : Un homme nu est étendu de tout son long sur le flanc gauche, la tête appuyée sur son bras replié.

Notation : `33A53` — bras dessus, bras dessous (amis) (en : arm in arm (friends))

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `33` — relations entre personnes individuelles (en : relations between individual persons)
- `33A` — relations non-agressives (en : non-aggressive relationships)
- `33A5` — amis (en : friends)

### 8. `9a37773b`

Texte : Un soldat, monté sur une échelle, cloue au sommet de la croix la tablette portant l'inscription « Jésus de Nazareth, roi des Juifs ».

Notation : `44G321(CROSS)` — instruments de torture, exécution ou punition : croix (en : instruments of torture, execution or punishment: cross)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `44` — l'état, la nation; la loi; la vie politique (en : state; law; political life)
- `44G` — loi et jurisprudence (en : law and jurisprudence)
- `44G3` — lois pénales; punition (en : criminal law; punishment)
- `44G32` — bourreau (en : executioner, hangman)
- `44G321` — instruments de torture, exécution ou punition (en : instruments of torture, execution or punishment)
- `44G321(...)` — instruments de torture, exécution ou punition (avec NOM) (en : instruments of torture, execution or punishment (with NAME))

### 9. `1e40a3f1`

Texte : Dans l'atelier d'imprimerie, un pressier abaisse le barreau de la presse pour tirer une feuille fraîchement encrée.

Notation : `46D` — la presse, le journalisme (en : press, journalism)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `46` — la vie sociale et économique, le transport et les communications (en : social and economic life, transport and communication)

### 10. `c317d60b`

Texte : Un mendiant boiteux, une jambe de bois sous le genou, s'appuie sur un bâton au coin de la rue.

Notation : `31A28` — l'homme et son ombre (en : man and his shadow)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))

### 11. `43288b43`

Texte : À l'arrière du vaisseau, sous la poupe, un tableau sculpté et doré représente les armes du roi entre deux sirènes.

Notation : `25F29` — autres mammifères (en : other mammals)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `25` — la terre, le monde en tant que corps céleste (en : earth, world as celestial body)
- `25F` — animaux (en : animals)
- `25F2` — mammifères (en : mammals)

### 12. `d1bb9186`

Texte : Dans une nature morte, une coquille de noix ordinaire, brisée, repose sur une assiette près d'un casse-noix.

Notation : `46B3311` — balance, bascule (en : scales)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `46` — la vie sociale et économique, le transport et les communications (en : social and economic life, transport and communication)
- `46B` — commerce, affaires et finance (en : trade, commerce and finance)
- `46B3` — moyens et méthodes auxiliaires du commerce et de la finance (en : auxiliary means and methods in trade and finance)
- `46B33` — peser (en : weighing)
- `46B331` — instruments pour peser (en : weighing-instruments)

### 13. `b5f0e916`

Texte : Une jeune femme baisse les yeux vers le sol, le menton rentré, le regard tourné vers ses mains.

Notation : `45B431` — promotion (honneurs militaires) (en : promotion (military honour))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `45` — guerre, affaires militaires (en : warfare; military affairs)
- `45B` — le soldat; la vie soldatesque (en : the soldier; the soldier's life)
- `45B4` — discipline (en : discipline)
- `45B43` — honneurs militaires (en : military honours)

### 14. `ca910b37`

Texte : Une planche d'un manuel d'éducation du XIXe siècle, sans aucun détail figuré, illustre sous le titre « Dangers de l'enfance » le thème des jeux sexuels entre enfants, par deux silhouettes d'enfants qu'une mère sépare.

Notation : `11B13` — Trinité représentée par trois animaux n'ayant qu'une tête (en : Trinity represented by three animals sharing one head)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11B` — la Sainte Trinité, 'Trinitas coelestis'; le Père, le Fils et le Saint-Esprit ~ religion chrétienne (en : the Holy Trinity, 'Trinitas coelestis'; Father, Son and Holy Ghost ~ Christian religion)
- `11B1` — la Trinité représentée par des symboles triples (en : Trinity represented by tripartite symbols)

### 15. `e1f17a37`

Texte : Sainte Élisabeth de Portugal, couronnée et voilée, ouvre son manteau devant le roi, et les pains qu'elle portait aux pauvres se changent en roses.

Notation : `41C75` — drogues (en : drugs)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41C` — nutrition, alimentation, aliments (en : nutrition, nourishment)
- `41C7` — boissons, stimulants, drogues (en : drinks, stimulants, drugs)

### 16. `8e022f11`

Texte : Un portefaix est assis près d'un lourd tonneau, la main sur le ventre.

Notation : `31A253` — positions et gestes des bras et des mains par rapport à la tête (en : postures and gestures of arms and hands in relation to the head)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A25` — positions et gestes des bras et des mains (en : postures and gestures of arms and hands)

### 17. `c74d375d`

Texte : Un reliquaire est porté en procession vers une église ; aucune inscription n'indique de quel saint il contient les restes.

Notation : `11P16` — la (vraie) Église vs. d'autres églises et concepts (en : the (True) Church vs. other churches and ideas)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11P` — l'Église (en tant qu'institution) (en : the Church (as institution))
- `11P1` — représentations allégoriques et symboliques ~ l'Église et la Religion (en : allegorical and symbolical representations ~ the Church and Religion)

### 18. `be094748`

Texte : Un jeune homme goûte du bout de la langue une pincée de sel prise dans une salière et grimace devant ce goût salé.

Notation : `11I4261` — Tétramorphe : figure humaine à quatre têtes différentes, celle d'un homme, d'un boeuf, d'un d'aigle et d'un lion (en : Tetramorph: human figure with four different heads (human head, ox, eagle, lion))

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11I` — prophètes, sibylles, évangélistes, Docteurs de l'Église; personnages de la Bible (hors du contexte biblique) (en : prophets, sibyls, evangelists, Doctors of the Church; persons ~ the Bible (not in biblical context))
- `11I4` — les évangélistes, généralement tenant des livres ou des rouleaux (hors du contexte biblique) (en : evangelists, usually with books or scrolls (not in biblical context))
- `11I42` — les quatre symboles des évangélistes, 'les Bêtes de l'Apocalypse' (en : the four symbols of the evangelists, 'the apocalyptic beasts')
- `11I426` — le Tétramorphe : figure humaine à quatre ou six ailes (en : the Tetramorph: human figure with four or six wings)

### 19. `586f8a63`

Texte : Dans une vue topographique fidèle d'une vallée des Alpes, une cascade tombe entre des rochers, notée sur le motif avec ses chalets et ses sapins.

Notation : `31A311` — lunettes (en : eyeglasses, spectacles)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A3` — les (cinq) sens (en : the (five) senses)
- `31A31` — la vue, vision (un des cinq sens) (en : sight, looking (one of the five senses))

### 20. `326d9712`

Texte : Une figure allégorique de la Vulgarité, femme débraillée qui rit à gorge déployée, mange avec les doigts et s'essuie la bouche sur sa manche.

Notation : `33A61` — secours, assistance (à un compagnon en péril) (en : help (to an endangered fellow man))

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `33` — relations entre personnes individuelles (en : relations between individual persons)
- `33A` — relations non-agressives (en : non-aggressive relationships)
- `33A6` — sauver un compagnon en péril (en : saving an endangered fellow man)

### 21. `adffc692`

Texte : Joseph d'Arimathie, tenant les clous et la couronne d'épines, descend le corps du Christ de la croix avec Nicodème.

Notation : `22A31` — états des corps, d'agrégation (en : states of matter)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `22` — phénomène naturel (en : natural phenomena)
- `22A` — la matière (en : matter)
- `22A3` — phénomènes physiques (en : physical phenomena)

### 22. `58561fe5`

Texte : Au centre d'une place de marché animée, entre les étals de légumes et les paniers de volailles, s'élève une haute croix de pierre sur un socle à degrés.

Notation : `73F2129` — Pierre et la fille du jardinier (en : Peter and the daughter of the gardener)

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `73` — Nouveau Testament (en : New Testament)
- `73F` — vies et actes des apôtres de Jésus-Christ; les épîtres (en : lives and acts of the apostles of Christ; epistles)
- `73F2` — vies et actes des apôtres (1re part.) (en : lives and acts of the apostles (part I))
- `73F21` — vie et actes de Pierre (en : life and acts of Peter)
- `73F212` — miracles de Pierre (parfois avec l'assistance d'autres) (en : miracles of Peter (sometimes in co-operation with others))

### 23. `ae289317`

Texte : Une bannière à l'image de sainte Gertrude de Helfta est portée dans une église ; on ne sait à quelle occasion.

Notation : `41A3912` — pompe (en : pump)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41A` — logement (en : housing)
- `41A3` — parties (d'une maison ou d'un bâtiment) (en : parts (of house or building))
- `41A39` — tuyauterie et installation électrique (en : piping and wiring)
- `41A391` — alimentation en eau et système d'écoulement, conduites (d'une maison ou d'un édifice) (en : water-supply and draining, pipework (in or on house or building))

### 24. `0570ac33`

Texte : Pilate, assis à sa table, trace de sa main sur une tablette l'inscription « Jésus de Nazareth, roi des Juifs » destinée à la croix.

Notation : `47D8(CHAIN)` — instruments et accessoires des métiers et industries : chaîne (en : tools, aids, implements ~ crafts and industries: chain)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47D` — machines, parties de machines; instruments et appareils (en : machines; parts of machines; tools and appliances)
- `47D8` — instruments, accessoires ~ métiers et industries (en : tools, aids, implements ~ crafts and industries)
- `47D8(...)` — instruments, accessoires ~ métiers et industries (avec NOM) (en : tools, aids, implements ~ crafts and industries (with NAME))

### 25. `9594e1a2`

Texte : Dans une ville ravagée par une épidémie de « grosse vérole », des dizaines de malades couverts de chancres et de pustules s'entassent dans un hospice, où un médecin leur administre du mercure.

Notation : `47C22` — entasser (processus industriel) (en : heaping up (industrial process))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47C` — procédés de fabrication, traitement des matières (en : industrial processes, handling of materials)
- `47C2` — déplacer, déménager (processus industriel) (en : displacing, removing (industrial processes))

### 26. `434fc1c3`

Texte : Une affiche de maternité montre une jeune femme enceinte, souriante, tenant un test de grossesse positif, à côté d'un calendrier de naissance.

Notation : `47F14` — test, épreuve, essai (~ production) (en : test, trial (~ production))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47F` — avant et après la production (en : before and after production)
- `47F1` — projeter, concevoir, élaborer un plan ~ production (en : planning, designing ~ production)

### 27. `307b4e5f`

Texte : Dans une vue topographique fidèle d'une vallée des Alpes, une cascade tombe entre des rochers, notée sur le motif avec ses chalets et ses sapins.

Notation : `25H12` — vallon, vallée (en : dale, valley)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `25` — la terre, le monde en tant que corps céleste (en : earth, world as celestial body)
- `25H` — paysage (en : landscapes)
- `25H1` — paysage de la zone tempérée (en : landscapes in the temperate zone)

### 28. `355393d0`

Texte : Une longue galerie éclairée par de hautes fenêtres, où se promènent quelques visiteurs ; ce qu'ils regardent reste hors du cadre.

Notation : `41A2111` — galerie (long couloir) (en : gallery (spacious corridor))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41A` — logement (en : housing)
- `41A2` — intérieur de maison (en : interior of the house)
- `41A21` — vestibule, entrée, hall (en : vestibule, hall)
- `41A211` — corridor (en : corridor)

### 29. `e4399452`

Texte : Sainte Afre d'Augsbourg, liée à un arbre mort au milieu d'un tas de bois, est brûlée vive sur le bûcher.

Notation : `97O` — métamorphoses d'objets, de plantes et de fleurs (en : metamorphoses of objects, plants and flowers)

Ancêtres (de la racine au parent) :

- `9` — Mythologie et Histoire de l'Antiquité Classique (en : Classical Mythology and Ancient History)
- `97` — métamorphoses ~ mythologie de l'antiquité classique (en : metamorphoses ~ classical mythology)

### 30. `4feeb8be`

Texte : Une coupe anatomique de la tête d'un homme barbu montre la cavité nasale, ses cornets et sa cloison.

Notation : `41D1` — mode (en : fashion)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41D` — mode, habillement (en : fashion, clothing)

### 31. `c88bab60`

Texte : Un barbier se tient derrière un jeune homme assis, le linge noué à son cou ; il n'a encore rien commencé.

Notation : `43A425` — décoration et illumination des rues, places, etc. (~ entrée solennelle, etc.) (en : decoration and illumination of streets, squares, etc. (~ triumphal entry, etc.))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `43` — récréation, réjouissance (en : recreation, amusement)
- `43A` — festivités, fêtes (en : festivities)
- `43A4` — fêtes publiques (en : public festivities)
- `43A42` — joyeuse entrée, entrée solennelle, accueil public (en : triumphal entry and public reception, pageant, 'entrée solennelle', 'joyeuse entrée')

### 32. `2b226308`

Texte : Sainte Gertrude de Helfta, en habit cistercien, contemple en vision l'Enfant Jésus qui repose dans son cœur enflammé.

Notation : `23K32` — août et ses 'travaux' (en : August and its 'labours')

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `23` — le temps (en : time)
- `23K` — les douze mois exprimés par des activités humaines, généralement situées dans un paysage; les soi-disant 'Travaux des Mois' (en : the twelve months represented by scenes showing human activities, usually in a landscape; so-called 'labours of the months')
- `23K3` — les mois du troisième quart de l'année ~ activités humaines (juillet, août et septembre et leurs 'travaux') (en : the months of the third quarter of the year ~ human activities (the 'labours' of July, August and September))

### 33. `a3ea47c6`

Texte : Saint Fidèle de Sigmaringen, en habit de capucin, remet la règle d'un ordre nouveau à des frères agenouillés qui la reçoivent comme de leur fondateur.

Notation : `42G222` — frères et soeurs (parenté au second degré) (en : brothers or sisters (second degree family relationships))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `42` — famille, descendance (en : family, descendance)
- `42G` — famille, liens de parenté, descendance (en : family, relationship, descent)
- `42G2` — liens de parenté (au premier, second, troisième et quatrième degré) (en : family relationships (first, second, third and fourth degree), generations)
- `42G22` — parenté au second degré (en : second degree family relationships)

### 34. `a812cb21`

Texte : Après le passage de la mer Rouge, les Israélites cheminent dans le désert, recueillent la manne et boivent l'eau jaillie du rocher, en route vers le mont Sinaï.

Notation : `31A22552` — empreinte du pied, trace (en : foot-print, track)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A22` — parties du corps humain (sauf le squelette) (en : parts of the human body (skeleton excepted))
- `31A225` — membres inférieurs (en : legs)
- `31A2255` — pied (en : foot)

### 35. `db381c0e`

Texte : Sur la table de l'alchimiste est posé un pélican naturalisé, l'oiseau au grand bec à poche, parmi les livres et les cornues.

Notation : `31A255` — positions et gestes des mains et des doigts (en : postures and gestures of hand and fingers)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A25` — positions et gestes des bras et des mains (en : postures and gestures of arms and hands)

### 36. `b21ae6a1`

Texte : Le Christ ressuscité, tenant l'étendard, est assis sur son tombeau dont le couvercle est encore fermé, les sceaux intacts.

Notation : `42E31` — tombe, tombeau (en : grave, tomb)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `42` — famille, descendance (en : family, descendance)
- `42E` — rites d'enterrement (en : burial rites)
- `42E3` — tombe, tombeau et autres monuments funéraires (en : grave, tomb and other grave-forms and grave-markers)

### 37. `a3c261b9`

Texte : Un homme assis au salon tient devant ses yeux un stéréoscope et y regarde une carte photographique à double vue.

Notation : `23B9` — autres périodes (en : other periods)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `23` — le temps (en : time)
- `23B` — période de plus d'une année (en : period of more than one year)

### 38. `77340355`

Texte : Dans un coin d'atelier de peintre sont rassemblés un chevalet, une palette chargée de couleurs, des pinceaux dans un pot, un mannequin articulé et un appuie-main.

Notation : `47D8(WEDGE)` — instruments et accessoires des métiers et industries : coin (pour fendre le bois) (en : tools, aids, implements ~ crafts and industries: wedge)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47D` — machines, parties de machines; instruments et appareils (en : machines; parts of machines; tools and appliances)
- `47D8` — instruments, accessoires ~ métiers et industries (en : tools, aids, implements ~ crafts and industries)
- `47D8(...)` — instruments, accessoires ~ métiers et industries (avec NOM) (en : tools, aids, implements ~ crafts and industries (with NAME))

### 39. `cd2dbc86`

Texte : Sur la table de l'alchimiste repose un « pélican », flacon de verre dont les deux bras recourbés ramènent dans la panse le liquide distillé.

Notation : `41A713` — dessus de table, etc. (en : cover for table, etc.)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41A` — logement (en : housing)
- `41A7` — mobilier et équipement ménager (en : furniture and household effects)
- `41A71` — meubles pour déposer des choses (en : furniture to put things on)

### 40. `a3ec9297`

Texte : Le prophète Isaïe est agenouillé près d'un autel où brûle un feu ; un ange se tient derrière lui.

Notation : `73F2131` — Corneille, le centurion et l'ange (en : Cornelius the Centurion and the angel)

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `73` — Nouveau Testament (en : New Testament)
- `73F` — vies et actes des apôtres de Jésus-Christ; les épîtres (en : lives and acts of the apostles of Christ; epistles)
- `73F2` — vies et actes des apôtres (1re part.) (en : lives and acts of the apostles (part I))
- `73F21` — vie et actes de Pierre (en : life and acts of Peter)
- `73F213` — Pierre et Corneille, le centurion (Actes 10) (en : Peter and Cornelius the Centurion (Acts 10))

### 41. `9b0d2e5f`

Texte : Saint Pantaléon, médecin, ses instruments chirurgicaux posés près de lui, se tient debout dans un paysage.

Notation : `25H2324` — détroits, bras, manche (en : straits, narrows)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `25` — la terre, le monde en tant que corps céleste (en : earth, world as celestial body)
- `25H` — paysage (en : landscapes)
- `25H2` — paysages avec étendues d'eau, vues maritimes (en zone tempérée) (en : landscapes with waters, waterscapes, seascapes (in the temperate zone))
- `25H23` — mer (vue maritime) (en : sea (seascape))
- `25H232` — mers particulières, etc. (en : particular seas, etc.)

### 42. `8d78d6eb`

Texte : Saint Thomas d'Aquin, en habit dominicain, l'étoile sur la poitrine, gît sur son lit de mort à l'abbaye de Fossanova, entouré de moines en larmes.

Notation : `41A761` — lit (en : bed)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41A` — logement (en : housing)
- `41A7` — mobilier et équipement ménager (en : furniture and household effects)
- `41A76` — meubles pour s'étendre dessus ou dedans (en : furniture to lie on or in)

### 43. `b4151699`

Texte : À l'avant du vaisseau, sous le beaupré, une figure de proue sculptée et dorée représente une sirène aux bras croisés.

Notation : `61F` — noms de bâtiments historiques, d'endroits, de rues, etc. (en : names of historical buildings, sites, streets, etc.)

Ancêtres (de la racine au parent) :

- `6` — Histoire (en : History)
- `61` — événements et situations historiques; personnages historiques (en : historical events and situations; historical persons)

### 44. `49a8f0a1`

Texte : Un reliquaire est porté en procession vers une église ; aucune inscription n'indique de quel saint il contient les restes.

Notation : `44B197` — manteau, robe, tenue (insigne de souveraineté) (en : mantle, gown, dress (symbol of sovereignty))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `44` — l'état, la nation; la loi; la vie politique (en : state; law; political life)
- `44B` — le gouvernement, l'État; 'Politica', 'Auttorità o Potestà' (Ripa) (en : government, the State; 'Politica', 'Auttorità o Potestà' (Ripa))
- `44B1` — souverain, monarque (en : ruler, sovereign)
- `44B19` — insignes et symboles de souveraineté (couronne, diadème, sceptre, globe, sceau, étendard, manteau, pectoral) (en : insignia and symbols of sovereignty (crown, diadem, sceptre, orb, seal, standard, cloak, pectoral))

### 45. `e8b1fff5`

Texte : Saint Pantaléon, médecin, ses instruments chirurgicaux posés près de lui, se tient debout dans un paysage.

Notation : `11Q7551` — tronc, aumônière (en : offertory-box, offertory-bag)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11Q` — le culte de Dieu (en : the worship of God)
- `11Q7` — culte public et liturgie des Églises chrétiennes (en : public worship and liturgy of the Christian churches)
- `11Q75` — sacramental (en : sacramentalia)
- `11Q755` — faire l'aumône; la collecte (en : giving alms; collection)

### 46. `3ecb97e8`

Texte : Dans le port, plusieurs navires sont à sec sur la cale, et l'on voit nettement leurs gouvernails à l'arrière des coques.

Notation : `43C12` — la pêche (sport) (en : fishing (sports))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `43` — récréation, réjouissance (en : recreation, amusement)
- `43C` — sports, jeux et performances physiques (en : sports, games and physical performances)
- `43C1` — sports, jeux ~ animaux (en : sports, games ~ animals)

### 47. `510c8db0`

Texte : Un jeune homme goûte du bout de la langue une pincée de sel prise dans une salière et grimace devant ce goût salé.

Notation : `31D12` — jeune homme, adolescent (en : youth, young man, adolescent)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31D` — la vie humaine et ses différents âges (jeune, adulte, vieux, etc.) (en : human life and its ages (young, adult, old, etc.))
- `31D1` — les âges de l'homme (en : the ages of man)

### 48. `23829dc0`

Texte : Un portail en plein cintre orné d'un tympan sculpté est dessiné isolément, sans l'édifice qu'il ouvre.

Notation : `47C622` — dessiner (processus industriel) (en : drawing (industrial process))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47C` — procédés de fabrication, traitement des matières (en : industrial processes, handling of materials)
- `47C6` — malaxer, façonner, mouler, couler, etc. (processus industriel) (en : mixing, moulding, casting, etc. (industrial processes))
- `47C62` — modeler, dessiner (processus industriel) (en : moulding, drawing (industrial process))

### 49. `3a42e7cd`

Texte : Sur le rivage de l'île de Calypso, Ulysse abat des arbres et assemble avec ardeur le radeau qui doit le ramener à Ithaque.

Notation : `25K24` — île (en régions polaires) (en : island (in polar regions))

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `25` — la terre, le monde en tant que corps céleste (en : earth, world as celestial body)
- `25K` — paysages en zone non tempérée, paysages exotiques (en : landscapes in the non-temperate zone, exotic landscapes)
- `25K2` — paysages polaires (en : landscapes in polar regions)

### 50. `ebd13eba`

Texte : Un mendiant boiteux, une jambe de bois sous le genou, s'appuie sur un bâton au coin de la rue.

Notation : `31A2252` — genou (en : knee)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A22` — parties du corps humain (sauf le squelette) (en : parts of the human body (skeleton excepted))
- `31A225` — membres inférieurs (en : legs)

### 51. `d7f2a7b6`

Texte : Une main gravée en noir et blanc, dont rien ne permet de juger la couleur de peau.

Notation : `45C1` — armes (en : weapons)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `45` — guerre, affaires militaires (en : warfare; military affairs)
- `45C` — équipement et approvisionnement (de l'armée) (en : (military) equipment and supply)

### 52. `a88781cf`

Texte : Un reliquaire est porté en procession vers une église ; aucune inscription n'indique de quel saint il contient les restes.

Notation : `11P162` — l'Église ou la Religion chrétienne vs. le paganisme et l'incroyance (en : the Church or Christian religion vs. paganism and unbelief)

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11P` — l'Église (en tant qu'institution) (en : the Church (as institution))
- `11P1` — représentations allégoriques et symboliques ~ l'Église et la Religion (en : allegorical and symbolical representations ~ the Church and Religion)
- `11P16` — la (vraie) Église vs. d'autres églises et concepts (en : the (True) Church vs. other churches and ideas)

### 53. `9bc85d3c`

Texte : Le Christ ressuscité, tenant l'étendard, est assis sur son tombeau dont le couvercle est encore fermé, les sceaux intacts.

Notation : `49L65` — sceau, cachet, timbre (en : seal, stamp)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `49` — éducation, science et le savoir (en : education, science and learning)
- `49L` — écriture et lettres (en : writing and letters)
- `49L6` — accessoires d'écriture (en : writing accessories)

### 54. `a474bf3e`

Texte : Sur le canal, un cheval de trait avançant sur le chemin de halage tire à la corde une lourde péniche chargée de charbon.

Notation : `46C11` — route, chemin (en : road, path)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `46` — la vie sociale et économique, le transport et les communications (en : social and economic life, transport and communication)
- `46C` — trafic et transport (en : traffic and transport)
- `46C1` — trafic, circulation sur terre (en : traffic on land)

### 55. `acf02b19`

Texte : Une vieille femme, son bonnet ôté, laisse voir son crâne chauve et luisant, que sa servante s'apprête à couvrir d'une perruque.

Notation : `48B111` — articles, accessoires d'atelier (en général) (en : studio requisites (artist in general))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `48` — art (en : art)
- `48B` — l'artiste (en général) (en : artist (in general))
- `48B1` — l'artiste au travail, dans son atelier (en : artist at work, in his workshop)
- `48B11` — l'atelier, le studio de l'artiste (en général) (en : workshop, studio of the artist (in general))

### 56. `996042d4`

Texte : Sainte Barbe se tient debout près de sa tour, un livre à la main.

Notation : `91B3` — les Hécatonchires (Centimani), dotés de cent mains (en : the Centimani (Hecatoncheires), the Hundred-handed Ones)

Ancêtres (de la racine au parent) :

- `9` — Mythologie et Histoire de l'Antiquité Classique (en : Classical Mythology and Ancient History)
- `91` — mythes de la création : cosmogonie, théogonie et origine de l'homme (en : myths about creation: cosmogony, theogony, and the origin of man)
- `91B` — progéniture d'Uranus et de Gaia (les Titans, Cyclopes, Hécatonchires) (en : offspring of Uranus and Gaea (Titans, Cyclopes, Centimani))

### 57. `fb0c192e`

Texte : Sur le canal glisse une péniche chargée de charbon ; on ne voit ni ce qui la tire ni ce qui la fait avancer.

Notation : `41B12(COAL)` — mode de combustion (avec NOM du combustible) : charbon (en : burning as process: coal)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41B` — chauffage, éclairage, ventilation (en : heating, lighting, ventilating)
- `41B1` — feu ouvert (en général) (en : open fire (in general))
- `41B12` — mode de combustion (en : burning as process)
- `41B12(...)` — mode de combustion (avec NOM du combustible) (en : burning as process (with NAME of fuel))

### 58. `713894c3`

Texte : Une figure allégorique de la Vieillesse, vieille femme ridée et voûtée, s'appuie sur une béquille près d'un édifice en ruine envahi de lierre.

Notation : `31D150` — Age Adulte (femme), féminité (en : Womanhood)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31D` — la vie humaine et ses différents âges (jeune, adulte, vieux, etc.) (en : human life and its ages (young, adult, old, etc.))
- `31D1` — les âges de l'homme (en : the ages of man)
- `31D15` — femme adulte (en : adult woman)

### 59. `c61fd995`

Texte : Sainte Élisabeth de Portugal, couronnée et voilée, ouvre son manteau devant le roi, et les pains qu'elle portait aux pauvres se changent en roses.

Notation : `47H6` — tissu, étoffe (en : textile fabric, cloth)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47H` — industrie du textile et de l'habillement (en : textile industry and clothing industry)

### 60. `cad91546`

Texte : Un reliquaire est porté en procession vers une église ; aucune inscription n'indique de quel saint il contient les restes.

Notation : `25F972` — monstres avec parties du corps, membres, organes, etc. anormalement petits (en : monsters with parts, limbs, organs, etc. smaller than normal)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `25` — la terre, le monde en tant que corps céleste (en : earth, world as celestial body)
- `25F` — animaux (en : animals)
- `25F9` — animaux contrefaits; monstres (en : mis-shapen animals; monsters)
- `25F97` — monstres avec parties du corps, membres, organes, etc. de conformation anormale (en : monsters with parts, limbs, organs, etc. of abnormal shape)

### 61. `f053c4a5`

Texte : Dans une ville ravagée par une épidémie de « grosse vérole », des dizaines de malades couverts de chancres et de pustules s'entassent dans un hospice, où un médecin leur administre du mercure.

Notation : `32B3` — peuples et nationalités (autres que préhistoriques ou «historiques») (en : peoples and nationalities (other than prehistoric or 'historical'))

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `32` — types humains; peuples et nationalités (en : human types; peoples and nationalities)
- `32B` — les peuples; groupes ethniques; nationalités (en : peoples; ethnic groups; nationalities)

### 62. `2d92c58e`

Texte : Des moines portent en procession vers une nouvelle église le reliquaire contenant le chef de saint Jean Baptiste, retrouvé sous des ruines.

Notation : `31A2711` — marcher (en : walking)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A27` — mouvements du corps humain (en : movements of the human body)
- `31A271` — mouvement du corps humain vers l'avant (en : forward movement of the human body)

### 63. `b264dfdf`

Texte : Une coquille de noix est nommée dans le titre de la gravure, mais la feuille a été découpée et l'image manque.

Notation : `31F3` — danse macabre; la Mort en compagnie d'une ou de plusieurs personnes (en : dance of Death; Death together with one or more human beings)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31F` — symboles et personnifications de la Mort (en : symbols and personifications of Death)

### 64. `1401f6ff`

Texte : Dans un coin d'atelier de peintre sont rassemblés un chevalet, une palette chargée de couleurs, des pinceaux dans un pot, un mannequin articulé et un appuie-main.

Notation : `48C83` — acteur, artiste (dans ses moments de loisir) (en : performer, artiste (non-work situations))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `48` — art (en : art)
- `48C` — les arts; les artistes (en : the arts; artists)
- `48C8` — les arts de la scène : ballet, théâtre, drame musical, film (en : the arts of the stage: ballet, theatre, musical drama, motion picture)

### 65. `01cecc8e`

Texte : Longtemps après son supplice, sainte Afre d'Augsbourg apparaît en songe à un évêque endormi pour lui indiquer l'emplacement de son tombeau.

Notation : `11P3113` — archevêque, évêque, etc. (Église catholique) (en : archbishop, bishop, etc. (Roman Catholic))

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11P` — l'Église (en tant qu'institution) (en : the Church (as institution))
- `11P3` — structure, dignitaires, religieux et autres préposés du culte des Églises et institutions apparentées (en : organization, functionaries and dignitaries in churches and in related institutions)
- `11P31` — structure, dignitaires, religieux et autres préposés du culte de l'Église catholique (apostolique et romaine); le clergé en général (en : organization, functionaries and dignitaries in Roman Catholic church; clergy in general)
- `11P311` — hiérarchie de l'Église catholique : hiérarchie de juridiction (en : hierarchy of jurisdiction ~ Roman Catholic church)

### 66. `0b0e106c`

Texte : Aux Enfers, Thésée et Pirithoüs restent assis, captifs, sur leur rocher, sans espoir de délivrance.

Notation : `97H` — métamorphoses d'hommes en eau, air ou un autre élément (en : metamorphoses of male persons into water, air, or other elements)

Ancêtres (de la racine au parent) :

- `9` — Mythologie et Histoire de l'Antiquité Classique (en : Classical Mythology and Ancient History)
- `97` — métamorphoses ~ mythologie de l'antiquité classique (en : metamorphoses ~ classical mythology)

### 67. `f8768ca5`

Texte : Une petite chapelle de pèlerinage s'ouvre par un modeste portail en plein cintre, orné d'un tympan sculpté.

Notation : `11Q621` — pèlerin(s) (en : pilgrim(s))

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11Q` — le culte de Dieu (en : the worship of God)
- `11Q6` — coutumes pieuses (en : pious customs)
- `11Q62` — pèlerinage, pèlerin(s) en chemin (en : pilgrimage, pilgrim(s) under way)

### 68. `b9c567b3`

Texte : Une figure allégorique de la Discorde conjugale : un homme et une femme se disputent une chaîne d'or rompue, un chien et un chat se battant à leurs pieds.

Notation : `25I14511` — pont de ville avec constructions : magasins, maisons, etc., p.ex. le Ponte Vecchio à Florence (en : bridge in city with structures, i.e. shops, houses, e.g. Ponte Vecchio in Florence)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `25` — la terre, le monde en tant que corps céleste (en : earth, world as celestial body)
- `25I` — vue de ville et paysage avec constructions façonnées par l'homme (en : city-view, and landscape with man-made constructions)
- `25I1` — vue de ville en général; 'veduta' (en : city-view in general; 'veduta')
- `25I14` — route publique (en : public road)
- `25I145` — canaux, étendues d'eau (dans une ville) (en : canals, waters (in city))
- `25I1451` — pont franchissant un cours d'eau dans une ville (en : bridge in city across river, canal, etc.)

### 69. `5f4ed267`

Texte : Des clercs déposent les reliques de saint Ewald dans une châsse ; la partie de la scène où se pressent des malades est effacée.

Notation : `23A3` — le passé, le présent et le future (en : past, present and future)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `23` — le temps (en : time)
- `23A` — allégorie du Temps et de l'Éternité (en : allegory of Time and Eternity)

### 70. `c5badcce`

Texte : Une coquille de noix est nommée dans le titre de la gravure, mais la feuille a été découpée et l'image manque.

Notation : `45E1` — communication (militaire) (en : communication (military))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `45` — guerre, affaires militaires (en : warfare; military affairs)
- `45E` — communication et transport (militaire) (en : communication and transport)

### 71. `1576067e`

Texte : Depuis une chaloupe, des pêcheurs lancent leurs filets sur un banc de harengs près de la banquise.

Notation : `49E3949` — autres substances (en : other substances)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `49` — éducation, science et le savoir (en : education, science and learning)
- `49E` — science et technologie (en : science and technology)
- `49E3` — chimie (en : chemistry)
- `49E39` — alchimie (en : alchemy)
- `49E394` — substances alchimiques (en : alchemistic substances)

### 72. `c5c31a05`

Texte : Sur l'étal d'un colporteur s'entassent des livres imprimés, des almanachs, des gazettes et des feuilles volantes illustrées de gravures.

Notation : `47G` — la construction (en : building activities)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)

### 73. `e9ccd788`

Texte : Depuis le pont d'un navire, une lueur rouge monte dans la nuit ; on ne sait si c'est une fusée ou un incendie.

Notation : `46C21` — navires (en général) (en : ships (in general))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `46` — la vie sociale et économique, le transport et les communications (en : social and economic life, transport and communication)
- `46C` — trafic et transport (en : traffic and transport)
- `46C2` — trafic maritime (en : traffic on the water)

### 74. `c89cbd22`

Texte : Devant le pape et une assemblée de cardinaux, une bannière à l'image de sainte Gertrude de Helfta au cœur enflammé est dévoilée lors de la cérémonie de sa canonisation.

Notation : `46A821` — communautés, groupes (en : communities, groups)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `46` — la vie sociale et économique, le transport et les communications (en : social and economic life, transport and communication)
- `46A` — la vie communautaire (en : communal life)
- `46A8` — modes inhabituels de vie (en : unusual manners of living)
- `46A82` — communautés idéalistes, retour à la nature (en : idealistic communities, 'back to nature')

### 75. `d19a3393`

Texte : Une figure allégorique de la Vulgarité, femme débraillée qui rit à gorge déployée, mange avec les doigts et s'essuie la bouche sur sa manche.

Notation : `31A255` — positions et gestes des mains et des doigts (en : postures and gestures of hand and fingers)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A25` — positions et gestes des bras et des mains (en : postures and gestures of arms and hands)

### 76. `8daf2cde`

Texte : Saint Thomas d'Aquin, en habit dominicain, l'étoile sur la poitrine, gît sur son lit de mort à l'abbaye de Fossanova, entouré de moines en larmes.

Notation : `41D` — mode, habillement (en : fashion, clothing)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)

### 77. `8271f4f4`

Texte : Une grande cathédrale s'ouvre par un immense portail en plein cintre, orné d'un tympan sculpté.

Notation : `31B` — esprit (en : mind, spirit)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)

### 78. `c1a5d756`

Texte : La frise est presque entièrement effacée ; seuls subsistent quelques traits courbes, végétaux ou simples volutes.

Notation : `23K33` — septembre et ses 'travaux' (en : September and its 'labours')

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `23` — le temps (en : time)
- `23K` — les douze mois exprimés par des activités humaines, généralement situées dans un paysage; les soi-disant 'Travaux des Mois' (en : the twelve months represented by scenes showing human activities, usually in a landscape; so-called 'labours of the months')
- `23K3` — les mois du troisième quart de l'année ~ activités humaines (juillet, août et septembre et leurs 'travaux') (en : the months of the third quarter of the year ~ human activities (the 'labours' of July, August and September))

### 79. `a10c6f79`

Texte : Un crieur des morts en habit noir, clochette à la main, va de porte en porte annoncer à voix haute le décès d'un habitant du village.

Notation : `41A32` — porte (en : door)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `41` — aspects matériels de la vie journalière (en : material aspects of daily life)
- `41A` — logement (en : housing)
- `41A3` — parties (d'une maison ou d'un bâtiment) (en : parts (of house or building))

### 80. `c219ca3f`

Texte : Un barbier, ciseaux à la main, coupe les cheveux d'un jeune homme assis, dont les mèches tombent sur le linge noué à son cou.

Notation : `44G22` — police (en : police)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `44` — l'état, la nation; la loi; la vie politique (en : state; law; political life)
- `44G` — loi et jurisprudence (en : law and jurisprudence)
- `44G2` — sécurité publique (en : public safety)

### 81. `3f6b331a`

Texte : Un portefaix est assis près d'un lourd tonneau, la main sur le ventre.

Notation : `31A254` — positions et gestes du (des) bras et de la (des) main(s) en relation avec une autre personne (en : postures and gestures of arm(s) and hand(s) in relation to another person)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A25` — positions et gestes des bras et des mains (en : postures and gestures of arms and hands)

### 82. `3fe79cf4`

Texte : Un groupe d'ouvriers désœuvrés attend devant les grilles fermées d'une filature ; une pancarte annonce qu'on n'embauche plus, et l'un d'eux serre sa casquette, les mains vides.

Notation : `47F12` — dessin, projet, plan (~ production) (en : design, plan (~ production))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `47` — métiers et industrie (en : crafts and industries)
- `47F` — avant et après la production (en : before and after production)
- `47F1` — projeter, concevoir, élaborer un plan ~ production (en : planning, designing ~ production)

### 83. `7764e509`

Texte : Le fond d'une caverne où des ombres se projettent sur la paroi ; on ne voit ni qui les projette ni qui les regarde.

Notation : `22C8` — ombre (en : shadow)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `22` — phénomène naturel (en : natural phenomena)
- `22C` — lumière (en : light)

### 84. `d31d03c1`

Texte : Sur l'étal d'un colporteur s'entassent des livres manuscrits, des registres calligraphiés et des feuilles copiées à la main, sans aucune page imprimée.

Notation : `11I3` — les douze apôtres (en groupe), généralement avec des livres ou des rouleaux (hors du contexte biblique) (en : the twelve apostles (as a group), usually with books or scrolls (not in biblical context))

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11I` — prophètes, sibylles, évangélistes, Docteurs de l'Église; personnages de la Bible (hors du contexte biblique) (en : prophets, sibyls, evangelists, Doctors of the Church; persons ~ the Bible (not in biblical context))

### 85. `34e86de4`

Texte : Dans une vue topographique fidèle d'une vallée des Alpes, une cascade tombe entre des rochers, notée sur le motif avec ses chalets et ses sapins.

Notation : `31A2731` — tomber (en : falling)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A27` — mouvements du corps humain (en : movements of the human body)
- `31A273` — mouvement passif (en : passive motion)

### 86. `c3b4752f`

Texte : Des hommes enchaînés au fond d'une caverne regardent les ombres projetées sur la paroi par un feu allumé derrière eux, tandis que l'un d'eux s'échappe vers la lumière du jour.

Notation : `48C821` — directeur, producteur, réalisateur (en : director, producer ~ the stage)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `48` — art (en : art)
- `48C` — les arts; les artistes (en : the arts; artists)
- `48C8` — les arts de la scène : ballet, théâtre, drame musical, film (en : the arts of the stage: ballet, theatre, musical drama, motion picture)
- `48C82` — personnes associées au théâtre (en : people associated with the stage)

### 87. `904ab23d`

Texte : Une servante se tient la main sur la poignée de la lourde porte de la maison.

Notation : `25D12(MARBLE)` — autres types de pierres non précieuse : marbre (en : kinds of non-precious stone: marble)

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `25` — la terre, le monde en tant que corps céleste (en : earth, world as celestial body)
- `25D` — types de roches; minerais et métaux; types de terre (en : rock types; minerals and metals; soil types)
- `25D1` — types de roches (en : rock types)
- `25D12` — types de pierres non précieuses (en : kinds of non-precious stone)
- `25D12(...)` — types de pierres non précieuse (avec NOM) (en : kinds of non-precious stone (with NAME))

### 88. `81e785ce`

Texte : Sur la route de Damas, Saul, aveuglé par une lumière venue du ciel, est jeté à bas de son cheval tandis que le Christ lui apparaît dans les nuées.

Notation : `45C2` — habit militaire et autre équipement (uniforme, képi, calot, casque, etc.) (en : military clothing and other equipment (uniforms, cap, armour, helmet, etc.))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `45` — guerre, affaires militaires (en : warfare; military affairs)
- `45C` — équipement et approvisionnement (de l'armée) (en : (military) equipment and supply)

### 89. `6ff0384f`

Texte : Un homme assis à son bureau se tient la joue à deux mains, grimaçant sous une rage de dents, un mouchoir noué autour de la mâchoire.

Notation : `33C333` — choix entre richesse et jeunesse (en : choice between wealth and youth)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `33` — relations entre personnes individuelles (en : relations between individual persons)
- `33C` — relations entre les sexes (en : relations between the sexes)
- `33C3` — amour non réciproque; poursuite; choix difficile (en : one-sided courting; pursuit; difficult choice)
- `33C33` — le choix (difficile) ~ faire la cour (en : the (difficult) choice ~ courting)

### 90. `e37e089f`

Texte : Un soldat, monté sur une échelle, cloue au sommet de la croix la tablette portant l'inscription « Jésus de Nazareth, roi des Juifs ».

Notation : `45D313` — (simple) soldat (en : private soldier)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `45` — guerre, affaires militaires (en : warfare; military affairs)
- `45D` — insignes; division des forces armées; rangs (en : insignia; division of armed forces; ranks)
- `45D3` — rangs (dans l'armée, la marine, l'armée de l'air) (en : ranks (in the army, navy, air force))
- `45D31` — rangs de l'armée (en : ranks in the army)

### 91. `e10928e8`

Texte : Une vieille femme garde son bonnet bien serré sur la tête, tandis que sa servante tient une perruque.

Notation : `34F` — l'homme et l'animal (sauvage) (en : man and (wild) animal)

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `34` — l'homme et l'animal (en : man and animal)

### 92. `05a445aa`

Texte : Une figure allégorique de la Comédie, femme rieuse chaussée de socques, tient un masque grimaçant et une trompette, des fleurs à ses pieds.

Notation : `71O8111` — Ninive pleine de carcasses et de cadavres (Nahum 3:3) (en : Nineveh full of carcasses and corpses (Nahum 3:3))

Ancêtres (de la racine au parent) :

- `7` — Bible (en : Bible)
- `71` — Ancien Testament (en : Old Testament)
- `71O` — les prophètes (avant et après la captivité à Babylone) (en : prophets (before and during the Babylonian Captivity))
- `71O8` — le livre de Nahum (en : the book of Nahum)
- `71O81` — les prophéties de Nahum (en : Nahum's prophecies)
- `71O811` — annonce de la chute de Ninive ~ prophétie de Nahum (en : announcement of the fall of Nineveh ~ prophecy of Nahum)

### 93. `aea0133a`

Texte : Sainte Gudule enfant est confiée à sa marraine Gertrude de Nivelles, qui lui apprend à lire dans un livre ; une petite lanterne est posée à leurs pieds.

Notation : `11I3` — les douze apôtres (en groupe), généralement avec des livres ou des rouleaux (hors du contexte biblique) (en : the twelve apostles (as a group), usually with books or scrolls (not in biblical context))

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11I` — prophètes, sibylles, évangélistes, Docteurs de l'Église; personnages de la Bible (hors du contexte biblique) (en : prophets, sibyls, evangelists, Doctors of the Church; persons ~ the Bible (not in biblical context))

### 94. `3641987f`

Texte : Le Christ ressuscité, tenant l'étendard, est assis au bord d'un tombeau dont le couvercle est hors du cadre.

Notation : `31A2215` — tête (parties internes) (en : head (internal))

Ancêtres (de la racine au parent) :

- `3` — L'Etre Humain, l'Homme en général (en : Human Being, Man in General)
- `31` — l'homme, dans le sens biologique du terme (en : man in a general biological sense)
- `31A` — figure d'homme (nu); 'Corpo humano' (Ripa) (en : the (nude) human figure; 'Corpo humano' (Ripa))
- `31A2` — anatomie (non médicale) (en : anatomy (non-medical))
- `31A22` — parties du corps humain (sauf le squelette) (en : parts of the human body (skeleton excepted))
- `31A221` — tête (humaine) (en : head (human))

### 95. `99e306c9`

Texte : Vue de l'intérieur de l'église, une voûte en berceau couvre la nef, sans aucune coupole.

Notation : `11Q712` — église (extérieur) (en : church (exterior))

Ancêtres (de la racine au parent) :

- `1` — Religion et Magie (en : Religion and Magic)
- `11` — Religion chrétienne (en : Christian religion)
- `11Q` — le culte de Dieu (en : the worship of God)
- `11Q7` — culte public et liturgie des Églises chrétiennes (en : public worship and liturgy of the Christian churches)
- `11Q71` — lieu de culte et son matériel ~ Églises chrétiennes (en : the place of worship and its equipment ~ Christian churches)

### 96. `26ba8196`

Texte : Un jeune homme couronné de laurier tient une plume.

Notation : `49L51` — plume (en : pen)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `49` — éducation, science et le savoir (en : education, science and learning)
- `49L` — écriture et lettres (en : writing and letters)
- `49L5` — outil pour écrire (en : writing tools)

### 97. `40bac927`

Texte : Un rouleau chinois représente, selon les croyances taoïstes, le tonnerre comme un cercle de tambours battus dans les nuées et l'arc-en-ciel comme un dragon qui boit l'eau des rivières.

Notation : `23K31` — juillet et ses 'travaux' (en : July and its 'labours')

Ancêtres (de la racine au parent) :

- `2` — Nature (en : Nature)
- `23` — le temps (en : time)
- `23K` — les douze mois exprimés par des activités humaines, généralement situées dans un paysage; les soi-disant 'Travaux des Mois' (en : the twelve months represented by scenes showing human activities, usually in a landscape; so-called 'labours of the months')
- `23K3` — les mois du troisième quart de l'année ~ activités humaines (juillet, août et septembre et leurs 'travaux') (en : the months of the third quarter of the year ~ human activities (the 'labours' of July, August and September))

### 98. `dd1b1117`

Texte : Des hommes enchaînés au fond d'une caverne regardent les ombres projetées sur la paroi par un feu allumé derrière eux, tandis que l'un d'eux s'échappe vers la lumière du jour.

Notation : `48C1612` — chapiteau (~ colonne, pilier) (en : capital (~ column, pillar))

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `48` — art (en : art)
- `48C` — les arts; les artistes (en : the arts; artists)
- `48C1` — l'architecture (en : architecture)
- `48C16` — détail architectural (en : architectural detail)
- `48C161` — colonne, pilier ~ architecture (en : column, pillar ~ architecture)

### 99. `432581f2`

Texte : Dans un salon lambrissé, près d'une cheminée, trois jeunes gens assis autour d'une table jouent ensemble du luth, de la flûte et de la viole.

Notation : `48C7351` — flûte, 'aulos', flageolet (en : flute, aulos, tibia)

Ancêtres (de la racine au parent) :

- `4` — Société, Civilisation, Culture (en : Society, Civilization, Culture)
- `48` — art (en : art)
- `48C` — les arts; les artistes (en : the arts; artists)
- `48C7` — musique (en : music)
- `48C73` — instruments de musique, groupe d'instruments de musique (en : musical instruments; group of musical instruments)
- `48C735` — instruments à vent (en : wind instruments)

### 100. `34e93147`

Texte : Sainte Thérèse d'Avila, en habit de carmélite, meurt dans son lit au couvent d'Alba de Tormes, entourée de ses sœurs en prière.

Notation : `92B` — les principaux dieux du Ciel, et leur suite (en : the great gods of Heaven, and their train)

Ancêtres (de la racine au parent) :

- `9` — Mythologie et Histoire de l'Antiquité Classique (en : Classical Mythology and Ancient History)
- `92` — dieux ~ mythologie de l'antiquité classique (en : gods ~ classical mythology)
