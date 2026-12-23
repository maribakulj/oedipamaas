"""Préparation mécanique du pilote SEL : sous-ensemble neuf sans les textes réservés à P-réel, complété par les textes suivants du rang.

    python3 -I pilote_retirer_reserves.py ETAPE1_LARGE ETAPE1_DEJA_ANNOTE POPULATION_P_REEL SORTIE_DOSSIER_NEUF [N_PAR_LANGUE=30]

Règle : les textes de P-réel sont réservés (décision d'orchestration du 23/12/2026) : ils ne vont dans aucun pilote ni dans aucun jeu SEL. Est réservé un texte
dont l'identifiant, l'identifiant natif (partie après le préfixe de source) ou l'empreinte normalisée (commun_texte.empreinte_normalisee) figure dans la
population. PROTOCOLE_SEL.md, § 3.6 (comme pour les représentants) : « les textes retirés sont remplacés par les suivants du rang » ; § 9 : rang
SHA-256(« 20261219|pilote|identifiant ») par langue, préfixe stable. Pour chaque langue : après le préfixe déjà annoté, on prend dans l'ordre du rang les N
premiers textes non réservés de ETAPE1_LARGE ; s'il en manque, refus. La sortie a le format de pilote_textes.py (PROTOCOLE_SEL.md, § 4.2), lignes recopiées
telles quelles. De la population, seuls les champs « id » et « empreinte_normalisee » sont gardés.
Justification du langage : préparation de données (docs/ARCHITECTURE_LANGAGES.md, § 5), hors moteur.
"""
import collections
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun_texte import empreinte_normalisee, rang_graine  # noqa: E402
from pilote_exclure_prefixe import ecrire, lignes, lire_etape1, sha  # noqa: E402


def natif(ident):
    return ident.split(":", 1)[-1]


def lire_reserves(population):
    ids, emps = set(), set()
    for x in lignes(population):
        d = json.loads(x)
        ids.add(d["id"])
        emps.add(d["empreinte_normalisee"])
    if not ids:
        raise SystemExit("population vide")
    return ids, {natif(i) for i in ids}, emps


def motifs(texte, reserves):
    ids, natifs, emps = reserves
    m = []
    if texte["id"] in ids:
        m.append("identifiant")
    if natif(texte["id"]) in natifs:
        m.append("identifiant_natif")
    if empreinte_normalisee(texte["texte"]) in emps:
        m.append("empreinte_normalisee")
    return m


def main(large, annote, population, sortie, n=30):
    if os.path.exists(sortie) and os.listdir(sortie):
        raise SystemExit("le dossier de sortie doit être neuf")
    textes, entete, occs = lire_etape1(large)
    textes_x, entete_x, occs_x = lire_etape1(annote)
    if entete != entete_x:
        raise SystemExit("en-têtes d'occurrences différents")
    ids_x = {t["id"] for t, _ in textes_x}
    if [x for c, x in occs if c[1] in ids_x] != [x for _, x in occs_x]:
        raise SystemExit("les occurrences du préfixe diffèrent entre les deux dossiers")
    reserves = lire_reserves(population)
    gardes, retenus, retires = [], {}, []
    for langue in ("fr", "en"):
        tl = [(t, x) for t, x in textes if t["langue"] == langue]
        xl = [x for t, x in textes_x if t["langue"] == langue]
        if [t["id"] for t, _ in tl] != [t["id"] for t, _ in sorted(tl, key=lambda c: rang_graine(c[0]["id"], sel="pilote"))]:
            raise SystemExit("textes %s hors de l'ordre du rang" % langue)
        if not xl or len(xl) >= len(tl) or [x for _, x in tl[:len(xl)]] != xl:
            raise SystemExit("le dossier déjà annoté n'est pas un préfixe strict (%s)" % langue)
        rangs = []
        for rang, (t, x) in enumerate(tl[len(xl):], len(xl) + 1):
            if len(rangs) == n:
                break
            m = motifs(t, reserves)
            if m:
                retires.append({"id": t["id"], "langue": langue, "rang": rang, "motifs": m})
                continue
            rangs.append(rang)
            gardes.append((t, x))
        if len(rangs) < n:
            raise SystemExit("textes %s insuffisants : %d sur %d (relancer pilote_textes.py avec un N plus grand)" % (langue, len(rangs), n))
        retenus[langue] = rangs
    if any(motifs(t, reserves) for t, _ in gardes):
        raise SystemExit("recoupement avec P-réel dans la sortie")
    ids = {t["id"] for t, _ in gardes}
    if ids & ids_x:
        raise SystemExit("texte commun au sous-ensemble et au préfixe annoté")
    oc = [(c, x) for c, x in occs if c[1] in ids]
    mots = sorted({(c[2], c[3], c[4]) for c, _ in oc})
    os.makedirs(sortie, exist_ok=True)
    ecrire(os.path.join(sortie, "textes_pilote.jsonl"), [x for _, x in gardes])
    ecrire(os.path.join(sortie, "pilote_textes_ids.tsv"), ["id\tlangue\tsha256_texte"] + ["%s\t%s\t%s" % (t["id"], t["langue"], t["sha256_texte"]) for t, _ in gardes])
    ecrire(os.path.join(sortie, "occurrences_candidates.tsv"), [entete] + [x for _, x in oc])
    ecrire(os.path.join(sortie, "mots_a_interroger.tsv"), ["langue\tcat\tlemme"] + ["\t".join(m) for m in mots])
    with open(os.path.join(large, "MANIFESTE.json"), encoding="utf-8") as f:
        man_large = json.load(f)
    man = {"graine": man_large["graine"], "n_par_langue": n, "rangs_retenus": retenus, "retires_reserves": retires, "textes": len(gardes), "occurrences": len(oc),
           "mots_distincts": len(mots), "reservoir_sha256": man_large["reservoir_sha256"], "udpipe": man_large["udpipe"],
           "par_langue_et_cat": dict(collections.Counter("%s|%s" % (c[2], c[3]) for c, _ in oc)),
           "entrees_sha256": {"%s/%s" % (os.path.basename(os.path.normpath(d)), nom): sha(os.path.join(d, nom))
                              for d in (large, annote) for nom in ("textes_pilote.jsonl", "occurrences_candidates.tsv")}}
    with open(os.path.join(sortie, "MANIFESTE.json"), "x", encoding="utf-8") as f:
        json.dump(man, f, ensure_ascii=False, indent=1)
    print(json.dumps({k: man[k] for k in ("retires_reserves", "textes", "occurrences", "mots_distincts", "par_langue_et_cat")}, ensure_ascii=False))


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4], int(sys.argv[5]) if len(sys.argv) > 5 else 30)
