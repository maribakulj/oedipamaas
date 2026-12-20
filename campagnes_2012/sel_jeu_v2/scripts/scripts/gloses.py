"""Gloses, lemmes et définitions affichés aux annotateurs, tirés des ressources du projet (lecture seule).

Fonctions :
  charger_wordnet(dict_dir)   -> {(offset8, pos): (lemmes_en, glose)}   (WordNet 3.0, licence de Princeton : notice à reproduire)
  charger_wolf(tab)           -> {(offset8, pos): [lemmes_fr]}          (WOLF, OMW 1.4 fra, CeCILL-C)
  etiquettes_aat(k_pl, ids)   -> {id_aat: {"en": [...], "fr": [...]}}   (libellés des lexicalisations AAT de K ; AAT : ODC-By 1.0)
  votes_dbnary(k_pl, paires)  -> {(cle, wn30id): [uri_entree_dbnary]}   (faits vote/6 de K : une entrée DBnary a voté pour le synset)
  definitions_dbnary(ttl_bz2, entrees) -> {entree: [(numero, definition)]}   (DBnary fr, CC BY-SA 4.0 : partage à l'identique)

Limite connue (à dire dans LISEZMOI) : K ne relie pas une acception DBnary à un synset, seulement une ENTRÉE (le vote porte sur l'entrée, voir
`vote/6`). Les définitions DBnary affichées pour un candidat sont donc celles de TOUTES les acceptions des entrées qui ont voté pour ce synset :
elles ne sont pas alignées sur le candidat. Une absence est écrite explicitement, jamais comblée.
Justification du langage : préparation de données depuis des ressources externes, hors moteur (docs/ARCHITECTURE_LANGAGES.md, § 5).
"""
import bz2
import os
import re

POS_FICHIER = {"n": "data.noun", "v": "data.verb", "a": "data.adj", "s": "data.adj", "r": "data.adv"}


def charger_wordnet(dict_dir):
    out = {}
    for fich in ("data.noun", "data.verb", "data.adj", "data.adv"):
        with open(os.path.join(dict_dir, fich), encoding="utf-8") as f:
            for ligne in f:
                if ligne.startswith("  "):
                    continue
                avant, _, glose = ligne.partition("|")
                c = avant.split()
                off, pos, nb = c[0], c[2], int(c[3], 16)
                lemmes = [c[4 + 2 * i].replace("_", " ") for i in range(nb)]
                out[(off, "a" if pos == "s" else pos)] = (lemmes, glose.strip())
    return out


def charger_wolf(tab):
    out = {}
    with open(tab, encoding="utf-8") as f:
        for ligne in f:
            if ligne.startswith("#"):
                continue
            c = ligne.rstrip("\n").split("\t")
            if len(c) == 3 and c[1] == "fra:lemma":
                off, _, pos = c[0].partition("-")
                out.setdefault((off, "a" if pos == "s" else pos), []).append(c[2])
    return out


def etiquettes_aat(k_pl, ids):
    ids = set(ids)
    out = {i: {"en": [], "fr": []} for i in ids}
    motif = re.compile(r"^lexicalisation_k\('(aat:\d+)',[a-z]+,'?(?:[^,']|'')*'?,'((?:[^']|'')*)',(en|fr),")
    with open(k_pl, encoding="utf-8") as f:
        for ligne in f:
            if not ligne.startswith("lexicalisation_k('aat:"):
                continue
            m = motif.match(ligne)
            if m and m.group(1) in out:
                out[m.group(1)][m.group(3)].append(m.group(2).replace("''", "'"))
    return out


def votes_dbnary(k_pl, paires):
    """paires : ensemble de (cle_du_mot, 'wn30:00000000-n'). Rend les URI d'entrées DBnary des faits vote/6 correspondants."""
    paires = set(paires)
    out = {}
    motif = re.compile(r"^vote\('vote:[0-9a-f]+',('(?:[^']|'')*'|[^,]+),'(wn30:[^']+)',\[(.*)\],\[[^\]]*\],[a-z_]+\)\.$")
    uri = re.compile(r"e\(dbnary_fr,'(?:[^']|'')*','(http://kaiko\.getalp\.org/dbnary/fra/[^']+)'\)")
    with open(k_pl, encoding="utf-8") as f:
        for ligne in f:
            if not ligne.startswith("vote("):
                continue
            m = motif.match(ligne.rstrip("\n"))
            if not m:
                continue
            cle = m.group(1)
            cle = cle[1:-1].replace("''", "'") if cle.startswith("'") else cle
            if (cle, m.group(2)) in paires:
                out.setdefault((cle, m.group(2)), []).extend(uri.findall(m.group(3)))
    return {k: sorted(set(v)) for k, v in out.items()}


def definitions_dbnary(ttl_bz2, entrees):
    """entrees : ensemble de noms d'entrée (ex. 'cheval__nom__1'). Rend {entree: [(numero, definition)]}."""
    entrees = set(entrees)
    out = {e: [] for e in entrees}
    debut = re.compile(r"^(?:fra:|<http://kaiko\.getalp\.org/dbnary/fra/)__ws_(\d+)_([^\s>]+)>?\s*$")
    defin = re.compile(r'skos:definition\s+\[\s*rdf:value\s+"((?:[^"\\]|\\.)*)"@fr')
    courant = None
    with bz2.open(ttl_bz2, "rt", encoding="utf-8") as f:
        for ligne in f:
            m = debut.match(ligne)
            if m:
                courant = (m.group(2), int(m.group(1))) if m.group(2) in entrees else None
                continue
            if courant and "skos:definition" in ligne:
                d = defin.search(ligne)
                if d:
                    out[courant[0]].append((courant[1], d.group(1).replace('\\"', '"').replace("\\\\", "\\")))
                courant = None
    return out
