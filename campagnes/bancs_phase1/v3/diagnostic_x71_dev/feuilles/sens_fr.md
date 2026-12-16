# Feuille d'annotation du diagnostic X7.1 (langue des textes : fr)

## Questions

- **E1** : « Le sens proposé est-il un sens du mot dans la langue du texte ? » (oui / non / incertain). Un nom propre ou une entité sans rapport (une chute d'eau pour « ange ») vaut non.
- **E2** : « Est-ce le sens dans lequel le mot est employé dans ce texte ? » (oui / non / incertain). La question ne se pose que si E1 vaut oui ou incertain.
- **E3** : « Indépendamment de ce texte, ce sens est-il de ceux qu'emploient les descriptions d'œuvres d'art et le vocabulaire iconographique ? » (oui / non / incertain).
- **K** : Pour chaque sens cible : « Toute chose qui relève du sens proposé relève-t-elle aussi de ce sens cible ? » (oui / non / incertain).

## Format de réponse

Réponse attendue : un fichier JSON, une liste d'objets, un par élément de la feuille : {id, e1, e2 (absent si e1=non), e3, k: {sn: oui|non|incertain, ...} (absent sans cible), justification}.

- `id` : l'identifiant opaque de l'élément, recopié
- `e1` : oui | non | incertain
- `e2` : oui | non | incertain ; absent si e1 vaut non
- `e3` : oui | non | incertain
- `k` : un objet {identifiant du sens cible : oui | non | incertain} avec tous les sens cibles de l'élément ; absent si l'élément n'a pas de sens cible
- `justification` : une ligne

```json
[
 {
  "id": "00000000",
  "e1": "oui",
  "e2": "oui",
  "e3": "oui",
  "k": {
   "wn30:00000000-n": "oui"
  },
  "justification": "..."
 },
 {
  "id": "00000001",
  "e1": "non",
  "e3": "non",
  "justification": "..."
 }
]
```

## Éléments (152)

### 1. `f76fcd61`

Texte : Dans une nature morte, une coquille de noix ordinaire, brisée, repose sur une assiette près d'un casse-noix.

Phrase : Dans une nature morte, une **coquille** de noix ordinaire, brisée, repose sur une assiette près d'un casse-noix.

Mot : « coquille » (lemme : coquille)

- Sens proposé : `wn30:03959701-n`
  - lemmes anglais : plate, scale, shell
  - lemmes français : abaque, ampleur, assiette, balance, conque, coque, coquille, gamme, obus, planche, plaque, plat, plate, platine, poitrine, shell, écaille, échelle
  - glose anglaise : a metal sheathing of uniform thickness (such as the shield attached to an artillery piece to protect the gunners)
  - hyperonyme direct : `wn30:04192858-n` ; lemmes : shield ; glose : a protective covering or structure

### 2. `1f22154e`

Texte : Des clercs déposent les reliques de saint Ewald dans une châsse ; la partie de la scène où se pressent des malades est effacée.

Phrase : Des clercs déposent les reliques de saint Ewald dans une châsse ; la **partie** de la scène où se pressent des malades est effacée.

Mot : « partie » (lemme : partie)

- Sens proposé : `wn30:13265425-n`
  - lemmes anglais : dowry, dowery, dower, portion
  - lemmes français : dalle, dot, part, partie, portion
  - glose anglaise : money or property brought by a woman to her husband at marriage
  - hyperonyme direct : `wn30:13265011-n` ; lemmes : gift ; glose : something acquired without compensation
- Sens cibles :
  - Sens cible : `wn30:13265011-n`
    - lemmes anglais : gift
    - lemmes français : cadeau, don, donation, grâce, présent
    - glose anglaise : something acquired without compensation

### 3. `fe585e83`

Texte : Dans le port, plusieurs navires sont à sec sur la cale, et l'on voit nettement leurs gouvernails à l'arrière des coques.

Phrase : Dans le **port**, plusieurs navires sont à sec sur la cale, et l'on voit nettement leurs gouvernails à l'arrière des coques.

Mot : « port » (lemme : port)

- Sens proposé : `wn30:02576575-n`
  - lemmes anglais : jack
  - lemmes français : cochonnet, cric, port, valet
  - glose anglaise : any of several fast-swimming predacious fishes of tropical to warm temperate seas
  - hyperonyme direct : `wn30:02576223-n` ; lemmes : carangid fish, carangid ; glose : a percoid fish of the family Carangidae
- Sens cibles :
  - Sens cible : `wn30:02512053-n`
    - lemmes anglais : fish
    - lemmes français : poisson, pêche
    - glose anglaise : any of various mostly cold-blooded aquatic vertebrates usually having scales and breathing through gills; "the shark is a large fish"; "in the living room there was a tank of colorful fish"

### 4. `cb46032f`

Texte : Le Christ ressuscité, tenant l'étendard, est assis sur son tombeau dont le couvercle est encore fermé, les sceaux intacts.

Phrase : Le Christ ressuscité, tenant l'étendard, est assis sur son tombeau dont le couvercle est encore fermé, les **sceaux** intacts.

Mot : « sceaux » (lemme : sceau)

- Sens proposé : `wn30:02076196-n`
  - lemmes anglais : seal
  - lemmes français : cachet, phoque, sceau
  - glose anglaise : any of numerous marine mammals that come on shore to breed; chiefly of cold regions
  - hyperonyme direct : `wn30:02075927-n` ; lemmes : pinniped mammal, pinniped, pinnatiped ; glose : aquatic carnivorous mammal having a streamlined body specialized for swimming with limbs modified as flippers

### 5. `b7f242cb`

Texte : Sainte Barbe se tient debout près de sa tour, un livre à la main.

Phrase : Sainte Barbe se tient debout près de sa tour, un livre à la **main**.

Mot : « main » (lemme : main)

- Sens proposé : `wn30:01208460-n`
  - lemmes anglais : hand, helping hand
  - lemmes français : aiguille, coup de main, coup de pouce, main
  - glose anglaise : physical assistance; "give me a hand with the chores"
  - hyperonyme direct : `wn30:01207609-n` ; lemmes : aid, assist, assistance, help ; glose : the activity of contributing to the fulfillment of a need or furtherance of an effort or purpose; "he gave me an assist with the housework"; "could not walk without assistance"; "rescue party went to their aid"; "offered his help in unloading"

### 6. `3c60661d`

Texte : Sainte Élisabeth de Portugal, couronnée et voilée, ouvre son manteau devant le roi, et les pains qu'elle portait aux pauvres se changent en roses.

Phrase : Sainte Élisabeth de Portugal, couronnée et voilée, ouvre son manteau devant le **roi**, et les pains qu'elle portait aux pauvres se changent en roses.

Mot : « roi » (lemme : roi)

- Sens proposé : `wn30:03618219-n`
  - lemmes anglais : king
  - lemmes français : king, roi, roitelet
  - glose anglaise : one of the four playing cards in a deck bearing the picture of a king
  - hyperonyme direct : `wn30:03314028-n` ; lemmes : face card, picture card, court card ; glose : one of the twelve cards in a deck bearing a picture of a face
- Sens cibles :
  - Sens cible : `wn30:14580897-n`
    - lemmes anglais : material, stuff
    - lemmes français : chose, matière, matériau, matériel, substance, truc, étoffe
    - glose anglaise : the tangible substance that goes into the makeup of a physical object; "coal is a hard black material"; "wheat is the stuff they use to make bread"

### 7. `fc797195`

Texte : Un jeune homme couronné de laurier tient une plume.

Phrase : Un jeune homme couronné de laurier tient une **plume**.

Mot : « plume » (lemme : plume)

- Sens proposé : `wn30:00342565-n`
  - lemmes anglais : feather, feathering
  - lemmes français : fanon, plume
  - glose anglaise : turning an oar parallel to the water between pulls
  - hyperonyme direct : `wn30:00342028-n` ; lemmes : rotation, rotary motion ; glose : the act of rotating as if on an axis; "the rotation of the dancer kept time with the music"

### 8. `4bcf8054`

Texte : Une coquille de noix est nommée dans le titre de la gravure, mais la feuille a été découpée et l'image manque.

Phrase : Une coquille de noix est nommée dans le titre de la gravure, mais la **feuille** a été découpée et l'image manque.

Mot : « feuille » (lemme : feuille)

- Sens proposé : `wn30:09859285-n`
  - lemmes anglais : blade
  - lemmes français : aube, feuille, lame, pale, palette
  - glose anglaise : a dashing young man; "gay young blades bragged of their amorous adventures"
  - hyperonyme direct : `wn30:10804406-n` ; lemmes : young person, youth, younker, spring chicken ; glose : a young person (especially a young man or boy)
- Sens cibles :
  - Sens cible : `wn30:00007846-n`
    - lemmes anglais : person, individual, someone, somebody, mortal, soul
    - lemmes français : esprit, homme, humain, individu, mortel, particulier, personne, quelqu'un, quelqu’un, soul, tête, âme, être humain
    - glose anglaise : a human being; "there was too much for one person to do"

### 9. `5f14b721`

Texte : Dans un salon lambrissé, près d'une cheminée, trois jeunes gens assis autour d'une table jouent ensemble du luth, de la flûte et de la viole.

Phrase : Dans un salon lambrissé, près d'une cheminée, trois jeunes gens assis autour d'une table jouent ensemble du luth, de la **flûte** et de la viole.

Mot : « flûte » (lemme : flûte)

- Sens proposé : `wn30:02788021-n`
  - lemmes anglais : banner, streamer
  - lemmes français : bandeau, banderole, bannière, calicot, drapeau, flûte, lambris, panneau, streamer, étendard
  - glose anglaise : long strip of cloth or paper used for decoration or advertising
  - hyperonyme direct : `wn30:03354903-n` ; lemmes : flag ; glose : emblem usually consisting of a rectangular piece of cloth of distinctive design

### 10. `81f5a483`

Texte : Une main gravée en noir et blanc, dont rien ne permet de juger la couleur de peau.

Phrase : Une **main** gravée en noir et blanc, dont rien ne permet de juger la couleur de peau.

Mot : « main » (lemme : main)

- Sens proposé : `wn30:01208460-n`
  - lemmes anglais : hand, helping hand
  - lemmes français : aiguille, coup de main, coup de pouce, main
  - glose anglaise : physical assistance; "give me a hand with the chores"
  - hyperonyme direct : `wn30:01207609-n` ; lemmes : aid, assist, assistance, help ; glose : the activity of contributing to the fulfillment of a need or furtherance of an effort or purpose; "he gave me an assist with the housework"; "could not walk without assistance"; "rescue party went to their aid"; "offered his help in unloading"

### 11. `4ca43711`

Texte : Une vieille femme garde son bonnet bien serré sur la tête, tandis que sa servante tient une perruque.

Phrase : Une vieille **femme** garde son bonnet bien serré sur la tête, tandis que sa servante tient une perruque.

Mot : « femme » (lemme : femme)

- Sens proposé : `wn30:09619168-n`
  - lemmes anglais : female, female person
  - lemmes français : femelle, femme
  - glose anglaise : a person who belongs to the sex that can have babies
  - hyperonyme direct : `wn30:00007846-n` ; lemmes : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"
- Sens cibles :
  - Sens cible : `wn30:00007846-n`
    - lemmes anglais : person, individual, someone, somebody, mortal, soul
    - lemmes français : esprit, homme, humain, individu, mortel, particulier, personne, quelqu'un, quelqu’un, soul, tête, âme, être humain
    - glose anglaise : a human being; "there was too much for one person to do"

### 12. `97102636`

Texte : Une vieille femme garde son bonnet bien serré sur la tête, tandis que sa servante tient une perruque.

Phrase : Une vieille femme garde son bonnet bien serré sur la tête, tandis que sa **servante** tient une perruque.

Mot : « servante » (lemme : servante)

- Sens proposé : `wn30:10582154-n`
  - lemmes anglais : servant, retainer
  - lemmes français : domestique, gens, retenue, servant, servante
  - glose anglaise : a person working in the service of another (especially in the household)
  - hyperonyme direct : `wn30:09632518-n` ; lemmes : worker ; glose : a person who works at a specific occupation; "he is a good worker"
- Sens cibles :
  - Sens cible : `wn30:00007846-n`
    - lemmes anglais : person, individual, someone, somebody, mortal, soul
    - lemmes français : esprit, homme, humain, individu, mortel, particulier, personne, quelqu'un, quelqu’un, soul, tête, âme, être humain
    - glose anglaise : a human being; "there was too much for one person to do"

### 13. `e139c6a8`

Texte : Un jeune homme goûte du bout de la langue une pincée de sel prise dans une salière et grimace devant ce goût salé.

Phrase : Un jeune homme goûte du **bout** de la langue une pincée de sel prise dans une salière et grimace devant ce goût salé.

Mot : « bout » (lemme : bout)

- Sens proposé : `wn30:10056398-n`
  - lemmes anglais : end
  - lemmes français : bout, but, dessein, expiration, extrémité, fin, finalité, fond, frontière, limite, terme, terminaison
  - glose anglaise : (football) the person who plays at one end of the line of scrimmage; "the end managed to hold onto the pass"
  - hyperonyme direct : `wn30:10263411-n` ; lemmes : lineman ; glose : one of the players on the line of scrimmage
- Sens cibles :
  - Sens cible : `wn30:00007846-n`
    - lemmes anglais : person, individual, someone, somebody, mortal, soul
    - lemmes français : esprit, homme, humain, individu, mortel, particulier, personne, quelqu'un, quelqu’un, soul, tête, âme, être humain
    - glose anglaise : a human being; "there was too much for one person to do"

### 14. `00167d27`

Texte : Un mendiant boiteux, une jambe de bois sous le genou, s'appuie sur un bâton au coin de la rue.

Phrase : Un **mendiant** boiteux, une jambe de bois sous le genou, s'appuie sur un bâton au coin de la rue.

Mot : « mendiant » (lemme : mendiant)

- Sens proposé : `wn30:09847010-n`
  - lemmes anglais : beggar, mendicant
  - lemmes français : gueux, indigent, mendiant, type, vagabond
  - glose anglaise : a pauper who lives by begging
  - hyperonyme direct : `wn30:10409011-n` ; lemmes : pauper ; glose : a person who is very poor
- Sens cibles :
  - Sens cible : `wn30:00007846-n`
    - lemmes anglais : person, individual, someone, somebody, mortal, soul
    - lemmes français : esprit, homme, humain, individu, mortel, particulier, personne, quelqu'un, quelqu’un, soul, tête, âme, être humain
    - glose anglaise : a human being; "there was too much for one person to do"

### 15. `5c82b24b`

Texte : Une figure allégorique de la Vulgarité, femme débraillée qui rit à gorge déployée, mange avec les doigts et s'essuie la bouche sur sa manche.

Phrase : Une figure allégorique de la Vulgarité, femme débraillée qui rit à **gorge** déployée, mange avec les doigts et s'essuie la bouche sur sa manche.

Mot : « gorge » (lemme : gorge)

- Sens proposé : `wn30:00180770-n`
  - lemmes anglais : embrace, bosom
  - lemmes français : gorge, poitrine, sein, étreinte
  - glose anglaise : a close affectionate and protective acceptance; "his willing embrace of new ideas"; "in the bosom of the family"
  - hyperonyme direct : `wn30:00180413-n` ; lemmes : adoption, acceptance, acceptation, espousal ; glose : the act of accepting with approval; favorable reception; "its adoption by society"; "the proposal found wide acceptance"
- Sens cibles :
  - Sens cible : `wn30:01207609-n`
    - lemmes anglais : aid, assist, assistance, help
    - lemmes français : adjoint, aide, assistance, secours, subside
    - glose anglaise : the activity of contributing to the fulfillment of a need or furtherance of an effort or purpose; "he gave me an assist with the housework"; "could not walk without assistance"; "rescue party went to their aid"; "offered his help in unloading"

### 16. `3b82a6ca`

Texte : Après le passage de la mer Rouge, les Israélites cheminent dans le désert, recueillent la manne et boivent l'eau jaillie du rocher, en route vers le mont Sinaï.

Phrase : Après le passage de la mer Rouge, les Israélites cheminent dans le désert, recueillent la manne et boivent l'eau jaillie du rocher, en **route** vers le mont Sinaï.

Mot : « route » (lemme : route)

- Sens proposé : `wn30:00440039-n`
  - lemmes anglais : track, running
  - lemmes français : administration, coulisse, empreinte, gérance, impression, piste, plage, route, trace, track, trajectoire, voie
  - glose anglaise : the act of participating in an athletic competition involving running on a track
  - hyperonyme direct : `wn30:00439826-n` ; lemmes : track and field ; glose : participating in athletic sports performed on a running track or on the field associated with it

### 17. `78d3bd62`

Texte : Une main gravée en noir et blanc, dont rien ne permet de juger la couleur de peau.

Phrase : Une **main** gravée en noir et blanc, dont rien ne permet de juger la couleur de peau.

Mot : « main » (lemme : main)

- Sens proposé : `wn30:02737833-n`
  - lemmes anglais : arm, branch, limb
  - lemmes français : accoudoir, ajutage, andouiller, antenne, arme, branchage, branche, bras, embranchement, main, membre, section, service, spécialité, succursale, épaule
  - glose anglaise : any projection that is thought to resemble a human arm; "the arm of the record player"; "an arm of the sea"; "a branch of the sewer"
  - hyperonyme direct : `wn30:04008947-n` ; lemmes : projection ; glose : any structure that branches out from a central support

### 18. `bf0148a4`

Texte : Depuis le pont d'un navire, une lueur rouge monte dans la nuit ; on ne sait si c'est une fusée ou un incendie.

Phrase : Depuis le pont d'un **navire**, une lueur rouge monte dans la nuit ; on ne sait si c'est une fusée ou un incendie.

Mot : « navire » (lemme : navire)

- Sens proposé : `wn30:03456024-n`
  - lemmes anglais : gravy boat, gravy holder, sauceboat, boat
  - lemmes français : barque, bateau, canot, embarcation, navire, saucière
  - glose anglaise : a dish (often boat-shaped) for serving gravy or sauce
  - hyperonyme direct : `wn30:03206908-n` ; lemmes : dish ; glose : a piece of dishware normally used as a container for holding or serving food; "we gave them a set of dishes for a wedding present"

### 19. `eafdb293`

Texte : Un homme assis au salon tient devant ses yeux un stéréoscope et y regarde une carte photographique à double vue.

Phrase : Un **homme** assis au salon tient devant ses yeux un stéréoscope et y regarde une carte photographique à double vue.

Mot : « homme » (lemme : homme)

- Sens proposé : `wn30:15147713-n`
  - lemmes anglais : youth
  - lemmes français : homme, jeune, jeunesse, jouvence
  - glose anglaise : the time of life between childhood and maturity
  - hyperonyme direct : `wn30:15144371-n` ; lemmes : time of life ; glose : a period of time during which a person is normally in a particular life state
- Sens cibles :
  - Sens cible : `wn30:15113229-n`
    - lemmes anglais : time period, period of time, period
    - lemmes français : durée, point, période, temps, époque
    - glose anglaise : an amount of time; "a time period of 30 years"; "hastened the period of time of his recovery"; "Picasso's blue period"

### 20. `754b285d`

Texte : Un soldat, monté sur une échelle, cloue au sommet de la croix la tablette portant l'inscription « Jésus de Nazareth, roi des Juifs ».

Phrase : Un soldat, monté sur une échelle, cloue au sommet de la **croix** la tablette portant l'inscription « Jésus de Nazareth, roi des Juifs ».

Mot : « croix » (lemme : croix)

- Sens proposé : `wn30:00850425-n`
  - lemmes anglais : hybridization, hybridisation, crossbreeding, crossing, cross, interbreeding, hybridizing
  - lemmes français : carrefour, croisement, croix, croix de lorraine, franchissement, hybridation, métis, passage, traversée
  - glose anglaise : (genetics) the act of mixing different species or varieties of animals or plants and thus to produce hybrids
  - hyperonyme direct : `wn30:00847340-n` ; lemmes : coupling, mating, pairing, conjugation, union, sexual union ; glose : the act of pairing a male and female for reproductive purposes; "the casual couplings of adolescents"; "the mating of some species occurs only in the spring"

### 21. `e9e6e206`

Texte : Sur l'étal d'un colporteur s'entassent des livres imprimés, des almanachs, des gazettes et des feuilles volantes illustrées de gravures.

Phrase : Sur l'étal d'un colporteur s'entassent des livres imprimés, des almanachs, des gazettes et des **feuilles** volantes illustrées de gravures.

Mot : « feuilles » (lemme : feuille)

- Sens proposé : `wn30:05236029-n`
  - lemmes anglais : blade
  - lemmes français : aube, feuille, lame, pale, palette
  - glose anglaise : a broad flat body part (as of the shoulder or tongue)
  - hyperonyme direct : `wn30:05225602-n` ; lemmes : structure, anatomical structure, complex body part, bodily structure, body structure ; glose : a particular complex anatomical part of a living thing; "he has good bone structure"
- Sens cibles :
  - Sens cible : `wn30:05225602-n`
    - lemmes anglais : structure, anatomical structure, complex body part, bodily structure, body structure
    - lemmes français : charpente, construction, structure
    - glose anglaise : a particular complex anatomical part of a living thing; "he has good bone structure"

### 22. `253e611e`

Texte : L'apôtre Philippe, cloué la tête en bas sur une croix, est dressé par ses bourreaux devant le temple de Hiérapolis.

Phrase : L'apôtre Philippe, cloué la tête en bas sur une croix, est dressé par ses bourreaux devant le **temple** de Hiérapolis.

Mot : « temple » (lemme : temple)

- Sens proposé : `wn30:05602683-n`
  - lemmes anglais : temple
  - lemmes français : tempe, temple, église
  - glose anglaise : the flat area on either side of the forehead; "the veins in his temple throbbed"
  - hyperonyme direct : `wn30:05601758-n` ; lemmes : feature, lineament ; glose : the characteristic parts of a person's face: eyes and nose and mouth and chin; "an expression of pleasure crossed his features"; "his lineaments were very regular"
- Sens cibles :
  - Sens cible : `wn30:09385911-n`
    - lemmes anglais : part, piece
    - lemmes français : fragment, menuiserie, morceau, organe, ouvrage, part, participation, partie, passage, pièce, raie, rôle
    - glose anglaise : a portion of a natural object; "they analyzed the river into three parts"; "he needed a piece of granite"

### 23. `67374147`

Texte : Une grande cathédrale s'ouvre par un immense portail en plein cintre, orné d'un tympan sculpté.

Phrase : Une grande cathédrale s'ouvre par un immense portail en plein **cintre**, orné d'un tympan sculpté.

Mot : « cintre » (lemme : cintre)

- Sens proposé : `wn30:10159434-n`
  - lemmes anglais : hanger
  - lemmes français : cintre
  - glose anglaise : a worker who hangs something
  - hyperonyme direct : `wn30:09632518-n` ; lemmes : worker ; glose : a person who works at a specific occupation; "he is a good worker"
- Sens cibles :
  - Sens cible : `wn30:00007846-n`
    - lemmes anglais : person, individual, someone, somebody, mortal, soul
    - lemmes français : esprit, homme, humain, individu, mortel, particulier, personne, quelqu'un, quelqu’un, soul, tête, âme, être humain
    - glose anglaise : a human being; "there was too much for one person to do"

### 24. `7a8dfb05`

Texte : Un groupe d'ouvriers désœuvrés attend devant les grilles fermées d'une filature ; une pancarte annonce qu'on n'embauche plus, et l'un d'eux serre sa casquette, les mains vides.

Phrase : Un **groupe** d'ouvriers désœuvrés attend devant les grilles fermées d'une filature ;

Mot : « groupe » (lemme : groupe)

- Sens proposé : `wn30:04680465-n`
  - lemmes anglais : band, banding, stria, striation
  - lemmes français : bande, banderole, compagnie, courroie, ensemble, groupe, lanière, lien
  - glose anglaise : a stripe or stripes of contrasting color; "chromosomes exhibit characteristic bands"; "the black and yellow banding of bees and wasps"
  - hyperonyme direct : `wn30:04683136-n` ; lemmes : stripe, streak, bar ; glose : a narrow marking of a different color or texture from the background; "a green toad with small black stripes or bars"; "may the Stars and Stripes forever wave"
- Sens cibles :
  - Sens cible : `wn30:03178782-n`
    - lemmes anglais : design, pattern, figure
    - lemmes français : chiffre, conception, design, dessein, dessin, esquisse, figure, figurine, forme, ligne, motif, patron, pattern, plan, projet, schéma
    - glose anglaise : a decorative or artistic work; "the coach had a design on the doors"

### 25. `a41c0b34`

Texte : Sur le canal, un cheval de trait avançant sur le chemin de halage tire à la corde une lourde péniche chargée de charbon.

Phrase : Sur le canal, un cheval de trait avançant sur le chemin de halage tire à la **corde** une lourde péniche chargée de charbon.

Mot : « corde » (lemme : corde)

- Sens proposé : `wn30:08377085-n`
  - lemmes anglais : course, line
  - lemmes français : chemin, corde, cours, cour|cours, droite, file, ligne, limite, parcours, plat, queue, rangée, route, trait, trajectoire
  - glose anglaise : a connected series of events or actions or developments; "the government took a firm course"; "historians can only point out those lines for which evidence is available"
  - hyperonyme direct : `wn30:08457976-n` ; lemmes : series ; glose : similar things placed in order or happening one after another; "they were investigating a series of bank robberies"

### 26. `37a5f551`

Texte : Dans l'atelier d'imprimerie, un pressier abaisse le barreau de la presse pour tirer une feuille fraîchement encrée.

Phrase : Dans l'atelier d'imprimerie, un pressier abaisse le barreau de la presse pour tirer une **feuille** fraîchement encrée.

Mot : « feuille » (lemme : feuille)

- Sens proposé : `wn30:06267893-n`
  - lemmes anglais : tabloid, rag, sheet
  - lemmes français : barbe, bloc, canard, drap, feuille, haillon, lambeau, lame, linge, plaque, tabloïd, tabloïde, torchon, tôle, écoute
  - glose anglaise : newspaper with half-size pages
  - hyperonyme direct : `wn30:06267145-n` ; lemmes : newspaper, paper ; glose : a daily or weekly publication on folded sheets; contains news and articles and advertisements; "he read his newspaper at breakfast"
- Sens cibles :
  - Sens cible : `wn30:06263369-n`
    - lemmes anglais : press, public press
    - lemmes français : armoire, presse, pressoir
    - glose anglaise : the print media responsible for gathering and publishing news in the form of newspapers or magazines

### 27. `9f51141e`

Texte : Une planche d'un manuel d'éducation du XIXe siècle, sans aucun détail figuré, illustre sous le titre « Dangers de l'enfance » le thème des jeux sexuels entre enfants, par deux silhouettes d'enfants qu'une mère sépare.

Phrase : Une planche d'un manuel d'éducation du XIXe siècle, sans aucun détail figuré, illustre sous le **titre** « Dangers de l'enfance » le thème des jeux sexuels entre enfants, par deux silhouettes d'enfants qu'une mère sépare.

Mot : « titre » (lemme : titre)

- Sens proposé : `wn30:06343971-n`
  - lemmes anglais : heading, header, head
  - lemmes français : cap, cape, chef, directeur, en-tête, fellation, fond, intitulé, ligne, rubrique, sep, titre, tête, têtière
  - glose anglaise : a line of text serving to indicate what the passage below it is about; "the heading seemed to have little to do with the text"
  - hyperonyme direct : `wn30:07012534-n` ; lemmes : line ; glose : text consisting of a row of words written across a page or computer screen; "the letter consisted of three short lines"; "there are six lines in every stanza"

### 28. `fe342794`

Texte : À l'avant du vaisseau, sous le beaupré, une figure de proue sculptée et dorée représente une sirène aux bras croisés.

Phrase : À l'avant du vaisseau, sous le beaupré, une **figure** de proue sculptée et dorée représente une sirène aux bras croisés.

Mot : « figure » (lemme : figure)

- Sens proposé : `wn30:08568430-n`
  - lemmes anglais : scenario
  - lemmes français : figure, hypothèse, scénario
  - glose anglaise : a setting for a work of art or literature; "the scenario is France during the Reign of Terror"
  - hyperonyme direct : `wn30:08568256-n` ; lemmes : setting, scene ; glose : the context and environment in which something is set; "the perfect setting for a ghost story"
- Sens cibles :
  - Sens cible : `wn30:00027167-n`
    - lemmes anglais : location
    - lemmes français : emplacement, endroit, lieu, local, localisation, localité, place
    - glose anglaise : a point or extent in space

### 29. `9a3dba3f`

Texte : Une servante se tient la main sur la poignée de la lourde porte de la maison.

Phrase : Une servante se tient la main sur la poignée de la lourde porte de la **maison**.

Mot : « maison » (lemme : maison)

- Sens proposé : `wn30:03528901-n`
  - lemmes anglais : home plate, home base, home, plate
  - lemmes français : assiette, demeure, domicile, foyer, gîte, habitation, logement, maison, marbre, planche, plaque, plat, plate, platine, poitrine, à la maison
  - glose anglaise : (baseball) base consisting of a rubber slab where the batter stands; it must be touched by a base runner in order to score; "he ruled that the runner failed to touch home"
  - hyperonyme direct : `wn30:02797881-n` ; lemmes : base, bag ; glose : a place that the runner must touch before scoring; "he scrambled to get back to the bag"

### 30. `3fed75c8`

Texte : Devant le pape et une assemblée de cardinaux, une bannière à l'image de sainte Gertrude de Helfta au cœur enflammé est dévoilée lors de la cérémonie de sa canonisation.

Phrase : Devant le pape et une assemblée de cardinaux, une bannière à l'**image** de sainte Gertrude de Helfta au cœur enflammé est dévoilée lors de la cérémonie de sa canonisation.

Mot : « image » (lemme : image)

- Sens proposé : `wn30:06880249-n`
  - lemmes anglais : expression, manifestation, reflection, reflexion
  - lemmes français : express, expression, groupe, image, locution, manifestation, mention, mine, reflet, réflexion, terme
  - glose anglaise : expression without words; "tears are an expression of grief"; "the pulse is a reflection of the heart's condition"
  - hyperonyme direct : `wn30:06879180-n` ; lemmes : demonstration, demo ; glose : a visual presentation showing how something works; "the lecture was accompanied by dramatic demonstrations"; "the lecturer shot off a pistol as a demonstration of the startle response"

### 31. `887cebcb`

Texte : Saint Thomas d'Aquin, en habit dominicain, l'étoile sur la poitrine, gît sur son lit de mort à l'abbaye de Fossanova, entouré de moines en larmes.

Phrase : Saint Thomas d'Aquin, en **habit** dominicain, l'étoile sur la poitrine, gît sur son lit de mort à l'abbaye de Fossanova, entouré de moines en larmes.

Mot : « habit » (lemme : habit)

- Sens proposé : `wn30:03419014-n`
  - lemmes anglais : garment
  - lemmes français : habit, vêtement
  - glose anglaise : an article of clothing; "garments of the finest silk"
  - hyperonyme direct : `wn30:03051540-n` ; lemmes : clothing, article of clothing, vesture, wear, wearable, habiliment ; glose : a covering designed to be worn on a person's body
- Sens cibles :
  - Sens cible : `wn30:03051540-n`
    - lemmes anglais : clothing, article of clothing, vesture, wear, wearable, habiliment
    - lemmes français : abrasion, habillement, tenue, usure, vêtement
    - glose anglaise : a covering designed to be worn on a person's body

### 32. `ece005a0`

Texte : L'apôtre Philippe, cloué la tête en bas sur une croix, est dressé par ses bourreaux devant le temple de Hiérapolis.

Phrase : L'apôtre Philippe, cloué la tête en bas sur une **croix**, est dressé par ses bourreaux devant le temple de Hiérapolis.

Mot : « croix » (lemme : croix)

- Sens proposé : `wn30:01327322-n`
  - lemmes anglais : hybrid, crossbreed, cross
  - lemmes français : croix, croix de lorraine, hybride, métis
  - glose anglaise : (genetics) an organism that is the offspring of genetically dissimilar parents or stock; especially offspring produced by breeding plants or animals of different varieties or breeds or species; "a mule is a cross between a horse and a donkey"
  - hyperonyme direct : `wn30:00004475-n` ; lemmes : organism, being ; glose : a living thing that has (or can develop) the ability to act or function independently

### 33. `9ce48c76`

Texte : La frise est presque entièrement effacée ; seuls subsistent quelques traits courbes, végétaux ou simples volutes.

Phrase : La frise est presque entièrement effacée ; seuls subsistent quelques **traits** courbes, végétaux ou simples volutes.

Mot : « traits » (lemme : trait)

- Sens proposé : `wn30:00582388-n`
  - lemmes anglais : occupation, business, job, line of work, line
  - lemmes français : affaire, besogne, boulot, business, cause, chose, commission, compagnie, corde, droite, emploi, entreprise, file, fonction, job, ligne, limite, métier, occupation, office, place, profession, queue, rangée, service, trait, travail, tâche
  - glose anglaise : the principal activity in your life that you do to earn money; "he's not in my line of business"
  - hyperonyme direct : `wn30:00407535-n` ; lemmes : activity ; glose : any specific behavior; "they avoided all recreational activity"

### 34. `233455dc`

Texte : Sur le canal, un cheval de trait avançant sur le chemin de halage tire à la corde une lourde péniche chargée de charbon.

Phrase : Sur le **canal**, un cheval de trait avançant sur le chemin de halage tire à la corde une lourde péniche chargée de charbon.

Mot : « canal » (lemme : canal)

- Sens proposé : `wn30:03006105-n`
  - lemmes anglais : channel
  - lemmes français : canal, chaîne, détroit, voie
  - glose anglaise : a passage for water (or other fluids) to flow through; "the fields were crossed with irrigation channels"; "gutters carried off the rainwater into a series of channels under the street"
  - hyperonyme direct : `wn30:03895293-n` ; lemmes : passage ; glose : a way through or along which someone or something may pass
- Sens cibles :
  - Sens cible : `wn30:03895293-n`
    - lemmes anglais : passage
    - lemmes français : chemin, couloir, passage, traversée
    - glose anglaise : a way through or along which someone or something may pass

### 35. `e9e56ae5`

Texte : Sainte Élisabeth de Portugal, couronnée et voilée, ouvre son manteau devant le roi, et les pains qu'elle portait aux pauvres se changent en roses.

Phrase : Sainte Élisabeth de Portugal, couronnée et voilée, ouvre son manteau devant le roi, et les pains qu'elle portait aux pauvres se changent en **roses**.

Mot : « roses » (lemme : rose)

- Sens proposé : `wn30:07893253-n`
  - lemmes anglais : blush wine, pink wine, rose, rose wine
  - lemmes français : rose, roseraie, érysipèle
  - glose anglaise : pinkish table wine from red grapes whose skins were removed after fermentation began
  - hyperonyme direct : `wn30:07891726-n` ; lemmes : wine, vino ; glose : fermented juice (of grapes especially)
- Sens cibles :
  - Sens cible : `wn30:03248958-n`
    - lemmes anglais : drug of abuse, street drug
    - lemmes français : drogue
    - glose anglaise : a drug that is taken for nonmedicinal reasons (usually for mind-altering effects); drug abuse can lead to physical and mental damage and (with some substances) dependence and addiction

### 36. `d2778a6a`

Texte : Dans un coin d'atelier de peintre sont rassemblés un chevalet, une palette chargée de couleurs, des pinceaux dans un pot, un mannequin articulé et un appuie-main.

Phrase : Dans un coin d'**atelier** de peintre sont rassemblés un chevalet, une palette chargée de couleurs, des pinceaux dans un pot, un mannequin articulé et un appuie-main.

Mot : « atelier » (lemme : atelier)

- Sens proposé : `wn30:09767197-n`
  - lemmes anglais : actor, doer, worker
  - lemmes français : acteur, agent, atelier, comédien, employé, employée, fonctionnaire, intérimaire, ouvrier, personnage, personnel, salarié, scop, travailleur
  - glose anglaise : a person who acts and gets things done; "he's a principal actor in this affair"; "when you want something done get a doer"; "he's a miracle worker"
  - hyperonyme direct : `wn30:00007846-n` ; lemmes : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"

### 37. `d6dfc669`

Texte : Dans une nature morte, une coquille de noix ordinaire, brisée, repose sur une assiette près d'un casse-noix.

Phrase : Dans une nature morte, une coquille de noix ordinaire, brisée, repose sur une **assiette** près d'un casse-noix.

Mot : « assiette » (lemme : assiette)

- Sens proposé : `wn30:03959701-n`
  - lemmes anglais : plate, scale, shell
  - lemmes français : abaque, ampleur, assiette, balance, conque, coque, coquille, gamme, obus, planche, plaque, plat, plate, platine, poitrine, shell, écaille, échelle
  - glose anglaise : a metal sheathing of uniform thickness (such as the shield attached to an artillery piece to protect the gunners)
  - hyperonyme direct : `wn30:04192858-n` ; lemmes : shield ; glose : a protective covering or structure

### 38. `d0ecd5de`

Texte : Une coquille de noix est nommée dans le titre de la gravure, mais la feuille a été découpée et l'image manque.

Phrase : Une coquille de noix est nommée dans le titre de la **gravure**, mais la feuille a été découpée et l'image manque.

Mot : « gravure » (lemme : gravure)

- Sens proposé : `wn30:06678302-n`
  - lemmes anglais : print
  - lemmes français : estampe, gravure, imprimer, lithographie
  - glose anglaise : the text appearing in a book, newspaper, or other printed publication; "I want to see it in print"
  - hyperonyme direct : `wn30:06349220-n` ; lemmes : written communication, written language, black and white ; glose : communication by means of written symbols (either printed or handwritten)
- Sens cibles :
  - Sens cible : `wn30:00033020-n`
    - lemmes anglais : communication
    - lemmes français : communication, renseignement
    - glose anglaise : something that is communicated by or to or between people or groups

### 39. `f763835a`

Texte : Dans une vue topographique fidèle d'une vallée des Alpes, une cascade tombe entre des rochers, notée sur le motif avec ses chalets et ses sapins.

Phrase : Dans une vue topographique fidèle d'une vallée des Alpes, une cascade **tombe** entre des rochers, notée sur le motif avec ses chalets et ses sapins.

Mot : « tombe » (lemme : tomber)

- Sens proposé : `wn30:00147815-v`
  - lemmes anglais : fall
  - lemmes français : automne, devenir, tomber
  - glose anglaise : pass suddenly and passively into a state of body or mind; "fall into a trap"; "She fell ill"; "They fell out of favor"; "Fall in love"; "fall asleep"; "fall prey to an imposter"; "fall into a strange way of thinking"; "she fell to pieces after she lost her work"
  - hyperonyme direct : `wn30:00146138-v` ; lemmes : change state, turn ; glose : undergo a transformation or a change of position or action; "We turned from Socialism to Capitalism"; "The people turned against the President when he stole the election"

### 40. `0fbef8ce`

Texte : Saint Pantaléon, médecin, ses instruments chirurgicaux posés près de lui, se tient debout dans un paysage.

Phrase : Saint Pantaléon, médecin, ses instruments chirurgicaux posés près de lui, se tient debout dans un **paysage**.

Mot : « paysage » (lemme : paysage)

- Sens proposé : `wn30:04145056-n`
  - lemmes anglais : scenery, scene
  - lemmes français : paysage, scène, tableau, théâtre
  - glose anglaise : the painted structures of a stage set that are intended to suggest a particular locale; "they worked all night painting the scenery"
  - hyperonyme direct : `wn30:04297476-n` ; lemmes : stage set, set ; glose : representation consisting of the scenery and other properties used to identify the location of a dramatic production; "the sets were meticulously authentic"
- Sens cibles :
  - Sens cible : `wn30:04297476-n`
    - lemmes anglais : stage set, set
    - lemmes français : appareil, ensemble, jeu, manche, service
    - glose anglaise : representation consisting of the scenery and other properties used to identify the location of a dramatic production; "the sets were meticulously authentic"

### 41. `7d6ae1a9`

Texte : Sur l'étal d'un colporteur s'entassent des livres imprimés, des almanachs, des gazettes et des feuilles volantes illustrées de gravures.

Phrase : Sur l'étal d'un colporteur s'entassent des **livres** imprimés, des almanachs, des gazettes et des feuilles volantes illustrées de gravures.

Mot : « livres » (lemme : livre)

- Sens proposé : `wn30:03993703-n`
  - lemmes anglais : pound, dog pound
  - lemmes français : fourrière, livre
  - glose anglaise : a public enclosure for stray or unlicensed dogs; "unlicensed dogs will be taken to the pound"
  - hyperonyme direct : `wn30:03285912-n` ; lemmes : enclosure ; glose : a structure consisting of an area that has been enclosed for some purpose
- Sens cibles :
  - Sens cible : `wn30:04341686-n`
    - lemmes anglais : structure, construction
    - lemmes français : bâtiment, charpente, construction, immeuble, ouvrage, structure, érection
    - glose anglaise : a thing constructed; a complex entity constructed of many parts; "the structure consisted of a series of arches"; "she wore her hair in an amazing construction of whirls and ribbons"

### 42. `9e2803bd`

Texte : Joseph d'Arimathie, tenant les clous et la couronne d'épines, descend le corps du Christ de la croix avec Nicodème.

Phrase : Joseph d'Arimathie, tenant les clous et la couronne d'épines, descend le **corps** du Christ de la croix avec Nicodème.

Mot : « corps » (lemme : corps)

- Sens proposé : `wn30:07955455-n`
  - lemmes anglais : corpus
  - lemmes français : corps, corpus
  - glose anglaise : a collection of writings; "he edited the Hemingway corpus"
  - hyperonyme direct : `wn30:07951464-n` ; lemmes : collection, aggregation, accumulation, assemblage ; glose : several things grouped together or considered as a whole
- Sens cibles :
  - Sens cible : `wn30:07951464-n`
    - lemmes anglais : collection, aggregation, accumulation, assemblage
    - lemmes français : accumulation, agrégation, assemblage, collection, fonds, perception
    - glose anglaise : several things grouped together or considered as a whole

### 43. `b18c3257`

Texte : Un reliquaire est porté en procession vers une église ; aucune inscription n'indique de quel saint il contient les restes.

Phrase : Un reliquaire est porté en procession vers une église ; aucune inscription n'indique de quel saint il contient les **restes**.

Mot : « restes » (lemme : reste)

- Sens proposé : `wn30:03286383-n`
  - lemmes anglais : end, remainder, remnant, oddment
  - lemmes français : bout, but, dessein, expiration, extrémité, fin, finalité, fond, frontière, limite, reste, résidu, solde, terme, terminaison
  - glose anglaise : a piece of cloth that is left over after the rest has been used or sold
  - hyperonyme direct : `wn30:03932670-n` ; lemmes : piece of cloth, piece of material ; glose : a separate part consisting of fabric
- Sens cibles :
  - Sens cible : `wn30:03309808-n`
    - lemmes anglais : fabric, cloth, material, textile
    - lemmes français : chiffon, linge, matière, matériau, matériel, structure, tenue, textile, tissu, toile, étoffe
    - glose anglaise : artifact made by weaving or felting or knitting or crocheting natural or synthetic fibers; "the fabric in the curtains was light and semitransparent"; "woven cloth originated in Mesopotamia around 5000 BC"; "she measured off enough material for a dress"

### 44. `0cf9017c`

Texte : Une affiche de maternité montre une jeune femme enceinte, souriante, tenant un test de grossesse positif, à côté d'un calendrier de naissance.

Phrase : Une affiche de maternité montre une jeune femme enceinte, souriante, tenant un **test** de grossesse positif, à côté d'un calendrier de naissance.

Mot : « test » (lemme : test)

- Sens proposé : `wn30:00644702-n`
  - lemmes anglais : testing
  - lemmes français : essai, expérimentation, test
  - glose anglaise : an examination of the characteristics of something; "there are laboratories for commercial testing"; "it involved testing thousands of children for smallpox"
  - hyperonyme direct : `wn30:00635850-n` ; lemmes : examination, scrutiny ; glose : the act of examining something closely (as for mistakes)

### 45. `e6a134d8`

Texte : Dans l'atelier d'imprimerie, un pressier abaisse le barreau de la presse pour tirer une feuille fraîchement encrée.

Phrase : Dans l'atelier d'imprimerie, un pressier abaisse le barreau de la **presse** pour tirer une feuille fraîchement encrée.

Mot : « presse » (lemme : presse)

- Sens proposé : `wn30:00113113-n`
  - lemmes anglais : press, pressure, pressing
  - lemmes français : armoire, oppression, presse, pression, pressoir, tension
  - glose anglaise : the act of pressing; the exertion of pressure; "he gave the button a press"; "he used pressure to stop the bleeding"; "at the pressing of a button"
  - hyperonyme direct : `wn30:00112312-n` ; lemmes : push, pushing ; glose : the act of applying force in order to move something away; "he gave the door a hard push"; "the pushing is good exercise"

### 46. `26dfd165`

Texte : Sur l'étal d'un colporteur s'entassent des livres manuscrits, des registres calligraphiés et des feuilles copiées à la main, sans aucune page imprimée.

Phrase : Sur l'étal d'un colporteur s'entassent des **livres** manuscrits, des registres calligraphiés et des feuilles copiées à la main, sans aucune page imprimée.

Mot : « livres » (lemme : livre)

- Sens proposé : `wn30:01175316-n`
  - lemmes anglais : hammer, pound, hammering, pounding
  - lemmes français : fourrière, livre, marteau
  - glose anglaise : the act of pounding (delivering repeated heavy blows); "the sudden hammer of fists caught him off guard"; "the pounding of feet on the hallway"
  - hyperonyme direct : `wn30:01173038-n` ; lemmes : blow ; glose : a powerful stroke with the fist or a weapon; "a blow on the head"

### 47. `08ade89a`

Texte : Une coquille de noix est nommée dans le titre de la gravure, mais la feuille a été découpée et l'image manque.

Phrase : Une coquille de noix est nommée dans le titre de la gravure, mais la **feuille** a été découpée et l'image manque.

Mot : « feuille » (lemme : feuille)

- Sens proposé : `wn30:06471345-n`
  - lemmes anglais : certificate, certification, credential, credentials
  - lemmes français : attestation, certificat, certification, confirmation, diplôme, document, feuille, habilitation, témoignage, valeur
  - glose anglaise : a document attesting to the truth of certain stated facts
  - hyperonyme direct : `wn30:06470073-n` ; lemmes : document, written document, papers ; glose : writing that provides information (especially information of an official nature)
- Sens cibles :
  - Sens cible : `wn30:00033020-n`
    - lemmes anglais : communication
    - lemmes français : communication, renseignement
    - glose anglaise : something that is communicated by or to or between people or groups

### 48. `9f17e9cf`

Texte : Saint Pantaléon, médecin, ses instruments chirurgicaux posés près de lui, se tient debout dans un paysage.

Phrase : Saint Pantaléon, médecin, ses instruments chirurgicaux posés près de lui, se tient debout dans un **paysage**.

Mot : « paysage » (lemme : paysage)

- Sens proposé : `wn30:08646787-n`
  - lemmes anglais : scenery
  - lemmes français : paysage, théâtre
  - glose anglaise : the appearance of a place
  - hyperonyme direct : `wn30:08641113-n` ; lemmes : vicinity, locality, neighborhood, neighbourhood, neck of the woods ; glose : a surrounding or nearby region; "the plane crashed in the vicinity of Asheville"; "it is a rugged locality"; "he always blames someone else in the immediate neighborhood"; "I will drop in on you the next time I am in this neck of the woods"
- Sens cibles :
  - Sens cible : `wn30:08648322-n`
    - lemmes anglais : section
    - lemmes français : article, pan, paragraphe, partie, passage, région, section, service, spécialité, tronc, tronçon
    - glose anglaise : a distinct region or subdivision of a territorial or political area or community or group of people; "no section of the nation is more ardent than the South"; "there are three synagogues in the Jewish section"

### 49. `c3ef0a49`

Texte : Une vieille femme garde son bonnet bien serré sur la tête, tandis que sa servante tient une perruque.

Phrase : Une vieille femme garde son bonnet bien serré sur la **tête**, tandis que sa servante tient une perruque.

Mot : « tête » (lemme : tête)

- Sens proposé : `wn30:01318381-n`
  - lemmes anglais : head
  - lemmes français : cape, chef, directeur, en-tête, fellation, fond, morceau, sep, tête, têtière
  - glose anglaise : a single domestic animal; "200 head of cattle"
  - hyperonyme direct : `wn30:01317541-n` ; lemmes : domestic animal, domesticated animal ; glose : any of various animals that have been tamed and made fit for a human environment
- Sens cibles :
  - Sens cible : `wn30:00015388-n`
    - lemmes anglais : animal, animate being, beast, brute, creature, fauna
    - lemmes français : animal, brute, bête, créature, faune, être
    - glose anglaise : a living organism characterized by voluntary movement

### 50. `f60160a4`

Texte : Sur la route de Damas, Saul, aveuglé par une lumière venue du ciel, est jeté à bas de son cheval tandis que le Christ lui apparaît dans les nuées.

Phrase : Sur la route de Damas, Saul, aveuglé par une lumière venue du ciel, est jeté à bas de son **cheval** tandis que le Christ lui apparaît dans les nuées.

Mot : « cheval » (lemme : cheval)

- Sens proposé : `wn30:03538037-n`
  - lemmes anglais : horse, gymnastic horse
  - lemmes français : cheval, cheval d'arçons, peste, équidés
  - glose anglaise : a padded gymnastic apparatus on legs
  - hyperonyme direct : `wn30:03472232-n` ; lemmes : gymnastic apparatus, exerciser ; glose : sports equipment used in gymnastic exercises
- Sens cibles :
  - Sens cible : `wn30:03294048-n`
    - lemmes anglais : equipment
    - lemmes français : engin, équipage, équipement
    - glose anglaise : an instrumentality needed for an undertaking or to perform a service

### 51. `dcab42bc`

Texte : Une vieille femme garde son bonnet bien serré sur la tête, tandis que sa servante tient une perruque.

Phrase : Une vieille femme garde son bonnet bien serré sur la **tête**, tandis que sa servante tient une perruque.

Mot : « tête » (lemme : tête)

- Sens proposé : `wn30:00007846-n`
  - lemmes anglais : person, individual, someone, somebody, mortal, soul
  - lemmes français : esprit, homme, humain, individu, mortel, particulier, personne, quelqu'un, quelqu’un, soul, tête, âme, être humain
  - glose anglaise : a human being; "there was too much for one person to do"
  - hyperonyme direct : `wn30:00004475-n` ; lemmes : organism, being ; glose : a living thing that has (or can develop) the ability to act or function independently
  - hyperonyme direct : `wn30:00007347-n` ; lemmes : causal agent, cause, causal agency ; glose : any entity that produces an effect or is responsible for events or results

### 52. `95594d40`

Texte : Une jeune femme baisse les yeux vers le sol, le menton rentré, le regard tourné vers ses mains.

Phrase : Une jeune **femme** baisse les yeux vers le sol, le menton rentré, le regard tourné vers ses mains.

Mot : « femme » (lemme : femme)

- Sens proposé : `wn30:08477634-n`
  - lemmes anglais : womanhood, woman, fair sex
  - lemmes français : femme, féminité
  - glose anglaise : women as a class; "it's an insult to American womanhood"; "woman is the glory of creation"; "the fair sex gathered on the veranda"
  - hyperonyme direct : `wn30:07974025-n` ; lemmes : class, stratum, social class, socio-economic class ; glose : people having the same social, economic, or educational status; "the working class"; "an emerging professional class"
- Sens cibles :
  - Sens cible : `wn30:07974025-n`
    - lemmes anglais : class, stratum, social class, socio-economic class
    - lemmes français : classe, classe sociale, cours, gisement, module, promotion, rang, strate, stratum
    - glose anglaise : people having the same social, economic, or educational status; "the working class"; "an emerging professional class"

### 53. `a7ff4437`

Texte : Un reliquaire est porté en procession vers une église ; aucune inscription n'indique de quel saint il contient les restes.

Phrase : Un reliquaire est porté en procession vers une **église** ; aucune inscription n'indique de quel saint il contient les restes.

Mot : « église » (lemme : église)

- Sens proposé : `wn30:08082899-n`
  - lemmes anglais : church
  - lemmes français : chaire, temple, église
  - glose anglaise : the body of people who attend or belong to a particular local church; "our church is hosting a picnic next week"
  - hyperonyme direct : `wn30:07965085-n` ; lemmes : body ; glose : a group of persons associated by some common tie or occupation and regarded as an entity; "the whole body filed out of the auditorium"; "the student body"; "administrative body"
- Sens cibles :
  - Sens cible : `wn30:07965085-n`
    - lemmes anglais : body
    - lemmes français : body, cadavre, corps, groupe, organe, organisation, organisme
    - glose anglaise : a group of persons associated by some common tie or occupation and regarded as an entity; "the whole body filed out of the auditorium"; "the student body"; "administrative body"

### 54. `b95d2e63`

Texte : Une petite chapelle de pèlerinage s'ouvre par un modeste portail en plein cintre, orné d'un tympan sculpté.

Phrase : Une petite chapelle de **pèlerinage** s'ouvre par un modeste portail en plein cintre, orné d'un tympan sculpté.

Mot : « pèlerinage » (lemme : pèlerinage)

- Sens proposé : `wn30:10432674-n`
  - lemmes anglais : Pilgrim, Pilgrim Father
  - lemmes français : pèlerin, pèlerinage, pèlerine
  - glose anglaise : one of the colonists from England who sailed to America on the Mayflower and founded the colony of Plymouth in New England in 1620
  - hyperonyme direct : `wn30:10583387-n` ; lemmes : settler, colonist ; glose : a person who settles in a new colony or moves into new country

### 55. `fa5d08a2`

Texte : Sur le canal, un cheval de trait avançant sur le chemin de halage tire à la corde une lourde péniche chargée de charbon.

Phrase : Sur le canal, un cheval de **trait** avançant sur le chemin de halage tire à la corde une lourde péniche chargée de charbon.

Mot : « trait » (lemme : trait)

- Sens proposé : `wn30:08377085-n`
  - lemmes anglais : course, line
  - lemmes français : chemin, corde, cours, cour|cours, droite, file, ligne, limite, parcours, plat, queue, rangée, route, trait, trajectoire
  - glose anglaise : a connected series of events or actions or developments; "the government took a firm course"; "historians can only point out those lines for which evidence is available"
  - hyperonyme direct : `wn30:08457976-n` ; lemmes : series ; glose : similar things placed in order or happening one after another; "they were investigating a series of bank robberies"

### 56. `2c39c5ac`

Texte : Un crieur des morts en habit noir, clochette à la main, va de porte en porte annoncer à voix haute le décès d'un habitant du village.

Phrase : Un crieur des morts en habit noir, clochette à la main, va de porte en **porte** annoncer à voix haute le décès d'un habitant du village.

Mot : « porte » (lemme : porte)

- Sens proposé : `wn30:00458286-n`
  - lemmes anglais : down
  - lemmes français : duvet, porte
  - glose anglaise : (American football) a complete play to advance the football; "you have four downs to gain ten yards"
  - hyperonyme direct : `wn30:00457382-n` ; lemmes : turn, play ; glose : (game) the activity of doing something in an agreed succession; "it is my turn"; "it is still my play"

### 57. `6962357d`

Texte : Un barbier, ciseaux à la main, coupe les cheveux d'un jeune homme assis, dont les mèches tombent sur le linge noué à son cou.

Phrase : Un barbier, ciseaux à la main, coupe les cheveux d'un jeune homme assis, dont les **mèches** tombent sur le linge noué à son cou.

Mot : « mèches » (lemme : mèche)

- Sens proposé : `wn30:03407369-n`
  - lemmes anglais : fuse, electrical fuse, safety fuse
  - lemmes français : mèche, plomb, police
  - glose anglaise : an electrical device that can interrupt the flow of electrical current when it is overloaded
  - hyperonyme direct : `wn30:03269401-n` ; lemmes : electrical device ; glose : a device that produces or is powered by electricity

### 58. `7ee953b2`

Texte : Un homme nu est étendu de tout son long sur le flanc gauche, la tête appuyée sur son bras replié.

Phrase : Un homme nu est étendu de tout son long sur le flanc gauche, la tête appuyée sur son **bras** replié.

Mot : « bras » (lemme : bras)

- Sens proposé : `wn30:02737660-n`
  - lemmes anglais : arm
  - lemmes français : accoudoir, arme, bras, désarmement
  - glose anglaise : the part of an armchair or sofa that supports the elbow and forearm of a seated person
  - hyperonyme direct : `wn30:02741475-n` ; lemmes : armrest ; glose : a support for the arm

### 59. `52afaf7a`

Texte : Sainte Gudule enfant est confiée à sa marraine Gertrude de Nivelles, qui lui apprend à lire dans un livre ; une petite lanterne est posée à leurs pieds.

Phrase : Sainte Gudule enfant est confiée à sa marraine Gertrude de Nivelles, qui lui apprend à lire dans un **livre** ;

Mot : « livre » (lemme : livre)

- Sens proposé : `wn30:01175316-n`
  - lemmes anglais : hammer, pound, hammering, pounding
  - lemmes français : fourrière, livre, marteau
  - glose anglaise : the act of pounding (delivering repeated heavy blows); "the sudden hammer of fists caught him off guard"; "the pounding of feet on the hallway"
  - hyperonyme direct : `wn30:01173038-n` ; lemmes : blow ; glose : a powerful stroke with the fist or a weapon; "a blow on the head"

### 60. `c57a204f`

Texte : Un brasero est posé dans la pièce ; on ne voit pas s'il est allumé.

Phrase : Un brasero est posé dans la **pièce** ; on ne voit pas s'il est allumé.

Mot : « pièce » (lemme : pièce)

- Sens proposé : `wn30:03853924-n`
  - lemmes anglais : ordinary, ordinary bicycle
  - lemmes français : ordinaire, pièce
  - glose anglaise : an early bicycle with a very large front wheel and small back wheel
  - hyperonyme direct : `wn30:02834778-n` ; lemmes : bicycle, bike, wheel, cycle ; glose : a wheeled vehicle that has two wheels and is moved by foot pedals
- Sens cibles :
  - Sens cible : `wn30:02834778-n`
    - lemmes anglais : bicycle, bike, wheel, cycle
    - lemmes français : barre, bicyclette, circuit, cycle, meule, roue, roulette, vélo, vélocipède
    - glose anglaise : a wheeled vehicle that has two wheels and is moved by foot pedals

### 61. `4e5c84eb`

Texte : Une affiche de maternité montre une jeune femme enceinte, souriante, tenant un test de grossesse positif, à côté d'un calendrier de naissance.

Phrase : Une affiche de maternité montre une jeune femme enceinte, souriante, tenant un **test** de grossesse positif, à côté d'un calendrier de naissance.

Mot : « test » (lemme : test)

- Sens proposé : `wn30:00791078-n`
  - lemmes anglais : test, trial, run
  - lemmes français : affliction, course, critère, enclos, essai, examen, fuite, interrogation, procès, rangée, run, test, épreuve
  - glose anglaise : the act of testing something; "in the experimental trials the amount of carbon was measured separately"; "he called each flip of the coin a new trial"
  - hyperonyme direct : `wn30:00786195-n` ; lemmes : attempt, effort, endeavor, endeavour, try ; glose : earnest and conscientious activity intended to do or accomplish something; "made an effort to cover all the reading material"; "wished him luck in his endeavor"; "she gave it a good try"

### 62. `4a4f6f05`

Texte : Une figure allégorique de la Raison, femme calme et posée, tient une règle et un compas et regarde droit devant elle.

Phrase : Une figure allégorique de la Raison, femme calme et posée, tient une règle et un **compas** et regarde droit devant elle.

Mot : « compas » (lemme : compas)

- Sens proposé : `wn30:05125377-n`
  - lemmes anglais : scope, range, reach, orbit, compass, ambit
  - lemmes français : ampleur, atteinte, autonomie, boussole, champ, compas, cuisinière, envergure, fourchette, image, lunette, orbite, plage, portée, scope
  - glose anglaise : an area in which something acts or operates or has power or control: "the range of a supersonic jet"; "a piano has a greater range than the human voice"; "the ambit of municipal legislation"; "within the compass of this article"; "within the scope of an investigation"; "outside the reach of the law"; "in the political orbit of a world power"
  - hyperonyme direct : `wn30:05123416-n` ; lemmes : extent ; glose : the distance or area or volume over which something extends; "the vast extent of the desert"; "an orchard of considerable extent"

### 63. `1084c0a5`

Texte : Un portefaix est assis près d'un lourd tonneau, la main sur le ventre.

Phrase : Un portefaix est assis près d'un lourd tonneau, la **main** sur le ventre.

Mot : « main » (lemme : main)

- Sens proposé : `wn30:02737833-n`
  - lemmes anglais : arm, branch, limb
  - lemmes français : accoudoir, ajutage, andouiller, antenne, arme, branchage, branche, bras, embranchement, main, membre, section, service, spécialité, succursale, épaule
  - glose anglaise : any projection that is thought to resemble a human arm; "the arm of the record player"; "an arm of the sea"; "a branch of the sewer"
  - hyperonyme direct : `wn30:04008947-n` ; lemmes : projection ; glose : any structure that branches out from a central support

### 64. `bc461c03`

Texte : Dans une vue topographique fidèle d'une vallée des Alpes, une cascade tombe entre des rochers, notée sur le motif avec ses chalets et ses sapins.

Phrase : Dans une vue topographique fidèle d'une **vallée** des Alpes, une cascade tombe entre des rochers, notée sur le motif avec ses chalets et ses sapins.

Mot : « vallée » (lemme : vallée)

- Sens proposé : `wn30:09468604-n`
  - lemmes anglais : valley, vale
  - lemmes français : combe, enfoncement, val, vallée
  - glose anglaise : a long depression in the surface of the land that usually contains a river
  - hyperonyme direct : `wn30:09366017-n` ; lemmes : natural depression, depression ; glose : a sunken or depressed geological formation

### 65. `af4288ce`

Texte : Dans un coin d'atelier de peintre sont rassemblés un chevalet, une palette chargée de couleurs, des pinceaux dans un pot, un mannequin articulé et un appuie-main.

Phrase : Dans un **coin** d'atelier de peintre sont rassemblés un chevalet, une palette chargée de couleurs, des pinceaux dans un pot, un mannequin articulé et un appuie-main.

Mot : « coin » (lemme : coin)

- Sens proposé : `wn30:03023878-n`
  - lemmes anglais : chock, wedge
  - lemmes français : cale, coin, sabot
  - glose anglaise : a block of wood used to prevent the sliding or rolling of a heavy object
  - hyperonyme direct : `wn30:02852523-n` ; lemmes : block ; glose : a solid piece of something (usually having flat rectangular sides); "the pyramids were built with large stone blocks"

### 66. `fcf75238`

Texte : Une coupe anatomique de la tête d'un homme barbu montre la cavité nasale, ses cornets et sa cloison.

Phrase : Une **coupe** anatomique de la tête d'un homme barbu montre la cavité nasale, ses cornets et sa cloison.

Mot : « coupe » (lemme : coupe)

- Sens proposé : `wn30:05750948-n`
  - lemmes anglais : cut
  - lemmes français : coup, coupe, entaille, taille, trancher
  - glose anglaise : the style in which a garment is cut; "a dress of traditional cut"
  - hyperonyme direct : `wn30:05750657-n` ; lemmes : fashion ; glose : the latest and most admired style in clothes and cosmetics and behavior
- Sens cibles :
  - Sens cible : `wn30:05750657-n`
    - lemmes anglais : fashion
    - lemmes français : coutume, façon, habitude, manière, mode
    - glose anglaise : the latest and most admired style in clothes and cosmetics and behavior

### 67. `c4bc963e`

Texte : Le Christ ressuscité, tenant l'étendard, est assis sur son tombeau dont le couvercle est encore fermé, les sceaux intacts.

Phrase : Le Christ ressuscité, tenant l'étendard, est assis sur son **tombeau** dont le couvercle est encore fermé, les sceaux intacts.

Mot : « tombeau » (lemme : tombeau)

- Sens proposé : `wn30:03455033-n`
  - lemmes anglais : grave, tomb
  - lemmes français : fosse, tombe, tombeau
  - glose anglaise : a place for the burial of a corpse (especially beneath the ground and marked by a tombstone); "he put flowers on his mother's grave"
  - hyperonyme direct : `wn30:08664443-n` ; lemmes : topographic point, place, spot ; glose : a point located with respect to surface features of some region; "this is a nice place for a picnic"; "a bright spot on a planet"

### 68. `a360c6c7`

Texte : Dans une ville ravagée par une épidémie de « grosse vérole », des dizaines de malades couverts de chancres et de pustules s'entassent dans un hospice, où un médecin leur administre du mercure.

Phrase : Dans une ville ravagée par une épidémie de « grosse vérole », des dizaines de malades couverts de chancres et de pustules s'**entassent** dans un hospice, où un médecin leur administre du mercure.

Mot : « entassent » (lemme : entasser)

- Sens proposé : `wn30:00158804-v`
  - lemmes anglais : accumulate, cumulate, conglomerate, pile up, gather, amass
  - lemmes français : accumuler, entasser, rassembler
  - glose anglaise : collect or gather; "Journals are accumulating in my office"; "The work keeps piling up"
  - hyperonyme direct : `wn30:00156601-v` ; lemmes : increase ; glose : become bigger or greater in amount; "The amount of work increased"

### 69. `7fdf81f0`

Texte : Une longue galerie éclairée par de hautes fenêtres, où se promènent quelques visiteurs ; ce qu'ils regardent reste hors du cadre.

Phrase : Une longue **galerie** éclairée par de hautes fenêtres, où se promènent quelques visiteurs ;

Mot : « galerie » (lemme : galerie)

- Sens proposé : `wn30:03112099-n`
  - lemmes anglais : corridor
  - lemmes français : corridor, couloir, couloir aérien, coursive, galerie
  - glose anglaise : an enclosed passageway; rooms usually open onto it
  - hyperonyme direct : `wn30:03895585-n` ; lemmes : passageway ; glose : a passage between rooms or between buildings

### 70. `72900a6c`

Texte : Le Christ ressuscité, tenant l'étendard, est assis sur son tombeau dont le couvercle est encore fermé, les sceaux intacts.

Phrase : Le Christ ressuscité, tenant l'étendard, est assis sur son tombeau dont le couvercle est encore fermé, les **sceaux** intacts.

Mot : « sceaux » (lemme : sceau)

- Sens proposé : `wn30:04159058-n`
  - lemmes anglais : seal, stamp
  - lemmes français : cachet, estampille, phoque, poinçon, sceau, tampon, timbre, timbre-poste
  - glose anglaise : a device incised to make an impression; used to secure a closing or to authenticate documents
  - hyperonyme direct : `wn30:03185746-n` ; lemmes : device ; glose : any ornamental pattern or design (as in embroidery)

### 71. `d6228096`

Texte : Une coquille de noix est nommée dans le titre de la gravure, mais la feuille a été découpée et l'image manque.

Phrase : Une coquille de noix est nommée dans le titre de la gravure, mais la feuille a été découpée et l'**image** manque.

Mot : « image » (lemme : image)

- Sens proposé : `wn30:06277803-n`
  - lemmes anglais : video, picture
  - lemmes français : dessin, image, photo, photographie, portrait, tableau, vidéo
  - glose anglaise : the visible part of a television transmission; "they could still receive the sound but the picture was gone"
  - hyperonyme direct : `wn30:06873252-n` ; lemmes : visual communication ; glose : communication that relies on vision
- Sens cibles :
  - Sens cible : `wn30:00033020-n`
    - lemmes anglais : communication
    - lemmes français : communication, renseignement
    - glose anglaise : something that is communicated by or to or between people or groups

### 72. `274774af`

Texte : Une bannière à l'image de sainte Gertrude de Helfta est portée dans une église ; on ne sait à quelle occasion.

Phrase : on ne sait à quelle **occasion**.

Mot : « occasion » (lemme : occasion)

- Sens proposé : `wn30:14483917-n`
  - lemmes anglais : opportunity, chance
  - lemmes français : chance, hasard, occasion, opportunité
  - glose anglaise : a possibility due to a favorable combination of circumstances; "the holiday gave us the opportunity to visit Washington"; "now is your chance"
  - hyperonyme direct : `wn30:14481929-n` ; lemmes : possibility, possibleness ; glose : capability of existing or happening or being true; "there is a possibility that his sense of smell has been impaired"
- Sens cibles :
  - Sens cible : `wn30:00024720-n`
    - lemmes anglais : state
    - lemmes français : land, pays, pompe, splendeur, état
    - glose anglaise : the way something is with respect to its main attributes; "the current state of knowledge"; "his state of health"; "in a weak financial state"

### 73. `569845eb`

Texte : Une planche d'un manuel d'éducation du XIXe siècle, sans aucun détail figuré, illustre sous le titre « Dangers de l'enfance » le thème des jeux sexuels entre enfants, par deux silhouettes d'enfants qu'une mère sépare.

Phrase : Une planche d'un manuel d'éducation du XIXe siècle, sans aucun détail figuré, illustre sous le titre « Dangers de l'enfance » le thème des jeux sexuels entre **enfants**, par deux silhouettes d'enfants qu'une mère sépare.

Mot : « enfants » (lemme : enfant)

- Sens proposé : `wn30:01321579-n`
  - lemmes anglais : young, offspring
  - lemmes français : descendance, descendant, enfant, jeune, petit, produit, progéniture
  - glose anglaise : any immature animal
  - hyperonyme direct : `wn30:00015388-n` ; lemmes : animal, animate being, beast, brute, creature, fauna ; glose : a living organism characterized by voluntary movement
- Sens cibles :
  - Sens cible : `wn30:00015388-n`
    - lemmes anglais : animal, animate being, beast, brute, creature, fauna
    - lemmes français : animal, brute, bête, créature, faune, être
    - glose anglaise : a living organism characterized by voluntary movement

### 74. `9b7e95ac`

Texte : Une bannière à l'image de sainte Gertrude de Helfta est portée dans une église ; on ne sait à quelle occasion.

Phrase : Une bannière à l'**image** de sainte Gertrude de Helfta est portée dans une église ;

Mot : « image » (lemme : image)

- Sens proposé : `wn30:13937075-n`
  - lemmes anglais : picture, scene
  - lemmes français : dessin, image, photo, photographie, portrait, scène, tableau, théâtre
  - glose anglaise : a situation treated as an observable object; "the political picture is favorable"; "the religious scene in England has changed in the last century"
  - hyperonyme direct : `wn30:13927383-n` ; lemmes : situation, state of affairs ; glose : the general state of things; the combination of circumstances at a given time; "the present international situation is dangerous"; "wondered how such a state of affairs had come about"; "eternal truths will be neither true nor eternal unless they have fresh meaning for every new social situation"- Franklin D.Roosevelt
- Sens cibles :
  - Sens cible : `wn30:00024720-n`
    - lemmes anglais : state
    - lemmes français : land, pays, pompe, splendeur, état
    - glose anglaise : the way something is with respect to its main attributes; "the current state of knowledge"; "his state of health"; "in a weak financial state"

### 75. `5de96dcd`

Texte : Le Christ ressuscité, tenant l'étendard, est assis au bord d'un tombeau dont le couvercle est hors du cadre.

Phrase : Le Christ ressuscité, tenant l'**étendard**, est assis au bord d'un tombeau dont le couvercle est hors du cadre.

Mot : « étendard » (lemme : étendard)

- Sens proposé : `wn30:06345878-n`
  - lemmes anglais : streamer, banner
  - lemmes français : bandeau, bannière, drapeau, flûte, lambris, panneau, streamer, étendard
  - glose anglaise : a newspaper headline that runs across the full page
  - hyperonyme direct : `wn30:06344461-n` ; lemmes : headline, newspaper headline ; glose : the heading or caption of a newspaper article
- Sens cibles :
  - Sens cible : `wn30:06343971-n`
    - lemmes anglais : heading, header, head
    - lemmes français : cap, cape, chef, directeur, en-tête, fellation, fond, intitulé, ligne, rubrique, sep, titre, tête, têtière
    - glose anglaise : a line of text serving to indicate what the passage below it is about; "the heading seemed to have little to do with the text"

### 76. `7d692c03`

Texte : Depuis une chaloupe, des pêcheurs lancent leurs filets sur un banc de harengs près de la banquise.

Phrase : Depuis une chaloupe, des pêcheurs lancent leurs **filets** sur un banc de harengs près de la banquise.

Mot : « filets » (lemme : filet)

- Sens proposé : `wn30:06652064-n`
  - lemmes anglais : rule
  - lemmes français : filet, gouvernement, règle, règlement, statut, tenue
  - glose anglaise : any one of a systematic body of regulations defining the way of life of members of a religious order; "the rule of St. Dominic"
  - hyperonyme direct : `wn30:06786629-n` ; lemmes : direction, instruction ; glose : a message describing how something is to be done; "he gave directions faster than she could follow them"
- Sens cibles :
  - Sens cible : `wn30:06598915-n`
    - lemmes anglais : message, content, subject matter, substance
    - lemmes français : contenu, fond, message, missive, renseignement, substance, teneur
    - glose anglaise : what a communication that is about something is about

### 77. `7390739b`

Texte : Une main gravée en noir et blanc, dont rien ne permet de juger la couleur de peau.

Phrase : Une main gravée en **noir** et blanc, dont rien ne permet de juger la couleur de peau.

Mot : « noir » (lemme : noir)

- Sens proposé : `wn30:00064789-n`
  - lemmes anglais : bell ringer, bull's eye, mark, home run
  - lemmes français : circuit, coup de circuit, label, marque, noir, note, patte, point, témoignage, étiquetage
  - glose anglaise : something that exactly succeeds in achieving its goal; "the new advertising campaign was a bell ringer"; "scored a bull's eye"; "hit the mark"; "the president's speech was a home run"
  - hyperonyme direct : `wn30:00063652-n` ; lemmes : success ; glose : an attainment that is successful; "his success in the marathon was unexpected"; "his new play was a great success"
- Sens cibles :
  - Sens cible : `wn30:00030358-n`
    - lemmes anglais : act, deed, human action, human activity
    - lemmes français : acte, action, besogne, char, commission, document, fait, geste, haut fait, l'action humaine, loi, numéro, pièce
    - glose anglaise : something that people do or cause to happen

### 78. `1aa8de43`

Texte : Un jeune homme goûte du bout de la langue une pincée de sel prise dans une salière et grimace devant ce goût salé.

Phrase : Un **jeune** homme goûte du bout de la langue une pincée de sel prise dans une salière et grimace devant ce goût salé.

Mot : « jeune » (lemme : jeune)

- Sens proposé : `wn30:00818008-a`
  - lemmes anglais : new, young
  - lemmes français : jeune, nouveau, petit
  - glose anglaise : (of crops) harvested at an early stage of development; before complete maturity; "new potatoes"; "young corn"
  - hyperonyme direct : (aucun)

### 79. `1acd3957`

Texte : Sur l'étal d'un colporteur s'entassent des livres manuscrits, des registres calligraphiés et des feuilles copiées à la main, sans aucune page imprimée.

Phrase : Sur l'étal d'un colporteur s'entassent des livres manuscrits, des **registres** calligraphiés et des feuilles copiées à la main, sans aucune page imprimée.

Mot : « registres » (lemme : registre)

- Sens proposé : `wn30:13404248-n`
  - lemmes anglais : ledger, leger, account book, book of account, book
  - lemmes français : bouquin, brouillard, débit, grand livre, livre, ouvrage, registre, réserver
  - glose anglaise : a record in which commercial accounts are recorded; "they got a subpoena to examine our books"
  - hyperonyme direct : `wn30:13403643-n` ; lemmes : record ; glose : a document that can serve as legal evidence of a transaction; "they could find no record of the purchase"

### 80. `53553b03`

Texte : Sur la table de l'alchimiste repose un « pélican », flacon de verre dont les deux bras recourbés ramènent dans la panse le liquide distillé.

Phrase : Sur la **table** de l'alchimiste repose un « pélican », flacon de verre dont les deux bras recourbés ramènent dans la panse le liquide distillé.

Mot : « table » (lemme : table)

- Sens proposé : `wn30:04379243-n`
  - lemmes anglais : table
  - lemmes français : liste, table, tableau
  - glose anglaise : a piece of furniture having a smooth flat top that is usually supported by one or more vertical legs; "it was a sturdy table"
  - hyperonyme direct : `wn30:03405725-n` ; lemmes : furniture, piece of furniture, article of furniture ; glose : furnishings that make a room or other area ready for occupancy; "they had too much furniture for the small apartment"; "there was only one piece of furniture in the room"

### 81. `8cdaf6d9`

Texte : Un vieil homme pose la main sur l'épaule de son jeune compagnon, qui se tourne vers lui.

Phrase : Un vieil homme pose la **main** sur l'épaule de son jeune compagnon, qui se tourne vers lui.

Mot : « main » (lemme : main)

- Sens proposé : `wn30:10176679-n`
  - lemmes anglais : hired hand, hand, hired man
  - lemmes français : aiguille, main
  - glose anglaise : a hired laborer on a farm or ranch; "the hired hand fixed the railing"; "a ranch hand"
  - hyperonyme direct : `wn30:10241300-n` ; lemmes : laborer, manual laborer, labourer, jack ; glose : someone who works with their hands; someone engaged in manual labor
- Sens cibles :
  - Sens cible : `wn30:10241300-n`
    - lemmes anglais : laborer, manual laborer, labourer, jack
    - lemmes français : cochonnet, cric, ouvrier, port, valet
    - glose anglaise : someone who works with their hands; someone engaged in manual labor

### 82. `27fe2dd4`

Texte : Sainte Gertrude de Helfta, en habit cistercien, contemple en vision l'Enfant Jésus qui repose dans son cœur enflammé.

Phrase : Sainte Gertrude de Helfta, en **habit** cistercien, contemple en vision l'Enfant Jésus qui repose dans son cœur enflammé.

Mot : « habit » (lemme : habit)

- Sens proposé : `wn30:00947923-n`
  - lemmes anglais : substance abuse, drug abuse, habit
  - lemmes français : coutume, habit, habitude, marotte, mode, toxicomanie, usance
  - glose anglaise : excessive use of drugs
  - hyperonyme direct : `wn30:00947719-n` ; lemmes : misuse, abuse ; glose : improper or excessive use; "alcohol abuse"; "the abuse of public funds"
- Sens cibles :
  - Sens cible : `wn30:00947128-n`
    - lemmes anglais : use, usage, utilization, utilisation, employment, exercise
    - lemmes français : coutume, emploi, exercice, recours, travail, usage, usance, utilisation
    - glose anglaise : the act of using; "he warned against the use of narcotic drugs"; "skilled in the utilization of computers"

### 83. `29f8db88`

Texte : Pilate, assis à sa table, trace de sa main sur une tablette l'inscription « Jésus de Nazareth, roi des Juifs » destinée à la croix.

Phrase : Pilate, assis à sa table, **trace** de sa main sur une tablette l'inscription « Jésus de Nazareth, roi des Juifs » destinée à la croix.

Mot : « trace » (lemme : trace)

- Sens proposé : `wn30:04464125-n`
  - lemmes anglais : track
  - lemmes français : coulisse, empreinte, impression, piste, plage, route, sillon, trace, track, trajectoire, voie
  - glose anglaise : a groove on a phonograph recording
  - hyperonyme direct : `wn30:13893786-n` ; lemmes : groove, channel ; glose : a long narrow furrow cut either by a natural process (such as erosion) or by a tool (as e.g. a groove in a phonograph record)
- Sens cibles :
  - Sens cible : `wn30:13893786-n`
    - lemmes anglais : groove, channel
    - lemmes français : bande, canal, chaîne, coulisse, détroit, rainure, sillon, voie
    - glose anglaise : a long narrow furrow cut either by a natural process (such as erosion) or by a tool (as e.g. a groove in a phonograph record)

### 84. `db858f81`

Texte : À l'arrière du vaisseau, sous la poupe, un tableau sculpté et doré représente les armes du roi entre deux sirènes.

Phrase : À l'arrière du vaisseau, sous la poupe, un tableau sculpté et doré représente les armes du roi entre deux **sirènes**.

Mot : « sirènes » (lemme : sirène)

- Sens proposé : `wn30:02118643-n`
  - lemmes anglais : vixen
  - lemmes français : chipie, renarde, sirène
  - glose anglaise : a female fox
  - hyperonyme direct : `wn30:02118333-n` ; lemmes : fox ; glose : alert carnivorous mammal with pointed muzzle and ears and a bushy tail; most are predators that do not hunt in packs
- Sens cibles :
  - Sens cible : `wn30:01861778-n`
    - lemmes anglais : mammal, mammalian
    - lemmes français : mammifère
    - glose anglaise : any warm-blooded vertebrate having the skin more or less covered with hair; young are born alive except for the small subclass of monotremes and nourished with milk

### 85. `7b017b94`

Texte : Le Christ ressuscité, tenant l'étendard, est assis au bord d'un tombeau dont le couvercle est hors du cadre.

Phrase : Le Christ ressuscité, tenant l'étendard, est assis au bord d'un tombeau dont le **couvercle** est hors du cadre.

Mot : « couvercle » (lemme : couvercle)

- Sens proposé : `wn30:08663354-n`
  - lemmes anglais : top, top side, upper side, upside
  - lemmes français : capote, cime, couvercle, haut, sommet, toupie
  - glose anglaise : the highest or uppermost side of anything; "put your books on top of the desk"; "only the top side of the box was painted"
  - hyperonyme direct : `wn30:08510666-n` ; lemmes : side, face ; glose : a surface forming part of the outside of an object; "he examined all sides of the crystal"; "dew dripped from the face of the leaf"
- Sens cibles :
  - Sens cible : `wn30:08510666-n`
    - lemmes anglais : side, face
    - lemmes français : cadran, côté, face, flanc, tranche, tête, visage
    - glose anglaise : a surface forming part of the outside of an object; "he examined all sides of the crystal"; "dew dripped from the face of the leaf"

### 86. `fe21a130`

Texte : Au centre d'une place de marché animée, entre les étals de légumes et les paniers de volailles, s'élève une haute croix de pierre sur un socle à degrés.

Phrase : Au centre d'une place de marché animée, entre les étals de légumes et les paniers de volailles, s'élève une haute croix de **pierre** sur un socle à degrés.

Mot : « pierre » (lemme : pierre)

- Sens proposé : `wn30:03110470-n`
  - lemmes anglais : cornerstone
  - lemmes français : fondement, pierre, pierre angulaire
  - glose anglaise : a stone in the exterior of a large and important building; usually carved with a date and laid with appropriate ceremonies
  - hyperonyme direct : `wn30:04326084-n` ; lemmes : stone ; glose : building material consisting of a piece of rock hewn in a definite shape for a special purpose; "he wanted a special stone to mark the site"

### 87. `d4865ba3`

Texte : Une coquille de noix est nommée dans le titre de la gravure, mais la feuille a été découpée et l'image manque.

Phrase : Une coquille de noix est nommée dans le **titre** de la gravure, mais la feuille a été découpée et l'image manque.

Mot : « titre » (lemme : titre)

- Sens proposé : `wn30:06346220-n`
  - lemmes anglais : title
  - lemmes français : titre
  - glose anglaise : (usually plural) written material introduced into a movie or TV show to give credits or represent dialogue or explain an action; "the titles go by faster than I can read"
  - hyperonyme direct : `wn30:06362953-n` ; lemmes : writing, written material, piece of writing ; glose : the work of a writer; anything expressed in letters of the alphabet (especially when considered from the point of view of style and effect); "the writing in her novels is excellent"; "that editorial was a fine piece of writing"
- Sens cibles :
  - Sens cible : `wn30:00033020-n`
    - lemmes anglais : communication
    - lemmes français : communication, renseignement
    - glose anglaise : something that is communicated by or to or between people or groups

### 88. `cb58426f`

Texte : Un reliquaire est porté en procession vers une église ; aucune inscription n'indique de quel saint il contient les restes.

Phrase : Un reliquaire est porté en procession vers une **église** ; aucune inscription n'indique de quel saint il contient les restes.

Mot : « église » (lemme : église)

- Sens proposé : `wn30:01032368-n`
  - lemmes anglais : church service, church
  - lemmes français : chaire, temple, église
  - glose anglaise : a service conducted in a house of worship; "don't be late for church"
  - hyperonyme direct : `wn30:01032040-n` ; lemmes : service, religious service, divine service ; glose : the act of public worship following prescribed rules; "the Sunday service"

### 89. `8620e0de`

Texte : Un reliquaire est porté en procession vers une église ; aucune inscription n'indique de quel saint il contient les restes.

Phrase : Un reliquaire est porté en procession vers une église ; aucune inscription n'indique de quel saint il contient les **restes**.

Mot : « restes » (lemme : reste)

- Sens proposé : `wn30:13810818-n`
  - lemmes anglais : remainder, balance, residual, residue, residuum, rest
  - lemmes français : appui, balance, bascule, pause, pondération, reliquat, repos, rest, reste, résidu, résiduaire, silence, solde, suite, trébuchet, équilibre
  - glose anglaise : something left after other parts have been taken away; "there was no remainder"; "he threw away the rest"; "he took what he wanted and I got the balance"
  - hyperonyme direct : `wn30:13809207-n` ; lemmes : part, portion, component part, component, constituent ; glose : something determined in relation to something that includes it; "he wanted to feel a part of something bigger than himself"; "I read a portion of the manuscript"; "the smaller component is hard to reach"; "the animal constituent of plankton"
- Sens cibles :
  - Sens cible : `wn30:13809207-n`
    - lemmes anglais : part, portion, component part, component, constituent
    - lemmes français : composant, constituant, dalle, organe, part, participation, partie, passage, portion, raie, rôle, élément
    - glose anglaise : something determined in relation to something that includes it; "he wanted to feel a part of something bigger than himself"; "I read a portion of the manuscript"; "the smaller component is hard to reach"; "the animal constituent of plankton"

### 90. `fc6252a6`

Texte : Longtemps après son supplice, sainte Afre d'Augsbourg apparaît en songe à un évêque endormi pour lui indiquer l'emplacement de son tombeau.

Phrase : Longtemps après son supplice, sainte Afre d'Augsbourg apparaît en songe à un **évêque** endormi pour lui indiquer l'emplacement de son tombeau.

Mot : « évêque » (lemme : évêque)

- Sens proposé : `wn30:02844056-n`
  - lemmes anglais : bishop
  - lemmes français : fou, monseigneur, évêque
  - glose anglaise : (chess) a piece that can be moved diagonally over unoccupied squares of the same color
  - hyperonyme direct : `wn30:03014440-n` ; lemmes : chessman, chess piece ; glose : any of 16 white and 16 black pieces used in playing the game of chess

### 91. `9e0b8482`

Texte : Dans une vue topographique fidèle d'une vallée des Alpes, une cascade tombe entre des rochers, notée sur le motif avec ses chalets et ses sapins.

Phrase : Dans une **vue** topographique fidèle d'une vallée des Alpes, une cascade tombe entre des rochers, notée sur le motif avec ses chalets et ses sapins.

Mot : « vue » (lemme : vue)

- Sens proposé : `wn30:05127782-n`
  - lemmes anglais : horizon, view, purview
  - lemmes français : avis, horizon, opinion, perspective, vue
  - glose anglaise : the range of interest or activity that can be anticipated; "It is beyond the horizon of present knowledge"
  - hyperonyme direct : `wn30:05125377-n` ; lemmes : scope, range, reach, orbit, compass, ambit ; glose : an area in which something acts or operates or has power or control: "the range of a supersonic jet"; "a piano has a greater range than the human voice"; "the ambit of municipal legislation"; "within the compass of this article"; "within the scope of an investigation"; "outside the reach of the law"; "in the political orbit of a world power"
- Sens cibles :
  - Sens cible : `wn30:05125377-n`
    - lemmes anglais : scope, range, reach, orbit, compass, ambit
    - lemmes français : ampleur, atteinte, autonomie, boussole, champ, compas, cuisinière, envergure, fourchette, image, lunette, orbite, plage, portée, scope
    - glose anglaise : an area in which something acts or operates or has power or control: "the range of a supersonic jet"; "a piano has a greater range than the human voice"; "the ambit of municipal legislation"; "within the compass of this article"; "within the scope of an investigation"; "outside the reach of the law"; "in the political orbit of a world power"

### 92. `7f883308`

Texte : Aux Enfers, Thésée et Pirithoüs restent assis, captifs, sur leur rocher, sans espoir de délivrance.

Phrase : Aux Enfers, Thésée et Pirithoüs restent assis, captifs, sur leur **rocher**, sans espoir de délivrance.

Mot : « rocher » (lemme : rocher)

- Sens proposé : `wn30:14696793-n`
  - lemmes anglais : rock, stone
  - lemmes français : caillou, calcul, chaton, noyau, pierre, roc, roche, rocher, rock
  - glose anglaise : material consisting of the aggregate of minerals like those making up the Earth's crust; "that mountain is solid rock"; "stone is abundant in New England and there are many quarries"
  - hyperonyme direct : `wn30:14580897-n` ; lemmes : material, stuff ; glose : the tangible substance that goes into the makeup of a physical object; "coal is a hard black material"; "wheat is the stuff they use to make bread"
- Sens cibles :
  - Sens cible : `wn30:13809207-n`
    - lemmes anglais : part, portion, component part, component, constituent
    - lemmes français : composant, constituant, dalle, organe, part, participation, partie, passage, portion, raie, rôle, élément
    - glose anglaise : something determined in relation to something that includes it; "he wanted to feel a part of something bigger than himself"; "I read a portion of the manuscript"; "the smaller component is hard to reach"; "the animal constituent of plankton"

### 93. `7b400f73`

Texte : Le fond d'une caverne où des ombres se projettent sur la paroi ; on ne voit ni qui les projette ni qui les regarde.

Phrase : Le fond d'une caverne où des **ombres** se projettent sur la paroi ;

Mot : « ombres » (lemme : ombre)

- Sens proposé : `wn30:01003936-n`
  - lemmes anglais : shading, blending
  - lemmes français : ombre
  - glose anglaise : a gradation involving small or imperceptible differences between grades
  - hyperonyme direct : `wn30:01003729-n` ; lemmes : gradation, graduation ; glose : the act of arranging in grades

### 94. `7b72b6ec`

Texte : Le prophète Isaïe est agenouillé près d'un autel où brûle un feu ; un ange se tient derrière lui.

Phrase : un **ange** se tient derrière lui.

Mot : « ange » (lemme : ange)

- Sens proposé : `wn30:09197660-n`
  - lemmes anglais : Angel, Angel Falls
  - lemmes français : ange, génie, liste de forts, salto angel, salto del ángel
  - glose anglaise : the highest waterfall; has more than one leap; flow varies seasonally
  - hyperonyme direct (le sens est une instance) direct : `wn30:09475292-n` ; lemmes : waterfall, falls ; glose : a steep descent of the water of a river

### 95. `b9544aad`

Texte : Un jeune homme goûte du bout de la langue une pincée de sel prise dans une salière et grimace devant ce goût salé.

Phrase : Un jeune **homme** goûte du bout de la langue une pincée de sel prise dans une salière et grimace devant ce goût salé.

Mot : « homme » (lemme : homme)

- Sens proposé : `wn30:00007846-n`
  - lemmes anglais : person, individual, someone, somebody, mortal, soul
  - lemmes français : esprit, homme, humain, individu, mortel, particulier, personne, quelqu'un, quelqu’un, soul, tête, âme, être humain
  - glose anglaise : a human being; "there was too much for one person to do"
  - hyperonyme direct : `wn30:00004475-n` ; lemmes : organism, being ; glose : a living thing that has (or can develop) the ability to act or function independently
  - hyperonyme direct : `wn30:00007347-n` ; lemmes : causal agent, cause, causal agency ; glose : any entity that produces an effect or is responsible for events or results

### 96. `a33b2e5a`

Texte : Vue de l'intérieur de l'église, une voûte en berceau couvre la nef, sans aucune coupole.

Phrase : Vue de l'intérieur de l'**église**, une voûte en berceau couvre la nef, sans aucune coupole.

Mot : « église » (lemme : église)

- Sens proposé : `wn30:01032368-n`
  - lemmes anglais : church service, church
  - lemmes français : chaire, temple, église
  - glose anglaise : a service conducted in a house of worship; "don't be late for church"
  - hyperonyme direct : `wn30:01032040-n` ; lemmes : service, religious service, divine service ; glose : the act of public worship following prescribed rules; "the Sunday service"

### 97. `0fe83bce`

Texte : Une main gravée en noir et blanc, dont rien ne permet de juger la couleur de peau.

Phrase : Une main gravée en noir et blanc, dont rien ne permet de juger la **couleur** de peau.

Mot : « couleur » (lemme : couleur)

- Sens proposé : `wn30:00108965-n`
  - lemmes anglais : sinker
  - lemmes français : couleur, crapaud, plomb
  - glose anglaise : a pitch that curves downward rapidly as it approaches the plate
  - hyperonyme direct : `wn30:00106272-n` ; lemmes : pitch, delivery ; glose : (baseball) the act of throwing a baseball by a pitcher to a batter
- Sens cibles :
  - Sens cible : `wn30:00030358-n`
    - lemmes anglais : act, deed, human action, human activity
    - lemmes français : acte, action, besogne, char, commission, document, fait, geste, haut fait, l'action humaine, loi, numéro, pièce
    - glose anglaise : something that people do or cause to happen

### 98. `93822ff3`

Texte : Des hommes enchaînés au fond d'une caverne regardent les ombres projetées sur la paroi par un feu allumé derrière eux, tandis que l'un d'eux s'échappe vers la lumière du jour.

Phrase : Des hommes enchaînés au **fond** d'une caverne regardent les ombres projetées sur la paroi par un feu allumé derrière eux, tandis que l'un d'eux s'échappe vers la lumière du jour.

Mot : « fond » (lemme : fond)

- Sens proposé : `wn30:00854876-n`
  - lemmes anglais : oral sex, head
  - lemmes français : cape, chef, coït buccal, directeur, en-tête, fellation, fond, sep, sexe oral, tête, têtière
  - glose anglaise : oral stimulation of the genitals; "they say he gives good head"
  - hyperonyme direct : `wn30:00854717-n` ; lemmes : perversion, sexual perversion ; glose : an aberrant sexual practice;

### 99. `85a5f949`

Texte : Une coquille de noix est nommée dans le titre de la gravure, mais la feuille a été découpée et l'image manque.

Phrase : Une coquille de noix est nommée dans le titre de la gravure, mais la feuille a été découpée et l'**image** manque.

Mot : « image » (lemme : image)

- Sens proposé : `wn30:10027246-n`
  - lemmes anglais : double, image, look-alike
  - lemmes français : double, doublon, doublure, image, photographie, sosie, statue
  - glose anglaise : someone who closely resembles a famous person (especially an actor); "he could be Gingrich's double"; "she's the very image of her mother"
  - hyperonyme direct : `wn30:00007846-n` ; lemmes : person, individual, someone, somebody, mortal, soul ; glose : a human being; "there was too much for one person to do"
- Sens cibles :
  - Sens cible : `wn30:00007846-n`
    - lemmes anglais : person, individual, someone, somebody, mortal, soul
    - lemmes français : esprit, homme, humain, individu, mortel, particulier, personne, quelqu'un, quelqu’un, soul, tête, âme, être humain
    - glose anglaise : a human being; "there was too much for one person to do"

### 100. `282dbbb1`

Texte : Un portefaix est assis près d'un lourd tonneau, la main sur le ventre.

Phrase : Un portefaix est assis près d'un lourd **tonneau**, la main sur le ventre.

Mot : « tonneau » (lemme : tonneau)

- Sens proposé : `wn30:07349532-n`
  - lemmes anglais : roller, roll, rolling wave
  - lemmes français : bigoudi, cylindre, galet, lancer, rollier, rouleau, roulement, rôle, tonneau
  - glose anglaise : a long heavy sea wave as it advances towards the shore
  - hyperonyme direct : `wn30:07352190-n` ; lemmes : wave, moving ridge ; glose : one of a series of ridges that moves across the surface of a liquid (especially across a large body of water)
- Sens cibles :
  - Sens cible : `wn30:07352190-n`
    - lemmes anglais : wave, moving ridge
    - lemmes français : flot, geste, onde, vague
    - glose anglaise : one of a series of ridges that moves across the surface of a liquid (especially across a large body of water)

### 101. `c56187ec`

Texte : Un barbier se tient derrière un jeune homme assis, le linge noué à son cou ; il n'a encore rien commencé.

Phrase : Un barbier se tient derrière un jeune homme assis, le linge noué à son **cou** ; il n'a encore rien commencé.

Mot : « cou » (lemme : cou)

- Sens proposé : `wn30:09249034-n`
  - lemmes anglais : col, gap
  - lemmes français : brèche, col, cou, coulisse, faille, intervalle, jeu, manque, trou, vide, écart
  - glose anglaise : a pass between mountain peaks
  - hyperonyme direct : `wn30:09386842-n` ; lemmes : pass, mountain pass, notch ; glose : the location in a range of mountains of a geological formation that is lower than the surrounding peaks; "we got through the pass before it started to snow"
- Sens cibles :
  - Sens cible : `wn30:00027167-n`
    - lemmes anglais : location
    - lemmes français : emplacement, endroit, lieu, local, localisation, localité, place
    - glose anglaise : a point or extent in space

### 102. `233f893b`

Texte : Une coquille de noix est nommée dans le titre de la gravure, mais la feuille a été découpée et l'image manque.

Phrase : Une coquille de **noix** est nommée dans le titre de la gravure, mais la feuille a été découpée et l'image manque.

Mot : « noix » (lemme : noix)

- Sens proposé : `wn30:09974496-n`
  - lemmes anglais : crackpot, crank, nut, nut case, fruitcake, screwball
  - lemmes français : cake, couille, excentrique, fou, fruit à coque, manivelle, noix, écrou
  - glose anglaise : a whimsically eccentric person
  - hyperonyme direct : `wn30:10042845-n` ; lemmes : eccentric, eccentric person, flake, oddball, geek ; glose : a person with an unusual or odd personality
- Sens cibles :
  - Sens cible : `wn30:00007846-n`
    - lemmes anglais : person, individual, someone, somebody, mortal, soul
    - lemmes français : esprit, homme, humain, individu, mortel, particulier, personne, quelqu'un, quelqu’un, soul, tête, âme, être humain
    - glose anglaise : a human being; "there was too much for one person to do"

### 103. `58e8a017`

Texte : Un portail en plein cintre orné d'un tympan sculpté est dessiné isolément, sans l'édifice qu'il ouvre.

Phrase : Un portail en plein cintre orné d'un tympan sculpté est **dessiné** isolément, sans l'édifice qu'il ouvre.

Mot : « dessiné » (lemme : dessiner)

- Sens proposé : `wn30:00143338-v`
  - lemmes anglais : draw
  - lemmes français : dessiner, tirer
  - glose anglaise : flatten, stretch, or mold metal or glass, by rolling or by pulling it through a die or by stretching; "draw steel"
  - hyperonyme direct : `wn30:00142191-v` ; lemmes : shape, form ; glose : give shape or form to; "shape the dough"; "form the young child's character"

### 104. `1fc7992b`

Texte : Une main gravée en noir et blanc, dont rien ne permet de juger la couleur de peau.

Phrase : Une main gravée en noir et blanc, dont rien ne permet de juger la **couleur** de peau.

Mot : « couleur » (lemme : couleur)

- Sens proposé : `wn30:07958196-n`
  - lemmes anglais : flush
  - lemmes français : couleur
  - glose anglaise : a poker hand with all 5 cards in the same suit
  - hyperonyme direct : `wn30:07957655-n` ; lemmes : poker hand ; glose : the 5 cards held in a game of poker
- Sens cibles :
  - Sens cible : `wn30:07956887-n`
    - lemmes anglais : hand, deal
    - lemmes français : accommodement, accord, affaire, aiguille, deal, main, marché
    - glose anglaise : the cards held in a card game by a given player at any given time; "I didn't hold a good hand all evening"; "he kept trying to see my hand"

### 105. `6eff9526`

Texte : Un mendiant boiteux, une jambe de bois sous le genou, s'appuie sur un bâton au coin de la rue.

Phrase : Un mendiant boiteux, une jambe de bois sous le **genou**, s'appuie sur un bâton au coin de la rue.

Mot : « genou » (lemme : genou)

- Sens proposé : `wn30:02464065-n`
  - lemmes anglais : stifle, knee
  - lemmes français : genou
  - glose anglaise : joint between the femur and tibia in a quadruped; corresponds to the human knee
  - hyperonyme direct : `wn30:05595083-n` ; lemmes : joint, articulation, articulatio ; glose : (anatomy) the point of connection between two bones or elements of a skeleton (especially if it allows motion)

### 106. `7cf99376`

Texte : Sur le canal, un cheval de trait avançant sur le chemin de halage tire à la corde une lourde péniche chargée de charbon.

Phrase : Sur le canal, un cheval de trait avançant sur le **chemin** de halage tire à la corde une lourde péniche chargée de charbon.

Mot : « chemin » (lemme : chemin)

- Sens proposé : `wn30:00038262-n`
  - lemmes anglais : course, course of action
  - lemmes français : chemin, cours, cour|cours, parcours, plat, route, trajectoire
  - glose anglaise : a mode of action; "if you persist in that course you will surely fail"; "once a nation is embarked on a course of action it becomes extremely difficult for any retraction to take place"
  - hyperonyme direct : `wn30:00037396-n` ; lemmes : action ; glose : something done (usually as opposed to something said); "there were stories of murders and other unnatural actions"

### 107. `05d2f49b`

Texte : Une figure allégorique de la Vulgarité, femme débraillée qui rit à gorge déployée, mange avec les doigts et s'essuie la bouche sur sa manche.

Phrase : Une figure allégorique de la Vulgarité, femme débraillée qui rit à gorge déployée, mange avec les **doigts** et s'essuie la bouche sur sa manche.

Mot : « doigts » (lemme : doigt)

- Sens proposé : `wn30:03341153-n`
  - lemmes anglais : finger
  - lemmes français : doigt
  - glose anglaise : one of the parts of a glove that provides covering for a finger or thumb
  - hyperonyme direct : `wn30:03122748-n` ; lemmes : covering ; glose : an artifact that covers something else (usually to protect or shelter or conceal it)

### 108. `e20a85e8`

Texte : Des hommes enchaînés au fond d'une caverne regardent les ombres projetées sur la paroi par un feu allumé derrière eux, tandis que l'un d'eux s'échappe vers la lumière du jour.

Phrase : Des hommes enchaînés au **fond** d'une caverne regardent les ombres projetées sur la paroi par un feu allumé derrière eux, tandis que l'un d'eux s'échappe vers la lumière du jour.

Mot : « fond » (lemme : fond)

- Sens proposé : `wn30:02956247-n`
  - lemmes anglais : capital, chapiter, cap
  - lemmes français : bouchon, calotte, cap, capacité électrique, capital, capitale, capsule, capuchon, casquette, chapiteau, coiffe, couvercle, fond, fonds, képi, majuscule, têtière
  - glose anglaise : the upper part of a column that supports the entablature
  - hyperonyme direct : `wn30:08663860-n` ; lemmes : top ; glose : the upper part of anything; "the mower cuts off the tops of the grass"; "the title should be written at the top of the first page"

### 109. `8d952c1e`

Texte : Sur le rivage de l'île de Calypso, Ulysse abat des arbres et assemble avec ardeur le radeau qui doit le ramener à Ithaque.

Phrase : Sur le rivage de l'**île** de Calypso, Ulysse abat des arbres et assemble avec ardeur le radeau qui doit le ramener à Ithaque.

Mot : « île » (lemme : île)

- Sens proposé : `wn30:03587318-n`
  - lemmes anglais : island
  - lemmes français : île
  - glose anglaise : a zone or area resembling an island
  - hyperonyme direct : `wn30:08688247-n` ; lemmes : zone ; glose : a locally circumscribed place characterized by some distinctive features

### 110. `f0eb7e8c`

Texte : Saint Fidèle de Sigmaringen, en habit de capucin, remet la règle d'un ordre nouveau à des frères agenouillés qui la reçoivent comme de leur fondateur.

Phrase : Saint Fidèle de Sigmaringen, en habit de capucin, remet la règle d'un ordre nouveau à des **frères** agenouillés qui la reçoivent comme de leur fondateur.

Mot : « frères » (lemme : frère)

- Sens proposé : `wn30:09876454-n`
  - lemmes anglais : brother, blood brother
  - lemmes français : confrère, frère
  - glose anglaise : a male with the same parents as someone else; "my brother still lives with our parents"
  - hyperonyme direct : `wn30:10286084-n` ; lemmes : male sibling ; glose : a sibling who is male

### 111. `524b55eb`

Texte : Une figure allégorique de la Vulgarité, femme débraillée qui rit à gorge déployée, mange avec les doigts et s'essuie la bouche sur sa manche.

Phrase : Une figure allégorique de la Vulgarité, femme débraillée qui rit à gorge déployée, mange avec les doigts et s'essuie la bouche sur sa **manche**.

Mot : « manche » (lemme : manche)

- Sens proposé : `wn30:01052853-n`
  - lemmes anglais : set
  - lemmes français : appareil, ensemble, jeu, manche, service
  - glose anglaise : the act of putting something in position; "he gave a final set to his hat"
  - hyperonyme direct : `wn30:01051331-n` ; lemmes : placement, location, locating, position, positioning, emplacement ; glose : the act of putting something in a certain place
- Sens cibles :
  - Sens cible : `wn30:01051331-n`
    - lemmes anglais : placement, location, locating, position, positioning, emplacement
    - lemmes français : attitude, emplacement, emploi, endroit, fonction, lieu, local, localisation, localité, office, place, placement, position, poste, qualité, service, situation
    - glose anglaise : the act of putting something in a certain place

### 112. `485550d5`

Texte : Une figure allégorique de la Vulgarité, femme débraillée qui rit à gorge déployée, mange avec les doigts et s'essuie la bouche sur sa manche.

Phrase : Une **figure** allégorique de la Vulgarité, femme débraillée qui rit à gorge déployée, mange avec les doigts et s'essuie la bouche sur sa manche.

Mot : « figure » (lemme : figure)

- Sens proposé : `wn30:13741022-n`
  - lemmes anglais : digit, figure
  - lemmes français : chiffre, doigt, figure, figurine, ligne, orteil
  - glose anglaise : one of the elements that collectively form a system of numeration; "0 and 1 are digits"
  - hyperonyme direct : `wn30:13728499-n` ; lemmes : integer, whole number ; glose : any of the natural numbers (positive or negative) or zero; "an integer is a number that is not a fraction"

### 113. `7e3f6ca6`

Texte : Sur le canal, un cheval de trait avançant sur le chemin de halage tire à la corde une lourde péniche chargée de charbon.

Phrase : Sur le **canal**, un cheval de trait avançant sur le chemin de halage tire à la corde une lourde péniche chargée de charbon.

Mot : « canal » (lemme : canal)

- Sens proposé : `wn30:02947212-n`
  - lemmes anglais : canal
  - lemmes français : canal
  - glose anglaise : long and narrow strip of water made for boats or for irrigation
  - hyperonyme direct : `wn30:04559275-n` ; lemmes : watercourse, waterway ; glose : a conduit through which water flows
- Sens cibles :
  - Sens cible : `wn30:04564698-n`
    - lemmes anglais : way
    - lemmes français : chemin, coutume, distance, façon, genre, habitude, manière, mode, méthode, route, sens, trajet, voie
    - glose anglaise : any artifact consisting of a road or path affording passage from one place to another; "he said he was looking for the way out"

### 114. `6391c58d`

Texte : Sur le canal, un cheval de trait avançant sur le chemin de halage tire à la corde une lourde péniche chargée de charbon.

Phrase : Sur le canal, un cheval de trait avançant sur le chemin de **halage** tire à la corde une lourde péniche chargée de charbon.

Mot : « halage » (lemme : halage)

- Sens proposé : `wn30:04461570-n`
  - lemmes anglais : towpath, towing path
  - lemmes français : halage
  - glose anglaise : a path along a canal or river used by animals towing boats
  - hyperonyme direct : `wn30:03899328-n` ; lemmes : path ; glose : a way especially designed for a particular use
- Sens cibles :
  - Sens cible : `wn30:03899328-n`
    - lemmes anglais : path
    - lemmes français : chemin, parcours, piste, route, voie
    - glose anglaise : a way especially designed for a particular use

### 115. `73d430e7`

Texte : L'apôtre Philippe, cloué la tête en bas sur une croix, est dressé par ses bourreaux devant le temple de Hiérapolis.

Phrase : L'apôtre Philippe, cloué la tête en **bas** sur une croix, est dressé par ses bourreaux devant le temple de Hiérapolis.

Mot : « bas » (lemme : bas)

- Sens proposé : `wn30:08511970-n`
  - lemmes anglais : bottom
  - lemmes français : bas, carène, cul, derrière, fond, passif
  - glose anglaise : the lowest part of anything; "they started at the bottom of the hill"
  - hyperonyme direct : `wn30:08630039-n` ; lemmes : region, part ; glose : the extended spatial location of something; "the farming regions of France"; "religions in all parts of the world"; "regions of outer space"
- Sens cibles :
  - Sens cible : `wn30:08630039-n`
    - lemmes anglais : region, part
    - lemmes français : organe, part, participation, partie, passage, raie, région, rôle
    - glose anglaise : the extended spatial location of something; "the farming regions of France"; "religions in all parts of the world"; "regions of outer space"

### 116. `c8409bf1`

Texte : Sur la table de l'alchimiste est posé un pélican naturalisé, l'oiseau au grand bec à poche, parmi les livres et les cornues.

Phrase : Sur la table de l'alchimiste est posé un pélican naturalisé, l'oiseau au grand **bec** à poche, parmi les livres et les cornues.

Mot : « bec » (lemme : bec)

- Sens proposé : `wn30:13830305-n`
  - lemmes anglais : compass point, point
  - lemmes français : aiguillage, andouiller, bec, intérêt, point, point cardinal, pointe, virgule
  - glose anglaise : any of 32 horizontal directions indicated on the card of a compass; "he checked the point on his compass"
  - hyperonyme direct : `wn30:13827426-n` ; lemmes : direction ; glose : the spatial relation between something and the course along which it points or moves; "he checked the direction and velocity of the wind"
- Sens cibles :
  - Sens cible : `wn30:05074774-n`
    - lemmes anglais : position, spatial relation
    - lemmes français : attitude, emploi, fonction, office, place, position, poste, qualité, service, situation
    - glose anglaise : the spatial property of a place where or way in which something is situated; "the position of the hands on the clock"; "he specified the spatial relations of every piece of furniture on the stage"

### 117. `212da32a`

Texte : Un barbier se tient derrière un jeune homme assis, le linge noué à son cou ; il n'a encore rien commencé.

Phrase : Un barbier se tient derrière un jeune homme assis, le **linge** noué à son cou ; il n'a encore rien commencé.

Mot : « linge » (lemme : linge)

- Sens proposé : `wn30:03648066-n`
  - lemmes anglais : laundry
  - lemmes français : blanchisserie, buanderie, laverie, lessive, linge, pressing
  - glose anglaise : workplace where clothes are washed and ironed
  - hyperonyme direct : `wn30:04602044-n` ; lemmes : workplace, work ; glose : a place where work is done; "he arrived at work early today"
- Sens cibles :
  - Sens cible : `wn30:00027167-n`
    - lemmes anglais : location
    - lemmes français : emplacement, endroit, lieu, local, localisation, localité, place
    - glose anglaise : a point or extent in space

### 118. `42e863d9`

Texte : Un rouleau chinois représente, selon les croyances taoïstes, le tonnerre comme un cercle de tambours battus dans les nuées et l'arc-en-ciel comme un dragon qui boit l'eau des rivières.

Phrase : Un rouleau chinois représente, selon les croyances taoïstes, le tonnerre comme un cercle de tambours battus dans les nuées et l'arc-en-ciel comme un dragon qui boit l'**eau** des rivières.

Mot : « eau » (lemme : eau)

- Sens proposé : `wn30:00621627-n`
  - lemmes anglais : effort, elbow grease, exertion, travail, sweat
  - lemmes français : eau, effort, peine, requête, sueur, transpiration
  - glose anglaise : use of physical or mental energy; hard work; "he got an A for effort"; "they managed only with great exertion"
  - hyperonyme direct : `wn30:00620752-n` ; lemmes : labor, labour, toil ; glose : productive work (especially physical work done for wages); "his labor did not require a great deal of skill"
- Sens cibles :
  - Sens cible : `wn30:00620752-n`
    - lemmes anglais : labor, labour, toil
    - lemmes français : accouchement, labeur, main-d’œuvre, ouvrage, travail
    - glose anglaise : productive work (especially physical work done for wages); "his labor did not require a great deal of skill"

### 119. `3bd64e36`

Texte : Un mendiant boiteux, une jambe de bois sous le genou, s'appuie sur un bâton au coin de la rue.

Phrase : Un mendiant boiteux, une jambe de bois sous le genou, s'appuie sur un **bâton** au coin de la rue.

Mot : « bâton » (lemme : bâton)

- Sens proposé : `wn30:09727627-n`
  - lemmes anglais : Pole
  - lemmes français : barre, barreau, bâton, gaule, hampe, perche, piquet, polka, polonais, polonaise, poteau, pôle, sardine, timon
  - glose anglaise : a native or inhabitant of Poland
  - hyperonyme direct : `wn30:09686536-n` ; lemmes : European ; glose : a native or inhabitant of Europe
- Sens cibles :
  - Sens cible : `wn30:00007846-n`
    - lemmes anglais : person, individual, someone, somebody, mortal, soul
    - lemmes français : esprit, homme, humain, individu, mortel, particulier, personne, quelqu'un, quelqu’un, soul, tête, âme, être humain
    - glose anglaise : a human being; "there was too much for one person to do"

### 120. `e7ef0b89`

Texte : Une figure allégorique de la Vieillesse, vieille femme ridée et voûtée, s'appuie sur une béquille près d'un édifice en ruine envahi de lierre.

Phrase : Une figure allégorique de la Vieillesse, vieille **femme** ridée et voûtée, s'appuie sur une béquille près d'un édifice en ruine envahi de lierre.

Mot : « femme » (lemme : femme)

- Sens proposé : `wn30:08477634-n`
  - lemmes anglais : womanhood, woman, fair sex
  - lemmes français : femme, féminité
  - glose anglaise : women as a class; "it's an insult to American womanhood"; "woman is the glory of creation"; "the fair sex gathered on the veranda"
  - hyperonyme direct : `wn30:07974025-n` ; lemmes : class, stratum, social class, socio-economic class ; glose : people having the same social, economic, or educational status; "the working class"; "an emerging professional class"

### 121. `9ffaa2c1`

Texte : L'apôtre Philippe, cloué la tête en bas sur une croix, est dressé par ses bourreaux devant le temple de Hiérapolis.

Phrase : L'apôtre Philippe, cloué la **tête** en bas sur une croix, est dressé par ses bourreaux devant le temple de Hiérapolis.

Mot : « tête » (lemme : tête)

- Sens proposé : `wn30:06396142-n`
  - lemmes anglais : chapter
  - lemmes français : branche, chapitre, section, service, tête
  - glose anglaise : a subdivision of a written work; usually numbered and titled; "he read a chapter every night before falling asleep"
  - hyperonyme direct : `wn30:06392001-n` ; lemmes : section, subdivision ; glose : a self-contained part of a larger composition (written or musical); "he always turns first to the business section"; "the history of this work is discussed in the next section"
- Sens cibles :
  - Sens cible : `wn30:06392001-n`
    - lemmes anglais : section, subdivision
    - lemmes français : article, pan, paragraphe, partie, passage, rubrique, section, service, spécialité, subdivision, tronc, tronçon
    - glose anglaise : a self-contained part of a larger composition (written or musical); "he always turns first to the business section"; "the history of this work is discussed in the next section"

### 122. `2db03036`

Texte : Une vieille femme, son bonnet ôté, laisse voir son crâne chauve et luisant, que sa servante s'apprête à couvrir d'une perruque.

Phrase : Une vieille femme, son **bonnet** ôté, laisse voir son crâne chauve et luisant, que sa servante s'apprête à couvrir d'une perruque.

Mot : « bonnet » (lemme : bonnet)

- Sens proposé : `wn30:03147509-n`
  - lemmes anglais : cup
  - lemmes français : bonnet, coupe, coupelle, tasse
  - glose anglaise : a small open container usually used for drinking; usually has a handle; "he put the cup back in the saucer"; "the handle of the cup was missing"
  - hyperonyme direct : `wn30:03094503-n` ; lemmes : container ; glose : any object that can be used to hold things (especially a large metal boxlike object of standardized dimensions that can be loaded from one form of transport to another)
  - hyperonyme direct : `wn30:03133538-n` ; lemmes : crockery, dishware ; glose : tableware (eating and serving dishes) collectively
- Sens cibles :
  - Sens cible : `wn30:00022903-n`
    - lemmes anglais : article
    - lemmes français : article, chose, marchandise, objet, paragraphe, statut
    - glose anglaise : one of a class of artifacts; "an article of clothing"

### 123. `7e5dd4a6`

Texte : Dans un coin d'atelier de peintre sont rassemblés un chevalet, une palette chargée de couleurs, des pinceaux dans un pot, un mannequin articulé et un appuie-main.

Phrase : Dans un coin d'atelier de **peintre** sont rassemblés un chevalet, une palette chargée de couleurs, des pinceaux dans un pot, un mannequin articulé et un appuie-main.

Mot : « peintre » (lemme : peintre)

- Sens proposé : `wn30:09998907-n`
  - lemmes anglais : decorator, ornamentalist
  - lemmes français : décorateur, peintre
  - glose anglaise : someone who decorates
  - hyperonyme direct : `wn30:09812338-n` ; lemmes : artist, creative person ; glose : a person whose creative work shows sensitivity and imagination
- Sens cibles :
  - Sens cible : `wn30:09812338-n`
    - lemmes anglais : artist, creative person
    - lemmes français : artiste
    - glose anglaise : a person whose creative work shows sensitivity and imagination

### 124. `79fe62e8`

Texte : L'apôtre Philippe, cloué la tête en bas sur une croix, est dressé par ses bourreaux devant le temple de Hiérapolis.

Phrase : L'apôtre Philippe, cloué la tête en bas sur une **croix**, est dressé par ses bourreaux devant le temple de Hiérapolis.

Mot : « croix » (lemme : croix)

- Sens proposé : `wn30:04681387-n`
  - lemmes anglais : crisscross, cross, mark
  - lemmes français : croix, croix de lorraine, marque, métis, note, patte, témoignage
  - glose anglaise : a marking that consists of lines that cross each other
  - hyperonyme direct : `wn30:04680285-n` ; lemmes : marking ; glose : a pattern of marks

### 125. `045110ef`

Texte : À l'avant du vaisseau, sous le beaupré, une figure de proue sculptée et dorée représente une sirène aux bras croisés.

Phrase : À l'**avant** du vaisseau, sous le beaupré, une figure de proue sculptée et dorée représente une sirène aux bras croisés.

Mot : « avant » (lemme : avant)

- Sens proposé : `wn30:08573472-n`
  - lemmes anglais : front, front end, forepart
  - lemmes français : avant, devant, front, frontal, recto
  - glose anglaise : the side that is forward or prominent
  - hyperonyme direct : `wn30:08510666-n` ; lemmes : side, face ; glose : a surface forming part of the outside of an object; "he examined all sides of the crystal"; "dew dripped from the face of the leaf"
- Sens cibles :
  - Sens cible : `wn30:00027167-n`
    - lemmes anglais : location
    - lemmes français : emplacement, endroit, lieu, local, localisation, localité, place
    - glose anglaise : a point or extent in space

### 126. `047821a6`

Texte : L'apôtre Philippe, cloué la tête en bas sur une croix, est dressé par ses bourreaux devant le temple de Hiérapolis.

Phrase : L'apôtre Philippe, cloué la **tête** en bas sur une croix, est dressé par ses bourreaux devant le temple de Hiérapolis.

Mot : « tête » (lemme : tête)

- Sens proposé : `wn30:06822034-n`
  - lemmes anglais : point, head
  - lemmes français : aiguillage, andouiller, bec, cape, chef, directeur, en-tête, fellation, fond, intérêt, point, pointe, sep, tête, têtière, virgule
  - glose anglaise : a V-shaped mark at one end of an arrow pointer; "the point of the arrow was due north"
  - hyperonyme direct : `wn30:06817782-n` ; lemmes : mark ; glose : a written or printed symbol (as for punctuation); "his answer was just a punctuation mark"
- Sens cibles :
  - Sens cible : `wn30:06817782-n`
    - lemmes anglais : mark
    - lemmes français : marque, note, patte, signe, témoignage
    - glose anglaise : a written or printed symbol (as for punctuation); "his answer was just a punctuation mark"

### 127. `f53a4c61`

Texte : Une figure allégorique de la Discorde conjugale : un homme et une femme se disputent une chaîne d'or rompue, un chien et un chat se battant à leurs pieds.

Phrase : Une figure allégorique de la Discorde conjugale : un **homme** et une femme se disputent une chaîne d'or rompue, un chien et un chat se battant à leurs pieds.

Mot : « homme » (lemme : homme)

- Sens proposé : `wn30:07989373-n`
  - lemmes anglais : marriage, married couple, man and wife
  - lemmes français : alliance, homme, mariage, époux
  - glose anglaise : two people who are married to each other; "his second marriage was happier than the first"; "a married couple without love"
  - hyperonyme direct : `wn30:07970406-n` ; lemmes : family, family unit ; glose : primary social group; parents and children; "he wanted to have a good job before starting a family"
- Sens cibles :
  - Sens cible : `wn30:07970406-n`
    - lemmes anglais : family, family unit
    - lemmes français : famille, maison
    - glose anglaise : primary social group; parents and children; "he wanted to have a good job before starting a family"

### 128. `f2f143e1`

Texte : Une figure allégorique de la Comédie, femme rieuse chaussée de socques, tient un masque grimaçant et une trompette, des fleurs à ses pieds.

Phrase : Une **figure** allégorique de la Comédie, femme rieuse chaussée de socques, tient un masque grimaçant et une trompette, des fleurs à ses pieds.

Mot : « figure » (lemme : figure)

- Sens proposé : `wn30:05217168-n`
  - lemmes anglais : human body, physical body, material body, soma, build, figure, physique, anatomy, shape, bod, chassis, frame, form, flesh
  - lemmes français : anatomie, cadre, chair, chambranle, charpente, chiffre, châssis, classe, corps, corps humain, encadrement, figure, figurine, forme, formulaire, fourchette, ligne, monture, physique, plastique, shape, soma, trame
  - glose anglaise : alternative names for the body of a human being; "Leonardo studied the human body"; "he has a strong physique"; "the spirit is willing but the flesh is weak"
  - hyperonyme direct : `wn30:05216365-n` ; lemmes : body, organic structure, physical structure ; glose : the entire structure of an organism (an animal, plant, or human being); "he felt as if his whole body were on fire"
- Sens cibles :
  - Sens cible : `wn30:05216365-n`
    - lemmes anglais : body, organic structure, physical structure
    - lemmes français : body, cadavre, corps
    - glose anglaise : the entire structure of an organism (an animal, plant, or human being); "he felt as if his whole body were on fire"

### 129. `1979f1ea`

Texte : Sur le canal glisse une péniche chargée de charbon ; on ne voit ni ce qui la tire ni ce qui la fait avancer.

Phrase : Sur le canal glisse une péniche chargée de **charbon** ; on ne voit ni ce qui la tire ni ce qui la fait avancer.

Mot : « charbon » (lemme : charbon)

- Sens proposé : `wn30:00039545-n`
  - lemmes anglais : brush
  - lemmes français : balai, brosse, charbon, maquis, queue
  - glose anglaise : contact with something dangerous or undesirable; "I had a brush with danger on my way to work"; "he tried to avoid any brushes with the police"
  - hyperonyme direct : `wn30:00039297-n` ; lemmes : contact ; glose : close interaction; "they kept in daily contact"; "they claimed that they had been in contact with extraterrestrial beings"

### 130. `a16d1dcb`

Texte : Un homme assis à son bureau se tient la joue à deux mains, grimaçant sous une rage de dents, un mouchoir noué autour de la mâchoire.

Phrase : Un **homme** assis à son bureau se tient la joue à deux mains, grimaçant sous une rage de dents, un mouchoir noué autour de la mâchoire.

Mot : « homme » (lemme : homme)

- Sens proposé : `wn30:10804406-n`
  - lemmes anglais : young person, youth, younker, spring chicken
  - lemmes français : homme, jeune, jeunesse, jouvence
  - glose anglaise : a young person (especially a young man or boy)
  - hyperonyme direct : `wn30:09622049-n` ; lemmes : juvenile, juvenile person ; glose : a young person, not fully developed

### 131. `ce4028ab`

Texte : Un crieur des morts en habit noir, clochette à la main, va de porte en porte annoncer à voix haute le décès d'un habitant du village.

Phrase : Un crieur des morts en habit noir, clochette à la main, va de **porte** en porte annoncer à voix haute le décès d'un habitant du village.

Mot : « porte » (lemme : porte)

- Sens proposé : `wn30:00458286-n`
  - lemmes anglais : down
  - lemmes français : duvet, porte
  - glose anglaise : (American football) a complete play to advance the football; "you have four downs to gain ten yards"
  - hyperonyme direct : `wn30:00457382-n` ; lemmes : turn, play ; glose : (game) the activity of doing something in an agreed succession; "it is my turn"; "it is still my play"

### 132. `7876dba8`

Texte : Un crieur des morts en habit noir, clochette à la main, va de porte en porte annoncer à voix haute le décès d'un habitant du village.

Phrase : Un crieur des morts en **habit** noir, clochette à la main, va de porte en porte annoncer à voix haute le décès d'un habitant du village.

Mot : « habit » (lemme : habit)

- Sens proposé : `wn30:00414179-n`
  - lemmes anglais : habit, use
  - lemmes français : appel, application, coutume, emploi, exploitation, grâce, habit, habitude, marotte, mode, recours, travers, usage, usance, utilisation, utiliser
  - glose anglaise : (psychology) an automatic pattern of behavior in reaction to a specific situation; may be inherited or acquired through frequent repetition; "owls have nocturnal habits"; "she had a habit twirling the ends of her hair"; "long use had hardened him to it"
  - hyperonyme direct : `wn30:00413239-n` ; lemmes : custom, usage, usance ; glose : accepted or habitual practice

### 133. `69f30067`

Texte : Une vieille femme, son bonnet ôté, laisse voir son crâne chauve et luisant, que sa servante s'apprête à couvrir d'une perruque.

Phrase : Une vieille femme, son bonnet ôté, laisse voir son crâne chauve et luisant, que sa **servante** s'apprête à couvrir d'une perruque.

Mot : « servante » (lemme : servant)

- Sens proposé : `wn30:10582154-n`
  - lemmes anglais : servant, retainer
  - lemmes français : domestique, gens, retenue, servant, servante
  - glose anglaise : a person working in the service of another (especially in the household)
  - hyperonyme direct : `wn30:09632518-n` ; lemmes : worker ; glose : a person who works at a specific occupation; "he is a good worker"
- Sens cibles :
  - Sens cible : `wn30:09632518-n`
    - lemmes anglais : worker
    - lemmes français : atelier, employé, employée, fonctionnaire, intérimaire, ouvrier, travailleur
    - glose anglaise : a person who works at a specific occupation; "he is a good worker"

### 134. `5aee0de8`

Texte : Une figure allégorique de la Vulgarité, femme débraillée qui rit à gorge déployée, mange avec les doigts et s'essuie la bouche sur sa manche.

Phrase : Une figure allégorique de la Vulgarité, femme débraillée qui rit à gorge déployée, mange avec les doigts et s'essuie la bouche sur sa **manche**.

Mot : « manche » (lemme : manche)

- Sens proposé : `wn30:13743605-n`
  - lemmes anglais : couple, pair, twosome, twain, brace, span, yoke, couplet, distich, duo, duet, dyad, duad
  - lemmes français : accolade, apparier, bras, couple, doublon, duo, dyade, espace, joug, manche, paire, twain
  - glose anglaise : two items of the same kind
  - hyperonyme direct : `wn30:13743269-n` ; lemmes : two, 2, II, deuce ; glose : the cardinal number that is the sum of one and one or a numeral representing this number
- Sens cibles :
  - Sens cible : `wn30:13741022-n`
    - lemmes anglais : digit, figure
    - lemmes français : chiffre, doigt, figure, figurine, ligne, orteil
    - glose anglaise : one of the elements that collectively form a system of numeration; "0 and 1 are digits"

### 135. `be2800e0`

Texte : Saint Thomas d'Aquin, en habit dominicain, l'étoile sur la poitrine, gît sur son lit de mort à l'abbaye de Fossanova, entouré de moines en larmes.

Phrase : Saint Thomas d'Aquin, en **habit** dominicain, l'étoile sur la poitrine, gît sur son lit de mort à l'abbaye de Fossanova, entouré de moines en larmes.

Mot : « habit » (lemme : habit)

- Sens proposé : `wn30:00414179-n`
  - lemmes anglais : habit, use
  - lemmes français : appel, application, coutume, emploi, exploitation, grâce, habit, habitude, marotte, mode, recours, travers, usage, usance, utilisation, utiliser
  - glose anglaise : (psychology) an automatic pattern of behavior in reaction to a specific situation; may be inherited or acquired through frequent repetition; "owls have nocturnal habits"; "she had a habit twirling the ends of her hair"; "long use had hardened him to it"
  - hyperonyme direct : `wn30:00413239-n` ; lemmes : custom, usage, usance ; glose : accepted or habitual practice

### 136. `d3c4f2be`

Texte : Devant le pape et une assemblée de cardinaux, une bannière à l'image de sainte Gertrude de Helfta au cœur enflammé est dévoilée lors de la cérémonie de sa canonisation.

Phrase : Devant le pape et une assemblée de cardinaux, une bannière à l'image de sainte Gertrude de Helfta au **cœur** enflammé est dévoilée lors de la cérémonie de sa canonisation.

Mot : « cœur » (lemme : cœur)

- Sens proposé : `wn30:08242223-n`
  - lemmes anglais : core, nucleus, core group
  - lemmes français : corps, cœur, fond, noyau, trognon
  - glose anglaise : a small group of indispensable persons or things; "five periodicals make up the core of their publishing program"
  - hyperonyme direct : `wn30:07996689-n` ; lemmes : set ; glose : a group of things of the same kind that belong together and are so used; "a set of books"; "a set of golf clubs"; "a set of teeth"
- Sens cibles :
  - Sens cible : `wn30:00031264-n`
    - lemmes anglais : group, grouping
    - lemmes français : ensemble, groupe, groupement, équipe
    - glose anglaise : any number of entities (members) considered as a unit

### 137. `718928b7`

Texte : Une planche d'un manuel d'éducation du XIXe siècle, sans aucun détail figuré, illustre sous le titre « Dangers de l'enfance » le thème des jeux sexuels entre enfants, par deux silhouettes d'enfants qu'une mère sépare.

Phrase : Une planche d'un manuel d'éducation du XIXe **siècle**, sans aucun détail figuré, illustre sous le titre « Dangers de l'enfance » le thème des jeux sexuels entre enfants, par deux silhouettes d'enfants qu'une mère sépare.

Mot : « siècle » (lemme : siècle)

- Sens proposé : `wn30:04924103-n`
  - lemmes anglais : age
  - lemmes français : siècle, temps, vieillesse, âge, époque
  - glose anglaise : how long something has existed; "it was replaced because of its age"
  - hyperonyme direct : `wn30:04916342-n` ; lemmes : property ; glose : a basic or essential attribute shared by all members of a class; "a study of the physical properties of atomic particles"
- Sens cibles :
  - Sens cible : `wn30:04916342-n`
    - lemmes anglais : property
    - lemmes français : avoir, bien, propriété, qualité, reprise
    - glose anglaise : a basic or essential attribute shared by all members of a class; "a study of the physical properties of atomic particles"

### 138. `c560be04`

Texte : Un mendiant boiteux, une jambe de bois sous le genou, s'appuie sur un bâton au coin de la rue.

Phrase : Un mendiant boiteux, une jambe de bois sous le genou, s'appuie sur un bâton au **coin** de la rue.

Mot : « coin » (lemme : coin)

- Sens proposé : `wn30:09702673-n`
  - lemmes anglais : Angle
  - lemmes français : angle, biais, coin, point de vue
  - glose anglaise : a member of a Germanic people who conquered England and merged with the Saxons and Jutes to become Anglo-Saxons
  - hyperonyme direct : `wn30:09686536-n` ; lemmes : European ; glose : a native or inhabitant of Europe
- Sens cibles :
  - Sens cible : `wn30:00007846-n`
    - lemmes anglais : person, individual, someone, somebody, mortal, soul
    - lemmes français : esprit, homme, humain, individu, mortel, particulier, personne, quelqu'un, quelqu’un, soul, tête, âme, être humain
    - glose anglaise : a human being; "there was too much for one person to do"

### 139. `8889abe7`

Texte : Dans une ville ravagée par une épidémie de « grosse vérole », des dizaines de malades couverts de chancres et de pustules s'entassent dans un hospice, où un médecin leur administre du mercure.

Phrase : Dans une ville ravagée par une épidémie de « grosse vérole », des dizaines de **malades** couverts de chancres et de pustules s'entassent dans un hospice, où un médecin leur administre du mercure.

Mot : « malades » (lemme : malade)

- Sens proposé : `wn30:07950418-n`
  - lemmes anglais : sick
  - lemmes français : malade
  - glose anglaise : people who are sick; "they devote their lives to caring for the sick"
  - hyperonyme direct : `wn30:07942152-n` ; lemmes : people ; glose : (plural) any group of human beings (men or women or children) collectively; "old people"; "there were at least 200 people in the audience"
- Sens cibles :
  - Sens cible : `wn30:07942152-n`
    - lemmes anglais : people
    - lemmes français : gens, peuple
    - glose anglaise : (plural) any group of human beings (men or women or children) collectively; "old people"; "there were at least 200 people in the audience"

### 140. `3afd9d28`

Texte : Une coquille de noix est nommée dans le titre de la gravure, mais la feuille a été découpée et l'image manque.

Phrase : Une **coquille** de noix est nommée dans le titre de la gravure, mais la feuille a été découpée et l'image manque.

Mot : « coquille » (lemme : coquille)

- Sens proposé : `wn30:06769578-n`
  - lemmes anglais : corrigendum
  - lemmes français : coquille, erratum
  - glose anglaise : a printer's error; to be corrected
  - hyperonyme direct : `wn30:06769392-n` ; lemmes : error, mistake ; glose : part of a statement that is not correct; "the book was full of errors"
- Sens cibles :
  - Sens cible : `wn30:00033020-n`
    - lemmes anglais : communication
    - lemmes français : communication, renseignement
    - glose anglaise : something that is communicated by or to or between people or groups

### 141. `20446815`

Texte : Dans l'atelier d'imprimerie, un pressier abaisse le barreau de la presse pour tirer une feuille fraîchement encrée.

Phrase : Dans l'atelier d'**imprimerie**, un pressier abaisse le barreau de la presse pour tirer une feuille fraîchement encrée.

Mot : « imprimerie » (lemme : imprimerie)

- Sens proposé : `wn30:04000311-n`
  - lemmes anglais : press, printing press
  - lemmes français : armoire, imprimerie, presse, pressoir
  - glose anglaise : a machine used for printing
  - hyperonyme direct : `wn30:03699975-n` ; lemmes : machine ; glose : any mechanical or electrical device that transmits or modifies energy to perform or assist in the performance of human tasks

### 142. `d6696ea8`

Texte : Devant le pape et une assemblée de cardinaux, une bannière à l'image de sainte Gertrude de Helfta au cœur enflammé est dévoilée lors de la cérémonie de sa canonisation.

Phrase : Devant le pape et une **assemblée** de cardinaux, une bannière à l'image de sainte Gertrude de Helfta au cœur enflammé est dévoilée lors de la cérémonie de sa canonisation.

Mot : « assemblée » (lemme : assemblée)

- Sens proposé : `wn30:08163792-n`
  - lemmes anglais : assembly
  - lemmes français : accouplement, accumulation, assemblage, assemblée, montage, rassemblement, réunion
  - glose anglaise : a group of persons who are gathered together for a common purpose
  - hyperonyme direct : `wn30:07975026-n` ; lemmes : gathering, assemblage ; glose : a group of persons together in one place
- Sens cibles :
  - Sens cible : `wn30:00031264-n`
    - lemmes anglais : group, grouping
    - lemmes français : ensemble, groupe, groupement, équipe
    - glose anglaise : any number of entities (members) considered as a unit

### 143. `c36f7c0e`

Texte : Sainte Thérèse d'Avila, en habit de carmélite, meurt dans son lit au couvent d'Alba de Tormes, entourée de ses sœurs en prière.

Phrase : Sainte Thérèse d'Avila, en **habit** de carmélite, meurt dans son lit au couvent d'Alba de Tormes, entourée de ses sœurs en prière.

Mot : « habit » (lemme : habit)

- Sens proposé : `wn30:00414179-n`
  - lemmes anglais : habit, use
  - lemmes français : appel, application, coutume, emploi, exploitation, grâce, habit, habitude, marotte, mode, recours, travers, usage, usance, utilisation, utiliser
  - glose anglaise : (psychology) an automatic pattern of behavior in reaction to a specific situation; may be inherited or acquired through frequent repetition; "owls have nocturnal habits"; "she had a habit twirling the ends of her hair"; "long use had hardened him to it"
  - hyperonyme direct : `wn30:00413239-n` ; lemmes : custom, usage, usance ; glose : accepted or habitual practice
- Sens cibles :
  - Sens cible : `wn30:01017987-n`
    - lemmes anglais : continuance, continuation
    - lemmes français : continuation, poursuite, reprise, suite
    - glose anglaise : the act of continuing an activity without interruption

### 144. `ae0fdeb9`

Texte : Sainte Afre d'Augsbourg, liée à un arbre mort au milieu d'un tas de bois, est brûlée vive sur le bûcher.

Phrase : Sainte Afre d'Augsbourg, liée à un **arbre** mort au milieu d'un tas de bois, est brûlée vive sur le bûcher.

Mot : « arbre » (lemme : arbre)

- Sens proposé : `wn30:13104059-n`
  - lemmes anglais : tree
  - lemmes français : arbre
  - glose anglaise : a tall perennial woody plant having a main trunk and branches forming a distinct elevated crown; includes both gymnosperms and angiosperms
  - hyperonyme direct : `wn30:13103136-n` ; lemmes : woody plant, ligneous plant ; glose : a plant having hard lignified tissues or woody parts especially stems
- Sens cibles :
  - Sens cible : `wn30:00017222-n`
    - lemmes anglais : plant, flora, plant life
    - lemmes français : centrale, compère, fabrique, flore, plante, usine, végétal
    - glose anglaise : (botany) a living organism lacking the power of locomotion

### 145. `79192681`

Texte : Un homme nu est étendu de tout son long sur le flanc gauche, la tête appuyée sur son bras replié.

Phrase : Un **homme** nu est étendu de tout son long sur le flanc gauche, la tête appuyée sur son bras replié.

Mot : « homme » (lemme : homme)

- Sens proposé : `wn30:10153414-n`
  - lemmes anglais : guy, cat, hombre, bozo
  - lemmes français : bozo, bras, chat, gars, homme, individu, mec, mâle, pinpin, rosse, type
  - glose anglaise : an informal term for a youth or man; "a nice guy"; "the guy's only doing it for some doll"
  - hyperonyme direct : `wn30:10287213-n` ; lemmes : man, adult male ; glose : an adult person who is male (as opposed to a woman); "there were two women and six men on the bus"

### 146. `15aea70f`

Texte : Saint Thomas d'Aquin, en habit dominicain, l'étoile sur la poitrine, gît sur son lit de mort à l'abbaye de Fossanova, entouré de moines en larmes.

Phrase : Saint Thomas d'Aquin, en habit dominicain, l'étoile sur la poitrine, gît sur son **lit** de mort à l'abbaye de Fossanova, entouré de moines en larmes.

Mot : « lit » (lemme : lit)

- Sens proposé : `wn30:02818832-n`
  - lemmes anglais : bed
  - lemmes français : couche, deb, dodo, gisement, lit, parterre, planche, plate-bande, plate-forme
  - glose anglaise : a piece of furniture that provides a place to sleep; "he sat on the edge of the bed"; "the room had only a bed and chair"
  - hyperonyme direct : `wn30:02821943-n` ; lemmes : bedroom furniture ; glose : furniture intended for use in a bedroom

### 147. `64ba8ccd`

Texte : L'apôtre Philippe, cloué la tête en bas sur une croix, est dressé par ses bourreaux devant le temple de Hiérapolis.

Phrase : L'apôtre Philippe, cloué la tête en bas sur une **croix**, est dressé par ses bourreaux devant le temple de Hiérapolis.

Mot : « croix » (lemme : croix)

- Sens proposé : `wn30:00850425-n`
  - lemmes anglais : hybridization, hybridisation, crossbreeding, crossing, cross, interbreeding, hybridizing
  - lemmes français : carrefour, croisement, croix, croix de lorraine, franchissement, hybridation, métis, passage, traversée
  - glose anglaise : (genetics) the act of mixing different species or varieties of animals or plants and thus to produce hybrids
  - hyperonyme direct : `wn30:00847340-n` ; lemmes : coupling, mating, pairing, conjugation, union, sexual union ; glose : the act of pairing a male and female for reproductive purposes; "the casual couplings of adolescents"; "the mating of some species occurs only in the spring"

### 148. `1d65c771`

Texte : Le Christ ressuscité, tenant l'étendard, est assis au bord d'un tombeau dont le couvercle est hors du cadre.

Phrase : Le Christ ressuscité, tenant l'étendard, est assis au bord d'un tombeau dont le couvercle est hors du **cadre**.

Mot : « cadre » (lemme : cadre)

- Sens proposé : `wn30:09770472-n`
  - lemmes anglais : administrator, executive
  - lemmes français : administrateur, cadre, directeur, fonctionnaire, gérant, intendant, régisseur
  - glose anglaise : someone who manages a government agency or department
  - hyperonyme direct : `wn30:10162991-n` ; lemmes : head, chief, top dog ; glose : a person who is in charge; "the head of the whole operation"
- Sens cibles :
  - Sens cible : `wn30:10162991-n`
    - lemmes anglais : head, chief, top dog
    - lemmes français : cape, chef, chef cuisinier, cuisinier, directeur, en-tête, fellation, fond, grosse légume, maître, sep, tête, têtière
    - glose anglaise : a person who is in charge; "the head of the whole operation"

### 149. `bdc19bf6`

Texte : Des moines portent en procession vers une nouvelle église le reliquaire contenant le chef de saint Jean Baptiste, retrouvé sous des ruines.

Phrase : Des moines **portent** en procession vers une nouvelle église le reliquaire contenant le chef de saint Jean Baptiste, retrouvé sous des ruines.

Mot : « portent » (lemme : porter)

- Sens proposé : `wn30:00052374-v`
  - lemmes anglais : wear, have on
  - lemmes français : marcher, porter
  - glose anglaise : be dressed in; "She was wearing yellow that day"
  - hyperonyme direct : (aucun)

### 150. `b99794a0`

Texte : Un soldat, monté sur une échelle, cloue au sommet de la croix la tablette portant l'inscription « Jésus de Nazareth, roi des Juifs ».

Phrase : Un **soldat**, monté sur une échelle, cloue au sommet de la croix la tablette portant l'inscription « Jésus de Nazareth, roi des Juifs ».

Mot : « soldat » (lemme : soldat)

- Sens proposé : `wn30:02207647-n`
  - lemmes anglais : soldier
  - lemmes français : militaire, soldat
  - glose anglaise : a wingless sterile ant or termite having a large head and powerful jaws adapted for defending the colony
  - hyperonyme direct : `wn30:02207449-n` ; lemmes : worker ; glose : sterile member of a colony of social insects that forages for food and cares for the larvae

### 151. `7dd2d4db`

Texte : Un reliquaire est porté en procession vers une église ; aucune inscription n'indique de quel saint il contient les restes.

Phrase : Un **reliquaire** est porté en procession vers une église ; aucune inscription n'indique de quel saint il contient les restes.

Mot : « reliquaire » (lemme : reliquaire)

- Sens proposé : `wn30:04210390-n`
  - lemmes anglais : shrine
  - lemmes français : reliquaire, sanctuaire
  - glose anglaise : a place of worship hallowed by association with some sacred thing or person
  - hyperonyme direct : `wn30:03953416-n` ; lemmes : place of worship, house of prayer, house of God, house of worship ; glose : any building where congregations gather for prayer
- Sens cibles :
  - Sens cible : `wn30:03953416-n`
    - lemmes anglais : place of worship, house of prayer, house of God, house of worship
    - lemmes français : lieu de culte, église
    - glose anglaise : any building where congregations gather for prayer

### 152. `832bebc8`

Texte : Une vieille femme, son bonnet ôté, laisse voir son crâne chauve et luisant, que sa servante s'apprête à couvrir d'une perruque.

Phrase : Une vieille **femme**, son bonnet ôté, laisse voir son crâne chauve et luisant, que sa servante s'apprête à couvrir d'une perruque.

Mot : « femme » (lemme : femme)

- Sens proposé : `wn30:09911226-n`
  - lemmes anglais : charwoman, char, cleaning woman, cleaning lady, woman
  - lemmes français : carboniser, femme, femme de ménage, fille, nettoyeuse, sportif, tout
  - glose anglaise : a human female employed to do housework; "the char will clean the carpet"; "I have a woman who comes in four hours a day while I write"
  - hyperonyme direct : `wn30:09927089-n` ; lemmes : cleaner ; glose : someone whose occupation is cleaning
- Sens cibles :
  - Sens cible : `wn30:09632518-n`
    - lemmes anglais : worker
    - lemmes français : atelier, employé, employée, fonctionnaire, intérimaire, ouvrier, travailleur
    - glose anglaise : a person who works at a specific occupation; "he is a good worker"
