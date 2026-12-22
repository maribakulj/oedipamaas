#!/usr/bin/env python3
"""Recherche dans Iconclass pour l'annotation R-B (phase 1).

Protocole : PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.2 (« cherchées dans Iconclass sans aucune sortie de moteur »).
Consigne : CONSIGNE_RB_PHASE1.md, règles 4 (noms et clés), 5 (pas d'invention de notation) et 7 (aucun moteur).

Python : outil d'aide à l'annotation, hors moteur (contrat rb-tirage). Il ne lit que le dépôt iconclass-data
(notations.txt, keys.txt, txt/{fr,en}, kw/{fr,en}) et son propre index ; ni K, ni la base, ni une sortie d'Oedipamaas.

Commandes (mettre les notations entre apostrophes) :
    chercher_iconclass.py construire                     construit l'index (une fois)
    chercher_iconclass.py chercher lion désert           notations dont libellé ou mots-clés contiennent les mots
    chercher_iconclass.py notation '11H(JEROME)'         existence, libellés, ancêtres, enfants directs
    chercher_iconclass.py notation '25F23(LION)' --cles  ajoute la liste des clés « (+…) » admises
"""

import argparse
import hashlib
import os
import re
import sqlite3
import sys
import unicodedata

ICI = os.path.dirname(os.path.abspath(__file__))
DONNEES = "/home/user/donnees/iconclass-data"
INDEX = os.path.join(ICI, "index", "iconclass.sqlite")
LANGUES = ("fr", "en")
VERSION_INDEX = "2"

GENERIQUE = "(...)"
# Une seule paire de parenthèses : préfixe (nom) suffixe.
MOTIF_NOM = re.compile(r"^([^()]+)\(([^()]+)\)([^()]*)$")


class Erreur(Exception):
    pass


# ---------------------------------------------------------------- lecture des données

def fichiers_sources(donnees):
    """Fichiers lus, en chemins relatifs, dans un ordre fixe."""
    liste = ["notations.txt", "keys.txt"]
    for dossier in ("txt", "kw"):
        for langue in LANGUES:
            chemin = os.path.join(donnees, dossier, langue)
            # Les fichiers *_refs.txt (renvois « see also » entre mots-clés) n'ont pas le format « notation|texte ».
            liste += sorted("%s/%s/%s" % (dossier, langue, f) for f in os.listdir(chemin)
                            if f.endswith(".txt") and not f.endswith("_refs.txt"))
    return liste


def empreinte_sources(donnees):
    h = hashlib.sha256()
    for relatif in fichiers_sources(donnees):
        with open(os.path.join(donnees, relatif), "rb") as f:
            octets = f.read()
        h.update(("%s %d\n" % (relatif, len(octets))).encode("utf-8"))
        h.update(octets)
    return h.hexdigest()


def blocs(chemin):
    """Format « textbase » (README.md de iconclass-data) : champs, « ; » pour les valeurs suivantes, « $ » entre blocs."""
    with open(chemin, encoding="utf-8") as f:
        contenu = f.read()
    for bloc in contenu.split("\n$"):
        champs, dernier = {}, None
        for ligne in bloc.strip("\n").split("\n"):
            if not ligne:
                continue
            if ligne.startswith("; "):
                if dernier is None:
                    raise Erreur("ligne de suite sans champ dans %s : %r" % (chemin, ligne))
                champs[dernier].append(ligne[2:])
            else:
                dernier, _, valeur = ligne.partition(" ")
                champs.setdefault(dernier, []).append(valeur)
        if champs:
            yield champs


def lire_noeuds(donnees):
    noeuds, doublons = {}, []
    for champs in blocs(os.path.join(donnees, "notations.txt")):
        notation = champs["N"][0]
        enfants = champs.get("C", [])
        cle = champs.get("K", [""])[0]
        if notation in noeuds:
            # Notation déclarée deux fois dans notations.txt : union des enfants ; clé contradictoire = arrêt.
            doublons.append(notation)
            ancien = noeuds[notation]
            if cle and ancien["cle"] and cle != ancien["cle"]:
                raise Erreur("clés contradictoires pour " + notation)
            ancien["cle"] = ancien["cle"] or cle
            ancien["enfants"] += [e for e in enfants if e not in ancien["enfants"]]
        else:
            noeuds[notation] = {"cle": cle, "enfants": list(enfants)}
    return noeuds, doublons


def lire_cles(donnees):
    """Clés « (+…) », comme make_index.py (read_k) : les suffixes contenant « q » sont écartés."""
    cles = {}
    for champs in blocs(os.path.join(donnees, "keys.txt")):
        suffixes = [s for s in champs.get("S", []) if "q" not in s]
        if suffixes:
            cles[champs["K"][0]] = suffixes
    return cles


def lire_textes(donnees, dossier, langue):
    textes = {}
    for relatif in fichiers_sources(donnees):
        if not relatif.startswith("%s/%s/" % (dossier, langue)):
            continue
        with open(os.path.join(donnees, relatif), encoding="utf-8") as f:
            for ligne in f.read().split("\n"):
                if ligne.startswith("#") or not ligne.strip():
                    continue
                parties = ligne.split("|")
                if len(parties) != 2:
                    raise Erreur("ligne non conforme dans %s : %r" % (relatif, ligne))
                textes.setdefault(parties[0].strip(), []).append(parties[1].strip())
    return textes


# ---------------------------------------------------------------- normalisation des mots

MOTS_VIDES = {"de", "du", "des", "d", "la", "le", "les", "l", "un", "une", "et", "a", "au", "aux", "en",
              "of", "the", "and", "an", "in", "on", "with"}


# Les libellés écrivent « St Jérôme », « Ste Paule » : même mot que « saint », « sainte ».
ABREVIATIONS = {"st": "saint", "ste": "sainte", "sts": "saints"}


def mots(texte):
    """Casse et accents ignorés ; « s » ou « x » final retiré (pluriels), à l'index comme à la requête."""
    texte = texte.casefold().replace("œ", "oe").replace("æ", "ae")
    texte = "".join(c for c in unicodedata.normalize("NFKD", texte) if not unicodedata.combining(c))
    liste = [ABREVIATIONS.get(m, m) for m in re.findall(r"[a-z0-9]+", texte)]
    return [m[:-1] if len(m) > 3 and m[-1] in "sx" else m for m in liste]


# ---------------------------------------------------------------- construction de l'index

def construire(donnees=DONNEES, index=INDEX):
    noeuds, doublons = lire_noeuds(donnees)
    cles = lire_cles(donnees)
    textes = {(d, lg): lire_textes(donnees, d, lg) for d in ("txt", "kw") for lg in LANGUES}
    os.makedirs(os.path.dirname(index), exist_ok=True)
    provisoire = index + ".provisoire"
    if os.path.exists(provisoire):
        os.remove(provisoire)
    base = sqlite3.connect(provisoire)
    with base:
        base.execute("CREATE TABLE meta (cle TEXT PRIMARY KEY, valeur TEXT)")
        base.execute("CREATE TABLE noeud (n TEXT PRIMARY KEY, cle TEXT, fr TEXT, en TEXT, kw_fr TEXT, kw_en TEXT)")
        base.execute("CREATE TABLE lien (parent TEXT, enfant TEXT, ordre INTEGER)")
        base.execute("CREATE TABLE cle (k TEXT, suffixe TEXT, fr TEXT, en TEXT, ordre INTEGER)")
        base.execute("CREATE TABLE terme (mot TEXT, n TEXT, champ TEXT, langue TEXT, longueur INTEGER)")
        for notation in sorted(noeuds):
            noeud = noeuds[notation]
            libelles = {lg: " / ".join(textes["txt", lg].get(notation, [])) for lg in LANGUES}
            motscles = {lg: "\n".join(textes["kw", lg].get(notation, [])) for lg in LANGUES}
            base.execute("INSERT INTO noeud VALUES (?,?,?,?,?,?)",
                         (notation, noeud["cle"], libelles["fr"], libelles["en"], motscles["fr"], motscles["en"]))
            base.executemany("INSERT INTO lien VALUES (?,?,?)",
                             [(notation, e, i) for i, e in enumerate(noeud["enfants"])])
            for lg in LANGUES:
                longueur = len(mots(libelles[lg]))
                for champ, texte in (("libelle", libelles[lg]), ("motcle", motscles[lg])):
                    base.executemany("INSERT INTO terme VALUES (?,?,?,?,?)",
                                     [(m, notation, champ, lg, longueur) for m in sorted(set(mots(texte)))])
        for k in sorted(cles):
            for i, suffixe in enumerate(cles[k]):
                libelles = {lg: " / ".join(textes["txt", lg].get(k + suffixe, [])) for lg in LANGUES}
                base.execute("INSERT INTO cle VALUES (?,?,?,?,?)", (k, suffixe, libelles["fr"], libelles["en"], i))
        base.execute("CREATE INDEX terme_mot ON terme (mot)")
        base.execute("CREATE INDEX lien_parent ON lien (parent)")
        base.execute("CREATE INDEX lien_enfant ON lien (enfant)")
        base.execute("CREATE INDEX cle_k ON cle (k, suffixe)")
        base.executemany("INSERT INTO meta VALUES (?,?)", [
            ("version", VERSION_INDEX),
            ("sha256_sources", empreinte_sources(donnees)),
            ("notations", str(len(noeuds))),
            ("notations_en_double", " ".join(doublons)),
            ("sans_libelle_fr", str(sum(1 for n in noeuds if n not in textes["txt", "fr"]))),
            ("sans_libelle_en", str(sum(1 for n in noeuds if n not in textes["txt", "en"]))),
        ])
    base.close()
    os.replace(provisoire, index)


# ---------------------------------------------------------------- consultation

class Iconclass:
    def __init__(self, donnees=DONNEES, index=INDEX):
        if not os.path.exists(index):
            raise Erreur("index absent : lancer d'abord « chercher_iconclass.py construire »")
        self.base = sqlite3.connect("file:%s?mode=ro&immutable=1" % index, uri=True)
        meta = dict(self.base.execute("SELECT cle, valeur FROM meta"))
        if meta.get("version") != VERSION_INDEX or meta.get("sha256_sources") != empreinte_sources(donnees):
            raise Erreur("index périmé (données ou outil changés) : lancer « chercher_iconclass.py construire »")
        self.meta = meta

    def noeud(self, notation):
        ligne = self.base.execute("SELECT cle, fr, en, kw_fr, kw_en FROM noeud WHERE n = ?", (notation,)).fetchone()
        return None if ligne is None else dict(zip(("cle", "fr", "en", "kw_fr", "kw_en"), ligne))

    # -- existence ------------------------------------------------------------

    def analyser(self, notation):
        """Dit si la notation existe et comment.

        Renvoie None, ou un dictionnaire : statut = « listée » (nœud de notations.txt), « nom » (nom entre
        parenthèses pris dans la forme générique « (...) », consigne règle 4 ; README.md « WITH-NAMES ») ou
        « clé » (base suivie de « (+k) » admise par keys.txt, comme make_index.py).
        """
        if self.noeud(notation) is not None:
            return {"statut": "listée", "notation": notation}
        if notation.endswith(")") and "(+" in notation:
            base, _, suffixe = notation[:-1].rpartition("(+")
            infos = self.analyser(base) if base and "(+" not in base else None
            if infos is None:
                return None
            k = self._cle_de(infos)
            # Certains suffixes de clé portent eux-mêmes un nom : « +456(...) ».
            if k and self._suffixe_admis(k, re.sub(r"\([^()]+\)", GENERIQUE, suffixe)) and \
                    "()" not in suffixe and self._suffixe_nomme_valide(suffixe):
                return {"statut": "clé", "notation": notation, "base": base, "k": k, "suffixe": suffixe,
                        "infos_base": infos}
            return None
        m = MOTIF_NOM.match(notation)
        if not m:
            return None
        prefixe, nom, suite = m.groups()
        generique = prefixe + GENERIQUE + suite
        if nom == "..." or nom != nom.strip() or nom.startswith("+") or self.noeud(generique) is None:
            return None
        # Un nom listé écrit dans une autre casse (ou avec une autre apostrophe) n'est pas un nom libre : la forme listée est la seule admise.
        if self.casse_listee(notation) or self.casse_listee("%s(%s)" % (prefixe, nom)):
            return None
        return {"statut": "nom", "notation": notation, "generique": generique, "nom": nom,
                "nom_liste": self.noeud("%s(%s)" % (prefixe, nom)) is not None}

    def casse_listee(self, notation):
        """Notations listées qui ne diffèrent de celle-ci que par la casse ou la forme de l'apostrophe."""
        def pli(texte):
            return texte.casefold().replace("\u2019", "'")
        cible = pli(notation)
        prefixe = notation.split("(")[0]
        # Le préfixe (hors parenthèses) borne la recherche ; il est comparé sans la casse des lettres.
        lignes = self.base.execute("SELECT n FROM noeud WHERE n LIKE ?", (prefixe[:1] + "%",))
        return sorted(n for (n,) in lignes if n != notation and pli(n) == cible)

    def _cle_de(self, infos):
        if infos["statut"] == "listée":
            return self.noeud(infos["notation"])["cle"]
        if infos["statut"] == "nom":
            return self.noeud(infos["generique"])["cle"]
        return ""

    def _suffixe_admis(self, k, suffixe):
        return self.base.execute("SELECT 1 FROM cle WHERE k = ? AND suffixe = ?", (k, suffixe)).fetchone() is not None

    @staticmethod
    def _suffixe_nomme_valide(suffixe):
        return all(n == n.strip() and n for n in re.findall(r"\(([^()]*)\)", suffixe))

    # -- libellés -------------------------------------------------------------

    def libelles(self, notation):
        infos = self.analyser(notation)
        if infos is None:
            raise Erreur("notation inexistante : " + notation)
        if infos["statut"] == "listée":
            n = self.noeud(notation)
            return {lg: n[lg] or "(pas de libellé %s)" % lg for lg in LANGUES}
        if infos["statut"] == "nom":
            n = self.noeud(infos["generique"])
            marque = {"fr": " [NOM = %s]" % infos["nom"], "en": " [NAME = %s]" % infos["nom"]}
            return {lg: (n[lg] or "(pas de libellé %s)" % lg) + marque[lg] for lg in LANGUES}
        base = self.libelles(infos["base"])
        suffixe = re.sub(r"\([^()]+\)", GENERIQUE, infos["suffixe"])
        cle = self.base.execute("SELECT fr, en FROM cle WHERE k = ? AND suffixe = ?", (infos["k"], suffixe)).fetchone()
        return {lg: "%s + clé : %s" % (base[lg], texte or "(pas de libellé %s)" % lg)
                for lg, texte in zip(LANGUES, cle)}

    # -- hiérarchie -----------------------------------------------------------

    def parents(self, notation):
        """Parents directs, le parent principal d'abord."""
        infos = self.analyser(notation)
        if infos is None:
            raise Erreur("notation inexistante : " + notation)
        if infos["statut"] == "clé":
            # Une clé « (+12) » a pour parent « (+1) » si elle existe, sinon la base.
            suffixe = infos["suffixe"]
            for i in range(len(suffixe) - 1, 0, -1):
                if self._suffixe_admis(infos["k"], suffixe[:i]):
                    return ["%s(+%s)" % (infos["base"], suffixe[:i])]
            return [infos["base"]]
        if infos["statut"] == "listée":
            listes = sorted(p for (p,) in self.base.execute("SELECT parent FROM lien WHERE enfant = ?", (notation,)))
        else:
            prefixe, _, suite = MOTIF_NOM.match(notation).groups()
            if not suite:
                return [infos["generique"]]
            listes = [p.replace(GENERIQUE, "(%s)" % infos["nom"]) if p != prefixe + GENERIQUE
                      else "%s(%s)" % (prefixe, infos["nom"]) for p in self.parents(infos["generique"])]
        if len(listes) < 2:
            return listes
        attendu = notation[:-1]
        return sorted(listes, key=lambda p: (p != attendu, p))

    def ancetres(self, notation):
        """Chaîne des parents principaux, de la racine au parent direct."""
        chaine, courant = [], notation
        while True:
            parents = self.parents(courant)
            if not parents:
                return chaine[::-1]
            courant = parents[0]
            if courant in chaine:
                raise Erreur("cycle dans la hiérarchie : " + courant)
            chaine.append(courant)

    def enfants(self, notation):
        """Enfants directs (hors clés) : liste de couples (notation, origine)."""
        infos = self.analyser(notation)
        if infos is None:
            raise Erreur("notation inexistante : " + notation)
        if infos["statut"] == "clé":
            suffixe, k = infos["suffixe"], infos["k"]
            tous = [s for (s,) in self.base.execute("SELECT suffixe FROM cle WHERE k = ? ORDER BY ordre", (k,))]
            prolonges = [s for s in tous if s != suffixe and s.startswith(suffixe)]
            return [("%s(+%s)" % (infos["base"], s), "clé") for s in prolonges
                    if not any(o != s and s.startswith(o) for o in prolonges)]
        resultat = []
        if infos["statut"] == "listée":
            resultat = [(e, "listé") for (e,) in self.base.execute(
                "SELECT enfant FROM lien WHERE parent = ? ORDER BY ordre", (notation,))]
        m = MOTIF_NOM.match(notation)
        if m and m.group(2) != "...":
            prefixe, nom, suite = m.groups()
            generique = prefixe + GENERIQUE + suite
            if self.noeud(generique) is not None:
                connus = {e for e, _ in resultat}
                for (e,) in self.base.execute("SELECT enfant FROM lien WHERE parent = ? ORDER BY ordre", (generique,)):
                    # Les enfants de « X(...) » comprennent les noms listés : ils ne sont pas des enfants de « X(NOM) ».
                    if GENERIQUE not in e:
                        continue
                    instance = e.replace(GENERIQUE, "(%s)" % nom)
                    if instance not in connus:
                        resultat.append((instance, "par la forme générique"))
        return resultat

    def cles(self, notation):
        """Clés admises après cette notation : (suffixe, fr, en)."""
        infos = self.analyser(notation)
        if infos is None:
            raise Erreur("notation inexistante : " + notation)
        return list(self.base.execute("SELECT suffixe, fr, en FROM cle WHERE k = ? ORDER BY ordre",
                                      (self._cle_de(infos),)))

    def proches(self, notation):
        """Aide pour une notation inexistante : même notation à la casse près, plus long début existant."""
        casse = self.casse_listee(notation)
        m = MOTIF_NOM.match(notation)
        if not casse and m:
            casse = self.casse_listee("%s(%s)" % (m.group(1), m.group(2)))
        debut = notation.split("(")[0]
        while debut and self.noeud(debut) is None:
            debut = debut[:-1]
        return casse, debut

    # -- recherche ------------------------------------------------------------

    def chercher(self, requete, langue=None):
        """Notations dont le libellé ou les mots-clés contiennent TOUS les mots de la requête.

        Un mot d'au moins 4 caractères vaut aussi comme début de mot. Classement : un mot entier compte plus qu'un
        début de mot, et un mot présent à la fois dans le libellé et dans les mots-clés compte deux fois ; à égalité,
        le libellé le plus court, puis la notation la plus courte. Ce classement n'est qu'une aide : le total est
        affiché et --limite 0 montre tout. Renvoie (mots employés, mots ignorés, résultats complets, résultats
        partiels si aucun résultat complet).
        """
        bruts = [m for r in requete for m in mots(r)]
        employes = list(dict.fromkeys(m for m in bruts if m not in MOTS_VIDES))
        ignores = list(dict.fromkeys(m for m in bruts if m in MOTS_VIDES))
        if not employes:
            raise Erreur("aucun mot à chercher (mots vides seulement : %s)" % ", ".join(ignores))
        notes, longueurs = {}, {}
        for i, mot in enumerate(employes):
            sql = "SELECT mot, n, champ, langue, longueur FROM terme WHERE "
            if len(mot) >= 4:
                sql, args = sql + "mot >= ? AND mot < ?", [mot, mot + "\uffff"]
            else:
                sql, args = sql + "mot = ?", [mot]
            if langue:
                sql, args = sql + " AND langue = ?", args + [langue]
            for trouve, n, champ, _, longueur in self.base.execute(sql, args):
                poids = 2 if trouve == mot else 1
                par_champ = notes.setdefault(n, {}).setdefault(i, {"libelle": 0, "motcle": 0})
                par_champ[champ] = max(par_champ[champ], poids)
                if longueur:
                    longueurs[n] = min(longueurs.get(n, longueur), longueur)

        def ordre(n):
            poids = sum(p["libelle"] + p["motcle"] for p in notes[n].values())
            return (-len(notes[n]), -poids, longueurs.get(n, 999), len(n), n)

        classes = sorted(notes, key=ordre)
        complets = [n for n in classes if len(notes[n]) == len(employes)]
        partiels = [] if complets else classes
        return employes, ignores, complets, partiels


# ---------------------------------------------------------------- affichage

def abrege(texte, longueur=60):
    return texte if len(texte) <= longueur else texte[:longueur].rstrip() + "…"


def afficher_resultat(ic, notation, sortie):
    libelles = ic.libelles(notation)
    sortie.write("%s\n    fr : %s\n    en : %s\n" % (notation, libelles["fr"], libelles["en"]))
    chaine = ic.ancetres(notation)
    sortie.write("    ancêtres : %s\n" % (" > ".join(
        "%s %s" % (a, abrege(ic.libelles(a)["fr"])) for a in chaine) if chaine else "(racine)"))


def afficher_notation(ic, notation, avec_cles, sortie):
    infos = ic.analyser(notation)
    if infos is None:
        sortie.write("%s : N'EXISTE PAS dans Iconclass\n" % notation)
        casse, debut = ic.proches(notation)
        if casse:
            sortie.write("    même notation à la casse près : %s\n" % ", ".join(casse))
        if debut:
            sortie.write("    plus long début existant : %s %s\n" % (debut, ic.libelles(debut)["fr"]))
        return False
    etat = {"listée": "existe (listée dans notations.txt)", "clé": "existe (clé admise par keys.txt)"}.get(infos["statut"])
    if infos["statut"] == "nom":
        origine = "nom listé ailleurs sous cette notation" if infos["nom_liste"] else "NOM LIBRE, absent des listes"
        etat = "existe (%s ; forme générique %s présente)" % (origine, infos["generique"])
    libelles = ic.libelles(notation)
    sortie.write("%s : %s\n    fr : %s\n    en : %s\n" % (notation, etat, libelles["fr"], libelles["en"]))
    n = ic.noeud(notation)
    if n:
        for lg in LANGUES:
            if n["kw_" + lg]:
                sortie.write("    mots-clés %s : %s\n" % (lg, " ; ".join(n["kw_" + lg].split("\n"))))
    m = MOTIF_NOM.match(notation)
    if infos["statut"] != "clé" and m and m.group(2) != "...":
        generique = m.group(1) + GENERIQUE + m.group(3)
        sortie.write("    forme générique %s : %s\n" % (generique, "présente" if ic.noeud(generique) else "absente"))
    sortie.write("  ancêtres (de la racine au parent) :\n")
    for a in ic.ancetres(notation):
        lib = ic.libelles(a)
        sortie.write("    %s | %s | %s\n" % (a, lib["fr"], lib["en"]))
    autres = ic.parents(notation)[1:]
    if autres:
        sortie.write("  autres parents directs : %s\n" % ", ".join(autres))
    enfants = ic.enfants(notation)
    sortie.write("  enfants directs : %d\n" % len(enfants))
    for e, origine in enfants:
        if ic.analyser(e) is None:
            sortie.write("    %s | (cité comme enfant, sans entrée propre)\n" % e)
            continue
        lib = ic.libelles(e)
        sortie.write("    %s | %s | %s%s\n" % (e, lib["fr"], lib["en"],
                                               " (par la forme générique)" if origine == "par la forme générique" else ""))
    cles = ic.cles(notation)
    if cles:
        if avec_cles:
            sortie.write("  clés admises « %s(+k) » : %d\n" % (notation, len(cles)))
            for suffixe, fr, en in cles:
                sortie.write("    (+%s) | %s | %s\n" % (suffixe, fr or "(pas de libellé fr)", en or "(pas de libellé en)"))
        else:
            sortie.write("  clés admises : %d (option --cles pour les lister)\n" % len(cles))
    return True


def main(argv=None):
    analyseur = argparse.ArgumentParser(description="Recherche dans Iconclass (annotation R-B, phase 1).")
    analyseur.add_argument("--donnees", default=DONNEES)
    analyseur.add_argument("--index", default=INDEX)
    commandes = analyseur.add_subparsers(dest="commande", required=True)
    commandes.add_parser("construire", help="construit l'index")
    c = commandes.add_parser("chercher", help="cherche des mots (fr ou en) dans libellés et mots-clés")
    c.add_argument("mots", nargs="+")
    c.add_argument("--langue", choices=LANGUES, help="restreint la recherche à une langue")
    c.add_argument("--limite", type=int, default=20, help="nombre de résultats affichés (0 = tous)")
    n = commandes.add_parser("notation", help="existence, libellés, ancêtres, enfants directs")
    n.add_argument("notations", nargs="+")
    n.add_argument("--cles", action="store_true", help="liste les clés admises")
    a = analyseur.parse_args(argv)
    sortie = sys.stdout
    try:
        if a.commande == "construire":
            construire(a.donnees, a.index)
            sortie.write("index construit : %s\n" % a.index)
            return 0
        ic = Iconclass(a.donnees, a.index)
        if a.commande == "notation":
            existent = [afficher_notation(ic, x, a.cles, sortie) for x in a.notations]
            return 0 if all(existent) else 1
        employes, ignores, complets, partiels = ic.chercher(a.mots, a.langue)
        if ignores:
            sortie.write("mots vides ignorés : %s\n" % ", ".join(ignores))
        resultats = complets or partiels
        if not resultats:
            sortie.write("aucun résultat pour : %s\n" % " ".join(employes))
            return 1
        if not complets:
            sortie.write("AUCUNE notation ne contient tous les mots ; résultats PARTIELS (certains mots seulement).\n")
        montres = resultats[:a.limite] if a.limite > 0 else resultats
        sortie.write("%d résultat(s), %d affiché(s)\n" % (len(resultats), len(montres)))
        for notation in montres:
            afficher_resultat(ic, notation, sortie)
        return 0
    except Erreur as e:
        sys.stderr.write("erreur : %s\n" % e)
        return 2
    except BrokenPipeError:  # sortie coupée par « | head »
        os.dup2(os.open(os.devnull, os.O_WRONLY), sys.stdout.fileno())
        return 0


if __name__ == "__main__":
    sys.exit(main())
