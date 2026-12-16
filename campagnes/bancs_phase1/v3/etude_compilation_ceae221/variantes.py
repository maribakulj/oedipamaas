"""Variantes contrefactuelles de la requête compilée (forme seulement : aucune atteinte à la sûreté n'est cherchée ici, c'est un
plafond). Entrée : la suffisante / nécessaire d'une définition (chaînes Prolog). Sortie : chaînes Prolog."""
import sys; sys.path.insert(0, '.')
from terme import *
from wn import *
LEMMES = {"spinn": "spin", "flogge": "flog", "worshipp": "worship", "enthron": "enthrone", "dreaming": "dream", "drying": "dry",
          "slain": "slay", "cloth": "clothe"}
for k, v in LEMMES.items(): assert v in VERB, v
def q(x):
    x = str(x)
    return x if re.fullmatch(r"[a-z][A-Za-z0-9_]*", x) else "'" + x.replace("'", "\\'") + "'"
def ecrire(t):
    k = t[0]
    if k == "atom": return q(t[1])
    if k == "str": return '"' + t[1] + '"'
    if k == "int": return str(t[1])
    if k == "list": return "[" + ",".join(ecrire(x) for x in t[1]) + "]"
    return k + "(" + ",".join(ecrire(a) for a in t[1:]) + ")"
def transformer(s, *, composes=False, lemmes=False, st=False, necessaire=False):
    """Retourne la requête réécrite. composes : type('a b') -> type(b) (+ propriete(a) hors nécessaire) ; lemmes : lemmes d'événements
    corrigés ; st : type(st) -> type(saint)."""
    qt = lire(s); Id = qt[1]; F = qt[2]
    def aplat(f):
        if f[0] == "et": return [x for g in f[1][1] for x in aplat(g)]
        return [f]
    out = []
    for a in aplat(F):
        if a[0] == "type":
            w = a[2][1]
            if composes and (" " in w):
                mod, tete = w.rsplit(" ", 1)
                out.append(("type", a[1], ("atom", tete)))
                if not necessaire: out.append(("propriete", a[1], ("atom", mod)))
                continue
            if st and w == "st": out.append(("type", a[1], ("atom", "saint"))); continue
        if a[0] == "evenement" and lemmes and a[2][1] in LEMMES:
            out.append(("evenement", a[1], ("atom", LEMMES[a[2][1]]))); continue
        out.append(a)
    body = out[0] if len(out) == 1 else ("et", ("list", out))
    return "requete(" + ecrire(Id) + "," + ecrire(body) + ")"
