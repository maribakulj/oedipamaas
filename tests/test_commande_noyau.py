"""De bout en bout, sur la vraie base : la commande publique sur le noyau et le protocole JSON/JSONL 1.1
(docs/INTEGRATION_NOYAU.md, version 0.2, §§ 2, 3 et 5 ; docs/NOYAU_0_4.md, § 7 pour la version 1.1).

Version 1.1 (NOYAU 0.4, tranche 1) : `protocole` "1.1" et `raisonneur` "noyau-0.4" ; `versions.k_mode` et `versions.langues` ;
hypothèses {nature, contenu} (fait, provenance, conditions pour une connaissance) ; `qualification.connaissances_non_attestees`
et `connaissances_contestees` en listes (null est réservé à noyau-0.3) ; `qualification.postulats` ; `diagnostic.preuves_avant_interruption` ;
choix du K (`--k`, `--k-convention`, `--k-essai`) ; vérification bornée (`non_verifie` après l'échéance). La ligne de base
« historique-t1t2 » est écrite en 1.1 aussi (k_mode et langues nuls). Les tests de ce fichier dépendent du moteur 0.4
(codage.pl sur verifier/6 et sur le K choisi) : tant qu'il n'est pas intégré, ils échouent à la fixture `sorties`.

Les valeurs attendues viennent de la spécification, jamais de la sortie du moteur :
  - § 3, « La sortie » : protocole "1.1", `document`, `raisonneur` "noyau-0.4", `qualification` obligatoire (E9),
    `complet` par document et par code (E5), liste unique `codes` (E1), réfutations dans `ecartes` (E2), `diagnostic`
    seulement si l'option le demande (E4) ;
  - § 3, « Les quatre dimensions » : `satisfaction`, `compilation`, `qualification`, `exploitabilite` ;
  - § 3, « Les raisons de non-établissement » : huit raisons fournies par le noyau (`disponible: true`, avec un `detail`),
    quatre non fournies (`modalite`, `alternative`, `portee`, `ambigu`, `disponible: false`) ; aucune raison inventée ;
  - § 3, « Les coûts, par phase » : `couts_ms` ;
  - § 3, « Les deux chemins » : `--raisonneur historique-t1t2` ; § 5 : le validateur accepte toutes les sorties, la
    baseline historique produit exactement l'ancienne sortie, enveloppée dans le protocole.

Le validateur est celui du module Prolog `oedipamaas/socle/protocole.pl` : protocole:valider_sortie(+Dict, -Erreurs),
Erreurs vide ou une liste de erreur(Champ, Message) (§ 3, « La forme fait foi »). La graine du générateur de lots n'intervient pas ici : les textes sont fixes (inventés pour ce
test) ; le test est déterministe.

Demande swipl, la base compilée (OEDIPAMAAS_BASE : dossier d'iconclass.qlf et wordnet.qlf) et UDPipe (OEDIPAMAAS_UDPIPE,
OEDIPAMAAS_MODELES) ; sinon il est sauté, comme les tests plunit de bout en bout. Le coût est de l'ordre de la minute :
un lot par chemin, lancé une fois pour tout le module."""
import json
import os
import re
import shutil
import subprocess
import tarfile
import io
import time
from pathlib import Path

import pytest

RACINE = Path(__file__).resolve().parents[1]
COMMANDE = RACINE / "oedipamaas" / "socle" / "commande.pl"
PROTOCOLE_PL = RACINE / "oedipamaas" / "socle" / "protocole.pl"
# le dernier commit avant l'étape 2 : l'ancienne commande, la référence de « la baseline produit exactement l'ancienne
# sortie » (§ 5)
COMMIT_ANCIENNE_COMMANDE = "eb3bacb"

BASE = os.environ.get("OEDIPAMAAS_BASE", "")
UDPIPE = os.environ.get("OEDIPAMAAS_UDPIPE", "")
MODELES = os.environ.get("OEDIPAMAAS_MODELES", "")

pytestmark = [
    pytest.mark.skipif(shutil.which("swipl") is None, reason="swipl absent"),
    pytest.mark.skipif(not (BASE and (Path(BASE) / "iconclass.qlf").exists() and (Path(BASE) / "wordnet.qlf").exists()),
                       reason="OEDIPAMAAS_BASE absent ou sans iconclass.qlf / wordnet.qlf (base compilée)"),
    pytest.mark.skipif(not (UDPIPE and os.access(UDPIPE, os.X_OK)),
                       reason="OEDIPAMAAS_UDPIPE absent ou non exécutable (UDPipe)"),
    pytest.mark.skipif(not (MODELES and Path(MODELES).is_dir()), reason="OEDIPAMAAS_MODELES absent (modèles UDPipe)"),
]

ENV = {**os.environ, "LANG": "C.UTF-8", "LC_ALL": "C.UTF-8"}

# des textes inventés pour ce test
TEXTE_FR = "Un vieillard lit près d'un lion couché, avec un crâne posé sur la table."
TEXTE_EN = "A hermit prays beside a sleeping lion and a skull on a table."
TEXTE_DIAG = "Un cavalier traverse un pont de pierre au-dessus d'une rivière."

PHASES_PAR_DOCUMENT = ["lecture", "compilation", "indexation", "raisonnement", "verification"]
DIMENSIONS = ["satisfaction", "compilation", "qualification", "exploitabilite"]
PHASES_INTERRUPTION = {"lecture", "compilation", "satisfaction", "verification", "traduction"}
CODES_ERREUR_ENTREE = {"id_manquant", "id_invalide", "texte_absent", "champ_invalide", "protocole_inconnu", "ligne_illisible"}
CODES_ERREUR_TRAITEMENT = {"analyse_impossible", "assertions_invalides", "delai_depasse", "erreur_historique",
                           "erreur_interne", "sortie_non_conforme"}
RAISONS_FOURNIES = {"sans_suffisante", "appui_manquant", "hypothese_requise", "contradiction", "non_certifiable",
                    "refutation_locale", "budget_interrompu", "compilation_partielle"}
RAISONS_NON_FOURNIES = {"modalite", "alternative", "portee", "ambigu"}


# --- l'exécution --------------------------------------------------------------------------------------------------

def lancer(args, cwd=RACINE, timeout=900):
    t0 = time.perf_counter()
    r = subprocess.run(["swipl", str(COMMANDE), *args], capture_output=True, text=True, cwd=cwd, env=ENV,
                       timeout=timeout)
    r.duree = time.perf_counter() - t0          # le temps réel du processus, en secondes
    return r


def ecrire_entree(chemin, lignes):
    chemin.write_text("".join((l if isinstance(l, str) else json.dumps(l, ensure_ascii=False)) + "\n" for l in lignes),
                      encoding="utf-8")


def lot(dossier, nom, lignes, *options, timeout=900):
    """Lance la commande sur un lot ; rend (processus, lignes de sortie, manifeste ou None)."""
    entree, sortie = dossier / f"{nom}.entree.jsonl", dossier / f"{nom}.sortie.jsonl"
    ecrire_entree(entree, lignes)
    p = lancer(["--base", BASE, "--entree", str(entree), "--sortie", str(sortie), *options], timeout=timeout)
    sorties = []
    if sortie.exists():
        sorties = [json.loads(l) for l in sortie.read_text(encoding="utf-8").splitlines() if l.strip()]
    manif = sortie.with_suffix(".manifeste.json")   # SORTIE sans extension + ".manifeste.json" (ancienne commande, § 2)
    return p, sorties, (json.loads(manif.read_text(encoding="utf-8")) if manif.exists() else None)


def valider_lignes(dossier, nom, lignes):
    """Le validateur Prolog (protocole.pl) sur des lignes de sortie : rend, pour chacune, la liste de ses erreurs
    (vide : la ligne est conforme), chaque erreur écrite erreur(Champ, Message)."""
    entree, resultat = dossier / f"{nom}.valider.jsonl", dossier / f"{nom}.valider.json"
    ecrire_entree(entree, lignes)
    but = (f"use_module('{PROTOCOLE_PL}'), use_module(library(json)), "
           f"open('{entree}', read, S, [encoding(utf8)]), "
           f"findall(Es, ( repeat, read_line_to_string(S, L), ( L == end_of_file -> !, fail ; L == \"\" -> fail ; true ), "
           f"atom_json_dict(L, D, []), protocole:valider_sortie(D, E0), maplist([X, Y]>>term_string(Y, X), E0, Es) ), R), "
           f"open('{resultat}', write, O, [encoding(utf8)]), json_write_dict(O, R), close(O)")
    p = subprocess.run(["swipl", "-g", but, "-t", "halt"], capture_output=True, text=True, env=ENV, cwd=RACINE)
    assert resultat.exists(), "le validateur n'a rien rendu :\n" + p.stdout + p.stderr
    return json.loads(resultat.read_text(encoding="utf-8"))


def ancienne_commande(dossier):
    """L'ancienne commande (avant l'étape 2), extraite du dépôt sans le modifier : git archive vers un dossier.
    Commit absent : échec, jamais un saut."""
    r = subprocess.run(["git", "-C", str(RACINE), "archive", COMMIT_ANCIENNE_COMMANDE, "oedipamaas"],
                       capture_output=True)
    if r.returncode != 0:
        pytest.fail("le commit de référence " + COMMIT_ANCIENNE_COMMANDE + " est absent de ce clone "
                    "(clone superficiel ?) : récupérez-le avec `git fetch --unshallow` ou "
                    "`git fetch origin " + COMMIT_ANCIENNE_COMMANDE + "`. Sortie de git : "
                    + r.stderr.decode(errors="replace"))
    dest = dossier / "ancienne"
    dest.mkdir()
    with tarfile.open(fileobj=io.BytesIO(r.stdout)) as t:
        t.extractall(dest, filter="data") if hasattr(tarfile, "data_filter") else t.extractall(dest)
    return dest


# --- le lot de référence, lancé une fois --------------------------------------------------------------------------

DOC_FR = {"id": "fr1", "texte": TEXTE_FR, "langue": "fr"}
DOC_EN = {"id": "en1", "texte": TEXTE_EN, "langue": "en"}
DOC_DIAG = {"id": "diag", "texte": TEXTE_DIAG, "langue": "fr", "options": {"diagnostic": True}}
DOC_ENTIER = {"id": 7, "texte": TEXTE_EN, "langue": "en", "protocole": "1.0", "genre": "cartel"}


@pytest.fixture(scope="module")
def sorties(tmp_path_factory):
    d = tmp_path_factory.mktemp("noyau")
    base = [DOC_FR, DOC_EN, DOC_DIAG, DOC_ENTIER]
    r = {"dossier": d}
    r["noyau"] = lot(d, "noyau", base)
    r["noyau2"] = lot(d, "noyau2", base)
    r["historique"] = lot(d, "historique", [DOC_FR, DOC_EN], "--raisonneur", "historique-t1t2")
    r["budget"] = lot(d, "budget", [DOC_FR, DOC_EN], "--budget", "1")
    r["budget_defaut"] = lot(d, "budget_defaut", [DOC_FR, DOC_EN])
    for nom in ("noyau", "noyau2", "historique", "budget", "budget_defaut"):
        p, lignes, _ = r[nom]
        assert p.returncode == 0, f"{nom} : code {p.returncode}\n{p.stdout}\n{p.stderr}"
        assert lignes, f"{nom} : aucune ligne de sortie\n{p.stdout}\n{p.stderr}"
    return r


def doc(sorties, nom, i):
    return sorties[nom][1][i]


def codes_de(sorties, nom="noyau"):
    return [(l["document"], c) for l in sorties[nom][1] for c in l.get("codes", [])]


# § 3, « La forme fait foi » : `statut` est dans `satisfaction`, `exploitable` dans `exploitabilite`, jamais au niveau du
# code.
def statut(code):
    assert "statut" not in code, ("`statut` au niveau du code", code["notation"])
    return code["satisfaction"]["statut"]


def exploitable(code):
    assert "exploitable" not in code, ("`exploitable` au niveau du code", code["notation"])
    return code["exploitabilite"]["exploitable"]


# --- le protocole, accepté par le validateur ---------------------------------------------------------------------

@pytest.mark.parametrize("nom", ["noyau", "historique", "budget", "budget_defaut"])
def test_toute_sortie_est_conforme_au_validateur(sorties, nom):
    """§ 5 : « le validateur de schéma accepte toutes les sorties » (français, anglais, identifiant entier, deux
    raisonneurs, document interrompu)."""
    lignes = sorties[nom][1]
    erreurs = valider_lignes(sorties["dossier"], nom, lignes)
    assert len(erreurs) == len(lignes)
    assert erreurs == [[] for _ in lignes], erreurs


def test_la_sortie_suit_l_ordre_de_l_entree_et_porte_le_protocole(sorties):
    """§ 3 : « une ligne JSON par document, dans l'ordre de l'entrée » ; `protocole` vaut "1.11" (hypothèse de même sens ; la 1.10 : identité des entités et catégories ; la 1.9 : la politique et les témoins ; la 1.8 : deux modes ; la 1.7 : deux rangs ; la 1.6 : étape 0 de la V1 ; la 1.5 : D0-b ; la 1.4 : D0, A1 V1 ; la 1.3 : F-27, la complétude décisionnelle et diagnostique ; USAGES_SORTIE § 4, NOYAU 0.4, § 7), quelle que soit
    la version déclarée par la ligne d'entrée (DOC_ENTIER déclare "1.0", que la commande accepte)."""
    lignes = sorties["noyau"][1]
    assert [l["document"] for l in lignes] == ["fr1", "en1", "diag", 7] or \
           [l["document"] for l in lignes] == ["fr1", "en1", "diag", "7"], [l.get("document") for l in lignes]
    assert all(l["protocole"] == "1.11" for l in lignes)
    assert all(l["erreur"] is None for l in lignes), [l["erreur"] for l in lignes]


def test_pas_d_ancienne_forme_dans_le_protocole(sorties):
    """E1, E2 : plus de listes `etablis` ni `contredits` dans la sortie du noyau ; une liste unique `codes`."""
    for l in sorties["noyau"][1]:
        for ancien in ("etablis", "contredits", "historique"):
            assert ancien not in l, (l["document"], ancien)
        assert isinstance(l["codes"], list) and isinstance(l["ecartes"], list)


# --- le raisonneur et la qualification (E9) -----------------------------------------------------------------------

def test_raisonneur_noyau_et_qualification(sorties):
    """§ 3, « Les deux chemins » : le noyau est la voie par défaut, `"raisonneur": "noyau-0.4"` (NOYAU 0.4, § 7) ; E9 :
    `qualification` obligatoire, le noyau n'étant pas qualifié pour la production."""
    for l in sorties["noyau"][1]:
        assert l["raisonneur"] == "noyau-0.4"
        assert isinstance(l["qualification"], str) and l["qualification"].strip()
        assert "non qualifié pour la production" in l["qualification"], l["qualification"]
        # 5e précision : « `qualification` signale la limite de `ecartes` du noyau »
        assert re.search(r"[eé]cartes", l["qualification"]), l["qualification"]


def test_le_noyau_n_affirme_aucune_famille_justifiee(sorties):
    """§ 3 (deuxième précision) : le noyau 0.3 met `qualification.famille_justifiee` à faux partout."""
    tous = codes_de(sorties)
    assert tous, "aucun code dans le lot : la propriété n'est pas exercée"
    assert [c["notation"] for _, c in tous if c["qualification"].get("famille_justifiee") is not False] == []


def test_le_noyau_ne_rend_aucun_etabli(sorties):
    """§ 1, point 5 : « le noyau ne rend aucun `etabli` aujourd'hui » ; I3 : établi ⇒ famille justifiée, et la
    qualification dit « aucune famille justifiée »."""
    tous = codes_de(sorties)
    assert tous, "aucun code dans le lot : la propriété n'est pas exercée"
    assert [c["notation"] for _, c in tous if statut(c) == "etabli"] == []


def test_versions_et_reglages(sorties):
    """§ 3 (E10) : `versions.reglages` porte les réglages qui changent la sortie, dont `refonte`."""
    for l in sorties["noyau"][1]:
        v = l["versions"]
        for k in ("moteur", "noyau", "regles", "base", "k", "analyseur", "reglages", "k_mode", "langues"):
            assert k in v, (k, v)
        for k in ("refonte", "genre_par_defaut", "surete", "budget", "delai_ms", "garde_ms"):
            assert k in v["reglages"], (k, v["reglages"])
        # 4e précision : « delai_ms vaut 30 000 et le budget 300 000 appuis par requête » ; garde = 2 delai_ms + 5 000
        r = v["reglages"]
        assert r["budget"] == 300000 and r["delai_ms"] == 30000 and r["garde_ms"] == 65000, r
        # 5e précision : `versions.reglages` déclare le délai doux : transmis au noyau (échéance de satisfaire_lot/5), non
        # plus par l'enveloppe `enveloppe_resoudre_une` (historique)
        assert r["delai_doux"] == "noyau", r
    # la baseline n'a pas de délai doux : son délai est une interruption dure
    for l in sorties["historique"][1]:
        assert l["versions"]["reglages"]["delai_doux"] == "aucun", l["versions"]["reglages"]


# --- les quatre dimensions ----------------------------------------------------------------------------------------

def test_quatre_dimensions_presentes_et_distinctes(sorties):
    """§ 3, « Les quatre dimensions d'un code, qui ne se confondent jamais »."""
    tous = codes_de(sorties)
    assert tous, "aucun code dans le lot : la propriété n'est pas exercée"
    for d, c in tous:
        for dim in DIMENSIONS:
            assert dim in c and c[dim] is not None, (d, c.get("notation"), "dimension absente", dim)
        valeurs = [json.dumps(c[dim], sort_keys=True) for dim in DIMENSIONS]
        assert len(set(valeurs)) == len(DIMENSIONS), (d, c["notation"], "dimensions confondues", valeurs)
        assert isinstance(statut(c), str) and statut(c), (d, c["notation"])
        assert isinstance(exploitable(c), bool)
        e = c["exploitabilite"]
        assert isinstance(e, dict) and "raison" in e, (d, c["notation"], e)
        assert isinstance(c["compilation"], dict) and c["compilation"]["statut"] in \
            {"compilee", "partielle", "non_prise_en_charge"}, (d, c["notation"], c["compilation"])
        assert set(c["qualification"]) >= {"k", "famille_justifiee", "connaissances_non_attestees", "connaissances_contestees"}, \
            (d, c["notation"], c["qualification"])


def test_les_preuves_separent_derivation_et_certification(sorties):
    """§ 3 : « pour chaque preuve, la valeur de Belnap, `derivation` (D⁺ et D⁻) et `certification` (C⁺ et C⁻),
    séparées » ; les preuves sont dans `satisfaction.preuves` (forme de l'exemple de § 3)."""
    avec_preuve = [(d, c) for d, c in codes_de(sorties) if c["satisfaction"].get("preuves")]
    if not avec_preuve:
        pytest.skip("aucun code avec preuve dans le lot : la propriété n'est pas exercée")
    for d, c in avec_preuve:
        for p in c["satisfaction"]["preuves"]:
            assert set(p) >= {"referents", "belnap", "derivation", "certification", "terme"}, (d, c["notation"], p)
            for dim in ("derivation", "certification"):
                assert set(p[dim]) == {"positive", "negative"} and all(isinstance(v, bool) for v in p[dim].values()), \
                    (d, c["notation"], dim, p[dim])
            assert "preuves" not in c, ("`preuves` au niveau du code", d, c["notation"])


# --- l'exploitabilité (E3) ----------------------------------------------------------------------------------------

def test_un_conditionnel_n_est_pas_exploitable(sorties):
    """E3 : `conditionnel` est émis avec `exploitable: false`."""
    tous = [(d, c) for nom in ("noyau", "budget") for d, c in codes_de(sorties, nom)]
    cond = [(d, c) for d, c in tous if statut(c) == "conditionnel"]
    if not cond:
        pytest.skip("aucun code conditionnel dans le lot : la propriété n'est pas exercée par ces textes")
    assert [(d, c["notation"]) for d, c in cond if exploitable(c)] == []


def test_un_document_incomplet_n_a_aucun_code_exploitable(sorties):
    """§ 3 (exploitabilité) : « un document incomplet [n'est] jamais exploitable automatiquement »."""
    incomplets = [l for nom in sorties if nom != "dossier" for l in sorties[nom][1] if l.get("complet") is False]
    assert incomplets, "aucun document incomplet : voir test_budget_tres_petit"
    for l in incomplets:
        assert [c["notation"] for c in l.get("codes", []) if exploitable(c)] == [], l["document"]


def test_aucun_code_exploitable_avec_le_noyau_0_3(sorties):
    """§ 3 (deuxième précision) : un code n'est exploitable que s'il est `etabli`, complet et `compilee` ; le noyau 0.3 ne
    rend aucun `etabli` : aucun code n'est exploitable (c'est attendu)."""
    for nom in ("noyau", "budget_defaut", "budget"):
        for l in sorties[nom][1]:
            for c in l["codes"]:
                assert exploitable(c) is False, (nom, l["document"], c["notation"])


# --- les raisons de non-établissement -----------------------------------------------------------------------------

def test_raisons_non_etablissement_schema(sorties):
    """§ 3 : une liste par code ; une raison fournie a `disponible: true` ; une raison non fournie
    (`modalite`, `alternative`, `portee`, `ambigu`) a `disponible: false` ; aucune autre raison."""
    tous = codes_de(sorties)
    assert tous
    for d, c in tous:
        assert isinstance(c.get("raisons_non_etablissement"), list), (d, c["notation"])
        for r in c["raisons_non_etablissement"]:
            assert set(r) >= {"code", "disponible", "detail"}, (d, c["notation"], r)
            assert isinstance(r["disponible"], bool), r
            assert r["code"] in RAISONS_FOURNIES | RAISONS_NON_FOURNIES, ("raison inventée", d, c["notation"], r)
            assert r["disponible"] == (r["code"] in RAISONS_FOURNIES), ("disponibilité fausse", d, c["notation"], r)


def test_raisons_exigees_par_la_coherence(sorties):
    """§ 3 (deuxième précision) : tout code non établi porte les quatre raisons de T1/T2 avec `disponible: false` ; un code
    `complet: false` porte `budget_interrompu` ; un code `conditionnel` porte `hypothese_requise` ; un document dont
    un code est incomplet est incomplet."""
    tous = [(nom, l, c) for nom in ("noyau", "budget", "budget_defaut") for l in sorties[nom][1] for c in l["codes"]]
    assert tous
    for nom, l, c in tous:
        raisons = {r["code"]: r for r in c["raisons_non_etablissement"]}
        if statut(c) != "etabli":
            for t in RAISONS_NON_FOURNIES:
                assert t in raisons and raisons[t]["disponible"] is False, (nom, l["document"], c["notation"], t)
        if c["complet"] is False:
            assert "budget_interrompu" in raisons and l["complet"] is False, (nom, l["document"], c["notation"])
        if statut(c) == "conditionnel":
            assert "hypothese_requise" in raisons, (nom, l["document"], c["notation"])


def test_toute_raison_disponible_a_un_detail_du_noyau(sorties):
    """§ 3 : « aucune raison n'est reconstruite » ; chaque raison que le noyau fournit est restituée avec son détail."""
    nb_dispo = 0
    for d, c in codes_de(sorties):
        for r in c.get("raisons_non_etablissement", []):
            if r["disponible"] is True:
                nb_dispo += 1
                assert r["detail"] is not None, (d, c["notation"], r)
                if r["code"] == "appui_manquant":
                    assert r["detail"]["atomes"] and all(isinstance(a, str) and a for a in r["detail"]["atomes"]), r
                if r["code"] == "hypothese_requise":
                    # `detail.hypotheses` (exemple de § 3) : celles du code, ni plus ni moins ; chacune est soit une
                    # chaîne qui contient le contenu d'une hypothèse du code, soit un objet {nature, contenu} du code
                    vues = r["detail"]["hypotheses"]
                    assert vues, ("hypothese_requise sans hypothèse", d, c["notation"], r)
                    contenus = [h["contenu"] for h in c["hypotheses"]]
                    paires = {(h["nature"], h["contenu"]) for h in c["hypotheses"]}
                    for h in vues:
                        if isinstance(h, dict):
                            assert (h["nature"], h["contenu"]) in paires, ("hypothèse inventée", d, c["notation"], r)
                        else:
                            assert any(x in h for x in contenus), ("hypothèse inventée", d, c["notation"], r)
            else:
                assert isinstance(r["detail"], str) and r["detail"].strip(), (d, c["notation"], r)
    if not nb_dispo:
        pytest.skip("aucune raison disponible dans le lot : la propriété n'est pas exercée par ces textes")


def test_un_conditionnel_porte_ses_hypotheses(sorties):
    """§ 3 : `hypothese_requise` restitue la nature et le contenu des hypothèses ; un conditionnel dépend d'hypothèses."""
    cond = [(d, c) for d, c in codes_de(sorties) if statut(c) == "conditionnel"]
    if not cond:
        pytest.skip("aucun code conditionnel dans le lot : la propriété n'est pas exercée par ces textes")
    for d, c in cond:
        assert c["hypotheses"], (d, c["notation"])
        for h in c["hypotheses"]:
            assert "nature" in h and "contenu" in h, h


# --- les coûts (§ 3) ----------------------------------------------------------------------------------------------

def test_couts_ms_par_phase(sorties):
    """§ 3, « La forme fait foi » : `couts_ms` donne les cinq phases du document ; `chargement` n'est que dans le
    manifeste du lot (une fois par processus)."""
    p, lignes, manif = sorties["noyau"]
    for l in lignes:
        c = l["couts_ms"]
        assert set(c) == set(PHASES_PAR_DOCUMENT), (l["document"], c)
        for ph in PHASES_PAR_DOCUMENT:
            assert isinstance(c[ph], (int, float)) and not isinstance(c[ph], bool) and c[ph] >= 0, (ph, c)
    assert manif is not None
    charg = (manif.get("couts_ms") or {}).get("chargement")
    assert isinstance(charg, (int, float)) and not isinstance(charg, bool) and charg >= 0, \
        ("chargement absent du manifeste", manif)


def test_manifeste_agrege_les_couts(sorties):
    """§ 3 : les coûts « en agrégat dans le manifeste du lot »."""
    _, lignes, manif = sorties["noyau"]
    assert manif is not None and isinstance(manif.get("couts_ms"), dict), manif
    for ph in PHASES_PAR_DOCUMENT:
        assert ph in manif["couts_ms"], (ph, manif["couts_ms"])


# --- les ecartes (E2) ---------------------------------------------------------------------------------------------

def test_ecartes_ont_une_portee_et_des_fondements(sorties):
    """E2 : les réfutations sont dans `ecartes`, avec leur portée (la substitution) et leurs fondements."""
    for nom in ("noyau", "budget_defaut"):
        for l in sorties[nom][1]:
            for e in l["ecartes"]:
                assert e.get("portee") == "substitution", (l["document"], e)
                assert "notation" in e and isinstance(e.get("referents"), dict) and e.get("fondements"), e


# --- E4 : le diagnostic -------------------------------------------------------------------------------------------

def test_diagnostic_seulement_sur_demande(sorties):
    """E4 : `sans_suffisante` ne figure que dans `diagnostic`, et seulement si l'option le demande."""
    par_id = {l["document"]: l for l in sorties["noyau"][1]}
    assert isinstance(par_id["diag"].get("diagnostic"), dict)
    assert isinstance(par_id["diag"]["diagnostic"].get("sans_suffisante"), list)
    # NOYAU 0.4, Q3 : un document complet n'a rien interrompu : `preuves_avant_interruption` vaut [] (null : indisponible,
    # réservé à un document interrompu dont le moteur ne les expose pas)
    assert par_id["diag"]["complet"] is True, par_id["diag"]["interruption"]
    assert par_id["diag"]["diagnostic"]["preuves_avant_interruption"] == [], par_id["diag"]["diagnostic"]
    for i in ("fr1", "en1"):
        assert par_id[i].get("diagnostic") is None, (i, par_id[i].get("diagnostic"))


def test_sans_suffisante_n_est_pas_un_candidat(sorties):
    """E4 : les `sans_suffisante` du diagnostic « ne sont pas des candidats » : aucune de ces notations n'est un code."""
    d = {l["document"]: l for l in sorties["noyau"][1]}["diag"]
    notations = {c["notation"] for c in d["codes"]}
    for s in d["diagnostic"]["sans_suffisante"]:
        n = s["notation"] if isinstance(s, dict) else s
        assert n not in notations, n


# --- la baseline historique ---------------------------------------------------------------------------------------

def test_historique_est_une_baseline_identifiee(sorties):
    """§ 2 et § 3 : `--raisonneur historique-t1t2` donne `"raisonneur": "historique-t1t2"` et `"qualification":
    "baseline historique"`, avec les trois listes dans `historique`, sans mélange avec `codes`."""
    for l in sorties["historique"][1]:
        assert l["raisonneur"] == "historique-t1t2"
        # 5e précision : « ce défaut est déclaré dans `qualification` de la baseline » (elle avale l'interruption à un endroit
        # localisé) : la qualification commence par « baseline historique » et dit ce défaut
        assert l["qualification"].startswith("baseline historique"), l["qualification"]
        assert "interruption" in l["qualification"].lower() or "délai" in l["qualification"].lower(), l["qualification"]
        assert l["protocole"] == "1.11"
        # NOYAU 0.4, § 7 : la baseline n'a ni K ni langue de requête : `k_mode` et `langues` sont nuls
        assert l["versions"]["k_mode"] is None and l["versions"]["langues"] is None, l["versions"]
        assert set(l["historique"]) >= {"etablis", "candidats", "contredits"}, l["historique"]
        anciens = {x["code"] for k in ("etablis", "candidats", "contredits") for x in l["historique"][k]}
        assert {c["notation"] for c in l.get("codes", [])}.isdisjoint(anciens), l["document"]


def test_le_noyau_n_est_pas_la_baseline(sorties):
    """Négatif : le chemin par défaut n'est pas la baseline."""
    for l in sorties["noyau"][1]:
        assert l["raisonneur"] != "historique-t1t2" and l["qualification"] != "baseline historique"


def test_la_baseline_produit_exactement_l_ancienne_sortie(sorties):
    """§ 5 : « la baseline historique produit exactement l'ancienne sortie, enveloppée dans le protocole » : les trois
    listes égalent celles de l'ancienne commande (commit avant l'étape 2), sur les mêmes textes."""
    d = sorties["dossier"]
    dest = ancienne_commande(d)
    entree, sortie = d / "ancienne.entree.jsonl", d / "ancienne.sortie.jsonl"
    ecrire_entree(entree, [DOC_FR, DOC_EN])
    p = subprocess.run(["swipl", str(dest / "oedipamaas" / "socle" / "commande.pl"), "--base", BASE, "--entree",
                        str(entree), "--sortie", str(sortie)], capture_output=True, text=True, env=ENV, cwd=dest)
    assert p.returncode == 0, p.stdout + p.stderr
    anciennes = [json.loads(l) for l in sortie.read_text(encoding="utf-8").splitlines() if l.strip()]
    nouvelles = sorties["historique"][1]
    assert [a["document"] for a in anciennes] == [n["document"] for n in nouvelles]
    for a, n in zip(anciennes, nouvelles):
        for k in ("etablis", "candidats", "contredits"):
            assert n["historique"][k] == a[k], (a["document"], k)


# --- le budget (E5) -----------------------------------------------------------------------------------------------

def test_budget_tres_petit_donne_un_document_incomplet(sorties):
    """E5 : « un document interrompu n'est jamais présenté comme complet » ; un budget de 1 interrompt. Le réglage
    est dans `versions.reglages` (E10 : tout réglage qui change la sortie)."""
    for l in sorties["budget"][1]:
        assert l["versions"]["reglages"]["budget"] == 1, l["versions"]["reglages"]
        assert l["erreur"] is None, l["erreur"]
        assert l["complet"] is False, (l["document"], l["complet"])
        # 4e précision : le document dit pourquoi il est incomplet, et garde ses codes avec leur propre `complet`
        assert l["interruption"]["cause"] == "budget" and l["interruption"]["phase"] in PHASES_INTERRUPTION, l["interruption"]
        # Au sens décisionnel (protocole 1.3, F-27) : `complet` d'un code dit seulement que sa suffisante et la vérification de ses
        # preuves sont allées au bout ; la nécessaire a son propre calcul (`necessaire_etat`, `complet_diagnostic`). Un code dont la
        # suffisante finit sous le budget 1 et dont la nécessaire est interrompue est donc COMPLET : « aucun code complet sous
        # budget 1 » n'est plus garanti (il ne tenait que par le couplage de 1.2). Ce qui reste garanti : `complet` est un booléen,
        # un code de statut `incomplet` n'est jamais complet, et aucun code n'est exploitable (le document est incomplet).
        assert all(isinstance(c.get("complet"), bool) for c in l["codes"]), (l["document"], [c["notation"] for c in l["codes"]])
        assert all(c["complet"] is False for c in l["codes"] if c["satisfaction"]["statut"] == "incomplet"), (
            l["document"], [c["notation"] for c in l["codes"]])
        assert all(not exploitable(c) for c in l["codes"])


def test_sans_budget_explicite_le_document_est_complet(sorties):
    """Négatif du précédent : les mêmes textes, avec le budget par défaut, ne sont pas interrompus."""
    for l in sorties["budget_defaut"][1]:
        assert l["complet"] is True, (l["document"], l["complet"])
        assert l["interruption"] is None, l["interruption"]


def test_budget_dans_les_options_de_la_ligne(sorties, tmp_path):
    """§ 3 (entrée) : `options.budget` vaut l'option de la commande."""
    p, lignes, _ = lot(tmp_path, "opt_budget", [{**DOC_FR, "options": {"budget": 1}}])
    assert p.returncode == 0, p.stdout + p.stderr
    assert lignes[0]["complet"] is False


# --- le déterminisme ----------------------------------------------------------------------------------------------

def test_deux_passages_donnent_les_memes_codes(sorties):
    a, b = sorties["noyau"][1], sorties["noyau2"][1]
    assert [l["document"] for l in a] == [l["document"] for l in b]
    for x, y in zip(a, b):
        for k in ("codes", "ecartes", "complet", "raisonneur", "qualification", "diagnostic"):
            assert x.get(k) == y.get(k), (x["document"], k)


def test_les_textes_donnent_des_codes_differents(sorties):
    """Négatif du déterminisme : deux textes différents ne donnent pas la même sortie (une sortie constante serait
    déterministe aussi)."""
    par_id = {l["document"]: l for l in sorties["noyau"][1]}
    assert par_id["fr1"]["codes"] != par_id["diag"]["codes"]


# --- la commande : options -----------------------------------------------------------------------------------------

def test_option_inconnue_donne_le_code_2():
    p = lancer(["--base", BASE, "--texte", "x", "--inconnue", "1"])
    assert p.returncode == 2, (p.returncode, p.stdout, p.stderr)
    # § 1, défaut 9 : « une option inconnue lève une exception brute » ; une trace de but non rattrapé en est une
    for brut in ("Unhandled exception", "Unknown message", "user:main", "[Thread main]", "raised exception"):
        assert brut not in p.stderr, (brut, p.stderr)



# ======================================================================================================================
# 3e et 4e précisions de § 3 (revue de sûreté, revue de code)
# ======================================================================================================================

# un texte long, inventé : 15 phrases variées répétées jusqu'à plus de 5 000 caractères (le noyau ne finit pas un tel
# texte en vingt minutes, d'après la revue de code ; la garde doit donc le couper)
PHRASES_LONGUES = [
    "Un vieux pêcheur répare son filet sur la grève, près d'une barque renversée.",
    "Deux enfants lancent des cailloux dans le ruisseau, sous un pont de bois.",
    "Une femme en robe rouge porte une cruche d'eau vers le village endormi.",
    "Un cheval blanc broute l'herbe haute devant une ferme aux volets bleus.",
    "Le marchand de poissons crie son prix au milieu de la foule du marché.",
    "Un chien noir dort au pied d'un grand chêne, à côté d'un panier de pommes.",
    "Trois moines traversent le cloître en silence, un livre sous le bras.",
    "Une jeune fille cueille des fleurs dans le jardin, un chapeau de paille sur la tête.",
    "Un soldat fatigué s'appuie sur sa lance près d'une tour en ruine.",
    "Le forgeron frappe le fer rouge sur son enclume, entouré d'étincelles.",
    "Des oiseaux s'envolent d'un champ de blé au-dessus d'une charrette abandonnée.",
    "Un vieillard lit un grand livre à la lueur d'une bougie, près d'un crâne.",
    "Une barque traverse le lac au lever du jour, dans la brume légère.",
    "Un cavalier en armure descend la colline, son manteau agité par le vent.",
    "Une paysanne trait sa vache dans l'étable, sous le regard d'un chat roux.",
]


def texte_long(n=5200):
    t = ""
    while len(t) < n:
        t += " ".join(PHRASES_LONGUES) + " "
    return t.strip()


def sans_couts(l):
    return {k: v for k, v in l.items() if k != "couts_ms"}


@pytest.fixture(scope="module")
def fautives(tmp_path_factory):
    """Un lot d'entrées fautives et de lignes vides, sans document valide : ni UDPipe ni chargement n'y servent."""
    d = tmp_path_factory.mktemp("fautives")
    lignes = [
        {"id": "ok-vide-1", "texte": "x", "langue": "de"},                       # 1 champ_invalide / langue
        "",                                                                      # vide
        {"texte": "Un lion.", "langue": "fr"},                                   # 2 id_manquant
        {"id": "", "texte": "Un lion.", "langue": "fr"},                         # 3 id_invalide (4e précision)
        "   ",                                                                   # vide
        {"id": "g", "texte": "Un lion.", "genre": "bizarre"},                    # 4 champ_invalide / genre
        {"id": "o1", "texte": "Un lion.", "options": {"budget": 0}},             # 5 champ_invalide / options.budget
        {"id": "o2", "texte": "Un lion.", "options": {"delai_ms": -3}},          # 6 champ_invalide / options.delai_ms
        {"id": "o3", "texte": "Un lion.", "options": {"zzz": 1}},                # 7 champ_invalide / options.zzz
        {"id": "p", "texte": "Un lion.", "protocole": "2.0"},                    # 8 protocole_inconnu
        {"id": "t"},                                                             # 9 texte_absent
        "pas du json",                                                           # 10 ligne_illisible
        "\t",                                                                    # vide
        {"id": {"a": 1}, "texte": "Un lion."},                                   # 11 id_invalide
    ]
    attendu = [("champ_invalide", "langue"), ("id_manquant", "id"), ("id_invalide", "id"),
               ("champ_invalide", "genre"), ("champ_invalide", "options.budget"),
               ("champ_invalide", "options.delai_ms"), ("champ_invalide", "options.zzz"),
               ("protocole_inconnu", "protocole"), ("texte_absent", "texte"), ("ligne_illisible", None),
               ("id_invalide", "id")]
    res = {n: lot(d, f"fautives_{n}", lignes, "--raisonneur", rais) for n, rais in
           (("noyau", "noyau"), ("historique", "historique-t1t2"))}
    return res, attendu


@pytest.mark.parametrize("chemin", ["noyau", "historique"])
def test_entrees_fautives_ont_le_code_et_le_champ_de_la_specification(fautives, chemin):
    """4e précision : les codes d'erreur d'entrée sont une liste fermée ; une langue, un genre ou une option invalides
    donnent `champ_invalide` avec `champ` valant `langue`, `genre` ou `options.<clé>` ; un `id` vide est `id_invalide`.
    Le code est vérifié, pas seulement le champ ; les deux chemins lisent l'entrée de la même façon."""
    res, attendu = fautives
    p, lignes, manif = res[chemin]
    assert p.returncode == 0, p.stdout + p.stderr
    assert len(lignes) == len(attendu), [l.get("erreur") for l in lignes]       # les lignes vides n'ont aucune sortie
    for l, (code, champ) in zip(lignes, attendu):
        e = l["erreur"]
        assert isinstance(e, dict) and set(e) == {"code", "champ", "message"}, l
        assert e["code"] == code and e["code"] in CODES_ERREUR_ENTREE, (l, code)
        if champ is not None:
            assert e["champ"] == champ, (l, champ)
        assert not l.get("codes"), l


@pytest.mark.parametrize("chemin", ["noyau", "historique"])
def test_lignes_vides_ne_sont_pas_des_documents(fautives, chemin):
    """4e précision : une ligne vide ou d'espaces donne aucune ligne de sortie, et le manifeste la compte dans
    `lignes_vides`."""
    res, attendu = fautives
    _, lignes, manif = res[chemin]
    assert manif["lignes_vides"] == 3, manif
    assert manif["documents"] == len(attendu) == len(lignes), manif
    assert manif["erreurs"] == len(attendu), manif


@pytest.mark.parametrize("chemin", ["noyau", "historique"])
def test_lignes_en_erreur_conformes_au_validateur(fautives, sorties, chemin):
    _, lignes, _ = fautives[0][chemin]
    erreurs = valider_lignes(sorties["dossier"], f"fautives_{chemin}", lignes)
    assert erreurs == [[] for _ in lignes], erreurs


def test_un_id_vide_donne_id_invalide(fautives):
    """4e précision : `id: ""` est `id_invalide` (une chaîne vide n'est pas un identifiant)."""
    lignes = fautives[0]["noyau"][1]
    assert lignes[2]["erreur"]["code"] == "id_invalide" and lignes[2]["erreur"]["champ"] == "id"


# --- le délai (4e précision) ----------------------------------------------------------------------------------------

@pytest.fixture(scope="module")
def delais(tmp_path_factory):
    d = tmp_path_factory.mktemp("delais")
    r = {"dossier": d}
    r["noyau"] = lot(d, "delai_noyau", [DOC_FR, DOC_EN], "--delai-ms", "1")
    r["historique"] = lot(d, "delai_historique", [DOC_FR, DOC_EN], "--raisonneur", "historique-t1t2", "--delai-ms", "1")
    for nom in ("noyau", "historique"):
        p, lignes, _ = r[nom]
        assert p.returncode == 0, f"{nom} : code {p.returncode}\n{p.stdout}\n{p.stderr}"
        assert len(lignes) == 2, (nom, lignes)
    return r


def test_delai_court_donne_un_document_incomplet_qui_garde_ce_qu_il_a_calcule(delais):
    """4e précision : `delai_ms` est transmis au noyau ; un document dont le calcul est interrompu garde ce qu'il a
    calculé : `complet` faux, `erreur` nul, `interruption` {cause: delai, phase}. Interrompu pendant la lecture : `codes`
    vide. Si la garde dure (2 delai_ms + 5 000 ms) est atteinte, c'est une erreur `delai_depasse`, sans codes."""
    for l in delais["noyau"][1]:
        assert l["complet"] is False, l["document"]
        assert l["versions"]["reglages"]["delai_ms"] == 1 and l["versions"]["reglages"]["garde_ms"] == 5002
        if l["erreur"] is None:
            assert l["interruption"]["cause"] == "delai" and l["interruption"]["phase"] in PHASES_INTERRUPTION, l["interruption"]
            if l["interruption"]["phase"] == "lecture":
                assert l["codes"] == [], l["document"]
        else:
            assert l["erreur"]["code"] == "delai_depasse" and not l.get("codes"), l["erreur"]
            assert l["erreur"]["champ"] is None, l["erreur"]            # 5e précision : `champ` nul pour un délai dépassé
        if l["erreur"] is None:
            # 5e précision : un document interrompu a `null`, et non `[]`, pour les listes qu'il n'a pas pu calculer
            assert l["ecartes"] is None, (l["document"], l["ecartes"])


def test_delai_court_est_compte_dans_le_manifeste(delais):
    """4e précision : le manifeste compte comme incomplet tout document interrompu (délai ou budget) ; `delai_depasse`
    est compté parmi les incomplets comme parmi les erreurs. (Sur la baseline, un délai de 1 ms n'interrompt pas
    forcément un document que T1/T2 finit en moins d'une milliseconde : on compte ce qui est observé.)"""
    for nom in ("noyau", "historique"):
        _, lignes, manif = delais[nom]
        assert manif["incomplets"] == sum(1 for l in lignes if l["complet"] is False), (nom, manif)
        assert manif["erreurs"] == sum(1 for l in lignes if l["erreur"] is not None), (nom, manif)


def test_la_baseline_obeit_au_delai(delais):
    """3e précision : le délai s'applique aux deux chemins ; sur la baseline un délai dépassé donne `delai_depasse` et
    `complet: false`, sans codes ; un délai non dépassé laisse un document complet, sans erreur ni interruption."""
    for l in delais["historique"][1]:
        assert l["raisonneur"] == "historique-t1t2"
        if l["erreur"] is None:
            assert l["complet"] is True and l["interruption"] is None, l
        else:
            assert l["erreur"]["code"] == "delai_depasse" and l["complet"] is False and not l.get("codes"), l
            assert l["interruption"]["cause"] == "delai", l
            assert l["erreur"]["champ"] is None, l["erreur"]


def test_delai_depasse_sur_la_baseline(long_document):
    """3e précision : sur un texte que T1/T2 ne finit pas en 300 ms (5 200 caractères), la baseline donne `delai_depasse` et
    `complet: false`, sans codes ; le manifeste le compte parmi les incomplets et parmi les erreurs."""
    p, lignes, manif = long_document["historique"]
    assert p.returncode == 0, p.stdout + p.stderr
    l = lignes[0]
    assert l["erreur"] is not None and l["erreur"]["code"] == "delai_depasse", l.get("erreur")
    assert l["complet"] is False and not l.get("codes") and l["raisonneur"] == "historique-t1t2"
    assert l["erreur"]["champ"] is None, l["erreur"]
    assert manif["incomplets"] == 1 and manif["erreurs"] == 1, manif


@pytest.mark.parametrize("nom", ["noyau", "historique"])
def test_documents_interrompus_conformes_au_validateur(delais, nom):
    erreurs = valider_lignes(delais["dossier"], f"delai_{nom}", delais[nom][1])
    assert erreurs == [[] for _ in delais[nom][1]], erreurs


@pytest.fixture(scope="module")
def long_document(tmp_path_factory):
    d = tmp_path_factory.mktemp("long")
    vide = lot(d, "vide", [{"id": "v"}])                 # une entrée fautive : ni lecture ni chargement : le coût du processus
    delai = 3000
    garde_s = (2 * delai + 5000) / 1000
    doc = {"id": "long", "texte": texte_long(), "langue": "fr"}
    r = lot(d, "long", [doc], "--delai-ms", str(delai), timeout=300)
    historique = lot(d, "long_historique", [doc], "--raisonneur", "historique-t1t2", "--delai-ms", "300", timeout=300)
    return {"vide": vide, "long": r, "historique": historique, "garde_s": garde_s, "dossier": d}


def test_un_texte_long_rend_un_document_avant_la_garde_plus_une_seconde(long_document):
    """4e précision : « la garde est vérifiée : un document qui ne finirait pas sans elle s'arrête avant la garde, plus
    une seconde ». On mesure le temps réel du processus, moins le chargement (une fois par processus, rapporté à part
    dans le manifeste) et moins le coût d'un processus sans document (démarrage et sortie, mesuré sur une entrée fautive)."""
    p, lignes, manif = long_document["long"]
    assert p.returncode == 0, p.stdout + p.stderr
    assert len(lignes) == 1
    l = lignes[0]
    surcout = long_document["vide"][0].duree
    charg = manif["couts_ms"]["chargement"] / 1000
    document_s = p.duree - charg - surcout
    assert document_s <= long_document["garde_s"] + 1.0, \
        (f"le document a pris {document_s:.1f} s (processus {p.duree:.1f} s, chargement {charg:.1f} s, "
         f"surcoût {surcout:.1f} s) ; garde {long_document['garde_s']} s", l.get("erreur"), l.get("interruption"))
    assert l["complet"] is False, "un texte qui ne finit pas ne peut pas être présenté comme complet"
    if l["erreur"] is None:
        assert l["interruption"]["cause"] == "delai", l["interruption"]
    else:
        assert l["erreur"]["code"] == "delai_depasse" and not l.get("codes"), l["erreur"]
    assert manif["incomplets"] == 1


def test_le_texte_long_interrompu_est_conforme_au_validateur(long_document):
    p, lignes, _ = long_document["long"]
    assert valider_lignes(long_document["dossier"], "long", lignes) == [[]]


# --- l'indépendance au lot (4e précision) ---------------------------------------------------------------------------

DOC_FR2 = {"id": "fr2", "texte": "Une jeune fille cueille des fleurs dans un jardin, un chapeau de paille sur la tête.",
           "langue": "fr"}
DOC_FR_BIS = {**DOC_FR, "id": "fr1bis"}


@pytest.fixture(scope="module")
def independance(tmp_path_factory):
    d = tmp_path_factory.mktemp("independance")
    seul = {doc["id"]: lot(d, f"seul_{doc['id']}", [doc]) for doc in (DOC_FR, DOC_EN, DOC_FR2)}
    melange = lot(d, "melange", [DOC_FR2, DOC_EN, {"id": "faute", "texte": "x", "langue": "de"}, DOC_FR, DOC_FR_BIS, DOC_EN])
    for nom, (p, lignes, _) in {**seul, "melange": melange}.items():
        assert p.returncode == 0, f"{nom} : code {p.returncode}\n{p.stdout}\n{p.stderr}"
    return seul, melange


def test_la_sortie_d_un_document_ne_depend_pas_du_lot(independance):
    """4e précision : sur le chemin du noyau, le même document, seul ou à n'importe quelle place d'un lot, donne la même
    sortie, empreintes comprises (seuls les coûts, mesurés, diffèrent). Chaque document seul est comparé à sa sortie dans
    un lot mélangé (autres langues, une entrée fautive, un document répété)."""
    seul, (_, lignes, _) = independance
    dans_le_lot = [l for l in lignes if l["document"] in ("fr2", "en1", "fr1")]
    assert [l["document"] for l in dans_le_lot] == ["fr2", "en1", "fr1", "en1"]
    for l in dans_le_lot:
        alone = seul[l["document"]][1][0]
        assert sans_couts(l) == sans_couts(alone), l["document"]
    # le même texte sous un autre id : la même sortie, au `document` près
    bis = next(l for l in lignes if l["document"] == "fr1bis")
    assert {**sans_couts(bis), "document": "fr1"} == sans_couts(seul["fr1"][1][0])


def test_un_document_en_double_dans_le_lot_donne_la_meme_sortie(independance):
    _, (_, lignes, _) = independance
    a = [sans_couts(l) for l in lignes if l["document"] == "en1"]
    assert len(a) == 2 and a[0] == a[1]


# --- ce que le noyau 0.3 ne sait pas dire, et les preuves rejetées (4e précision) -----------------------------------

def test_connaissances_non_attestees_et_contestees_sont_des_listes(sorties):
    """NOYAU 0.4, § 7 : les faits des hypothèses de connaissance des preuves du code, en listes de chaînes distinctes (une
    liste vide dit « aucune » ; `null` est réservé à noyau-0.3, où ces listes étaient indisponibles) ; `postulats` (nouveau) liste
    les postulats que les preuves emploient ; le fait d'une hypothèse de connaissance figure dans la liste de sa nature."""
    tous = codes_de(sorties)
    assert tous
    for d, c in tous:
        q = c["qualification"]
        for cle in ("connaissances_non_attestees", "connaissances_contestees", "postulats"):
            assert isinstance(q[cle], list) and all(isinstance(x, str) and x for x in q[cle]) and len(set(q[cle])) == len(q[cle]), \
                (d, c["notation"], cle, q)
        for h in c["hypotheses"]:
            if h["nature"] in ("connaissance_non_attestee", "connaissance_contestee") and "fait" in h:
                liste = q["connaissances_non_attestees" if h["nature"] == "connaissance_non_attestee" else "connaissances_contestees"]
                assert h["fait"] in liste, (d, c["notation"], h, q)
                assert set(h) >= {"fait", "provenance", "conditions"}, h


def test_chaque_preuve_garde_ses_hypotheses_et_le_code_leur_reunion(sorties):
    """3e précision : `preuves[].hypotheses`, en plus de leur réunion au niveau du code ; un `conditionnel` a des
    hypothèses non vides et une certification positive fausse dans chaque preuve ; certification positive vraie ⇒
    dérivation positive vraie et Belnap `V`."""
    tous = codes_de(sorties)
    assert tous
    for d, c in tous:
        preuves = c["satisfaction"]["preuves"]
        reunion = [h for p in preuves for h in p["hypotheses"]]
        assert all(h in reunion for h in c["hypotheses"]) and all(h in c["hypotheses"] for h in reunion), (d, c["notation"])
        for p in preuves:
            if p["certification"]["positive"]:
                assert p["derivation"]["positive"] is True and p["belnap"] == "V", (d, c["notation"], p)
            # 5e précision : le verdict du vérificateur par preuve ; C+ vrai exige `accepte` ; une preuve rejetée a C+ faux ;
            # aucune preuve C- dans les preuves d'un code (L6 : une réfutation va dans `ecartes`)
            assert p["verificateur"] in ("accepte", "rejete", "non_verifie"), (d, c["notation"], p)
            if p["certification"]["positive"]:
                assert p["verificateur"] == "accepte", (d, c["notation"], p)
            if p["verificateur"] != "accepte":
                assert p["certification"]["positive"] is False, (d, c["notation"], p)
            assert p["certification"]["negative"] is False, (d, c["notation"], p)
        if statut(c) == "rejete_par_le_verificateur":
            assert any(p["verificateur"] != "accepte" for p in preuves), (d, c["notation"])
        if statut(c) == "conditionnel":
            assert c["hypotheses"] and all(p["certification"]["positive"] is False for p in preuves), (d, c["notation"])
        if statut(c) == "etabli":
            assert c["compilation"]["statut"] == "compilee" and not c["hypotheses"], (d, c["notation"])


def test_la_satisfaction_porte_necessaire(sorties):
    """5e précision : `satisfaction.necessaire` vaut `true` (établie, avec ou sans hypothèses), `false` (non établie au terme
    d'un calcul complet), ou `null` (pas de condition nécessaire, ou calcul `incomplet`)."""
    tous = codes_de(sorties)
    assert tous
    for d, c in tous:
        assert c["satisfaction"]["necessaire"] in (True, False, None), (d, c["notation"], c["satisfaction"])


def test_un_code_n_apparait_qu_une_fois_par_document(sorties):
    """5e précision (E6) : un code apparaît une seule fois par document."""
    for nom in ("noyau", "budget", "budget_defaut"):
        for l in sorties[nom][1]:
            notations = [c["notation"] for c in l["codes"]]
            assert len(notations) == len(set(notations)), (nom, l["document"],
                                                            [n for n in set(notations) if notations.count(n) > 1])


def test_la_phase_compilation_est_mesuree(sorties):
    """4e précision : `compilation` de `couts_ms` est mesurée, et non calculée comme un reste ; un reste éventuel
    s'appelle `autres`. Les phases sont des nombres ; seules les clés `autres` et les cinq phases sont admises."""
    for l in sorties["noyau"][1]:
        c = l["couts_ms"]
        assert set(c) <= set(PHASES_PAR_DOCUMENT) | {"autres"}, c


# --- le chemin du noyau ne charge pas raisonnement.pl (4e précision) ---------------------------------------------------

def modules_charges(raisonneur):
    """Charge oedipamaas.pl dans un processus, lance la commande sur un texte, et rend les modules chargés à la sortie."""
    but = ("use_module('%s'), at_halt(( forall(member(M, [raisonnement, noms_propres, codage]), "
           "( current_module(M) -> format(user_error, 'MODULE ~w oui~n', [M]) ; format(user_error, 'MODULE ~w non~n', [M]) )) )), "
           "catch(oedipamaas:main(['--base', '%s', '--texte', 'Un lion.', '--langue', 'fr', '--raisonneur', '%s']), E, "
           "(print_message(error, E)))" % (RACINE / "oedipamaas" / "socle" / "oedipamaas.pl", BASE, raisonneur))
    r = subprocess.run(["swipl", "-g", but, "-t", "halt"], capture_output=True, text=True, env=ENV, cwd=RACINE, timeout=600)
    etat = {}
    for ligne in r.stderr.splitlines():
        if ligne.startswith("MODULE "):
            _, m, v = ligne.split()
            etat[m] = (v == "oui")
    assert set(etat) == {"raisonnement", "noms_propres", "codage"}, r.stdout + r.stderr
    return etat


def test_le_chemin_du_noyau_ne_charge_pas_raisonnement():
    """4e précision : « le chemin du noyau ne charge pas `raisonnement.pl`. Seul le chemin historique le charge. »
    Témoin positif : le chemin historique le charge ; le noyau charge `codage` et le module neutre `noms_propres`."""
    noyau = modules_charges("noyau")
    assert noyau["codage"] and noyau["noms_propres"] and not noyau["raisonnement"], noyau
    historique = modules_charges("historique-t1t2")
    assert historique["raisonnement"], historique


# --- le code de sortie en mode --texte --------------------------------------------------------------------------------

def test_texte_unique_code_de_sortie_et_sortie_conforme(sorties):
    """4e précision : le code de sortie vaut 1 dès qu'un document est en `sortie_non_conforme` ou en `erreur_interne`,
    en `--texte` comme en lot. Ici le cas sain : un document conforme donne le code 0 et une ligne JSON conforme.
    (Les deux erreurs ne se provoquent pas sans panne injectée dans la commande : voir le rapport.)"""
    p = lancer(["--base", BASE, "--texte", TEXTE_FR, "--langue", "fr"])
    assert p.returncode == 0, p.stdout + p.stderr
    l = json.loads(p.stdout)
    assert l["erreur"] is None and l["raisonneur"] == "noyau-0.4" and l["protocole"] == "1.11"
    assert valider_lignes(sorties["dossier"], "texte_unique", [l]) == [[]]


# --- 5e précision : les contre-exemples de la contre-revue ------------------------------------------------------------

TEXTE_11G = ("Saint Jérôme est assis dans son étude, un lion couché à ses pieds. Sur la table, un crâne et un livre ouvert. "
             "Un ange joue du luth. Il n'y a pas de cheval. Un homme tue un dragon avec une lance.")
TEXTE_BASELINE_COURT = "Saint Jérôme dans son étude, avec un lion, un crâne et un sablier. Par la fenêtre, un paysage avec une ville."


@pytest.fixture(scope="module")
def contre_exemples(tmp_path_factory):
    d = tmp_path_factory.mktemp("contre")
    doc = {"texte": TEXTE_11G, "langue": "fr", "options": {"diagnostic": True}}
    noyau = lot(d, "noyau_6000", [{**doc, "id": "d6000", "options": {**doc["options"], "delai_ms": 6000}},
                                   {**doc, "id": "complet", "options": {**doc["options"], "delai_ms": 300000}}],
                timeout=900)
    bases = [{"id": f"t_d{x}", "texte": TEXTE_BASELINE_COURT, "langue": "fr", "options": {"delai_ms": x}} for x in (5, 20, 50)]
    bases.append({"id": "t_sans", "texte": TEXTE_BASELINE_COURT, "langue": "fr"})
    hist = lot(d, "baseline_delais", bases, "--raisonneur", "historique-t1t2", timeout=300)
    for nom, r in (("noyau", noyau), ("historique", hist)):
        assert r[0].returncode == 0, f"{nom} : code {r[0].returncode}\n{r[0].stdout}\n{r[0].stderr}"
    return {"noyau": noyau, "historique": hist, "dossier": d}


def test_necessaire_d_un_code_interrompu_n_est_jamais_faux(contre_exemples):
    """5e précision : `necessaire` est `false` seulement au terme d'un calcul complet ; un calcul interrompu ne donne jamais
    `false` (D32). Le document à 6 000 ms interrompt la satisfaction ; dans le calcul complet, les codes dont la nécessaire est
    vraie (11G) doivent rester `true` ou `null`, jamais `false`."""
    _, (court, ref), _ = contre_exemples["noyau"]
    assert ref["complet"] is True and ref["interruption"] is None, "le calcul de référence (300 s) n'a pas fini : " + str(ref["interruption"])
    if court["complet"] is True:
        pytest.skip("le document à 6 000 ms n'a pas été interrompu sur cette machine : la propriété n'est pas exercée")
    if not court["codes"]:
        pytest.skip(f"le document à 6 000 ms est interrompu avant la satisfaction ({court['interruption']}) : "
                    "la propriété n'est pas exercée")
    vrai_en_ref = {c["notation"] for c in ref["codes"] if c["satisfaction"]["necessaire"] is True}
    assert vrai_en_ref, "aucune nécessaire vraie dans le calcul complet : le cas n'est pas exercé"
    faux = [c["notation"] for c in court["codes"] if c["notation"] in vrai_en_ref and c["satisfaction"]["necessaire"] is False]
    assert faux == [], faux
    # un code dont le calcul est interrompu (`complet: false` à cause du délai) ne dit jamais `false` sur une nécessaire vraie
    assert all(c["satisfaction"]["necessaire"] in (True, None) for c in court["codes"] if c["notation"] in vrai_en_ref)


def test_le_delai_transmis_au_noyau_garde_les_garanties_des_calculs_interrompus(contre_exemples):
    """6e précision (06/12) : le délai doux est transmis au noyau (échéance absolue), non plus par une enveloppe. Les
    garanties des calculs interrompus restent : un code dont le calcul est interrompu (`complet: false`) ou bien a le statut
    `incomplet`, sans preuve (jamais une preuve partielle, jamais une conclusion négative), ou bien a une suffisante
    terminée et une nécessaire interrompue, et alors `necessaire` est `null` ; la raison dit le délai (`delai_ms`) et non le
    budget ; un code `etabli` garde des preuves vérifiées. Le document à 300 000 ms (complet) n'est pas interrompu."""
    _, (court, ref), _ = contre_exemples["noyau"]
    assert ref["versions"]["reglages"]["delai_doux"] == "noyau"
    assert all(c["complet"] is True for c in ref["codes"]), "le calcul de référence est interrompu : " + str(ref["interruption"])
    if court["complet"] is True or not court["codes"]:
        pytest.skip("le document à 6 000 ms n'a pas été interrompu pendant la satisfaction sur cette machine : "
                    "la propriété n'est pas exercée")
    assert court["interruption"]["cause"] == "delai", court["interruption"]
    interrompus = [c for c in court["codes"] if c["complet"] is False]
    assert interrompus, "un document interrompu pendant la satisfaction a au moins un code incomplet"
    for c in interrompus:
        s = c["satisfaction"]
        assert s["statut"] == "incomplet" or s["necessaire"] is None, (c["notation"], s["statut"], s["necessaire"])
        if s["statut"] == "incomplet":
            # NOYAU 0.4 : un code `incomplet` n'a de preuve que si la vérification n'a pas été commencée (échéance passée) : ses
            # preuves sont alors restituées non vérifiées, sans jamais être certifiées ; sinon, aucune preuve partielle
            assert not exploitable(c), c["notation"]
            assert all(p["verificateur"] == "non_verifie" or p["verificateur"] == "accepte" for p in s["preuves"]), c["notation"]
            assert all(p["certification"]["positive"] is False for p in s["preuves"] if p["verificateur"] == "non_verifie"), c["notation"]
        raisons = [r for r in c["raisons_non_etablissement"] if r["code"] == "budget_interrompu"]
        assert raisons and raisons[0]["detail"]["delai_ms"] == 6000, (c["notation"], c["raisons_non_etablissement"])
        if s["statut"] == "incomplet" and s["preuves"]:
            assert raisons[0]["detail"] == {"delai_ms": 6000, "phase": "verification"}, (c["notation"], raisons[0])
        else:
            assert raisons[0]["detail"] == {"delai_ms": 6000}, (c["notation"], raisons[0])
    for c in court["codes"]:
        if c["satisfaction"]["statut"] == "etabli":
            assert c["satisfaction"]["preuves"] and all(p["verificateur"] == "accepte" for p in c["satisfaction"]["preuves"])


def test_le_document_interrompu_a_null_pour_les_listes_non_calculees(contre_exemples):
    """5e précision : un document interrompu a `null`, et non `[]`, pour toute liste qu'il n'a pas pu calculer
    (`ecartes`, `diagnostic.sans_suffisante`) ; un document complet garde des listes."""
    _, (court, ref), _ = contre_exemples["noyau"]
    assert isinstance(ref["ecartes"], list) and isinstance(ref["diagnostic"]["sans_suffisante"], list)
    if court["complet"] is True:
        pytest.skip("le document à 6 000 ms n'a pas été interrompu sur cette machine")
    assert court["ecartes"] is None, court["ecartes"]
    assert court["diagnostic"] is None or court["diagnostic"]["sans_suffisante"] is None, court["diagnostic"]


def test_le_document_interrompu_et_le_complet_sont_conformes(contre_exemples):
    _, lignes, _ = contre_exemples["noyau"]
    assert valider_lignes(contre_exemples["dossier"], "noyau_6000", lignes) == [[] for _ in lignes]


def test_la_baseline_controle_le_delai_apres_coup(contre_exemples):
    """5e précision : « le délai de la baseline se contrôle aussi après coup, dans la commande : si le temps écoulé dépasse
    `delai_ms`, le document est `delai_depasse`, sans codes ». T1/T2 prend 84 à 173 ms de raisonnement sur ce texte : des
    délais de 5, 20 et 50 ms sont dépassés ; sans délai explicite (30 000 ms) le document est complet."""
    _, lignes, manif = contre_exemples["historique"]
    par_id = {l["document"]: l for l in lignes}
    for i in ("t_d5", "t_d20", "t_d50"):
        l = par_id[i]
        assert l["erreur"] is not None and l["erreur"]["code"] == "delai_depasse", (i, l.get("erreur"))
        assert l["erreur"]["champ"] is None and l["complet"] is False and not l.get("codes"), (i, l)
    l = par_id["t_sans"]
    assert l["erreur"] is None and l["complet"] is True and l["historique"]["etablis"], l
    assert manif["incomplets"] == 3 and manif["erreurs"] == 3, manif


def test_les_documents_de_la_baseline_en_retard_sont_conformes(contre_exemples):
    _, lignes, _ = contre_exemples["historique"]
    assert valider_lignes(contre_exemples["dossier"], "baseline_delais", lignes) == [[] for _ in lignes]


# ======================================================================================================================
# NOYAU 0.4, tranche 1 : le choix du K, la vérification bornée, les preuves avant interruption, le .qlf
# ======================================================================================================================

MENTION_Q3 = "calcul incomplet : d'autres solutions, peut-être sans hypothèse, n'ont pas été cherchées"
K_ESSAI = Path("/home/user/donnees/k/verticale_04_attestees")
K_ESSAI_COMPLET = Path("/home/user/donnees/k/verticale_04_complet")


def sans_k(l):
    """La sortie sans ce que le K change : les codes, leurs qualifications, les versions de K."""
    return {k: v for k, v in l.items() if k not in ("couts_ms", "codes", "ecartes", "diagnostic", "versions")}


@pytest.fixture(scope="module")
def choix_du_k(tmp_path_factory):
    """Un lot par choix de K : par défaut, avec la convention D30, et un K d'essai accepté par --k-essai."""
    d = tmp_path_factory.mktemp("choix_k")
    r = {"dossier": d}
    r["defaut"] = lot(d, "defaut", [DOC_FR, DOC_EN])
    r["historique"] = lot(d, "historique_explicite", [DOC_FR, DOC_EN], "--k", "historique")
    r["d30"] = lot(d, "d30", [DOC_FR, DOC_EN], "--k", "historique", "--k-convention", "d30")
    if K_ESSAI.is_dir():
        r["essai"] = lot(d, "essai", [DOC_FR, DOC_EN, {**DOC_FR, "id": "fr_protocole_1_1", "protocole": "1.1"}],
                         "--k", str(K_ESSAI), "--k-essai")
    for nom, v in r.items():
        if nom == "dossier":
            continue
        p, lignes, _ = v
        assert p.returncode == 0, f"{nom} : code {p.returncode}\n{p.stdout}\n{p.stderr}"
        assert lignes, f"{nom} : aucune ligne de sortie\n{p.stdout}\n{p.stderr}"
    return r


def test_k_par_defaut_est_l_adaptateur_historique_sans_convention(choix_du_k):
    """NOYAU 0.4 (commande) : `--k historique` est le défaut ; l'adaptateur n'a alors aucune convention : `k_mode` le dit
    (mode historique, aucune option, usage normal) ; `versions.langues` dit la langue du texte et celle des requêtes."""
    for nom in ("defaut", "historique"):
        for l in choix_du_k[nom][1]:
            km = l["versions"]["k_mode"]
            assert km == {"mode": "historique", "options": [], "usage": "normal"}, (nom, l["document"], km)
            lg = l["versions"]["langues"]
            assert lg == {"texte": l["versions"]["langues"]["texte"], "requete": lg["requete"]} and lg["texte"] in ("fr", "en"), lg
    fr = choix_du_k["defaut"][1][0]
    assert fr["versions"]["langues"]["texte"] == "fr"
    en = choix_du_k["defaut"][1][1]
    assert en["versions"]["langues"]["texte"] == "en"


def test_le_choix_explicite_de_l_historique_ne_change_rien(choix_du_k):
    """`--k historique` = le défaut : les mêmes sorties (aux coûts près)."""
    a, b = choix_du_k["defaut"][1], choix_du_k["historique"][1]
    assert [sans_couts(x) for x in a] == [sans_couts(x) for x in b]


def test_la_convention_d30_est_dite_et_change_la_version_de_k(choix_du_k):
    """`--k-convention d30` : `k_mode.options` nomme les conventions ; `versions.k` diffère de celle du défaut ; chaque code
    dit, dans `qualification.postulats`, les postulats que ses preuves emploient (liste de chaînes)."""
    d30, defaut = choix_du_k["d30"][1], choix_du_k["defaut"][1]
    for l, ref in zip(d30, defaut):
        km = l["versions"]["k_mode"]
        assert km["mode"] == "historique" and km["usage"] == "normal" and km["options"], km
        assert l["versions"]["k"] != ref["versions"]["k"], (l["versions"]["k"], ref["versions"]["k"])
        for c in l["codes"]:
            assert isinstance(c["qualification"]["postulats"], list), c["notation"]
    # sans convention, aucun postulat de convention : seuls ceux que l'adaptateur déclare toujours (instance_vaut_inclusion) restent
    for l in defaut:
        for c in l["codes"]:
            assert not any(x.startswith("convention:") for x in c["qualification"]["postulats"]), (l["document"], c["notation"])
    if not any(c["qualification"]["postulats"] for l in d30 for c in l["codes"]):
        pytest.skip("aucun code du lot n'emploie de postulat sous la convention D30 : la liste n'est pas exercée")


@pytest.mark.parametrize("nom", ["defaut", "d30"])
def test_les_sorties_du_choix_de_k_sont_conformes(choix_du_k, nom):
    lignes = choix_du_k[nom][1]
    assert valider_lignes(choix_du_k["dossier"], f"choix_{nom}", lignes) == [[] for _ in lignes]


@pytest.mark.skipif(not K_ESSAI.is_dir(), reason="K d'essai /home/user/donnees/k/verticale_04_attestees absent")
def test_un_k_d_essai_accepte_est_dit_et_aucun_code_n_est_exploitable(choix_du_k):
    """Avec `--k-essai`, un K d'usage « tests » est accepté ; `versions.k_mode.usage` vaut « tests » et aucun code n'est
    exploitable : ses jugements sont d'essai, non validés. Une ligne d'entrée au protocole 1.1 est acceptée."""
    p, lignes, manif = choix_du_k["essai"]
    assert [l["document"] for l in lignes] == ["fr1", "en1", "fr_protocole_1_1"]
    for l in lignes:
        km = l["versions"]["k_mode"]
        assert km["usage"] == "tests" and km["mode"] == "attestees_seules" and km["options"] == [], km
        assert l["erreur"] is None, l["erreur"]
        assert [c["notation"] for c in l["codes"] if exploitable(c)] == [], l["document"]
        assert l["protocole"] == "1.11"
    assert valider_lignes(choix_du_k["dossier"], "choix_essai", lignes) == [[] for _ in lignes]


@pytest.mark.skipif(not K_ESSAI.is_dir(), reason="K d'essai /home/user/donnees/k/verticale_04_attestees absent")
def test_un_k_d_essai_sans_k_essai_est_refuse(tmp_path):
    """Le refus a un code nommé (k_d_essai_refuse) et le code de sortie 2 ; aucun document n'est écrit."""
    for k in (K_ESSAI, K_ESSAI_COMPLET):
        if not k.is_dir():
            continue
        p = lancer(["--base", BASE, "--k", str(k), "--texte", TEXTE_FR])
        assert p.returncode == 2, (k, p.returncode, p.stdout, p.stderr)
        assert "k_d_essai_refuse" in p.stderr and "--k-essai" in p.stderr, p.stderr
        assert p.stdout == ""


# --- la vérification bornée -----------------------------------------------------------------------------------------

# des délais balayés : l'un d'eux tombe pendant ou juste avant la vérification des preuves (le moment dépend de la machine)
DELAIS_BALAYES = [150, 250, 400, 600, 900, 1300, 2000, 3000]


@pytest.fixture(scope="module")
def verification_bornee(tmp_path_factory):
    d = tmp_path_factory.mktemp("verif_bornee")
    docs = [{"id": f"vb{x}", "texte": TEXTE_11G, "langue": "fr", "options": {"delai_ms": x, "diagnostic": True}}
            for x in DELAIS_BALAYES]
    r = lot(d, "balayage", docs, timeout=900)
    assert r[0].returncode == 0, r[0].stdout + r[0].stderr
    return {"lot": r, "dossier": d}


def test_apres_l_echeance_les_preuves_non_examinees_sont_non_verifiees(verification_bornee):
    """NOYAU 0.4, § 3.4 (d) et la vérification bornée : passé le délai, aucune vérification ne commence ; une preuve non
    examinée a le verdict `non_verifie` ; le document est incomplet (interruption `verification`) et garde ses codes ; un code
    qui a une preuve non vérifiée et aucune rejetée est `incomplet`, non exploitable, avec C+ faux sur cette preuve."""
    _, lignes, _ = verification_bornee["lot"]
    en_verification = [l for l in lignes if l["erreur"] is None and l["interruption"] and l["interruption"]["phase"] == "verification"]
    if not en_verification:
        pytest.skip("aucun délai du balayage n'est tombé pendant la vérification sur cette machine : la propriété n'est pas "
                    "exercée (voir tests/plunit/test_commande_04.pl, verification_bornee, qui la teste sans minuteur)")
    for l in en_verification:
        assert l["complet"] is False and l["interruption"]["cause"] == "delai", l["interruption"]
        assert l["codes"], ("le document garde ses codes", l["document"])
        non_verifiees = [(c, p) for c in l["codes"] for p in c["satisfaction"]["preuves"] if p["verificateur"] == "non_verifie"]
        assert non_verifiees, ("aucune preuve non vérifiée dans un document interrompu pendant la vérification", l["document"])
        for c, p in non_verifiees:
            assert p["certification"]["positive"] is False, (c["notation"], p)
            assert not exploitable(c), c["notation"]
            rejetee = any(q["verificateur"] == "rejete" for q in c["satisfaction"]["preuves"])
            assert statut(c) == ("rejete_par_le_verificateur" if rejetee else "incomplet"), (c["notation"], statut(c))
        for c in l["codes"]:
            if statut(c) == "incomplet" and c["satisfaction"]["preuves"]:
                assert c["complet"] is False and c["satisfaction"]["necessaire"] is None, c["notation"]


def test_le_balayage_des_delais_est_conforme_au_validateur(verification_bornee):
    _, lignes, _ = verification_bornee["lot"]
    assert valider_lignes(verification_bornee["dossier"], "balayage", lignes) == [[] for _ in lignes]


def test_preuves_avant_interruption_hors_de_codes_avec_la_mention(verification_bornee):
    """NOYAU 0.4, Q3 : `diagnostic.preuves_avant_interruption` (demandé par `diagnostic`) liste, code par code, les preuves
    conditionnelles trouvées avant l'interruption, vérifiées, avec la mention « calcul incomplet : d'autres solutions, peut-être
    sans hypothèse, n'ont pas été cherchées » ; hors de `codes`, de tout statut et de toute mesure ; `null` si le moteur ne les
    expose pas ; `[]` dans un document complet."""
    _, lignes, _ = verification_bornee["lot"]
    exerce = 0
    for l in lignes:
        if l["erreur"] is not None or l["diagnostic"] is None:
            continue
        pai = l["diagnostic"]["preuves_avant_interruption"]
        if l["complet"] is True:
            assert pai == [], (l["document"], pai)
            continue
        if pai is None:                      # indisponible : le moteur ne les expose pas
            continue
        for e in pai:
            exerce += 1
            assert set(e) == {"notation", "mention", "preuves"}, e         # ni statut, ni mesure
            assert e["mention"] == MENTION_Q3, e["mention"]
            assert e["preuves"], e
            assert all(p["verificateur"] in ("accepte", "rejete", "non_verifie") for p in e["preuves"]), e
            # aucune vérification ne commence après l'échéance, sans exception : une interruption par le délai laisse ces preuves
            # `non_verifie` (le temps a manqué)
            if l["interruption"]["cause"] == "delai":
                assert all(p["verificateur"] == "non_verifie" for p in e["preuves"]), e
            assert all(p["certification"]["positive"] is False for p in e["preuves"] if p["verificateur"] != "accepte"), e
    if not exerce:
        pytest.skip("aucun document du balayage n'a de preuve avant interruption (indisponible ou aucun délai interrompu)")


# --- NOYAU 0.4, Q3 de bout en bout : un texte, un K d'essai, un délai simulé --------------------------------------------------

PILOTE_Q3 = RACINE / "tests" / "pilote_delai_simule_q3.pl"


@pytest.fixture(scope="module")
def q3_de_bout_en_bout(tmp_path_factory):
    """Le même texte et le même K d'essai deux fois : sans interruption (la référence) et avec une échéance simulée, tombée juste
    après la première solution sous hypothèses de chaque requête (tests/pilote_delai_simule_q3.pl : voir pourquoi simulée). Chaque
    fois, la commande publique complète : lecteur, noyau, vérificateur, sortie, avec --diagnostic."""
    if not K_ESSAI.is_dir():
        pytest.skip("K d'essai /home/user/donnees/k/verticale_04_attestees absent")
    args = ["--base", BASE, "--texte", TEXTE_FR, "--k", str(K_ESSAI), "--k-essai", "--diagnostic"]
    ref = lancer(args)
    sim = subprocess.run(["swipl", str(PILOTE_Q3), *args], capture_output=True, text=True, cwd=RACINE, env=ENV, timeout=900)
    for nom, p in (("référence", ref), ("simulé", sim)):
        assert p.returncode == 0, f"{nom} : code {p.returncode}\n{p.stdout}\n{p.stderr}"
    return json.loads(ref.stdout), json.loads(sim.stdout), tmp_path_factory.mktemp("q3")


def test_q3_le_statut_reste_incomplet_et_le_document_aussi(q3_de_bout_en_bout):
    """Q3, 1 : D32 tient. Les codes que la référence rend « conditionnel » sont, dans le calcul interrompu, « incomplet » : aucune
    conclusion, pas de statut conditionnel ; le document est incomplet (cause : délai, phase : satisfaction)."""
    ref, sim, _ = q3_de_bout_en_bout
    cond = {c["notation"] for c in ref["codes"] if statut(c) == "conditionnel"}
    assert cond, "la référence n'a aucun code conditionnel : le cas ne teste rien"
    assert ref["complet"] is True and ref["diagnostic"]["preuves_avant_interruption"] == []
    assert sim["complet"] is False and sim["interruption"] == {"cause": "delai", "phase": "satisfaction"}, sim["interruption"]
    par_notation = {c["notation"]: c for c in sim["codes"]}
    for n in cond:
        assert statut(par_notation[n]) == "incomplet" and par_notation[n]["complet"] is False, (n, statut(par_notation[n]))
        assert not exploitable(par_notation[n]), n
    assert "conditionnel" not in {statut(c) for c in sim["codes"]}


def test_q3_les_preuves_sont_dans_le_diagnostic_avec_la_mention(q3_de_bout_en_bout):
    """Q3, 2 : `diagnostic.preuves_avant_interruption` rend, pour chaque notation interrompue après une preuve conditionnelle,
    cette preuve, avec la mention « calcul incomplet » ; ce sont des preuves que la référence (sans interruption) a aussi."""
    ref, sim, _ = q3_de_bout_en_bout
    pai = sim["diagnostic"]["preuves_avant_interruption"]
    assert isinstance(pai, list) and pai, "aucune preuve avant interruption rendue : le champ est vide ou null"
    cond = {c["notation"]: c for c in ref["codes"] if statut(c) == "conditionnel"}
    assert {e["notation"] for e in pai} == set(cond), ({e["notation"] for e in pai}, set(cond))
    for e in pai:
        assert set(e) == {"notation", "mention", "preuves"}, e
        assert e["mention"] == MENTION_Q3 and e["preuves"], e
        termes_ref = {p["terme"] for p in cond[e["notation"]]["satisfaction"]["preuves"]}
        for p in e["preuves"]:
            assert p["terme"] in termes_ref, ("une preuve complète du calcul complet", e["notation"])
            assert p["hypotheses"], ("une preuve conditionnelle porte ses hypothèses", e["notation"])


def test_q3_les_preuves_ne_sont_ni_dans_codes_ni_dans_un_statut(q3_de_bout_en_bout):
    """Q3, 3 : hors de `codes` (aucune preuve dans le détail d'un code du calcul interrompu), de tout statut (aucun code
    conditionnel) et de toute mesure (`couts_ms` n'a que les phases)."""
    _, sim, _ = q3_de_bout_en_bout
    termes = {p["terme"] for e in sim["diagnostic"]["preuves_avant_interruption"] for p in e["preuves"]}
    assert termes
    for c in sim["codes"]:
        assert not (c["satisfaction"]["preuves"] and statut(c) == "incomplet"), c["notation"]
        assert not ({p["terme"] for p in c["satisfaction"]["preuves"]} & termes), c["notation"]
    assert "preuves_avant_interruption" not in sim["couts_ms"]
    assert "preuves_avant_interruption" not in sim["qualification"]


def test_q3_les_preuves_sont_verifiees(q3_de_bout_en_bout):
    """Q3, 4 : le délai du document n'est pas passé : chaque preuve est vérifiée et acceptée (C+ : la preuve est une preuve
    conditionnelle, la dérivation positive tient ; la certification, elle, n'est pas dite positive par une preuve sous hypothèses)."""
    _, sim, _ = q3_de_bout_en_bout
    for e in sim["diagnostic"]["preuves_avant_interruption"]:
        for p in e["preuves"]:
            assert p["verificateur"] == "accepte", (e["notation"], p["verificateur"])
            assert p["derivation"]["positive"] is True, (e["notation"], p["derivation"])
            assert p["certification"]["positive"] is False, (e["notation"], p["certification"])


def test_q3_la_sortie_interrompue_est_conforme_au_validateur(q3_de_bout_en_bout):
    ref, sim, d = q3_de_bout_en_bout
    assert valider_lignes(d, "q3", [ref, sim]) == [[], []]


# --- requetes_index.qlf ---------------------------------------------------------------------------------------------

def base_liee(dossier):
    """Une base qui ne contient que des liens vers celle de la vraie, sans requetes_index.qlf ni son empreinte : le .qlf s'y
    écrit, jamais dans la vraie base. Rend le dossier, ou saute si la base n'a pas requetes_index.pl."""
    if not (Path(BASE) / "requetes_index.pl").exists():
        pytest.skip("la base n'a pas requetes_index.pl")
    b = dossier / "base"
    b.mkdir()
    for f in Path(BASE).iterdir():
        if f.name.startswith("requetes_index.qlf"):
            continue
        (b / f.name).symlink_to(f.resolve())
    return b


def lancer_sur(base, *args):
    t0 = time.perf_counter()
    r = subprocess.run(["swipl", str(COMMANDE), "--base", str(base), *args], capture_output=True, text=True, cwd=RACINE, env=ENV,
                       timeout=900)
    r.duree = time.perf_counter() - t0
    return r


def test_le_qlf_de_requetes_index_est_ecrit_puis_reutilise_puis_regenere_s_il_est_perime(tmp_path):
    """Le .qlf de requetes_index.pl : écrit dans le dossier de la base au premier chargement (la raison est dite sur la sortie
    d'erreur), réutilisé au suivant (rien n'est dit), régénéré s'il est plus ancien que la source ; jamais un .qlf périmé en
    silence. Les sorties des trois passages sont identiques, aux coûts près (mêmes faits, même ordre)."""
    b = base_liee(tmp_path)
    qlf, emp = b / "requetes_index.qlf", b / "requetes_index.qlf.empreinte"
    p1 = lancer_sur(b, "--texte", TEXTE_FR)
    assert qlf.exists() and emp.exists(), p1.stderr
    assert "requetes_index.qlf périmé ou absent (qlf_absent)" in p1.stderr, p1.stderr
    p2 = lancer_sur(b, "--texte", TEXTE_FR)
    assert "requetes_index.qlf" not in p2.stderr, p2.stderr                    # réutilisé : rien à dire
    antique = (b / "requetes_index.pl").stat().st_mtime - 3600           # un instant avant la date de la source
    os.utime(qlf, (antique, antique))                                         # le .qlf plus ancien que la source
    p3 = lancer_sur(b, "--texte", TEXTE_FR)
    assert "plus_ancien_que_la_source" in p3.stderr, p3.stderr
    assert qlf.stat().st_mtime > antique + 1800
    docs = [json.loads(p.stdout) for p in (p1, p2, p3) if p.stdout.strip()]
    if len(docs) == 3 and all(d["erreur"] is None for d in docs):           # le moteur 0.4 rend un document : mêmes sorties
        assert sans_couts(docs[0]) == sans_couts(docs[1]) == sans_couts(docs[2])
