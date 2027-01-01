#!/usr/bin/env python3
"""Extrait de petits jeux de ressources REDISTRIBUABLES, pour tester la chaîne complète dans la CI (tests/donnees_ci/).

    python3 outils/ci/extraire_donnees_ci.py [--donnees /home/user/donnees] [--sortie tests/donnees_ci] [--verifier]

Les ressources intégrales sont lues sous --donnees (hors du dépôt, jamais modifiées) ; le script écrit sous --sortie :
  iconclass/   un sous-arbre d'Iconclass (CC0), au format du dépôt iconclass/data
  wordnet/     les synsets de WordNet 3.0 atteignables depuis les mots des textes (hyperonymes compris) : dict/ et prolog/ ;
               et, pour tout autre synset que garde l'extrait de WOLF, sa chaîne d'hyperonymes (wn_hyp.pl seul) jusqu'aux
               racines, avec le seul mot 1 de chaque synset de la chaîne dans prolog/wn_s.pl (extrait CLOS,
               docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 12.1)
  wolf/        les lignes de WOLF (CeCILL-C) des mêmes synsets
  dbnary/      les blocs DBnary français (CC BY-SA 4.0) des lemmes que lit K, en Turtle compressé (bz2)
  aat/         les concepts de l'AAT (ODC-By 1.0) du sous-arbre que lit K, en archive zip sans compression
  MANIFESTE.json   les empreintes SHA-256 des sources lues et de chaque extrait, les versions, les paramètres
Relancé sur les mêmes sources et les mêmes entrées, il redonne les mêmes octets (aucune date, aucun hasard, ordre des
lignes de la source, zip non compressé, bz2 niveau 9). Avec --verifier, il écrit dans un dossier temporaire et compare
octet par octet à --sortie (code 1 en cas de différence) ; il ne modifie alors rien.

Ce que le script ne prend JAMAIS (docs/INVENTAIRE licences du 29/11, § 3) : WoNeF (licence en litige), les listes
d'autorités de Joconde (licence en litige), le fichier morphosémantique de Princeton (licence non vérifiée), les modèles
d'UDPipe (CC BY-NC-SA 4.0). Il ne lit aucun banc, aucune référence, aucun texte de la qualification.

Entrées propres du script (dans le dépôt) :
  tests/donnees_ci/textes/descriptions.jsonl    les dix descriptions (écrites pour ce jeu, CC0)
  outils/ci/entrees/notations_cibles.txt        les notations Iconclass que le moteur a rendues sur ces dix textes, sur la
                                                base intégrale (mesure faite une fois ; la liste est une ENTRÉE, pas une sortie)
  oedipamaas/k/configs/ci.pl                    graines de WordNet, racines et profondeur de l'AAT : ce que K lit

Langage : Python, par la consigne de la tâche (outil de développement hors du moteur : aucun module du moteur ne
l'importe ; il lit des archives de plusieurs Go (zip, bz2) et écrit un manifeste). Prolog couvrirait l'essentiel (les
importeurs de K lisent déjà ces flux) : si la propriétaire veut ce script en Prolog, c'est à décider, voir
docs/ARCHITECTURE_LANGAGES.md, § 5, règle 3."""
import argparse
import bz2
import hashlib
import io
import json
import re
import shutil
import sys
import tempfile
import unicodedata
import zipfile
from collections import defaultdict, deque
from pathlib import Path

RACINE = Path(__file__).resolve().parents[2]
VERSION_SCRIPT = "extraire_donnees_ci 3"

# --- ce qui est lu sous --donnees (chemins relatifs, comme dans oedipamaas/k/configs/verticale.pl) ---------------------
ICONCLASS = "iconclass-data"
WN_DICT = "WordNet-3.0/dict"
WN_LICENCE = "WordNet-3.0/LICENSE"
WN_PROLOG = "prolog"
WOLF_DOSSIER = "ressources/omw/omw-1.4/fra"
DBNARY_DOSSIER = "ressources/dbnary"
DBNARY_FICHIERS = ("fr_dbnary_ontolex.ttl.bz2", "fr_dbnary_enhancement.ttl.bz2", "fr_dbnary_lime.ttl.bz2")
AAT_ZIP = "ressources/aat/explicit.zip"
RELATIONS_WN = ("s", "hyp", "ins", "der", "per", "mm", "ms", "mp", "sim")
LANGUES = ("en", "fr")
PREFIXE_POS = {"n": 1, "v": 2, "a": 3, "s": 3, "r": 4}


# --- outils ------------------------------------------------------------------------------------------------------------
def sha256_fichier(chemin):
    h = hashlib.sha256()
    with open(chemin, "rb") as f:
        for bloc in iter(lambda: f.read(1 << 20), b""):
            h.update(bloc)
    return h.hexdigest()


def sha256_octets(octets):
    return hashlib.sha256(octets).hexdigest()


def lignes_utf8(chemin, encodage="utf-8"):
    with open(chemin, encoding=encodage, newline="") as f:
        for ligne in f:
            yield ligne.rstrip("\n")


def cle(mot):
    """cle_recherche de K (oedipamaas/k/cles.pl) : NFC, pliage de casse complet, NFC, blancs réduits ; sans retrait de diacritique."""
    return " ".join(unicodedata.normalize("NFC", unicodedata.normalize("NFC", mot).casefold()).split())


class Sortie:
    """Les fichiers écrits, avec leur empreinte, en octets déterministes."""

    def __init__(self, dossier):
        self.dossier = Path(dossier)
        self.fichiers = {}

    def ecrire(self, rel, octets):
        chemin = self.dossier / rel
        chemin.parent.mkdir(parents=True, exist_ok=True)
        chemin.write_bytes(octets)
        self.fichiers[rel] = octets
        return chemin

    def texte(self, rel, lignes, encodage="utf-8"):
        """Des lignes LF. Les fichiers de WordNet se lisent en latin-1 (compiler_wordnet.py) : on les réécrit en latin-1, octet pour octet."""
        lignes = list(lignes)
        return self.ecrire(rel, ("\n".join(lignes) + ("\n" if lignes else "")).encode(encodage))


# --- les entrées du script ---------------------------------------------------------------------------------------------
def lire_textes(chemin):
    docs = [json.loads(l) for l in Path(chemin).read_text(encoding="utf-8").splitlines() if l.strip()]
    return docs


def lire_notations_cibles(chemin):
    return [l.strip() for l in Path(chemin).read_text(encoding="utf-8").splitlines() if l.strip() and not l.startswith("#")]


def config_ci(chemin):
    """Ce que K lit : les graines de WordNet, les racines et la profondeur de l'AAT, les membres de l'archive (ci.pl)."""
    t = Path(chemin).read_text(encoding="utf-8")
    graines = re.search(r"config\(wordnet_graines,\s*\[(.*?)\]\)\.", t, re.S).group(1)
    graines = [g.strip().strip("'") for g in graines.split(",") if g.strip()]
    racines = re.findall(r"'(\d+)'", re.search(r"config\(aat_racines,\s*\[(.*?)\]\)\.", t, re.S).group(1))
    prof = int(re.search(r"config\(aat_profondeur,\s*(\d+)\)\.", t).group(1))
    membres = {k: re.search(rf"config\(aat_membre_{k},\s*'([^']+)'\)\.", t).group(1) for k in ("hierarchie", "sujets", "termes")}
    return {"graines": graines, "racines": racines, "profondeur": prof, "membres": membres}


MOTS = re.compile(r"[^\W\d_]+", re.UNICODE)
# les mots-outils ne sont pas cherchés (ils n'ont pas de sens iconographique et multiplieraient les synsets retenus)
MOTS_VIDES = set("""a an the of in on at to by for from with and or while among beside beneath under over into onto as his her its their
    he she it they this that these those is are was were be been being has have had
    le la les un une des du de d l au aux à dans sur sous avec son sa ses et ou par pour qui que qu en y il elle ils elles
    ce cet cette ces leur leurs nos notre votre vos mon ma mes ton ta tes ne pas se s c j m n t""".split())


def mots_et_bigrammes(texte):
    ms = [m.casefold() for m in MOTS.findall(texte)]
    uni = {m for m in ms if m not in MOTS_VIDES}
    return uni | {a + " " + b for a, b in zip(ms, ms[1:]) if a not in MOTS_VIDES and b not in MOTS_VIDES}


def candidats_en(m):
    """Les lemmes possibles d'une forme anglaise (sur-approximation ; seuls ceux qui existent dans WordNet sont gardés)."""
    c = {m}
    for suf, rep in (("ies", "y"), ("ves", "f"), ("ves", "fe"), ("es", ""), ("s", ""), ("ing", ""), ("ing", "e"), ("ed", ""),
                     ("ed", "e"), ("er", ""), ("er", "e"), ("est", ""), ("est", "e")):
        if m.endswith(suf) and len(m) > len(suf) + 1:
            base = m[: -len(suf)] + rep
            c.add(base)
            if len(base) > 2 and base[-1] == base[-2] and suf in ("ing", "ed", "er", "est"):
                c.add(base[:-1])
    return c


def candidats_fr(m):
    """Les lemmes possibles d'une forme française (sur-approximation)."""
    c = {m}
    for suf, rep in (("s", ""), ("x", ""), ("es", ""), ("e", ""), ("ée", "er"), ("ées", "er"), ("é", "er"), ("és", "er"),
                     ("ant", "er"), ("ent", "er"), ("e", "er"), ("es", "er"), ("ons", "er"), ("aux", "al"), ("euse", "eur"),
                     ("ne", ""), ("ère", "er"), ("ite", "it"), ("ée", "é")):
        if m.endswith(suf) and len(m) > len(suf) + 1:
            c.add(m[: -len(suf)] + rep)
    return c


# --- WordNet -----------------------------------------------------------------------------------------------------------
class WordNet:
    def __init__(self, donnees):
        p = Path(donnees) / WN_PROLOG
        self.lignes = {r: [] for r in RELATIONS_WN}
        self.sources = {}
        for r in RELATIONS_WN:
            f = p / f"wn_{r}.pl"
            self.sources[f"{WN_PROLOG}/wn_{r}.pl"] = f
            self.lignes[r] = [l for l in lignes_utf8(f, "latin-1") if l.startswith(r + "(")]
        self.mots = defaultdict(set)         # forme pliée -> synsets
        self.de_synset = defaultdict(set)    # synset -> formes pliées
        for l in self.lignes["s"]:
            m = re.fullmatch(r"s\((\d+),\d+,'((?:[^']|'')*)',[nvasr],\d+,\d+\)\.", l)
            if not m:
                continue                      # une ligne mal formée de l'édition, écartée par compiler_wordnet.py aussi
            sid, mot = int(m.group(1)), m.group(2).replace("''", "'")
            self.mots[cle(mot)].add(sid)
            self.de_synset[sid].add(cle(mot))
        self.parents = defaultdict(set)         # hyp et ins (la fermeture des synsets retenus)
        self.hyperonymes = defaultdict(set)     # hyp seul (la chaîne du § 12.1 : les instances n'y montent pas)
        for r in ("hyp", "ins"):
            for l in self.lignes[r]:
                a, b = map(int, re.findall(r"\d+", l))
                self.parents[a].add(b)
                if r == "hyp":
                    self.hyperonymes[a].add(b)

    def synsets_de(self, formes):
        out = set()
        for f in formes:
            out |= self.mots.get(f, set())
        return out

    def cloture(self, amorces, liens=None):
        liens = self.parents if liens is None else liens
        vus, file = set(amorces), deque(amorces)
        while file:
            s = file.popleft()
            for p in liens.get(s, ()):
                if p not in vus:
                    vus.add(p)
                    file.append(p)
        return vus

    def lignes_de(self, relation, retenus):
        out = []
        for l in self.lignes[relation]:
            nums = [int(x) for x in re.findall(r"\d+", l)]
            if relation == "s":
                ok = nums[0] in retenus
            elif relation in ("der", "per"):
                ok = nums[0] in retenus and nums[2] in retenus
            else:
                ok = all(n in retenus for n in nums)
            if ok:
                out.append(l)
        return out

    def lignes_s_closes(self, retenus, tetes_seules):
        """wn_s.pl clos (§ 12.1) : toutes les lignes des synsets retenus et, pour les synsets de `tetes_seules`, le seul mot 1
        (leur mot de tête, qui donne le rang du synset) ; l'ordre de la source. Un synset de `tetes_seules` sans mot 1 dans
        WordNet est une erreur de la ressource : le script échoue."""
        out, trouves = [], set()
        for l in self.lignes["s"]:
            sid, w_num = (int(x) for x in re.findall(r"\d+", l)[:2])
            if sid in retenus:
                out.append(l)
            elif sid in tetes_seules and w_num == 1:
                out.append(l)
                trouves.add(sid)
        manquants = sorted(tetes_seules - trouves)
        if manquants:
            raise SystemExit(f"synsets de la clôture de WOLF sans mot de tête dans WordNet ({len(manquants)}) : {manquants[:20]}")
        return out

    def lignes_hyp_closes(self, retenus, ajoutes):
        """wn_hyp.pl clos (§ 12.1) : les lignes internes aux synsets retenus et toutes les lignes d'hyperonymie des synsets de
        `ajoutes` (la chaîne hors des retenus, dont l'hyperonyme est donc dans la chaîne) ; l'ordre de la source."""
        out = []
        for l in self.lignes["hyp"]:
            a, b = (int(x) for x in re.findall(r"\d+", l))
            if (a in retenus and b in retenus) or a in ajoutes:
                out.append(l)
        return out


def data_wordnet(chemin, retenus, prefixe):
    """dict/data.noun ou data.verb : l'en-tête de licence (lignes commençant par une espace), puis les lignes des synsets retenus."""
    en_tete, corps = [], []
    for l in lignes_utf8(chemin, "latin-1"):
        if l.startswith("  "):
            en_tete.append(l)
        elif l[:8].isdigit() and prefixe * 100000000 + int(l[:8]) in retenus:
            corps.append(l)
    return en_tete + corps


def exc_filtre(chemin, vocabulaire):
    out = []
    for l in lignes_utf8(chemin, "latin-1"):
        mots = l.split()
        if mots and (cle(mots[0].replace("_", " ")) in vocabulaire or any(cle(m.replace("_", " ")) in vocabulaire for m in mots[1:])):
            out.append(l)
    return out


# --- Iconclass ---------------------------------------------------------------------------------------------------------
def enregistrements(chemin):
    """Les enregistrements de notations.txt / keys.txt, avec leurs lignes d'origine (même lecture que compiler_iconclass.py)."""
    rec, lignes, champ = {}, [], None
    for l in lignes_utf8(chemin):
        if l == "$":
            if rec:
                yield rec, lignes
            rec, lignes, champ = {}, [], None
            continue
        lignes.append(l)
        if l.startswith("; ") and champ:
            rec[champ].append(l[2:])
        elif len(l) > 2 and l[1] == " " and l[0].isalpha():
            champ = l[0]
            rec.setdefault(champ, []).append(l[2:])
    if rec:
        yield rec, lignes


def extraire_iconclass(donnees, cibles, out, sources):
    depot = Path(donnees) / ICONCLASS
    notations = depot / "notations.txt"
    sources[f"{ICONCLASS}/notations.txt"] = notations
    parent, recs = {}, {}
    for rec, lignes in enregistrements(notations):
        n = rec["N"][0]
        recs[n] = (rec, lignes)
        for e in rec.get("C", []):
            parent.setdefault(e, n)
    retenues = set()
    for c in cibles:
        for x in (c, re.sub(r"\(.*\)$", "(...)", c)):
            while x and x not in retenues and x in recs:
                retenues.add(x)
                x = parent.get(x)
    manquantes = sorted(c for c in cibles if c not in recs)
    if manquantes:
        raise SystemExit(f"notations cibles absentes d'Iconclass : {manquantes}")
    familles = {k for n in retenues for k in recs[n][0].get("K", [])}
    rang = {n: i for i, n in enumerate(recs)}
    corps = []
    for n in sorted(retenues, key=rang.get):
        corps.extend(recs[n][1] + ["$"])
    out.texte("iconclass/notations.txt", corps)
    cles_txt, toutes_familles = [], []
    sources[f"{ICONCLASS}/keys.txt"] = depot / "keys.txt"
    for rec, lignes in enregistrements(depot / "keys.txt"):
        toutes_familles.append(rec["K"][0])
        if rec["K"][0] in familles:
            cles_txt.extend(lignes + ["$"])
    out.texte("iconclass/keys.txt", cles_txt)
    toutes_familles.sort(key=len, reverse=True)

    def famille_de(code):                      # la plus longue famille qui préfixe le code (comme compiler_iconclass.py)
        return next((k for k in toutes_familles if code.startswith(k)), None)
    mots_par_langue = {l: set() for l in LANGUES}
    for dossier, motif in (("txt", "txt_{l}_"), ("kw", "kw_{l}_")):
        for l in LANGUES:
            for f in sorted((depot / dossier / l).glob("*.txt")):
                if f.name.endswith("_shakespeare.txt"):
                    continue
                sources[f"{ICONCLASS}/{dossier}/{l}/{f.name}"] = f
                if f.name.endswith("_refs.txt"):
                    continue
                cles_f = f.name.endswith("_keys.txt")
                gardees = []
                for ligne in lignes_utf8(f):
                    if ligne.startswith("#") or "|" not in ligne:
                        continue
                    code = ligne.split("|", 1)[0].strip()
                    if (cles_f and famille_de(code) in familles) or (not cles_f and code in retenues):
                        gardees.append(ligne)
                        if dossier == "txt" and not cles_f:
                            mots_par_langue[l] |= mots_et_bigrammes(ligne.split("|", 1)[1])
                if gardees:
                    out.texte(f"iconclass/{dossier}/{l}/{f.name}", gardees)
    # les renvois entre mots-clés : ceux dont un mot est un mot-clé gardé
    for l in LANGUES:
        f = depot / "kw" / l / f"kw_{l}_refs.txt"
        sources[f"{ICONCLASS}/kw/{l}/{f.name}"] = f
        mk = set()
        for g in (Path(out.dossier) / "iconclass" / "kw" / l).glob("*.txt"):
            if not g.name.endswith("_refs.txt"):
                mk |= {ligne.split("|", 1)[1] for ligne in lignes_utf8(g) if "|" in ligne}
        refs = []
        for rec, lignes in enregistrements(f):
            if rec.get("KW1", [""])[0] in mk and rec.get("KW2", [""])[0] in mk:
                refs.extend(lignes + ["$"])
        if refs:
            out.texte(f"iconclass/kw/{l}/{f.name}", refs)
    commit = (depot / "COMMIT").read_text().strip() if (depot / "COMMIT").exists() else _git_head(depot)
    out.texte("iconclass/COMMIT", [commit])
    out.ecrire("iconclass/LICENSE", (depot / "LICENSE").read_bytes())
    sources[f"{ICONCLASS}/LICENSE"] = depot / "LICENSE"
    return {"commit": commit, "notations": len(retenues), "cibles": len(cibles), "familles_de_cles": sorted(familles),
            "mots": mots_par_langue}


def _git_head(depot):
    import subprocess
    return subprocess.run(["git", "-C", str(depot), "rev-parse", "HEAD"], capture_output=True, text=True, check=True).stdout.strip()


# --- WOLF --------------------------------------------------------------------------------------------------------------
def lire_wolf(donnees):
    f = Path(donnees) / WOLF_DOSSIER / "wn-data-fra.tab"
    ent, lignes, par_lemme = [], [], defaultdict(set)
    for l in lignes_utf8(f):
        if l.startswith("#"):
            ent.append(l)
            continue
        ch = l.split("\t")
        if len(ch) == 3 and ch[1] == "fra:lemma" and "-" in ch[0]:
            off, pos = ch[0].split("-")
            if pos in PREFIXE_POS:
                sid = PREFIXE_POS[pos] * 100000000 + int(off)
                lignes.append((sid, l, cle(ch[2].strip())))
                par_lemme[cle(ch[2].strip())].add(sid)
    return f, ent, lignes, par_lemme


# --- DBnary ------------------------------------------------------------------------------------------------------------
def blocs_turtle(flux):
    """(en-tête, blocs) : les blocs sont séparés par une ligne vide ; l'en-tête est ce qui précède le premier bloc."""
    en_tete, bloc, premier = [], [], True
    for l in flux:
        l = l.rstrip("\n")
        if l.strip() == "":
            if bloc:
                yield bloc
                bloc = []
            continue
        bloc.append(l)
    if bloc:
        yield bloc


def ouvrir_bz2(chemin):
    return io.TextIOWrapper(bz2.BZ2File(str(chemin), "rb"), encoding="utf-8", newline="\n")


def extraire_dbnary(donnees, cles_cibles, out, sources):
    d = Path(donnees) / DBNARY_DOSSIER
    onto, enh, lime = (d / f for f in DBNARY_FICHIERS)
    for f in (onto, enh, lime):
        sources[f"{DBNARY_DOSSIER}/{f.name}"] = f

    def separer(chemin):
        en_tete, blocs = [], []
        for b in blocs_turtle(ouvrir_bz2(chemin)):
            if b[0].startswith("@prefix"):
                en_tete.extend(b)
            else:
                blocs.append(b)
        return en_tete, blocs

    # fr_dbnary_ontolex : des blocs séparés par une ligne vide ; on garde les entrées lexicales de lemme ciblé, puis les
    # traductions vers l'anglais de ces entrées (un seul passage : le nom d'une traduction, `__tr_eng_N_<entrée>`, sert de
    # préfiltre ; le lien `isTranslationOf` confirme ensuite)
    en_tete, entrees, sujets_entrees = [], [], set()
    blocs_traductions = []
    for b in blocs_turtle(ouvrir_bz2(onto)):
        if b[0].startswith("@prefix"):
            en_tete.extend(b)
            continue
        sujet = b[0].split()[0]
        m_tr = re.match(r"fra:__tr_eng_\d+_(.+)$", sujet)
        if m_tr:
            local = m_tr.group(1).split("__")[0].replace("_", " ")
            if cle(local) not in cles_cibles:
                continue
            t = "\n".join(b)
            if "dbnary:Translation" in t and "lexvo:eng" in t:
                m = re.search(r"dbnary:isTranslationOf\s+(\S+)", t)
                blocs_traductions.append((m.group(1).rstrip(";") if m else None, b))
            continue
        if "ontolex:LexicalEntry" not in "\n".join(b[:3]):
            continue
        t = "\n".join(b)
        m = re.search(r'rdfs:label\s+"((?:[^"\\]|\\.)*)"@fr', t)
        if m and cle(m.group(1)) in cles_cibles:
            entrees.append(b)
            sujets_entrees.add(sujet)
    traductions = [b for (e, b) in blocs_traductions if e in sujets_entrees]
    sujets_trad = {b[0].split()[0] for b in traductions}
    # l'en-tête : les préfixes sont des lignes `@prefix`
    pref = [l for l in en_tete]
    out_onto = "\n".join(pref) + "\n\n" + "\n\n".join("\n".join(b) for b in entrees + traductions) + "\n"
    out.ecrire(f"dbnary/{onto.name}", bz2.compress(out_onto.encode("utf-8"), 9))
    # fr_dbnary_enhancement : le lien traduction -> sens
    en_tete_e, blocs_e = separer(enh)
    gardes = [b for b in blocs_e if b[0].split()[0] in sujets_trad]
    out_enh = "\n".join(en_tete_e) + "\n\n" + "\n\n".join("\n".join(b) for b in gardes) + "\n"
    out.ecrire(f"dbnary/{enh.name}", bz2.compress(out_enh.encode("utf-8"), 9))
    # fr_dbnary_lime : le lexique sans l'énumération de ses entrées (K n'y lit que la version et les dates du dump)
    en_tete_l, blocs_l = separer(lime)
    lex = None
    for b in blocs_l:
        if "lime:Lexicon" in "\n".join(b):
            lex = [l for l in b if not l.lstrip().startswith("lime:entry")]
            break
    assert lex, "fr_dbnary_lime : le lexique est introuvable"
    if lex[-1].rstrip().endswith(";"):
        lex[-1] = lex[-1].rstrip()[:-1] + " ."
    out_lime = "\n".join(en_tete_l) + "\n\n" + "\n".join(lex) + "\n"
    out.ecrire(f"dbnary/{lime.name}", bz2.compress(out_lime.encode("utf-8"), 9))
    return {"entrees": len(entrees), "traductions_vers_l_anglais": len(traductions), "liens_traduction_sens": len(gardes)}


# --- AAT ---------------------------------------------------------------------------------------------------------------
AAT_BASE = "http://vocab.getty.edu/aat/"
AAT_ONTO = "http://vocab.getty.edu/ontology#"
LITERAL_FORM = "http://www.w3.org/2008/05/skos-xl#literalForm"
RDF_TYPE = "http://www.w3.org/1999/02/22-rdf-syntax-ns#type"
DC_IDENTIFIER = "http://purl.org/dc/elements/1.1/identifier"
DCT_LICENSE = "http://purl.org/dc/terms/license"
LIENS_DE_LIBELLE = {"http://www.w3.org/2008/05/skos-xl#prefLabel", "http://www.w3.org/2008/05/skos-xl#altLabel",
                    AAT_ONTO + "prefLabelGVP", AAT_ONTO + "prefLabelLoC"}
NT = re.compile(r"<([^>]*)> <([^>]*)> (.*) \.$")
LIT = re.compile(r'"((?:[^"\\]|\\.)*)"@([A-Za-z][A-Za-z0-9-]*)$')
ECHAPPEMENT = re.compile(r"\\u([0-9A-Fa-f]{4})|\\U([0-9A-Fa-f]{8})|\\(.)")
SIMPLES = {"t": "\t", "n": "\n", "r": "\r", "b": "\b", "f": "\f", '"': '"', "'": "'", "\\": "\\"}


def dechapper(s):
    return ECHAPPEMENT.sub(lambda m: chr(int(m.group(1) or m.group(2), 16)) if (m.group(1) or m.group(2)) else SIMPLES.get(m.group(3), m.group(3)), s)


class AAT:
    """Le sous-arbre que lit K (racines, profondeur) puis, pour l'inventaire du § 7.1, les libellés de l'archive entière qui
    ont l'une des clés de l'extrait (importer_aat.pl : sens_ouverts_aat/3). Quatre passages sur le membre des termes."""

    def __init__(self, donnees, cfg, sources):
        self.chemin = Path(donnees) / AAT_ZIP
        sources[AAT_ZIP] = self.chemin
        self.cfg = cfg
        self.mh, self.ms, self.mt = (cfg["membres"][k] for k in ("hierarchie", "sujets", "termes"))
        self.z = zipfile.ZipFile(self.chemin)

    def lignes(self, membre):
        with self.z.open(membre) as f:
            for b in io.TextIOWrapper(f, encoding="utf-8", newline="\n"):
                yield b.rstrip("\n")

    @staticmethod
    def broader(l):
        m = NT.match(l)
        if not m or not m.group(2).startswith(AAT_ONTO + "broader"):
            return None
        s, o = m.group(1), m.group(3)
        if not (s.startswith(AAT_BASE) and o.startswith("<" + AAT_BASE)):
            return None
        s, o = s[len(AAT_BASE):], o[1 + len(AAT_BASE):-1]
        return (s, o) if s.isdigit() and o.isdigit() else None

    def etage1(self):
        """Le sous-arbre (même fermeture, un passage par niveau, que importer_aat.pl), ses sujets, ses libellés fr et en."""
        self.sel = {r: 0 for r in self.cfg["racines"]}
        aretes = [(self.broader(l), l) for l in self.lignes(self.mh)]
        for niveau in range(self.cfg["profondeur"]):
            front = {c for c, n in self.sel.items() if n == niveau}
            for a, _ in aretes:
                if a and a[1] in front and a[0] not in self.sel:
                    self.sel[a[0]] = niveau + 1
        iris = {AAT_BASE + c for c in self.sel}
        self.hier = [l for a, l in aretes if a and a[0] in self.sel]
        # les sujets : ce que lit importer_aat.pl (le type et l'identifiant), et la licence que chaque concept porte
        lus = (RDF_TYPE, DC_IDENTIFIER, DCT_LICENSE)
        self.sujets = [l for l in self.lignes(self.ms) if (m := NT.match(l)) and m.group(1) in iris and m.group(2) in lus]
        # les termes : les liens concept -> terme, et les littéraux français et anglais de ces termes (les seuls que K lit) ;
        # l'ordre de l'archive est gardé. Un lien n'est gardé que si son terme garde un littéral.
        self.liens, self.litteraux = {}, {}           # indice dans le membre des termes -> (ligne, terme)
        termes = set()
        for i, l in enumerate(self.lignes(self.mt)):
            m = NT.match(l)
            if m and m.group(1) in iris and m.group(3).startswith("<" + AAT_BASE + "term/"):
                self.liens[i] = (l, m.group(3))
                termes.add(m.group(3)[1:-1])
        self.cles = set()
        for i, l in enumerate(self.lignes(self.mt)):
            m = NT.match(l)
            if m and m.group(1) in termes and m.group(2) == LITERAL_FORM:
                lit = LIT.match(m.group(3))
                if lit and lit.group(2) in ("fr", "en"):
                    self.litteraux[i] = (l, "<" + m.group(1) + ">")
                    self.cles.add(cle(dechapper(lit.group(1))))
        return self.cles

    def etage2(self, cles):
        """Les libellés fr et en de toute l'archive dont la clé est l'une des clés données, et leurs liens vers leurs concepts."""
        ouverts = set()
        for i, l in enumerate(self.lignes(self.mt)):
            m = NT.match(l)
            if m and m.group(2) == LITERAL_FORM:
                lit = LIT.match(m.group(3))
                if lit and lit.group(2) in ("fr", "en") and cle(dechapper(lit.group(1))) in cles:
                    self.litteraux[i] = (l, "<" + m.group(1) + ">")
                    ouverts.add("<" + m.group(1) + ">")
        for i, l in enumerate(self.lignes(self.mt)):
            m = NT.match(l)
            if m and m.group(3) in ouverts and m.group(2) in LIENS_DE_LIBELLE:
                self.liens[i] = (l, m.group(3))
        return len(ouverts)

    def ecrire(self, out):
        avec_litteral = {terme for _, terme in self.litteraux.values()}
        lignes = {i: l for i, (l, _) in self.litteraux.items()}
        lignes.update({i: l for i, (l, terme) in self.liens.items() if terme in avec_litteral})
        corps_t = [lignes[i] for i in sorted(lignes)]
        tampon = io.BytesIO()
        with zipfile.ZipFile(tampon, "w", zipfile.ZIP_STORED) as z:
            for nom, lg in ((self.mh, self.hier), (self.ms, self.sujets), (self.mt, corps_t)):
                zi = zipfile.ZipInfo(nom, date_time=(1980, 1, 1, 0, 0, 0))
                zi.compress_type = zipfile.ZIP_STORED
                zi.external_attr = 0o644 << 16
                z.writestr(zi, ("\n".join(lg) + "\n").encode("utf-8"))
        out.ecrire("aat/explicit.zip", tampon.getvalue())
        return {"concepts": len(self.sel), "aretes": len(self.hier), "lignes_sujets": len(self.sujets), "lignes_termes": len(corps_t)}


# --- l'ensemble --------------------------------------------------------------------------------------------------------
def extraire(donnees, sortie):
    sources = {}
    out = Sortie(sortie)
    docs = lire_textes(RACINE / "tests/donnees_ci/textes/descriptions.jsonl")
    cibles = lire_notations_cibles(RACINE / "outils/ci/entrees/notations_cibles.txt")
    cfg = config_ci(RACINE / "oedipamaas/k/configs/ci.pl")
    infos = {}

    infos["iconclass"] = extraire_iconclass(donnees, cibles, out, sources)

    # --- les mots à retrouver : ceux des textes (et les graines de K), avec leurs lemmes possibles. Les mots des libellés
    # d'Iconclass ne s'y ajoutent pas (la fermeture de WordNet passait de 0,9 k à 14 k synsets, 5 Mo) ; lemmes_supplementaires.txt
    # nomme les lemmes que les règles de candidats ne retrouvent pas
    vocab = {l: set() for l in LANGUES}
    for d in docs:
        vocab[d["langue"]] |= mots_et_bigrammes(d["texte"])
    vocab["en"] |= {cle(g) for g in cfg["graines"]}
    supp = {"en": set(), "fr": set()}
    for l in (RACINE / "outils/ci/entrees/lemmes_supplementaires.txt").read_text(encoding="utf-8").splitlines():
        if l.strip() and not l.startswith("#"):
            langue, mot = l.split(None, 1)
            supp[langue].add(cle(mot.strip()))
    wn = WordNet(donnees)
    exc = {}
    for nom in ("noun.exc", "verb.exc", "adj.exc"):
        for l in lignes_utf8(Path(donnees) / WN_DICT / nom, "latin-1"):
            m = l.split()
            for forme in m[:1]:
                exc.setdefault(cle(forme.replace("_", " ")), set()).update(cle(x.replace("_", " ")) for x in m[1:])
    candidats_anglais = set(supp["en"])
    for m in vocab["en"]:
        candidats_anglais |= candidats_en(m)
        candidats_anglais |= exc.get(m, set())
    wolf_chemin, wolf_en_tete, wolf_lignes, wolf_lemmes = lire_wolf(donnees)
    sources[f"{WOLF_DOSSIER}/wn-data-fra.tab"] = wolf_chemin
    candidats_francais = set(supp["fr"])
    for m in vocab["fr"]:
        candidats_francais |= candidats_fr(m)
    amorces_wn = wn.synsets_de(candidats_anglais)
    amorces_wolf = set()
    for m in candidats_francais:
        amorces_wolf |= wolf_lemmes.get(m, set())

    # --- ce que K lit (importer_wordnet.pl, importer_wolf.pl, importer_aat.pl) : les synsets nominaux des graines et leurs
    # ancêtres, les formes de WOLF de ces synsets, le sous-arbre de l'AAT ; l'ensemble de leurs clés
    graines_k = {s for s in wn.synsets_de({cle(g) for g in cfg["graines"]}) if s // 100000000 == 1}
    k_sel = wn.cloture(graines_k)
    cles_k = set()
    for s in k_sel:
        cles_k |= wn.de_synset[s]
    wolf_par_synset = defaultdict(set)
    for sid, _, forme_cle in wolf_lignes:
        wolf_par_synset[sid].add(forme_cle)
    for s in k_sel:
        cles_k |= wolf_par_synset.get(s, set())
    aat = AAT(donnees, cfg, sources)
    cles_aat = aat.etage1()
    cles_k |= cles_aat
    # --- l'inventaire du § 7.1, règle 2, se calcule sur les ressources lues EN ENTIER : tout synset nominal et toute ligne
    # nominale de WOLF dont une clé est l'une des clés de l'extrait sont gardés (sinon un mot paraîtrait moins ambigu qu'il ne l'est)
    ouverts_wn = {s for k in cles_k for s in wn.mots.get(k, ()) if s // 100000000 == 1}
    ouverts_wolf = {sid for sid, _, k in wolf_lignes if k in cles_k and sid // 100000000 == 1}
    retenus = wn.cloture(amorces_wn | amorces_wolf | k_sel)
    infos["wordnet"] = {"synsets": len(retenus), "amorces_anglaises": len(amorces_wn), "amorces_wolf": len(amorces_wolf),
                        "synsets_de_k": len(k_sel), "cles_de_k": len(cles_k), "sens_ouverts_nominaux": len(ouverts_wn - k_sel)}

    # WOLF garde aussi les synsets des sens ouverts de K, hors de la fermeture : WordNet en porte le mot de tête (§ 12.1)
    gardes_wolf = retenus | ouverts_wolf
    synsets_wolf = {sid for sid, _, _ in wolf_lignes if sid in gardes_wolf}
    # la clôture hyperonymique (§ 12.1) : la chaîne de chaque synset de WOLF jusqu'aux racines. Ce qui en sort des retenus
    # n'a que son mot de tête et ses lignes de wn_hyp.pl. Les bouts des chaînes nominales (synsets sans hyperonyme dans la
    # source : la racine et les instances) sont déclarés au manifeste : le contrôle de la construction refuse tout autre bout
    chaine = wn.cloture(synsets_wolf, wn.hyperonymes)
    ajoutes = chaine - retenus
    if not chaine or not ajoutes:
        raise SystemExit("clôture du § 12.1 : ensemble attendu vide")
    infos["wordnet"]["mots_de_tete_hors_fermeture"] = len(ajoutes)
    infos["wordnet"]["synsets_nominaux_sans_hyperonyme_des_chaines_de_wolf"] = sorted(
        s for s in chaine if s // 100000000 == 1 and not wn.hyperonymes.get(s))

    for r in RELATIONS_WN:
        if r == "s":
            lignes = wn.lignes_s_closes(retenus, ajoutes)
        elif r == "hyp":
            lignes = wn.lignes_hyp_closes(retenus, ajoutes)
        else:
            lignes = wn.lignes_de(r, retenus)
        out.texte(f"wordnet/prolog/wn_{r}.pl", lignes, "latin-1")
        sources[f"{WN_PROLOG}/wn_{r}.pl"] = wn.sources[f"{WN_PROLOG}/wn_{r}.pl"]
    dd = Path(donnees) / WN_DICT
    # dict/data.noun porte aussi les synsets nominaux des sens ouverts de K (sans leurs ancêtres : K ne lit que leurs lemmes) ;
    # les fichiers wn_*.pl, eux, ne portent que la fermeture, hors ce que wn_s.pl et wn_hyp.pl ajoutent pour WOLF (§ 12.1)
    for nom, pre, gardes in (("data.noun", 1, retenus | ouverts_wn), ("data.verb", 2, retenus)):
        sources[f"{WN_DICT}/{nom}"] = dd / nom
        out.texte(f"wordnet/dict/{nom}", data_wordnet(dd / nom, gardes, pre), "latin-1")
    voc_exc = set(vocab["en"]) | candidats_anglais
    for nom in ("noun.exc", "verb.exc", "adj.exc", "adv.exc"):
        sources[f"{WN_DICT}/{nom}"] = dd / nom
        out.texte(f"wordnet/dict/{nom}", exc_filtre(dd / nom, voc_exc), "latin-1")
    sources[f"{WN_DICT}/lexnames"] = dd / "lexnames"
    out.ecrire("wordnet/dict/lexnames", (dd / "lexnames").read_bytes())
    sources[WN_LICENCE] = Path(donnees) / WN_LICENCE
    out.ecrire("wordnet/LICENSE", (Path(donnees) / WN_LICENCE).read_bytes())

    # WOLF : l'en-tête, puis les lignes des synsets retenus, dans l'ordre du fichier
    out.texte("wolf/wn-data-fra.tab", wolf_en_tete + [l for sid, l, _ in wolf_lignes if sid in gardes_wolf])
    lic = Path(donnees) / WOLF_DOSSIER / "LICENSE"
    sources[f"{WOLF_DOSSIER}/LICENSE"] = lic
    out.ecrire("wolf/LICENSE", lic.read_bytes())
    infos["wolf"] = {"lignes": sum(1 for sid, _, _ in wolf_lignes if sid in gardes_wolf)}

    # DBnary : les entrées dont la clé est l'une des clés de l'extrait (importer_dbnary.pl : Cles)
    infos["dbnary"] = extraire_dbnary(donnees, cles_k, out, sources)
    infos["dbnary"]["cles_cibles"] = len(cles_k)

    infos["aat"] = {"termes_ouverts": aat.etage2(cles_k)}
    infos["aat"].update(aat.ecrire(out))
    return out, sources, infos, cfg


def manifeste(out, sources, infos, cfg):
    return {
        "script": VERSION_SCRIPT,
        "sources": {k: {"sha256": sha256_fichier(v), "octets": v.stat().st_size} for k, v in sorted(sources.items())},
        "entrees": {
            "textes/descriptions.jsonl": sha256_fichier(RACINE / "tests/donnees_ci/textes/descriptions.jsonl"),
            "outils/ci/entrees/notations_cibles.txt": sha256_fichier(RACINE / "outils/ci/entrees/notations_cibles.txt"),
            "oedipamaas/k/configs/ci.pl (graines, racines, profondeur, membres)": sha256_octets(json.dumps(cfg, sort_keys=True).encode()),
        },
        "extraits": {k: {"sha256": sha256_octets(v), "octets": len(v)} for k, v in sorted(out.fichiers.items())},
        "extraits_contenu_decompresse": {k: sha256_octets(bz2.decompress(v)) for k, v in sorted(out.fichiers.items()) if k.endswith(".bz2")},
        "octets_total": sum(len(v) for v in out.fichiers.values()),
        "comptes": {k: ({a: b for a, b in v.items() if a != "mots"}) for k, v in infos.items()},
        "licences": "voir LICENCES.md de chaque dossier",
    }


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    p.add_argument("--donnees", default="/home/user/donnees")
    p.add_argument("--sortie", default=str(RACINE / "tests/donnees_ci"))
    p.add_argument("--verifier", action="store_true", help="écrit dans un dossier temporaire et compare à --sortie")
    a = p.parse_args(argv)
    cible = Path(a.sortie)
    if a.verifier:
        tmp = Path(tempfile.mkdtemp(prefix="donnees_ci_"))
        try:
            out, sources, infos, cfg = extraire(a.donnees, tmp)
            m = manifeste(out, sources, infos, cfg)
            (tmp / "MANIFESTE.json").write_text(json.dumps(m, indent=1, ensure_ascii=False, sort_keys=True) + "\n", encoding="utf-8")
            ecarts = []
            for rel, octets in sorted(out.fichiers.items()):
                f = cible / rel
                if not f.exists() or f.read_bytes() != octets:
                    ecarts.append(rel)
            if (cible / "MANIFESTE.json").read_bytes() != (tmp / "MANIFESTE.json").read_bytes():
                ecarts.append("MANIFESTE.json")
            for ecart in ecarts:
                print("DIFFERENT :", ecart, file=sys.stderr)
            print("identique" if not ecarts else f"{len(ecarts)} fichier(s) différent(s)")
            return 1 if ecarts else 0
        finally:
            shutil.rmtree(tmp, ignore_errors=True)
    out, sources, infos, cfg = extraire(a.donnees, cible)
    m = manifeste(out, sources, infos, cfg)
    (cible / "MANIFESTE.json").write_text(json.dumps(m, indent=1, ensure_ascii=False, sort_keys=True) + "\n", encoding="utf-8")
    print(json.dumps({"octets_total": m["octets_total"], "comptes": m["comptes"]}, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
