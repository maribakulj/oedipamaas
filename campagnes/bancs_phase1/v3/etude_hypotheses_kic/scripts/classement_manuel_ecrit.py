"""Classement manuel (fait à la main par l'agent python-engineer, d'après la phrase du texte et la glose WordNet du sens employé) de l'échantillon tiré par
q2_classement.py --tirer (graine 20261207). Critères :
  plausible : la glose décrit ce que le mot désigne dans cette phrase ;
  douteux   : sens voisin mais pas celui du texte (même champ, sens plus étroit ou figuré, ou la phrase ne tranche pas) ;
  absurde   : la glose désigne autre chose (autre domaine, autre entité) que ce que le mot désigne dans la phrase.
Le classement est un jugement ; il n'a pas été relu par un second annotateur (limite).
    python3 -I classement_manuel_ecrit.py SORTIE_DIR"""
import json, sys
D = sys.argv[1]
ech = json.load(open(D + "/echantillon_manuel_a_classer.json", encoding="utf-8"))
# (indice, mot attendu, classe, raison)
L = [
 (0, "bâtir", "douteux", "build « develop and grow » : sens figuré voisin de construire ; la tour est construite"),
 (1, "tombe", "plausible", "tombe = tomb/grave"), (2, "pomme", "plausible", "apple"),
 (3, "eau", "absurde", "« water supply, water system » : une installation ; le texte verse de l'eau"),
 (4, "cheval", "absurde", "pièce d'échecs (cavalier) pour le cheval du chevalier"),
 (5, "verser", "plausible", "pour : verser l'eau"),
 (6, "nu", "douteux", "« nude painting » : le genre du nu, alors que le texte dit des figures nues"),
 (7, "veiller", "douteux", "watch « observe with attention » : voisin de veiller sur (watch over)"),
 (8, "tombe", "plausible", "tomb/grave"), (9, "nu", "douteux", "comme 6"),
 (10, "chevalier", "absurde", "pièce d'échecs pour un chevalier"), (11, "cheval", "absurde", "pièce d'échecs pour le cheval"),
 (12, "dévorer", "plausible", "devour"), (13, "maçon", "absurde", "Freemason (franc-maçon) pour des maçons qui bâtissent"),
 (14, "bague", "absurde", "baguage d'oiseau pour un anneau"), (15, "ange", "absurde", "Angel Falls (chutes) pour un ange"),
 (16, "dame", "plausible", "dame = lady"), (17, "bataille", "absurde", "« energetic attempt » pour une bataille (peintre de batailles)"),
 (18, "remettre", "absurde", "hand « guide or usher somewhere » pour remettre une bague"), (19, "veiller", "douteux", "comme 7"),
 (20, "ange", "absurde", "chutes Angel"), (21, "bassin", "plausible", "basin : récipient"),
 (22, "ange", "absurde", "chutes Angel"), (23, "foudre", "plausible", "lightning"), (24, "voilier", "plausible", "sailing vessel"),
 (25, "veiller", "douteux", "comme 7"), (26, "servante", "plausible", "maid"), (27, "rive", "plausible", "riverbank"),
 (28, "donner", "douteux", "give « proffer a body part » : transfert voisin, sens restreint à une partie du corps"),
 (29, "voilier", "plausible", "sailing vessel"), (30, "tuer", "plausible", "slay/murder"),
 (31, "bague", "absurde", "baguage d'oiseau"), (32, "fille", "douteux", "« daughter/girl » (descendante) pour une jeune fille"),
 (33, "dame", "plausible", "lady"), (34, "bague", "absurde", "baguage d'oiseau"),
 (35, "homme", "douteux", "« boyfriend, fellow, beau » pour jeune homme : voisin, pas le sens de homme"),
 (36, "cruche", "plausible", "jug"), (37, "vache", "plausible", "cow"), (38, "chevalier", "absurde", "pièce d'échecs"),
 (39, "cavalerie", "plausible", "cavalry"), (40, "grâce", "absurde", "disposition à la bonté pour les Trois Grâces (déesses)"),
 (41, "tour", "plausible", "tower"), (42, "offrir", "absurde", "offer « put forward for consideration » pour offrir un sacrifice"),
 (43, "ange", "absurde", "chutes Angel"), (44, "grâce", "absurde", "comme 40"),
 (45, "charge", "absurde", "mission pour une charge de cavalerie"), (46, "bague", "absurde", "baguage d'oiseau"),
 (47, "tableau", "douteux", "« scene, view » (art graphique) : voisin de tableau (peinture)"),
 (48, "foudre", "plausible", "lightning"), (49, "cheval", "absurde", "pièce d'échecs"), (50, "tombe", "plausible", "tomb"),
 (51, "veiller", "douteux", "comme 7"), (52, "frapper", "absurde", "strike « offensive assault against an enemy » (militaire) pour la foudre qui frappe"),
 (53, "tombe", "plausible", "tomb"), (54, "sacrifice", "absurde", "sacrifice de baseball"),
 (55, "remettre", "absurde", "guide/usher pour remettre une bague"), (56, "frapper", "absurde", "assaut militaire"),
 (57, "ange", "absurde", "chutes Angel"), (58, "chevalier", "absurde", "pièce d'échecs"), (59, "chevalier", "absurde", "pièce d'échecs"),
 (60, "girl", "douteux", "« daughter, girl » (descendante) pour a little girl ; le type est child"),
 (61, "girl", "douteux", "comme 60"), (62, "hand", "plausible", "hand = remettre"), (63, "girl", "douteux", "comme 60"),
 (64, "shepherd", "plausible", "berger ; le type visé hand (ouvrier) est atteint par l'hyperonymie"),
 (65, "hand", "plausible", "hand = remettre"), (66, "grave", "plausible", "grave = tomb"), (67, "girl", "douteux", "comme 60"),
 (68, "hand", "plausible", "hand = remettre"),
]
assert len(L) == len(ech), (len(L), len(ech))
out = []
for i, mot, cl, rs in L:
    assert ech[i]["mot"] == mot, (i, ech[i]["mot"], mot)
    out.append({"cle": ech[i]["cle"], "mot": mot, "classe": cl, "raison": rs})
json.dump(out, open(D + "/classement_manuel.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
import collections
print(collections.Counter(o["classe"] for o in out))
