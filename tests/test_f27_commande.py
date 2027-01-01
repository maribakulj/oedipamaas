"""F-27 de bout en bout : la commande publique écrit le protocole 1.3 (découplage de la condition nécessaire Q_n et de la complétude
décisionnelle). Spécification : /home/user/donnees/etudes/f27/SPEC_F27.md (§ 2, § 4, § 5), notée SPEC ; les valeurs attendues viennent
d'elle, jamais de la sortie du moteur.

Deux familles de tests :
  - les VÉRIFICATEURS (sans base) : les fonctions pures `invariants_1_3` et `vue_1_2_deduite` qui énoncent SPEC § 4 et § 5 sur une ligne de
    sortie, essayées sur des lignes écrites à la main (une ligne conforme, des lignes qui violent chacune un invariant : l'oracle voit la
    violation). Ils tournent toujours.
  - le BOUT EN BOUT (sur la vraie base, UDPipe) : la commande est lancée sur des textes inventés, sous plusieurs budgets (régime R1 de
    SPEC § 6 : budget seul, délai très grand : déterministe) et sous un délai court (R2 : opérationnel). Chaque ligne satisfait les
    invariants 1.3 (I-F27-1, I-F27-3, I-F27-4) et est conforme au validateur ; en R1, la vue 1.2 déduite de la sortie 1.3 est celle que la
    commande de main (commit bdfba75, extraite par git archive) écrit pour le même calcul (I-F27-5). Sans swipl, sans base compilée
    (OEDIPAMAAS_BASE), sans UDPipe (OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES) ou sans le commit de main, ces tests sont sautés, avec la raison.

Ce que le bout en bout NE peut PAS faire de façon déterministe : I-F27-7 (l'ordre des calculs : une échéance qui tombe pendant le lot des
nécessaires) et I-F27-6 (remplacer Q_n : l'index des requêtes compilées de la base n'est pas modifiable ici) : ils sont testés sur un index
et un K synthétiques dans tests/plunit/test_f27_decouplage.pl (échéance simulée par une enveloppe de satisfaction:certifiable/5).
"""
import io
import json
import os
import shutil
import subprocess
import tarfile
import time
from pathlib import Path

import pytest

RACINE = Path(__file__).resolve().parents[1]
COMMANDE = RACINE / "oedipamaas" / "socle" / "commande.pl"
PROTOCOLE_PL = RACINE / "oedipamaas" / "socle" / "protocole.pl"
COMMIT_DE_MAIN = "bdfba75"          # SPEC § 1 : « main, bdfba75 » : la référence de la vue 1.2

BASE = os.environ.get("OEDIPAMAAS_BASE", "")
UDPIPE = os.environ.get("OEDIPAMAAS_UDPIPE", "")
MODELES = os.environ.get("OEDIPAMAAS_MODELES", "")
ENV = {**os.environ, "LANG": "C.UTF-8", "LC_ALL": "C.UTF-8"}

NECESSAIRE_ETATS = {"absente", "calculee", "interrompue", "mal_formee"}          # SPEC § 4 : la liste fermée
STATUTS_AVEC_NECESSAIRE_ETABLIE = {"etablie", "etablie_sous_hypotheses"}

e2e = [
    pytest.mark.skipif(shutil.which("swipl") is None, reason="swipl absent"),
    pytest.mark.skipif(not (BASE and all((Path(BASE) / f).exists() for f in ("iconclass.qlf", "wordnet.qlf", "requetes_index.pl"))),
                       reason="OEDIPAMAAS_BASE absent ou incomplète (iconclass.qlf, wordnet.qlf, requetes_index.pl : base compilée)"),
    pytest.mark.skipif(not (UDPIPE and os.access(UDPIPE, os.X_OK)),
                       reason="OEDIPAMAAS_UDPIPE absent ou non exécutable (UDPipe)"),
    pytest.mark.skipif(not (MODELES and Path(MODELES).is_dir()), reason="OEDIPAMAAS_MODELES absent (modèles UDPipe)"),
]


def bout_en_bout(f):
    for m in reversed(e2e):
        f = m(f)
    return f


# ======================================================================================================================
# Les vérificateurs (purs, sans base)
# ======================================================================================================================

def _exploitable_attendu(code, doc_complet):
    """SPEC § 2 (« exploitabilité inchangée dans ses conditions », « code complet » et « document complet » au sens décisionnel) :
    établi, sans hypothèse, compilation compilee, code complet, document complet. L'usage du K est « normal » (la commande par défaut)."""
    return (code["satisfaction"]["statut"] == "etabli" and code["hypotheses"] == [] and code["compilation"]["statut"] == "compilee"
            and code["complet"] is True and doc_complet is True)


def invariants_1_3(ligne):
    """Les violations (liste de messages) des invariants de SPEC § 4 et § 5 par une ligne de sortie 1.3 sans erreur."""
    v = []
    if ligne.get("erreur") is not None:
        # SPEC § 7, A-1 : une ligne en erreur : complet_diagnostic faux, interruption_diagnostique nul
        if ligne.get("complet_diagnostic") is not False:
            v.append(f"ligne en erreur : complet_diagnostic {ligne.get('complet_diagnostic')!r} au lieu de false (A-1)")
        if ligne.get("interruption_diagnostique", "absent") is not None:
            v.append(f"ligne en erreur : interruption_diagnostique {ligne.get('interruption_diagnostique', 'absent')!r} au lieu de null (A-1)")
        return v
    if ligne.get("protocole") != "1.10":     # la commande écrit la 1.10 (la 1.9 plus l'identité des entités et les catégories)
        v.append(f"protocole {ligne.get('protocole')!r} au lieu de '1.10'")
    for ch in ("complet", "complet_diagnostic"):
        if not isinstance(ligne.get(ch), bool):
            v.append(f"{ch} n'est pas un booléen : {ligne.get(ch)!r}")
    if v:
        return v
    complet, cd = ligne["complet"], ligne["complet_diagnostic"]
    codes = ligne.get("codes") or []
    # --- par code
    n_interrompues = 0
    for c in codes:
        n = c["notation"]
        sat = c["satisfaction"]
        etat = sat.get("necessaire_etat")
        if etat not in NECESSAIRE_ETATS:
            v.append(f"{n} : necessaire_etat hors liste fermée : {etat!r}")
            continue
        if not isinstance(c.get("complet_diagnostic"), bool):
            v.append(f"{n} : complet_diagnostic n'est pas un booléen")
            continue
        # I-F27-4 : « interrompue » <=> calcul de Q_n arrêté ; complet_diagnostic = (etat != interrompue) ; jamais necessaire: false interrompue
        if c["complet_diagnostic"] != (etat != "interrompue"):
            v.append(f"{n} : complet_diagnostic {c['complet_diagnostic']} avec necessaire_etat {etat!r}")
        if etat == "interrompue":
            n_interrompues += 1
            if sat["necessaire"] is False:
                v.append(f"{n} : necessaire false avec necessaire_etat interrompue (I-F27-4)")
        if etat in ("absente", "mal_formee") and sat["necessaire"] is not None:
            v.append(f"{n} : necessaire {sat['necessaire']!r} avec necessaire_etat {etat!r} (SPEC § 4 : null)")
        if etat == "calculee" and sat["necessaire"] not in (True, False):
            v.append(f"{n} : necessaire {sat['necessaire']!r} avec necessaire_etat calculee (SPEC § 4 : true ou false)")
        if sat["necessaire"] not in (True, False, None):
            v.append(f"{n} : necessaire hors des trois valeurs : {sat['necessaire']!r}")
        # SPEC § 4 : « une Q_n interrompue n'ajoute aucune raison de non-établissement » : budget_interrompu seulement si le code est
        # incomplet au sens décisionnel
        raisons = [r["code"] for r in c["raisons_non_etablissement"]]
        if "budget_interrompu" in raisons and c["complet"] is True:
            v.append(f"{n} : raison budget_interrompu sur un code complet au sens décisionnel")
        if c["complet"] is False and "budget_interrompu" not in raisons:
            v.append(f"{n} : code incomplet sans la raison budget_interrompu")
        # I-F27-1 (suffisance) et SPEC § 2 (condition nécessaire) : exploitable <=> les conditions existantes, au sens décisionnel
        att = _exploitable_attendu(c, complet)
        if c["exploitabilite"]["exploitable"] != att:
            v.append(f"{n} : exploitable {c['exploitabilite']['exploitable']} au lieu de {att} (I-F27-1)")
        # un code incomplet n'est jamais exploitable, un document incomplet n'a aucun code exploitable
        if c["exploitabilite"]["exploitable"] and (c["complet"] is not True or not complet):
            v.append(f"{n} : code exploitable alors que le code ou le document est incomplet au sens décisionnel (I-F27-1)")
    # --- par document
    if complet and ligne["interruption"] is not None:
        v.append("document complet avec une interruption décisionnelle")
    if not complet and not (isinstance(ligne["interruption"], dict) and ligne["interruption"].get("cause") in ("delai", "budget")):
        v.append(f"document incomplet sans interruption {{cause, phase}} : {ligne['interruption']!r}")
    if any(c["complet"] is False for c in codes) and complet:
        v.append("un code incomplet au sens décisionnel dans un document complet")
    diag = ligne.get("interruption_diagnostique", "absent")
    if diag == "absent":
        v.append("interruption_diagnostique absent")
    elif cd:
        if diag is not None:
            v.append(f"complet_diagnostic vrai avec interruption_diagnostique {diag!r}")
    else:
        if not (isinstance(diag, dict) and diag.get("cause") in ("delai", "budget")
                and isinstance(diag.get("necessaires_interrompues"), int) and not isinstance(diag.get("necessaires_interrompues"), bool)):
            v.append(f"complet_diagnostic faux avec interruption_diagnostique {diag!r} (SPEC § 4 : {{cause, necessaires_interrompues}})")
        elif diag["necessaires_interrompues"] < n_interrompues or diag["necessaires_interrompues"] < 0:
            # SPEC § 7, A-1 : 0 est admis (document interrompu avant tout lot de nécessaires : diagnostic non calculé) ; jamais moins que les
            # codes écrits dont la Q_n est interrompue
            v.append(f"necessaires_interrompues {diag['necessaires_interrompues']} < {n_interrompues} codes écrits dont la Q_n est interrompue")
        elif not complet and not codes and diag["necessaires_interrompues"] != 0:
            # SPEC § 7, A-1 : un document interrompu avant tout lot (aucun code écrit) : necessaires_interrompues vaut 0
            v.append(f"document incomplet sans code écrit : necessaires_interrompues {diag.get('necessaires_interrompues')!r} au lieu de 0 (A-1)")
    if not complet and not codes and cd:
        v.append("document incomplet au sens décisionnel sans code écrit : complet_diagnostic vrai (A-1 : diagnostic non calculé, faux)")
    if cd and n_interrompues:
        v.append("complet_diagnostic vrai du document alors qu'un code écrit a sa Q_n interrompue")
    # SPEC § 4 : `ecartes` et diagnostic.sans_suffisante : null seulement si le document est incomplet au sens décisionnel
    if complet and ligne["ecartes"] is None:
        v.append("ecartes null dans un document complet au sens décisionnel")
    if not complet and ligne["ecartes"] is not None:
        v.append("ecartes non null dans un document incomplet au sens décisionnel")
    dg = ligne.get("diagnostic")
    if dg is not None and "sans_suffisante" in dg:
        if complet and dg["sans_suffisante"] is None:
            v.append("diagnostic.sans_suffisante null dans un document complet au sens décisionnel")
        if not complet and dg["sans_suffisante"] is not None:
            v.append("diagnostic.sans_suffisante non null dans un document incomplet au sens décisionnel")
    return v


def _sans_rangs_1_7(c):
    """Le code sans ce que la 1.7 ajoute (usage.rang, rang des preuves). Le K de ces tests ne publie pas rang_relation/2 : un rang autre
    que 1 est un échec, jamais retiré en silence."""
    c = json.loads(json.dumps(c))
    for porteur in [c.get("usage", {})] + c["satisfaction"].get("preuves", []):
        if "rang" in porteur:
            assert porteur.pop("rang") == 1, (c["notation"], porteur)
    return c


def vue_1_2_deduite(ligne13):
    """SPEC § 4, « Équivalence avec l'ancien contrat » : la vue couplée (1.2) déduite d'une ligne 1.3 :
      complet_1_2 = complet ∧ complet_diagnostic (code et document) ; exploitable_1_2 = exploitable ∧ complet_diagnostic(code) ∧
      complet_diagnostic(document). `ecartes` et diagnostic.sans_suffisante : null si le document 1.2 est incomplet (règle de la 1.2).
      La nécessaire d'un code de statut `incomplet` est celle de la 1.2 (null) ; ailleurs celle de la 1.3."""
    cd = ligne13["complet_diagnostic"]
    complet12 = ligne13["complet"] and cd
    codes = []
    for c in ligne13["codes"]:
        c12 = _sans_rangs_1_7(c)
        c12["complet"] = c["complet"] and c["complet_diagnostic"]
        c12["exploitabilite"]["exploitable"] = c["exploitabilite"]["exploitable"] and c["complet_diagnostic"] and cd
        c12["satisfaction"]["necessaire"] = None if c["satisfaction"]["statut"] == "incomplet" else c["satisfaction"]["necessaire"]
        del c12["complet_diagnostic"]
        del c12["satisfaction"]["necessaire_etat"]
        codes.append(c12)
    dg = ligne13.get("diagnostic")
    return {"complet": complet12, "codes": codes,
            "ecartes": ligne13["ecartes"] if complet12 else None,
            "sans_suffisante": (dg or {}).get("sans_suffisante") if complet12 else None,
            "diagnostic_present": dg is not None}


def ecarts_avec_main(ligne12, ligne13):
    """Les écarts entre la ligne que main écrit (1.2) et la vue 1.2 déduite de la ligne 1.3 du même calcul (budget seul). Liste vide : I-F27-5."""
    e = []
    d = vue_1_2_deduite(ligne13)
    if ligne12["complet"] != d["complet"]:
        e.append(f"complet : main {ligne12['complet']}, vue déduite {d['complet']}")
    if ligne12["ecartes"] != d["ecartes"]:
        e.append("ecartes diffère")
    if ((ligne12.get("diagnostic") or {}).get("sans_suffisante") if ligne12.get("diagnostic") else None) != d["sans_suffisante"] and d["diagnostic_present"]:
        e.append("diagnostic.sans_suffisante diffère")
    n12 = {c["notation"]: c for c in ligne12["codes"]}
    n13 = {c["notation"]: c for c in d["codes"]}
    if list(n12) != list(n13):
        e.append(f"codes écrits : main {list(n12)}, vue déduite {list(n13)}")
    for n in n12.keys() & n13.keys():
        a, b = n12[n], n13[n]
        for ch in ("satisfaction", "compilation", "qualification", "hypotheses", "complet", "exploitabilite"):
            if ch == "exploitabilite":
                if a[ch]["exploitable"] != b[ch]["exploitable"]:
                    e.append(f"{n} : exploitable : main {a[ch]['exploitable']}, vue déduite {b[ch]['exploitable']}")
            elif a[ch] != b[ch]:
                e.append(f"{n} : {ch} diffère")
    return e


# --- les vérificateurs essayés sur des lignes écrites à la main ------------------------------------------------------------------

def _code(notation, statut="etabli", etat="calculee", nec=True, complet=True, cd=True, exploitable=True, raisons=()):
    return {"notation": notation,
            "satisfaction": {"statut": statut, "necessaire": nec, "necessaire_etat": etat, "preuves": []},
            "compilation": {"statut": "compilee", "raisons": []}, "qualification": {}, "hypotheses": [], "complet": complet,
            "complet_diagnostic": cd, "exploitabilite": {"exploitable": exploitable, "raison": "x"},
            "raisons_non_etablissement": [{"code": r, "disponible": True, "detail": {}} for r in raisons]}


def _ligne(codes, complet=True, cd=True, interruption=None, diag=None, ecartes=(), sans=()):
    return {"protocole": "1.10", "document": "d", "erreur": None, "complet": complet, "complet_diagnostic": cd,
            "interruption": interruption, "interruption_diagnostique": diag, "codes": codes, "ecartes": None if ecartes is None else list(ecartes),
            "diagnostic": {"sans_suffisante": None if sans is None else list(sans)}}


def test_verificateur_ligne_complete_conforme():
    assert invariants_1_3(_ligne([_code("A"), _code("B", etat="absente", nec=None)])) == []


def test_verificateur_seule_la_qn_interrompue_est_complete_et_exploitable():
    """SPEC § 2 et § 5 (I-F27-3) : seule Q_n interrompue : complet vrai, complet_diagnostic faux, necessaire_etat interrompue ; le code reste
    exploitable ; le document est complet au sens décisionnel."""
    l = _ligne([_code("A", etat="interrompue", nec=None, cd=False), _code("B")], cd=False,
               diag={"cause": "budget", "necessaires_interrompues": 2})
    assert invariants_1_3(l) == []


def test_verificateur_voit_necessaire_false_interrompue():
    l = _ligne([_code("A", etat="interrompue", nec=False, cd=False)], cd=False, diag={"cause": "budget", "necessaires_interrompues": 1})
    assert any("I-F27-4" in m for m in invariants_1_3(l))


def test_verificateur_voit_un_code_complet_diagnostic_incoherent():
    assert invariants_1_3(_ligne([_code("A", etat="interrompue", nec=None, cd=True)])) != []
    assert invariants_1_3(_ligne([_code("A", etat="calculee", cd=False)], cd=False, diag={"cause": "budget", "necessaires_interrompues": 1})) != []


def test_verificateur_voit_un_etat_hors_liste_et_une_necessaire_incoherente():
    assert invariants_1_3(_ligne([_code("A", etat="inconnue")])) != []
    assert invariants_1_3(_ligne([_code("A", etat="absente", nec=True)])) != []
    assert invariants_1_3(_ligne([_code("A", etat="calculee", nec=None)])) != []


def test_verificateur_voit_une_raison_budget_sur_un_code_complet():
    """SPEC § 4 : une Q_n interrompue n'ajoute aucune raison de non-établissement."""
    l = _ligne([_code("A", etat="interrompue", nec=None, cd=False, raisons=["budget_interrompu"])], cd=False,
               diag={"cause": "budget", "necessaires_interrompues": 1})
    assert any("budget_interrompu" in m for m in invariants_1_3(l))


def test_verificateur_voit_un_code_exploitable_dans_un_document_incomplet():
    l = _ligne([_code("A"), _code("B", statut="incomplet", complet=False, exploitable=False, raisons=["budget_interrompu"], nec=None, etat="absente")],
               complet=False, interruption={"cause": "budget", "phase": "satisfaction"}, ecartes=None, sans=None)
    assert any("I-F27-1" in m for m in invariants_1_3(l))


def test_verificateur_voit_un_code_inexploitable_alors_qu_il_devrait_l_etre():
    """Le sens inverse : un code établi, complet, d'un document complet, rendu inexploitable par une Q_n interrompue (le couplage de main)."""
    l = _ligne([_code("A", etat="interrompue", nec=None, cd=False, exploitable=False)], cd=False, diag={"cause": "budget", "necessaires_interrompues": 1})
    assert any("I-F27-1" in m for m in invariants_1_3(l))


def _ligne_interrompue_avant_les_necessaires(cause="delai", n=0, cd=False, diag="auto"):
    """SPEC § 7, A-1 : un document interrompu avant tout lot de nécessaires : incomplet au sens décisionnel, ecartes et sans_suffisante nuls,
    complet_diagnostic faux, interruption_diagnostique {cause, necessaires_interrompues: 0}."""
    if diag == "auto":
        diag = {"cause": cause, "necessaires_interrompues": n}
    return _ligne([], complet=False, cd=cd, interruption={"cause": cause, "phase": "lecture"}, diag=diag, ecartes=None, sans=None)


def test_verificateur_a1_accepte_un_document_interrompu_avant_les_necessaires_avec_zero_interrompue():
    """SPEC § 7, A-1 : necessaires_interrompues vaut 0 : le diagnostic n'a pas été calculé."""
    for cause in ("delai", "budget"):
        assert invariants_1_3(_ligne_interrompue_avant_les_necessaires(cause)) == [], cause


def test_verificateur_a1_refuse_la_completude_par_vacuite_et_les_formes_voisines():
    """SPEC § 7, A-1 : « ce qui n'est pas une complétude par vacuité » ; le nombre ne peut être ni négatif ni autre que 0 sans code écrit."""
    assert invariants_1_3(_ligne_interrompue_avant_les_necessaires(cd=True, diag=None)) != []                      # complétude par vacuité
    assert invariants_1_3(_ligne_interrompue_avant_les_necessaires(diag=None)) != []                               # cd faux sans diagnostic
    assert invariants_1_3(_ligne_interrompue_avant_les_necessaires(n=-1)) != []
    assert invariants_1_3(_ligne_interrompue_avant_les_necessaires(n=3)) != []                                     # aucun code écrit : 0
    assert invariants_1_3(_ligne_interrompue_avant_les_necessaires(cause="lecture")) != []                         # cause hors liste


def test_verificateur_a1_la_ligne_en_erreur_est_false_et_null():
    """SPEC § 7, A-1 : une ligne en erreur : complet_diagnostic false, interruption_diagnostique null."""
    erreur = {"code": "id_manquant", "champ": "id", "message": "m"}
    bonne = {"protocole": "1.10", "document": "d", "erreur": erreur, "complet_diagnostic": False, "interruption_diagnostique": None}
    assert invariants_1_3(bonne) == []
    assert invariants_1_3({**bonne, "complet_diagnostic": True}) != []                                           # la baseline n'est pas celle d'une erreur
    assert invariants_1_3({**bonne, "interruption_diagnostique": {"cause": "budget", "necessaires_interrompues": 0}}) != []
    assert invariants_1_3({k: v for k, v in bonne.items() if k != "interruption_diagnostique"}) != []
    assert invariants_1_3({k: v for k, v in bonne.items() if k != "complet_diagnostic"}) != []


def test_verificateur_a1_la_baseline_est_true_et_null():
    """SPEC § 7, A-1 : la baseline historique (calcul complet) : complet_diagnostic true, interruption_diagnostique null."""
    assert invariants_1_3(_ligne([_code("A")], cd=True, diag=None)) == []
    assert invariants_1_3(_ligne([_code("A")], cd=True, diag={"cause": "budget", "necessaires_interrompues": 0})) != []


def test_verificateur_voit_le_document_et_ses_champs():
    c = [_code("A", etat="interrompue", nec=None, cd=False)]
    assert invariants_1_3(_ligne(c, cd=False, diag=None)) != []                                            # cd faux sans diagnostic
    assert invariants_1_3(_ligne(c, cd=False, diag={"cause": "autre", "necessaires_interrompues": 1})) != []
    assert invariants_1_3(_ligne(c, cd=False, diag={"cause": "budget", "necessaires_interrompues": 0})) != []         # 0 < 1 code écrit interrompu
    assert invariants_1_3(_ligne(c, cd=False, diag={"cause": "budget", "necessaires_interrompues": -1})) != []
    assert invariants_1_3(_ligne([_code("A")], cd=True, diag={"cause": "budget", "necessaires_interrompues": 1})) != []   # cd vrai avec un diagnostic
    assert invariants_1_3(_ligne([_code("A")], ecartes=None)) != []                                         # ecartes null dans un document complet
    assert invariants_1_3(_ligne([_code("A")], sans=None)) != []
    l = _ligne([_code("A", exploitable=False, statut="incomplet", complet=False, raisons=["budget_interrompu"])], complet=False, interruption=None,
               ecartes=None, sans=None)
    assert invariants_1_3(l) != []                                                                         # incomplet sans interruption
    assert invariants_1_3({**_ligne([_code("A")]), "protocole": "1.2"}) != []


def test_vue_1_2_deduite_d_une_qn_interrompue_est_incomplete_et_inexploitable():
    """SPEC § 4 : complet_1_2 = complet ∧ complet_diagnostic ; exploitable_1_2 = exploitable ∧ cd(code) ∧ cd(document) ; ecartes null."""
    l = _ligne([_code("A", etat="interrompue", nec=None, cd=False), _code("B")], cd=False, diag={"cause": "budget", "necessaires_interrompues": 1},
               ecartes=[{"notation": "Z"}], sans=["S"])
    d = vue_1_2_deduite(l)
    assert d["complet"] is False and d["ecartes"] is None and d["sans_suffisante"] is None
    assert [c["complet"] for c in d["codes"]] == [False, True]                       # SPEC § 4 : complet du code = complet ∧ complet_diagnostic du CODE (B : vrai)
    assert [c["exploitabilite"]["exploitable"] for c in d["codes"]] == [False, False]
    assert all("complet_diagnostic" not in c and "necessaire_etat" not in c["satisfaction"] for c in d["codes"])


def test_vue_1_2_deduite_d_un_calcul_complet_est_la_ligne_elle_meme():
    l = _ligne([_code("A"), _code("B", etat="absente", nec=None)], ecartes=[{"notation": "Z"}], sans=["S"])
    d = vue_1_2_deduite(l)
    assert d["complet"] is True and d["ecartes"] == [{"notation": "Z"}] and d["sans_suffisante"] == ["S"]
    assert [c["exploitabilite"]["exploitable"] for c in d["codes"]] == [True, True]
    assert [c["complet"] for c in d["codes"]] == [True, True]


def test_vue_1_2_deduite_garde_la_necessaire_de_la_1_2_pour_un_code_incomplet():
    """SPEC § 4 : la règle « un code incomplet ne dit pas sa nécessaire » est retirée en 1.3 ; la vue 1.2 la retrouve."""
    l = _ligne([_code("A", statut="incomplet", complet=False, exploitable=False, nec=True, raisons=["budget_interrompu"])], complet=False,
               interruption={"cause": "budget", "phase": "satisfaction"}, ecartes=None, sans=None)
    assert vue_1_2_deduite(l)["codes"][0]["satisfaction"]["necessaire"] is None


def test_ecarts_avec_main_voit_un_ecart_et_n_en_voit_pas_sur_deux_lignes_equivalentes():
    l13 = _ligne([_code("A", etat="interrompue", nec=None, cd=False)], cd=False, diag={"cause": "budget", "necessaires_interrompues": 1},
                 ecartes=[], sans=["S"])
    d = vue_1_2_deduite(l13)
    l12 = {"complet": False, "ecartes": None, "diagnostic": {"sans_suffisante": None}, "codes": d["codes"]}
    assert ecarts_avec_main(l12, l13) == []
    l12_faux = {**l12, "complet": True}
    assert ecarts_avec_main(l12_faux, l13) != []
    l12_faux2 = {**l12, "codes": [{**d["codes"][0], "exploitabilite": {"exploitable": True, "raison": "x"}}]}
    assert ecarts_avec_main(l12_faux2, l13) != []


# ======================================================================================================================
# Le bout en bout
# ======================================================================================================================

TEXTE_FR = "Un vieillard lit près d'un lion couché, avec un crâne posé sur la table."
TEXTE_EN = "A hermit prays beside a sleeping lion and a skull on a table."
TEXTE_3 = "Saint Jérôme dans son cabinet de travail, un lion à ses pieds, des livres et un crucifix."
DOCS = [{"id": "fr1", "texte": TEXTE_FR, "langue": "fr", "options": {"diagnostic": True}},
        {"id": "en1", "texte": TEXTE_EN, "langue": "en", "options": {"diagnostic": True}},
        {"id": "fr2", "texte": TEXTE_3, "langue": "fr", "options": {"diagnostic": True}}]
# R1 (SPEC § 6) : budget seul : un délai très grand ; les budgets du balayage vont de « tout est interrompu » au calcul complet
BUDGETS = [1, 2, 3, 5, 8, 13, 21, 34, 55, 89, 144, 300000]
DELAI_R1 = "3600000"                                          # une heure : jamais atteint (la garde dure en vaut le double plus 5 s)


def lancer(args, cwd=RACINE, timeout=1800):
    return subprocess.run(["swipl", str(COMMANDE), *args], capture_output=True, text=True, cwd=cwd, env=ENV, timeout=timeout)


# La commande de main (référence de la vue 1.2) lit une base construite avec le code de la branche testée : l'empreinte de la chaîne de la
# base (index_perime, code 2) porte sur des fichiers que F-27 modifie (oedipamaas.pl, protocole.pl, sortie_noyau.pl) ; la commande de
# main la refuse donc sur cette base. Pour elle seule, et seulement pour cette expérience de référence, le réglage documenté de la
# commande (OEDIPAMAAS_INDEX_PERIME=accepter ; la sortie porte alors versions.reglages.index_perime) laisse servir l'index : l'index des
# requêtes compilées ne dépend pas du protocole de sortie, et la comparaison ne lit que les codes, statuts, preuves et complétudes.
ENV_MAIN = {**ENV, "OEDIPAMAAS_INDEX_PERIME": "accepter"}


def lot(dossier, nom, lignes, *options, commande=COMMANDE, timeout=1800):
    entree, sortie = dossier / f"{nom}.entree.jsonl", dossier / f"{nom}.sortie.jsonl"
    entree.write_text("".join(json.dumps(l, ensure_ascii=False) + "\n" for l in lignes), encoding="utf-8")
    p = subprocess.run(["swipl", str(commande), "--base", BASE, "--entree", str(entree), "--sortie", str(sortie), *options],
                       capture_output=True, text=True, cwd=commande.parents[2], env=ENV if commande == COMMANDE else ENV_MAIN, timeout=timeout)
    assert p.returncode == 0, f"{nom} : code {p.returncode}\n{p.stdout[-2000:]}\n{p.stderr[-2000:]}"
    sorties = [json.loads(l) for l in sortie.read_text(encoding="utf-8").splitlines() if l.strip()]
    manif = sortie.with_suffix(".manifeste.json")
    return sorties, json.loads(manif.read_text(encoding="utf-8"))


def valider_lignes(dossier, nom, lignes):
    """Le validateur Prolog (protocole.pl) : pour chaque ligne, la liste de ses erreurs."""
    entree, resultat = dossier / f"{nom}.valider.jsonl", dossier / f"{nom}.valider.json"
    entree.write_text("".join(json.dumps(l, ensure_ascii=False) + "\n" for l in lignes), encoding="utf-8")
    but = (f"use_module('{PROTOCOLE_PL}'), use_module(library(json)), "
           f"open('{entree}', read, S, [encoding(utf8)]), "
           f"findall(Es, ( repeat, read_line_to_string(S, L), ( L == end_of_file -> !, fail ; L == \"\" -> fail ; true ), "
           f"atom_json_dict(L, D, []), protocole:valider_sortie(D, E0), maplist([X, Y]>>term_string(Y, X), E0, Es) ), R), "
           f"open('{resultat}', write, O, [encoding(utf8)]), json_write_dict(O, R), close(O)")
    p = subprocess.run(["swipl", "-g", but, "-t", "halt"], capture_output=True, text=True, env=ENV, cwd=RACINE)
    assert resultat.exists(), "le validateur n'a rien rendu :\n" + p.stdout + p.stderr
    return json.loads(resultat.read_text(encoding="utf-8"))


def commande_de_main(dossier):
    """La commande de main (SPEC § 1 : bdfba75) extraite par git archive, sans toucher au dépôt. Commit absent : saut avec la raison."""
    r = subprocess.run(["git", "-C", str(RACINE), "archive", COMMIT_DE_MAIN, "oedipamaas"], capture_output=True)
    if r.returncode != 0:
        pytest.skip("le commit " + COMMIT_DE_MAIN + " de main est absent de ce clone (clone superficiel ?) : la référence de la vue 1.2 manque ; "
                    "git : " + r.stderr.decode(errors="replace"))
    dest = dossier / "main"
    dest.mkdir()
    with tarfile.open(fileobj=io.BytesIO(r.stdout)) as t:
        t.extractall(dest, filter="data") if hasattr(tarfile, "data_filter") else t.extractall(dest)
    return dest / "oedipamaas" / "socle" / "commande.pl"


@pytest.fixture(scope="module")
def r1(tmp_path_factory):
    """Le régime R1 (budget seul) : un lot par budget."""
    d = tmp_path_factory.mktemp("f27_r1")
    return {"dossier": d, **{b: lot(d, f"b{b}", DOCS, "--budget", str(b), "--delai-ms", DELAI_R1, "--diagnostic") for b in BUDGETS}}


@pytest.fixture(scope="module")
def r2(tmp_path_factory):
    """Le régime R2 (délai court, budget par défaut) : opérationnel, non déterministe : seuls les invariants sont testés."""
    d = tmp_path_factory.mktemp("f27_r2")
    return {"dossier": d, **{ms: lot(d, f"d{ms}", DOCS, "--delai-ms", str(ms), "--diagnostic") for ms in (1, 50, 400)}}


def _lignes(sorties):
    return [l for k, v in sorties.items() if k != "dossier" for l in v[0]]


@bout_en_bout
def test_la_commande_ecrit_le_protocole_1_10(r1):     # la 1.10 ; les invariants 1.3 de ce fichier y restent vrais
    for k, (lignes, manif) in ((k, v) for k, v in r1.items() if k != "dossier"):
        assert manif["protocole"] == "1.10", (k, manif["protocole"])
        assert all(l["protocole"] == "1.10" for l in lignes), k


@bout_en_bout
@pytest.mark.parametrize("regime", ["r1", "r2"])
def test_chaque_ligne_est_conforme_au_validateur_et_aux_invariants_1_3(regime, r1, r2):
    """SPEC § 4 et § 5 (I-F27-1, I-F27-3, I-F27-4) sur chaque ligne de chaque lot, et le validateur de protocole.pl."""
    sorties = r1 if regime == "r1" else r2
    for k, v in ((k, v) for k, v in sorties.items() if k != "dossier"):
        lignes = v[0]
        assert valider_lignes(sorties["dossier"], f"{regime}_{k}", lignes) == [[] for _ in lignes], k
        for l in lignes:
            assert invariants_1_3(l) == [], (regime, k, l["document"], invariants_1_3(l))


@bout_en_bout
def test_le_budget_par_defaut_est_un_calcul_complet_sans_champ_interrompu(r1):
    """I-F27-2 : en calcul complet (aucune interruption), complet_diagnostic est vrai, interruption_diagnostique nul, aucun necessaire_etat
    « interrompue »."""
    for l in r1[300000][0]:
        assert l["complet"] is True and l["complet_diagnostic"] is True and l["interruption_diagnostique"] is None, l["document"]
        assert all(c["complet_diagnostic"] is True and c["satisfaction"]["necessaire_etat"] != "interrompue" for c in l["codes"])


@bout_en_bout
def test_le_manifeste_compte_les_incomplets_decisionnels_et_diagnostiques_a_part(r1, r2):
    """SPEC § 4 : `incomplets` compte les documents incomplets au sens décisionnel ; `incomplets_diagnostiques` ceux dont SEULE la complétude
    diagnostique manque."""
    for sorties in (r1, r2):
        for k, (lignes, manif) in ((k, v) for k, v in sorties.items() if k != "dossier"):
            assert manif["incomplets"] == sum(1 for l in lignes if l["complet"] is False), k
            assert manif["incomplets_diagnostiques"] == sum(1 for l in lignes if l["complet"] is True and l["complet_diagnostic"] is False), k


@bout_en_bout
def test_la_vue_1_2_deduite_est_la_sortie_de_main_en_budget_seul(r1, tmp_path):
    """I-F27-5 (R1, budget seul) : pour chaque budget et chaque texte, la vue 1.2 déduite de la sortie 1.3 est celle que la commande de main
    écrit pour le même calcul (SPEC § 4). Écarts de A' à A en R1 : aucun (SPEC § 6 : « nul en R1 »)."""
    main = commande_de_main(tmp_path)
    for b in BUDGETS:
        l12s, _ = lot(tmp_path, f"main_b{b}", DOCS, "--budget", str(b), "--delai-ms", DELAI_R1, "--diagnostic", commande=main)
        l13s = r1[b][0]
        assert [l["document"] for l in l12s] == [l["document"] for l in l13s]
        for l12, l13 in zip(l12s, l13s):
            assert l12["protocole"] == "1.2"
            assert ecarts_avec_main(l12, l13) == [], (b, l13["document"], ecarts_avec_main(l12, l13))


@bout_en_bout
def test_un_calcul_complet_est_celui_de_main_aux_champs_nouveaux_pres(r1, tmp_path):
    """I-F27-2 : en calcul complet, mêmes codes, statuts, preuves, verdicts, exploitabilités et `ecartes` que main ; seuls s'ajoutent
    complet_diagnostic: true, necessaire_etat, interruption_diagnostique: null.
    Étape 0 de la V1 (24/12), seules exclusions ajoutées, pour les seuls codes appui_lexical_direct sur main (_sans_les_ecarts_de_l_etape_0) :
    requête non `compilee` : exploratoire ici, `usage.classe` et `usage.raison` ne sont pas comparés ; requête `compilee` : seul le texte de
    `usage.raison` change, par l'insertion de « définition compilée, » après « code complet, » (rien d'autre : la classe reste comparée)."""
    main = commande_de_main(tmp_path)
    l12s, _ = lot(tmp_path, "main_complet", DOCS, "--delai-ms", DELAI_R1, "--diagnostic", commande=main)
    for l12, l13 in zip(l12s, r1[300000][0]):
        assert l13["complet"] is True and l13["complet_diagnostic"] is True and l13["interruption_diagnostique"] is None
        codes13 = [_sans_champs_1_3(c) for c in l13["codes"]]
        assert len(l12["codes"]) == len(codes13), l13["document"]
        paires = [_sans_les_ecarts_de_l_etape_0(c12, c13) for c12, c13 in zip(l12["codes"], codes13)]
        assert [a for a, _ in paires] == [b for _, b in paires], l13["document"]
        assert l12["ecartes"] == l13["ecartes"] and l12["diagnostic"] == l13["diagnostic"]
        assert l12["complet"] is True and l12["interruption"] is None


def _sans_les_ecarts_de_l_etape_0(c12, c13):
    """La paire (code de main, code de la branche) sans les seuls écarts voulus de l'étape 0, si le code de main est appui_lexical_direct.
    Requête non `compilee` : le code de la branche doit être exploratoire ; `usage.classe` et `usage.raison` sont retirés des deux.
    Requête `compilee` : la raison de la branche doit être celle de main avec « définition compilée, » insérée après « code complet, »,
    exactement ; elle est alors retirée des deux. Toute autre paire est rendue telle quelle."""
    if c12["usage"]["classe"] != "appui_lexical_direct":
        return c12, c13
    c12, c13 = json.loads(json.dumps(c12)), json.loads(json.dumps(c13))
    if c12["compilation"]["statut"] != "compilee":
        assert c13["usage"]["classe"] == "exploratoire", (c13["notation"], c13["usage"])
        retires = ("classe", "raison")
    else:
        avant = "code complet, appui lexical mot_egal_type"
        assert c12["usage"]["raison"].count(avant) == 1, (c12["notation"], c12["usage"]["raison"])
        attendue = c12["usage"]["raison"].replace(avant, "code complet, définition compilée, appui lexical mot_egal_type")
        assert c13["usage"]["raison"] == attendue, (c13["notation"], c13["usage"]["raison"], attendue)
        retires = ("raison",)
    for c in (c12, c13):
        for champ in retires:
            del c["usage"][champ]
    return c12, c13


def _sans_champs_1_3(c):
    c = _sans_rangs_1_7(c)
    del c["complet_diagnostic"]
    del c["satisfaction"]["necessaire_etat"]
    return c


@bout_en_bout
def test_le_decouplage_est_observe_sur_le_balayage(r1):
    """Le balayage exerce-t-il le découplage ? Un document complet au sens décisionnel dont la Q_n d'un code est interrompue (complet vrai,
    complet_diagnostic faux) : alors tous ses codes écrits sont complets, ceux qui sont établis et sans hypothèse sont exploitables. Si aucun
    texte du balayage n'a ce cas, la propriété n'est pas exercée (saut, avec la raison : ces textes et ces budgets ne l'atteignent pas)."""
    cas = [l for k, v in r1.items() if k != "dossier" for l in v[0] if l["complet"] is True and l["complet_diagnostic"] is False]
    if not cas:
        pytest.skip("aucun document du balayage n'est complet au sens décisionnel avec une Q_n interrompue : le découplage n'est pas exercé "
                    "par ces textes et ces budgets (il l'est sur un index synthétique par tests/plunit/test_f27_decouplage.pl)")
    for l in cas:
        assert l["interruption"] is None and l["interruption_diagnostique"]["cause"] == "budget"
        assert all(c["complet"] is True for c in l["codes"])
        # SPEC § 7, A-1 : necessaires_interrompues vaut au moins le nombre de codes écrits dont la Q_n est interrompue (0 admis sinon)
        assert l["interruption_diagnostique"]["necessaires_interrompues"] >= sum(c["satisfaction"]["necessaire_etat"] == "interrompue" for c in l["codes"])


@bout_en_bout
def test_a1_une_ligne_en_erreur_est_false_et_null_et_conforme(tmp_path):
    """SPEC § 7, A-1 : une ligne en erreur : complet_diagnostic false, interruption_diagnostique null ; la ligne est conforme au validateur ;
    la ligne valide voisine n'est pas arrêtée (baseline du calcul complet : true / null)."""
    lignes = [{"texte": TEXTE_FR, "langue": "fr"},                       # id manquant
              {"id": "ok", "texte": TEXTE_FR, "langue": "fr"},
              {"id": "sanstexte", "langue": "fr"}]                         # texte absent
    sorties, manif = lot(tmp_path, "erreurs", lignes, "--delai-ms", DELAI_R1)
    assert len(sorties) == 3
    en_erreur = [l for l in sorties if l.get("erreur") is not None]
    assert len(en_erreur) == 2, sorties
    for l in en_erreur:
        assert l["complet_diagnostic"] is False and l["interruption_diagnostique"] is None, l
        assert invariants_1_3(l) == []
    assert valider_lignes(tmp_path, "erreurs", sorties) == [[] for _ in sorties]
    ok = [l for l in sorties if l.get("erreur") is None]
    assert len(ok) == 1 and ok[0]["document"] == "ok"
    assert ok[0]["complet_diagnostic"] is True and ok[0]["interruption_diagnostique"] is None and invariants_1_3(ok[0]) == []


@bout_en_bout
def test_a1_le_delai_d_une_milliseconde_ne_donne_jamais_une_completude_par_vacuite(r2):
    """SPEC § 7, A-1 : un document interrompu avant le moindre lot de nécessaires a complet_diagnostic false et interruption_diagnostique
    {cause, necessaires_interrompues} avec 0 admis (le régime R2, délai 1 ms, n'est pas déterministe : aucune ligne n'est exigée de ce cas ;
    les invariants valent pour toute ligne). Une ligne incomplète au sens décisionnel sans code écrit est exactement ce cas."""
    lignes, _ = r2[1]
    for l in lignes:
        assert invariants_1_3(l) == [], (l["document"], invariants_1_3(l))
        if l["complet"] is False and not l["codes"]:
            assert l["complet_diagnostic"] is False
            assert l["interruption_diagnostique"]["necessaires_interrompues"] == 0
            assert l["interruption_diagnostique"]["cause"] in ("delai", "budget")
            assert l["interruption"] is not None and l["ecartes"] is None
