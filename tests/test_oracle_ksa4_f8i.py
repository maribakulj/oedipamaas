"""KSA-4, famille F8i : les formes X1 et X2 (revue du 20/12) et la vérité vide, confrontées à l'oracle O2 (oracle_monde_t2) sur les cas GÉNÉRÉS.

Source des attendus : AMENDEMENT_CAMPAGNE_A_V2.md, § 2.2 (L-INC6 : chemin réfuté sans arête réfutée, X1 ; chemin réfuté resté dans K⁻ à côté d'une arête
réfutée, X2), § 3.1 (variantes de F8i ; le juge classe L-INC6) ; REVUE_SEMANTIQUE du 20/12 (formes X1 et X2, vérité vide d'X1 lue sous O2).

Ce que le test confronte : le générateur et le juge Prolog (ksa_struct.pl : `ksa_chemin_refute_restant/1`, `ksa_verite_vide_structurelle/3`, qui sont des lectures
de la STRUCTURE d'un cas, sans noyau) à deux recalculs indépendants écrits ici avec les seules données d'export (la vue, au format d'O2) :
  - la vérité vide : O2 énumère les mondes admissibles de σ = (x -> e1, y -> e2) sous Π_tous ; la structure doit dire « vide » exactement quand O2 trouve 0 monde ;
  - le chemin réfuté restant : après retrait des arêtes réfutées (celles d'O2 : `aretes_refutees`), une composante d'alias quelconques relie encore les extrémités
    d'un distincts certain ; « sans arête » si O2 n'en trouve aucune, « avec arête » sinon.
Aucune donnée générée n'est conservée dans le dépôt : l'export est écrit dans le dossier temporaire du test. La graine variable (OEDIPAMAAS_KSA_F8I_GRAINE_O2)
remplace la graine fixe 17120009 ; OEDIPAMAAS_KSA_F8I_N_O2 (défaut 150) : le nombre d'indices par graine."""
import json
import os
import subprocess
import sys
from pathlib import Path

import pytest

DEPOT = Path(__file__).resolve().parent.parent
_REP = os.environ.get("ORACLE04_REPERTOIRE") or str(Path(__file__).resolve().parent / "oracle")
sys.path.insert(0, _REP)
import oracle_monde_t2 as W  # noqa: E402  (O2)

pytestmark = pytest.mark.campagne_a
ENV = dict(os.environ, LANG="C.UTF-8", LC_ALL="C.UTF-8", PYTHONDONTWRITEBYTECODE="1")
N = int(os.environ.get("OEDIPAMAAS_KSA_F8I_N_O2", "150"))
GRAINES = [17120001, 17120003, int(os.environ.get("OEDIPAMAAS_KSA_F8I_GRAINE_O2", "17120009"))]
BORNES = dict(W.BORNES_DEFAUT, atomes_requete=4)       # la dérogation déclarée de F8i : Q6 a quatre feuilles


def _exporter(tmp_path, graine):
    sortie = tmp_path / f"exp_{graine}"
    p = subprocess.run(["swipl", "-g", "main", "-t", "halt", str(DEPOT / "tests/plunit/campagne_a/ksa_cli.pl"), "--", "exporter", "--sortie", str(sortie),
                        "--generes", "--familles", "f8i", "--n", str(N), "--graines", str(graine)],
                       capture_output=True, text=True, env=ENV, stdin=subprocess.DEVNULL, cwd=DEPOT, timeout=900)
    assert p.returncode == 0, p.stderr[-1500:]
    lignes = (sortie / "generes" / f"f8i_{graine}.jsonl").read_text(encoding="utf-8").splitlines()
    return {d["id"]: d for d in (json.loads(x) for x in lignes if x.strip()) if d["mode"] == "complet"}


def _structure(graine):
    """La lecture structurelle de ksa_struct.pl, par cas : id, X1 (sans arête), X2 (avec arête), vérité vide."""
    but = (f"use_module('{DEPOT}/tests/plunit/campagne_a/ksa_gen'), use_module('{DEPOT}/tests/plunit/campagne_a/ksa_struct'), "
           f"forall(between(0, {N - 1}, I), ( ksa_gen:ksa_gen_cas(f8i, {graine}, I, gcas(Id, _, Ms, LT, _, Gr, _, _)), "
           "ksa_struct:ksa_conflits(Ms, Cs), "
           "( ksa_struct:ksa_chemin_refute_restant(Ms) -> ( Cs == [] -> R = sans_arete ; R = avec_arete ) ; R = aucun ), "
           "( ksa_struct:ksa_verite_vide_structurelle(Ms, LT, Gr) -> V = vide ; V = non_vide ), "
           "format('~w ~w ~w~n', [Id, R, V]) ))")
    p = subprocess.run(["swipl", "-g", but, "-t", "halt"], capture_output=True, text=True, env=ENV, stdin=subprocess.DEVNULL, cwd=DEPOT, timeout=900)
    assert p.returncode == 0, p.stderr[-1500:]
    out = {}
    for ligne in p.stdout.splitlines():
        i, r, v = ligne.split()
        out[i] = (r, v)
    return out


def _composantes(cas):
    """Les composantes d'alias quelconques d'une vue (union-find écrit ici)."""
    pere = {}

    def trouver(x):
        pere.setdefault(x, x)
        while pere[x] != x:
            pere[x] = pere[pere[x]]
            x = pere[x]
        return x
    for d in cas["vue"]:
        if d["type"] == "alias":
            pere[trouver(d["args"][0])] = trouver(d["args"][1])
    return trouver


def _distincts_certains(cas):
    return [tuple(d["args"][:2]) for d in cas["vue"] if d["type"] == "distincts" and d["fondement"]["genre"] in ("attestee", "postulat")]


def _chemin_refute_restant(cas):
    """Après retrait des arêtes réfutées d'O2, un distincts certain a ses deux extrémités dans une même composante d'alias quelconques."""
    km = W.k_moins(cas)
    trouver = _composantes(km)
    for u, v in _distincts_certains(km):
        if trouver(u) == trouver(v):
            return True
    return False


def _sigma(cas):
    return {"x": "e1", "y": "e2"} if any(a["op"] == "distincts" for a in cas["requete"]["args"]) else {"x": "e1"}


@pytest.fixture(scope="module", params=GRAINES, ids=lambda g: f"graine_{g}")
def jeu(request, tmp_path_factory):
    g = request.param
    cas = _exporter(tmp_path_factory.mktemp("f8i"), g)
    return g, cas, _structure(g)


def test_les_cas_sont_dans_le_fragment_d_o2(jeu):
    g, cas, _ = jeu
    assert len(cas) == N
    for i, c in cas.items():
        assert not W.hors_fragment(c, BORNES), i


def test_verite_vide_structurelle_egale_les_mondes_d_o2(jeu):
    """Le critère de vacuité du juge (structure) égale « 0 monde admissible » d'O2, sur chaque cas généré."""
    g, cas, struct = jeu
    ecarts = []
    vides = 0
    for i, c in cas.items():
        r = W.evaluer_instance(c, _sigma(c), "tous", bornes=BORNES)
        vides += r["vide"]
        if (struct[i][1] == "vide") != r["vide"]:
            ecarts.append((i, struct[i][1], r["nb_mondes"]))
    assert ecarts == [], f"graine {g} : {ecarts[:5]}"
    assert 0 < vides < len(cas)         # le test n'est pas vide : les deux issues sont observées


def test_chemin_refute_restant_egale_le_recalcul_par_o2(jeu):
    """X1 (sans arête réfutée) et X2 (avec) : le générateur voit la même chose qu'un recalcul sur K⁻ d'O2."""
    g, cas, struct = jeu
    ecarts = []
    for i, c in cas.items():
        reste = _chemin_refute_restant(c)
        aretes = W.aretes_refutees(c)
        attendu = ("sans_arete" if not aretes else "avec_arete") if reste else "aucun"
        if struct[i][0] != attendu:
            ecarts.append((i, struct[i][0], attendu))
    assert ecarts == [], f"graine {g} : {ecarts[:5]}"


def test_x1_x2_existent_et_x1_n_a_pas_d_arete_refutee_sous_o2(jeu):
    g, cas, struct = jeu
    x1 = [i for i, (r, _) in struct.items() if r == "sans_arete"]
    x2 = [i for i, (r, _) in struct.items() if r == "avec_arete"]
    assert len(x1) >= 0.05 * N and len(x2) >= 0.05 * N
    assert all(W.aretes_refutees(cas[i]) == [] for i in x1)
    assert all(len(W.aretes_refutees(cas[i])) == 1 for i in x2)


def test_x1_a_verite_vide_k_egal_k_moins_et_x1_non_vide_ailleurs(jeu):
    """Le cas limite : parmi les X1, ceux dont la seconde entité est close sur {i_a} seul sont à vérité vide (quelle que soit la requête : Adm ne dépend que de K et du
    graphe) ; ceux dont elle est close sur {i_a, i_r} ne le sont pas."""
    g, cas, struct = jeu
    x1 = [i for i, (r, _) in struct.items() if r == "sans_arete"]
    vide = [i for i in x1 if W.evaluer_instance(cas[i], _sigma(cas[i]), "tous", bornes=BORNES)["vide"]]
    non_vide = [i for i in x1 if i not in vide]
    assert vide and non_vide
    for i in x1:
        assert W.k_moins(cas[i])["vue"] == cas[i]["vue"]            # K = K⁻
