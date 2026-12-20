"""Préparation des vues Iconclass d'une langue : documents de L1a et L1b, appuis lexicaux de L0, comptes pour le
rapport. Voir l0_appui_lexical.py et l1_bm25.py pour les définitions.
"""
from collections import Counter

import iconclass
from l0_appui_lexical import lemme_mot_cle, noyau_libelle
from lemmes import lemmes_contenu


class Vue:
    """Tout ce qui dépend de la langue : documents BM25 (a et b), appuis L0 et comptes."""

    def __init__(self, langue):
        self.langue = langue
        self.univers = []
        self.docs_a = []            # [(notation, Counter)]
        self.docs_b = []
        self.appuis = {}            # notation -> {lemme: [sources]}
        self.repli_anglais = set()  # notations de l'univers dont le libellé est anglais (L1)
        self.comptes = {}


def construire_vue(langue, ic, cache, univers, parents):
    """ic : dict avec 'dossier' ; cache : CacheLemmes ; univers : liste triée ; parents : notation -> ensemble."""
    vue = Vue(langue)
    vue.univers = univers
    memo = {}
    anc = {n: iconclass.ancetres(n, parents, memo, set()) for n in univers}
    necessaires = set(univers)
    for a in anc.values():
        necessaires |= a

    lib_l, dbl_l = iconclass.lire_libelles(ic["dossier"], langue)
    kw_l = iconclass.lire_mots_cles(ic["dossier"], langue)
    lib_en = lib_l if langue == "en" else iconclass.lire_libelles(ic["dossier"], "en")[0]

    # libellé retenu par notation nécessaire : langue du texte, sinon anglais (§ 2.3)
    libelle, repli, sans_libelle = {}, set(), []
    for n in sorted(necessaires):
        if n in lib_l:
            libelle[n] = (lib_l[n], langue)
        elif n in lib_en:
            libelle[n] = (lib_en[n], "en")
            repli.add(n)
        else:
            sans_libelle.append(n)
    chaines_langue = sorted(set(l for l, lg in libelle.values() if lg == langue) |
                            set(k for n in univers for k in kw_l.get(n, [])))
    lem_langue = cache.lemmatiser(chaines_langue, langue, "iconclass")
    chaines_en = sorted(set(l for l, lg in libelle.values() if lg == "en")) if langue != "en" else []
    lem_en = cache.lemmatiser(chaines_en, "en", "iconclass_repli") if chaines_en else {}

    def jetons_libelle(n):
        if n not in libelle:
            return []
        txt, lg = libelle[n]
        return (lem_langue if lg == langue else lem_en)[txt]

    lem_lib = {n: lemmes_contenu(jetons_libelle(n), langue) for n in necessaires}
    nb_kw, nb_kw_sans_appui, sans_kw = 0, 0, 0
    sans_lemme_doc = 0
    for n in univers:
        c = Counter(lem_lib[n])
        kws = kw_l.get(n, [])
        if not kws:
            sans_kw += 1
        appuis = {}
        for k in kws:
            jets = lem_langue[k]
            c.update(lemmes_contenu(jets, langue))
            nb_kw += 1
            a = lemme_mot_cle(jets)
            if a is None:
                nb_kw_sans_appui += 1
            else:
                appuis.setdefault(a, set()).add("mot_cle")
        if n in libelle and libelle[n][1] == langue:      # pas de repli anglais en L0
            a = noyau_libelle(jetons_libelle(n))
            if a is not None:
                appuis.setdefault(a, set()).add("noyau_libelle")
        vue.appuis[n] = {l: sorted(s) for l, s in appuis.items()}
        vue.docs_a.append((n, c))
        cb = Counter(c)
        for a_ in sorted(anc[n]):
            cb.update(lem_lib.get(a_, ()))
        vue.docs_b.append((n, cb))
        if not c:
            sans_lemme_doc += 1
    us = set(univers)
    vue.repli_anglais = {n for n in univers if n in repli}
    vue.comptes = {
        "univers": len(univers),
        "libelles_langue_univers": sum(1 for n in univers if n in lib_l),
        "libelles_repli_anglais_univers": len(vue.repli_anglais),
        "sans_libelle_ni_repli_univers": sum(1 for n in sans_libelle if n in us),
        "sans_libelle_ni_repli_ancetres": sum(1 for n in sans_libelle if n not in us),
        "libelles_repli_anglais_ancetres": sum(1 for n in repli if n not in us),
        "notations_sans_mot_cle": sans_kw,
        "mots_cles": nb_kw,
        "mots_cles_sans_appui_l0": nb_kw_sans_appui,
        "notations_sans_appui_l0": sum(1 for n in univers if not vue.appuis[n]),
        "notations_sans_lemme_de_contenu_a": sans_lemme_doc,
        "libelles_en_double_dans_les_fichiers": dbl_l,
        "notations_avec_ancetres": sum(1 for n in univers if anc[n]),
        "notations_avec_plusieurs_parents": sum(1 for n in univers if len(parents.get(n, ())) > 1),
    }
    return vue
