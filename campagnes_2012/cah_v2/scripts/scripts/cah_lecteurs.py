"""Second et troisième lecteurs (dispositif A, § 3.2 ; CAH.Q13) : sélection des éléments, après le retour de H1 (puis de H2).

H2 annote, en aveugle (de H1 aussi), deux groupes mêlés : (a) les éléments où H1 ≠ étiquette finale des agents ou `ne_sait_pas` = 1
(§ 3.3), (b) 20 % des autres, tirés par hachage de la graine effective (pour qu'il ne sache pas lesquels sont contestés).
H3 lit, à l'aveugle de H1, de H2 et des agents, les éléments que la règle de `cah_analyse.reference_finale` ne tranche pas
(trois lectures différentes, « H1 = agents ≠ H2 », ne_sait_pas non résolu : CAH.Q13). Le test-retest (doublons, temoin = 1) n'est lu
ni par H2 ni par H3 : la première présentation de H1 fait foi.
Les feuilles de H2 et de H3 ont les mêmes colonnes (liste blanche) et les mêmes id_feuille que celles de H1 ; l'ordre est une
permutation seedée indépendante du groupe. La sélection est écrite dans un fichier de clé (jamais remis).
"""
import json
import math
import os

import cah_commun as C
import cah_analyse as A

FRACTION_TEMOINS_H2 = 0.20      # § 3.2, dispositif A : 20 % tirés au hasard parmi les autres


def lire_reponses(fichiers):
    rep = {}
    for f in fichiers:
        _, rows = C.lire_tsv(f)
        for r in rows:
            rep[r["id_feuille"]] = r
    return rep


def lecture(r):
    """Étiquette d'une ligne remplie, ou NS si `ne_sait_pas` vaut 1 ou si la réponse est vide."""
    if r is None:
        return None
    if r.get("ne_sait_pas") == "1" or r.get("reponse", "") == "":
        return A.NS
    return r["reponse"]


def _contexte(out, camp, palier="15"):
    """`palier` : « 15 » (cœur + extension) ou « 10 » (cœur seul, si l'on s'arrête à 10 % : § 2.3, décision de budget seulement)."""
    nom = C.NOM_CAMPAGNE[camp]
    _, cle = C.lire_tsv(os.path.join(out, "cle", "%s_cle_tirage.tsv" % nom))
    pop_path = os.path.join(out, "population", "%s_population.tsv" % nom)
    seed = C.graine_effective(camp, "sha256:" + C.sha256_fichier(pop_path))
    contenu = {json.loads(l)["id"]: json.loads(l) for l in open(os.path.join(out, "population", "%s_contenu.jsonl" % nom), encoding="utf-8")}
    premiers = [r for r in cle if r["temoin"] == "0" and r["texte_disponible"] == "1" and (palier == "15" or r["echantillon"] == "coeur")]
    return cle, seed, contenu, premiers


def selection_h2(out, camp, fichiers_h1, palier="15"):
    """Retourne (liste des lignes de clé choisies, groupe par id_feuille, réponses de H1)."""
    _, seed, _, premiers = _contexte(out, camp, palier)
    h1 = lire_reponses(fichiers_h1)
    manquants = [r["id_feuille"] for r in premiers if r["id_feuille"] not in h1]
    if manquants:
        raise SystemExit("ARRÊT : éléments absents des feuilles de H1 : %s" % manquants[:5])
    contestes, autres = [], []
    for r in premiers:
        if lecture(h1[r["id_feuille"]]) != r["etiquette_finale"]:        # inclut ne_sait_pas (§ 3.3)
            contestes.append(r)
        else:
            autres.append(r)
    k = int(math.ceil(FRACTION_TEMOINS_H2 * len(autres) - 1e-9))
    temoins = sorted(autres, key=lambda r: (C.cle_hachee(seed, "h2-temoins", r["id_origine"]), r["id_origine"]))[:k]
    groupe = {r["id_feuille"]: "conteste" for r in contestes}
    groupe.update({r["id_feuille"]: "temoin" for r in temoins})
    return contestes + temoins, groupe, h1


def selection_h3(out, camp, fichiers_h1, fichiers_h2, palier="15"):
    """Éléments à départager par H3 (CAH.Q13). Retourne (lignes de clé, motif par id_feuille, h1, h2)."""
    _, seed, _, premiers = _contexte(out, camp, palier)
    h1 = lire_reponses(fichiers_h1)
    h2 = lire_reponses(fichiers_h2)
    choisis, motif = [], {}
    for r in premiers:
        a = r["etiquette_finale"]
        ref, statut = A.reference_finale(a, lecture(h1[r["id_feuille"]]), lecture(h2.get(r["id_feuille"])))
        if statut.startswith("non_tranche"):
            choisis.append(r)
            motif[r["id_feuille"]] = statut.split(":", 1)[1]
    return choisis, motif, h1, h2


def ecrire_feuilles(out, camp, dest, choisis, prefixe, graine_ordre):
    _, seed, contenu, _ = _contexte(out, camp)
    choisis = sorted(choisis, key=lambda r: (C.cle_hachee(seed, graine_ordre, r["id_origine"]), r["id_origine"]))
    L = C.TAILLE_LOT[camp]
    lots = [choisis[i:i + L] for i in range(0, len(choisis), L)]
    for n, lot in enumerate(lots, 1):
        lignes = []
        for r in lot:
            d = {"id_feuille": r["id_feuille"]}
            d.update({c: contenu[r["id_origine"]][c] for c in C.COLONNES_CONTENU[camp]})
            lignes.append([d.get(c, "") for c in C.COLONNES_FEUILLE[camp]])
        C.ecrire_tsv(os.path.join(dest, "%s_%s-lot%02d.tsv" % (camp, prefixe, n)), C.COLONNES_FEUILLE[camp], lignes)
    return choisis, len(lots)


def construire_h2(out, camp, dest, fichiers_h1, palier="15"):
    choisis, groupe, h1 = selection_h2(out, camp, fichiers_h1, palier)
    choisis, nb_lots = ecrire_feuilles(out, camp, dest, choisis, "H2", "h2-ordre")
    C.ecrire_tsv(os.path.join(dest, "cle_h2_%s.tsv" % camp), ["id_feuille", "id_origine", "groupe", "reponse_h1", "etiquette_finale"],
                 [[r["id_feuille"], r["id_origine"], groupe[r["id_feuille"]], lecture(h1[r["id_feuille"]]), r["etiquette_finale"]]
                  for r in sorted(choisis, key=lambda r: r["id_feuille"])])
    return {"contestes": sum(1 for g in groupe.values() if g == "conteste"), "temoins": sum(1 for g in groupe.values() if g == "temoin"), "lots": nb_lots}


def construire_h3(out, camp, dest, fichiers_h1, fichiers_h2, palier="15"):
    choisis, motif, h1, h2 = selection_h3(out, camp, fichiers_h1, fichiers_h2, palier)
    choisis, nb_lots = ecrire_feuilles(out, camp, dest, choisis, "H3", "h3-ordre")
    C.ecrire_tsv(os.path.join(dest, "cle_h3_%s.tsv" % camp), ["id_feuille", "id_origine", "motif", "reponse_h1", "reponse_h2", "etiquette_finale"],
                 [[r["id_feuille"], r["id_origine"], motif[r["id_feuille"]], lecture(h1[r["id_feuille"]]), lecture(h2.get(r["id_feuille"])) or "",
                   r["etiquette_finale"]] for r in sorted(choisis, key=lambda r: r["id_feuille"])])
    return {"a_departager": len(choisis), "lots": nb_lots}
