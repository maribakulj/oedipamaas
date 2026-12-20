"""Collecte les chaînes de texte des données de développement accessibles et en tire des empreintes (liste d'exclusion).

    python3 -I collecter_bancs.py SORTIE_DOSSIER_NEUF RACINE:ETIQUETTE [RACINE:ETIQUETTE ...]

Une RACINE est un dossier (extraction de la branche origin/donnees/banc-graphes faite par `git archive`, ou dossier local de campagne).
Pour chaque fichier .json, .jsonl, .json.gz, .tar.xz (membres lus en mémoire, jamais extraits), .tsv, .txt, .md, .log, .out :
  - toutes les chaînes de caractères (JSON : toutes les feuilles) d'au moins MIN_JETONS jetons normalisés sont retenues ;
  - le niveau est T1 si le chemin relatif contient bancs_phase1, banc_graphes, banc_compilation, mesure_ressources_lexicales, entrees,
    textes ou joconde ; T2 sinon (balayage large, conservateur : il exclut davantage, jamais moins).
Sorties (SORTIE) :
  empreintes_bancs.tsv   : sha256 du texte normalisé, nombre de jetons, niveau, étiquette de racine, premier fichier, nombre d'occurrences
  chaines_normalisees.tsv: sha256 <TAB> texte normalisé (pour le calcul du recouvrement ; contient des textes de développement : hors branche)
  identifiants_notices.tsv: identifiants de notices externes cités dans les données (motifs joconde:REF, aic:ID, cma:ID)
  rapport_collecte.json  : comptes par racine, niveau et type de fichier
Ne s'exécute pas sur des données : elles sont lues comme des chaînes (json.loads, tarfile sans extraction). Dossiers exclus : `verbnet`
(ressource, non un texte de banc) et, dans la racine étiquetée cah_p1_c5, `cle` (clés de contre-annotation : non ouvertes).
Justification du langage : outil de contrôle externe (analyse de données), hors moteur (docs/ARCHITECTURE_LANGAGES.md, § 5).
"""
import gzip
import io
import json
import os
import re
import sys
import tarfile
import collections

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun_texte import jetons  # noqa: E402

MIN_JETONS = 8
T1_MOTIFS = ("bancs_phase1", "banc_graphes", "banc_compilation", "mesure_ressources_lexicales", "entrees", "textes", "joconde")
EXCLUS_DOSSIERS = {"verbnet", ".git"}
EXCLUS_PAR_RACINE = {"cah_p1_c5": {"cle"}}
EXT_TEXTE = (".tsv", ".txt", ".md", ".log", ".out")
ID_RE = re.compile(r"\b(joconde|aic|cma):([A-Za-z0-9_.\-]+)")
MAX_OCTETS = 400 * 1024 * 1024


def feuilles(x):
    if isinstance(x, str):
        yield x
    elif isinstance(x, dict):
        for v in x.values():
            yield from feuilles(v)
    elif isinstance(x, (list, tuple)):
        for v in x:
            yield from feuilles(v)


def chaines_de_json_texte(txt):
    """Un document JSON entier, sinon un JSON par ligne."""
    try:
        yield from feuilles(json.loads(txt))
        return
    except ValueError:
        pass
    for ligne in txt.splitlines():
        ligne = ligne.strip()
        if not ligne:
            continue
        try:
            yield from feuilles(json.loads(ligne))
        except ValueError:
            yield ligne


def chaines_du_fichier(nom, octets):
    n = nom.lower()
    if n.endswith(".json.gz"):
        octets = gzip.decompress(octets)
        n = n[:-3]
    if n.endswith(".json") or n.endswith(".jsonl"):
        yield from chaines_de_json_texte(octets.decode("utf-8", errors="replace"))
    elif n.endswith(EXT_TEXTE):
        for ligne in octets.decode("utf-8", errors="replace").splitlines():
            for champ in ligne.split("\t"):
                yield champ


def fichiers(racine, etiquette):
    exclus = EXCLUS_DOSSIERS | EXCLUS_PAR_RACINE.get(etiquette, set())
    for d, sous, fs in os.walk(racine):
        sous[:] = sorted(x for x in sous if x not in exclus)
        for f in sorted(fs):
            yield os.path.join(d, f)


def main(sortie, racines):
    if os.path.exists(sortie) and os.listdir(sortie):
        raise SystemExit("le dossier de sortie doit être neuf")
    os.makedirs(sortie, exist_ok=True)
    vus = {}  # hash -> [ntok, niveau, etiquette, fichier, occurrences]
    textes = {}
    ids = collections.Counter()
    cpt = collections.Counter()
    from commun_texte import sha256_texte
    for spec in racines:
        racine, etiquette = spec.rsplit(":", 1)
        for chemin in fichiers(racine, etiquette):
            rel = os.path.relpath(chemin, racine)
            niveau = "T1" if any(m in rel for m in T1_MOTIFS) else "T2"
            if os.path.getsize(chemin) > MAX_OCTETS:
                cpt["fichier_trop_gros:" + etiquette] += 1
                continue
            sources = []
            if chemin.endswith(".tar.xz"):
                try:
                    with tarfile.open(chemin, "r:xz") as t:
                        for m in t.getmembers():
                            if m.isfile() and m.size < MAX_OCTETS:
                                sources.append((rel + "!" + m.name, t.extractfile(m).read()))
                except Exception as e:  # noqa: BLE001
                    cpt["tar_illisible:" + etiquette] += 1
                    continue
            elif chemin.lower().endswith((".json", ".jsonl", ".json.gz") + EXT_TEXTE):
                with open(chemin, "rb") as f:
                    sources.append((rel, f.read()))
            else:
                continue
            for nom, octets in sources:
                cpt["fichiers:%s:%s" % (etiquette, niveau)] += 1
                try:
                    for s in chaines_du_fichier(nom, octets):
                        for m in ID_RE.finditer(s):
                            ids[(m.group(1), m.group(2))] += 1
                        t = jetons(s)
                        if len(t) < MIN_JETONS:
                            continue
                        norm = " ".join(t)
                        h = sha256_texte(norm)
                        if h in vus:
                            vus[h][4] += 1
                            if niveau == "T1" and vus[h][1] == "T2":
                                vus[h][1] = "T1"
                        else:
                            vus[h] = [len(t), niveau, etiquette, nom, 1]
                            textes[h] = norm
                except Exception as e:  # noqa: BLE001
                    cpt["lecture_en_echec:" + etiquette] += 1
    with open(os.path.join(sortie, "empreintes_bancs.tsv"), "w", encoding="utf-8") as f:
        f.write("sha256_normalise\tjetons\tniveau\tracine\tpremier_fichier\toccurrences\n")
        for h in sorted(vus):
            v = vus[h]
            f.write("%s\t%d\t%s\t%s\t%s\t%d\n" % (h, v[0], v[1], v[2], v[3], v[4]))
    with open(os.path.join(sortie, "chaines_normalisees.tsv"), "w", encoding="utf-8") as f:
        for h in sorted(textes):
            f.write("%s\t%s\n" % (h, textes[h]))
    with open(os.path.join(sortie, "identifiants_notices.tsv"), "w", encoding="utf-8") as f:
        f.write("prefixe\tidentifiant\toccurrences\n")
        for (p, i), n in sorted(ids.items()):
            f.write("%s\t%s\t%d\n" % (p, i, n))
    rap = {"min_jetons": MIN_JETONS, "chaines_distinctes": len(vus),
           "par_niveau": dict(collections.Counter(v[1] for v in vus.values())),
           "par_racine": dict(collections.Counter(v[2] for v in vus.values())),
           "identifiants_notices": len(ids), "compteurs": dict(cpt)}
    with open(os.path.join(sortie, "rapport_collecte.json"), "w", encoding="utf-8") as f:
        json.dump(rap, f, ensure_ascii=False, indent=1)
    print(json.dumps(rap, ensure_ascii=False))


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2:])
