"""Mise en lots, identifiants opaques, test-retest, pilote (docs/CONTRE_ANNOTATION_HUMAINE.md § 2.4 point 7, § 2.5, § 3.2, § 6).

Tout est déterministe (hachage de la graine effective) : aucune horloge, aucun hasard non déterminé.
"""
import math
from cah_commun import (cle_hachee, FRACTION_RETEST, TAILLE_LOT, PREFIXE_ID, TAILLE_PILOTE)
import cah_tirage as T


def planifier_groupe(camp, groupe, ids, dispo, seed, premier_numero):
    """Planifie la remise d'un groupe d'éléments (« coeur » = échantillon à 10 %, « extension » = ajout jusqu'à 15 %).

    § 2.5 : le groupe est mêlé et ordonné par permutation seedée (hachage indépendant du statut et de l'étiquette).
    § 3.2 : test-retest, 10 % de l'échantillon présenté deux fois ; le doublon est dans le dernier lot, l'original dans un
            lot précédent (la remise du dernier lot est à faire à 7 jours au moins de celle des précédents) ; ids distincts.
    § 6   : lots de 60 éléments au plus (P1) ou de 25 (c5) ; id_feuille = préfixe de campagne + rang de présentation.
    Les éléments sans texte disponible reçoivent un id et un lot (réservés) mais ne figurent pas sur la feuille tant que
    leur texte manque ; ils ne sont jamais choisis pour le retest.
    Retourne une liste de dicts {id_feuille, id_origine, groupe, lot, temoin, dispo} dans l'ordre de présentation."""
    n = len(ids)
    if n == 0:
        return []
    L = TAILLE_LOT[camp]
    ordre = sorted(ids, key=lambda i: (cle_hachee(seed, "ordre", groupe, i), i))
    dispo_ordre = [i for i in ordre if dispo[i]]
    r = int(math.ceil(FRACTION_RETEST * len(dispo_ordre) - 1e-9))
    m = max(2, int(math.ceil((n + r) / L)))
    T_ = n + r
    base, extra = divmod(T_, m)
    tailles = [base + 1 if k < extra else base for k in range(m)]
    assert r <= tailles[-1] // 2, "retest : le dernier lot est trop petit pour contenir les doublons"
    lots = []
    pos = 0
    for k in range(m):
        nb_neufs = tailles[k] - (r if k == m - 1 else 0)
        lots.append([(i, 0) for i in ordre[pos:pos + nb_neufs]])
        pos += nb_neufs
    assert pos == n, (pos, n)
    # originaux du retest : parmi les éléments disponibles des lots précédant le dernier
    avant = [i for k in range(m - 1) for (i, _) in lots[k] if dispo[i]]
    originaux = sorted(avant, key=lambda i: (cle_hachee(seed, "retest", groupe, i), i))[:r]
    assert len(originaux) == r, "retest : pas assez d'éléments disponibles dans les lots précédents"
    lots[-1] = lots[-1] + [(i, 1) for i in originaux]
    lots[-1].sort(key=lambda t: (cle_hachee(seed, "ordre-dernier-lot", groupe, t[1], t[0]), t[1], t[0]))
    plan = []
    num = premier_numero
    for k, lot in enumerate(lots, 1):
        for i, temoin in lot:
            plan.append({"id_feuille": "%s-%04d" % (PREFIXE_ID[camp], num), "id_origine": i, "groupe": groupe,
                         "lot": "%s-lot%02d" % (groupe, k), "temoin": temoin, "dispo": dispo[i]})
            num += 1
    return plan


def tirer_pilote(camp, pop, seed_pilote, exclus, dispo):
    """§ 2.4 point 7 : pilote de 10 éléments par consigne tiré dans le COMPLÉMENT de l'échantillon (jamais dans
    l'échantillon), par la même méthode (cellules, séquence par clé) avec une autre graine. Seuls les éléments dont le
    texte est disponible sont éligibles ; au moins 1 par cellule quand c'est possible. Retourne la liste des ids, dans l'ordre
    de la séquence par cellule (cellules par nom)."""
    eligibles = [e for e in pop if e["id"] not in exclus and dispo[e["id"]]]
    cellules, _ = T.construire_cellules(camp, pop)
    ids_elig = {e["id"] for e in eligibles}
    sous = {k: [e for e in v if e["id"] in ids_elig] for k, v in cellules.items()}
    sous = {k: v for k, v in sous.items() if v}
    alloc, _ = T.allouer(camp, sous, lambda e: e["grappe"], TAILLE_PILOTE, minimum=1)
    res = []
    for k in sorted(sous, key=T.nom_cellule):
        seq = T.sequence_cellule(seed_pilote, k, sous[k], lambda e: e["grappe"])
        res += [i for (i, g, m) in seq[:alloc.get(k, 0)]]
    return res


def planifier_pilote(camp, ids, seed):
    ordre = sorted(ids, key=lambda i: (cle_hachee(seed, "ordre-pilote", i), i))
    return [{"id_feuille": "%s-P%02d" % (PREFIXE_ID[camp], k), "id_origine": i, "groupe": "pilote", "lot": "pilote-lot01",
             "temoin": 0, "dispo": True} for k, i in enumerate(ordre, 1)]
