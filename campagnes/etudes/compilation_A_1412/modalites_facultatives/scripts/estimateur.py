"""Estimateur de l'effet de la règle proposée sur la condition nécessaire (bornes basse et haute), à partir du seul texte du
libellé et de l'index. Ce n'est pas une implémentation : le moteur connaît la provenance de chaque atome (variable -> jeton),
ici on rapproche les racines des mots des atomes de la nécessaire des mots du texte lu (Net) ; un atome n'est retiré que si
TOUS ses mots (une alternative de nom suffit) sont dans les régions facultatives et AUCUN dans le reste du texte lu."""
import re
import lib, net, occ
from net import racine, jetons
DET_PREP = {"en": {"a", "an", "the", "his", "her", "its", "their", "with", "in", "on", "of", "by", "to", "from", "at", "for", "into", "as", "without", "some", "other", "or", "and"},
            "fr": {"un", "une", "le", "la", "les", "l'", "d'", "son", "sa", "ses", "leur", "leurs", "des", "du", "de", "avec", "en", "sur", "par", "à", "au", "aux", "pour", "dans", "sans", "d'autres", "ou", "et"}}
DETS = {"en": {"a", "an", "the", "his", "her", "its", "their", "some", "one", "two", "more"}, "fr": {"un", "une", "le", "la", "les", "des", "du", "son", "sa", "ses", "leur", "leurs", "d'autres", "plusieurs"}}
# marqueurs « adverbe » (portée à droite), « verbe modal » (portée : toute la proposition), « option »
ADV = {"en": r"(?<![\w'’-])(sometimes|occasionally|often|usually|generally|mostly|frequently|possibly|perhaps|maybe|probably|especially|in particular)(?![\w'’-])",
       "fr": r"(?<![\w'’-])(parfois|quelquefois|souvent|généralement|habituellement|occasionnellement|éventuellement|peut-être|probablement|en particulier|notamment|surtout|principalement)(?![\w'’-])"}
VERBE = {"en": r"(?<![\w'’-])(may|might|could)(?![\w'’-])", "fr": r"(?<![\w'’-])(il se peut|peut|peuvent|pouvant)(?![\w'’-])(?! (apposer|être identifié))"}
OPTION = {"en": r"(?<![\w'’-])(with or without|without or with|if any|at will)(?![\w'’-])", "fr": r"(?<![\w'’-])(avec ou sans|sans ou avec|le cas échéant)(?![\w'’-])"}
ALT = {"en": r"(?<![\w'’/-])(or|and/or|either)(?![\w'’/-])", "fr": r"(?<![\w'’/-])(ou|et/ou|soit|ou bien)(?![\w'’/-])"}
PAT = {"en": r"(?<![\w'’-])possible attributes?(?![\w'’-])", "fr": r"(?<![\w'’-])attributs? possibles?(?![\w'’-])"}
BOILER = {"en": r"may be attached", "fr": r"on peut apposer"}

def propositions(n):
    """bornes des propositions (séparées par ';') : [(début, fin)]"""
    L = []; d = 0
    for m in re.finditer(r";", n):
        L.append((d, m.start())); d = m.end()
    L.append((d, len(n))); return L
def borne_prop(props, i):
    for (a, b) in props:
        if a <= i <= b: return a, b
    return props[-1]
def _fin_tilde(n, a, b, j):
    k = n.find(" ~ ", j, b)
    return b if k < 0 else k
def regions_facultatives(lg, partie):
    """-> dict(fac_min=set(indices jeton), fac_max=set, alt_min=set, alt_max=set, pat=set, marqueurs=[...]) pour le texte lu de `partie`"""
    nt, parens = net.net(partie)
    toks = jetons(nt)
    props = propositions(nt)
    res = dict(fac_min=set(), fac_max=set(), alt_min=set(), alt_max=set(), altp_min=set(), altp_max=set(), pat=set(), marqueurs=[], toks=toks, net=nt, parens=parens)
    if re.search(BOILER[lg], nt): pass
    def idx(a, b): return {k for k, (s, e, _) in enumerate(toks) if s >= a and e <= b}
    # --- fréquence, hedge (adverbes et verbes modaux), option
    for kind, rx in (("adv", ADV[lg]), ("verbe", VERBE[lg]), ("option", OPTION[lg])):
        for mt in re.finditer(rx, nt, flags=re.I if kind != "verbe" or lg == "fr" else 0):
            i, j = mt.start(), mt.end()
            pa, pb = borne_prop(props, i); pb = _fin_tilde(nt, pa, pb, j)
            avant = nt[pa:i].rstrip()
            g = ("debut_prop" if avant == "" else "virgule" if avant.endswith(",") else "titre" if avant.endswith(":") else "autre")
            virg = nt.find(",", j, pb)
            if g in ("debut_prop", "titre"): rmin = pb
            else: rmin = virg if virg >= 0 else pb
            rmax = pb
            lmin = i
            lmax = pa if (kind == "verbe" and not mt.group().lower().startswith("il se")) else i
            if kind == "adv" and g == "autre": lmax = pa     # sujet possible de la proposition (borne haute seulement)
            res["fac_min"] |= idx(lmin, rmin); res["fac_max"] |= idx(lmax, rmax)
            res["marqueurs"].append((kind, mt.group(), g, rmin != rmax))
    # --- attributs possibles : toute la suite de la proposition
    for mt in re.finditer(PAT[lg], nt, flags=re.I):
        pa, pb = borne_prop(props, mt.start())
        res["pat"] |= idx(mt.start(), pb); res["marqueurs"].append(("pat", mt.group(), "", False))
    # --- alternatives libres : « or », « and/or », « either … or », « soit … soit »
    for mt in re.finditer(ALT[lg], nt, flags=re.I):
        i, j = mt.start(), mt.end()
        pa, pb = borne_prop(props, i); pb = _fin_tilde(nt, pa, pb, j)
        cl = nt.rfind(":", pa, i)
        if cl >= 0: pa = cl + 1
        cr = nt.find(":", j, pb)
        if cr >= 0: pb = cr
        # borne minimale : jeton plein à gauche et à droite (en sautant déterminants et prépositions à droite)
        left = [k for k, (s, e, w) in enumerate(toks) if e <= i and s >= pa]
        right = [k for k, (s, e, w) in enumerate(toks) if s >= j and e <= pb]
        mn = set()
        # alternance de déterminants ou de nombre (« un, ou des, ange(s) », « one or more ») : le nom reste exigé
        if left and right and toks[left[-1]][2].lower() in DET_PREP[lg] and toks[right[0]][2].lower() in DET_PREP[lg] and toks[left[-1]][2].lower() in DETS[lg]:
            res["marqueurs"].append(("alt_det", mt.group(), "", False)); continue
        if left: mn.add(left[-1])
        for k in right:
            if toks[k][2].lower() in DET_PREP[lg]: continue
            mn.add(k); break
        # liste « a, b or c » : on remonte les éléments d'un seul jeton séparés par des virgules
        k = len(left) - 1
        while k >= 1:
            s, e, w = toks[left[k]]
            entre = nt[toks[left[k - 1]][1]:s]
            if re.fullmatch(r"\s*,\s*", entre) and (k - 2 < 0 or re.search(r"[,;]\s*$", nt[:toks[left[k-1]][0]]) or toks[left[k-1]][0] == pa):
                mn.add(left[k - 1]); k -= 1
            else: break
        c1 = nt.rfind(",", pa, i); c2 = nt.find(",", j, pb)
        amax = idx(c1 + 1 if c1 >= 0 else pa, c2 if c2 >= 0 else pb)
        res["alt_min"] |= mn; res["alt_max"] |= (amax | mn)
        res["marqueurs"].append(("alt", mt.group(), "", True))
    # --- alternatives entre parenthèses « (or X) » : le constituant qui précède la parenthèse
    for (o, f, c, cl) in parens:
        if cl != "alternative": continue
        pa, pb = borne_prop(props, o)
        left = [k for k, (s, e, w) in enumerate(toks) if e <= o and s >= pa]
        cont = [w.lower() for (_, _, w) in jetons(c)]
        if left and toks[left[-1]][2].lower() in DETS[lg] and all(w in DET_PREP[lg] or w in DETS[lg] or w in ("or", "ou", "more", "plus") for w in cont):
            res["marqueurs"].append(("alt_det", c[:20], "", False)); continue
        if left: res["altp_min"].add(left[-1])
        c1 = nt.rfind(",", pa, o)
        res["altp_max"] |= idx(c1 + 1 if c1 >= 0 else pa, o)
        if left: res["altp_max"].add(left[-1])
        res["marqueurs"].append(("altpar", c[:25], "", True))
    return res
def atomes_nec(req):
    out = []
    for a in lib.atomes(req):
        w = net.mots_atome(a)
        if w is not None and a.f in ("type", "nom", "genre", "evenement"): out.append((a, w))
    return out
def retirables(nec_atomes, toks, region, hors):
    """atomes de la nécessaire dont les mots sont tous dans `region` et aucun dans `hors` (indices de jetons)"""
    R = {}
    for k, (s, e, w) in enumerate(toks): R.setdefault(racine(w), set()).add(k)
    out = []
    for a, alts in nec_atomes:
        ok = False; present = False
        for ws in alts:
            if not ws: continue
            ks = [R.get(w) for w in ws]
            if any(x is None for x in ks): continue
            present = True
            if all(x & region for x in ks) and not any(x & hors for x in ks): ok = True
        if ok: out.append(a)
    return out
