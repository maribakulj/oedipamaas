"""La chaîne complète sur les EXTRAITS redistribuables de tests/donnees_ci/ (jamais sur les ressources intégrales).

    base compilée (outils/ci/construire_base_ci.sh)  ->  lecteur (UDPipe)  ->  commande publique (noyau 0.4)  ->  protocole 1.8

Ce que ce test établit, et ce qu'il ne dit pas :
  - il établit que la chaîne fonctionne de bout en bout sur dix descriptions (cinq françaises, cinq anglaises) : la base se
    construit, le lecteur analyse, le noyau raisonne, le vérificateur accepte des preuves, la sortie est conforme au validateur
    du protocole (docs/INTEGRATION_NOYAU.md, § 3), les codes de sortie sont ceux de la commande (§ 2) ;
  - il ne dit RIEN de la justesse des codes rendus ni de la couverture : l'Iconclass, WordNet et WOLF sont des extraits, les
    libellés d'Iconclass sont lus par UDPipe 1 (la base intégrale utilise Stanza) ; les liens morphosémantiques de Princeton ne
    sont pas redistribués (ils sont téléchargés par la CI, empreinte contrôlée, et la base est compilée avec eux ; la justesse de
    ces liens n'est pas mesurée ici). La qualification se fait sur la campagne intégrale (outils/campagne_integrale.sh).
  - le français : la commande lit WOLF (K historique par défaut) et rend des codes ; le K de la CI (construit depuis les mêmes extraits,
    usage `tests`, accepté par `--k-essai` seulement) est lu par un lot distinct ; ses sens français visibles sont ceux que ses jugements
    d'essai attestent (tests/plunit/test_k_ci.pl, qui le constate sans l'affaiblir).
  - la chaîne de fraîcheur de la base (docs/INSTALLATION.md, « La chaîne de la base ») : la commande n'accepte la base de la CI que si ses
    trois maillons portent l'empreinte du code qui les a produits ; une chaîne périmée est refusée (`index_perime`, code 2), sans dérogation.

Les valeurs attendues viennent du protocole (docs/INTEGRATION_NOYAU.md), jamais de la sortie du moteur.

Prérequis : swipl, python3 avec janus-swi, bash, et UDPipe (OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES) avec les deux modèles dont les
empreintes sont déclarées dans docs/INSTALLATION.md. Sans eux, le test est SAUTÉ, sauf si OEDIPAMAAS_CI_CHAINE=1 (le job de la CI
« chaîne complète sur extraits ») : un prérequis absent y est alors un ÉCHEC, jamais un saut silencieux.
Variable facultative : OEDIPAMAAS_CI_BASE, une base déjà construite par outils/ci/construire_base_ci.sh (un pas distinct du job).
Sans elle, le test construit la base : il demande alors OEDIPAMAAS_MORPHOSEM_XLS (le fichier des liens morphosémantiques de Princeton,
téléchargé, jamais dans le dépôt) et SHA_MORPHOSEM (son empreinte SHA-256), sans repli vers une base sans liens."""
import hashlib
import json
import os
import shutil
import subprocess
import time
from pathlib import Path

import pytest

RACINE = Path(__file__).resolve().parents[1]
DONNEES = RACINE / "tests" / "donnees_ci"
CONSTRUIRE_BASE = RACINE / "outils" / "ci" / "construire_base_ci.sh"
COMMANDE = RACINE / "oedipamaas" / "socle" / "commande.pl"
PROTOCOLE_PL = RACINE / "oedipamaas" / "socle" / "protocole.pl"
ENV = {**os.environ, "LANG": "C.UTF-8", "LC_ALL": "C.UTF-8"}
ENV.pop("OEDIPAMAAS_INDEX_PERIME", None)        # la dérogation (chaîne périmée acceptée) n'a pas sa place ici : la chaîne de la CI est contrôlée en entier
OBLIGATOIRE = os.environ.get("OEDIPAMAAS_CI_CHAINE") == "1"

# les modèles de docs/INSTALLATION.md (UD 2.5, LINDAT) : leur empreinte
MODELES_ATTENDUS = {
    "french-gsd-ud-2.5-191206.udpipe": "3b10b4c87e7667ac4cf5b301fa075720303c6a1d101cd11a62abde670bebea30",
    "english-ewt-ud-2.5-191206.udpipe": "784bd0fa85e3d831fd02a55290d0acfd05c953159dc38cc33d52e1b28add9957",
}
CODES_ERREUR_ENTREE = {"id_manquant", "id_invalide", "texte_absent", "champ_invalide", "protocole_inconnu", "ligne_illisible"}


def prerequis_manquants():
    manques = []
    for outil in ("swipl", "bash"):
        if shutil.which(outil) is None:
            manques.append(f"{outil} absent")
    try:
        import janus_swi  # noqa: F401
    except Exception as e:                                        # noqa: BLE001
        manques.append(f"janus_swi inutilisable ({e})")
    udpipe, modeles = os.environ.get("OEDIPAMAAS_UDPIPE", ""), os.environ.get("OEDIPAMAAS_MODELES", "")
    if not (udpipe and os.access(udpipe, os.X_OK)):
        manques.append("OEDIPAMAAS_UDPIPE absent ou non exécutable")
    if not (modeles and Path(modeles).is_dir()):
        manques.append("OEDIPAMAAS_MODELES absent")
    else:
        for nom, sha in MODELES_ATTENDUS.items():
            f = Path(modeles) / nom
            if not f.is_file():
                manques.append(f"modèle absent : {nom}")
            elif hashlib.sha256(f.read_bytes()).hexdigest() != sha:
                manques.append(f"modèle {nom} : empreinte différente de celle de docs/INSTALLATION.md")
    # la base est construite par le test (pas de OEDIPAMAAS_CI_BASE utilisable) : construire_base_ci.sh exige le fichier des liens, sans repli
    base = os.environ.get("OEDIPAMAAS_CI_BASE", "")
    if not (base and (Path(base) / "requetes_index.pl").exists()):
        xls, attendue = os.environ.get("OEDIPAMAAS_MORPHOSEM_XLS", ""), os.environ.get("SHA_MORPHOSEM", "")
        if not (xls and Path(xls).is_file()):
            manques.append("OEDIPAMAAS_MORPHOSEM_XLS absent (morphosemantic-links.xls, téléchargé ; construire_base_ci.sh l'exige, sans repli)")
        elif not attendue:
            manques.append("SHA_MORPHOSEM absent (l'empreinte SHA-256 attendue de morphosemantic-links.xls)")
        elif hashlib.sha256(Path(xls).read_bytes()).hexdigest() != attendue:
            manques.append("morphosemantic-links.xls : empreinte différente de SHA_MORPHOSEM")
    return manques


def lancer(args, timeout=900, cwd=RACINE):
    t0 = time.perf_counter()
    r = subprocess.run(["swipl", str(COMMANDE), *args], capture_output=True, text=True, cwd=cwd, env=ENV, timeout=timeout)
    r.duree = time.perf_counter() - t0
    return r


def lire_jsonl(chemin):
    return [json.loads(l) for l in Path(chemin).read_text(encoding="utf-8").splitlines() if l.strip()]


def valider_lignes(dossier, nom, lignes):
    """Le validateur Prolog (protocole.pl, § 3 « La forme fait foi ») : pour chaque ligne, la liste de ses erreurs (vide : conforme)."""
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


@pytest.fixture(scope="module")
def chaine(tmp_path_factory):
    manques = prerequis_manquants()
    if manques:
        message = "chaîne complète sur extraits : " + " ; ".join(manques)
        if OBLIGATOIRE:
            pytest.fail(message + " (OEDIPAMAAS_CI_CHAINE=1 : un prérequis absent est un échec)", pytrace=False)
        pytest.skip(message)
    d = tmp_path_factory.mktemp("chaine_ci")
    c = {"dossier": d}
    base = os.environ.get("OEDIPAMAAS_CI_BASE", "")
    if base and (Path(base) / "requetes_index.pl").exists():
        c["base"] = Path(base)
        c["duree_base_s"] = None
    else:
        c["base"] = d / "base"
        t0 = time.perf_counter()
        r = subprocess.run(["bash", str(CONSTRUIRE_BASE), str(c["base"])], capture_output=True, text=True, env=ENV, cwd=RACINE,
                           timeout=1800)
        c["duree_base_s"] = round(time.perf_counter() - t0, 1)
        assert r.returncode == 0, "construction de la base :\n" + r.stdout[-3000:] + r.stderr[-3000:]
    entree = DONNEES / "textes" / "descriptions.jsonl"
    c["entree"] = lire_jsonl(entree)
    c["lot"] = []
    for i in (1, 2):
        sortie = d / f"sortie{i}.jsonl"
        p = lancer(["--base", str(c["base"]), "--entree", str(entree), "--sortie", str(sortie)])
        c["lot"].append((p, lire_jsonl(sortie) if sortie.exists() else [], sortie))
    return c


# --- 1. la commande, ses codes de sortie, le protocole -----------------------------------------------------------------------

def test_la_base_de_la_ci_est_complete(chaine):
    for f in ("iconclass.qlf", "wordnet.qlf", "ressources.qlf", "requetes_index.pl", "libelles_lus.pl", "definitions_index.pl"):
        assert (chaine["base"] / f).is_file(), f
    # la base vient des extraits : bien plus petite que la base intégrale (Iconclass : 40 716 notations)
    n = (chaine["base"] / "manifeste-iconclass.json").read_text(encoding="utf-8")
    assert json.loads(n)["comptes"]["n"] < 5000


def test_la_base_de_la_ci_est_compilee_avec_les_liens_morphosemantiques(chaine):
    """La base de la CI porte les liens morphosémantiques de Princeton (téléchargés, empreinte contrôlée par construire_base_ci.sh) :
    le manifeste le dit, le compte est non nul, la base n'est PAS la base « sans liens » (--sans-morphosemantique)."""
    m = json.loads((chaine["base"] / "manifeste-ressources.json").read_text(encoding="utf-8"))
    assert m["morphosem_compile"] is True, m
    assert m["comptes"]["morphosem"] > 0, m
    assert m["sha256_sources"]["morphosemantic-links.xls"], m


def test_la_commande_sur_le_lot_rend_le_code_0_et_une_ligne_par_document(chaine):
    """§ 2 : code de sortie 0 ; § 3 : « une ligne JSON par document, dans l'ordre de l'entrée »."""
    p, lignes, _ = chaine["lot"][0]
    assert p.returncode == 0, p.stdout + p.stderr
    assert [l["document"] for l in lignes] == [d["id"] for d in chaine["entree"]]
    assert all(l["protocole"] == "1.11" for l in lignes)     # NOYAU_0_4.md, § 7 ; la commande écrit la 1.11 (INTEGRATION_NOYAU.md)
    assert all(l["erreur"] is None for l in lignes), [(l["document"], l["erreur"]) for l in lignes if l["erreur"]]
    # le récapitulatif sur la sortie standard : dix documents, aucune erreur
    recap = json.loads(p.stdout.strip().splitlines()[-1])
    assert recap["documents"] == 10 and recap["erreurs"] == 0
    # § 3 : SORTIE.manifeste.json (comptes, versions, coûts par phase)
    manifeste = json.loads(chaine["lot"][0][2].with_suffix(".manifeste.json").read_text(encoding="utf-8"))
    assert manifeste["documents"] == 10 and manifeste["erreurs"] == 0 and manifeste["incomplets"] == 0
    assert manifeste["protocole"] == "1.11"


def test_toute_sortie_est_conforme_au_validateur_du_protocole(chaine):
    """§ 5 : « le validateur de schéma accepte toutes les sorties »."""
    lignes = chaine["lot"][0][1]
    erreurs = valider_lignes(chaine["dossier"], "lot", lignes)
    assert len(erreurs) == len(lignes) == 10
    assert erreurs == [[] for _ in lignes], erreurs


def test_la_sortie_dit_ce_qu_elle_est(chaine):
    """§ 3, E9 : la qualification est obligatoire ; le noyau 0.4 se dit non qualifié pour la production (NOYAU_0_4.md, § 7 :
    `raisonneur` noyau-0.4, `versions.k_mode`, `versions.langues` ; `versions.reglages.index_perime` absent d'une chaîne à jour)."""
    langue_de = {d["id"]: d["langue"] for d in chaine["entree"]}
    for l in chaine["lot"][0][1]:
        assert l["raisonneur"] == "noyau-0.4"
        assert "non qualifié pour la production" in l["qualification"]
        assert isinstance(l["complet"], bool)
        v = l["versions"]
        assert v["noyau"] == "noyau 0.4"
        assert v["k_mode"]["mode"] == "historique" and v["k_mode"]["usage"] == "normal"      # le K par défaut : l'adaptateur historique
        assert v["langues"]["texte"] == langue_de[l["document"]] and v["langues"]["requete"] == langue_de[l["document"]]
        assert "index_perime" not in v["reglages"]
        assert "udpipe" in v["analyseur"]
        # le lecteur est celui dont l'empreinte est déclarée (docs/INSTALLATION.md)
        for sha in MODELES_ATTENDUS.values():
            assert sha in v["analyseur"], "le modèle utilisé n'est pas celui dont l'empreinte est déclarée"


def test_le_mode_texte_donne_une_ligne_sur_la_sortie_standard(chaine):
    """§ 2 : --texte : un seul document, sa ligne de sortie va sur la sortie standard."""
    p = lancer(["--base", str(chaine["base"]), "--texte", "A hermit prays beside a sleeping lion.", "--langue", "en"])
    assert p.returncode == 0, p.stdout + p.stderr
    ligne = json.loads(p.stdout.strip().splitlines()[-1])
    assert ligne["protocole"] == "1.11" and ligne["erreur"] is None
    assert valider_lignes(chaine["dossier"], "texte", [ligne]) == [[]]


@pytest.mark.parametrize("args", [
    ["--option-inconnue"],
    ["--texte", "x"],                                  # --base est requis
    ["--base", "/nonexistent-ci", "--texte", "x"],     # dossier introuvable
    ["--base", ".", "--texte", "x", "--langue", "de"],
    ["--base", ".", "--texte", "x", "--budget", "0"],
])
def test_une_erreur_d_usage_donne_le_code_2(chaine, args):
    """§ 2 : « une option inconnue donne le message d'usage et le code 2 » (et toute erreur d'usage)."""
    p = lancer(args)
    assert p.returncode == 2, (args, p.returncode, p.stderr[-500:])
    assert "usage" in p.stderr


def test_une_ligne_d_entree_fautive_donne_une_ligne_erreur_sans_arreter_le_lot(chaine):
    """§ 3 : « une ligne fautive donne une ligne `erreur` pour ce document, sans arrêter le lot »."""
    entree, sortie = chaine["dossier"] / "faute.jsonl", chaine["dossier"] / "faute.sortie.jsonl"
    entree.write_text(json.dumps({"id": "ok", "texte": "A lion lies down.", "langue": "en"}) + "\n"
                      + json.dumps({"id": "sans-texte", "langue": "en"}) + "\n", encoding="utf-8")
    p = lancer(["--base", str(chaine["base"]), "--entree", str(entree), "--sortie", str(sortie)])
    assert p.returncode == 0, p.stdout + p.stderr
    l_ok, l_ko = lire_jsonl(sortie)
    assert l_ok["erreur"] is None
    assert l_ko["erreur"]["code"] in CODES_ERREUR_ENTREE and not l_ko["codes"]
    assert valider_lignes(chaine["dossier"], "faute", [l_ok, l_ko]) == [[], []]


def test_la_sortie_est_deterministe_hors_couts(chaine):
    """Deux lots identiques : mêmes codes, mêmes statuts (les coûts en ms dépendent de la machine)."""
    def resume(lignes):
        return [(l["document"], sorted((c["notation"], c["satisfaction"]["statut"]) for c in l["codes"])) for l in lignes]
    assert resume(chaine["lot"][0][1]) == resume(chaine["lot"][1][1])


# --- 2. un code Iconclass rendu sur un texte anglais, avec sa preuve vérifiée -------------------------------------------------

def preuves_verifiees(ligne):
    return [(c["notation"], p) for c in ligne["codes"] for p in c["satisfaction"]["preuves"] if p.get("verificateur") == "accepte"]


def test_au_moins_un_code_est_rendu_sur_un_texte_anglais_avec_sa_preuve_verifiee(chaine):
    """Le vérificateur du noyau (verificateur.pl) accepte la preuve : `verificateur: "accepte"`, une dérivation positive,
    et le terme de preuve est celui de la forme `preuve(Notation, ...)` (§ 3, les preuves)."""
    anglais = [l for l in chaine["lot"][0][1] if l["document"].startswith("en-")]
    assert len(anglais) == 5
    trouvees = [(l["document"], n, p) for l in anglais for n, p in preuves_verifiees(l)]
    assert trouvees, "aucun code anglais n'a de preuve acceptée par le vérificateur"
    for doc, notation, p in trouvees:
        assert p["terme"].startswith(f"preuve('{notation}'"), (doc, notation, p["terme"][:80])
        assert p["derivation"]["positive"] is True, (doc, notation)
        assert p["belnap"] in ("V", "F", "B", "N", "T") or isinstance(p["belnap"], str)


def test_chaque_notation_rendue_existe_dans_la_base_de_la_ci(chaine):
    """Pas de notation inventée : toute notation rendue est une notation de l'extrait d'Iconclass (base/iconclass.pl)."""
    texte = (chaine["base"] / "iconclass.pl").read_text(encoding="utf-8")
    for l in chaine["lot"][0][1]:
        for c in l["codes"]:
            base = c["notation"]
            assert f"n('{base}')." in texte or "(" in base, f"{l['document']} : {base} n'est pas dans l'extrait d'Iconclass"


# --- 2 bis. la fraîcheur de la chaîne, et le K de la CI --------------------------------------------------------------------------

@pytest.mark.parametrize("maillon", ["libelles_lus", "definitions_index", "requetes_index"])
def test_une_chaine_dont_un_maillon_n_a_pas_son_empreinte_de_code_est_refusee(chaine, maillon):
    """docs/INSTALLATION.md, « La chaîne de la base » : la commande refuse (`index_perime`, code 2) un maillon sans PRODUIT.code.empreinte ;
    la base de la CI, elle, porte les trois (la construction l'a contrôlée) et a été acceptée par le lot."""
    for m in ("libelles_lus", "definitions_index", "requetes_index"):
        assert (chaine["base"] / f"{m}.code.empreinte").is_file(), f"{m}.code.empreinte manquant dans la base de la CI"
    copie = chaine["dossier"] / f"base_sans_{maillon}"
    shutil.copytree(chaine["base"], copie)
    (copie / f"{maillon}.code.empreinte").unlink()
    p = lancer(["--base", str(copie), "--texte", "A lion.", "--langue", "en"])
    assert p.returncode == 2, (maillon, p.returncode, p.stderr[-500:])
    assert "index_perime" in p.stderr and f"{maillon}.code.empreinte" in p.stderr


def test_le_lot_avec_le_k_de_la_ci_est_refuse_sans_k_essai_et_conforme_avec(chaine):
    """Le K construit depuis les extraits (oedipamaas/k/configs/ci.pl) porte usage(tests) : la commande le refuse sans `--k-essai`
    (`k_d_essai_refuse`, code 2) ; avec, le lot est traité, conforme au protocole, et chaque ligne dit son K, son mode et son usage."""
    k = chaine["dossier"] / "k_ci"
    r = subprocess.run(["swipl", str(RACINE / "oedipamaas" / "k" / "construire.pl"), "--config", "oedipamaas/k/configs/ci.pl",
                        "--sortie", str(k)], capture_output=True, text=True, cwd=RACINE, env=ENV, timeout=900)
    assert r.returncode == 0, r.stdout[-2000:] + r.stderr[-2000:]
    entree = DONNEES / "textes" / "descriptions.jsonl"
    sans = lancer(["--base", str(chaine["base"]), "--k", str(k), "--texte", "A lion.", "--langue", "en"])
    assert sans.returncode == 2 and "k_d_essai_refuse" in sans.stderr, (sans.returncode, sans.stderr[-500:])
    sortie = chaine["dossier"] / "sortie_k_ci.jsonl"
    p = lancer(["--base", str(chaine["base"]), "--k", str(k), "--k-essai", "--entree", str(entree), "--sortie", str(sortie)])
    assert p.returncode == 0, p.stdout + p.stderr
    lignes = lire_jsonl(sortie)
    assert [l["document"] for l in lignes] == [d["id"] for d in chaine["entree"]]
    assert all(l["erreur"] is None for l in lignes)
    assert valider_lignes(chaine["dossier"], "lot_k_ci", lignes) == [[] for _ in lignes]
    for l in lignes:
        v = l["versions"]
        assert v["k"].startswith("k_ci_0_1 ; noyau 0.4 ; "), v["k"]
        assert v["k_mode"] == {"mode": "attestees_seules", "options": [], "usage": "tests"}, v["k_mode"]
        assert "index_perime" not in v["reglages"]


# --- 3. le français : l'état actuel, dit tel quel ---------------------------------------------------------------------------

def test_les_textes_francais_sont_traites_sans_erreur_et_l_etat_du_francais_est_enregistre(chaine):
    """Le français passe par le lecteur UDPipe français puis par connaissances_fr (WOLF, via la base) : les cinq documents
    sont traités, conformes au protocole, sans erreur. Ce test NE CONTRÔLE PAS la qualité des codes français. L'état du
    français dans K (aujourd'hui aucun mot français visible du noyau en mode `attestees_seules`) est constaté par
    tests/plunit/test_k_ci.pl, sur K construit depuis les mêmes extraits."""
    francais = [l for l in chaine["lot"][0][1] if l["document"].startswith("fr-")]
    assert len(francais) == 5
    assert all(l["erreur"] is None for l in francais)
    assert all(l["versions"]["k"].count("wolf omw-1.4") >= 1 for l in francais)
    resultat = {l["document"]: len(l["codes"]) for l in chaine["lot"][0][1]}
    (chaine["dossier"] / "resultat_chaine_ci.json").write_text(json.dumps(
        {"codes_par_document": resultat, "duree_base_s": chaine["duree_base_s"],
         "duree_lot_s": round(chaine["lot"][0][0].duree, 1)}, ensure_ascii=False, indent=1), encoding="utf-8")
    print("\nchaîne CI :", json.dumps(resultat, ensure_ascii=False), "base :", chaine["duree_base_s"], "s ; lot :",
          round(chaine["lot"][0][0].duree, 1), "s")
