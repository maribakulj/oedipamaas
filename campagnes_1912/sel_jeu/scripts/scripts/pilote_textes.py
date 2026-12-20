"""Préparation mécanique du pilote SEL, étape 1 : textes du pilote, occurrences de mots pleins, liste des mots à interroger dans K.

    python3 -I pilote_textes.py RESERVOIR_JSONL SORTIE_DOSSIER_NEUF [N_TEXTES_PAR_LANGUE=30]

  1. textes du pilote : pour chaque langue, les N premiers textes du réservoir par rang SHA-256(« 20261219|pilote|identifiant ») ; ils sont HORS du jeu
     (le tirage du jeu principal les exclut : pilote_textes_ids.tsv) ;
  2. étiquetage morpho-syntaxique : UDPipe 1.4 (binaire du projet, modèles UD 2.5 EWT et GSD, CC BY-NC-SA 4.0 : outil déjà employé par le projet) ;
     un appel par texte, sortie lue comme du texte (CoNLL-U), jamais exécutée ;
  3. occurrences : jetons dont l'UPOS est NOUN, VERB ou ADJ, de lemme alphabétique d'au moins 3 lettres ; identifiant « texte#début-fin » (positions de
     caractères du texte, fin exclue) ;
  4. mots à interroger : les triplets (langue, catégorie n|v|a, lemme) distincts, entrée de l'outil d'extraction des candidats de K
     (docs : SPEC_OUTIL_CANDIDATS_K.md).
Aucun tirage d'occurrence ici : il dépend du nombre de sens de K (étape 3, pilote_tirer.py).
Justification du langage : préparation de données et appel d'un analyseur externe (docs/ARCHITECTURE_LANGAGES.md, § 5), hors moteur.
"""
import hashlib
import json
import os
import re
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun_texte import GRAINE, rang_graine  # noqa: E402

UDPIPE = "/home/user/donnees/udpipe-src/src/udpipe"
MODELES = {"en": "/home/user/donnees/udpipe-modeles/english-ewt-ud-2.5-191206.udpipe",
           "fr": "/home/user/donnees/udpipe-modeles/french-gsd-ud-2.5-191206.udpipe"}
CAT = {"NOUN": "n", "VERB": "v", "ADJ": "a"}
LEMME_OK = re.compile(r"^[^\W\d_]+(?:[-'’][^\W\d_]+)*$", re.UNICODE)


def sha(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            h.update(b)
    return h.hexdigest()


def etiqueter(langue, texte):
    r = subprocess.run([UDPIPE, "--tokenize", "--tokenizer=ranges", "--tag", MODELES[langue]], input=texte.encode("utf-8"),
                       capture_output=True, check=True, timeout=300)
    for ligne in r.stdout.decode("utf-8").splitlines():
        if not ligne or ligne.startswith("#"):
            continue
        c = ligne.split("\t")
        if len(c) < 10 or "-" in c[0] or "." in c[0]:
            continue  # mots multi-jetons (« du » = de + le) : on garde les jetons syntaxiques ; les plages n'ont pas d'UPOS
        m = re.search(r"TokenRange=(\d+):(\d+)", c[9])
        if not m:
            continue
        yield c[1], c[2], c[3], int(m.group(1)), int(m.group(2))


def main(reservoir, sortie, n=30):
    if os.path.exists(sortie) and os.listdir(sortie):
        raise SystemExit("le dossier de sortie doit être neuf")
    os.makedirs(sortie, exist_ok=True)
    recs = [json.loads(l) for l in open(reservoir, encoding="utf-8")]
    textes, occs, mots = [], [], set()
    for langue in ("fr", "en"):
        rl = sorted((r for r in recs if r["langue"] == langue), key=lambda r: rang_graine(r["id"], sel="pilote"))[:n]
        for r in rl:
            t = r["texte"]
            textes.append({"id": r["id"], "langue": langue, "source": r["source"], "genre": r["genre"], "categorie": r["categorie"], "texte": t,
                           "sha256_texte": r["sha256_texte"]})
            for forme, lemme, upos, d, f in etiqueter(langue, t):
                if upos not in CAT or not LEMME_OK.match(lemme) or len(lemme) < 3:
                    continue
                if t[d:f] != forme:
                    continue  # décalage de positions : jamais corrigé en silence
                occs.append((r["id"] + "#%d-%d" % (d, f), r["id"], langue, CAT[upos], lemme.casefold(), forme, d, f, upos))
                mots.add((langue, CAT[upos], lemme.casefold()))
    with open(os.path.join(sortie, "textes_pilote.jsonl"), "w", encoding="utf-8") as fo:
        for t in textes:
            fo.write(json.dumps(t, ensure_ascii=False, sort_keys=True) + "\n")
    with open(os.path.join(sortie, "pilote_textes_ids.tsv"), "w", encoding="utf-8") as fo:
        fo.write("id\tlangue\tsha256_texte\n")
        for t in textes:
            fo.write("%s\t%s\t%s\n" % (t["id"], t["langue"], t["sha256_texte"]))
    with open(os.path.join(sortie, "occurrences_candidates.tsv"), "w", encoding="utf-8") as fo:
        fo.write("occurrence\ttexte\tlangue\tcat\tlemme\tforme\tdebut\tfin\tupos\n")
        for o in occs:
            fo.write("\t".join(str(x) for x in o) + "\n")
    with open(os.path.join(sortie, "mots_a_interroger.tsv"), "w", encoding="utf-8") as fo:
        fo.write("langue\tcat\tlemme\n")
        for m in sorted(mots):
            fo.write("\t".join(m) + "\n")
    man = {"graine": GRAINE, "n_textes_par_langue": n, "textes": len(textes), "occurrences": len(occs), "mots_distincts": len(mots),
           "reservoir_sha256": sha(reservoir),
           "udpipe": {"binaire_sha256": sha(UDPIPE), "modeles_sha256": {k: sha(v) for k, v in MODELES.items()}, "version": "UDPipe 1.4.0 (sortie de --version)"},
           "par_langue_et_cat": {}}
    for o in occs:
        k = "%s|%s" % (o[2], o[3])
        man["par_langue_et_cat"][k] = man["par_langue_et_cat"].get(k, 0) + 1
    with open(os.path.join(sortie, "MANIFESTE.json"), "w", encoding="utf-8") as fo:
        json.dump(man, fo, ensure_ascii=False, indent=1)
    print(json.dumps(man, ensure_ascii=False))


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2], int(sys.argv[3]) if len(sys.argv) > 3 else 30)
