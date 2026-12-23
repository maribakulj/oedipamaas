"""Préparation mécanique du pilote SEL : sous-ensemble neuf, obtenu en retirant un préfixe de rang déjà annoté d'une sortie de pilote_textes.py.

    python3 -I pilote_exclure_prefixe.py ETAPE1_LARGE ETAPE1_DEJA_ANNOTE SORTIE_DOSSIER_NEUF

PROTOCOLE_SEL.md, § 9 : les textes du pilote sont les premiers textes de chaque langue au rang SHA-256(« 20261219|pilote|identifiant ») et « le préfixe est
stable ». Le sous-ensemble neuf est donc ETAPE1_LARGE moins ETAPE1_DEJA_ANNOTE, après contrôle que le second est bien, langue par langue, le préfixe du
premier (mêmes lignes de textes, mêmes lignes d'occurrences) ; sinon refus. La sortie a le format de pilote_textes.py (PROTOCOLE_SEL.md, § 4.2) : les lignes
conservées sont recopiées telles quelles ; rien n'est ré-étiqueté.
Justification du langage : préparation de données (docs/ARCHITECTURE_LANGAGES.md, § 5), hors moteur.
"""
import hashlib
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun_texte import rang_graine  # noqa: E402


def sha(p):
    with open(p, "rb") as f:
        return hashlib.sha256(f.read()).hexdigest()


def lignes(p):
    # découpage sur « \n » seul : un texte peut contenir U+2028, que str.splitlines() couperait
    with open(p, encoding="utf-8", newline="") as f:
        return [x for x in f.read().split("\n") if x]


def lire_etape1(d):
    textes = [(json.loads(x), x) for x in lignes(os.path.join(d, "textes_pilote.jsonl"))]
    occs = lignes(os.path.join(d, "occurrences_candidates.tsv"))
    return textes, occs[0], [(x.split("\t"), x) for x in occs[1:]]


def ecrire(chemin, liste):
    with open(chemin, "x", encoding="utf-8", newline="") as f:
        f.write("".join(x + "\n" for x in liste))


def main(large, exclu, sortie):
    if os.path.exists(sortie) and os.listdir(sortie):
        raise SystemExit("le dossier de sortie doit être neuf")
    textes, entete, occs = lire_etape1(large)
    textes_x, entete_x, occs_x = lire_etape1(exclu)
    if entete != entete_x:
        raise SystemExit("en-têtes d'occurrences différents")
    gardes, rangs = [], {}
    for langue in ("fr", "en"):
        tl = [(t, x) for t, x in textes if t["langue"] == langue]
        xl = [x for t, x in textes_x if t["langue"] == langue]
        if [t["id"] for t, _ in tl] != [t["id"] for t, _ in sorted(tl, key=lambda c: rang_graine(c[0]["id"], sel="pilote"))]:
            raise SystemExit("textes %s hors de l'ordre du rang" % langue)
        if not xl or len(xl) >= len(tl) or [x for _, x in tl[:len(xl)]] != xl:
            raise SystemExit("le dossier déjà annoté n'est pas un préfixe strict (%s)" % langue)
        gardes.extend(tl[len(xl):])
        rangs[langue] = [len(xl) + 1, len(tl)]
    ids_x = {t["id"] for t, _ in textes_x}
    if [x for c, x in occs if c[1] in ids_x] != [x for _, x in occs_x]:
        raise SystemExit("les occurrences du préfixe diffèrent entre les deux dossiers")
    ids = {t["id"] for t, _ in gardes}
    if ids & ids_x:
        raise SystemExit("texte commun au sous-ensemble et au préfixe exclu")
    oc = [(c, x) for c, x in occs if c[1] in ids]
    mots = sorted({(c[2], c[3], c[4]) for c, _ in oc})
    os.makedirs(sortie, exist_ok=True)
    ecrire(os.path.join(sortie, "textes_pilote.jsonl"), [x for _, x in gardes])
    ecrire(os.path.join(sortie, "pilote_textes_ids.tsv"), ["id\tlangue\tsha256_texte"] + ["%s\t%s\t%s" % (t["id"], t["langue"], t["sha256_texte"]) for t, _ in gardes])
    ecrire(os.path.join(sortie, "occurrences_candidates.tsv"), [entete] + [x for _, x in oc])
    ecrire(os.path.join(sortie, "mots_a_interroger.tsv"), ["langue\tcat\tlemme"] + ["\t".join(m) for m in mots])
    with open(os.path.join(large, "MANIFESTE.json"), encoding="utf-8") as f:
        man_large = json.load(f)
    par = {}
    for c, _ in oc:
        k = "%s|%s" % (c[2], c[3])
        par[k] = par.get(k, 0) + 1
    man = {"graine": man_large["graine"], "rangs_par_langue": rangs, "textes": len(gardes), "occurrences": len(oc), "mots_distincts": len(mots),
           "reservoir_sha256": man_large["reservoir_sha256"], "udpipe": man_large["udpipe"], "par_langue_et_cat": par,
           "entrees_sha256": {"%s/%s" % (os.path.basename(os.path.normpath(d)), n): sha(os.path.join(d, n))
                              for d in (large, exclu) for n in ("textes_pilote.jsonl", "occurrences_candidates.tsv")}}
    with open(os.path.join(sortie, "MANIFESTE.json"), "x", encoding="utf-8") as f:
        json.dump(man, f, ensure_ascii=False, indent=1)
    print(json.dumps({k: man[k] for k in ("rangs_par_langue", "textes", "occurrences", "mots_distincts", "par_langue_et_cat")}, ensure_ascii=False))


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2], sys.argv[3])
