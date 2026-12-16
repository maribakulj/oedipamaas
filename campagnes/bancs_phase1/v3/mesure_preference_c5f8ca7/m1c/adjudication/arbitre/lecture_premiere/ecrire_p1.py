import json, sys
D = sys.argv[1]
def e(i, e1, e2, j):
    d = {"id": i, "e1": e1}
    if e1 != "non":
        d["e2"] = e2
    d["justification"] = j
    return d
fr = [
 e("dfe987e2","oui","non","R3 : « son homme » (fam.) = l'amant, le compagnon, est attesté. R7 : ici « un homme » est l'homme adulte générique ; le couple est suggéré par « leur âne », mais le sens employé n'est pas « amant »."),
 e("5cfd1f4b","non",None,"R2 : la structure algébrique « field » se dit « corps » en français ; « champ » (de vecteurs, etc.) est une autre notion. Sens rattaché par l'alignement anglais."),
 e("48546b4c","oui","non","R3 : « visiteur » = personne qui vient voir quelqu'un (recevoir un visiteur). R8 : ici, ce sont des visiteurs d'un lieu (une galerie), pas des visiteurs reçus par une personne ; c'est le sens général de l'hyperonyme (visitor), pas celui-ci."),
 e("e3b181c5","oui","non","R3 : « main » = aide, assistance, attesté dans « prêter la main, donner la main à qqn » (TLF, sens symbolique). R7 : ici, partie du corps."),
 e("6c1ccee3","oui","non","R3 : « faire une tête, une drôle de tête » (fam.) = mine, grimace. R9 : « en tête » = à l'avant de la colonne, locution sans rapport avec l'expression du visage."),
 e("3f33ad76","incertain","non","R4 : doute réel ; « passer » = aller d'un lieu à un autre est attesté, mais le noyau de la glose (s'en aller, partir) ne se rend par « passer » que dans « passer son chemin ». R8 : « passer de main en main » = être transmis d'un détenteur à l'autre (transfert), pas s'éloigner d'un lieu."),
 e("d82c2ad3","oui","non","R3 : « figure » = dessin, motif décoratif (tapis à figures, figures géométriques d'un décor). R8 : une « figure allégorique » est une personnification, un personnage représenté, pas un ornement ou un motif."),
 e("60b4c8ce","oui","non","R3 : « flotter » = être porté et entraîné par l'eau ou l'air (aller au gré des flots, drapeau qui flotte). R8 : « flotte paisiblement sur une eau calme » désigne le fait d'être à flot, pas un déplacement par un courant ; « calme » et « paisiblement » vont contre la dérive."),
 e("76655ad4","non",None,"R2 : « corps » n'a pas en français le sens de fond essentiel d'une idée (gist, cœur du sujet) ; « corps du texte » (partie principale) et « ce vin a du corps » sont d'autres sens. Rattachement par body/substance."),
 e("700194e5","oui","non","R3 : « feu » = arme à poing, pistolet (argot : « sortir son feu ») est attesté. R7 : ici, « feux de joie », c'est-à-dire des brasiers."),
 e("b4e5c0ce","oui","non","R3 : « tenir » = soutenir, porter le poids (ce clou tient le miroir). R8 : « tient une feuille » = l'a dans la main (avoir en main, en prise), un synset voisin mais distinct ; le poids porté n'est pas ce qu'on dit."),
 e("cb90fcf6","oui","non","R3 : « main » = écriture d'un scripteur (paléographie, codicologie : « manuscrit copié par deux mains »), un sens technique attesté. R7 : « à la main » = dans la main (partie du corps)."),
 e("d8bd89bf","oui","incertain","R3 : « le sol de la pièce » = plancher. R10 : la glose est plus étroite que l'emploi ; « vers le sol » vise la surface au-dessous sans préciser intérieur ni extérieur, et le texte ne dit pas si la scène est en intérieur."),
 e("a5b1896c","non",None,"R2 : la transformation géométrique se dit « réflexion » ou « symétrie » ; en mathématiques, « image » désigne l'image d'un point par une application, une autre notion. Le reflet dans un miroir relève d'un autre synset."),
 e("872c25a3","incertain","non","R4 : doute réel ; « vue de l'esprit », « vues » = représentation mentale, conception, mais pas l'« image mentale vive » (apparition) qui se dit « vision ». R7 : « occupent toute la vue » = le champ visuel."),
 e("c61e8b14","oui","non","R3 : « tenir » = maintenir dans un état ou une position (tenir la porte ouverte). R8 : « se tient la joue à deux mains » = la serre, l'enserre de ses mains (avoir en main), sans la maintenir dans un état."),
 e("410b9e0e","oui","non","R3 : « visage » = air, physionomie (faire bon visage, un visage sévère). R8 : « le visage sec » = sans larmes ; le prédicat porte sur le visage physique, et « sans voile ni cendre » le confirme (des marques matérielles du deuil)."),
 e("6efa1dda","oui","non","R3 : « tomber sur qqn » = échoir, arriver à (le sort, le malheur tombe sur lui). R7 : ici, chute physique au sol."),
 e("6a1d439f","non",None,"R2 : la glose est causative (faire passer dans un état ou une position, « get someone into trouble ») ; « tenir » exprime le maintien, pas le changement causé. « se tient derrière » = se trouve debout."),
 e("c7dcbbf1","non",None,"R2 : « joue » ne désigne pas la fesse en français ; c'est l'anglais « cheek » qui a ce sens. Rattachement par l'alignement."),
 e("0aa24220","oui","non","R3 : « jeune » se dit des légumes récoltés avant maturité (jeunes carottes, jeunes pousses). R7 : ici, l'âge d'une personne."),
 e("dc756606","oui","non","R3 : « (se) tendre » = devenir tendu (la corde se tend, les muscles se tendent). R7 : ici, « tendre qqch à qqn » = présenter, avancer vers lui."),
 e("110e369a","non",None,"R2 : « planche » n'a pas le sens politique de « plank » (point d'un programme) ; on dit « point, volet du programme ». Rattachement par l'alignement anglais."),
 e("55773721","oui","non","R3 + R5 : « tour » (masc.) = mouvement circulaire, tournure, changement de direction (prendre un autre tour) est attesté. R7 : ici, « sa tour » (fém.), l'édifice, homonyme."),
 e("e22b7de6","non",None,"R2 : la notion d'enclos pour les animaux se dit « basse-cour », « enclos », « parc » ; « cour » seul est l'espace entouré de bâtiments, où des animaux peuvent se trouver, mais ce n'est pas un enclos à bêtes."),
 e("c1cb0368","non",None,"R2 : « taille » désigne l'action ou la saison de tailler (la taille des rosiers), ou le taillis ; les rameaux coupés sont des « bois de taille », des « sarments », pas « une taille »."),
 e("e112def9","oui","non","R3 : « livre » s'emploie pour la livre-force en technique (pression en « livres par pouce carré »). R7 : ici, un livre (ouvrage)."),
 e("1f46b1e6","oui","non","R3 : le « champ » des chevaux au départ d'une course (turf : « jouer le champ ») est attesté. R7 : ici, les terres cultivées."),
 e("3f03d10e","oui","non","R3 : « route » = trajectoire, cap suivi (la route d'un navire, des oiseaux migrateurs). R8 : « une route poussiéreuse » = voie aménagée, un objet concret (road), pas la ligne abstraite d'un déplacement."),
]
en = [
 e("816d1520","oui","non","R3: skin = hide or pelt of an animal is a sense of « skin ». R8 : la peau d'un nu humain relève du synset de la peau (tegument, cutis) ; les lemmes hide et pelt restreignent ce synset à la peau ou la fourrure d'un animal, ce qui donne un autre référent."),
 e("33b43dcc","oui","incertain","R3 : way = direction, route vers un lieu. R10 : doute réel ; l'idiome « on the way » vise le parcours (pendant le voyage) plus que la ligne menant au Sinaï. La glose couvre la route vers le Sinaï, mais pas nettement l'emploi aspectuel."),
 e("c889bd52","oui","non","R3 : boar = verrat (porc domestique mâle non castré). R8 : le sanglier d'Adonis est un animal sauvage (wild boar, Sus scrofa), un synset distinct."),
 e("72f91adf","oui","non","R3 : ring = sonner (intransitif, the bells rang). R6 : ici, l'emploi est transitif causatif (le boulanger fait sonner la cloche) ; ce sens voisin est distinct, avec une autre structure argumentale."),
 e("bf904914","oui","oui","R3. R11 : glose générale (a protective covering or structure) qui couvre le bouclier de Minerve ; les lemmes français (bouclier, écu) le confirment. Ce n'est pas le synset le plus fin (buckler), mais l'emploi est couvert."),
 e("d977ab26","oui","non","R3 : bone = tissu osseux. R8 : « thigh-bone » désigne un os individuel (le fémur), un nom comptable, pas la matière osseuse."),
 e("16bf5c99","oui","incertain","R3. R10 : doute réel ; « spread their protection over » est figuré, entre « étendre sur, couvrir » (un manteau protecteur) et « distribuer, répandre largement » ; les bénéficiaires sont regroupés et non dispersés, ce qui affaiblit la glose sans l'exclure."),
]
for n,v in (("fr",fr),("en",en)):
    ids = [x["id"] for x in json.load(open(f"{D}/premiere_lecture_{n}.json"))]
    assert [x["id"] for x in v] == ids, n
    json.dump(v, open(f"{D}/lecture_premiere_{n}.json","w"), ensure_ascii=False, indent=1)
    from collections import Counter
    print(n, Counter(x["e1"] for x in v), Counter(x.get("e2") for x in v if "e2" in x))
