"""Préparation mécanique du pilote SEL, étape 3 : tirage déterministe des 40 occurrences par langue et feuilles d'annotation vides.

    python3 -I pilote_tirer_v2.py ETAPE1 CANDIDATS_K_DOSSIER K_DOSSIER SORTIE_DOSSIER_NEUF [--test] [--max-candidats N] [--prefixe P]

Version 2 de pilote_tirer.py (l'original reste intact). Trois changements, le reste est inchangé :
  (a) PROTOCOLE_SEL.md, § 5.1 (« sans statut de K ») : la ligne d'un candidat AAT ne nomme plus K ;
  (b) PROTOCOLE_SEL.md, § 5.3 (M et X) et GUIDE_ANNOTATION_SEL_v0.2.md, § 3 et § 4 : la consigne de la ligne M cite « oui », « non » et « X » ;
  (c) PROTOCOLE_SEL.md, § 4.4 (plafond « provisoire », à trancher après le pilote) : le plafond est l'option --max-candidats (30 par défaut : ancien
      comportement) ; la classe « 10+ » s'écrit « 10 à N » ; le rapport compte les occurrences au-delà de N par langue.

  ETAPE1               sortie de pilote_textes.py (textes_pilote.jsonl, occurrences_candidates.tsv)
  CANDIDATS_K_DOSSIER  sortie de l'outil d'extraction des candidats de K (SPEC_OUTIL_CANDIDATS_K.md) : candidats_k.tsv, mots_k.tsv, MANIFESTE_candidats.json
  K_DOSSIER            le K de E7 (k.pl lu comme texte, pour les libellés AAT et les votes DBnary seulement : les candidats viennent de l'outil)
  --test               accepte un fichier de candidats marqué « test » (jamais pour le pilote réel)
  --max-candidats N    plafond d'éligibilité (30 par défaut ; au moins 10, sinon la classe « 10 à N » n'a pas de sens)
  --prefixe P          préfixe des identifiants d'occurrences des feuilles (PIL par défaut ; un second tirage en prend un autre, pour ne pas doubler le premier)

Règles (PROTOCOLE_SEL.md, § 9) : éligible = 2 à N candidats (N = --max-candidats) ; quotas par catégorie (n 28, v 8, a 4) et par classe d'ambiguïté (2-3 : 14, 4-9 :
13, 10 à N : 13) pour 40 ; au plus 4 occurrences par texte ; rang = SHA-256(« 20261219|pilote_occ|occurrence ») ; aucun quota relâché en silence : un
manque est écrit dans rapport_tirage.json. Ordre des sens présenté : SHA-256(« 20261219|ordre|occurrence|nœud ») (aléatoire fixé, sans rang, sans provenance).
Les feuilles ne portent ni notation, ni libellé Iconclass, ni fondement, ni provenance, ni score : tout cela est dans cle/ (jamais remis à un annotateur).
Justification du langage : préparation de données (docs/ARCHITECTURE_LANGAGES.md, § 5), hors moteur.
"""
import argparse
import collections
import hashlib
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun_texte import GRAINE, rang_graine  # noqa: E402
import gloses  # noqa: E402

MAX_CAND_DEFAUT = 30  # PROTOCOLE_SEL.md, § 4.4 (L1) : 2 à 30 candidats ; les occurrences au-delà du plafond ne sont pas tirées mais comptées
QUOTA_CAT = {"n": 28, "v": 8, "a": 4}  # PROTOCOLE_SEL.md, § 9
MAX_PAR_TEXTE = 4
WN = "/home/user/donnees/WordNet-3.0/dict"
WOLF = "/home/user/donnees/ressources/omw/omw-1.4/fra/wn-data-fra.tab"
DBNARY = "/home/user/donnees/ressources/dbnary/fr_dbnary_ontolex.ttl.bz2"
NOM_CAT = {"n": "nom", "v": "verbe", "a": "adjectif"}


def classe(n, max_cand):
    # PROTOCOLE_SEL.md, § 4.5 et § 9 : classes d'ambiguïté 2-3, 4-9, 10 au plafond
    return "2-3" if n <= 3 else "4-9" if n <= 9 else "10 à %d" % max_cand


def quotas_classe(max_cand):
    # PROTOCOLE_SEL.md, § 9 : quotas par classe (2-3 : 14, 4-9 : 13, 10 au plafond : 13), par langue
    return {"2-3": 14, "4-9": 13, "10 à %d" % max_cand: 13}


def lire_tsv(chemin):
    with open(chemin, encoding="utf-8") as f:
        ent = next(f).rstrip("\n").split("\t")
        return [dict(zip(ent, l.rstrip("\n").split("\t"))) for l in f if l.strip()]


def sha(p):
    return hashlib.sha256(open(p, "rb").read()).hexdigest()


def id_dbnary_sens(ident):
    """'http://kaiko.getalp.org/dbnary/fra/__ws_3_texte__nom__1' -> ('texte__nom__1', 3) ; sens ouvert issu de DBnary (identifiant de l'acception)"""
    p = "http://kaiko.getalp.org/dbnary/fra/__ws_"
    if ident.startswith(p):
        n, _, entree = ident[len(p):].partition("_")
        if n.isdigit():
            return entree, int(n)
    return None


def id_wn(ident):
    """'wn30:02934594-a' -> ('02934594', 'a')"""
    if ident.startswith("wn30:") and len(ident) == 15:
        return ident[5:13], ident[14]
    return None


def main(etape1, cdir, kdir, sortie, test=False, max_cand=MAX_CAND_DEFAUT, prefixe="PIL"):
    if max_cand < 10:
        raise SystemExit("--max-candidats doit valoir au moins 10 (classe « 10 à N »)")
    quota_classe = quotas_classe(max_cand)
    if os.path.exists(sortie) and os.listdir(sortie):
        raise SystemExit("le dossier de sortie doit être neuf")
    man_c = json.load(open(os.path.join(cdir, "MANIFESTE_candidats.json"), encoding="utf-8"))
    if man_c.get("test") and not test:
        raise SystemExit("candidats marqués « test » : refusés sans --test")
    if test and not man_c.get("test"):
        raise SystemExit("--test sans fichier marqué test")
    cands = collections.defaultdict(list)
    for r in lire_tsv(os.path.join(cdir, "candidats_k.tsv")):
        cands[(r["langue"], r["cat"], r["lemme"])].append(r)
    # un même synset peut figurer sous deux nœuds de K (entier et ouvert(Id)) : une seule fiche par identifiant de ressource, les nœuds sont joints dans la clé
    nsens_k = {(r["langue"], r["cat"], r["lemme"]): int(r["n_sens"]) for r in lire_tsv(os.path.join(cdir, "mots_k.tsv"))}
    groupes = {}
    for cle, lst in cands.items():
        g = collections.OrderedDict()
        for c in sorted(lst, key=lambda c: (c["identifiant"], c["noeud"])):
            if c["identifiant"] in g:
                g[c["identifiant"]]["noeud"] += "+" + c["noeud"]
                g[c["identifiant"]]["nature"] += "+" + c["nature"]
            else:
                g[c["identifiant"]] = dict(c)
        groupes[cle] = list(g.values())
        if len(lst) != nsens_k.get(cle):
            raise SystemExit("candidats_k.tsv et mots_k.tsv divergent pour %s : %d lignes contre n_sens = %s" % (cle, len(lst), nsens_k.get(cle)))
    cands = groupes
    nsens = {k: len(v) for k, v in cands.items()}
    for k in nsens_k:
        nsens.setdefault(k, 0)
    textes = {}
    for l in open(os.path.join(etape1, "textes_pilote.jsonl"), encoding="utf-8"):
        t = json.loads(l)
        textes[t["id"]] = t
    occs = lire_tsv(os.path.join(etape1, "occurrences_candidates.tsv"))
    manque_k = [o["occurrence"] for o in occs if (o["langue"], o["cat"], o["lemme"]) not in nsens]
    if manque_k:
        raise SystemExit("mots absents de la sortie de l'outil (%d) : pas de repli ; premier : %s" % (len(manque_k), manque_k[0]))
    rapport = {"graine": GRAINE, "max_candidats": max_cand, "quota_cat": QUOTA_CAT, "quota_classe": quota_classe, "max_par_texte": MAX_PAR_TEXTE, "test": test, "langues": {}}
    tires = []
    for langue in ("fr", "en"):
        el, rej = [], collections.Counter()
        for o in occs:
            if o["langue"] != langue:
                continue
            n = nsens[(langue, o["cat"], o["lemme"])]
            if n < 2:
                rej["moins_de_2_sens"] += 1
            elif n > max_cand:  # PROTOCOLE_SEL.md, § 4.4 : non tirée, comptée
                rej["plus_de_%d_sens" % max_cand] += 1
            else:
                o["n"] = n
                o["classe"] = classe(n, max_cand)
                el.append(o)
        el.sort(key=lambda o: rang_graine(o["occurrence"], sel="pilote_occ"))
        cc, ck, ct, ch = collections.Counter(), collections.Counter(), collections.Counter(), []
        for o in el:
            if len(ch) >= 40:
                break
            if cc[o["cat"]] >= QUOTA_CAT[o["cat"]] or ck[o["classe"]] >= quota_classe[o["classe"]] or ct[o["texte"]] >= MAX_PAR_TEXTE:
                continue
            cc[o["cat"]] += 1; ck[o["classe"]] += 1; ct[o["texte"]] += 1
            ch.append(o)
        rapport["langues"][langue] = {"occurrences_candidates": sum(1 for o in occs if o["langue"] == langue), "eligibles": len(el), "rejetees": dict(rej),
                                      "au_dela_du_plafond": rej["plus_de_%d_sens" % max_cand],  # PROTOCOLE_SEL.md, § 4.4 : comptées par langue, 0 compris
                                      "tirees": len(ch), "par_cat": dict(cc), "par_classe": dict(ck), "textes": len({o["texte"] for o in ch}),
                                      "quota_non_atteint": {"cat": {c: q - cc[c] for c, q in QUOTA_CAT.items() if cc[c] < q},
                                                            "classe": {c: q - ck[c] for c, q in quota_classe.items() if ck[c] < q}}}
        tires.extend((langue, i + 1, o) for i, o in enumerate(ch))
    # ressources de glose
    wn, wolf = gloses.charger_wordnet(WN), gloses.charger_wolf(WOLF)
    ids_aat, paires_vote, entrees_sens = set(), set(), set()
    for langue, _, o in tires:
        for c in cands[(langue, o["cat"], o["lemme"])]:
            if c["identifiant"].startswith("aat:"):
                ids_aat.add(c["identifiant"])
            if langue == "fr" and id_wn(c["identifiant"]):
                paires_vote.add((o["lemme"], c["identifiant"]))
            if langue == "fr" and id_dbnary_sens(c["identifiant"]):
                entrees_sens.add(id_dbnary_sens(c["identifiant"])[0])
    kpl = os.path.join(kdir, "k.pl")
    aat = gloses.etiquettes_aat(kpl, ids_aat) if ids_aat else {}
    votes = gloses.votes_dbnary(kpl, paires_vote) if paires_vote else {}
    entrees = {u.rsplit("/", 1)[1] for us in votes.values() for u in us} | entrees_sens
    defs = gloses.definitions_dbnary(DBNARY, entrees) if entrees else {}
    os.makedirs(os.path.join(sortie, "feuilles"))
    os.makedirs(os.path.join(sortie, "cle"))
    cle_rows, feuilles = [], {"fr": [], "en": []}
    for langue, k, o in tires:
        oid = "%s-%s-%03d" % (prefixe, langue, k)
        t = textes[o["texte"]]["texte"]
        d, f = int(o["debut"]), int(o["fin"])
        marque = t[:d] + "⟦" + t[d:f] + "⟧" + t[f:]
        cs = cands[(langue, o["cat"], o["lemme"])]
        ordre = sorted(cs, key=lambda c: hashlib.sha256(("%d|ordre|%s|%s" % (GRAINE, o["occurrence"], c["noeud"])).encode()).hexdigest())
        for r, c in enumerate(ordre, 1):
            sid = "%s-s%02d" % (oid, r)
            ident = c["identifiant"]
            lem_en, lem_fr, glose, dfr = "", "", "", ""
            w = id_wn(ident)
            if w:
                lem, g = wn.get(w, ([], ""))
                lem_en, glose = ", ".join(lem), g or "(glose WordNet absente)"
                lem_fr = ", ".join(sorted(set(wolf.get(w, []))))
            elif ident.startswith("aat:"):
                et = aat.get(ident, {"en": [], "fr": []})
                lem_en, lem_fr = ", ".join(sorted(set(et["en"]))), ", ".join(sorted(set(et["fr"])))
                glose = "(concept du thésaurus AAT : pas de glose ; libellés ci-contre)"  # PROTOCOLE_SEL.md, § 5.1 : sans statut de K
            elif id_dbnary_sens(ident):
                glose = "(sens ouvert issu de DBnary : définition du Wiktionnaire ci-contre)"
            else:
                glose = "(sens ouvert hors WordNet et AAT : aucune glose disponible)"
            if langue == "fr":
                if id_dbnary_sens(ident):
                    e, num = id_dbnary_sens(ident)
                    dd = dict(defs.get(e, [])).get(num)
                    dfr = "[%s #%d] %s" % (e, num, dd) if dd else "(définition DBnary absente pour cette acception)"
                elif w:
                    us = votes.get((o["lemme"], ident), [])
                    ds = ["[%s #%d] %s" % (u.rsplit("/", 1)[1], n, dd) for u in us for n, dd in sorted(defs.get(u.rsplit("/", 1)[1], []))]
                    dfr = " || ".join(ds) if ds else "(aucune définition DBnary liée à ce candidat)"
                else:
                    dfr = "(aucune définition DBnary liée à ce candidat)"
            feuilles[langue].append([oid, marque, o["forme"], o["lemme"], NOM_CAT[o["cat"]], str(r), sid, lem_en, lem_fr, glose, dfr, "", ""])
            cle_rows.append([oid, sid, o["occurrence"], o["texte"], langue, o["cat"], o["lemme"], str(r), c["noeud"], c["nature"], ident, c["fondement"], c["ressources"],
                             o["n"], o["classe"]])
        # PROTOCOLE_SEL.md, § 5.3 (M et X) ; GUIDE_ANNOTATION_SEL_v0.2.md, § 3 et § 4 : « oui », « non » ou « X » sur la ligne M
        feuilles[langue].append([oid, marque, o["forme"], o["lemme"], NOM_CAT[o["cat"]], str(len(ordre) + 1), oid + "-M", "", "",
                                 "Aucun des sens ci-dessus ne convient (sens manquant) : écrire oui, non ou X (X : le mot est mal analysé)", "", "", ""])
    ent = ["occurrence", "texte", "forme", "lemme", "categorie", "rang_affichage", "sens", "lemmes_en", "lemmes_fr", "glose_wordnet_ou_libelle",
           "definitions_wiktionnaire_entrees_liees", "etiquette_A_P_N_I", "commentaire"]
    for langue in ("fr", "en"):
        with open(os.path.join(sortie, "feuilles", "pilote_%s.tsv" % langue), "w", encoding="utf-8") as fo:
            fo.write("\t".join(ent) + "\n")
            for r in feuilles[langue]:
                fo.write("\t".join(x.replace("\t", " ").replace("\n", " ") for x in r) + "\n")
    with open(os.path.join(sortie, "cle", "pilote_cle.tsv"), "w", encoding="utf-8") as fo:
        fo.write("\t".join(["occurrence", "sens", "occurrence_source", "texte", "langue", "cat", "lemme", "rang_affichage", "noeud_k", "nature", "identifiant", "fondement", "ressources",
                            "nb_candidats", "classe"]) + "\n")
        for r in cle_rows:
            fo.write("\t".join(str(x).replace("\t", " ") for x in r) + "\n")
    with open(os.path.join(sortie, "rapport_tirage.json"), "w", encoding="utf-8") as fo:
        json.dump(rapport, fo, ensure_ascii=False, indent=1)
    man = {"graine": GRAINE, "test": test, "candidats_k_manifeste": man_c, "entrees_sha256": {"textes_pilote.jsonl": sha(os.path.join(etape1, "textes_pilote.jsonl")),
           "occurrences_candidates.tsv": sha(os.path.join(etape1, "occurrences_candidates.tsv")), "candidats_k.tsv": sha(os.path.join(cdir, "candidats_k.tsv")),
           "mots_k.tsv": sha(os.path.join(cdir, "mots_k.tsv"))},
           "sorties_sha256": {os.path.join("feuilles", n): sha(os.path.join(sortie, "feuilles", n)) for n in sorted(os.listdir(os.path.join(sortie, "feuilles")))}}
    man["sorties_sha256"]["cle/pilote_cle.tsv"] = sha(os.path.join(sortie, "cle", "pilote_cle.tsv"))
    with open(os.path.join(sortie, "MANIFESTE.json"), "w", encoding="utf-8") as fo:
        json.dump(man, fo, ensure_ascii=False, indent=1)
    print(json.dumps(rapport["langues"], ensure_ascii=False))


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter, allow_abbrev=False)
    for nom in ("etape1", "cdir", "kdir", "sortie"):
        p.add_argument(nom)
    p.add_argument("--test", action="store_true")
    p.add_argument("--max-candidats", type=int, default=MAX_CAND_DEFAUT)
    p.add_argument("--prefixe", default="PIL")
    a = p.parse_args()
    main(a.etape1, a.cdir, a.kdir, a.sortie, a.test, a.max_candidats, a.prefixe)
