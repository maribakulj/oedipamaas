"""Tirage emboîté stratifié à deux degrés (docs/CONTRE_ANNOTATION_HUMAINE.md § 2).

Déterministe : même population, même graine publique, même programme, mêmes octets (§ 2.1 point 3). Le tirage ne dépend ni
du moteur ni de ses sorties (§ 2.1 point 4) : il ne lit que la population gelée (id, statut, étiquette finale, strates, grappe).

Plan (une campagne, un tirage, § 2.1 point 1) :
  1. cellules dures (§ 2.2) : statut (accord/adjudiqué) × étiquette finale (P1), et × langue × strate S1/S2 (c5) ;
     une cellule de moins de 6 éléments est fusionnée avec sa plus proche (§ 2.3, règle de fusion écrite ci-dessous).
  2. allocation (§ 2.3) : n(f) = max(⌈f·N⌉, plancher) ; au moins 25 % d'adjudiqués (plafonné aux disponibles) ; le reste
     réparti proportionnellement à l'effectif, au moins 3 par cellule non vide quand c'est possible.
  3. tirage à deux degrés (§ 2.5, retenue de la revue PR #46) : unité primaire = grappe ∩ cellule, rangée par clé de grappe ;
     dans chaque unité les k = 3 éléments de plus petite clé d'élément. Séquence fixe par cellule ; l'échantillon d'une
     fraction f est le PRÉFIXE de longueur n_h(f) de cette séquence : l'emboîtement 10 % ⊂ 15 % est exact (§ 2.5).
  4. complément de couverture (§ 2.4 point 6) ; probabilités d'inclusion π (§ 2.5) : formule approchée, contrôlée par
     simulation (point ouvert CAH.Q14 : l'arrêt du préfixe dépend des tailles de grappes, la formule n'est pas exacte).
"""
import math
from cah_commun import (cle_hachee, K_GRAPPE, MIN_PAR_CELLULE, TAILLE_MIN_CELLULE, QUOTA_ADJUDIQUES, SEUIL_COUVERTURE,
                        parse_strates)

# Configuration par campagne. `dims` : dimensions des cellules dures. `fusion` : dimensions fusionnables, dans l'ordre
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
        "equilibrage": ["genre", "division_code"],
        # plancher de 40 éléments (option de CAH.Q3 ; choix provisoire de l'orchestrateur, voir JOURNAL.md)
        "plancher": {"10": 40, "15": 40},
    },
}


def valeur_dim(cfg, e, d):
    if d == "statut":
        return e["statut"]
    if d == "etiq":
        return e["etiquette_finale"]
    return parse_strates(e["strates"])[d]


def nom_cellule(cle):
    """Nom lisible d'une cellule (éventuellement fusionnée) : « statut=accord|etiq=non+indecidable »."""
    return "|".join("%s=%s" % (d, "+".join(v)) for d, v in cle)


def _indice(cfg, d, v):
    ordre = cfg["ordre"].get(d)
    return ordre.index(v) if ordre and v in ordre else 0


def construire_cellules(camp, pop):
    """Cellules dures avec la règle de fusion du § 2.3.

    Règle écrite (la spécification dit « fusionnée avec sa plus proche » sans définir la proximité ; choix provisoire,
    JOURNAL.md) : on ne fusionne jamais entre statuts ni entre langues. Pour la plus petite cellule de moins de 6 éléments, on
    cherche d'abord une cellule qui n'en diffère que par l'étiquette (la plus proche dans l'ordre oui/non/indécidable
    de la spécification), puis par la strate S1/S2, puis par les deux. Égalités : ordre du nom de cellule.
    Retourne (cellules {clé: [éléments]}, journal des fusions)."""
    cfg = CONFIG[camp]
    dims = cfg["dims"]
    cellules = {}
    for e in pop:
        cle = tuple((d, (valeur_dim(cfg, e, d),)) for d in dims)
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


def unites(cellule_membres, grappe_de):
    """Unités primaires de la cellule : grappe ∩ cellule -> liste de membres."""
    u = {}
    for e in cellule_membres:
        u.setdefault(grappe_de(e), []).append(e["id"])
    return u


def capacite(un):
    """Nombre maximal d'éléments tirables dans la cellule : Σ min(k, m_g)."""
    return sum(min(K_GRAPPE, len(m)) for m in un.values())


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
    """n(f) = max(⌈f·N⌉, plancher), en arithmétique entière (f en pour cent)."""
    return max((pct * N + 99) // 100, plancher)


def allouer(camp, cellules, grappe_de, n_total, minimum=MIN_PAR_CELLULE):
    """Allocation du § 2.3 : quota d'adjudiqués (≥ 25 %, arrondi au supérieur, plafonné aux disponibles), accords
    proportionnels à l'effectif avec au moins `minimum` par cellule non vide quand l'effectif le permet."""
    caps = {k: capacite(unites(v, grappe_de)) for k, v in cellules.items()}
    groupes = {"adjudique": [], "accord": []}
    for k in cellules:
        groupes[dict(k)["statut"][0]].append(k)
    cap_adj = sum(caps[k] for k in groupes["adjudique"])
    n_adj = min((int(math.ceil(QUOTA_ADJUDIQUES * n_total - 1e-9))), cap_adj)
    n_acc = min(n_total - n_adj, sum(caps[k] for k in groupes["accord"]))
    res = {}
    for nom, tot in (("adjudique", n_adj), ("accord", n_acc)):
        ks = groupes[nom]
        if not ks:
            continue
        lo = {k: min(minimum, caps[k]) for k in ks}
        if sum(lo.values()) > tot:      # minimum infaisable (pilote) : on le relâche, sans autre ajustement
            lo = {k: 0 for k in ks}
        res.update(repartir(tot, [(k, len(cellules[k]), lo[k], caps[k]) for k in ks]))
    return res, caps


def sequence_cellule(seed, cellule, membres, grappe_de):
    """Séquence fixe de la cellule (§ 2.5) : unités rangées par clé de grappe (SHA-256 de la graine effective, de la
    cellule et de l'id de grappe) ; dans chaque unité, les k éléments de plus petite clé d'élément. Retourne la liste
    [(id, grappe, m_g)] dans l'ordre ; l'échantillon de fraction f en est le préfixe."""
    nom = nom_cellule(cellule)
    un = unites(membres, grappe_de)
    ordre_u = sorted(un, key=lambda g: (cle_hachee(seed, nom, g), g))
    seq = []
    for g in ordre_u:
        m = len(un[g])
        for i in sorted(un[g], key=lambda i: (cle_hachee(seed, i), i))[:K_GRAPPE]:
            seq.append((i, g, m))
    return seq


def cle_element(seed, i):
    return cle_hachee(seed, i)


def modalites(camp, pop):
    cfg = CONFIG[camp]
    mod = {}
    for e in pop:
        s = parse_strates(e["strates"])
        for v in cfg["equilibrage"]:
            mod.setdefault((v, s[v]), []).append(e["id"])
    return mod


def tirer(camp, pop, seed, tailles, cellules=None, complement_couverture=True):
    """Tirage emboîté pour les fractions de `tailles` ({palier: n_total}, paliers croissants).

    Retourne {palier: {...}} avec : echantillon (ensemble d'ids, emboîté), rang (id -> rang dans la séquence de la cellule),
    cellule (id -> nom), n_h, complement (ids ajoutés), pi (id -> π approchée), g_h, G_h."""
    grappe_de = lambda e: e["grappe"]
    par_id = {e["id"]: e for e in pop}
    if cellules is None:
        cellules, _ = construire_cellules(camp, pop)
    cel_de = {}
    for k, v in cellules.items():
        for e in v:
            cel_de[e["id"]] = k
    seqs = {k: sequence_cellule(seed, k, v, grappe_de) for k, v in cellules.items()}
    mods = modalites(camp, pop)
    sortie = {}
    precedent = set()
    paliers = list(tailles)
    for p in paliers:
        alloc, caps = allouer(camp, cellules, grappe_de, tailles[p])
        ech = set(precedent)
        rang = {}
        for k, seq in seqs.items():
            for r, (i, g, m) in enumerate(seq[:alloc.get(k, 0)], 1):
                ech.add(i)
            for r, (i, g, m) in enumerate(seq, 1):
                rang[i] = r
        compl = set()
        if complement_couverture:
            # § 2.4 point 6 : modalité de plus de 30 éléments sans représentant -> son premier élément par clé
            for (var, val), ids in sorted(mods.items()):
                if len(ids) > SEUIL_COUVERTURE and not (set(ids) & ech):
                    premier = min(ids, key=lambda i: (cle_hachee(seed, i), i))
                    ech.add(premier)
                    compl.add(premier)
        # probabilités d'inclusion approchées (§ 2.5) : (g_h / G_h) × (min(k, m_g) / m_g)
        pi, gh, Gh = {}, {}, {}
        for k, v in cellules.items():
            un = unites(v, grappe_de)
            G = len(un)
            g = sum(1 for gr, ms in un.items() if set(ms) & ech)
            gh[nom_cellule(k)], Gh[nom_cellule(k)] = g, G
            for gr, ms in un.items():
                for i in ms:
                    pi[i] = (g / G) * (min(K_GRAPPE, len(ms)) / len(ms))
        sortie[p] = {"echantillon": ech, "rang": rang, "cellule": {i: nom_cellule(k) for i, k in cel_de.items()},
                     "n_h": {nom_cellule(k): alloc.get(k, 0) for k in cellules}, "capacite": {nom_cellule(k): c for k, c in caps.items()},
                     "complement": compl, "pi": pi, "g_h": gh, "G_h": Gh}
        precedent = ech
    return sortie


def verifier_monotonie(camp, pop, tailles, cellules=None):
    """§ 2.5 : n_h(10 %) ≤ n_h(15 %) dans chaque cellule, sinon le préfixe n'est pas emboîté. Retourne la liste des violations."""
    if cellules is None:
        cellules, _ = construire_cellules(camp, pop)
    allocs = {p: allouer(camp, cellules, lambda e: e["grappe"], n)[0] for p, n in tailles.items()}
    ps = list(tailles)
    viol = []
    for a, b in zip(ps, ps[1:]):
        for k in cellules:
            if allocs[a].get(k, 0) > allocs[b].get(k, 0):
                viol.append((nom_cellule(k), a, allocs[a].get(k, 0), b, allocs[b].get(k, 0)))
    return viol


def simuler_pi(camp, pop, tailles, graines, cellules=None):
    """Contrôle de § 2.5 / CAH.Q14 : probabilité d'inclusion par simulation (rejeu du même plan sur d'autres graines
    effectives, sans rapport avec le tirage publié). Retourne {palier: {id: fréquence}}."""
    if cellules is None:
        cellules, _ = construire_cellules(camp, pop)
    cpt = {p: {e["id"]: 0 for e in pop} for p in tailles}
    for s in graines:
        res = tirer(camp, pop, s, tailles, cellules)
        for p in tailles:
            for i in res[p]["echantillon"]:
                cpt[p][i] += 1
    n = len(graines)
    return {p: {i: c / n for i, c in cpt[p].items()} for p in tailles}
