import json, sys
from collections import Counter
D = sys.argv[1]
M, R, I = "lecture_premiere_maintenue", "revisee_apres_avis", "incertain_persistant"
# Révisions et précisions de justification ; tout le reste est repris tel quel de la lecture première.
rev = {
 "5cfd1f4b": ("incertain", "non", R, "R2bis : l'avis qui donne « champ » pour le corps algébrique rappelle un emploi possible de « champ » comme calque régional (francophonie canadienne), alors que le français standard dit « corps ». Je ne peux pas vérifier cette attestation dans le périmètre autorisé : le doute porte sur l'existence de ce calque, d'où E1 incertain. E2 non : ici, une terre cultivée."),
 "e22b7de6": ("incertain", "non", R, "R4 appliquée de façon cohérente, à la suite de l'avis sur la « cour de ferme ». « Cour » désigne l'espace clos d'une ferme où vivent les volailles, un emploi voisin de l'enclos à bêtes, alors que le terme propre est « basse-cour ». Même traitement que passer et vue. E2 non : ici, une cour pavée où l'on joue."),
 "410b9e0e": ("oui", "incertain", R, "R10, à la suite de l'avis qui lit « visage sec » comme l'air du visage. « Sec », dit d'un visage, signifie aussi « dur, sans émotion », et l'absence de deuil est justement l'apparence que donne Ézéchiel. Mais « sans voile ni cendre » soutient aussi la lecture physique (sans larmes). Les deux lectures restent ouvertes."),
 "60b4c8ce": ("oui", "incertain", R, "R10, à la suite de l'avis qui juge la dérive plausible pour une arche. Le synset comprend « be adrift » et un exemple statique (« adrift on the open sea ») : il couvre donc un bateau livré aux eaux, sans mouvement exprès, ce qu'est l'arche. Mais « paisiblement » et « eau calme » orientent vers le simple fait d'être à flot."),
}
# Lectures maintenues pour lesquelles une réponse aux avis est utile.
note = {
 "110e369a": "Avis lu : « calque rare », sans attestation. Je ne connais pas d'emploi politique de « planche », donc R2bis ne s'applique pas.",
 "cb90fcf6": "Avis lu : « vieilli » ne retire pas l'attestation (R3) ; l'emploi technique en paléographie est vivant.",
 "6efa1dda": "Avis lus : les deux jugent « tomber sur » douteux, sans argument précis. « Un malheur lui tombe dessus » et « le sort tombe sur lui » expriment bien « arriver à, échoir ».",
 "700194e5": "Avis lus : jugé douteux sans argument. « Feu » au sens de revolver est un argot attesté dans les dictionnaires.",
 "b4e5c0ce": "Avis lu : l'E2 incertain (« maintien simple ») ne me convainc pas, car la glose vise le fait de porter un poids comme un support, et le texte dit seulement que l'homme a la feuille en main.",
 "3f03d10e": "Avis lu : le rapprochement entre la route et le parcours reste général ; la route poussiéreuse est une voie matérielle.",
 "e112def9": "Avis lu : rare ne veut pas dire non attesté (R3).",
 "c61e8b14": "Avis lus : les deux mettent E2 incertain. L'exemple « hold in place » demande que l'objet soit tenu dans une position ; ici la joue est serrée, pas placée. Je maintiens non.",
 "e3b181c5": "Avis lu : l'objection « douteux seul » relève de R3 : dans « prêter la main », c'est le mot qui porte le sens d'aide.",
 "c1cb0368": "Avis lus : ils confirment que « taille » désigne l'action. Je ne trouve aucun emploi voisin attesté pour les rameaux coupés, donc R4 ne s'applique pas.",
 "6c1ccee3": "Avis lu : un E1 non sans argument ; « faire une drôle de tête » reste attesté.",
 "6a1d439f": "Avis lus : « tenir qqn éveillé » exprime un maintien, qui relève du synset keep, pas la causation que décrit la glose.",
 "dc756606": "Avis lu : le pronominal « se tendre » appartient au lemme tendre (R3).",
 "1f46b1e6": "Avis lu : un non sans argument ; « jouer le champ » est du vocabulaire du turf.",
 "48546b4c": "Avis lu : l'E2 oui repose sur le sens général (une personne en visite), qui est celui de l'hyperonyme et non celui de ce synset.",
 "0aa24220": "Avis lu : « jeunes carottes », « jeunes pousses » sont courants.",
 "dfe987e2": "Avis lus : la question de savoir si « mon homme » vaut « petit ami » ou « compagnon » ne change pas E1 : la glose dit « lover », et l'emploi familier y entre.",
 "55773721": "Avis lu : « prendre un mauvais tour » est attesté (R3, R5).",
 "d82c2ad3": "Avis lus : « tapis à figures » et « figures » d'un décor sont attestés (R3).",
 "c7dcbbf1": "Avis lu : « joues » pour fesses n'a pas d'attestation, seul le dérivé argotique « joufflu » existe. Je maintiens non.",
 "76655ad4": "Avis lu : « corps du texte » désigne l'étendue principale d'un texte, pas son cœur essentiel ; R4 ne s'applique pas.",
 "a5b1896c": "Avis lu : il ne donne aucune attestation d'« image » pour la transformation.",
 "816d1520": "Avis lus : « un être humain est un animal » ne suffit pas. Les lemmes hide et pelt désignent la peau ou la fourrure d'une bête, et la peau humaine a son propre synset (R12).",
 "bf904914": "Avis lus : les deux mettent incertain parce qu'il existe un synset plus fin (buckler). La consigne R11 donne oui quand la glose générale couvre l'emploi, et le synset n'est pas restreint à un autre référent.",
 "d977ab26": "Avis lus : un os comme organe et le tissu osseux sont deux synsets distincts.",
 "72f91adf": "Avis lu : l'E2 oui ne traite pas l'écart entre l'intransitif et le transitif causatif (R6).",
 "c889bd52": "Avis lu : la nuance entre sauvage et domestique est décisive. Le hog castrable de la glose est le porc d'élevage, et le sanglier a son propre synset (R8).",
}
for n in ("fr","en"):
    prem = json.load(open(f"{D}/phase1/lecture_premiere_{n}.json"))
    ids = [x["element"]["id"] for x in json.load(open(f"{D}/phase2/avis_{n}.json"))]
    assert sorted(ids) == sorted(x["id"] for x in prem)
    out = []
    for p in prem:
        i = p["id"]
        if i in rev:
            e1, e2, o, j = rev[i]
        else:
            e1, e2 = p["e1"], p.get("e2")
            j = p["justification"] + ((" " + note[i]) if i in note else "")
            o = I if "incertain" in (e1, e2) else M
        d = {"id": i, "e1": e1}
        if e1 != "non": d["e2"] = e2
        d["justification"] = j; d["origine"] = o
        out.append(d)
    json.dump(out, open(f"{D}/phase2/decision_finale_{n}.json","w"), ensure_ascii=False, indent=1)
    print(n, "E1", dict(Counter(x["e1"] for x in out)), "E2", dict(Counter(x["e2"] for x in out if "e2" in x)), "origine", dict(Counter(x["origine"] for x in out)))
