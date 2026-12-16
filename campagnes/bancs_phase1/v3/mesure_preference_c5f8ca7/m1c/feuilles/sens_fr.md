# Feuille d'annotation des sens (langue des textes : fr)

## Questions

- **E1** : « Le sens proposé est-il un sens du mot dans la langue du texte ? » (oui / non / incertain). Un nom propre ou une entité sans rapport (une chute d'eau pour « ange ») vaut non.
- **E2** : « Est-ce le sens dans lequel le mot est employé dans ce texte ? » (oui / non / incertain). La question ne se pose que si E1 vaut oui ou incertain.

## Format de réponse

Réponse attendue : un fichier JSON, une liste d'objets, un par élément de la feuille : {id, e1, e2 (absent si e1=non), justification}.

- `id` : l'identifiant opaque de l'élément, recopié
- `e1` : oui | non | incertain
- `e2` : oui | non | incertain ; absent si e1 vaut non
- `justification` : une ligne

```json
[
 {
  "id": "00000000",
  "e1": "oui",
  "e2": "oui",
  "justification": "..."
 },
 {
  "id": "00000001",
  "e1": "non",
  "justification": "..."
 }
]
```

## Éléments (120)

### 1. `2d792b59`

Texte : Sur l'étal du poissonnier, des maquereaux aux flancs rayés de bleu sont rangés tête-bêche dans une caisse.

Phrase : Sur l'étal du poissonnier, des maquereaux **aux** flancs rayés de bleu sont rangés tête-bêche dans une caisse.

Mot : « aux » (lemme : à)

- Sens proposé : `mot(fr,à)`
  - nature : mot outil (pas un synset WordNet)
  - lemmes anglais : (aucun)
  - lemmes français : à
  - glose anglaise : (aucune)
  - hyperonyme direct : (aucun)

### 2. `520c64ca`

Texte : Dans l'atelier d'imprimerie, un correcteur penché sur une épreuve fraîchement tirée marque les fautes à la plume dans la marge.

Phrase : Dans l'atelier d'imprimerie, un correcteur penché sur une épreuve fraîchement tirée marque les fautes à la plume dans la **marge**.

Mot : « marge » (lemme : marge)

- Sens proposé : `wn30:13351278-n`
  - lemmes anglais : margin, security deposit
  - lemmes français : marge
  - glose anglaise : the amount of collateral a customer deposits with a broker when borrowing from the broker to buy securities
  - hyperonyme direct : `wn30:13349834-n` ; lemmes : down payment, deposit ; glose : a partial payment made at the time of purchase; the balance to be paid later

### 3. `e6cb0a49`

Texte : Une cascade tombe entre des rochers ; le fragment conservé est trop petit pour juger du caractère du paysage.

Phrase : le fragment conservé est trop **petit** pour juger du caractère du paysage.

Mot : « petit » (lemme : petit)

- Sens proposé : `wn30:01391351-a`
  - lemmes anglais : small, little
  - lemmes français : faible, jeune, petit
  - glose anglaise : limited or below average in number or quantity or magnitude or extent; "a little dining room"; "a little house"; "a small car"; "a little (or small) group"
  - hyperonyme direct : (aucun)

### 4. `06289628`

Texte : Saint Pantaléon, médecin, ses instruments chirurgicaux posés près de lui, se tient debout dans un paysage.

Phrase : Saint Pantaléon, médecin, ses instruments chirurgicaux posés près de lui, se **tient** debout dans un paysage.

Mot : « tient » (lemme : tenir)

- Sens proposé : `wn30:01601234-v`
  - lemmes anglais : hold, carry, bear
  - lemmes français : ours, porter, retenir, tenir
  - glose anglaise : support or hold in a certain manner; "She holds her head high"; "He carried himself upright"
  - hyperonyme direct : (aucun)

### 5. `a83ff9f9`

Texte : Sainte Barbe, agenouillée dans sa tour percée de trois fenêtres, reçoit le baptême : un prêtre verse l'eau sur sa tête.

Phrase : Sainte Barbe, agenouillée dans sa tour percée de trois fenêtres, **reçoit** le baptême : un prêtre verse l'eau sur sa tête.

Mot : « reçoit » (lemme : recevoir)

- Sens proposé : `wn30:00094460-v`
  - lemmes anglais : grow, develop, produce, get, acquire
  - lemmes français : aboutir, avoir, créer, devenir, développer, fabriquer, fournir, grandir, obtenir, produire, publier, recevoir, rendre, rédiger, élaborer, être
  - glose anglaise : come to have or undergo a change of (physical features and attributes); "He grew a beard"; "The patient developed abdominal pains"; "I got funny spots all over my body"; "Well-developed breasts"
  - hyperonyme direct : `wn30:00109660-v` ; lemmes : change ; glose : undergo a change; become different in essence; losing one's or its original nature; "She changed completely as she grew older"; "The weather changed last night"

### 6. `a5b1896c`

Texte : Une bannière à l'image de sainte Gertrude de Helfta est portée dans une église ; on ne sait à quelle occasion.

Phrase : Une bannière à l'**image** de sainte Gertrude de Helfta est portée dans une église ;

Mot : « image » (lemme : image)

- Sens proposé : `wn30:13785404-n`
  - lemmes anglais : reflection
  - lemmes français : image, reflet, réflexion
  - glose anglaise : (mathematics) a transformation in which the direction of one axis is reversed
  - hyperonyme direct : `wn30:13785136-n` ; lemmes : transformation ; glose : (mathematics) a function that changes the position or direction of the axes of a coordinate system

### 7. `24a5d4f7`

Texte : Trois jeunes gens jouent ensemble du luth, de la flûte et de la viole ; le fond, entièrement repeint en noir, ne laisse rien voir du lieu.

Phrase : le fond, entièrement repeint en noir, ne laisse rien voir du **lieu**.

Mot : « lieu » (lemme : lieu)

- Sens proposé : `wn30:08664443-n`
  - lemmes anglais : topographic point, place, spot
  - lemmes français : endroit, lieu, localité, message publicitaire, place, point, site, spot, tache
  - glose anglaise : a point located with respect to surface features of some region; "this is a nice place for a picnic"; "a bright spot on a planet"
  - hyperonyme direct : `wn30:08620061-n` ; lemmes : point ; glose : the precise location of something; a spatially limited location; "she walked to a point where she could survey the whole street"

### 8. `647b25ce`

Texte : Une figure allégorique de la Vulgarité, femme débraillée qui rit à gorge déployée, mange avec les doigts et s'essuie la bouche sur sa manche.

Phrase : Une figure allégorique de la Vulgarité, femme débraillée qui rit à gorge déployée, mange avec les doigts et s'essuie la bouche sur sa **manche**.

Mot : « manche » (lemme : manche)

- Sens proposé : `wn30:04176528-n`
  - lemmes anglais : set
  - lemmes français : appareil, ensemble, jeu, manche, service
  - glose anglaise : any electronic equipment that receives or transmits radio or tv signals; "the early sets ran on storage batteries"
  - hyperonyme direct : `wn30:03278248-n` ; lemmes : electronic equipment ; glose : equipment that involves the controlled conduction of electrons (especially in a gas or vacuum or semiconductor)

### 9. `bbd67789`

Texte : Une main gravée en noir et blanc, dont rien ne permet de juger la couleur de peau.

Phrase : Une main gravée en noir et blanc, dont rien ne permet de juger la **couleur** de peau.

Mot : « couleur » (lemme : couleur)

- Sens proposé : `wn30:00108965-n`
  - lemmes anglais : sinker
  - lemmes français : couleur, crapaud, plomb
  - glose anglaise : a pitch that curves downward rapidly as it approaches the plate
  - hyperonyme direct : `wn30:00106272-n` ; lemmes : pitch, delivery ; glose : (baseball) the act of throwing a baseball by a pitcher to a batter

### 10. `8e8a76c0`

Texte : Sainte Foy d'Agen, couronnée, sa palme posée près d'elle, est étendue sur un gril ardent devant le proconsul Dacien.

Phrase : Sainte Foy d'Agen, couronnée, sa palme posée près d'elle, est **étendue** sur un gril ardent devant le proconsul Dacien.

Mot : « étendue » (lemme : étendre)

- Sens proposé : `wn30:02647497-v`
  - lemmes anglais : prevail, persist, die hard, run, endure
  - lemmes français : continuer, dominer, durer, persister, soutenir, étendre
  - glose anglaise : continue to exist; "These stories die hard"; "The legend of Elvis endures"
  - hyperonyme direct : `wn30:00118523-v` ; lemmes : continue ; glose : exist over a prolonged period of time; "The bad weather continued for two more weeks"

### 11. `8aeaed5c`

Texte : Une figure allégorique de la Concorde conjugale : un homme et une femme couronnés de myrte tiennent ensemble une même chaîne d'or, un couple de tourterelles à leurs pieds.

Phrase : Une figure allégorique de la Concorde conjugale : un homme et une femme couronnés de myrte tiennent ensemble une même **chaîne** d'or, un couple de tourterelles à leurs pieds.

Mot : « chaîne » (lemme : chaîne)

- Sens proposé : `wn30:11436283-n`
  - lemmes anglais : chemical bond, bond
  - lemmes français : appareil, bon, chaîne, liaison, liaison chimique, lien, obligation
  - glose anglaise : an electrical force linking atoms
  - hyperonyme direct : `wn30:11426530-n` ; lemmes : attraction, attractive force ; glose : the force by which one object attracts another

### 12. `6d30ff78`

Texte : Un portefaix est assis près d'un lourd tonneau, la main sur le ventre.

Phrase : Un portefaix est assis près d'un lourd **tonneau**, la main sur le ventre.

Mot : « tonneau » (lemme : tonneau)

- Sens proposé : `wn30:07388816-n`
  - lemmes anglais : paradiddle, roll, drum roll
  - lemmes français : lancer, moulin, roulement, roulement de tambour, rôle, tonneau
  - glose anglaise : the sound of a drum (especially a snare drum) beaten rapidly and continuously
  - hyperonyme direct : `wn30:07371293-n` ; lemmes : sound ; glose : the sudden occurrence of an audible event; "the sound awakened them"

### 13. `291eb5d4`

Texte : Au centre d'un cimetière de village, entre les tombes et les ifs, s'élève une haute croix de pierre sur un socle à degrés.

Phrase : Au **centre** d'un cimetière de village, entre les tombes et les ifs, s'élève une haute croix de pierre sur un socle à degrés.

Mot : « centre » (lemme : centre)

- Sens proposé : `wn30:08481832-n`
  - lemmes anglais : center
  - lemmes français : centrale, centre, cité, pivot
  - glose anglaise : the middle of a military or naval formation; "they had to reinforce the center"
  - hyperonyme direct : `wn30:08426461-n` ; lemmes : formation ; glose : an arrangement of people or things acting as a unit; "a defensive formation"; "a formation of planes"

### 14. `7d940fd6`

Texte : Un mendiant bossu, le dos déformé par une grosse bosse, s'appuie sur un bâton au coin de la rue.

Phrase : Un mendiant bossu, le dos déformé par une grosse bosse, s'appuie sur un **bâton** au coin de la rue.

Mot : « bâton » (lemme : bâton)

- Sens proposé : `wn30:04317420-n`
  - lemmes anglais : stick
  - lemmes français : baguette, bâton, bâtonnet, canne, crosse, joint, manche, stick, tube, témoin
  - glose anglaise : an implement consisting of a length of wood; "he collected dry sticks for a campfire"; "the kid had a candied apple on a stick"
  - hyperonyme direct : `wn30:03563967-n` ; lemmes : implement ; glose : instrumentation (a piece of equipment or tool) used to effect an end

### 15. `41081a7d`

Texte : Une main gravée en noir et blanc, dont rien ne permet de juger la couleur de peau.

Phrase : Une main gravée en noir et blanc, dont rien ne permet de juger la **couleur** de peau.

Mot : « couleur » (lemme : couleur)

- Sens proposé : `wn30:14336169-n`
  - lemmes anglais : hot flash, flush
  - lemmes français : couleur
  - glose anglaise : sudden brief sensation of heat (associated with menopause and some mental disorders)
  - hyperonyme direct : `wn30:14299637-n` ; lemmes : symptom ; glose : (medicine) any sensation or change in bodily function that is experienced by a patient and is associated with a particular disease

### 16. `6c20c8fb`

Texte : Un homme en habit noir, clochette à la main, traverse la rue du village ; rien n'indique la nouvelle qu'il porte.

Phrase : rien n'**indique** la nouvelle qu'il porte.

Mot : « indique » (lemme : indiquer)

- Sens proposé : `wn30:00921300-v`
  - lemmes anglais : bespeak, betoken, indicate, point, signal
  - lemmes français : indiquer, montrer
  - glose anglaise : be a signal for or a symptom of; "These symptoms indicate a serious illness"; "Her behavior points to a severe neurosis"; "The economic indicators signal that the euro is undervalued"
  - hyperonyme direct : `wn30:00952524-v` ; lemmes : tell ; glose : let something be known; "Tell them that you will be late"

### 17. `368e5e1e`

Texte : Des cavaliers interceptent un convoi de chariots de vivres en route vers l'armée ennemie, incendient les voitures et coupent le pont par lequel arrivaient les renforts.

Phrase : Des **cavaliers** interceptent un convoi de chariots de vivres en route vers l'armée ennemie, incendient les voitures et coupent le pont par lequel arrivaient les renforts.

Mot : « cavaliers » (lemme : cavalier)

- Sens proposé : `wn30:09902353-n`
  - lemmes anglais : cavalryman, trooper
  - lemmes français : cavalier, dragon
  - glose anglaise : a soldier mounted on horseback; "a cavalryman always takes good care of his mount"
  - hyperonyme direct : `wn30:10622053-n` ; lemmes : soldier ; glose : an enlisted man or woman who serves in an army; "the soldiers stood at attention"

### 18. `c1c8ddb8`

Texte : Devant le pape et une assemblée de cardinaux, une bannière à l'image de sainte Gertrude de Helfta au cœur enflammé est dévoilée lors de la cérémonie de sa canonisation.

Phrase : Devant le pape et une assemblée de cardinaux, une bannière à l'**image** de sainte Gertrude de Helfta au cœur enflammé est dévoilée lors de la cérémonie de sa canonisation.

Mot : « image » (lemme : image)

- Sens proposé : `wn30:07269916-n`
  - lemmes anglais : icon
  - lemmes français : icône, image
  - glose anglaise : (computer science) a graphic symbol (usually a simple picture) that denotes a program or a command or a data file or a concept in a graphical user interface
  - hyperonyme direct : `wn30:06806469-n` ; lemmes : symbol ; glose : an arbitrary sign (written or printed) that has acquired a conventional significance

### 19. `3b37f728`

Texte : Trois jeunes gens jouent ensemble du luth, de la flûte et de la viole ; le fond, entièrement repeint en noir, ne laisse rien voir du lieu.

Phrase : Trois jeunes gens **jouent** ensemble du luth, de la flûte et de la viole ;

Mot : « jouent » (lemme : jouer)

- Sens proposé : `wn30:02370650-v`
  - lemmes anglais : play
  - lemmes français : jeu, jouer, présenter, représenter
  - glose anglaise : act or have an effect in a specified way or with a specific effect or outcome; "This factor played only a minor part in his decision"; "This development played into her hands"; "I played no role in your dismissal"
  - hyperonyme direct : `wn30:02367363-v` ; lemmes : act, move ; glose : perform an action, or work out or perform (an action); "think before you act"; "We must move quickly"; "The governor should act on the new energy bill"; "The nanny acted quickly by grabbing the toddler and covering him with a wet towel"

### 20. `115c52ce`

Texte : Saint Athanase, évêque d'Alexandrie, représenté en buste, tient un rouleau.

Phrase : Saint Athanase, évêque d'Alexandrie, représenté en buste, **tient** un rouleau.

Mot : « tient » (lemme : tenir)

- Sens proposé : `wn30:01733477-v`
  - lemmes anglais : hold, throw, have, make, give
  - lemmes français : avoir, devoir, donner, faire, prendre, rendre, retenir, tenir, être
  - glose anglaise : organize or be responsible for; "hold a reception"; "have, throw, or make a party"; "give a course"
  - hyperonyme direct : `wn30:02439501-v` ; lemmes : direct ; glose : be in charge of

### 21. `ee58505b`

Texte : Sainte Gertrude de Helfta, en habit cistercien, contemple en vision l'Enfant Jésus qui repose dans son cœur enflammé.

Phrase : Sainte Gertrude de Helfta, en habit cistercien, contemple en vision l'Enfant Jésus qui **repose** dans son cœur enflammé.

Mot : « repose » (lemme : reposer)

- Sens proposé : `wn30:00199309-v`
  - lemmes anglais : qualify, restrict
  - lemmes français : caractériser, demeurer, distinguer, définir, limiter, mentionner, paraître, privilégier, qualifier, reposer, ressembler, restreindre, réduire
  - glose anglaise : make more specific; "qualify these remarks"
  - hyperonyme direct : `wn30:00169806-v` ; lemmes : modify ; glose : make less severe or harsh or extreme; "please modify this letter to make it more polite"; "he modified his views on same-gender marriage"

### 22. `c58bd2c6`

Texte : Une servante pousse la lourde porte de la maison et tourne la clé pour la fermer derrière le dernier visiteur.

Phrase : Une servante pousse la lourde **porte** de la maison et tourne la clé pour la fermer derrière le dernier visiteur.

Mot : « porte » (lemme : porte)

- Sens proposé : `wn30:04981658-n`
  - lemmes anglais : ring
  - lemmes français : anneau, arène, bague, cercle, porte, ring, rond, ronde, sonnerie
  - glose anglaise : a characteristic sound; "it has the ring of sincerity"
  - hyperonyme direct : `wn30:04981139-n` ; lemmes : sound ; glose : the particular auditory effect produced by a given cause; "the sound of rain on the roof"; "the beautiful sound of music"

### 23. `1c7689fe`

Texte : Une femme nue est étendue de tout son long sur le flanc gauche, la tête appuyée sur son bras replié.

Phrase : Une femme nue est étendue de tout son long sur le flanc gauche, la **tête** appuyée sur son bras replié.

Mot : « tête » (lemme : tête)

- Sens proposé : `wn30:07418822-n`
  - lemmes anglais : pass, head, straits
  - lemmes français : cape, chef, directeur, détroit, en-tête, fellation, fond, passe, sep, tête, têtière
  - glose anglaise : a difficult juncture; "a pretty pass"; "matters came to a head yesterday"
  - hyperonyme direct : `wn30:07416714-n` ; lemmes : juncture, occasion ; glose : an event that occurs at a critical time; "at such junctures he always had an impulse to leave"; "it was needed only on special occasions"

### 24. `d239bfa0`

Texte : Tandis que le roi débarque sur le quai, les canons de la citadelle tirent une salve d'honneur ; la fumée blanche roule au-dessus du port.

Phrase : Tandis que le roi débarque sur le quai, les canons de la citadelle tirent une **salve** d'honneur ;

Mot : « salve » (lemme : salve)

- Sens proposé : `wn30:06632358-n`
  - lemmes anglais : salute
  - lemmes français : hommage, salut, salve
  - glose anglaise : an act of greeting with friendly words and gestures like bowing or lifting the hat
  - hyperonyme direct : `wn30:06630017-n` ; lemmes : greeting, salutation ; glose : (usually plural) an acknowledgment or expression of good will (especially on meeting)

### 25. `ee31132b`

Texte : Un homme assis à son bureau se tient le front à deux mains, grimaçant sous une violente migraine, une compresse posée sur la tempe.

Phrase : Un homme assis à son **bureau** se tient le front à deux mains, grimaçant sous une violente migraine, une compresse posée sur la tempe.

Mot : « bureau » (lemme : bureau)

- Sens proposé : `wn30:02856463-n`
  - lemmes anglais : board
  - lemmes français : bureau, panneau, planche, plateau, tableau, établi
  - glose anglaise : a flat piece of material designed for a special purpose; "he nailed boards across the windows"
  - hyperonyme direct : `wn30:04188643-n` ; lemmes : sheet, flat solid ; glose : a flat artifact that is thin relative to its length and width

### 26. `e22b7de6`

Texte : Sur le pavé de la cour, une fillette saute à pieds joints par-dessus une corde que font tourner deux camarades.

Phrase : Sur le pavé de la **cour**, une fillette saute à pieds joints par-dessus une corde que font tourner deux camarades.

Mot : « cour » (lemme : cour)

- Sens proposé : `wn30:04610503-n`
  - lemmes anglais : yard
  - lemmes français : cour, jardin, pelouse, verge, yard
  - glose anglaise : an enclosure for animals (as chicken or livestock)
  - hyperonyme direct : `wn30:03285912-n` ; lemmes : enclosure ; glose : a structure consisting of an area that has been enclosed for some purpose

### 27. `d71c1418`

Texte : Dans le port, plusieurs navires sont à sec sur la cale, et l'on voit nettement leurs gouvernails à l'arrière des coques.

Phrase : Dans le port, plusieurs navires sont à sec sur la cale, et l'on voit nettement leurs gouvernails à l'arrière des **coques**.

Mot : « coques » (lemme : coque)

- Sens proposé : `wn30:04190747-n`
  - lemmes anglais : shell, case, casing
  - lemmes français : affaire, boîtier, caisse, cas, cause, chambranle, chose, coffret, conque, coque, coquille, cuvelage, douille, enveloppe, obus, preuve, shell, trousse, écaille, étui
  - glose anglaise : the housing or outer covering of something; "the clock has a walnut case"
  - hyperonyme direct : `wn30:03546766-n` ; lemmes : housing ; glose : a protective cover designed to contain or support a mechanical component

### 28. `ed7b3db6`

Texte : Une chaloupe chargée d'hommes armés de harpons s'éloigne vers la banquise ; aucune proie n'est encore en vue.

Phrase : aucune proie n'est encore en **vue**.

Mot : « vue » (lemme : vue)

- Sens proposé : `wn30:05656537-n`
  - lemmes anglais : eyesight, seeing, sightedness
  - lemmes français : voyant, vue
  - glose anglaise : normal use of the faculty of vision
  - hyperonyme direct : `wn30:05654362-n` ; lemmes : sight, vision, visual sense, visual modality ; glose : the ability to see; the visual faculty

### 29. `b8db408e`

Texte : Une vieille femme, son bonnet ôté, laisse voir son crâne chauve et luisant, que sa servante s'apprête à couvrir d'une perruque.

Phrase : Une **vieille** femme, son bonnet ôté, laisse voir son crâne chauve et luisant, que sa servante s'apprête à couvrir d'une perruque.

Mot : « vieille » (lemme : vieux)

- Sens proposé : `wn30:01643620-a`
  - lemmes anglais : old
  - lemmes français : ancien, avoir, vieux
  - glose anglaise : (used especially of persons) having lived for a relatively long time or attained a specific age; "his mother is very old"; "a ripe old age"; "how old are you?"
  - hyperonyme direct : (aucun)

### 30. `a7ce5bd4`

Texte : Un rouleau chinois montre un orage sur la montagne ; une partie du rouleau, peut-être chargée de figures, est manquante.

Phrase : Un rouleau chinois **montre** un orage sur la montagne ;

Mot : « montre » (lemme : montrer)

- Sens proposé : `wn30:02148788-v`
  - lemmes anglais : show, demo, exhibit, present, demonstrate
  - lemmes français : exposer, montrer, présenter
  - glose anglaise : give an exhibition of to an interested audience; "She shows her dogs frequently"; "We will demo the new software in Washington"
  - hyperonyme direct : `wn30:02137132-v` ; lemmes : show ; glose : make visible or noticeable; "She showed her talent for cooking"; "Show me your etchings, please"

### 31. `2ecaa9ad`

Texte : Des cavaliers au galop traversent un vaste terrain gazonné.

Phrase : Des cavaliers au galop traversent un vaste **terrain** gazonné.

Mot : « terrain » (lemme : terrain)

- Sens proposé : `wn30:08570758-n`
  - lemmes anglais : playing field, athletic field, playing area, field
  - lemmes français : campagne, champ, endroit, lieu, localité, rubrique, terrain, terrain de jeu
  - glose anglaise : a piece of land prepared for playing a game; "the home crowd cheered when Princeton took the field"
  - hyperonyme direct : `wn30:08673395-n` ; lemmes : tract, piece of land, piece of ground, parcel of land, parcel ; glose : an extended area of land

### 32. `d5b65c23`

Texte : Un homme assis à son bureau se tient le front à deux mains ; on ne sait s'il souffre ou s'il réfléchit.

Phrase : Un homme assis à son **bureau** se tient le front à deux mains ;

Mot : « bureau » (lemme : bureau)

- Sens proposé : `wn30:02933112-n`
  - lemmes anglais : cabinet
  - lemmes français : baie, bureau, cabinet, ministère, vitrine
  - glose anglaise : a piece of furniture resembling a cupboard with doors and shelves and drawers; for storage or display
  - hyperonyme direct : `wn30:03405725-n` ; lemmes : furniture, piece of furniture, article of furniture ; glose : furnishings that make a room or other area ready for occupancy; "they had too much furniture for the small apartment"; "there was only one piece of furniture in the room"

### 33. `cb90fcf6`

Texte : Sainte Gudule se tient debout dans une niche, sa lanterne à la main.

Phrase : Sainte Gudule se tient debout dans une niche, sa lanterne à la **main**.

Mot : « main » (lemme : main)

- Sens proposé : `wn30:06403393-n`
  - lemmes anglais : handwriting, hand, script
  - lemmes français : aiguille, main, script, scénario, écrit, écriture
  - glose anglaise : something written by hand; "she recognized his handwriting"; "his hand was illegible"
  - hyperonyme direct : `wn30:06359877-n` ; lemmes : writing ; glose : letters or symbols that are written or imprinted on a surface to represent the sounds or words of a language; "he turned the paper over so the writing wouldn't show"; "the doctor's writing was illegible"

### 34. `704a896d`

Texte : Dans l'atelier, un peintre au chevalet fait le portrait d'une jeune femme qui pose en robe de soie et chapeau à plumes sur une estrade.

Phrase : Dans l'atelier, un peintre au chevalet **fait** le portrait d'une jeune femme qui pose en robe de soie et chapeau à plumes sur une estrade.

Mot : « fait » (lemme : faire)

- Sens proposé : `wn30:00038849-v`
  - lemmes anglais : dress, arrange, set, do, coif, coiffe, coiffure
  - lemmes français : arranger, coiffer, faire, fixer, mettre, organiser, régler
  - glose anglaise : arrange attractively; "dress my hair for the wedding"
  - hyperonyme direct : `wn30:00040353-v` ; lemmes : groom, neaten ; glose : care for one's external appearance; "He is always well-groomed"

### 35. `d82c2ad3`

Texte : Une figure allégorique de la Vulgarité, femme débraillée qui rit à gorge déployée, mange avec les doigts et s'essuie la bouche sur sa manche.

Phrase : Une **figure** allégorique de la Vulgarité, femme débraillée qui rit à gorge déployée, mange avec les doigts et s'essuie la bouche sur sa manche.

Mot : « figure » (lemme : figure)

- Sens proposé : `wn30:03178782-n`
  - lemmes anglais : design, pattern, figure
  - lemmes français : chiffre, conception, design, dessein, dessin, esquisse, figure, figurine, forme, ligne, motif, patron, pattern, plan, projet, schéma
  - glose anglaise : a decorative or artistic work; "the coach had a design on the doors"
  - hyperonyme direct : `wn30:03169390-n` ; lemmes : decoration, ornament, ornamentation ; glose : something used to beautify

### 36. `d8bd89bf`

Texte : Une femme debout laisse pendre son bras droit, tendu vers le sol, la main ouverte le long du corps.

Phrase : Une femme debout laisse pendre son bras droit, tendu vers le **sol**, la main ouverte le long du corps.

Mot : « sol » (lemme : sol)

- Sens proposé : `wn30:03365592-n`
  - lemmes anglais : floor, flooring
  - lemmes français : minimum, niveau, pays, plancher, sol, étage
  - glose anglaise : the inside lower horizontal surface (as of a room, hallway, tent, or other structure); "they needed rugs to cover the bare floors"; "we spread our sleeping bags on the dry floor of the tent"
  - hyperonyme direct : `wn30:03536348-n` ; lemmes : horizontal surface, level ; glose : a flat surface at right angles to a plumb line; "park the car on the level"

### 37. `2964db22`

Texte : Dans le port, des navires sont amarrés à quai ; leurs poupes, tournées vers le large, sont hors de vue.

Phrase : Dans le port, des navires sont amarrés à quai ; leurs poupes, tournées vers le large, sont hors de **vue**.

Mot : « vue » (lemme : vue)

- Sens proposé : `wn30:05623818-n`
  - lemmes anglais : sight, ken
  - lemmes français : connaissance, mire, vision, vue
  - glose anglaise : the range of vision; "out of sight of land"
  - hyperonyme direct : `wn30:05623628-n` ; lemmes : compass, range, reach, grasp ; glose : the limit of capability; "within the compass of education"

### 38. `5826fa5d`

Texte : Sur le rivage de l'île de Calypso, Ulysse abat des arbres et assemble avec ardeur le radeau qui doit le ramener à Ithaque.

Phrase : Sur le rivage de l'île de Calypso, Ulysse abat des **arbres** et assemble avec ardeur le radeau qui doit le ramener à Ithaque.

Mot : « arbres » (lemme : arbre)

- Sens proposé : `wn30:05526713-n`
  - lemmes anglais : cock, prick, dick, shaft, pecker, peter, tool, putz
  - lemmes français : arbre, barre, bite, brancard, calamus, chien, coq, détective privé, engin, fût, gaine, gaule, instrument, outil, p, paf, perche, peter, pierre, puits, pénis, tige, ustensile, verge
  - glose anglaise : obscene terms for penis
  - hyperonyme direct : `wn30:05526384-n` ; lemmes : penis, phallus, member ; glose : the male organ of copulation (`member' is a euphemism)

### 39. `814c7532`

Texte : Au pied d'un sous-bois, une perdrix grise au bec court et au plumage tacheté se tient immobile parmi les feuilles mortes.

Phrase : Au pied d'un sous-bois, une perdrix grise au **bec** court et au plumage tacheté se tient immobile parmi les feuilles mortes.

Mot : « bec » (lemme : bec)

- Sens proposé : `wn30:05071556-n`
  - lemmes anglais : point, pointedness
  - lemmes français : aiguillage, andouiller, bec, intérêt, point, pointe, virgule
  - glose anglaise : the property of a shape that tapers to a sharp tip
  - hyperonyme direct : `wn30:05071368-n` ; lemmes : taper ; glose : the property possessed by a shape that narrows toward a point (as a wedge or cone)

### 40. `34e030c2`

Texte : Un jeune homme reçoit une bourse d'or de l'homme en gris, le diable, qui détache son ombre du sol, la roule comme un tapis et l'emporte.

Phrase : Un jeune homme reçoit une **bourse** d'or de l'homme en gris, le diable, qui détache son ombre du sol, la roule comme un tapis et l'emporte.

Mot : « bourse » (lemme : bourse)

- Sens proposé : `wn30:13413294-n`
  - lemmes anglais : purse
  - lemmes français : bourse, porte-monnaie, sac à main, sacoche
  - glose anglaise : a sum of money spoken of as the contents of a money purse; "he made the contribution out of his own purse"; "he and his wife shared a common purse"
  - hyperonyme direct : `wn30:13331198-n` ; lemmes : sum, sum of money, amount, amount of money ; glose : a quantity of money; "he borrowed a large sum"; "the amount he had in cash was insufficient"

### 41. `bf75e85a`

Texte : Un groupe d'ouvriers désœuvrés attend devant les grilles fermées d'une filature ; une pancarte annonce qu'on n'embauche plus, et l'un d'eux serre sa casquette, les mains vides.

Phrase : une pancarte annonce qu'on n'embauche plus, et l'un d'eux serre sa **casquette**, les mains vides.

Mot : « casquette » (lemme : casquette)

- Sens proposé : `wn30:03139089-n`
  - lemmes anglais : crown, crownwork, jacket, jacket crown, cap
  - lemmes français : blouson, bouchon, calotte, cap, capacité électrique, capsule, capuchon, casquette, coiffe, couronne, couvercle, couverture, fond, képi, têtière, veste
  - glose anglaise : (dentistry) dental appliance consisting of an artificial crown for a broken or decayed tooth; "tomorrow my dentist will fit me for a crown"
  - hyperonyme direct : `wn30:03175604-n` ; lemmes : dental appliance ; glose : a device to repair teeth or replace missing teeth

### 42. `89a7674e`

Texte : Saint Thomas d'Aquin, en habit dominicain, l'étoile sur la poitrine, se tient parmi des moines dans une cellule.

Phrase : Saint Thomas d'Aquin, en habit dominicain, l'étoile sur la poitrine, se tient parmi des moines dans une **cellule**.

Mot : « cellule » (lemme : cellule)

- Sens proposé : `wn30:02991302-n`
  - lemmes anglais : cell, jail cell, prison cell
  - lemmes français : batterie, cachot, case, cellule, pile, prison
  - glose anglaise : a room where a prisoner is kept
  - hyperonyme direct : `wn30:04105893-n` ; lemmes : room ; glose : an area within a building enclosed by walls and floor and ceiling; "the rooms were very small but they had a nice view"

### 43. `6a1d439f`

Texte : Le prophète Isaïe est agenouillé près d'un autel où brûle un feu ; un ange se tient derrière lui.

Phrase : un ange se **tient** derrière lui.

Mot : « tient » (lemme : tenir)

- Sens proposé : `wn30:00120796-v`
  - lemmes anglais : get, let, have
  - lemmes français : avoir, devenir, devoir, laisser, obtenir, permettre, prendre, recevoir, rendre, tenir, être
  - glose anglaise : cause to move; cause to be in a certain position or condition; "He got his squad on the ball"; "This let me in for a big surprise"; "He got a girl into trouble"
  - hyperonyme direct : `wn30:00120316-v` ; lemmes : make, get ; glose : give certain properties to something; "get someone mad"; "She made us look silly"; "He made a fool of himself at the meeting"; "Don't make this into a big deal"; "This invention will make you a millionaire"; "Make yourself clear"

### 44. `76655ad4`

Texte : Un lutteur se penche sur son adversaire ; ses mains sont cachées par le corps de l'autre.

Phrase : ses mains sont cachées par le **corps** de l'autre.

Mot : « corps » (lemme : corps)

- Sens proposé : `wn30:05921123-n`
  - lemmes anglais : kernel, substance, core, center, centre, essence, gist, heart, heart and soul, inwardness, marrow, meat, nub, pith, sum, nitty-gritty
  - lemmes français : centrale, centre, cité, coeur, corps, courge, cœur, essence, essentiel, fond, milieu, moelle, noyau, nœud, pivot, potiron, sein, somme, substance, sum, total, trognon, viande
  - glose anglaise : the choicest or most essential or most vital part of some idea or experience; "the gist of the prosecutor's argument"; "the heart and soul of the Republican Party"; "the nub of the story"
  - hyperonyme direct : `wn30:05809192-n` ; lemmes : content, cognitive content, mental object ; glose : the sum or range of what has been perceived, discovered, or learned

### 45. `cd2f6295`

Texte : Un triton, homme barbu jusqu'à la taille et poisson écailleux au-dessous, souffle dans une conque au milieu des vagues.

Phrase : Un triton, homme barbu jusqu'à la taille et poisson écailleux au-dessous, souffle dans une conque au **milieu** des vagues.

Mot : « milieu » (lemme : milieu)

- Sens proposé : `wn30:05463533-n`
  - lemmes anglais : center, centre, nerve center, nerve centre
  - lemmes français : centrale, centre, centrer, cité, milieu, pivot
  - glose anglaise : a cluster of nerve cells governing a specific bodily process; "in most people the speech center is in the left hemisphere"
  - hyperonyme direct : `wn30:05462674-n` ; lemmes : neural structure ; glose : a structure that is part of the nervous system

### 46. `b4e5c0ce`

Texte : Dans l'atelier d'imprimerie, un homme assis à l'écart tient une feuille ; on ne voit pas ce qu'il en fait.

Phrase : Dans l'atelier d'imprimerie, un homme assis à l'écart **tient** une feuille ; on ne voit pas ce qu'il en fait.

Mot : « tient » (lemme : tenir)

- Sens proposé : `wn30:01217043-v`
  - lemmes anglais : hold, support, sustain, hold up
  - lemmes français : accoter, détenir, maintenir, retenir, soutenir, tenir
  - glose anglaise : be the physical support of; carry the weight of; "The beam holds up the roof"; "He supported me with one hand while I balanced on the beam"; "What's holding that mirror?"
  - hyperonyme direct : (aucun)

### 47. `5cfd1f4b`

Texte : Près de Bethléem, Ruth glane des épis dans le champ de Booz, qui la regarde depuis la lisière, devant ses moissonneurs.

Phrase : Près de Bethléem, Ruth glane des épis dans le **champ** de Booz, qui la regarde depuis la lisière, devant ses moissonneurs.

Mot : « champ » (lemme : champ)

- Sens proposé : `wn30:08005260-n`
  - lemmes anglais : field
  - lemmes français : campagne, champ, endroit, gisement, lieu, localité, rubrique, terrain de jeu
  - glose anglaise : (mathematics) a set of elements such that addition and multiplication are commutative and associative and multiplication is distributive over addition and there are two elements 0 and 1; "the set of all rational numbers is a field"
  - hyperonyme direct : `wn30:07999699-n` ; lemmes : set ; glose : (mathematics) an abstract collection of numbers or symbols; "the set of prime numbers is infinite"

### 48. `e3b181c5`

Texte : Un homme assis à son bureau se tient le front à deux mains ; on ne sait s'il souffre ou s'il réfléchit.

Phrase : Un homme assis à son bureau se tient le front à deux **mains** ;

Mot : « mains » (lemme : main)

- Sens proposé : `wn30:01208460-n`
  - lemmes anglais : hand, helping hand
  - lemmes français : aiguille, coup de main, coup de pouce, main
  - glose anglaise : physical assistance; "give me a hand with the chores"
  - hyperonyme direct : `wn30:01207609-n` ; lemmes : aid, assist, assistance, help ; glose : the activity of contributing to the fulfillment of a need or furtherance of an effort or purpose; "he gave me an assist with the housework"; "could not walk without assistance"; "rescue party went to their aid"; "offered his help in unloading"

### 49. `f79ccf06`

Texte : Dans l'atelier, un peintre au chevalet fait l'étude d'une jeune femme qui pose nue sur une estrade drapée.

Phrase : Dans l'atelier, un peintre au chevalet **fait** l'étude d'une jeune femme qui pose nue sur une estrade drapée.

Mot : « fait » (lemme : faire)

- Sens proposé : `wn30:00074038-v`
  - lemmes anglais : stool, defecate, shit, take a shit, take a crap, ca-ca, crap, make
  - lemmes français : caguer, déféquer, faire, merde, rendre
  - glose anglaise : have a bowel movement; "The dog had made in the flower beds"
  - hyperonyme direct : `wn30:00072989-v` ; lemmes : excrete, egest, eliminate, pass ; glose : eliminate from the body; "Pass a kidney stone"

### 50. `c40e1631`

Texte : La garde d'une épée, quillons d'argent ciselés qui séparent la lame de la poignée, est montrée en gros plan.

Phrase : La garde d'une épée, quillons d'argent ciselés qui séparent la **lame** de la poignée, est montrée en gros plan.

Mot : « lame » (lemme : lame)

- Sens proposé : `wn30:13619028-n`
  - lemmes anglais : gill
  - lemmes français : branchie, lame, ouïe
  - glose anglaise : a United States liquid unit equal to 4 fluid ounces
  - hyperonyme direct : `wn30:13615235-n` ; lemmes : United States liquid unit ; glose : a liquid unit officially adopted in the United States Customary System

### 51. `1ff86df0`

Texte : Une figure allégorique de la Concorde conjugale : un homme et une femme couronnés de myrte tiennent ensemble une même chaîne d'or, un couple de tourterelles à leurs pieds.

Phrase : Une figure allégorique de la Concorde conjugale : un homme et une femme couronnés de myrte tiennent ensemble une même chaîne d'or, un **couple** de tourterelles à leurs pieds.

Mot : « couple » (lemme : couple)

- Sens proposé : `wn30:13743605-n`
  - lemmes anglais : couple, pair, twosome, twain, brace, span, yoke, couplet, distich, duo, duet, dyad, duad
  - lemmes français : accolade, apparier, bras, couple, doublon, duo, dyade, espace, joug, manche, paire, twain
  - glose anglaise : two items of the same kind
  - hyperonyme direct : `wn30:13743269-n` ; lemmes : two, 2, II, deuce ; glose : the cardinal number that is the sum of one and one or a numeral representing this number

### 52. `a9d21ae7`

Texte : Ézéchiel, devant le peuple qui l'interroge, coupe ses cheveux et sa barbe avec un couteau et les pèse dans une balance, comme l'a ordonné le Seigneur.

Phrase : Ézéchiel, devant le peuple qui l'interroge, **coupe** ses cheveux et sa barbe avec un couteau et les pèse dans une balance, comme l'a ordonné le Seigneur.

Mot : « coupe » (lemme : couper)

- Sens proposé : `wn30:01552519-v`
  - lemmes anglais : cut
  - lemmes français : couper, trancher
  - glose anglaise : separate with or as if with an instrument; "Cut the rope"
  - hyperonyme direct : `wn30:01556921-v` ; lemmes : separate, disunite, divide, part ; glose : force, take, or pull apart; "He separated the fighting children"; "Moses parted the Red Sea"

### 53. `3af9a143`

Texte : Une longue colonne de gens et de troupeaux traverse un désert.

Phrase : Une longue colonne de gens et de **troupeaux** traverse un désert.

Mot : « troupeaux » (lemme : troupeau)

- Sens proposé : `wn30:07991272-n`
  - lemmes anglais : flock
  - lemmes français : brebis, troupeau, volée
  - glose anglaise : a church congregation guided by a pastor
  - hyperonyme direct : `wn30:07991364-n` ; lemmes : congregation, fold, faithful ; glose : a group of people who adhere to a common faith and habitually attend a given church

### 54. `abb0c37f`

Texte : Une haute croix de pierre sur un socle à degrés est dessinée isolément sur la feuille, sans aucune indication du lieu où elle se dresse.

Phrase : Une haute croix de pierre sur un socle à degrés est dessinée isolément sur la feuille, sans aucune indication du **lieu** où elle se dresse.

Mot : « lieu » (lemme : lieu)

- Sens proposé : `wn30:06389553-n`
  - lemmes anglais : space, blank space, place
  - lemmes français : blanc, coulisse, endroit, espace, lieu, localité, place, site, zone
  - glose anglaise : a blank area; "write your name in the space provided"
  - hyperonyme direct : `wn30:05128519-n` ; lemmes : area, expanse, surface area ; glose : the extent of a 2-dimensional surface enclosed within a boundary; "the area of a rectangle"; "it was about 500 square feet in area"

### 55. `156e42f9`

Texte : Une coupe anatomique de la tête d'une jeune femme montre la cavité nasale, ses cornets et sa cloison.

Phrase : Une coupe anatomique de la **tête** d'une jeune femme montre la cavité nasale, ses cornets et sa cloison.

Mot : « tête » (lemme : tête)

- Sens proposé : `wn30:05290756-n`
  - lemmes anglais : head
  - lemmes français : cape, chef, directeur, en-tête, fellation, fond, sep, tête, têtière
  - glose anglaise : that part of a skeletal muscle that is away from the bone that it moves
  - hyperonyme direct : `wn30:05225602-n` ; lemmes : structure, anatomical structure, complex body part, bodily structure, body structure ; glose : a particular complex anatomical part of a living thing; "he has good bone structure"

### 56. `c1cb0368`

Texte : Un triton, homme barbu jusqu'à la taille et poisson écailleux au-dessous, souffle dans une conque au milieu des vagues.

Phrase : Un triton, homme barbu jusqu'à la **taille** et poisson écailleux au-dessous, souffle dans une conque au milieu des vagues.

Mot : « taille » (lemme : taille)

- Sens proposé : `wn30:09400485-n`
  - lemmes anglais : pruning
  - lemmes français : taille
  - glose anglaise : something that has been pruned off of a plant
  - hyperonyme direct : `wn30:09262371-n` ; lemmes : cutting ; glose : a piece cut off from the main part of something

### 57. `322c5e85`

Texte : Dans la marge du manuscrit vole un ichneumon fabuleux : la guêpe à la longue tarière porte une tête humaine et quatre ailes de flammes.

Phrase : Dans la marge du manuscrit vole un ichneumon fabuleux : la guêpe à la longue tarière porte une **tête** humaine et quatre ailes de flammes.

Mot : « tête » (lemme : tête)

- Sens proposé : `wn30:05290756-n`
  - lemmes anglais : head
  - lemmes français : cape, chef, directeur, en-tête, fellation, fond, sep, tête, têtière
  - glose anglaise : that part of a skeletal muscle that is away from the bone that it moves
  - hyperonyme direct : `wn30:05225602-n` ; lemmes : structure, anatomical structure, complex body part, bodily structure, body structure ; glose : a particular complex anatomical part of a living thing; "he has good bone structure"

### 58. `872c25a3`

Texte : L'arche de Noé flotte au loin, minuscule, sur une immense étendue d'eau ; au premier plan, des noyés et des maisons englouties occupent toute la vue.

Phrase : L'arche de Noé flotte au loin, minuscule, sur une immense étendue d'eau ; au premier plan, des noyés et des maisons englouties occupent toute la **vue**.

Mot : « vue » (lemme : vue)

- Sens proposé : `wn30:05768252-n`
  - lemmes anglais : vision
  - lemmes français : intuition, vision, vue
  - glose anglaise : a vivid mental image; "he had a vision of his own death"
  - hyperonyme direct : `wn30:05767733-n` ; lemmes : imagination, imaging, imagery, mental imagery ; glose : the ability to form mental images of things or events; "he could still hear her in his imagination"

### 59. `fb1093ff`

Texte : Une coquille de noix est nommée dans le titre de la gravure, mais la feuille a été découpée et l'image manque.

Phrase : Une coquille de noix est nommée dans le titre de la gravure, mais la feuille a été découpée et l'**image** manque.

Mot : « image » (lemme : image)

- Sens proposé : `wn30:05766077-n`
  - lemmes anglais : picture
  - lemmes français : dessin, image, photo, photographie, portrait, tableau
  - glose anglaise : a typical example of some state or quality; "the very picture of a modern general"; "she was the picture of despair"
  - hyperonyme direct : `wn30:05765901-n` ; lemmes : typification, exemplification ; glose : a representational or typifying form or model

### 60. `c00c5b55`

Texte : La frise se compose de rinceaux végétaux stylisés, feuilles et vrilles si librement inventées qu'on n'y reconnaît aucune plante.

Phrase : La **frise** se compose de rinceaux végétaux stylisés, feuilles et vrilles si librement inventées qu'on n'y reconnaît aucune plante.

Mot : « frise » (lemme : frise)

- Sens proposé : `wn30:08565701-n`
  - lemmes anglais : edge, border
  - lemmes français : arc, arête, avantage, bord, bordure, edge, frise, frontière, limite, orée, tranchant, tranche
  - glose anglaise : the boundary of a surface
  - hyperonyme direct : `wn30:08512259-n` ; lemmes : boundary, bound, bounds ; glose : the line or plane indicating the limit or extent of something

### 61. `60b4c8ce`

Texte : L'arche de Noé flotte paisiblement sur une immense étendue d'eau calme ; aucun noyé, aucune maison engloutie n'est visible.

Phrase : L'arche de Noé **flotte** paisiblement sur une immense étendue d'eau calme ;

Mot : « flotte » (lemme : flotter)

- Sens proposé : `wn30:01902783-v`
  - lemmes anglais : float, drift, be adrift, blow
  - lemmes français : dériver, flotter, souffler
  - glose anglaise : be in motion due to some air or water current; "The leaves were blowing in the wind"; "the boat drifted on the lake"; "The sailboat was adrift on the open sea"; "the shipwrecked boat drifted away from the shore"
  - hyperonyme direct : `wn30:01835496-v` ; lemmes : travel, go, move, locomote ; glose : change location; move, travel, or proceed, also metaphorically; "How fast does your new car go?"; "We travelled from Rome to Naples by bus"; "The policemen went from door to door looking for the suspect"; "The soldiers moved towards the city in an attempt to take it before night fell"; "news travelled fast"

### 62. `410b9e0e`

Texte : Ézéchiel, devant le corps de sa femme morte, se tient le visage sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Phrase : Ézéchiel, devant le corps de sa femme morte, se tient le **visage** sec, sans voile ni cendre, tandis que le peuple l'interroge sur cette absence de deuil voulue par le Seigneur.

Mot : « visage » (lemme : visage)

- Sens proposé : `wn30:04679549-n`
  - lemmes anglais : countenance, visage
  - lemmes français : contenance, visage
  - glose anglaise : the appearance conveyed by a person's face; "a pleasant countenance"; "a stern visage"
  - hyperonyme direct : `wn30:04673965-n` ; lemmes : appearance, visual aspect ; glose : outward or visible aspect of a person or thing

### 63. `d8cb3b4d`

Texte : La garde d'une épée, quillons d'argent ciselés qui séparent la lame de la poignée, est montrée en gros plan.

Phrase : La garde d'une épée, quillons d'argent ciselés qui séparent la **lame** de la poignée, est montrée en gros plan.

Mot : « lame » (lemme : lame)

- Sens proposé : `wn30:04087899-n`
  - lemmes anglais : ribbon
  - lemmes français : cordon, lame, ruban
  - glose anglaise : notion consisting of a narrow strip of fine material used for trimming
  - hyperonyme direct : `wn30:03832799-n` ; lemmes : notion ; glose : (usually plural) small personal articles or clothing or sewing items; "buttons and needles are notions"

### 64. `dc756606`

Texte : À la porte de Bethléem, devant les anciens, Booz reçoit la sandale que lui tend le plus proche parent, scellant le rachat de la terre d'Élimélek.

Phrase : À la porte de Bethléem, devant les anciens, Booz reçoit la sandale que lui **tend** le plus proche parent, scellant le rachat de la terre d'Élimélek.

Mot : « tend » (lemme : tendre)

- Sens proposé : `wn30:01572728-v`
  - lemmes anglais : strain, tense
  - lemmes français : bander, raidir, tendre
  - glose anglaise : become stretched or tense or taut; "the bodybuilder's neck muscles tensed;" "the rope strained when the weight was attached"
  - hyperonyme direct : `wn30:00419950-v` ; lemmes : tighten ; glose : become tight or tighter; "The rope tightened"

### 65. `cb267172`

Texte : Un jeune homme s'entretient avec un inconnu vêtu de gris ; une bourse d'or passe de main en main.

Phrase : Un jeune homme s'entretient avec un inconnu vêtu de gris ; une bourse d'or **passe** de main en main.

Mot : « passe » (lemme : passer)

- Sens proposé : `wn30:00341560-v`
  - lemmes anglais : proceed, go
  - lemmes français : aller, devenir, dire, faire, go, partir, passer, procéder
  - glose anglaise : follow a certain course; "The inauguration went well"; "how did your interview go?"
  - hyperonyme direct : `wn30:00339934-v` ; lemmes : happen, hap, go on, pass off, occur, pass, fall out, come about, take place ; glose : come to pass; "What is happening?"; "The meeting took place off without an incidence"; "Nothing occurred that seemed important"

### 66. `697ebc21`

Texte : Sur le canal, deux hommes font avancer à la rame une barque chargée de charbon.

Phrase : Sur le **canal**, deux hommes font avancer à la rame une barque chargée de charbon.

Mot : « canal » (lemme : canal)

- Sens proposé : `wn30:02947212-n`
  - lemmes anglais : canal
  - lemmes français : canal
  - glose anglaise : long and narrow strip of water made for boats or for irrigation
  - hyperonyme direct : `wn30:04559275-n` ; lemmes : watercourse, waterway ; glose : a conduit through which water flows

### 67. `984f872b`

Texte : Un homme nu est étendu de tout son long sur le flanc gauche, la tête appuyée sur son bras replié.

Phrase : Un homme nu est étendu de tout son long sur le flanc gauche, la **tête** appuyée sur son bras replié.

Mot : « tête » (lemme : tête)

- Sens proposé : `wn30:03313456-n`
  - lemmes anglais : face
  - lemmes français : cadran, face, tranche, tête, visage
  - glose anglaise : a vertical surface of a building or cliff
  - hyperonyme direct : `wn30:04530176-n` ; lemmes : vertical surface ; glose : a surface that is vertical

### 68. `e112def9`

Texte : Sainte Barbe se tient debout près de sa tour, un livre à la main.

Phrase : Sainte Barbe se tient debout près de sa tour, un **livre** à la main.

Mot : « livre » (lemme : livre)

- Sens proposé : `wn30:13648184-n`
  - lemmes anglais : pound, lbf.
  - lemmes français : fourrière, livre
  - glose anglaise : a nontechnical unit of force equal to the mass of 1 pound with an acceleration of free fall equal to 32 feet/sec/sec
  - hyperonyme direct : `wn30:13603065-n` ; lemmes : force unit ; glose : a unit of measurement of physical force

### 69. `f1b924d7`

Texte : Ézéchiel, devant le peuple qui l'interroge, coupe ses cheveux et sa barbe avec un couteau et les pèse dans une balance, comme l'a ordonné le Seigneur.

Phrase : Ézéchiel, devant le **peuple** qui l'interroge, coupe ses cheveux et sa barbe avec un couteau et les pèse dans une balance, comme l'a ordonné le Seigneur.

Mot : « peuple » (lemme : peuple)

- Sens proposé : `wn30:08160276-n`
  - lemmes anglais : citizenry, people
  - lemmes français : gens, nation, peuple
  - glose anglaise : the body of citizens of a state or country; "the Spanish people"
  - hyperonyme direct : `wn30:00031264-n` ; lemmes : group, grouping ; glose : any number of entities (members) considered as a unit

### 70. `93f753ab`

Texte : Une femme musclée aux traits masculins, cheveux courts et pourpoint d'homme, se campe les poings sur les hanches, une pipe à la bouche.

Phrase : Une femme musclée aux traits masculins, cheveux courts et pourpoint d'**homme**, se campe les poings sur les hanches, une pipe à la bouche.

Mot : « homme » (lemme : homme)

- Sens proposé : `wn30:02472293-n`
  - lemmes anglais : homo, man, human being, human
  - lemmes français : homme, homo, homo sapien, homo sapiens sapiens, humain, humaine, mec, mâle, pion, vieux, être humain
  - glose anglaise : any living or extinct member of the family Hominidae characterized by superior intelligence, articulate speech, and erect carriage
  - hyperonyme direct : `wn30:02471762-n` ; lemmes : hominid ; glose : a primate of the family Hominidae

### 71. `cc7b298c`

Texte : Une planche anatomique dont la figure a été découpée ; seules subsistent les lettres de renvoi d'un appareil génital non précisé.

Phrase : seules subsistent les **lettres** de renvoi d'un appareil génital non précisé.

Mot : « lettres » (lemme : lettre)

- Sens proposé : `wn30:04616916-n`
  - lemmes anglais : character
  - lemmes français : caractère, lettre, nature, numéro, personnage, témoignage
  - glose anglaise : (genetics) an attribute (structural or functional) that is determined by a gene or group of genes
  - hyperonyme direct : `wn30:00024264-n` ; lemmes : attribute ; glose : an abstraction belonging to or characteristic of an entity

### 72. `3aa1efc8`

Texte : Un mendiant boiteux, une jambe de bois sous le genou, s'appuie sur un bâton au coin de la rue.

Phrase : Un mendiant boiteux, une **jambe** de bois sous le genou, s'appuie sur un bâton au coin de la rue.

Mot : « jambe » (lemme : jambe)

- Sens proposé : `wn30:00573945-n`
  - lemmes anglais : shank
  - lemmes français : jambe
  - glose anglaise : a poor golf stroke in which the heel of the club hits the ball
  - hyperonyme direct : `wn30:00571609-n` ; lemmes : golf stroke, golf shot, swing ; glose : the act of swinging a golf club at a golf ball and (usually) hitting it

### 73. `dfe987e2`

Texte : Dans une rue, un homme, une femme et leur âne se reposent à la tombée du soir.

Phrase : Dans une rue, un **homme**, une femme et leur âne se reposent à la tombée du soir.

Mot : « homme » (lemme : homme)

- Sens proposé : `wn30:09871364-n`
  - lemmes anglais : boyfriend, fellow, beau, swain, young man
  - lemmes français : ami, camarade, chum, copain, gaillard, homme, individu, mec, mâle, pays, petit ami, pinpin, sigisbée, swain
  - glose anglaise : a man who is the lover of a girl or young woman; "if I'd known he was her boyfriend I wouldn't have asked"
  - hyperonyme direct : `wn30:09622302-n` ; lemmes : lover ; glose : a person who loves someone or is loved by someone
  - hyperonyme direct : `wn30:10287213-n` ; lemmes : man, adult male ; glose : an adult person who is male (as opposed to a woman); "there were two women and six men on the bus"

### 74. `c61e8b14`

Texte : Un homme assis à son bureau se tient la joue à deux mains, grimaçant sous une rage de dents, un mouchoir noué autour de la mâchoire.

Phrase : Un homme assis à son bureau se **tient** la joue à deux mains, grimaçant sous une rage de dents, un mouchoir noué autour de la mâchoire.

Mot : « tient » (lemme : tenir)

- Sens proposé : `wn30:02681795-v`
  - lemmes anglais : keep, maintain, hold
  - lemmes français : maintenir, rester, tenir
  - glose anglaise : keep in a certain state, position, or activity; e.g., "keep clean"; "hold in place"; "She always held herself as a lady"; "The students keep me on my toes"
  - hyperonyme direct : (aucun)

### 75. `bad58a84`

Texte : Une planche dermatologique montre une main dont la peau porte un grain de beauté et une tache de naissance, sans indication de carnation.

Phrase : Une planche dermatologique montre une main dont la peau porte un grain de beauté et une tache de **naissance**, sans indication de carnation.

Mot : « naissance » (lemme : naissance)

- Sens proposé : `wn30:00044455-n`
  - lemmes anglais : egress, egression, emergence
  - lemmes français : issue, naissance, sortie, émergence
  - glose anglaise : the act of coming (or going) out; becoming apparent
  - hyperonyme direct : `wn30:00030358-n` ; lemmes : act, deed, human action, human activity ; glose : something that people do or cause to happen

### 76. `26f56722`

Texte : Sainte Barbe, agenouillée devant sa tour percée de trois fenêtres, est décapitée à l'épée par son père Dioscure.

Phrase : Sainte Barbe, agenouillée devant sa tour percée de trois fenêtres, est décapitée à l'épée par son **père** Dioscure.

Mot : « père » (lemme : père)

- Sens proposé : `wn30:09921792-n`
  - lemmes anglais : Church Father, Father of the Church, Father
  - lemmes français : père
  - glose anglaise : (Christianity) any of about 70 theologians in the period from the 2nd to the 7th century whose writing established and confirmed official church doctrine; in the Roman Catholic Church some were later declared saints and became Doctor of the Church; the best known Latin Church Fathers are Ambrose, Augustine, Gregory the Great, and Jerome; those who wrote in Greek include Athanasius, Basil, Gregory Nazianzen, and John Chrysostom
  - hyperonyme direct : `wn30:10705615-n` ; lemmes : theologian, theologist, theologizer, theologiser ; glose : someone who is learned in theology or who speculates about theology

### 77. `95e46b7e`

Texte : Dans l'atelier d'imprimerie, un homme assis à l'écart tient une feuille ; on ne voit pas ce qu'il en fait.

Phrase : Dans l'atelier d'imprimerie, un homme assis à l'écart **tient** une feuille ; on ne voit pas ce qu'il en fait.

Mot : « tient » (lemme : tenir)

- Sens proposé : `wn30:01205153-v`
  - lemmes anglais : carry, hold
  - lemmes français : porter, retenir, tenir
  - glose anglaise : drink alcohol without showing ill effects; "He can hold his liquor"; "he had drunk more than he could carry"
  - hyperonyme direct : `wn30:01171183-v` ; lemmes : drink, booze, fuddle ; glose : consume alcohol; "We were up drinking all night"

### 78. `c4772a42`

Texte : Le grand portail de la cathédrale, avec ses voussures peuplées de statues et son tympan du Jugement dernier, s'ouvre au pied de la façade.

Phrase : Le grand portail de la cathédrale, avec ses voussures peuplées de statues et son tympan du **Jugement** dernier, s'ouvre au pied de la façade.

Mot : « Jugement » (lemme : jugement)

- Sens proposé : `wn30:06528783-n`
  - lemmes anglais : appraisal, estimate, estimation
  - lemmes français : appréciation, devis, estimation, estime, jugement, prévision, évaluation
  - glose anglaise : a document appraising the value of something (as for insurance or taxation)
  - hyperonyme direct : `wn30:06472025-n` ; lemmes : commercial document, commercial instrument ; glose : a document of or relating to commerce

### 79. `429712b6`

Texte : Au milieu des vagues émerge le buste d'un homme barbu qui souffle dans une conque ; le reste de son corps disparaît sous l'écume.

Phrase : le reste de son **corps** disparaît sous l'écume.

Mot : « corps » (lemme : corps)

- Sens proposé : `wn30:05216365-n`
  - lemmes anglais : body, organic structure, physical structure
  - lemmes français : body, cadavre, corps
  - glose anglaise : the entire structure of an organism (an animal, plant, or human being); "he felt as if his whole body were on fire"
  - hyperonyme direct : `wn30:00019128-n` ; lemmes : natural object ; glose : an object occurring naturally; not made by man

### 80. `e2ed23df`

Texte : Dans une gravure fantastique, une immense coquille de noix s'ouvre comme une barque, d'où sortent des rameaux qui portent des têtes humaines.

Phrase : Dans une gravure fantastique, une immense coquille de noix s'ouvre comme une barque, d'où sortent des rameaux qui portent des **têtes** humaines.

Mot : « têtes » (lemme : tête)

- Sens proposé : `wn30:09399592-n`
  - lemmes anglais : promontory, headland, head, foreland
  - lemmes français : cap, cape, chef, directeur, en-tête, fellation, fond, promontoire, récif, sep, tête, têtière
  - glose anglaise : a natural elevation (especially a rocky one that juts out into the sea)
  - hyperonyme direct : `wn30:09366317-n` ; lemmes : natural elevation, elevation ; glose : a raised or elevated geological formation

### 81. `1e915f84`

Texte : Saint Fidèle de Sigmaringen, en habit de capucin, est assommé à coups de massue par des paysans dans un village des Grisons.

Phrase : Saint Fidèle de Sigmaringen, en habit de capucin, est assommé à **coups** de massue par des paysans dans un village des Grisons.

Mot : « coups » (lemme : coup)

- Sens proposé : `wn30:15270431-n`
  - lemmes anglais : time
  - lemmes français : coup, durée, fois, heure, moment, reprise, temps, époque
  - glose anglaise : a period of time considered as a resource under your control and sufficient to accomplish something; "take time to smell the roses"; "I didn't have time to finish"; "it took more than half my time"
  - hyperonyme direct : `wn30:15113229-n` ; lemmes : time period, period of time, period ; glose : an amount of time; "a time period of 30 years"; "hastened the period of time of his recovery"; "Picasso's blue period"

### 82. `4bb217fb`

Texte : Salomé présente sur un plateau la tête de saint Jean Baptiste, qui vient d'être décapité dans sa prison.

Phrase : Salomé présente sur un plateau la tête de **saint** Jean Baptiste, qui vient d'être décapité dans sa prison.

Mot : « saint » (lemme : saint)

- Sens proposé : `wn30:10546850-n`
  - lemmes anglais : saint, holy man, holy person, angel
  - lemmes français : ange, génie, mister g, saint
  - glose anglaise : person of exceptional holiness
  - hyperonyme direct : `wn30:10138767-n` ; lemmes : good person ; glose : a person who is good to other people

### 83. `03ee1c7f`

Texte : Une femme nue est étendue de tout son long sur le flanc gauche, la tête appuyée sur son bras replié.

Phrase : Une **femme** nue est étendue de tout son long sur le flanc gauche, la tête appuyée sur son bras replié.

Mot : « femme » (lemme : femme)

- Sens proposé : `wn30:10780632-n`
  - lemmes anglais : wife, married woman
  - lemmes français : conjoint, femme, kobièta, épouse, époux
  - glose anglaise : a married woman; a man's partner in marriage
  - hyperonyme direct : `wn30:10640620-n` ; lemmes : spouse, partner, married person, mate, better half ; glose : a person's partner in marriage
  - hyperonyme direct : `wn30:10787470-n` ; lemmes : woman, adult female ; glose : an adult female person (as opposed to a man); "the woman kept house while the man hunted"

### 84. `3f33ad76`

Texte : Un jeune homme s'entretient avec un inconnu vêtu de gris ; une bourse d'or passe de main en main.

Phrase : Un jeune homme s'entretient avec un inconnu vêtu de gris ; une bourse d'or **passe** de main en main.

Mot : « passe » (lemme : passer)

- Sens proposé : `wn30:01848718-v`
  - lemmes anglais : go, go away, depart
  - lemmes français : aller, devenir, dire, disparaître, départir, faire, go, partir, passer
  - glose anglaise : move away from a place into another direction; "Go away before I start to cry"; "The train departs at noon"
  - hyperonyme direct : `wn30:02015598-v` ; lemmes : exit, go out, get out, leave ; glose : move out of or depart from; "leave the room"; "the fugitive has left the country"

### 85. `700194e5`

Texte : La ville est en liesse : feux de joie sur la place et danses populaires ; l'occasion n'est pas précisée.

Phrase : La ville est en liesse : **feux** de joie sur la place et danses populaires ;

Mot : « feux » (lemme : feu)

- Sens proposé : `wn30:03343853-n`
  - lemmes anglais : firearm, piece, small-arm
  - lemmes français : arme à feu, feu, fragment, menuiserie, morceau, ouvrage, part, pièce
  - glose anglaise : a portable gun; "he wore his firearm in a shoulder holster"
  - hyperonyme direct : `wn30:03467984-n` ; lemmes : gun ; glose : a weapon that discharges a missile at high velocity (especially from a metal tube or barrel)

### 86. `23b4de40`

Texte : Sur la table de l'alchimiste est posé un pélican naturalisé, l'oiseau au grand bec à poche, parmi les livres et les cornues.

Phrase : Sur la table de l'alchimiste est posé un pélican naturalisé, l'**oiseau** au grand bec à poche, parmi les livres et les cornues.

Mot : « oiseau » (lemme : oiseau)

- Sens proposé : `wn30:01789740-n`
  - lemmes anglais : domestic fowl, fowl, poultry
  - lemmes français : oiseau, volaille
  - glose anglaise : a domesticated gallinaceous bird thought to be descended from the red jungle fowl
  - hyperonyme direct : `wn30:01789386-n` ; lemmes : gallinaceous bird, gallinacean ; glose : heavy-bodied largely ground-feeding domestic or game birds

### 87. `6c1ccee3`

Texte : Les Israélites quittent le mont Sinaï et poursuivent leur marche dans le désert vers le pays de Canaan, l'arche portée en tête.

Phrase : Les Israélites quittent le mont Sinaï et poursuivent leur marche dans le désert vers le pays de Canaan, l'arche portée en **tête**.

Mot : « tête » (lemme : tête)

- Sens proposé : `wn30:06877578-n`
  - lemmes anglais : grimace, face
  - lemmes français : cadran, face, grimace, tranche, tête, visage
  - glose anglaise : a contorted facial expression; "she made a grimace at the prospect"
  - hyperonyme direct : `wn30:06877078-n` ; lemmes : facial expression, facial gesture ; glose : a gesture executed with the facial muscles

### 88. `90231df8`

Texte : Dans une vue topographique fidèle d'une vallée des Alpes, une cascade tombe entre des rochers, notée sur le motif avec ses chalets et ses sapins.

Phrase : Dans une **vue** topographique fidèle d'une vallée des Alpes, une cascade tombe entre des rochers, notée sur le motif avec ses chalets et ses sapins.

Mot : « vue » (lemme : vue)

- Sens proposé : `wn30:08560952-n`
  - lemmes anglais : view, eyeshot
  - lemmes français : avis, moi, opinion, penser, position, vision, vue, œil
  - glose anglaise : the range of the eye; "they were soon out of view"
  - hyperonyme direct : `wn30:08628921-n` ; lemmes : range, reach ; glose : the limits within which something can be effective; "range of motion"; "he was beyond the reach of their fire"

### 89. `e8885aff`

Texte : Sur l'étal du poissonnier, des maquereaux aux flancs rayés de bleu sont rangés tête-bêche dans une caisse.

Phrase : Sur l'étal du poissonnier, des **maquereaux** aux flancs rayés de bleu sont rangés tête-bêche dans une caisse.

Mot : « maquereaux » (lemme : maquereau)

- Sens proposé : `wn30:10433737-n`
  - lemmes anglais : pimp, procurer, panderer, pander, pandar, fancy man, ponce
  - lemmes français : barbeau, fournisseur, maquereau, procureur, proxénète, souteneur
  - glose anglaise : someone who procures customers for whores (in England they call a pimp a ponce)
  - hyperonyme direct : `wn30:09633969-n` ; lemmes : wrongdoer, offender ; glose : a person who transgresses moral or civil law

### 90. `1f46b1e6`

Texte : Dans une rue de Guibéa, à la tombée du soir, un vieillard revenant des champs s'approche du Lévite et de sa concubine assis sur la place et les invite à loger chez lui.

Phrase : Dans une rue de Guibéa, à la tombée du soir, un vieillard revenant des **champs** s'approche du Lévite et de sa concubine assis sur la place et les invite à loger chez lui.

Mot : « champs » (lemme : champ)

- Sens proposé : `wn30:07999584-n`
  - lemmes anglais : field
  - lemmes français : campagne, champ, endroit, lieu, localité, rubrique, terrain de jeu
  - glose anglaise : all of the horses in a particular horse race
  - hyperonyme direct : `wn30:07996689-n` ; lemmes : set ; glose : a group of things of the same kind that belong together and are so used; "a set of books"; "a set of golf clubs"; "a set of teeth"

### 91. `48546b4c`

Texte : Une longue galerie éclairée par de hautes fenêtres, où se promènent quelques visiteurs ; ce qu'ils regardent reste hors du cadre.

Phrase : Une longue galerie éclairée par de hautes fenêtres, où se promènent quelques **visiteurs** ;

Mot : « visiteurs » (lemme : visiteur)

- Sens proposé : `wn30:09887850-n`
  - lemmes anglais : caller, company
  - lemmes français : compagnie, entourage, entreprise, firme, société, visiteur
  - glose anglaise : a social or business visitor; "the room was a mess because he hadn't expected company"
  - hyperonyme direct : `wn30:10757193-n` ; lemmes : visitor, visitant ; glose : someone who visits

### 92. `55773721`

Texte : Sainte Barbe se tient debout près de sa tour, un livre à la main.

Phrase : Sainte Barbe se tient debout près de sa **tour**, un livre à la main.

Mot : « tour » (lemme : tour)

- Sens proposé : `wn30:07351612-n`
  - lemmes anglais : turning, turn
  - lemmes français : copeau, coup, spire, tour, tournant
  - glose anglaise : a movement in a new direction; "the turning of the wind"
  - hyperonyme direct : `wn30:07309781-n` ; lemmes : movement, motion ; glose : a natural event that involves a change in the position or location of something

### 93. `e0ca2362`

Texte : La garde d'une épée, quillons d'argent ciselés qui séparent la lame de la poignée, est montrée en gros plan.

Phrase : La garde d'une épée, quillons d'argent ciselés qui séparent la lame de la poignée, est montrée en gros **plan**.

Mot : « plan » (lemme : plan)

- Sens proposé : `wn30:05891572-n`
  - lemmes anglais : outline, schema, scheme
  - lemmes français : agissement, esquisse, mèche, plan, projet, schéma, silhouette, synopsis, ébauche
  - glose anglaise : a schematic or preliminary plan
  - hyperonyme direct : `wn30:05898568-n` ; lemmes : plan, program, programme ; glose : a series of steps to be carried out or goals to be accomplished; "they drew up a six-step plan"; "they discussed plans for a new bond issue"

### 94. `00ad7b74`

Texte : Une coupe anatomique montre une cavité nasale, ses cornets et sa cloison, sans rien du visage qui permette de dire de qui il s'agit.

Phrase : Une **coupe** anatomique montre une cavité nasale, ses cornets et sa cloison, sans rien du visage qui permette de dire de qui il s'agit.

Mot : « coupe » (lemme : coupe)

- Sens proposé : `wn30:00359822-n`
  - lemmes anglais : haircut
  - lemmes français : coiffure, coupe
  - glose anglaise : the act of cutting the hair
  - hyperonyme direct : `wn30:00359238-n` ; lemmes : cut, cutting, cutting off ; glose : the act of shortening something by chopping off the ends; "the barber gave him a good cut"

### 95. `7978ced7`

Texte : Un jeune homme s'entretient avec un inconnu vêtu de gris ; une bourse d'or passe de main en main.

Phrase : Un **jeune** homme s'entretient avec un inconnu vêtu de gris ; une bourse d'or passe de main en main.

Mot : « jeune » (lemme : jeune)

- Sens proposé : `wn30:01646941-a`
  - lemmes anglais : young, immature
  - lemmes français : immature, jeune, petit
  - glose anglaise : (used of living things especially persons) in an early period of life or development or growth; "young people"
  - hyperonyme direct : (aucun)

### 96. `f82c2c8d`

Texte : Un jeune homme goûte du bout de la langue une pincée de sel prise dans une salière et grimace devant ce goût salé.

Phrase : Un jeune homme goûte du bout de la **langue** une pincée de sel prise dans une salière et grimace devant ce goût salé.

Mot : « langue » (lemme : langue)

- Sens proposé : `wn30:07082198-n`
  - lemmes anglais : tongue
  - lemmes français : langue
  - glose anglaise : a manner of speaking; "he spoke with a thick tongue"; "she has a glib tongue"
  - hyperonyme direct : `wn30:07071483-n` ; lemmes : manner of speaking, speech, delivery ; glose : your characteristic style or manner of expressing yourself orally; "his manner of speaking was quite abrupt"; "her speech was barren of southernisms"; "I detected a slight accent in his speech"

### 97. `110e369a`

Texte : Une planche d'anatomie montre le torse d'un homme vu de dos ; aucun os n'est indiqué, seule la musculature est rendue.

Phrase : Une **planche** d'anatomie montre le torse d'un homme vu de dos ;

Mot : « planche » (lemme : planche)

- Sens proposé : `wn30:06501622-n`
  - lemmes anglais : plank
  - lemmes français : panneau, planche
  - glose anglaise : an endorsed policy in the platform of a political party
  - hyperonyme direct : `wn30:06656408-n` ; lemmes : policy ; glose : a line of argument rationalizing the course of action of a government; "they debated the policy or impolicy of the proposed legislation"

### 98. `92940d75`

Texte : Saint Fidèle de Sigmaringen, en habit de capucin, est assommé à coups de massue par des paysans dans un village des Grisons.

Phrase : Saint Fidèle de Sigmaringen, en habit de capucin, est assommé à **coups** de massue par des paysans dans un village des Grisons.

Mot : « coups » (lemme : coup)

- Sens proposé : `wn30:07298982-n`
  - lemmes anglais : shock, blow
  - lemmes français : choc, châtaigne, concussion, coup, marron, secousse, sidération, souffler
  - glose anglaise : an unpleasant or disappointing surprise; "it came as a shock to learn that he was injured"
  - hyperonyme direct : `wn30:07298154-n` ; lemmes : surprise ; glose : a sudden unexpected event

### 99. `8021ba51`

Texte : Sur la table de l'alchimiste repose un « pélican », flacon de verre dont les deux bras recourbés ramènent dans la panse le liquide distillé.

Phrase : Sur la table de l'alchimiste repose un « pélican », flacon de verre dont les deux **bras** recourbés ramènent dans la panse le liquide distillé.

Mot : « bras » (lemme : bras)

- Sens proposé : `wn30:10153414-n`
  - lemmes anglais : guy, cat, hombre, bozo
  - lemmes français : bozo, bras, chat, gars, homme, individu, mec, mâle, pinpin, rosse, type
  - glose anglaise : an informal term for a youth or man; "a nice guy"; "the guy's only doing it for some doll"
  - hyperonyme direct : `wn30:10287213-n` ; lemmes : man, adult male ; glose : an adult person who is male (as opposed to a woman); "there were two women and six men on the bus"

### 100. `59820b6d`

Texte : Le prophète Isaïe est agenouillé près d'un autel où brûle un feu ; un ange se tient derrière lui.

Phrase : un ange se **tient** derrière lui.

Mot : « tient » (lemme : tenir)

- Sens proposé : `wn30:01205153-v`
  - lemmes anglais : carry, hold
  - lemmes français : porter, retenir, tenir
  - glose anglaise : drink alcohol without showing ill effects; "He can hold his liquor"; "he had drunk more than he could carry"
  - hyperonyme direct : `wn30:01171183-v` ; lemmes : drink, booze, fuddle ; glose : consume alcohol; "We were up drinking all night"

### 101. `c7dcbbf1`

Texte : Un vieil homme serre dans ses bras son jeune compagnon et l'embrasse sur la joue.

Phrase : Un vieil homme serre dans ses bras son jeune compagnon et l'embrasse sur la **joue**.

Mot : « joue » (lemme : joue)

- Sens proposé : `wn30:05559727-n`
  - lemmes anglais : buttock, cheek
  - lemmes français : fesse, joue, toupet
  - glose anglaise : either of the two large fleshy masses of muscular tissue that form the human rump
  - hyperonyme direct : `wn30:05220461-n` ; lemmes : body part ; glose : any part of an organism such as an organ or extremity

### 102. `6efa1dda`

Texte : Un soldat est tombé au sol, une flèche plantée dans la terre près de lui ; on ne sait s'il est touché.

Phrase : Un soldat est **tombé** au sol, une flèche plantée dans la terre près de lui ; on ne sait s'il est touché.

Mot : « tombé » (lemme : tomber)

- Sens proposé : `wn30:00345000-v`
  - lemmes anglais : befall, bechance, betide
  - lemmes français : tomber
  - glose anglaise : become of; happen to; "He promised that no harm would befall her"; "What has become of my children?"
  - hyperonyme direct : `wn30:00339934-v` ; lemmes : happen, hap, go on, pass off, occur, pass, fall out, come about, take place ; glose : come to pass; "What is happening?"; "The meeting took place off without an incidence"; "Nothing occurred that seemed important"

### 103. `61eeff6e`

Texte : Des cavaliers escortent un convoi de chariots de vivres jusqu'au camp de leur propre armée, sous les acclamations des soldats.

Phrase : Des **cavaliers** escortent un convoi de chariots de vivres jusqu'au camp de leur propre armée, sous les acclamations des soldats.

Mot : « cavaliers » (lemme : cavalier)

- Sens proposé : `wn30:06394564-n`
  - lemmes anglais : rider
  - lemmes français : cavalier
  - glose anglaise : a clause that is appended to a legislative bill
  - hyperonyme direct : `wn30:06392935-n` ; lemmes : article, clause ; glose : a separate section of a legal document (as a statute or contract or will)

### 104. `1eb00b4a`

Texte : Une femme est étendue sur un lit, sous un drap qui ne permet pas de voir si elle repose sur le dos ou sur le flanc.

Phrase : Une femme est étendue sur un lit, sous un drap qui ne permet pas de voir si elle **repose** sur le dos ou sur le flanc.

Mot : « repose » (lemme : reposer)

- Sens proposé : `wn30:00199309-v`
  - lemmes anglais : qualify, restrict
  - lemmes français : caractériser, demeurer, distinguer, définir, limiter, mentionner, paraître, privilégier, qualifier, reposer, ressembler, restreindre, réduire
  - glose anglaise : make more specific; "qualify these remarks"
  - hyperonyme direct : `wn30:00169806-v` ; lemmes : modify ; glose : make less severe or harsh or extreme; "please modify this letter to make it more polite"; "he modified his views on same-gender marriage"

### 105. `cc90d4ba`

Texte : Les Israélites quittent le mont Sinaï et poursuivent leur marche dans le désert vers le pays de Canaan, l'arche portée en tête.

Phrase : Les Israélites quittent le mont Sinaï et poursuivent leur marche dans le désert vers le **pays** de Canaan, l'arche portée en tête.

Mot : « pays » (lemme : pays)

- Sens proposé : `wn30:03365592-n`
  - lemmes anglais : floor, flooring
  - lemmes français : minimum, niveau, pays, plancher, sol, étage
  - glose anglaise : the inside lower horizontal surface (as of a room, hallway, tent, or other structure); "they needed rugs to cover the bare floors"; "we spread our sleeping bags on the dry floor of the tent"
  - hyperonyme direct : `wn30:03536348-n` ; lemmes : horizontal surface, level ; glose : a flat surface at right angles to a plumb line; "park the car on the level"

### 106. `cafab942`

Texte : Une affiche de planning familial montre une jeune femme tenant une plaquette de pilules contraceptives, à côté d'un préservatif et d'un calendrier du cycle.

Phrase : Une affiche de planning familial montre une jeune femme **tenant** une plaquette de pilules contraceptives, à côté d'un préservatif et d'un calendrier du cycle.

Mot : « tenant » (lemme : tenir)

- Sens proposé : `wn30:01205153-v`
  - lemmes anglais : carry, hold
  - lemmes français : porter, retenir, tenir
  - glose anglaise : drink alcohol without showing ill effects; "He can hold his liquor"; "he had drunk more than he could carry"
  - hyperonyme direct : `wn30:01171183-v` ; lemmes : drink, booze, fuddle ; glose : consume alcohol; "We were up drinking all night"

### 107. `24226210`

Texte : Un lutteur saisit à deux mains la tête de son adversaire et la serre entre ses paumes.

Phrase : Un lutteur saisit à deux mains la **tête** de son adversaire et la serre entre ses paumes.

Mot : « tête » (lemme : tête)

- Sens proposé : `wn30:05290756-n`
  - lemmes anglais : head
  - lemmes français : cape, chef, directeur, en-tête, fellation, fond, sep, tête, têtière
  - glose anglaise : that part of a skeletal muscle that is away from the bone that it moves
  - hyperonyme direct : `wn30:05225602-n` ; lemmes : structure, anatomical structure, complex body part, bodily structure, body structure ; glose : a particular complex anatomical part of a living thing; "he has good bone structure"

### 108. `de3ff2a4`

Texte : Saint Fidèle de Sigmaringen, en habit de capucin, est assommé à coups de massue par des paysans dans un village des Grisons.

Phrase : Saint Fidèle de Sigmaringen, en habit de capucin, est assommé à **coups** de massue par des paysans dans un village des Grisons.

Mot : « coups » (lemme : coup)

- Sens proposé : `wn30:00357275-n`
  - lemmes anglais : pinch, tweak
  - lemmes français : chique, coup, pointe
  - glose anglaise : a squeeze with the fingers
  - hyperonyme direct : `wn30:00357023-n` ; lemmes : squeeze, squeezing ; glose : the act of gripping and pressing firmly; "he gave her cheek a playful squeeze"

### 109. `2b78ef0b`

Texte : L'arche de Noé flotte au loin, minuscule, sur une immense étendue d'eau ; au premier plan, des noyés et des maisons englouties occupent toute la vue.

Phrase : L'arche de Noé flotte au loin, minuscule, sur une immense étendue d'eau ; au premier **plan**, des noyés et des maisons englouties occupent toute la vue.

Mot : « plan » (lemme : plan)

- Sens proposé : `wn30:03955296-n`
  - lemmes anglais : plane, planer, planing machine
  - lemmes français : aéroplane, plaine, plan, platane, projet, rabot, raboteuse
  - glose anglaise : a power tool for smoothing or shaping wood
  - hyperonyme direct : `wn30:03997484-n` ; lemmes : power tool ; glose : a tool driven by a motor

### 110. `8af48bb1`

Texte : Une figure allégorique de la Tragédie, femme majestueuse chaussée de cothurnes, tient un poignard ensanglanté et un sceptre, des couronnes renversées à ses pieds.

Phrase : Une figure allégorique de la Tragédie, femme majestueuse chaussée de cothurnes, tient un poignard ensanglanté et un **sceptre**, des couronnes renversées à ses pieds.

Mot : « sceptre » (lemme : sceptre)

- Sens proposé : `wn30:07267461-n`
  - lemmes anglais : mace
  - lemmes français : macis, sceptre
  - glose anglaise : a ceremonial staff carried as a symbol of office or authority
  - hyperonyme direct : `wn30:07267160-n` ; lemmes : staff ; glose : a rod carried as a symbol

### 111. `ab0c2efa`

Texte : La garde d'une épée, quillons d'argent ciselés qui séparent la lame de la poignée, est montrée en gros plan.

Phrase : La garde d'une épée, quillons d'argent ciselés qui **séparent** la lame de la poignée, est montrée en gros plan.

Mot : « séparent » (lemme : séparer)

- Sens proposé : `wn30:02030158-v`
  - lemmes anglais : separate, part, split
  - lemmes français : diviser, séparer, trier
  - glose anglaise : go one's own way; move apart; "The friends separated after the party"
  - hyperonyme direct : `wn30:01831531-v` ; lemmes : move ; glose : move so as to change position, perform a nontranslational motion; "He moved his hand slightly to the right"

### 112. `ba527f0d`

Texte : Sainte Barbe, agenouillée dans sa tour percée de trois fenêtres, reçoit le baptême : un prêtre verse l'eau sur sa tête.

Phrase : Sainte Barbe, agenouillée dans sa tour percée de trois fenêtres, **reçoit** le baptême : un prêtre verse l'eau sur sa tête.

Mot : « reçoit » (lemme : recevoir)

- Sens proposé : `wn30:00054628-v`
  - lemmes anglais : beget, get, engender, father, mother, sire, generate, bring forth
  - lemmes français : avoir, concevoir, devenir, donner naissance à, engendrer, générer, mère, obtenir, père, recevoir, rendre, reproduire, être
  - glose anglaise : make children; "Abraham begot Isaac"; "Men often father children but don't recognize them"
  - hyperonyme direct : `wn30:01617192-v` ; lemmes : make, create ; glose : make or cause to be or to become; "make a mess in one's office"; "create a furor"

### 113. `4f0892f4`

Texte : Depuis le pont d'un navire en détresse, un marin tire une fusée de signalisation qui monte dans la nuit en une traînée rouge.

Phrase : Depuis le pont d'un navire en détresse, un marin **tire** une fusée de signalisation qui monte dans la nuit en une traînée rouge.

Mot : « tire » (lemme : tirer)

- Sens proposé : `wn30:01582645-v`
  - lemmes anglais : trace, draw, line, describe, delineate
  - lemmes français : dessiner, tirer
  - glose anglaise : make a mark or lines on a surface; "draw a line"; "trace the outline of a figure in the sand"
  - hyperonyme direct : `wn30:00508032-v` ; lemmes : mark ; glose : make or leave a mark on; "the scouts marked the trail"; "ash marked the believers' foreheads"

### 114. `9f9b55da`

Texte : Marie Madeleine se tient seule, debout, son vase d'onguent à la main, devant un fond d'or.

Phrase : Marie Madeleine se tient seule, debout, son vase d'onguent à la main, devant un **fond** d'or.

Mot : « fond » (lemme : fond)

- Sens proposé : `wn30:05933834-n`
  - lemmes anglais : background, ground
  - lemmes français : antécédent, arrière-plan, contexte, expérience, fond, formation, masse, milieu, origine, sol, terre
  - glose anglaise : the part of a scene (or picture) that lies behind objects in the foreground; "he posed her against a background of rolling hills"
  - hyperonyme direct : `wn30:05933246-n` ; lemmes : view, aspect, prospect, scene, vista, panorama ; glose : the visual percept of a region; "the most desirable feature of the park are the beautiful views"

### 115. `ab401ee4`

Texte : Le petit portail d'une chapelle de campagne, avec son tympan sculpté, s'ouvre au pied de la façade.

Phrase : Le petit portail d'une chapelle de **campagne**, avec son tympan sculpté, s'ouvre au pied de la façade.

Mot : « campagne » (lemme : campagne)

- Sens proposé : `wn30:08506641-n`
  - lemmes anglais : battlefield, battleground, field of battle, field of honor, field
  - lemmes français : campagne, champ, champ de bataille, endroit, lieu, localité, rubrique, terrain de jeu
  - glose anglaise : a region where a battle is being (or has been) fought; "they made a tour of Civil War battlefields"
  - hyperonyme direct : `wn30:08673395-n` ; lemmes : tract, piece of land, piece of ground, parcel of land, parcel ; glose : an extended area of land

### 116. `3f03d10e`

Texte : Un cavalier est tombé de son cheval sur une route poussiéreuse ; ses compagnons se penchent sur lui.

Phrase : Un cavalier est tombé de son cheval sur une **route** poussiéreuse ; ses compagnons se penchent sur lui.

Mot : « route » (lemme : route)

- Sens proposé : `wn30:09387222-n`
  - lemmes anglais : path, track, course
  - lemmes français : chemin, coulisse, cours, empreinte, impression, parcours, piste, plage, plat, route, trace, track, trajectoire, trajet, voie
  - glose anglaise : a line or route along which something travels or moves; "the hurricane demolished houses in its path"; "the track of an animal"; "the course of the river"
  - hyperonyme direct : `wn30:08593262-n` ; lemmes : line ; glose : a spatial location defined by a real or imaginary unidimensional extent

### 117. `d40581c9`

Texte : Un séraphin, tenant des pinces, pose sur les lèvres du prophète Isaïe une braise ardente prise sur l'autel.

Phrase : Un séraphin, **tenant** des pinces, pose sur les lèvres du prophète Isaïe une braise ardente prise sur l'autel.

Mot : « tenant » (lemme : tenir)

- Sens proposé : `wn30:01205153-v`
  - lemmes anglais : carry, hold
  - lemmes français : porter, retenir, tenir
  - glose anglaise : drink alcohol without showing ill effects; "He can hold his liquor"; "he had drunk more than he could carry"
  - hyperonyme direct : `wn30:01171183-v` ; lemmes : drink, booze, fuddle ; glose : consume alcohol; "We were up drinking all night"

### 118. `11058068`

Texte : Marie Madeleine, son vase d'onguent à la main, parfume les pieds du Christ à la table de Simon le pharisien.

Phrase : Marie Madeleine, son vase d'onguent à la main, parfume les pieds du Christ à la **table** de Simon le pharisien.

Mot : « table » (lemme : table)

- Sens proposé : `wn30:04379243-n`
  - lemmes anglais : table
  - lemmes français : liste, table, tableau
  - glose anglaise : a piece of furniture having a smooth flat top that is usually supported by one or more vertical legs; "it was a sturdy table"
  - hyperonyme direct : `wn30:03405725-n` ; lemmes : furniture, piece of furniture, article of furniture ; glose : furnishings that make a room or other area ready for occupancy; "they had too much furniture for the small apartment"; "there was only one piece of furniture in the room"

### 119. `0aa24220`

Texte : Une figure allégorique de la Fureur poétique : un jeune homme ailé, couronné de laurier, le regard levé, saisi par l'inspiration, écrit sous la dictée du ciel.

Phrase : Une figure allégorique de la Fureur poétique : un **jeune** homme ailé, couronné de laurier, le regard levé, saisi par l'inspiration, écrit sous la dictée du ciel.

Mot : « jeune » (lemme : jeune)

- Sens proposé : `wn30:00818008-a`
  - lemmes anglais : new, young
  - lemmes français : jeune, nouveau, petit
  - glose anglaise : (of crops) harvested at an early stage of development; before complete maturity; "new potatoes"; "young corn"
  - hyperonyme direct : (aucun)

### 120. `9c84f763`

Texte : Saint Fidèle de Sigmaringen, en habit de capucin, se tient parmi des frères agenouillés ; le livre qu'il tient est fermé et sans titre.

Phrase : Saint Fidèle de Sigmaringen, en **habit** de capucin, se tient parmi des frères agenouillés ;

Mot : « habit » (lemme : habit)

- Sens proposé : `wn30:05669034-n`
  - lemmes anglais : habit, wont
  - lemmes français : coutume, habit, habitude, marotte, mode, usance
  - glose anglaise : an established custom; "it was their habit to dine at 7 every evening"
  - hyperonyme direct : `wn30:05667404-n` ; lemmes : custom, tradition ; glose : a specific practice of long standing
