#!/usr/bin/env python3
"""Point d'entrée des lignes de base lexicales L0, L1a, L1b et de l'univers U-tout (banc comparatif du codage libre,
lot 1 ; protocole docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md, § 2.2, 2.3, 2.7 et 9.1 ; format commun :
FORMAT_SORTIE.md du dossier de données du banc).

Python se justifie au § 9.1 du protocole : expérimentation et mesure, indépendance envers le moteur. Aucun import de
oedipamaas/ ; seul le binaire UDPipe 1 (programme externe) est appelé.
"""
import argparse
import hashlib
import json
import math
import os
import platform
import statistics
import subprocess
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import iconclass                                     # noqa: E402
import l1_bm25                                       # noqa: E402
from l0_appui_lexical import IndexL0                 # noqa: E402
from l1_bm25 import IndexBM25                        # noqa: E402
from lemmes import (CacheLemmes, MODELES, UDPipe, empreinte_mots_vides, lemmes_contenu,  # noqa: E402
                    sha256_fichier)
from preparation import construire_vue               # noqa: E402

DONNEES = "/home/user/donnees"
SYSTEMES = ("L0", "L1a", "L1b")
TYPES = ("positif", "negatif", "indetermine")


def sha256_octets(b):
    return hashlib.sha256(b).hexdigest()


def json_ligne(o):
    return json.dumps(o, ensure_ascii=False, separators=(", ", ": "))


def sha_dossier(motif_dir):
    """Empreinte d'un ensemble de fichiers (noms relatifs triés + empreinte de chaque)."""
    h = hashlib.sha256()
    for racine, _, fichiers in sorted(os.walk(motif_dir)):
        for f in sorted(fichiers):
            chemin = os.path.join(racine, f)
            h.update(os.path.relpath(chemin, motif_dir).encode("utf-8") + b"\0" + sha256_fichier(chemin).encode() + b"\n")
    return h.hexdigest()


def git(depot, *args):
    return subprocess.run(["git", "-C", depot] + list(args), capture_output=True, text=True, check=True).stdout


def charger_textes(chemin):
    """Textes de T-c5 : liste triée de (langue, fiche, type_de_texte, texte) ; un texte null n'est pas un texte."""
    with open(chemin, encoding="utf-8") as f:
        fiches = json.load(f)
    res = []
    for d in fiches:
        for t in TYPES:
            if d.get(t) is not None:
                res.append((d["langue"], d["k"], t, d[t]))
    res.sort(key=lambda x: (x[0], x[1], x[2]))
    return res


def executer(a):
    t_debut = time.perf_counter()
    code = os.path.dirname(os.path.abspath(__file__))
    depot = git(code, "rev-parse", "--show-toplevel").strip()
    commit = git(depot, "rev-parse", "HEAD").strip()
    modif = [l for l in git(depot, "status", "--porcelain", "--", code).splitlines()]
    os.makedirs(a.sortie, exist_ok=True)
    cache_dir = a.cache if a.cache else os.path.join(a.sortie, "cache_lemmes")

    # --- entrées
    notations, enfants, singul = iconclass.lire_notations(os.path.join(a.iconclass, "notations.txt"))
    univers = iconclass.univers_tout(notations)
    parents = iconclass.parents_depuis_enfants(enfants)
    textes = charger_textes(a.textes)
    langues = sorted(set(t[0] for t in textes))
    udp = UDPipe(a.udpipe, a.modeles)
    cache = CacheLemmes(cache_dir, udp)

    # --- configuration et empreintes
    modules = sorted(f for f in os.listdir(code) if f.endswith(".py"))
    empreintes_code = {f: sha256_fichier(os.path.join(code, f)) for f in modules}
    entrees = {
        "textes": sha256_fichier(a.textes),
        "notations.txt": sha256_fichier(os.path.join(a.iconclass, "notations.txt")),
        "iconclass_txt": sha_dossier(os.path.join(a.iconclass, "txt")),
        "iconclass_kw": sha_dossier(os.path.join(a.iconclass, "kw")),
        "udpipe": {l: udp.empreinte(l) for l in langues},
        "mots_vides": empreinte_mots_vides(),
    }
    params = {"L0": {}, "L1a": {"k1": l1_bm25.K1, "b": l1_bm25.B, "top": l1_bm25.TOP},
              "L1b": {"k1": l1_bm25.K1, "b": l1_bm25.B, "top": l1_bm25.TOP}}
    versions = {}
    for s in SYSTEMES:
        cfg = {"systeme": s, "params": params[s], "code": empreintes_code, "entrees": entrees}
        versions[s] = "%s+%s" % (commit, sha256_octets(json.dumps(cfg, sort_keys=True).encode("utf-8"))[:12])

    # --- vues par langue
    ic = {"dossier": a.iconclass}
    vues, indexes = {}, {}
    t0 = time.perf_counter(); c0 = time.process_time()
    for l in langues:
        vues[l] = construire_vue(l, ic, cache, univers, parents)
        v = vues[l]
        indexes[l] = {"L0": IndexL0(v.appuis, {n: set(c) for n, c in v.docs_a}, univers),
                      "L1a": IndexBM25(v.docs_a), "L1b": IndexBM25(v.docs_b)}
    t_compil = {"cpu": time.process_time() - c0, "mur": time.perf_counter() - t0}

    # --- lemmatisation des textes (par langue, un seul appel)
    lem_textes = {}
    t0 = time.perf_counter(); u0 = dict(udp.stats)
    for l in langues:
        idx = [i for i, t in enumerate(textes) if t[0] == l]
        res = udp.lemmatiser([textes[i][3] for i in idx], l)
        for i, r in zip(idx, res):
            lem_textes[i] = r
    t_lemm = {"mur": time.perf_counter() - t0, "cpu_enfant": udp.stats["cpu_enfant"] - u0["cpu_enfant"],
              "textes": len(textes)}

    # --- exécution des trois systèmes
    us = set(univers)
    sorties = {s: [] for s in SYSTEMES}
    par_texte = {s: [] for s in SYSTEMES}
    chrono = {s: [] for s in SYSTEMES}      # (cpu, mur) réels, même quand --temps-fige les masque dans les fichiers
    for i, (langue, fiche, typ, _) in enumerate(textes):
        for s in SYSTEMES:
            tc, tm = time.process_time(), time.perf_counter()
            lc = lemmes_contenu(lem_textes[i], langue)
            etat, erreur = "complet", None
            try:
                if s == "L0":
                    cand = indexes[langue]["L0"].proposer(lc)
                    cand.sort(key=lambda x: (-x[1], x[0]))
                    lignes = [(n, sc, d) for n, sc, d in cand]
                else:
                    cl = indexes[langue][s].classer(lc)
                    repli = vues[langue].repli_anglais
                    lignes = [(n, sc, {"mots_apparies": m, "libelle_repli_anglais": n in repli}) for n, sc, m in cl]
                for n, _, _ in lignes:
                    if n not in us:
                        raise ValueError("notation hors univers émise : %s" % n)
                rows = [{"systeme": s, "version": versions[s], "langue": langue, "fiche": fiche,
                         "type_de_texte": typ, "notation": n, "score": sc, "rang": r, "details": d}
                        for r, (n, sc, d) in enumerate(lignes, 1)]
            except Exception as e:                      # l'erreur est consignée, jamais masquée
                etat, erreur, rows = "erreur", repr(e), []
            tc, tm = time.process_time() - tc, time.perf_counter() - tm
            sorties[s].extend(rows)
            chrono[s].append((tc, tm))
            ligne = {"systeme": s, "version": versions[s], "langue": langue, "fiche": fiche, "type_de_texte": typ,
                     "etat": etat, "temps_cpu": 0.0 if a.temps_fige else round(tc, 6),
                     "temps_mur": 0.0 if a.temps_fige else round(tm, 6), "nombre_couples": len(rows),
                     "nombre_lemmes_requete": len(set(lc))}
            if erreur:
                ligne["erreur"] = erreur
            par_texte[s].append(ligne)

    # --- écriture
    fichiers = {}
    for s in SYSTEMES:
        for nom, lignes in ((s + ".jsonl", sorties[s]), (s + ".textes.jsonl", par_texte[s])):
            chemin = os.path.join(a.sortie, nom)
            with open(chemin, "w", encoding="utf-8", newline="\n") as f:
                for o in lignes:
                    f.write(json_ligne(o) + "\n")
            fichiers[nom] = chemin
    chemin = os.path.join(a.sortie, "univers_tout.txt")
    with open(chemin, "w", encoding="utf-8", newline="\n") as f:
        for n in univers:
            f.write(n + "\n")
    fichiers["univers_tout.txt"] = chemin

    # --- manifeste et rapport
    duree = time.perf_counter() - t_debut
    manifeste = {
        "commit": commit, "arbre_modifie": modif, "versions": versions,
        "configuration": {"parametres": params, "empreintes_code": empreintes_code},
        "entrees": entrees,
        "chemins_entrees": {"iconclass": a.iconclass, "textes": a.textes, "udpipe": a.udpipe, "modeles": a.modeles},
        "sorties": {n: sha256_fichier(c) for n, c in sorted(fichiers.items())},
        "cache_lemmes": {"%s/%s" % k: v for k, v in sorted(cache.journal.items())},
        "logiciels": {"python": platform.python_version(), "plateforme": platform.platform(),
                      "udpipe": {l: udp.version() for l in langues[:1]}},
        "options": {"temps_fige": a.temps_fige},
        "duree_s": round(duree, 3),
    }
    with open(os.path.join(a.sortie, "MANIFESTE.json"), "w", encoding="utf-8") as f:
        json.dump(manifeste, f, ensure_ascii=False, indent=2, sort_keys=True)
        f.write("\n")
    ecrire_rapport(a, textes, vues, singul, sorties, par_texte, chrono, t_compil, t_lemm, udp, duree, univers)
    return manifeste


def quantile(xs, q):
    xs = sorted(xs)
    if not xs:
        return float("nan")
    k = (len(xs) - 1) * q
    lo, hi = math.floor(k), math.ceil(k)
    return xs[lo] + (xs[hi] - xs[lo]) * (k - lo)


def ecrire_rapport(a, textes, vues, singul, sorties, par_texte, chrono, t_compil, t_lemm, udp, duree, univers):
    L = ["# Lot 1 : lignes de base lexicales L0, L1a, L1b sur T-c5", "",
         "Rapport produit par `outils/comparaisons/lancer_lexicales.py` ; détails et empreintes dans `MANIFESTE.json`.",
         "Le temps d'exécution et les temps par texte ne sont pas reproductibles à l'octet ; tous les autres fichiers le sont.", ""]
    L += ["## Textes", "", "| langue | type | textes |", "|---|---|---|"]
    from collections import Counter
    c = Counter((t[0], t[2]) for t in textes)
    for (l, t), n in sorted(c.items()):
        L.append("| %s | %s | %d |" % (l, t, n))
    L.append("| total | | %d |" % len(textes))
    L += ["", "## Couples émis (texte, notation)", "",
          "| système | langue | type | textes | couples | textes sans sortie | textes en erreur |", "|---|---|---|---|---|---|---|"]
    for s in SYSTEMES:
        cc = Counter(); tt = Counter(); zz = Counter(); ee = Counter()
        for o in par_texte[s]:
            k = (o["langue"], o["type_de_texte"])
            tt[k] += 1; cc[k] += o["nombre_couples"]
            zz[k] += o["nombre_couples"] == 0
            ee[k] += o["etat"] != "complet"
        for k in sorted(tt):
            L.append("| %s | %s | %s | %d | %d | %d | %d |" % (s, k[0], k[1], tt[k], cc[k], zz[k], ee[k]))
        L.append("| %s | total | | %d | %d | %d | %d |" % (s, sum(tt.values()), sum(cc.values()), sum(zz.values()), sum(ee.values())))
    L += ["", "## Textes sans sortie", ""]
    for s in SYSTEMES:
        sans = [(o["langue"], o["fiche"], o["type_de_texte"]) for o in par_texte[s] if o["nombre_couples"] == 0]
        L.append("- %s : %d texte(s)%s" % (s, len(sans), " : " + ", ".join("%s/%s/%s" % x for x in sans[:30]) + (" ..." if len(sans) > 30 else "") if sans else ""))
    L += ["", "## Univers U-tout", "", "%d notations (`univers_tout.txt`) : celles de notations.txt sans « + » ni « ( »."
          % len(univers), "",
          "Singularités de notations.txt : blocs sans N : %d ; notations répétées (enfants fusionnés) : %s."
          % (singul["blocs_sans_N"], ", ".join(singul["N_repetes"]) or "aucune"), "",
          "Règle des ancêtres (L1b) : les parents d'une notation sont toutes les notations qui la listent dans leur champ C "
          "de notations.txt ; les ancêtres sont la fermeture transitive (plusieurs parents possibles).", ""]
    L += ["## Libellés, mots-clés et appuis par langue", ""]
    cles = sorted(next(iter(vues.values())).comptes)
    ls = sorted(vues)
    L.append("| mesure | " + " | ".join(ls) + " |")
    L.append("|---|" + "---|" * len(ls))
    for k in cles:
        L.append("| %s | " % k + " | ".join(str(vues[l].comptes[k]) for l in ls) + " |")
    L += ["", "## Temps (CPU du processus Python, hors lemmatisation du texte)", "",
          "Temps par texte = lemmes de contenu de la requête + appariement/classement + construction des lignes ; la "
          "lemmatisation du texte (UDPipe, un appel par langue) et la préparation des index sont comptées à part.", "",
          "| système | textes | médiane CPU (ms) | 95e centile CPU (ms) | médiane mur (ms) | 95e centile mur (ms) |", "|---|---|---|---|---|---|"]
    for s in SYSTEMES:
        cpu = [x[0] * 1000 for x in chrono[s]]
        mur = [x[1] * 1000 for x in chrono[s]]
        L.append("| %s | %d | %.3f | %.3f | %.3f | %.3f |" % (s, len(cpu), statistics.median(cpu) if cpu else float("nan"),
                                                       quantile(cpu, .95), statistics.median(mur) if mur else float("nan"), quantile(mur, .95)))
    L += ["", "Préparation (documents, index L0/L1a/L1b, toutes langues, lemmatisation des chaînes Iconclass comprise "
          "quand le cache est absent) : %.1f s CPU Python, %.1f s mur." % (t_compil["cpu"], t_compil["mur"]),
          "Lemmatisation des %d textes par UDPipe : %.2f s mur, %.2f s CPU (processus enfants) ; soit %.1f ms CPU par texte en moyenne."
          % (t_lemm["textes"], t_lemm["mur"], t_lemm["cpu_enfant"], 1000 * t_lemm["cpu_enfant"] / max(1, t_lemm["textes"])),
          "Durée totale : %.1f s." % duree, ""]
    L += ["## Cache de lemmatisation Iconclass", ""]
    L.append("Dossier : `%s` (en-tête avec empreinte du modèle, du binaire et des chaînes ; contenu vérifié par empreinte)." %
             (a.cache if a.cache else os.path.join(a.sortie, "cache_lemmes")))
    L.append("")
    L.append("Écarts forme/position à l'alignement UDPipe (jetons dont la forme diffère du texte découpé) : %d." % udp.stats["ecarts_forme"])
    with open(os.path.join(a.sortie, "rapport.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(L) + "\n")


def lire_args(argv=None):
    p = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    p.add_argument("--iconclass", default=os.path.join(DONNEES, "iconclass-data"))
    p.add_argument("--textes", default=os.path.join(DONNEES, "banc_comparatif", "textes", "textes_c5.json"))
    p.add_argument("--sortie", default=os.path.join(DONNEES, "banc_comparatif", "lot1"))
    p.add_argument("--cache", default=None, help="dossier du cache de lemmatisation (défaut : <sortie>/cache_lemmes)")
    p.add_argument("--udpipe", default=os.environ.get("UDPIPE_BINAIRE", os.path.join(DONNEES, "udpipe-src", "src", "udpipe")))
    p.add_argument("--modeles", default=os.environ.get("UDPIPE_MODELES", os.path.join(DONNEES, "udpipe-modeles")))
    p.add_argument("--temps-fige", action="store_true",
                   help="écrit 0 dans les temps des .textes.jsonl (contrôle du déterminisme à l'octet)")
    return p.parse_args(argv)


if __name__ == "__main__":
    executer(lire_args())
