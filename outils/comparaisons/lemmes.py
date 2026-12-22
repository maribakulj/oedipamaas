"""Lemmatisation par UDPipe 1 et lemmes de contenu (banc comparatif du codage libre, lot 1).

Protocole : docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md, § 2.2 (L0 : « même lemmatiseur que le moteur, UDPipe, mêmes
modèles ») et § 2.3 (L1 : requête lemmatisée comme en L0, sans mots vides).

Ce module est indépendant du moteur : il n'importe rien de oedipamaas/. Il appelle le binaire UDPipe 1 (programme
externe) avec les mêmes options de tokenisation et d'étiquetage que le moteur (« --immediate --tokenize --tokenizer=ranges --tag »,
sans « --parse » : les lemmes seuls suffisent), et lit la sortie CoNLL-U.
"""
import bisect
import hashlib
import json
import os
import subprocess
import tempfile

MODELES = {
    "fr": "french-gsd-ud-2.5-191206.udpipe",
    "en": "english-ewt-ud-2.5-191206.udpipe",
}
OPTIONS_UDPIPE = ["--immediate", "--tokenize", "--tokenizer=ranges", "--tag"]   # --immediate : un fragment, un bloc (oedipamaas/socle/udpipe.pl)

# Définition des lemmes de contenu (consigne du lot 1, d'après § 2.2 et § 2.3 du protocole) : UPOS dans cet ensemble.
UPOS_CONTENU = frozenset({"NOUN", "PROPN", "ADJ", "VERB"})
UPOS_NOM = frozenset({"NOUN", "PROPN"})

# Mots vides : liste figée par ce banc (§ 2.3 : « sans mots vides »). Aucune source externe n'est reprise telle
# quelle ; la liste regroupe les mots vides que l'étiqueteur peut classer NOUN/PROPN/ADJ/VERB : verbes auxiliaires et
# supports, adjectifs et noms quantifieurs ou indéfinis, formes élidées mal étiquetées (« l’ » est étiqueté PROPN par
# le modèle français). Elle est fixée avant toute exécution et ne se règle sur aucun jugement. Toute modification
# change l'empreinte de configuration (champ « version » des sorties).
MOTS_VIDES = {
    "fr": frozenset("""
être avoir faire pouvoir devoir falloir aller sembler paraître rester devenir vouloir
autre même tel quel tout tous toute toutes plusieurs certain chaque quelque quelques aucun nul divers différent
chose fois sorte type
l’ d’ j’ m’ n’ s’ t’ c’ qu’ jusqu’ lorsqu’ puisqu’ quoiqu’ l' d' j' m' n' s' t' c' qu'
etc ex cf
""".split()),
    "en": frozenset("""
be have do get let go can may will shall must might would could should
other same such many much more most some any each every all own several certain
thing way kind sort type
's n't 're 've 'll 'd 'm
etc ex cf
""".split()),
}


def empreinte_mots_vides():
    return hashlib.sha256(json.dumps({k: sorted(v) for k, v in sorted(MOTS_VIDES.items())},
                                     ensure_ascii=False).encode("utf-8")).hexdigest()


def sha256_fichier(chemin):
    h = hashlib.sha256()
    with open(chemin, "rb") as f:
        for bloc in iter(lambda: f.read(1 << 20), b""):
            h.update(bloc)
    return h.hexdigest()


def est_alphabetique(lemme):
    """Le lemme contient au moins une lettre (écarte les symboles mal étiquetés NOUN/PROPN)."""
    return any(c.isalpha() for c in lemme)


def lemmes_contenu(jetons, langue):
    """Lemmes de contenu d'une suite de jetons (lemme, upos) : UPOS dans UPOS_CONTENU, minuscule, hors mots vides,
    avec au moins une lettre. Renvoie la liste ordonnée (avec répétitions)."""
    vides = MOTS_VIDES[langue]
    res = []
    for lemme, upos in jetons:
        if upos in UPOS_CONTENU:
            l = lemme.lower()
            if l not in vides and est_alphabetique(l):
                res.append(l)
    return res


def nettoyer_fragment(s):
    """Un fragment tient sur une ligne : les sauts de ligne et tabulations deviennent des espaces (même longueur,
    donc les positions ne bougent pas)."""
    return "".join(" " if c in "\n\r\t\v\f\x85\u2028\u2029" else c for c in s)


class UDPipe:
    def __init__(self, binaire, dossier_modeles):
        self.binaire = binaire
        self.dossier_modeles = dossier_modeles
        self.stats = {"appels": 0, "cpu_enfant": 0.0, "mur": 0.0, "ecarts_forme": 0}

    def chemin_modele(self, langue):
        return os.path.join(self.dossier_modeles, MODELES[langue])

    def version(self):
        p = subprocess.run([self.binaire, "--version"], capture_output=True, text=True)
        return (p.stdout + p.stderr).strip().splitlines()[0]

    def empreinte(self, langue):
        return {"modele": MODELES[langue], "modele_sha256": sha256_fichier(self.chemin_modele(langue)),
                "binaire_sha256": sha256_fichier(self.binaire), "version": self.version(),
                "options": OPTIONS_UDPIPE}

    def lemmatiser(self, fragments, langue, taille_lot=40000):
        """Une liste de jetons (lemme, upos) par fragment. Les fragments sont analysés par lots, séparés par une
        ligne vide ; chaque jeton revient à son fragment par sa position (TokenRange)."""
        res = []
        for i in range(0, len(fragments), taille_lot):
            res.extend(self._lot(fragments[i:i + taille_lot], langue))
        return res

    def _lot(self, fragments, langue):
        import resource
        frs = [nettoyer_fragment(f) for f in fragments]
        presents = [i for i, f in enumerate(frs) if f.strip()]
        sortie = [[] for _ in frs]
        if not presents:
            return sortie
        debuts, pos, morceaux = [], 0, []
        for i in presents:
            debuts.append(pos)
            morceaux.append(frs[i])
            pos += len(frs[i]) + 2
        texte = "\n\n".join(morceaux) + "\n"
        with tempfile.TemporaryDirectory(prefix="lexicales_udpipe_") as d:
            chemin = os.path.join(d, "entree.txt")
            with open(chemin, "w", encoding="utf-8", newline="") as f:
                f.write(texte)
            r0 = resource.getrusage(resource.RUSAGE_CHILDREN)
            t0 = _perf()
            p = subprocess.run([self.binaire] + OPTIONS_UDPIPE + [self.chemin_modele(langue), chemin],
                               capture_output=True)
            t1 = _perf()
            r1 = resource.getrusage(resource.RUSAGE_CHILDREN)
        if p.returncode != 0:
            raise RuntimeError("UDPipe a échoué (code %d)" % p.returncode)
        self.stats["appels"] += 1
        self.stats["mur"] += t1 - t0
        self.stats["cpu_enfant"] += (r1.ru_utime - r0.ru_utime) + (r1.ru_stime - r0.ru_stime)
        sortie_txt = p.stdout.decode("utf-8")
        plage = None
        for ligne in sortie_txt.split("\n"):
            if not ligne or ligne[0] == "#":
                continue
            c = ligne.split("\t")
            if len(c) != 10:
                raise RuntimeError("ligne CoNLL-U inattendue : %r" % ligne)
            ident, forme, lemme, upos, misc = c[0], c[1], c[2], c[3], c[9]
            rng = None
            for m in misc.split("|"):
                if m.startswith("TokenRange="):
                    a, b = m[len("TokenRange="):].split(":")
                    rng = (int(a), int(b))
            if "-" in ident:                # mot multiple (« du » = « de le ») : les mots suivent
                plage = rng
                continue
            if "." in ident:                # nœud vide : ignoré
                continue
            if rng is not None:
                plage = rng
                if texte[rng[0]:rng[1]] != forme:
                    self.stats["ecarts_forme"] += 1
            if plage is None:
                raise RuntimeError("jeton sans position : %r" % ligne)
            k = bisect.bisect_right(debuts, plage[0]) - 1
            if k < 0 or plage[1] > debuts[k] + len(morceaux[k]):
                raise RuntimeError("jeton hors fragment : %r" % ligne)
            sortie[presents[k]].append((lemme, upos))
        return sortie


def _perf():
    import time
    return time.perf_counter()


class CacheLemmes:
    """Cache disque des lemmatisations de chaînes (libellés et mots-clés Iconclass). Un fichier par langue ; en-tête
    avec l'empreinte du modèle, du binaire, des options et de la liste des chaînes ; empreinte du contenu vérifiée à
    la lecture. Un cache qui ne correspond pas est refait (jamais réutilisé)."""
    VERSION = 1

    def __init__(self, dossier, udpipe):
        self.dossier = dossier
        self.udpipe = udpipe
        self.journal = {}

    def lemmatiser(self, chaines, langue, etiquette):
        chaines = sorted(set(chaines))
        emp = self.udpipe.empreinte(langue)
        entree = hashlib.sha256(json.dumps([self.VERSION, emp, chaines], ensure_ascii=False).encode("utf-8")).hexdigest()
        chemin = os.path.join(self.dossier, "%s_%s.json" % (etiquette, langue)) if self.dossier else None
        if chemin and os.path.exists(chemin):
            with open(chemin, encoding="utf-8") as f:
                c = json.load(f)
            contenu = json.dumps(c["lemmes"], ensure_ascii=False, sort_keys=True).encode("utf-8")
            if c.get("empreinte_entree") == entree and c.get("empreinte_contenu") == hashlib.sha256(contenu).hexdigest():
                self.journal[(etiquette, langue)] = {"cache": "utilise", "chaines": len(chaines), "empreinte_entree": entree}
                return {k: [tuple(j) for j in v] for k, v in c["lemmes"].items()}
        res = self.udpipe.lemmatiser(chaines, langue)
        lemmes = {s: [list(j) for j in r] for s, r in zip(chaines, res)}
        self.journal[(etiquette, langue)] = {"cache": "recalcule", "chaines": len(chaines), "empreinte_entree": entree}
        if chemin:
            os.makedirs(self.dossier, exist_ok=True)
            contenu = json.dumps(lemmes, ensure_ascii=False, sort_keys=True).encode("utf-8")
            doc = {"version": self.VERSION, "empreinte_entree": entree,
                   "empreinte_contenu": hashlib.sha256(contenu).hexdigest(), "udpipe": emp, "lemmes": lemmes}
            tmp = chemin + ".tmp"
            with open(tmp, "w", encoding="utf-8") as f:
                json.dump(doc, f, ensure_ascii=False, sort_keys=True)
            os.replace(tmp, chemin)
        return {s: [tuple(j) for j in r] for s, r in zip(chaines, res)}
