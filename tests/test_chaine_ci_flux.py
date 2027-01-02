"""La commande publique de production en FLUX, sur les extraits redistribuables de tests/donnees_ci/ (jamais sur les ressources
intégrales ni sur K intégral). Le nom du fichier contient « chaine_ci » : le job de la CI « chaîne complète sur extraits » le
sélectionne avec `-k "donnees_ci or chaine_ci or test_k_ci"` (à condition que ce fichier figure sur sa ligne de commande).

La commande publique est celle de oedipamaas/socle/oedipamaas.pl (main/1), lancée par oedipamaas/socle/commande.pl, comme le font
les lanceurs de production (--base BASE --entree E.jsonl --sortie S.jsonl). Propriétés (a) à (c) ci-dessous, puis (d) à (f) plus bas :

  (a) ÉCRITURE AU FIL DE L'EAU : chaque document traité est écrit, sous la forme d'une ligne JSONL COMPLÈTE sur le disque, AVANT que
      le document suivant ne soit traité. Observation : tests/commande_flux_observateur.pl enveloppe codage:coder/5 (le noyau,
      appelé une fois par document valide) et relève, à chaque appel, le nombre de lignes complètes présentes dans le fichier de
      sortie. Pour le i-ième document valide, ce nombre est celui des lignes d'entrée non vides qui le précèdent (chacune donne une
      ligne de sortie, document traité ou erreur). Une sortie écrite seulement à la fin, ou gardée en tampon, donne 0 partout.
  (b) IDENTITÉ AVEC LA RÉFÉRENCE : la sortie complète est identique, octet pour octet, à celle de la version de référence
      (commit c5f8ca7 fusionné avec c6745e4 de main, augmenté des seuls changements de F-5 (a), du lot 1 (L11s) et du lot 2 (C15 à C19), SANS le passage au flux) sur la même entrée. Les valeurs attendues sont dans
      tests/donnees_flux/ (produites avec ce code sans flux, jamais avec le code testé ; provenance et procédure :
      tests/donnees_flux/LISEZMOI.md). Seuls les champs que deux exécutions de la MÊME version ne
      reproduisent pas sont neutralisés, avant la comparaison : les coûts mesurés en ms (`couts_ms`, `duree_s`, `chargement_ms`,
      `ms_par_document`) et `versions.regles` (l'empreinte des sources du noyau, dont oedipamaas.pl : elle change avec tout changement de ce
      fichier, par construction). Tout le reste est comparé octet pour octet : codes, preuves, statuts, versions, ordre, erreurs.

      PROJECTION 1.3 -> 1.2 (F-27). La commande écrit désormais le protocole 1.3 (spécification F-27, § 4 et avenant § 7), puis la 1.4 (D0, A1 : la 1.3 plus declarations, figure et documents_sans_description, que la projection retire), puis la 1.5 (D0-b, D-r : la 1.4 plus lecture, versions.marqueurs_recit et documents_par_ancrage, que la projection retire aussi), la 1.7 (deux rangs : usage.rang, rang des preuves, versions.k_rangs, que la projection retire après contrôle : rang 1 partout) et la 1.8 (deux modes : versions.second_rang, retiré après contrôle). Les références de
      tests/donnees_flux/ sont des sorties 1.2 de la version de référence SANS flux ; elles ne se régénèrent jamais d'après le code testé (LISEZMOI),
      et il n'existe pas de version de référence sans flux qui écrive la 1.3 : elles restent donc INTACTES. Les tests test_b_* comparent la référence
      à la PROJECTION 1.3 -> 1.2 de la sortie (tests/projection_1_3_vers_1_2.py : ce qu'elle retire ou réécrit, ses deux modes, sa sérialisation à
      l'identique de la commande), et un test à part (test_b_la_sortie_ne_differe_de_sa_projection_que_par_la_liste_fermee) exige que la sortie 1.3
      ne diffère de sa projection que par la liste fermée de ce que la 1.3 ajoute : une différence hors de la liste est un échec, la projection ne
      s'élargit pas pour la faire passer. Les propriétés de la projection elle-même sont testées sur des lignes synthétiques construites à
      partir de la référence (test_b_projection_*).
  (c) MÉMOIRE : elle ne croît pas avec le nombre de documents à cause des sorties. Test de charge léger : 200 documents factices
      minimes sous une pile Prolog limitée (--stack-limit=32m, plus bas que ce que retiendrait la sortie de 200 documents, et plus haut
      que ce qu'exige un document), le même réglage sur 50 documents servant de contrôle (la limite suffit à un document et à un petit
      lot). Un lot qui garderait toutes ses lignes en mémoire dépasse la limite avant la fin.

  (d) AGRÉGATS DU MANIFESTE : les agrégats de coûts par phase (nombre, somme, moyenne, médiane, max) sont RECALCULÉS depuis les `couts_ms`
      des lignes du fichier de sortie (les documents sans erreur, ceux qui ont des coûts mesurés) ; le `sha256_sortie` du manifeste est le
      sha256 du fichier de sortie ; les comptes (documents, erreurs, incomplets, codes) sont ceux des lignes. Aucune valeur n'est neutralisée
      sans comparaison.
  (e) CAS LIMITES du lot, avec leur sortie, résumé, manifeste et code de sortie (docs/INTEGRATION_NOYAU.md, § 3 ; en-tête de oedipamaas.pl) :
      lot vide, lot de lignes blanches, lot dont toutes les lignes sont en erreur d'entrée, lot dont tous les documents sont en
      erreur_interne, documents incomplets (budget épuisé, garde dure), code de sortie 1 (erreur_interne) et 0 (erreurs d'entrée, incomplets).
      Les pannes viennent de tests/commande_flux_panne.pl (enveloppes posées de l'extérieur : le code de production n'a aucun crochet).
  (f) EXCEPTION EN PLEIN LOT (hors de la garde par document, ici une écriture qui échoue) : le fichier de sortie S et le manifeste d'un
      lancement précédent réussi sur le même chemin restent intacts et cohérents entre eux ; S n'a aucune ligne partielle ; S.partiel existe
      et ne contient que des lignes JSON complètes ; un S.partiel laissé par un lancement précédent est écrasé au démarrage ; à une fin normale,
      S.partiel n'existe plus.

Les valeurs attendues viennent de la spécification (ordre, présence, limites) et des fichiers de référence de tests/donnees_flux/, jamais
d'une sortie du moteur modifié.

Prérequis : ceux de tests/test_chaine_ci.py (swipl, janus-swi, bash, UDPipe et ses modèles). Sans eux, SAUTÉ ; avec OEDIPAMAAS_CI_CHAINE=1,
un prérequis absent est un ÉCHEC. OEDIPAMAAS_CI_BASE : une base déjà construite (outils/ci/construire_base_ci.sh)."""
import copy
import gzip
import hashlib
import json
import os
import re
import shutil
import subprocess
import time
from collections import Counter
from pathlib import Path

import pytest

import projection_1_3_vers_1_2 as proj      # la projection 1.3 -> 1.2 de la sortie (F-27), pour comparer aux références 1.2
import test_chaine_ci as chaine_ci          # les prérequis et la construction de la base de la CI : les mêmes

RACINE = Path(__file__).resolve().parents[1]
FLUX = RACINE / "tests" / "donnees_flux"
COMMANDE = RACINE / "oedipamaas" / "socle" / "commande.pl"
OBSERVATEUR = RACINE / "tests" / "commande_flux_observateur.pl"
PANNE = RACINE / "tests" / "commande_flux_panne.pl"
PROTOCOLE_PL = RACINE / "oedipamaas" / "socle" / "protocole.pl"
DESCRIPTIONS = "tests/donnees_ci/textes/descriptions.jsonl"
FAUTES = "tests/donnees_flux/entree_avec_fautes.jsonl"
ENV = {**os.environ, "LANG": "C.UTF-8", "LC_ALL": "C.UTF-8"}
ENV.pop("OEDIPAMAAS_INDEX_PERIME", None)
PILE = "32m"                      # (c) : la limite des piles Prolog, pour 200 documents

# --- la neutralisation (b), la seule : ce que deux exécutions de la même version ne reproduisent pas ---------------------------------
RE_COUTS = re.compile(r'"couts_ms":\s*\{[^{}]*\}')
RE_REGLES = re.compile(r'"regles":\s*"sha256:[0-9a-f]{64}"')
CHAMPS_MESURES_RECAP = ("chargement_ms", "ms_par_document")
CHAMPS_MESURES_MANIFESTE = ("couts_ms", "duree_s", "sha256_sortie")


def normaliser_texte(texte):
    """Une sortie JSONL (ou une ligne) : les coûts en ms et l'empreinte des sources du noyau remplacés par des marques ; le reste intact."""
    return RE_REGLES.sub('"regles": "<empreinte-des-sources>"', RE_COUTS.sub('"couts_ms": "<mesure>"', texte))


def normaliser_manifeste(m):
    m = {k: v for k, v in m.items() if k not in CHAMPS_MESURES_MANIFESTE}
    if isinstance(m.get("versions"), dict):
        m["versions"] = {k: v for k, v in m["versions"].items() if k != "regles"}
    return m


def normaliser_recap(r):
    return {k: v for k, v in r.items() if k not in CHAMPS_MESURES_RECAP}


# --- la base de la CI et la commande ----------------------------------------------------------------------------------------------------
@pytest.fixture(scope="module")
def base(tmp_path_factory):
    manques = chaine_ci.prerequis_manquants()
    if manques:
        message = "commande en flux sur extraits : " + " ; ".join(manques)
        if chaine_ci.OBLIGATOIRE:
            pytest.fail(message + " (OEDIPAMAAS_CI_CHAINE=1 : un prérequis absent est un échec)", pytrace=False)
        pytest.skip(message)
    b = os.environ.get("OEDIPAMAAS_CI_BASE", "")
    if b and (Path(b) / "requetes_index.pl").exists():
        return Path(b)
    dossier = tmp_path_factory.mktemp("base_flux") / "base"
    r = subprocess.run(["bash", str(chaine_ci.CONSTRUIRE_BASE), str(dossier)], capture_output=True, text=True, env=ENV, cwd=RACINE,
                       timeout=1800)
    assert r.returncode == 0, "construction de la base :\n" + r.stdout[-3000:] + r.stderr[-3000:]
    return dossier


def commande(args, *, entree_programme=COMMANDE, pile=None, timeout=900, extra_env=None, avant=()):
    cmd = ["swipl", *([f"--stack-limit={pile}"] if pile else []), str(entree_programme), *avant, *args]
    return subprocess.run(cmd, capture_output=True, text=True, cwd=RACINE, env={**ENV, **(extra_env or {})}, timeout=timeout)


def lire_gz(nom):
    return gzip.decompress((FLUX / nom).read_bytes()).decode("utf-8")


# =====================================================================================================================================
# (b) la sortie complète est celle de la version de référence, octet pour octet (hors mesures)
# =====================================================================================================================================

LOTS = {"descriptions_ci": DESCRIPTIONS, "avec_fautes": FAUTES}


@pytest.fixture(scope="module")
def lots(base, tmp_path_factory):
    d = tmp_path_factory.mktemp("lots_flux")
    resultats = {}
    for nom, entree in LOTS.items():
        sortie = d / f"{nom}.jsonl"
        p = commande(["--base", str(base), "--entree", entree, "--sortie", str(sortie)])
        resultats[nom] = (p, sortie)
    return resultats


@pytest.mark.parametrize("nom", sorted(LOTS))
def test_b_la_commande_rend_le_code_0_et_la_sortie_existe(lots, nom):
    p, sortie = lots[nom]
    assert p.returncode == 0, p.stdout[-1500:] + p.stderr[-1500:]
    assert sortie.is_file() and sortie.with_suffix(".manifeste.json").is_file()


@pytest.mark.parametrize("nom", sorted(LOTS))
def test_b_la_sortie_est_identique_a_la_reference_octet_pour_octet(lots, nom):
    """Positif : la PROJECTION 1.3 -> 1.2 de la sortie JSONL, normalisée (seules les mesures et l'empreinte des sources neutralisées), est égale,
    octet pour octet, à la référence 1.2 produite par c5f8ca7 fusionné avec c6745e4 (main) puis augmenté de F-5 (a), du lot 1 (L11s), du lot 2 (C15 à C19), du lot 3 (C20, C21) et du lot D2 de la campagne B (clés parasites des listes de noms), sans le flux
    (provenance : tests/donnees_flux/LISEZMOI.md). La projection est celle du mode strict : elle ne fait que retirer ce que la 1.3 ajoute (F-27 ; voir le
    docstring du module et celui de tests/projection_1_3_vers_1_2.py)."""
    _, sortie = lots[nom]
    obtenu = normaliser_texte(proj.projeter_texte(sortie.read_bytes().decode("utf-8"))).encode("utf-8")
    attendu = lire_gz(f"sortie_reference_{nom}.jsonl.gz").encode("utf-8")
    if obtenu != attendu:
        lo, la = obtenu.decode("utf-8").splitlines(), attendu.decode("utf-8").splitlines()
        premiere = next((i for i, (x, y) in enumerate(zip(lo, la)) if x != y), min(len(lo), len(la)))
        pytest.fail(f"{nom} : la sortie diffère de la référence ; {len(lo)} lignes obtenues, {len(la)} attendues ; "
                    f"première ligne différente : {premiere + 1}")


@pytest.mark.parametrize("nom", sorted(LOTS))
def test_b_le_manifeste_et_le_recapitulatif_sont_ceux_de_la_reference(lots, nom):
    p, sortie = lots[nom]
    manifeste = json.loads(sortie.with_suffix(".manifeste.json").read_text(encoding="utf-8"))
    attendu = json.loads((FLUX / f"manifeste_reference_{nom}.json").read_text(encoding="utf-8"))
    assert normaliser_manifeste(proj.projeter_manifeste(manifeste)) == attendu       # la référence est en 1.2 : projection 1.3 -> 1.2
    # le manifeste dit l'empreinte du fichier de sortie QUE LA COMMANDE A ÉCRIT (cohérence interne, pas une valeur de référence)
    assert manifeste["sha256_sortie"] == hashlib.sha256(sortie.read_bytes()).hexdigest()
    recap = json.loads(p.stdout.strip().splitlines()[-1])
    assert normaliser_recap(recap) == json.loads((FLUX / f"recapitulatif_reference_{nom}.json").read_text(encoding="utf-8"))


def test_b_le_mode_texte_est_celui_de_la_reference(base):
    """Le mode un seul document (--texte) : sa ligne va sur la sortie standard ; sa projection 1.3 -> 1.2 est identique à la référence."""
    p = commande(["--base", str(base), "--texte", "A hermit prays beside a sleeping lion.", "--langue", "en"])
    assert p.returncode == 0, p.stdout[-1500:] + p.stderr[-1500:]
    assert normaliser_texte(proj.projeter_texte(p.stdout)) == lire_gz("sortie_reference_texte.jsonl.gz")


def test_b_negatif_la_neutralisation_ne_masque_que_les_mesures():
    """Négatif, sur la référence elle-même : changer un code, un statut ou l'ordre est vu ; changer un coût ou l'empreinte ne l'est pas."""
    ref = lire_gz("sortie_reference_descriptions_ci.jsonl.gz")
    ligne = ref.splitlines()[0]
    assert '"couts_ms": "<mesure>"' in ligne and '"regles": "<empreinte-des-sources>"' in ligne
    # un coût ou l'empreinte des sources change : la neutralisation les égalise
    autre = re.sub(r'"couts_ms": "<mesure>"', '"couts_ms": {"lecture":1.5}', ligne)
    autre = autre.replace('"regles": "<empreinte-des-sources>"', '"regles":"sha256:' + "0" * 64 + '"')
    assert normaliser_texte(autre) == ligne
    # le contenu change : la neutralisation ne l'égalise pas
    for avant, apres in (('"notation":', '"notation ":'), ('"statut":"', '"statut":"x'), ('"erreur":null', '"erreur":"x"')):
        if avant in ligne:
            assert normaliser_texte(ligne.replace(avant, apres, 1)) != ligne, avant
    lignes = ref.splitlines()
    assert normaliser_texte("\n".join(reversed(lignes))) != "\n".join(lignes)       # l'ordre des documents compte


def test_b_la_reference_est_bien_formee():
    """Limite : les fichiers de référence sont complets (nombre de lignes, ordre des identifiants de l'entrée)."""
    entree = [json.loads(l) for l in (RACINE / DESCRIPTIONS).read_text(encoding="utf-8").splitlines() if l.strip()]
    lignes = [json.loads(l) for l in lire_gz("sortie_reference_descriptions_ci.jsonl.gz").splitlines()]
    assert [l["document"] for l in lignes] == [d["id"] for d in entree]
    fautes = [json.loads(l) for l in lire_gz("sortie_reference_avec_fautes.jsonl.gz").splitlines()]
    assert [(l["document"], (l["erreur"] or {}).get("code")) for l in fautes] == [
        ("ok-1", None), (None, "ligne_illisible"), ("sans-texte", "texte_absent"), (None, "id_manquant"), ("ok-2", None), ("fr-1", None)]


# --- (b) la projection 1.3 -> 1.2 : la liste fermée, et les propriétés de la projection elle-même -------------------------------------

def chemins_des_differences(a, b, chemin=""):
    """Les chemins (indices de liste remplacés par []) où deux valeurs JSON diffèrent : clé présente d'un seul côté, valeur différente,
    listes de longueurs différentes (le chemin de la liste)."""
    if isinstance(a, dict) and isinstance(b, dict):
        out = set()
        for k in set(a) | set(b):
            sous = f"{chemin}.{k}" if chemin else k
            if k not in a or k not in b:
                out.add(sous)
            else:
                out |= chemins_des_differences(a[k], b[k], sous)
        return out
    if isinstance(a, list) and isinstance(b, list):
        if len(a) != len(b):
            return {chemin}
        out = set()
        for x, y in zip(a, b):
            out |= chemins_des_differences(x, y, chemin + "[]")
        return out
    return set() if (type(a) is type(b) and a == b) else {chemin}


# Pour un calcul complet (aucune interruption), tout ce que la 1.3 change : (liste fermée, § 4 de la spécification F-27)
DIFFERENCES_PERMISES_DOCUMENT = {"protocole", "qualification", "complet_diagnostic", "interruption_diagnostique",
                                 "codes[].complet_diagnostic", "codes[].satisfaction.necessaire_etat",
                                 "lecture", "versions.marqueurs_recit",      # D0-b, D-r : la 1.5 ajoute `lecture` et versions.marqueurs_recit
                                 "versions.k_rangs", "codes[].usage.rang", "codes[].satisfaction.preuves[].rang",      # deux rangs : la 1.7
                                 "versions.second_rang",                                                             # deux modes : la 1.8
                                 "versions.politique", "codes[].usage.sans_lien_lexical",                            # politique et témoins : la 1.9
                                 "codes[].satisfaction.preuves[].temoins", "codes[].satisfaction.preuves[].type_preuve",
                                 "codes[].satisfaction.preuves[].sans_lien_lexical",
                                 "codes[].categorie", "codes[].satisfaction.preuves[].identites", "codes[].versions_libelle",    # la 1.10
                                 "codes[].satisfaction.preuves[].meme_sens_suppose"}                                # la 1.11
DIFFERENCES_PERMISES_MANIFESTE = {"protocole", "incomplets_diagnostiques", "documents_sans_description",      # D0 (A1, C3) : la 1.4 ajoute le compteur
                                  "documents_par_ancrage", "versions.marqueurs_recit",                          # D0-b, D-r : la 1.5 ajoute le compteur par ancrage et la liste M
                                  "versions.k_rangs",                                                             # deux rangs : la 1.7
                                  "versions.second_rang",                                                         # deux modes : la 1.8
                                  "versions.politique",                                                            # la 1.9
                                  "codes_par_categorie"}                                                           # la 1.10


@pytest.mark.parametrize("nom", sorted(LOTS))
def test_b_la_sortie_ne_differe_de_sa_projection_que_par_la_liste_fermee(lots, nom):
    """Liste fermée : la sortie 1.3 et sa projection ne diffèrent QUE par `protocole` (1.3 / 1.2), la phrase de la 1.3 en fin de `qualification`,
    `complet_diagnostic`, `interruption_diagnostique`, `codes[].complet_diagnostic`, `codes[].satisfaction.necessaire_etat` (ces quatre dernières
    présentes d'un seul côté) ; le manifeste, que par `protocole` et `incomplets_diagnostiques`. Toute autre différence (un code, un statut, une
    preuve, `complet`, une exploitabilité, `necessaire`, `ecartes`...) est un échec : la projection ne s'élargit pas. Les lots sont complets
    (aucune interruption) : `complet`, `exploitable` et `necessaire` sont donc égaux des deux côtés (I-F27-2)."""
    p, sortie = lots[nom]
    obtenues = [json.loads(l) for l in sortie.read_text(encoding="utf-8").splitlines()]
    projetees = [proj.projeter_ligne(l) for l in obtenues]
    assert len(obtenues) == len(projetees) > 0
    vues = set()
    for o, q in zip(obtenues, projetees):
        diff = chemins_des_differences(o, q)
        assert diff <= DIFFERENCES_PERMISES_DOCUMENT, f"{o['document']!r} : différences hors de la liste fermée : {sorted(diff - DIFFERENCES_PERMISES_DOCUMENT)}"
        vues |= diff
        # D0 (A2, A1-3) : ces lots n'ont aucun titre ; declarations et figure n'y paraissent pas (leur apparition sur un document sans titre est un échec)
        assert "declarations" not in o and "figure" not in o, o["document"]
        assert (o["protocole"], q["protocole"]) == ("1.11", "1.2")     # la commande écrit la 1.11
        if o["erreur"] is None:
            assert o["versions"]["k_rangs"] == "absents", o["document"]    # le K de la CI ne publie pas rang_relation/2
            assert o["versions"]["second_rang"] == "sans_objet", o["document"]    # ni de manifeste (adaptateur historique)
        assert o["qualification"] == q["qualification"] + " " + proj.PHRASE_QUALIFICATION_1_3
        assert "complet_diagnostic" not in q and "interruption_diagnostique" not in q
        assert q["complet"] == o["complet"]                              # couplé = décisionnel quand rien n'est interrompu
    # la liste est atteinte : chaque différence permise est vue (une projection qui n'ôterait rien serait inutile, une sortie qui n'ajouterait
    # rien ne serait pas la 1.3) ; les champs des codes seulement si le lot a des codes
    assert {"protocole", "qualification", "complet_diagnostic", "interruption_diagnostique"} <= vues
    if any(l.get("codes") for l in obtenues):
        assert {"codes[].complet_diagnostic", "codes[].satisfaction.necessaire_etat"} <= vues
    m = json.loads(sortie.with_suffix(".manifeste.json").read_text(encoding="utf-8"))
    dm = chemins_des_differences(m, proj.projeter_manifeste(m))
    assert dm == DIFFERENCES_PERMISES_MANIFESTE, dm
    assert m["incomplets_diagnostiques"] == 0
    assert m["documents_sans_description"] == 0      # D0 (A1, C3) : aucun document de ces lots n'est sans description


def test_b_la_serialisation_de_la_projection_est_celle_de_la_commande(lots):
    """La relecture-réécriture par tests/serialiser_ligne_json.pl (json_write_dict, width(0)) d'une VRAIE sortie de la commande est identique,
    octet pour octet, à cette sortie : la comparaison à la référence reste octet pour octet, sans reproduire la mise en forme en Python."""
    for nom in sorted(LOTS):
        brut = lots[nom][1].read_bytes().decode("utf-8")
        assert proj.serialiser_comme_la_commande([json.loads(l) for l in brut.splitlines()]) == brut, nom


def test_b_la_serialisation_ne_perd_rien_et_est_stable():
    """Limite : des chaînes à échapper (guillemet, barre oblique inverse, saut de ligne, tabulation, accents, caractère hors plan de base), une liste
    et un objet vides, des valeurs nulles et booléennes : rien ne se perd à la relecture, et la réécriture est stable (point fixe)."""
    ligne = {"a": 'guillemet " barre \\ ligne\nsuivante\ttab é ç œ 😀', "b": [], "c": {}, "d": None, "e": [True, False, None, 1, 2.5], "f": {"x": [{"y": []}]}}
    texte = proj.serialiser_comme_la_commande([ligne])
    assert json.loads(texte) == ligne
    assert proj.serialiser_comme_la_commande([json.loads(texte)]) == texte
    assert texte.endswith("\n") and texte.count("\n") == 1


def ligne_1_3_depuis_la_reference(i=0, nom="descriptions_ci"):
    """Une ligne 1.3 SYNTHÉTIQUE : la ligne i de la référence 1.2, à laquelle on ajoute exactement ce que la 1.3 ajoute (§ 4) : protocole 1.3,
    la phrase de qualification, `complet_diagnostic` vrai, `interruption_diagnostique` null, et par code `complet_diagnostic` vrai et
    `necessaire_etat` (calculee si la nécessaire est un booléen, absente si elle est null). La projection doit rendre la référence."""
    ref = json.loads(lire_gz(f"sortie_reference_{nom}.jsonl.gz").splitlines()[i])
    ligne = copy.deepcopy(ref)
    ligne["protocole"] = "1.3"
    ligne["qualification"] += " " + proj.PHRASE_QUALIFICATION_1_3
    ligne["complet_diagnostic"], ligne["interruption_diagnostique"] = (ref["erreur"] is None), None
    for c in ligne["codes"] or []:
        c["complet_diagnostic"] = True
        c["satisfaction"]["necessaire_etat"] = "absente" if c["satisfaction"]["necessaire"] is None else "calculee"
    return ligne, ref


def test_b_projection_positif_ajouter_ce_que_la_1_3_ajoute_puis_projeter_rend_la_reference():
    """Positif, sur chaque ligne des trois références (documents, erreurs d'entrée) : 1.2 + ce que la 1.3 ajoute, projeté, redonne la 1.2 ;
    l'argument n'est pas modifié."""
    n = 0
    for nom in ("descriptions_ci", "avec_fautes", "texte"):
        for i in range(len(lire_gz(f"sortie_reference_{nom}.jsonl.gz").splitlines())):
            ligne, ref = ligne_1_3_depuis_la_reference(i, nom)
            avant = copy.deepcopy(ligne)
            assert proj.projeter_ligne(ligne) == ref
            assert ligne == avant
            n += 1
    assert n >= 17


def test_b_projection_negatif_la_projection_ne_masque_aucun_changement_de_contenu():
    """Négatif : un statut, une preuve, une exploitabilité, un ordre de codes, `necessaire`, `ecartes` modifiés dans la sortie 1.3 restent visibles
    après projection (la projection n'égalise que ce que la 1.3 ajoute)."""
    ligne, ref = ligne_1_3_depuis_la_reference(0)
    assert len(ref["codes"]) > 1 and ref["codes"][0]["satisfaction"]["preuves"]
    mutations = [
        lambda m: m["codes"][0]["satisfaction"].update(statut="etabli"),
        lambda m: m["codes"][0]["satisfaction"]["preuves"][0].update(verificateur="rejete"),
        lambda m: m["codes"][0]["exploitabilite"].update(exploitable=True),
        lambda m: m["codes"].reverse(),
        lambda m: m["codes"][0]["satisfaction"].update(necessaire=not ref["codes"][0]["satisfaction"]["necessaire"]
                                                       if ref["codes"][0]["satisfaction"]["necessaire"] is not None else True,
                                                       necessaire_etat="calculee"),
        lambda m: m.update(ecartes=[{"notation": "x"}]),
        lambda m: m["versions"].update(noyau="noyau 0.5"),
        lambda m: m.update(document="autre"),
    ]
    for mutation in mutations:
        m = copy.deepcopy(ligne)
        mutation(m)
        try:
            projetee = proj.projeter_ligne(m)
        except proj.ProjectionImpossible:       # (une mutation incohérente avec I-F27-1 est refusée : elle est vue aussi)
            continue
        assert projetee != ref


def test_b_projection_negatif_toute_cle_ou_valeur_inattendue_leve_une_erreur():
    """Négatif : chaque écart au format 1.3 attendu est une erreur (ProjectionImpossible), jamais une projection silencieuse."""
    base_ligne, _ = ligne_1_3_depuis_la_reference(0)
    erreur_ligne, _ = ligne_1_3_depuis_la_reference(1, "avec_fautes")      # une ligne en erreur d'entrée
    assert erreur_ligne["erreur"] is not None

    def casse(mutation, ligne=base_ligne):
        m = copy.deepcopy(ligne)
        mutation(m)
        with pytest.raises(proj.ProjectionImpossible):
            proj.projeter_ligne(m)

    casse(lambda m: m.update(cle_en_trop=1))
    casse(lambda m: m.pop("complet_diagnostic"))
    casse(lambda m: m.pop("interruption_diagnostique"))
    casse(lambda m: m.update(protocole="1.2"))
    casse(lambda m: m.update(protocole="2.0"))      # la 1.10 est projetable ; la 2.0 est inconnue
    casse(lambda m: m.update(qualification=m["qualification"].replace(proj.PHRASE_QUALIFICATION_1_3, "")))                 # phrase absente
    casse(lambda m: m.update(qualification=m["qualification"] + " " + proj.PHRASE_QUALIFICATION_1_3))                      # phrase deux fois
    casse(lambda m: m.update(qualification=m["qualification"] + " fin"))                                                     # pas en fin de chaîne
    casse(lambda m: m.update(qualification=m["qualification"].replace(proj.PHRASE_QUALIFICATION_1_3, proj.PHRASE_QUALIFICATION_1_3.replace("1.3", "1.4"))))
    casse(lambda m: m.update(complet_diagnostic="vrai"))                                                                     # pas un booléen
    casse(lambda m: m.update(complet="true"))
    casse(lambda m: m.update(interruption_diagnostique={"cause": "delai", "necessaires_interrompues": 0}))                  # cd vrai mais interruption dite
    casse(lambda m: m.update(interruption={"cause": "delai", "phase": "lecture"}))                                           # complet vrai mais interruption
    casse(lambda m: m["codes"][0].pop("complet_diagnostic"))
    casse(lambda m: m["codes"][0].update(autre=1))
    casse(lambda m: m["codes"][0]["satisfaction"].pop("necessaire_etat"))
    casse(lambda m: m["codes"][0]["satisfaction"].update(necessaire_etat="peut-etre"))
    casse(lambda m: m["codes"][0]["satisfaction"].update(necessaire_etat="interrompue", necessaire=False))                  # I-F27-4
    casse(lambda m: m["codes"][0]["satisfaction"].update(necessaire_etat="absente", necessaire=True))                       # I-F27-4
    casse(lambda m: m["codes"][0]["satisfaction"].update(necessaire_etat="calculee", necessaire=None))                      # I-F27-4
    casse(lambda m: m["codes"][0]["exploitabilite"].update(en_plus=1))
    casse(lambda m: m["codes"][0].update(complet=False, exploitabilite={"exploitable": True, "raison": "x"}))             # I-F27-1
    casse(lambda m: m.update(codes=None))
    casse(lambda m: m.update(erreur={"code": "x", "champ": None, "message": "m"}))                                           # erreur avec codes et complet vrai
    casse(lambda m: m.update(complet_diagnostic=True), erreur_ligne)                                                        # ligne en erreur : cd faux (A-1)
    casse(lambda m: m.update(interruption_diagnostique={"cause": "delai", "necessaires_interrompues": 0}), erreur_ligne)
    casse(lambda m: m.update(codes=[]), erreur_ligne)
    # le manifeste
    m = {"protocole": "1.3", "documents": 1, "incomplets": 0, "incomplets_diagnostiques": 0}
    for mauvais in ({**m, "protocole": "1.2"}, {k: v for k, v in m.items() if k != "incomplets_diagnostiques"}, {**m, "incomplets_diagnostiques": "0"},
                    {**m, "incomplets_diagnostiques": True}):
        with pytest.raises(proj.ProjectionImpossible):
            proj.projeter_manifeste(mauvais)
    with pytest.raises(proj.ProjectionImpossible):                       # mode strict : des incomplets diagnostiques ne se projettent pas en 1.2 fidèle
        proj.projeter_manifeste({**m, "incomplets_diagnostiques": 2})
    # la ligne en erreur valide passe
    assert proj.projeter_ligne(erreur_ligne)["protocole"] == "1.2"


def test_b_projection_1_4_retire_declarations_et_refuse_figure_et_ces_champs_dans_une_1_3():
    """D0 (A1, V1 ; A2, A1-2). Positif : une ligne 1.4 qui porte `declarations` (avec ou sans `titre_texte`) et une description (des codes, aucun
    `figure`) se projette comme la même ligne 1.3 ; un manifeste 1.4 dont `documents_sans_description` vaut 0 comme le manifeste 1.3 (au-dessus de 0 : erreur). Négatif : une ligne qui
    porte `figure` (« sans_description ») lève ProjectionImpossible, même parfaitement formée : la 1.2 ne sait pas dire « rien n'a été lu », et projeter
    un document complet sans code serait l'inférence interdite (C9). `declarations`, `figure` dans une ligne 1.3, `documents_sans_description` dans un
    manifeste 1.3, un compteur hors bornes, un `declarations` mal formé sont aussi des erreurs, jamais une projection silencieuse."""
    l13, ref = ligne_1_3_depuis_la_reference(0)
    assert l13["codes"], "la ligne de départ doit avoir des codes (une description analysée)"
    attendu = proj.projeter_ligne(l13)
    for decl in ({"titre": "Un titre"}, {"titre": "Un titre", "titre_texte": "Autre texte"}):
        l14 = {**copy.deepcopy(l13), "protocole": "1.4", "declarations": decl}
        assert proj.projeter_ligne(l14) == attendu
    avec = {**copy.deepcopy(l13), "declarations": {"titre": "Un titre"}}                 # 1.3 + declarations : refusé
    for mauvais in (avec, {**copy.deepcopy(l13), "figure": "sans_description"}):
        with pytest.raises(proj.ProjectionImpossible):
            proj.projeter_ligne(mauvais)
    l14 = {**copy.deepcopy(l13), "protocole": "1.4"}
    # une ligne sans_description parfaitement formée : sans code, complète, coûts nuls, declarations présent : refusée à cause de `figure`
    figure_bien_formee = {**l14, "codes": [], "ecartes": [], "complet": True, "complet_diagnostic": True, "interruption": None,
                          "interruption_diagnostique": None, "diagnostic": None, "declarations": {"titre": "Un titre"}, "figure": "sans_description",
                          "couts_ms": {k: 0.0 for k in ("lecture", "compilation", "indexation", "raisonnement", "verification")}}
    with pytest.raises(proj.ProjectionImpossible):
        proj.projeter_ligne(figure_bien_formee)
    for mauvais in ({**l14, "figure": "sans_description"},                                  # figure sans declarations
                    {**l14, "declarations": {"titre": "t"}, "figure": "autre"},
                    {**figure_bien_formee, "codes": l13["codes"]},                          # figure avec des codes
                    {**figure_bien_formee, "diagnostic": {"sans_suffisante": ["11H"], "preuves_avant_interruption": []}},
                    {**figure_bien_formee, "couts_ms": {**figure_bien_formee["couts_ms"], "lecture": 3.0}},
                    {**l14, "declarations": {"titre": ""}},
                    {**l14, "declarations": {"titre": "t", "titre_texte": "t"}},          # titre_texte doit différer
                    {**l14, "declarations": {"titre": "t", "autre": "x"}}):
        with pytest.raises(proj.ProjectionImpossible):
            proj.projeter_ligne(mauvais)
    m13 = {"protocole": "1.3", "documents": 3, "incomplets": 0, "incomplets_diagnostiques": 0}
    assert proj.projeter_manifeste({**m13, "protocole": "1.4", "documents_sans_description": 0}) == proj.projeter_manifeste(m13)     # limite : 0 se projette
    for n in (1, 2, 3):                      # A2 : un manifeste 1.4 qui compte des documents sans description n'a pas de projection (la 1.2 ne dit pas « rien n'a été lu »)
        with pytest.raises(proj.ProjectionImpossible):
            proj.projeter_manifeste({**m13, "protocole": "1.4", "documents_sans_description": n})
    for mauvais in ({**m13, "documents_sans_description": 1},                              # 1.3 + compteur
                    {**m13, "protocole": "1.4"},                                           # 1.4 sans compteur
                    {**m13, "protocole": "1.4", "documents_sans_description": 4},          # plus que de documents
                    {**m13, "protocole": "1.4", "documents_sans_description": -1},
                    {**m13, "protocole": "1.4", "documents_sans_description": True}):
        with pytest.raises(proj.ProjectionImpossible):
            proj.projeter_manifeste(mauvais)


def test_b_projection_negatif_le_mode_strict_refuse_ce_que_la_1_2_ne_dit_pas_a_l_identique():
    """Négatif : en mode strict, un document ou un code incomplet au seul sens diagnostique n'est pas projeté (en 1.2 le code serait `incomplet`,
    avec un autre statut : I-F27-3) ; seule la vue couplée (vue_couplee=True) le projette."""
    ligne, _ = ligne_1_3_depuis_la_reference(0)
    ligne["complet_diagnostic"] = False
    ligne["interruption_diagnostique"] = {"cause": "budget", "necessaires_interrompues": 1}
    with pytest.raises(proj.ProjectionImpossible):
        proj.projeter_ligne(ligne)
    proj.projeter_ligne(ligne, vue_couplee=True)
    ligne, _ = ligne_1_3_depuis_la_reference(0)
    ligne["codes"][0]["complet_diagnostic"] = False
    ligne["codes"][0]["satisfaction"].update(necessaire_etat="interrompue", necessaire=True)
    with pytest.raises(proj.ProjectionImpossible):
        proj.projeter_ligne(ligne)


def test_b_projection_limite_la_vue_couplee_du_4_et_de_l_avenant_A_4():
    """Limite : la vue couplée (§ 4 : complet 1.2 = complet ET complet_diagnostic ; exploitable 1.2 = exploitable ET complet_diagnostic du code et
    du document ; avenant A-4 : nécessaire null pour un code incomplet, interruption, ecartes et sans_suffisante du document incomplet)."""
    def exploitable_synthetique():
        ligne, _ = ligne_1_3_depuis_la_reference(0)
        ligne["diagnostic"] = {"sans_suffisante": ["11Q331"], "preuves_avant_interruption": []}
        ligne["ecartes"] = [{"notation": "x"}]
        for c in ligne["codes"]:                                         # tous les codes : établis, exploitables, nécessaire calculée vraie
            c["satisfaction"].update(necessaire=True, necessaire_etat="calculee")
            c["exploitabilite"] = {"exploitable": True, "raison": "etabli, complet, sans hypothèse, compilation complète"}
        return ligne

    # (1) un seul code a sa nécessaire interrompue : lui seul perd complet, nécessaire, exploitabilité ; le document est incomplet (couplé)
    ligne = exploitable_synthetique()
    ligne["complet_diagnostic"] = False
    ligne["interruption_diagnostique"] = {"cause": "delai", "necessaires_interrompues": 1}
    ligne["codes"][0]["complet_diagnostic"] = False
    ligne["codes"][0]["satisfaction"].update(necessaire_etat="interrompue", necessaire=True)
    q = proj.projeter_ligne(ligne, vue_couplee=True)
    assert q["complet"] is False and q["interruption"] == {"cause": "delai", "phase": "satisfaction"}
    assert q["ecartes"] is None and q["diagnostic"]["sans_suffisante"] is None and q["diagnostic"]["preuves_avant_interruption"] == []
    assert "complet_diagnostic" not in q and "interruption_diagnostique" not in q
    assert q["codes"][0]["complet"] is False and q["codes"][0]["satisfaction"]["necessaire"] is None
    assert q["codes"][0]["exploitabilite"] == {"exploitable": False, "raison": "code incomplet"}
    assert "necessaire_etat" not in q["codes"][0]["satisfaction"] and "complet_diagnostic" not in q["codes"][0]
    # les autres codes (leur seule Q_n est complète) : complets, nécessaire gardée, mais non exploitables (le DOCUMENT est incomplet en 1.2)
    for c in q["codes"][1:]:
        assert c["complet"] is True and c["satisfaction"]["necessaire"] is True
        assert c["exploitabilite"] == {"exploitable": False, "raison": "document incomplet"}
    assert len(q["codes"]) > 1
    # statuts et preuves restent ceux de la 1.3 (la vue ne les réécrit pas)
    assert [c["satisfaction"]["statut"] for c in q["codes"]] == [c["satisfaction"]["statut"] for c in ligne["codes"]]
    assert [c["satisfaction"]["preuves"] for c in q["codes"]] == [c["satisfaction"]["preuves"] for c in ligne["codes"]]

    # (2) document complet partout au sens diagnostique : la vue est l'identité (hors champs retirés) ; l'exploitabilité est gardée
    ligne = exploitable_synthetique()
    q = proj.projeter_ligne(ligne, vue_couplee=True)
    assert q["complet"] is True and q["interruption"] is None and q["ecartes"] == [{"notation": "x"}]
    assert q["diagnostic"]["sans_suffisante"] == ["11Q331"]
    assert all(c["exploitabilite"]["exploitable"] is True and c["satisfaction"]["necessaire"] is True for c in q["codes"])

    # (3) une exploitabilité déjà fausse garde sa raison ; une interruption décisionnelle (complet faux) reste celle du document
    ligne = exploitable_synthetique()
    ligne["complet"], ligne["interruption"], ligne["ecartes"] = False, {"cause": "budget", "phase": "verification"}, None
    ligne["diagnostic"]["sans_suffisante"] = None
    ligne["complet_diagnostic"], ligne["interruption_diagnostique"] = False, {"cause": "delai", "necessaires_interrompues": 0}
    for c in ligne["codes"]:
        c["complet"], c["complet_diagnostic"] = False, False
        c["satisfaction"].update(necessaire=None, necessaire_etat="interrompue")
        c["exploitabilite"] = {"exploitable": False, "raison": "code incomplet"}
    q = proj.projeter_ligne(ligne, vue_couplee=True)
    assert q["interruption"] == {"cause": "budget", "phase": "verification"} and q["complet"] is False
    assert all(c["exploitabilite"] == {"exploitable": False, "raison": "code incomplet"} and c["complet"] is False for c in q["codes"])

    # (4) un document sans code (A-1 : interrompu avant toute nécessaire) : complet 1.2 faux, aucun code à projeter
    ligne = exploitable_synthetique()
    ligne.update(complet=False, interruption={"cause": "delai", "phase": "lecture"}, ecartes=None, codes=[],
                 complet_diagnostic=False, interruption_diagnostique={"cause": "delai", "necessaires_interrompues": 0})
    q = proj.projeter_ligne(ligne, vue_couplee=True)
    assert q["codes"] == [] and q["complet"] is False and q["interruption"] == {"cause": "delai", "phase": "lecture"}

    # (5) le manifeste couplé : incomplets 1.2 = incomplets + incomplets_diagnostiques
    m = {"protocole": "1.3", "documents": 5, "incomplets": 1, "incomplets_diagnostiques": 2, "erreurs": 0}
    assert proj.projeter_manifeste(m, vue_couplee=True) == {"protocole": "1.2", "documents": 5, "incomplets": 3, "erreurs": 0}


# =====================================================================================================================================
# (a) chaque document est écrit AVANT que le suivant ne soit traité
# =====================================================================================================================================

def lancer_observe(base, entree, sortie, journal):
    """Lance la commande sous l'observateur ; rend, pour chaque appel du noyau, (N, M) : N lignes complètes dans S.partiel (où la commande
    écrit et vide chaque ligne pendant le lot), M lignes complètes dans S (-1 : S n'existe pas)."""
    p = commande(["--base", str(base), "--entree", str(entree), "--sortie", str(sortie)], entree_programme=OBSERVATEUR,
                 avant=["--"], extra_env={"OEDIPAMAAS_FLUX_JOURNAL": str(journal)})
    assert p.returncode == 0, p.stdout[-1500:] + p.stderr[-1500:]
    return [tuple(int(x) for x in l.split()) for l in journal.read_text().splitlines()]


def test_a_chaque_document_est_ecrit_avant_le_suivant_sur_trois_documents(base, tmp_path):
    """Positif : trois petits documents valides. Avant le calcul du i-ième, i-1 lignes complètes sont déjà sur le disque, dans S.partiel (la
    commande écrit dans S.partiel pendant le lot, S n'apparaît qu'à la fin normale)."""
    entree = tmp_path / "trois.jsonl"
    entree.write_text("".join((RACINE / DESCRIPTIONS).read_text(encoding="utf-8").splitlines(keepends=True)[:3]), encoding="utf-8")
    sortie, journal = tmp_path / "trois.sortie.jsonl", tmp_path / "journal.txt"
    appels = lancer_observe(base, entree, sortie, journal)
    assert len(appels) >= 3, f"l'observateur n'a vu que {len(appels)} appels du noyau : {appels}"
    assert [n for n, _ in appels[-3:]] == [0, 1, 2], (
        f"lignes complètes dans S.partiel au début de chacun des trois documents : {[n for n, _ in appels[-3:]]} ; attendu [0, 1, 2] "
        f"(une sortie écrite à la fin, ou gardée en tampon, donne [0, 0, 0])")
    lignes = sortie.read_text(encoding="utf-8").splitlines()
    assert [json.loads(l)["document"] for l in lignes] == ["en-01", "en-02", "en-03"]
    assert not partiel_de(sortie).exists()                                  # fin normale : S.partiel renommé en S


def test_a_S_n_existe_pas_pendant_le_lot_ou_garde_son_contenu_precedent(base, tmp_path):
    """Pendant le lot, S n'apparaît pas (aucun lancement précédent : M = -1 à chaque document) ou garde son contenu précédent (deux lignes
    d'un lancement précédent : M = 2 à chaque document) ; à la fin normale, S est la sortie du lot."""
    entree = tmp_path / "trois.jsonl"
    entree.write_text("".join((RACINE / DESCRIPTIONS).read_text(encoding="utf-8").splitlines(keepends=True)[:3]), encoding="utf-8")
    sortie, journal = tmp_path / "neuf.sortie.jsonl", tmp_path / "journal.txt"
    appels = lancer_observe(base, entree, sortie, journal)
    assert [m for _, m in appels] == [-1] * len(appels), f"S existe pendant le lot : {appels}"
    assert len(sortie.read_text(encoding="utf-8").splitlines()) == 3
    precedent = tmp_path / "precedent.sortie.jsonl"
    precedent.write_text('{"document": "ancien-1"}\n{"document": "ancien-2"}\n', encoding="utf-8")
    appels = lancer_observe(base, entree, precedent, journal)
    assert [m for _, m in appels] == [2] * len(appels), f"S a changé pendant le lot : {appels}"
    assert [json.loads(l)["document"] for l in precedent.read_text(encoding="utf-8").splitlines()] == ["en-01", "en-02", "en-03"]


def test_a_les_lignes_d_erreur_sont_ecrites_dans_l_ordre_avant_le_document_suivant(base, tmp_path):
    """Limite : des lignes en erreur (illisible, texte absent, id manquant) et une ligne vide entre les documents valides. Chaque ligne
    d'entrée non vide donne une ligne de sortie à sa place, déjà dans S.partiel au document suivant : ok-1 (0 ligne avant), ok-2 (4 : ok-1
    et trois erreurs), fr-1 (5)."""
    sortie, journal = tmp_path / "fautes.sortie.jsonl", tmp_path / "journal.txt"
    appels = lancer_observe(base, RACINE / FAUTES, sortie, journal)
    assert len(appels) >= 3
    assert [n for n, _ in appels[-3:]] == [0, 4, 5], f"lignes complètes dans S.partiel au début de ok-1, ok-2, fr-1 : {appels[-3:]} ; attendu [0, 4, 5]"
    assert len(sortie.read_text(encoding="utf-8").splitlines()) == 6


def test_a_negatif_l_observateur_voit_l_etat_du_disque(base, tmp_path):
    """Négatif (l'observateur n'est pas aveugle) : sans --sortie (mode --texte), il relève (-1, -1) ; avec un lot d'un document, S.partiel est
    ouvert mais vide au premier document (0) et le journal a une entrée par appel du noyau, échauffements compris."""
    entree = tmp_path / "un.jsonl"
    entree.write_text(json.dumps({"id": "x", "texte": "A lion lies down.", "langue": "en", "genre": "description"}) + "\n",
                      encoding="utf-8")
    sortie, journal = tmp_path / "un.sortie.jsonl", tmp_path / "journal.txt"
    appels = lancer_observe(base, entree, sortie, journal)
    assert appels[-1][0] == 0 and min(n for n, _ in appels) >= 0
    assert len(appels) <= 2          # au plus un échauffement (une langue) et le document
    assert len(sortie.read_text(encoding="utf-8").splitlines()) == 1
    p = commande(["--base", str(base), "--texte", "A lion lies down.", "--langue", "en"], entree_programme=OBSERVATEUR, avant=["--"],
                 extra_env={"OEDIPAMAAS_FLUX_JOURNAL": str(journal)})
    assert p.returncode == 0, p.stdout[-800:] + p.stderr[-800:]
    vus = [tuple(int(x) for x in l.split()) for l in journal.read_text().splitlines()]
    assert vus and set(vus) == {(-1, -1)}


# =====================================================================================================================================
# (c) la mémoire ne croît pas avec le nombre de documents à cause des sorties
# =====================================================================================================================================

TEXTES_FACTICES = ["A lion lies down.", "A hermit prays.", "A woman holds a unicorn.", "A saint reads a book."]


def ecrire_documents_factices(chemin, n):
    with open(chemin, "w", encoding="utf-8") as f:
        for i in range(n):
            f.write(json.dumps({"id": f"d{i:04d}", "texte": TEXTES_FACTICES[i % len(TEXTES_FACTICES)], "langue": "en",
                                "genre": "description"}) + "\n")


@pytest.mark.parametrize("n", [50, 200])
def test_c_la_pile_limitee_suffit_quel_que_soit_le_nombre_de_documents(base, tmp_path, n):
    """200 documents minimes sous --stack-limit=32m : la commande finit (code 0), écrit 200 lignes dans l'ordre, sans dépassement de pile.
    Le lot de 50 est le contrôle : même limite, même document type ; s'il échouait, la limite serait trop basse pour un document, et
    non trop basse pour 200."""
    entree, sortie = tmp_path / "factices.jsonl", tmp_path / "factices.sortie.jsonl"
    ecrire_documents_factices(entree, n)
    t0 = time.perf_counter()
    p = commande(["--base", str(base), "--entree", str(entree), "--sortie", str(sortie)], pile=PILE)
    assert p.returncode == 0, (f"n={n}, pile {PILE}, {time.perf_counter() - t0:.0f} s : code {p.returncode}\n"
                               + (p.stderr[-800:] if "stack" in p.stderr.lower() or "Stack" in p.stderr else p.stderr[-300:]))
    lignes = sortie.read_text(encoding="utf-8").splitlines()
    assert [json.loads(l)["document"] for l in lignes] == [f"d{i:04d}" for i in range(n)]
    assert all(json.loads(l)["erreur"] is None for l in lignes)
    recap = json.loads(p.stdout.strip().splitlines()[-1])
    assert recap["documents"] == n and recap["erreurs"] == 0


# =====================================================================================================================================
# (d) les agrégats et les comptes du manifeste sont RECALCULÉS depuis les lignes de sortie ; le sha256 est celui du fichier
# =====================================================================================================================================
# Spécification : docs/INTEGRATION_NOYAU.md, § 3 : « Les coûts, par phase, dans `couts_ms` pour chaque document et en agrégat dans le manifeste
# du lot » (cinq phases, plus `chargement` à part) ; protocole.pl (c_agregat) : un agrégat porte somme, moyenne, médiane, max et documents (le
# nombre de valeurs). Les valeurs mesurées sont celles des documents SANS erreur (un document en erreur n'a pas de coût mesuré), comme le dit le
# commentaire de agregat_phase/2 dans oedipamaas.pl : la spécification ne le dit pas ailleurs (à confirmer, voir le rapport). Les coûts des lignes
# et ceux du manifeste sont arrondis au 1/1000 de ms : le recalcul s'en tient à cette précision (une moyenne, une médiane, un max : 0,0011 ;
# une somme : 0,0006 par valeur).
PHASES = ("lecture", "compilation", "indexation", "raisonnement", "verification")
CLES_AGREGAT = {"documents", "somme", "moyenne", "mediane", "max"}
SHA256_DU_VIDE = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"      # le sha256 de zéro octet (constante connue)
TOL = 0.0011


def lignes_de(sortie):
    return [json.loads(l) for l in Path(sortie).read_text(encoding="utf-8").splitlines()]


def manifeste_de(sortie):
    return json.loads(Path(sortie).with_suffix(".manifeste.json").read_text(encoding="utf-8"))


def partiel_de(sortie):
    return Path(str(sortie) + ".partiel")


def sha_du_fichier(chemin):
    return hashlib.sha256(Path(chemin).read_bytes()).hexdigest()


def recalculer_agregats(lignes):
    """Par phase : None (aucune valeur mesurée) ou {documents, somme, moyenne, mediane, max}, depuis les couts_ms des lignes sans erreur."""
    attendu = {}
    for p in PHASES:
        v = sorted(l["couts_ms"][p] for l in lignes
                   if l.get("erreur") is None and isinstance(l.get("couts_ms"), dict) and isinstance(l["couts_ms"].get(p), (int, float)))
        n = len(v)
        if n == 0:
            attendu[p] = None
            continue
        mediane = v[n // 2] if n % 2 else (v[n // 2 - 1] + v[n // 2]) / 2
        attendu[p] = {"documents": n, "somme": sum(v), "moyenne": sum(v) / n, "mediane": mediane, "max": v[-1]}
    return attendu


def ecarts_agregats(lignes, manifeste):
    """Les écarts (liste de textes ; vide : conforme) entre les agrégats du manifeste et le recalcul depuis les lignes."""
    ecarts, couts = [], manifeste.get("couts_ms")
    if not isinstance(couts, dict) or set(couts) != set(PHASES) | {"chargement"}:
        return [f"couts_ms n'a pas les phases attendues : {couts!r}"]
    if not isinstance(couts["chargement"], (int, float)) or couts["chargement"] < 0:
        ecarts.append(f"chargement : {couts['chargement']!r}")
    for p, a in recalculer_agregats(lignes).items():
        o = couts[p]
        if a is None:
            if o is not None:
                ecarts.append(f"{p} : aucune valeur mesurée, le manifeste donne {o!r} (attendu : null)")
            continue
        if not isinstance(o, dict) or set(o) != CLES_AGREGAT:
            ecarts.append(f"{p} : forme de l'agrégat : {o!r}")
            continue
        if o["documents"] != a["documents"]:
            ecarts.append(f"{p}.documents : {o['documents']} au lieu de {a['documents']}")
        for k, tol in (("somme", 0.0006 * (a["documents"] + 1)), ("moyenne", TOL), ("mediane", TOL), ("max", TOL)):
            if not isinstance(o[k], (int, float)) or abs(o[k] - a[k]) > tol:
                ecarts.append(f"{p}.{k} : {o[k]!r} au lieu de {a[k]:.4f} (tolérance {tol:.4f})")
    return ecarts


def ecarts_comptes(lignes, manifeste, vides=0):
    """Les comptes du manifeste, recalculés depuis les lignes : documents, erreurs, incomplets, codes par statut, lignes vides."""
    attendu = {
        "documents": len(lignes),
        "erreurs": sum(1 for l in lignes if l.get("erreur") is not None),
        "incomplets": sum(1 for l in lignes if l.get("interruption") is not None),
        # F-27 (protocole 1.3) : incomplet au seul sens diagnostique (complet au sens décisionnel, sans erreur, une nécessaire interrompue)
        "incomplets_diagnostiques": sum(1 for l in lignes if l.get("erreur") is None and l.get("interruption") is None
                                        and l.get("complet_diagnostic") is False),
        "codes": dict(Counter(c["satisfaction"]["statut"] for l in lignes for c in (l.get("codes") or []))),
        "lignes_vides": vides,
    }
    return [f"{k} : {manifeste.get(k)!r} au lieu de {v!r}" for k, v in attendu.items() if manifeste.get(k) != v]


def erreurs_du_validateur_du_manifeste(sortie):
    """Le validateur Prolog du protocole (protocole:valider_manifeste/2) : « conforme », ou la liste de ses erreurs."""
    but = (f"use_module('{PROTOCOLE_PL}'), open('{Path(sortie).with_suffix('.manifeste.json')}', read, S, [encoding(utf8)]), "
           f"json_read_dict(S, D, [default_tag(_)]), close(S), protocole:valider_manifeste(D, Es), "
           f"( Es == [] -> write(conforme) ; print(Es) )")
    p = subprocess.run(["swipl", "-g", but, "-t", "halt"], capture_output=True, text=True, env=ENV, cwd=RACINE)
    return p.stdout.strip() or p.stderr[-500:]


def verifier_lot_coherent(p, sortie, vides=0):
    """Les contrôles communs d'un lot terminé : manifeste conforme au validateur, sha256 du fichier, comptes et agrégats recalculés,
    résumé de la sortie standard = comptes du manifeste, aucun S.partiel."""
    lignes, m = lignes_de(sortie), manifeste_de(sortie)
    assert m["sha256_sortie"] == sha_du_fichier(sortie)
    assert ecarts_comptes(lignes, m, vides) == []
    assert ecarts_agregats(lignes, m) == []
    assert erreurs_du_validateur_du_manifeste(sortie) == "conforme"
    recap = json.loads(p.stdout.strip().splitlines()[-1])
    assert (recap["documents"], recap["erreurs"], recap["incomplets"]) == (m["documents"], m["erreurs"], m["incomplets"])
    assert recap["chargement_ms"] == m["couts_ms"]["chargement"]
    assert isinstance(recap["ms_par_document"], int) and recap["ms_par_document"] >= 0
    assert not partiel_de(sortie).exists()
    return lignes, m, recap


@pytest.mark.parametrize("nom", sorted(LOTS))
def test_d_les_agregats_et_les_comptes_du_manifeste_sont_ceux_des_lignes(lots, nom):
    """Positif : agrégats par phase (documents, somme, moyenne, médiane, max) et comptes recalculés depuis les lignes de sortie ; sha256 du
    manifeste = sha256 du fichier (les mesures ne sont neutralisées nulle part ici : elles sont comparées au recalcul)."""
    p, sortie = lots[nom]
    lignes, m, _ = verifier_lot_coherent(p, sortie, vides={"descriptions_ci": 0, "avec_fautes": 1}[nom])
    mesures = [l for l in lignes if l.get("erreur") is None]
    assert {"descriptions_ci": 10, "avec_fautes": 3}[nom] == len(mesures)
    assert all(m["couts_ms"][ph]["documents"] == len(mesures) for ph in PHASES)      # un document en erreur n'est pas mesuré


def test_d_le_recalcul_des_agregats_est_juste_sur_des_valeurs_calculees_a_la_main():
    """Le recalcul lui-même, sur des valeurs écrites à la main (somme, moyenne, médiane paire et impaire, valeurs non triées, ligne en
    erreur, ligne sans coût, aucune valeur)."""
    def l(lecture, erreur=None):
        return {"erreur": erreur, "couts_ms": None if lecture is None else {p: lecture for p in PHASES}}
    a = recalculer_agregats([l(1.0), l(2.0), l(3.0), l(10.0)])["lecture"]
    assert a == {"documents": 4, "somme": 16.0, "moyenne": 4.0, "mediane": 2.5, "max": 10.0}
    a = recalculer_agregats([l(5.0), l(1.0), l(3.0)])["lecture"]               # non trié : la médiane est 3, pas 1
    assert a == {"documents": 3, "somme": 9.0, "moyenne": 3.0, "mediane": 3.0, "max": 5.0}
    a = recalculer_agregats([l(7.0), l(100.0, erreur={"code": "erreur_interne"}), l(None, erreur={"code": "texte_absent"})])["lecture"]
    assert a == {"documents": 1, "somme": 7.0, "moyenne": 7.0, "mediane": 7.0, "max": 7.0}   # limite : un seul document mesuré
    assert recalculer_agregats([l(None, erreur={"code": "x"})]) == {p: None for p in PHASES}      # limite : aucun document mesuré
    assert recalculer_agregats([]) == {p: None for p in PHASES}


def test_d_negatif_une_regression_des_agregats_ou_du_sha256_est_vue(lots):
    """Négatif : sur un vrai manifeste, la comparaison voit une médiane, un maximum, un nombre, une somme ou une phase altérés, une ligne
    retirée, une erreur qui compterait comme mesure, un sha256 qui n'est plus celui du fichier ; elle ne voit pas l'identité."""
    p, sortie = lots["descriptions_ci"]
    lignes, m = lignes_de(sortie), manifeste_de(sortie)
    assert ecarts_agregats(lignes, m) == [] and ecarts_comptes(lignes, m) == []
    for phase, cle, delta in (("lecture", "mediane", 0.5), ("raisonnement", "max", -1.0), ("verification", "somme", 0.01),
                              ("indexation", "moyenne", 0.5), ("compilation", "documents", -1)):
        m2 = copy.deepcopy(m)
        m2["couts_ms"][phase][cle] += delta
        assert ecarts_agregats(lignes, m2), (phase, cle)
    m2 = copy.deepcopy(m)
    m2["couts_ms"]["lecture"] = None                                             # une phase oubliée
    assert ecarts_agregats(lignes, m2)
    del m2["couts_ms"]["verification"]
    assert ecarts_agregats(lignes, m2)
    assert ecarts_agregats(lignes[:-1], m)                                       # une ligne de moins : médiane, somme, nombre changent
    assert ecarts_comptes(lignes[:-1], m)
    # une médiane fausse de 40 ms (par exemple celle d'une liste mal triée) est vue
    lecture = [l["couts_ms"]["lecture"] for l in lignes]
    m2 = copy.deepcopy(m)
    m2["couts_ms"]["lecture"]["mediane"] = sum(sorted(lecture)[4:6]) / 2 + 40.0
    assert ecarts_agregats(lignes, m2)
    # une erreur d'entrée comptée comme un document mesuré (nombre de documents de l'agrégat gonflé)
    m2 = copy.deepcopy(m)
    m2["couts_ms"]["lecture"]["documents"] += 1
    assert ecarts_agregats(lignes, m2)
    # le sha256 du manifeste n'est plus celui du fichier
    assert sha_du_fichier(sortie) == m["sha256_sortie"]
    alteree = sortie.parent / "alteree.jsonl"
    alteree.write_bytes(sortie.read_bytes() + b" ")
    assert sha_du_fichier(alteree) != m["sha256_sortie"]


# =====================================================================================================================================
# (e) cas limites du lot : sortie, résumé, manifeste et code de sortie
# =====================================================================================================================================
# Le contrat : en-tête de oedipamaas.pl et docs/INTEGRATION_NOYAU.md, § 3 (« une ligne par document, dans l'ordre de l'entrée » ; « une ligne
# vide ou faite d'espaces n'est pas un document ... le manifeste la compte dans lignes_vides » ; « une entrée fautive donne une sortie avec
# erreur pour ce document » ; « le code de sortie vaut 1 dès qu'un document est en sortie_non_conforme ou en erreur_interne » ; « le manifeste
# compte comme incomplet tout document interrompu, par le budget ou par le délai » ; la garde dure : erreur delai_depasse, comptée parmi les
# incomplets comme parmi les erreurs). Non établi par la spécification (voir le rapport) : la valeur de chargement_ms d'un lot sans document
# valide (on exige seulement un nombre >= 0) et le contenu du résumé de la sortie standard hors de ses compteurs.

def lot_simple(base, tmp_path, lignes_entree, *, nom="lot", extra=(), panne=None, programme=COMMANDE):
    entree, sortie = tmp_path / f"{nom}.entree.jsonl", tmp_path / f"{nom}.jsonl"
    entree.write_text("".join(l if isinstance(l, str) else json.dumps(l, ensure_ascii=False) for l in lignes_entree), encoding="utf-8")
    env = {"OEDIPAMAAS_FLUX_PANNE_DOCUMENT": panne} if panne else None
    args = ["--base", str(base), "--entree", str(entree), "--sortie", str(sortie), *extra]
    if panne:
        p = commande(args, entree_programme=PANNE, avant=["--"], extra_env=env)
    else:
        p = commande(args, entree_programme=programme)
    return p, sortie


def test_e_lot_vide_un_fichier_vide_des_comptes_a_zero_et_le_code_0(base, tmp_path):
    p, sortie = lot_simple(base, tmp_path, [])
    assert p.returncode == 0, p.stdout[-800:] + p.stderr[-800:]
    assert sortie.is_file() and sortie.read_bytes() == b""
    lignes, m, recap = verifier_lot_coherent(p, sortie)
    assert lignes == [] and m["sha256_sortie"] == SHA256_DU_VIDE
    assert (m["documents"], m["erreurs"], m["incomplets"], m["lignes_vides"], m["codes"]) == (0, 0, 0, 0, {})
    assert all(m["couts_ms"][ph] is None for ph in PHASES)               # aucune valeur mesurée : pas d'agrégat (null, que le validateur accepte)
    assert (recap["documents"], recap["erreurs"], recap["incomplets"]) == (0, 0, 0)
    assert m["raisonneur"] == "noyau-0.4" and m["protocole"] == "1.11"


def test_e_lot_de_lignes_blanches_aucune_ligne_de_sortie_et_les_lignes_vides_comptees(base, tmp_path):
    """Limite : « une ligne vide ou faite d'espaces n'est pas un document » : aucune ligne de sortie, comptée dans lignes_vides."""
    p, sortie = lot_simple(base, tmp_path, ["\n", "   \n", "\t \n", "\n"])
    assert p.returncode == 0, p.stdout[-800:] + p.stderr[-800:]
    assert sortie.read_bytes() == b""
    _, m, _ = verifier_lot_coherent(p, sortie, vides=4)
    assert (m["documents"], m["lignes_vides"], m["sha256_sortie"]) == (0, 4, SHA256_DU_VIDE)


def test_e_lot_dont_toutes_les_lignes_sont_en_erreur_d_entree_code_0_et_aucun_agregat(base, tmp_path):
    """Toutes les lignes en erreur d'entrée : une ligne de sortie par ligne, dans l'ordre, chacune avec son code d'erreur ; documents = erreurs ;
    aucun document mesuré (agrégats nuls) ; le code de sortie reste 0 (une erreur d'entrée n'est ni erreur_interne ni sortie_non_conforme)."""
    entree = ["{pas du json\n", json.dumps({"texte": "A lion."}) + "\n", "\n", json.dumps({"id": "t1"}) + "\n"]
    p, sortie = lot_simple(base, tmp_path, entree)
    assert p.returncode == 0, p.stdout[-800:] + p.stderr[-800:]
    lignes, m, recap = verifier_lot_coherent(p, sortie, vides=1)
    assert [(l["document"], l["erreur"]["code"]) for l in lignes] == [
        (None, "ligne_illisible"), (None, "id_manquant"), ("t1", "texte_absent")]
    assert all(not l.get("codes") for l in lignes)                              # « un document en erreur n'a aucun code »
    assert (m["documents"], m["erreurs"], m["incomplets"], m["codes"]) == (3, 3, 0, {})
    assert all(m["couts_ms"][ph] is None for ph in PHASES)
    assert (recap["documents"], recap["erreurs"]) == (3, 3)


def test_e_lot_dont_tous_les_documents_sont_en_erreur_interne_code_1(base, tmp_path):
    """Code de sortie 1 : tous les documents valides lèvent une exception dans le calcul (erreur_interne). Aucune mesure : agrégats nuls."""
    docs = [json.dumps({"id": f"i{k}", "texte": "A lion lies down.", "langue": "en", "genre": "description"}) + "\n" for k in range(3)]
    p, sortie = lot_simple(base, tmp_path, docs, panne="1:interne,2:interne,3:interne")
    assert p.returncode == 1, f"code {p.returncode}\n" + p.stdout[-800:] + p.stderr[-800:]
    lignes, m, _ = verifier_lot_coherent(p, sortie)
    assert [(l["document"], l["erreur"]["code"]) for l in lignes] == [(f"i{k}", "erreur_interne") for k in range(3)]
    assert all(not l.get("codes") for l in lignes)
    assert (m["documents"], m["erreurs"], m["incomplets"], m["codes"]) == (3, 3, 0, {})
    assert all(m["couts_ms"][ph] is None for ph in PHASES)


def test_e_lot_dont_tous_les_documents_sont_incomplets_par_le_budget_code_0(base, tmp_path):
    """Budget épuisé (--budget 1, déterministe : le budget compte des appuis, pas du temps) : chaque document est interrompu (interruption.cause
    budget, complet faux), compté dans incomplets, sans erreur ; le code de sortie reste 0 ; les documents interrompus sont des documents
    mesurés (ils ont des coûts, pas d'erreur)."""
    docs = [l for l in (RACINE / DESCRIPTIONS).read_text(encoding="utf-8").splitlines(keepends=True)[:3]]
    p, sortie = lot_simple(base, tmp_path, docs, extra=["--budget", "1"])
    assert p.returncode == 0, p.stdout[-800:] + p.stderr[-800:]
    lignes, m, recap = verifier_lot_coherent(p, sortie)
    assert len(lignes) == 3
    assert all(l["erreur"] is None and l["complet"] is False and l["interruption"]["cause"] == "budget" for l in lignes)
    assert (m["documents"], m["erreurs"], m["incomplets"]) == (3, 0, 3) and recap["incomplets"] == 3
    assert all(m["couts_ms"][ph]["documents"] == 3 for ph in PHASES)


ENTREE_MIXTE = [
    {"id": "m1", "texte": "A lion lies down.", "langue": "en", "genre": "description"},
    {"id": "m2", "texte": "A hermit prays beside a sleeping lion.", "langue": "en", "genre": "description", "options": {"budget": 1}},
    {"id": "m3", "texte": "A woman holds a unicorn.", "langue": "en", "genre": "description"},
    "   \n",
    {"id": "m4", "texte": "A saint reads a book.", "langue": "en", "genre": "description"},
    "{pas du json\n",
    {"id": "m5", "texte": "A lion lies down.", "langue": "en", "genre": "description"},
]


def entree_mixte():
    return [l if isinstance(l, str) else json.dumps(l) + "\n" for l in ENTREE_MIXTE]


@pytest.fixture(scope="module")
def lots_mixtes(base, tmp_path_factory):
    d = tmp_path_factory.mktemp("lots_mixtes")
    (d / "a").mkdir(), (d / "b").mkdir()
    # a : m3 en erreur_interne (exception dans le calcul), m4 en garde dure (delai_depasse) ; b : seulement m4 en garde dure
    return {"avec_interne": lot_simple(base, d / "a", entree_mixte(), panne="3:interne,4:garde"),
            "sans_interne": lot_simple(base, d / "b", entree_mixte(), panne="4:garde")}


def test_e_lot_mixte_avec_une_erreur_interne_comptes_agregats_et_code_1(lots_mixtes):
    """Un lot qui mêle un document complet (m1, m5), un incomplet par le budget (m2, option du document), une erreur_interne (m3), une
    garde dure delai_depasse (m4), une ligne blanche et une ligne illisible. Sortie : six lignes dans l'ordre. Manifeste : 6 documents, 3 erreurs
    (m3, m4, la ligne illisible), 2 incomplets (m2, m4), 1 ligne vide ; agrégats sur les trois documents mesurés (m1, m2, m5) ; code 1."""
    p, sortie = lots_mixtes["avec_interne"]
    assert p.returncode == 1, f"code {p.returncode}\n" + p.stdout[-800:] + p.stderr[-800:]
    lignes, m, recap = verifier_lot_coherent(p, sortie, vides=1)
    assert [l["document"] for l in lignes] == ["m1", "m2", "m3", "m4", None, "m5"]
    m1, m2, m3, m4, mauvaise, m5 = lignes
    assert m1["erreur"] is None and m1["interruption"] is None and m1["complet"] is True
    assert m5["erreur"] is None and m5["interruption"] is None and m5["complet"] is True
    assert m2["erreur"] is None and m2["complet"] is False and m2["interruption"]["cause"] == "budget"
    assert m3["erreur"]["code"] == "erreur_interne" and not m3.get("codes")
    assert m4["erreur"]["code"] == "delai_depasse" and not m4.get("codes") and m4["interruption"]["cause"] == "delai"
    assert mauvaise["erreur"]["code"] == "ligne_illisible"
    assert (m["documents"], m["erreurs"], m["incomplets"], m["lignes_vides"]) == (6, 3, 2, 1)
    assert (recap["documents"], recap["erreurs"], recap["incomplets"]) == (6, 3, 2)
    assert all(m["couts_ms"][ph]["documents"] == 3 for ph in PHASES)             # m1, m2, m5 : les documents sans erreur


def test_e_lot_mixte_sans_erreur_interne_le_code_de_sortie_reste_0(lots_mixtes):
    """Négatif du code 1 : mêmes entrées, mais aucun document en erreur_interne (une garde dure delai_depasse, une erreur d'entrée, un incomplet
    par le budget) : le code de sortie est 0."""
    p, sortie = lots_mixtes["sans_interne"]
    assert p.returncode == 0, f"code {p.returncode}\n" + p.stdout[-800:] + p.stderr[-800:]
    lignes, m, recap = verifier_lot_coherent(p, sortie, vides=1)
    assert [(l["document"], (l["erreur"] or {}).get("code")) for l in lignes] == [
        ("m1", None), ("m2", None), ("m3", None), ("m4", "delai_depasse"), (None, "ligne_illisible"), ("m5", None)]
    assert (m["documents"], m["erreurs"], m["incomplets"]) == (6, 2, 2)
    assert all(m["couts_ms"][ph]["documents"] == 4 for ph in PHASES)             # m1, m2, m3, m5


def test_e_une_ligne_d_erreur_d_entree_seule_dans_un_lot_de_un_document(base, tmp_path):
    """Limite : un lot d'une seule ligne, illisible, sans saut de ligne final : une ligne de sortie, code 0."""
    p, sortie = lot_simple(base, tmp_path, ["{pas du json"])
    assert p.returncode == 0, p.stdout[-800:] + p.stderr[-800:]
    lignes, m, _ = verifier_lot_coherent(p, sortie)
    assert [l["erreur"]["code"] for l in lignes] == ["ligne_illisible"] and (m["documents"], m["erreurs"]) == (1, 1)


# =====================================================================================================================================
# (f) exception en plein lot : S et le manifeste précédents intacts, S.partiel complet ligne à ligne, S.partiel écrasé puis supprimé
# =====================================================================================================================================
# Contrat décidé par l'orchestrateur : si un lancement est interrompu par une exception HORS de la garde par document (ici l'écriture de la
# (N+1)-ième ligne échoue : tests/commande_flux_panne.pl, OEDIPAMAAS_FLUX_PANNE_ECRITURE=N), alors
#   - le fichier de sortie S et le manifeste d'un lancement précédent réussi, sur le même chemin, restent intacts et cohérents entre eux
#     (sha256_sortie du manifeste = sha256 de S) ; S n'a jamais de ligne partielle ;
#   - S.partiel existe et ne contient que des lignes JSON complètes (les N lignes écrites avant la panne) ;
#   - un S.partiel laissé par un lancement précédent est écrasé au démarrage suivant ;
#   - à une fin normale, S.partiel n'existe plus.
# Le code de sortie d'un lot interrompu n'est pas fixé par le contrat : on exige seulement qu'il ne soit pas 0.
N_DOCS_REPRISE = 5


@pytest.fixture(scope="module")
def reference_normale(base, tmp_path_factory):
    """Un lancement normal réussi sur les cinq premiers documents : l'entrée, S et le manifeste du « lancement précédent »."""
    d = tmp_path_factory.mktemp("reprise_ref")
    entree, sortie = d / "entree.jsonl", d / "lot.jsonl"
    entree.write_text("".join((RACINE / DESCRIPTIONS).read_text(encoding="utf-8").splitlines(keepends=True)[:N_DOCS_REPRISE]), encoding="utf-8")
    p = commande(["--base", str(base), "--entree", str(entree), "--sortie", str(sortie)])
    assert p.returncode == 0, p.stdout[-800:] + p.stderr[-800:]
    lignes, m, _ = verifier_lot_coherent(p, sortie)
    assert len(lignes) == N_DOCS_REPRISE
    return {"entree": entree, "sortie": sortie, "octets": sortie.read_bytes(), "manifeste": sortie.with_suffix(".manifeste.json").read_bytes()}


def chemin_avec_lancement_precedent(ref, dossier):
    sortie = dossier / "lot.jsonl"
    sortie.write_bytes(ref["octets"])
    sortie.with_suffix(".manifeste.json").write_bytes(ref["manifeste"])
    return sortie


def lancer_interrompu(base, entree, sortie, apres):
    return commande(["--base", str(base), "--entree", str(entree), "--sortie", str(sortie)], entree_programme=PANNE, avant=["--"],
                    extra_env={"OEDIPAMAAS_FLUX_PANNE_ECRITURE": str(apres)})


def verifier_precedent_intact(ref, sortie):
    """S et le manifeste du lancement précédent : octet pour octet, cohérents entre eux, sans ligne partielle."""
    assert sortie.read_bytes() == ref["octets"], "S a changé"
    mf = sortie.with_suffix(".manifeste.json")
    assert mf.read_bytes() == ref["manifeste"], "le manifeste a changé"
    assert json.loads(mf.read_text(encoding="utf-8"))["sha256_sortie"] == sha_du_fichier(sortie)
    texte = sortie.read_text(encoding="utf-8")
    assert texte.endswith("\n") and len(texte.splitlines()) == N_DOCS_REPRISE
    for l in texte.splitlines():
        json.loads(l)


def verifier_partiel_complet(sortie, ref, n):
    """S.partiel existe, se termine par un saut de ligne (ou est vide), ne contient que des lignes JSON complètes : les n premiers documents
    du lot, à leur place (identiques à ceux du lancement normal, hors mesures)."""
    partiel = partiel_de(sortie)
    assert partiel.is_file(), "S.partiel n'existe pas après l'exception"
    texte = partiel.read_bytes().decode("utf-8")
    assert texte == "" or texte.endswith("\n"), "S.partiel se termine par une ligne incomplète"
    lignes = texte.splitlines()
    for l in lignes:
        assert isinstance(json.loads(l), dict)
    assert len(lignes) == n, f"{len(lignes)} lignes dans S.partiel, {n} attendues (les lignes écrites avant la panne)"
    attendues = ref["octets"].decode("utf-8").splitlines()[:n]
    assert [normaliser_texte(l) for l in lignes] == [normaliser_texte(l) for l in attendues]


@pytest.mark.parametrize("apres", [2, 4])
def test_f_une_exception_en_plein_lot_laisse_S_et_le_manifeste_precedents_intacts(base, tmp_path, reference_normale, apres):
    """Positif : lancement précédent réussi sur le même chemin, puis un lancement interrompu après `apres` documents. S et le manifeste restent
    ceux du lancement précédent, octet pour octet, et cohérents (sha256 du manifeste = sha256 de S) ; S.partiel porte les `apres` lignes."""
    sortie = chemin_avec_lancement_precedent(reference_normale, tmp_path)
    p = lancer_interrompu(base, reference_normale["entree"], sortie, apres)
    assert p.returncode != 0, "un lot interrompu par une exception ne doit pas rendre le code 0\n" + p.stdout[-500:]
    assert "disque_plein_injecte_par_le_test" in p.stderr + p.stdout, "l'exception injectée n'est pas celle qui a interrompu le lot"
    verifier_precedent_intact(reference_normale, sortie)
    verifier_partiel_complet(sortie, reference_normale, apres)
    assert "documents" not in p.stdout                       # pas de résumé de lot réussi sur la sortie standard


def test_f_panne_avant_toute_ecriture_s_partiel_existe_et_est_vide(base, tmp_path, reference_normale):
    """Limite : l'écriture de la toute première ligne échoue. S et le manifeste précédents intacts ; S.partiel existe (ouvert au démarrage), vide."""
    sortie = chemin_avec_lancement_precedent(reference_normale, tmp_path)
    p = lancer_interrompu(base, reference_normale["entree"], sortie, 0)
    assert p.returncode != 0
    verifier_precedent_intact(reference_normale, sortie)
    verifier_partiel_complet(sortie, reference_normale, 0)
    assert partiel_de(sortie).stat().st_size == 0


def test_f_sans_lancement_precedent_S_n_existe_pas_et_S_partiel_est_complet(base, tmp_path, reference_normale):
    """Limite : aucun lancement précédent sur ce chemin. L'exception ne crée ni S (aucune ligne partielle dans S) ni manifeste ; S.partiel porte
    les lignes complètes écrites avant la panne."""
    sortie = tmp_path / "neuf.jsonl"
    p = lancer_interrompu(base, reference_normale["entree"], sortie, 3)
    assert p.returncode != 0
    assert not sortie.exists(), "S existe après une exception, sans lancement précédent : " + repr(sortie.read_bytes()[:200])
    assert not sortie.with_suffix(".manifeste.json").exists()
    verifier_partiel_complet(sortie, reference_normale, 3)


def test_f_un_partiel_laisse_par_un_lancement_precedent_est_ecrase_au_demarrage(base, tmp_path, reference_normale):
    """Un S.partiel périmé (lignes complètes, puis une ligne incomplète) est écrasé au démarrage : après un lancement interrompu après une seule
    ligne, S.partiel n'en porte qu'une, et rien de l'ancien contenu."""
    sortie = chemin_avec_lancement_precedent(reference_normale, tmp_path)
    obsolete = ('{"document": "OBSOLETE-1"}\n' * 4 + '{"document": "OBSOLETE-5", "erreur"').encode("utf-8")
    partiel_de(sortie).write_bytes(obsolete)
    p = lancer_interrompu(base, reference_normale["entree"], sortie, 1)
    assert p.returncode != 0
    assert b"OBSOLETE" not in partiel_de(sortie).read_bytes(), "l'ancien contenu de S.partiel est resté"
    verifier_partiel_complet(sortie, reference_normale, 1)
    verifier_precedent_intact(reference_normale, sortie)


def test_f_un_partiel_laisse_par_un_lancement_interrompu_est_ecrase_par_le_suivant(base, tmp_path, reference_normale):
    """Deux lancements interrompus de suite (4 lignes, puis 2) : le second écrase le S.partiel du premier (2 lignes, pas 4)."""
    sortie = chemin_avec_lancement_precedent(reference_normale, tmp_path)
    assert lancer_interrompu(base, reference_normale["entree"], sortie, 4).returncode != 0
    assert len(partiel_de(sortie).read_text(encoding="utf-8").splitlines()) == 4
    assert lancer_interrompu(base, reference_normale["entree"], sortie, 2).returncode != 0
    verifier_partiel_complet(sortie, reference_normale, 2)
    verifier_precedent_intact(reference_normale, sortie)


def test_f_a_une_fin_normale_s_partiel_n_existe_plus_et_remplace_le_lancement_precedent(base, tmp_path, reference_normale):
    """Après un lancement interrompu (S.partiel laissé), puis un lancement normal sur le même chemin : S.partiel n'existe plus ; S est la sortie
    complète du lot, sans trace du S.partiel ; le manifeste est cohérent avec S (sha256)."""
    sortie = chemin_avec_lancement_precedent(reference_normale, tmp_path)
    partiel_de(sortie).write_bytes(b'{"document": "OBSOLETE-1"}\n{"docu')
    assert lancer_interrompu(base, reference_normale["entree"], sortie, 3).returncode != 0
    assert partiel_de(sortie).exists()
    p = commande(["--base", str(base), "--entree", str(reference_normale["entree"]), "--sortie", str(sortie)])
    assert p.returncode == 0, p.stdout[-800:] + p.stderr[-800:]
    assert not partiel_de(sortie).exists(), "S.partiel existe encore après une fin normale"
    lignes, m, _ = verifier_lot_coherent(p, sortie)
    assert b"OBSOLETE" not in sortie.read_bytes()
    attendu = [normaliser_texte(l) for l in reference_normale["octets"].decode("utf-8").splitlines()]
    assert [normaliser_texte(l) for l in sortie.read_text(encoding="utf-8").splitlines()] == attendu
    assert m["documents"] == N_DOCS_REPRISE


def test_f_negatif_une_panne_trop_tardive_ne_declenche_rien(base, tmp_path, reference_normale):
    """Négatif de l'injecteur : une panne prévue après plus de lignes que le lot n'en a n'interrompt rien (code 0, fin normale, S.partiel absent,
    sortie identique à celle du lancement normal) : les échecs des tests (f) viennent de l'exception injectée, non de l'injecteur."""
    sortie = tmp_path / "tardif.jsonl"
    p = lancer_interrompu(base, reference_normale["entree"], sortie, 1000)
    assert p.returncode == 0, p.stdout[-800:] + p.stderr[-800:]
    verifier_lot_coherent(p, sortie)
    assert [normaliser_texte(l) for l in sortie.read_text(encoding="utf-8").splitlines()] == [
        normaliser_texte(l) for l in reference_normale["octets"].decode("utf-8").splitlines()]
