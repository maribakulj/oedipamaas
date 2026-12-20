"""Plan de tirage v2 : stratifié simple, probabilités d'inclusion EXACTES par construction, emboîté 10 % ⊂ 15 %
(docs/CONTRE_ANNOTATION_HUMAINE.md § 2 ; décision CAH.Q14 du 20/12).

Écart assumé à § 2.5 (tirage à deux degrés, grappe ∩ cellule, k = 3) : la v1 ne pouvait pas établir π, parce que l'arrêt du
préfixe dépend des tailles de grappe (§ 2.5, « point ouvert, non démontré »). Le plan v2 est celui du § 2.4 point 4 :

  1. cellules dures (§ 2.2), fusion des cellules de moins de 6 éléments (§ 2.3, règle écrite ci-dessous) ;
  2. allocation FIXÉE D'AVANCE n_h(f) (§ 2.3) : plancher, quota d'adjudiqués, proportionnelle, au moins 3 par cellule ;
  3. dans chaque cellule, les éléments sont rangés par clé SHA-256(graine effective ‖ id) (§ 2.4 point 4) et l'échantillon de
     fraction f est le PRÉFIXE de longueur n_h(f). Les clés sont traitées comme des tirages uniformes indépendants : l'ordre est
     alors une permutation uniforme de la cellule, le préfixe est un tirage simple sans remise de taille n_h, et
         π_i = n_h(f) / N_h   (exacte, la même pour tout i de la cellule ; π_ij = n_h (n_h − 1) / (N_h (N_h − 1)) dans une cellule).
     Un préfixe d'une permutation est aussi préfixe de tout préfixe plus long : 10 % ⊂ 15 % est exact dès que n_h(10 %) ≤ n_h(15 %).
  4. aucune grappe n'intervient dans le tirage : les dépendances (texte, lemme, synset, famille de notations) sont traitées dans
     l'estimation de la variance (PROTOCOLE_ANALYSE.md), pas par un plafond par grappe, qui rendrait π dépendante de la
     réalisation ou l'effectif aléatoire (le plancher de 40 ne serait plus garanti).
Le « complément de couverture » (§ 2.4 point 6) n'est pas appliqué automatiquement : il ajouterait des éléments à probabilité 1
et casserait l'exactitude de π. Il est contrôlé (la probabilité exacte de le déclencher est calculée) ; s'il se déclenchait, le
tirage s'arrête (escalade).
"""
import math
from fractions import Fraction

from cah_commun import (cle_hachee, MIN_PAR_CELLULE, MIN_ACCORD_PAR_CELLULE, TAILLE_MIN_CELLULE, QUOTA_ADJUDIQUES, SEUIL_COUVERTURE, decoder_cles)

# Configuration par campagne. `dims` : dimensions des cellules dures (§ 2.2). `fusion` : dimensions fusionnables, dans l'ordre
# où l'on cherche la cellule la plus proche. `ordre` : ordre de la spécification (§ 3.3 : oui / non / indécidable).
CONFIG = {
    "P1": {
        "dims": ["statut", "etiq"],
        "fusion": ["etiq"],
        "ordre": {"etiq": ["oui", "non", "indecidable"]},
        "equilibrage": ["categorie"],
        "plancher": {"10": 0, "15": 0},
    },
    "C5": {
        "dims": ["statut", "langue", "S", "etiq"],
        "fusion": ["etiq", "S"],
        "ordre": {"etiq": ["juste", "fausse", "indecidable"], "S": ["S1", "S2"]},
        "equilibrage": ["type_texte", "division_code"],
        # CAH.Q3 (20/12) : plancher de 40 éléments pour les petites campagnes prioritaires (c5)
        "plancher": {"10": 40, "15": 40},
    },
}


def valeur_dim(e, d):
    if d == "statut":
        return e["statut"]
    if d == "etiq":
        return e["etiquette_finale"]
    return decoder_cles(e["strates"])[d]


def nom_cellule(cle):
    """Nom lisible d'une cellule (éventuellement fusionnée) : « statut=accord|etiq=non+indecidable »."""
    return "|".join("%s=%s" % (d, "+".join(v)) for d, v in cle)


def _indice(cfg, d, v):
    ordre = cfg["ordre"].get(d)
    return ordre.index(v) if ordre and v in ordre else 0


def construire_cellules(camp, pop):
    """Cellules dures avec la règle de fusion du § 2.3 (« fusionnée avec sa plus proche », proximité non définie par la
    spécification ; règle de la v1 reprise telle quelle, JOURNAL.md entrée 2) : on ne fusionne jamais entre statuts ni entre
    langues. Pour la plus petite cellule de moins de 6 éléments, on cherche d'abord une cellule qui n'en diffère que par
    l'étiquette (la plus proche dans l'ordre de la spécification), puis par la strate S1/S2, puis par les deux. Égalités :
    ordre du nom de cellule. Retourne (cellules {clé: [éléments]}, journal des fusions)."""
    cfg = CONFIG[camp]
    dims = cfg["dims"]
    cellules = {}
    for e in pop:
        cle = tuple((d, (valeur_dim(e, d),)) for d in dims)
        cellules.setdefault(cle, []).append(e)
    fusions = []

    def distance(k1, k2, ds):
        tot = 0
        for (d, v1), (_, v2) in zip(k1, k2):
            if d in ds:
                tot += min(abs(_indice(cfg, d, a) - _indice(cfg, d, b)) for a in v1 for b in v2)
        return tot

    def voisin(k):
        cand_ds = [[d] for d in cfg["fusion"]] + ([list(cfg["fusion"])] if len(cfg["fusion"]) > 1 else [])
        for ds in cand_ds:
            cands = [k2 for k2 in cellules if k2 != k and all(v1 == v2 for (d, v1), (_, v2) in zip(k, k2) if d not in ds)]
            if cands:
                return min(cands, key=lambda k2: (distance(k, k2, ds), nom_cellule(k2)))
        return None

    while True:
        petites = sorted((k for k, v in cellules.items() if len(v) < TAILLE_MIN_CELLULE), key=lambda k: (len(cellules[k]), nom_cellule(k)))
        fait = False
        for k in petites:
            t = voisin(k)
            if t is None:
                continue
            nouvelle = []
            for (d, v1), (_, v2) in zip(k, t):
                ordre = cfg["ordre"].get(d)
                u = set(v1) | set(v2)
                nouvelle.append((d, tuple(sorted(u, key=lambda x: ordre.index(x) if ordre and x in ordre else 0))))
            nouvelle = tuple(nouvelle)
            membres = cellules.pop(k) + cellules.pop(t)
            cellules[nouvelle] = membres
            fusions.append({"absorbee": nom_cellule(k), "avec": nom_cellule(t), "resultat": nom_cellule(nouvelle),
                            "effectifs": [len(membres)]})
            fait = True
            break
        if not fait:
            break
    return cellules, fusions


def _nom(k):
    return nom_cellule(k) if isinstance(k, tuple) and k and isinstance(k[0], tuple) else str(k)


def repartir(total, cellules):
    """Répartition proportionnelle bornée (plus forts restes). `cellules` : liste de (clé, poids, bas, haut).
    Retourne {clé: n}. Les cellules à borne violée sont fixées à la borne, puis on recalcule sur le reste."""
    total = min(total, sum(h for _, _, _, h in cellules))
    fixe = {}
    libres = [(k, w, lo, hi) for k, w, lo, hi in cellules]
    while libres:
        reste = total - sum(fixe.values())
        sw = sum(w for _, w, _, _ in libres)
        ideal = {k: reste * w / sw for k, w, _, _ in libres}
        bas = [(k, lo) for k, w, lo, hi in libres if ideal[k] < lo]
        if bas:
            for k, lo in bas:
                fixe[k] = lo
            libres = [c for c in libres if c[0] not in fixe]
            continue
        haut = [(k, hi) for k, w, lo, hi in libres if ideal[k] > hi]
        if haut:
            for k, hi in haut:
                fixe[k] = hi
            libres = [c for c in libres if c[0] not in fixe]
            continue
        base = {k: int(math.floor(ideal[k] + 1e-9)) for k, _, _, _ in libres}
        manque = reste - sum(base.values())
        ordre = sorted(libres, key=lambda c: (-(ideal[c[0]] - base[c[0]]), _nom(c[0])))
        for k, _, _, hi in ordre:
            if manque <= 0:
                break
            if base[k] < hi:
                base[k] += 1
                manque -= 1
        fixe.update(base)
        break
    return fixe


def effectif_total(N, pct, plancher):
    """n(f) = max(⌈f·N⌉, plancher), en arithmétique entière (f en pour cent) ; jamais plus que N."""
    return min(max((pct * N + 99) // 100, plancher), N)


def _groupes_statut(cellules):
    groupes = {"adjudique": [], "accord": []}
    for k in cellules:
        groupes[dict(k)["statut"][0]].append(k)
    return groupes


def _quota(cellules, n_total):
    """§ 2.3 : (n_adjudiqués, n_accords) pour un total donné : au moins 25 % d'adjudiqués (arrondi au supérieur), plafonné aux disponibles."""
    groupes = _groupes_statut(cellules)
    cap_adj = sum(len(cellules[k]) for k in groupes["adjudique"])
    cap_acc = sum(len(cellules[k]) for k in groupes["accord"])
    n_adj = min(int(math.ceil(QUOTA_ADJUDIQUES * n_total - 1e-9)), cap_adj)
    return n_adj, min(n_total - n_adj, cap_acc)


def _minima(cellules, minimum, minimum_accord):
    """Minimum par cellule non vide : `minimum_accord` pour les accords, `minimum` pour les adjudiqués, ou la cellule entière si plus petite."""
    groupes = _groupes_statut(cellules)
    return {"adjudique": {k: min(minimum, len(cellules[k])) for k in groupes["adjudique"]},
            "accord": {k: min(minimum_accord, len(cellules[k])) for k in groupes["accord"]}}


def total_avec_minima(cellules, n_total, minimum=MIN_PAR_CELLULE, minimum_accord=MIN_ACCORD_PAR_CELLULE):
    """Plus petit total n' ≥ n_total pour lequel les minima par cellule sont réalisables avec le quota d'adjudiqués : à total inchangé
    si possible, sinon augmenté du strict nécessaire (choix technique de l'orchestrateur du 20/12, JOURNAL.md entrée 7, point 1).
    Retourne n' (jamais plus que l'effectif de la population : sinon ValueError)."""
    N = sum(len(v) for v in cellules.values())
    mins = _minima(cellules, minimum, minimum_accord)
    need_adj, need_acc = sum(mins["adjudique"].values()), sum(mins["accord"].values())
    n = n_total
    while n <= N:
        n_adj, n_acc = _quota(cellules, n)
        if n_adj + n_acc == n and n_adj >= need_adj and n_acc >= need_acc:
            return n
        n += 1
    raise ValueError("minima par cellule irréalisables dans la population (%d éléments)" % N)


def allouer(cellules, n_total, minimum=MIN_PAR_CELLULE, minimum_accord=MIN_ACCORD_PAR_CELLULE, relacher_si_infaisable=False):
    """Allocation du § 2.3 : quota d'adjudiqués (≥ 25 %, arrondi au supérieur, plafonné aux disponibles), accords
    proportionnels à l'effectif avec au moins `minimum_accord` (6 : choix technique du 20/12, voir `total_avec_minima`) par cellule
    d'accord non vide et au moins `minimum` (3 : § 2.3) par cellule d'adjudiqués, ou la cellule entière si elle est plus petite.
    La capacité d'une cellule est son effectif (tirage simple : aucun plafond par grappe). Si un minimum n'est pas réalisable, une
    erreur est levée (aucun repli silencieux) ; `relacher_si_infaisable` (pilote, « au moins 1 par cellule quand c'est possible »,
    § 2.4 point 7) ramène alors le minimum du groupe à 0. Retourne {cellule: n_h}."""
    caps = {k: len(v) for k, v in cellules.items()}
    groupes = _groupes_statut(cellules)
    n_adj, n_acc = _quota(cellules, n_total)
    mins = _minima(cellules, minimum, minimum_accord)
    res = {}
    for nom, tot in (("adjudique", n_adj), ("accord", n_acc)):
        ks = groupes[nom]
        if not ks:
            continue
        lo = mins[nom]
        if sum(lo.values()) > tot:
            if not relacher_si_infaisable:
                raise ValueError("minimum par cellule irréalisable : %s, total %d < %d (utiliser total_avec_minima)" % (nom, tot, sum(lo.values())))
            lo = {k: 0 for k in ks}
        res.update(repartir(tot, [(k, len(cellules[k]), lo[k], caps[k]) for k in ks]))
    return res


def tailles_paliers(camp, cellules, N):
    """Effectifs n(f) des paliers : n(f) = max(⌈f·N⌉, plancher) (§ 2.3 ; CAH.Q3), augmenté du strict nécessaire pour que les minima par
    cellule soient réalisables (`total_avec_minima`). Retourne ({palier: n}, {palier: n avant majoration})."""
    cfg = CONFIG[camp]
    base = {p: effectif_total(N, int(p), cfg["plancher"][p]) for p in ("10", "15")}
    return {p: total_avec_minima(cellules, n) for p, n in base.items()}, base


def cle_element(seed, i):
    """§ 2.4 point 4 : clé d'un élément = SHA-256(graine effective ‖ id de l'élément)."""
    return cle_hachee(seed, i)


def sequence_cellule(seed, membres):
    """Séquence de la cellule : les ids rangés par clé croissante (égalités par id). L'échantillon de fraction f en est le préfixe."""
    return [i for _, i in sorted((cle_element(seed, e["id"]), e["id"]) for e in membres)]


def verifier_monotonie(cellules, tailles):
    """§ 2.5 : n_h(10 %) ≤ n_h(15 %) dans chaque cellule, sinon le préfixe n'est pas emboîté. Retourne la liste des violations."""
    allocs = {p: allouer(cellules, n) for p, n in tailles.items()}
    ps = list(tailles)
    viol = []
    for a, b in zip(ps, ps[1:]):
        for k in cellules:
            if allocs[a].get(k, 0) > allocs[b].get(k, 0):
                viol.append((nom_cellule(k), a, allocs[a].get(k, 0), b, allocs[b].get(k, 0)))
    return viol


def tirer(camp, pop, seed, tailles, cellules=None):
    """Tirage emboîté pour les paliers de `tailles` ({palier: n_total}, paliers croissants).

    Retourne {palier: {...}} avec : echantillon (ensemble d'ids), rang (id -> rang dans la séquence de sa cellule), cellule
    (id -> nom), n_h, N_h, pi (id -> Fraction exacte n_h/N_h)."""
    if cellules is None:
        cellules, _ = construire_cellules(camp, pop)
    cel_de = {}
    for k, v in cellules.items():
        for e in v:
            cel_de[e["id"]] = k
    seqs = {k: sequence_cellule(seed, v) for k, v in cellules.items()}
    rang = {i: r for seq in seqs.values() for r, i in enumerate(seq, 1)}
    sortie = {}
    for p in tailles:
        alloc = allouer(cellules, tailles[p])
        ech, pi = set(), {}
        for k, seq in seqs.items():
            nh = alloc.get(k, 0)
            ech |= set(seq[:nh])
            for i in seq:
                pi[i] = Fraction(nh, len(seq))
        sortie[p] = {"echantillon": ech, "rang": rang, "cellule": {i: nom_cellule(k) for i, k in cel_de.items()},
                     "n_h": {nom_cellule(k): alloc.get(k, 0) for k in cellules},
                     "N_h": {nom_cellule(k): len(v) for k, v in cellules.items()}, "pi": pi}
    return sortie


def modalites(camp, pop):
    """Variables d'équilibrage (clé seulement) : {(variable, modalité): [ids]}."""
    cfg = CONFIG[camp]
    mod = {}
    for e in pop:
        s = decoder_cles(e["strates"])
        for v in cfg["equilibrage"]:
            mod.setdefault((v, s[v]), []).append(e["id"])
    return mod


def controle_couverture(camp, pop, cellules, alloc, echantillon):
    """§ 2.4 point 6 : pour chaque modalité de plus de 30 éléments, (a) son nombre de représentants, (b) la probabilité EXACTE,
    sous le plan, qu'elle n'en ait aucun : Π_h C(N_h − m_h, n_h) / C(N_h, n_h) (m_h = membres de la modalité dans la cellule h).
    Retourne une liste de dicts triée ; `non_representee` signale un déclenchement du complément (escalade)."""
    cel_de = {}
    for k, v in cellules.items():
        for e in v:
            cel_de[e["id"]] = k
    sortie = []
    for (var, val), ids in sorted(modalites(camp, pop).items()):
        if len(ids) <= SEUIL_COUVERTURE:
            continue
        m_h = {}
        for i in ids:
            m_h[cel_de[i]] = m_h.get(cel_de[i], 0) + 1
        p = Fraction(1)
        for k, v in cellules.items():
            N, n, m = len(v), alloc.get(k, 0), m_h.get(k, 0)
            p *= Fraction(math.comb(N - m, n), math.comb(N, n))
        sortie.append({"variable": var, "modalite": val, "N": len(ids), "representants": len(set(ids) & echantillon),
                       "probabilite_aucun_representant": float(p), "non_representee": not (set(ids) & echantillon)})
    return sortie


def simuler_pi(camp, pop, tailles, graines, cellules=None):
    """Contrôle de la probabilité d'inclusion par simulation : le même plan rejoué sur d'autres graines effectives, sans rapport
    avec le tirage publié. Retourne {palier: {id: fréquence}}. Doit coïncider avec n_h/N_h à l'erreur de Monte-Carlo près."""
    if cellules is None:
        cellules, _ = construire_cellules(camp, pop)
    allocs = {p: allouer(cellules, n) for p, n in tailles.items()}
    cpt = {p: {e["id"]: 0 for e in pop} for p in tailles}
    for s in graines:
        for k, v in cellules.items():
            seq = sequence_cellule(s, v)
            for p in tailles:
                for i in seq[:allocs[p].get(k, 0)]:
                    cpt[p][i] += 1
    n = len(graines)
    return {p: {i: c / n for i, c in cpt[p].items()} for p in tailles}
