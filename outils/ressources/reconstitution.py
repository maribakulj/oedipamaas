"""Reconstitution locale des jugements d'agent dont la clé vient de ressources tierces.

Contexte (audit des licences du 29/11/2026, PR #22) : le dépôt ne redistribue
pas les couples (lemme, synset) proposés par WOLF, WoNeF, DBnary et l'AAT, ni les
libellés des listes d'autorités Joconde. Il ne porte que :
  - jugements/alignements_cotes.tsv : les cotes O / ~ / X de l'agent, indexées
    par le rang de la fiche que produit `echantillon.py tirer` (graine 20261128)
    et par l'empreinte SHA-256 de « lemme|catégorie|synset » (détection de dérive) ;
  - jugements/contexte.tsv : les jugements en contexte, où les 8 libellés de
    listes Joconde cités en commentaire sont remplacés par un identifiant
    {{thNNN:concept}} (liste Opentheso et concept) ;
  - jugements/empreintes_ressources.json : SHA-256 des ressources sources, des
    fichiers intermédiaires et des deux tableaux complets.
Ce module relit ces fichiers (echantillon.py et contexte.py l'utilisent pour
donner exactement les résultats d'avant le remplacement) et reconstitue en local
les tableaux complets, qu'il vérifie contre les empreintes enregistrées.

Usage (python3 -I outils/ressources/reconstitution.py ...) :
  sources                         vérifie les ressources locales contre les empreintes
  alignements [--travail D] [--fiche F]
                                  regénère lexiques, types et fiche à partir de
                                  /home/user/donnees/ressources/ (ou prend la fiche F,
                                  dont l'empreinte est vérifiée), recompose le tableau
                                  complet des 629 jugements et vérifie son empreinte
  contexte [--travail D]          recompose le tableau complet des 30 jugements en contexte
  tout [--travail D]              sources, alignements, contexte
  enregistrer                     (re)calcule empreintes_ressources.json à partir des
                                  ressources locales et des sorties actuelles : à ne lancer
                                  que pour documenter un changement voulu des sources
Sorties : <travail>/ (par défaut /home/user/donnees/reconstitution_jugements/) ;
jamais dans le dépôt, jamais dans les sorties de la mesure. Code de sortie 1 si
une empreinte diffère : aucun repli silencieux.
"""
import hashlib
import json
import os
import re
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun import DONNEES, RESSOURCES, SORTIE, WN_DICT  # noqa: E402

ICI = os.path.dirname(os.path.abspath(__file__))
DOSSIER = os.path.join(ICI, "jugements")
COTES = os.path.join(DOSSIER, "alignements_cotes.tsv")
CONTEXTE = os.path.join(DOSSIER, "contexte.tsv")
EMPREINTES = os.path.join(DOSSIER, "empreintes_ressources.json")
TRAVAIL = os.path.join(DONNEES, "reconstitution_jugements")
GRAINE = 20261128

# Tableau complet des alignements : les deux lignes de commentaire de l'annotateur
# (28/11/2026), puis lemme, catégorie, synset, cote.
ENTETE_ALIGNEMENTS = (
    "# Jugement d'agent (un seul annotateur, 28/11/2026), pas une validation. "
    "O correct ; ~ douteux ou marginal ; X parasite.\n"
    "# Critère : le mot français peut-il exprimer ce concept (glose WordNet 3.0), hors de tout contexte ?\n"
)
RE_MARQUE = re.compile(r"\{\{(th\d+):([A-Za-z0-9\-]+)\}\}")
ARK = "http://data.culture.fr/thesaurus/resource/ark:/67717/"


# ------------------------------------------------------------------ empreintes
def sha_fichier(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            h.update(b)
    return h.hexdigest()


def sha_octets(b):
    return hashlib.sha256(b).hexdigest()


def sha_lignes(p):
    """SHA-256 des lignes triées : indépendant de l'ordre d'écriture des lignes.

    Nécessaire pour les lexiques : lexiques.py écrit aat_pivot.tsv dans l'ordre
    d'itération d'un ensemble (ordre qui varie d'une exécution à l'autre), le
    contenu étant le même."""
    with open(p, "rb") as f:
        return hashlib.sha256(b"\n".join(sorted(f.read().split(b"\n")))).hexdigest()


def cle(lemme, upos, synset):
    """Empreinte d'un couple jugé : SHA-256 de « lemme|catégorie|synset » (UTF-8)."""
    return hashlib.sha256(("%s|%s|%s" % (lemme, upos, synset)).encode("utf-8")).hexdigest()


def charger_empreintes():
    with open(EMPREINTES, encoding="utf-8") as f:
        return json.load(f)


# ----------------------------------------------------- lecture des jugements
def lire_cotes(chemin=COTES):
    """alignements_cotes.tsv -> liste ordonnée de (rang, empreinte, cote)."""
    out = []
    with open(chemin, encoding="utf-8") as f:
        for l in f:
            if l.startswith("#") or not l.strip() or l.startswith("rang\t"):
                continue
            rang, empreinte, cote = l.rstrip("\n").split("\t")
            out.append((int(rang), empreinte, cote))
    for i, (rang, _, _) in enumerate(out, 1):
        if rang != i:
            raise ValueError("alignements_cotes.tsv : rang %d attendu, %d trouvé" % (i, rang))
    return out


def jugements_alignements(fiche):
    """Cotes de l'agent -> {(lemme, catégorie, synset): cote}.

    `fiche` : chemin de la fiche que produit `echantillon.py tirer` (ligne d'en-tête,
    puis lemme, upos, synset, ...). La ligne de rang r de la fiche reçoit la cote de
    rang r, après vérification de l'empreinte de sa clé : une fiche autre que celle
    qui a été jugée (ressources différentes, tirage différent) est refusée."""
    cotes = lire_cotes()
    with open(fiche, encoding="utf-8") as f:
        lignes = f.read().splitlines()[1:]
    if len(lignes) != len(cotes):
        raise ValueError("la fiche %s compte %d couples, les cotes en jugent %d : fiche différente de celle qui a été jugée"
                         % (fiche, len(lignes), len(cotes)))
    jug = {}
    for (rang, empreinte, cote), l in zip(cotes, lignes):
        c = l.split("\t")
        k = (c[0], c[1], c[2])
        if cle(*k) != empreinte:
            raise ValueError("fiche %s, rang %d : l'empreinte de la clé ne correspond pas à la cote enregistrée "
                             "(la fiche ne vient pas des mêmes ressources ou du même tirage)" % (fiche, rang))
        jug[k] = cote
    return jug


def libelle_concept(liste, concept, ressources=RESSOURCES):
    """prefLabel@fr d'un concept d'une liste d'autorités Joconde (export Opentheso local)."""
    p = os.path.join(ressources, "joconde_vocabulaires", liste + ".ttl")
    debut = "<" + ARK + concept + "> a skos:Concept"
    with open(p, encoding="utf-8", errors="replace") as f:
        texte = f.read()
    for b in texte.split("\n\n"):
        if b.startswith(debut):
            m = re.search(r'skos:prefLabel "([^"]*)"@fr', b)
            if m:
                return m.group(1)
    raise ValueError("concept %s introuvable dans %s" % (concept, p))


def developper(texte, ressources=RESSOURCES):
    """Remplace chaque {{thNNN:concept}} par le libellé du concept dans la liste locale."""
    return RE_MARQUE.sub(lambda m: libelle_concept(m.group(1), m.group(2), ressources), texte)


def lire_contexte(chemin=CONTEXTE):
    """contexte.tsv -> {n: colonnes} avec les identifiants de listes remplacés par les libellés."""
    jug = {}
    for l in open(chemin, encoding="utf-8"):
        if l.startswith("#") or not l.strip():
            continue
        c = developper(l.rstrip("\n")).split("\t")
        jug[int(c[0])] = c
    return jug


# ------------------------------------------------------------ ressources
def lister_sources():
    """Chemins (relatifs, séparés par « / ») des ressources lues, par racine."""
    out = {"ressources": [], "wordnet": [], "corpus": ["corpus/joconde_stanza.jsonl"]}
    fra = os.path.join("omw", "omw-1.4", "fra")
    out["ressources"] += [fra + "/wn-data-fra.tab", fra + "/LICENSE", "aat/explicit.zip"]
    for sd, motif in [("wonef", r"wonef-.*\.xml\.bz2$"), ("dbnary", r".*\.ttl\.bz2$"),
                      ("joconde_vocabulaires", r"th\d+\.ttl$")]:
        d = os.path.join(RESSOURCES, sd)
        out["ressources"] += [sd + "/" + f for f in sorted(os.listdir(d)) if re.match(motif, f)]
    base = os.path.join(RESSOURCES, "iconclass")
    for racine, _, fs in os.walk(base):
        for f in fs:
            if f != "MANIFESTE.json":
                out["ressources"].append(os.path.relpath(os.path.join(racine, f), RESSOURCES).replace(os.sep, "/"))
    out["ressources"].sort()
    out["wordnet"] = sorted(f for f in os.listdir(WN_DICT)
                            if re.match(r"(data|index)\.|.*\.exc$|lexnames$", f))
    return out


def racine(nom):
    return {"ressources": RESSOURCES, "wordnet": WN_DICT, "corpus": SORTIE}[nom]


def verifier_sources(sous_ensemble=None):
    """Compare les SHA-256 des ressources locales à ceux de empreintes_ressources.json."""
    emp = charger_empreintes()["sources"]
    ecarts = []
    for nom, fichiers in emp.items():
        if sous_ensemble and nom not in sous_ensemble:
            continue
        for rel, attendu in fichiers.items():
            p = os.path.join(racine(nom), *rel.split("/"))
            if not os.path.exists(p):
                ecarts.append("%s/%s : absent" % (nom, rel))
            elif sha_fichier(p) != attendu:
                ecarts.append("%s/%s : empreinte différente" % (nom, rel))
    return ecarts


def verifier(libelle, octets, attendu):
    ok = sha_octets(octets) == attendu["sha256"] and octets.count(b"\n") == attendu["lignes"]
    print("%-30s %s (sha256 %s)" % (libelle, "identique" if ok else "DIFFÉRENT", sha_octets(octets)[:16]), file=sys.stderr)
    return ok


# --------------------------------------------------------- reconstitution
def lancer(script, args, travail):
    env = dict(os.environ, MESURE_SORTIE=travail)
    r = subprocess.run([sys.executable, "-I", os.path.join(ICI, script)] + args, env=env)
    if r.returncode:
        raise RuntimeError("%s %s a échoué (code %d)" % (script, " ".join(args), r.returncode))


def regenerer(travail):
    """ressources -> lexiques -> types du corpus Joconde -> fiche des alignements, dans `travail`."""
    os.makedirs(travail, exist_ok=True)
    lien = os.path.join(travail, "corpus")
    if not os.path.lexists(lien):
        os.symlink(os.path.join(SORTIE, "corpus"), lien)
    lancer("lexiques.py", [], travail)
    lancer("mesurer.py", [], travail)
    lancer("echantillon.py", ["tirer"], travail)
    emp = charger_empreintes()
    ecarts = []
    for rel, attendu in emp["intermediaires"].items():
        if sha_fichier(os.path.join(travail, *rel.split("/"))) != attendu:
            ecarts.append(rel)
    for rel, attendu in emp["intermediaires_ordre_libre"].items():
        if sha_lignes(os.path.join(travail, *rel.split("/"))) != attendu:
            ecarts.append(rel + " (lignes triées)")
    return os.path.join(travail, "fiche_alignements.tsv"), ecarts


def tableau_alignements(fiche):
    jug = jugements_alignements(fiche)
    out = [ENTETE_ALIGNEMENTS]
    for k, cote in jug.items():
        out.append("\t".join(k) + "\t" + cote + "\n")
    return "".join(out).encode("utf-8")


def tableau_contexte():
    out = []
    for l in open(CONTEXTE, encoding="utf-8"):
        out.append(l if l.startswith("#") else developper(l))
    return "".join(out).encode("utf-8")


def cmd_alignements(travail, fiche=None):
    emp = charger_empreintes()
    if fiche:
        if sha_fichier(fiche) != emp["intermediaires"]["fiche_alignements.tsv"]:
            print("la fiche %s n'a pas l'empreinte enregistrée" % fiche, file=sys.stderr)
            return False
    else:
        fiche, ecarts = regenerer(travail)
        if ecarts:
            print("fichiers intermédiaires d'empreinte différente :", ", ".join(ecarts), file=sys.stderr)
            return False
    octets = tableau_alignements(fiche)
    os.makedirs(travail, exist_ok=True)
    with open(os.path.join(travail, "alignements.tsv"), "wb") as f:
        f.write(octets)
    return verifier("alignements.tsv complet", octets, emp["tableaux_complets"]["alignements.tsv"])


def cmd_contexte(travail):
    emp = charger_empreintes()
    octets = tableau_contexte()
    os.makedirs(travail, exist_ok=True)
    with open(os.path.join(travail, "contexte.tsv"), "wb") as f:
        f.write(octets)
    return verifier("contexte.tsv complet", octets, emp["tableaux_complets"]["contexte.tsv"])


def cmd_sources(sous_ensemble=None):
    ecarts = verifier_sources(sous_ensemble)
    for e in ecarts:
        print("ressource :", e, file=sys.stderr)
    print("ressources sources : %s" % ("identiques aux empreintes" if not ecarts else "%d écart(s)" % len(ecarts)), file=sys.stderr)
    return not ecarts


def cmd_enregistrer():
    """Calcule empreintes_ressources.json : sources, intermédiaires de la mesure du 28/11 et tableaux complets."""
    src = lister_sources()
    emp = {"graine": GRAINE,
           "note": "SHA-256 des ressources lues, des fichiers intermédiaires de la mesure du 28/11/2026 et des deux "
                   "tableaux complets que reconstitution.py recompose. Aucun contenu de ressource n'est enregistré.",
           "sources": {nom: {rel: sha_fichier(os.path.join(racine(nom), *rel.split("/"))) for rel in rels}
                       for nom, rels in src.items()}}
    libre = {}
    for f in sorted(os.listdir(os.path.join(SORTIE, "lexiques"))):
        if f.endswith(".tsv"):
            libre["lexiques/" + f] = sha_lignes(os.path.join(SORTIE, "lexiques", f))
    emp["intermediaires"] = {f: sha_fichier(os.path.join(SORTIE, f)) for f in ("joconde_types.tsv", "fiche_alignements.tsv")}
    emp["intermediaires_ordre_libre"] = libre
    # les empreintes des tableaux complets sont celles des fichiers committés avant le
    # remplacement (git show 1fcede5:outils/ressources/jugements/...) : conservées telles quelles
    emp["tableaux_complets"] = (charger_empreintes().get("tableaux_complets", {}) if os.path.exists(EMPREINTES) else {})
    json.dump(emp, open(EMPREINTES, "w", encoding="utf-8"), indent=1, ensure_ascii=False)
    print("enregistré :", EMPREINTES, file=sys.stderr)
    return True


def main(argv):
    if not argv or argv[0] not in ("sources", "alignements", "contexte", "tout", "enregistrer"):
        print(__doc__, file=sys.stderr)
        return 2
    cmd, args = argv[0], argv[1:]
    travail, fiche = TRAVAIL, None
    while args:
        if args[0] == "--travail":
            travail = args[1]
        elif args[0] == "--fiche":
            fiche = args[1]
        else:
            print("option inconnue :", args[0], file=sys.stderr)
            return 2
        args = args[2:]
    if cmd == "enregistrer":
        return 0 if cmd_enregistrer() else 1
    ok = True
    if cmd in ("sources", "tout"):
        ok = cmd_sources() and ok
    if cmd in ("alignements", "tout"):
        ok = cmd_alignements(travail, fiche) and ok
    if cmd in ("contexte", "tout"):
        ok = cmd_contexte(travail) and ok
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
