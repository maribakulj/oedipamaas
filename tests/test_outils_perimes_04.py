"""Les outils périmés par le passage à 0.4, passés à l'interface 0.4 (docs/NOYAU_0_4.md ; docs/INTEGRATION_NOYAU.md, § 3) :
outils/croise/sonder.pl, outils/requetes/comparer.pl, outils/vertical/coder.pl, avec le choix du K de outils/noyau/choix_k.pl ;
et outils/noyau/injection.py, dont un motif introuvable est une erreur.

Ce que la spécification dit, et que ces tests vérifient (chacun exécute l'outil sur un petit cas et compte) :
- sonder : K à sens/4 et le lien positif de la satisfaction (nœuds du type, chemin canonique) : le nombre de sens et le lien
  d'un mot du graphe vers le type manquant sont non nuls quand WordNet les donne ; un mot du graphe d'une autre catégorie de
  même lemme est relevé (« ailleurs ») ;
- comparer : inclusion:comparer/6 avec langue_requete(LQ) ; aucune paire n'est perdue en « echec » ; les verdicts sont ceux de
  l'inclusion (un teckel est un animal : « teckel » est incluse dans « animal ») ;
- coder : les hypothèses d'une preuve sont des hyp(Nature, Contenu) : le compte des preuves qui supposent un sens
  (hyp(lecture_sens, sens_suppose(_, _, _))) n'est pas nul sur un texte dont les codes sont conditionnels ;
- les trois outils disent le mode du K, refusent une option inconnue, et n'écrasent jamais une mesure ancienne ;
- injection : un motif de mutation introuvable arrête l'outil (code 2), il ne se contente pas de le dire.
Les tests de sonder, comparer et coder demandent la base, WordNet en fichiers Prolog (et, pour coder, l'analyseur et les textes de
développement) ; sans eux, ils sont sautés."""
import importlib.util
import json
import os
import pathlib
import shutil
import subprocess

import pytest

R = pathlib.Path(__file__).resolve().parent.parent
D = pathlib.Path(os.environ.get("OEDIPAMAAS_DONNEES", "/home/user/donnees"))
BASE = pathlib.Path(os.environ.get("OEDIPAMAAS_BASE", D / "base"))
WN = D / "prolog"
TEXTES = D / "vertical" / "textes.json"

avec_base = pytest.mark.skipif(
    not (shutil.which("swipl") and (BASE / "ressources.qlf").exists() and (WN / "wn_ent.pl").exists()),
    reason="la base ou WordNet manquent")


def swipl(script, *args, check=True):
    p = subprocess.run(["swipl", str(R / script), *map(str, args)], capture_output=True, text=True,
                       env=dict(os.environ, LANG="C.UTF-8", LC_ALL="C.UTF-8"), timeout=900)
    if check:
        assert p.returncode == 0, p.stderr[-3000:]
    return p


def ecrire(chemin, objet):
    chemin.write_text(json.dumps(objet), encoding="utf-8")
    return chemin


# ---------------------------------------------------------------------------------------------------------------------
# sonder.pl

FAITS_CHIEN = [["texte", "A dog sings."], ["doc", "en", "description"], ["entite", "e1", "dog", "p1"],
               ["evenement", "v1", "sing", "p1"]]


@pytest.fixture(scope="module")
def sonde(tmp_path_factory):
    d = tmp_path_factory.mktemp("sonde")
    echecs = ecrire(d / "echecs.json", [{"k": 1, "genre": "positif", "notation": "X",
                                         "manquants": ["type(v(x),animal)", "type(v(x),singer)", "type(v(x),zzzzqq)"]}])
    faits = ecrire(d / "faits.json", [{"k": 1, "genre": "positif", "langue": "en", "faits": FAITS_CHIEN}])
    sortie = d / "sonde.json"
    swipl("outils/croise/sonder.pl", BASE, echecs, faits, sortie)
    return json.loads(sortie.read_text(encoding="utf-8")), (echecs, faits, sortie)


@avec_base
def test_sonder_compte_les_sens_et_le_lien(sonde):
    r, _ = sonde
    assert len(r) == 1 and r[0]["langue"] == "en"
    atomes = {a["mot"]: a for a in r[0]["atomes"]}
    animal = atomes["animal"]
    assert animal["sens_demande"] > 0                          # K:sens/4 : le mot demandé a des sens
    chien = next(m for m in animal["mots_du_graphe"] if m["mot"] == "dog")
    assert chien["sens"] > 0                                   # le mot du graphe aussi
    assert chien["lien"] not in (None, "null") and chien["lien"].startswith("[")      # un chemin canonique de nœuds
    assert chien["certain"] in (True, False) and chien["faits_certains"] in (True, False)
    assert atomes["zzzzqq"]["sens_demande"] == 0               # un mot inconnu de K : 0, jamais une erreur


@avec_base
def test_sonder_releve_les_mots_d_une_autre_categorie(sonde):
    r, _ = sonde
    singer = next(a for a in r[0]["atomes"] if a["mot"] == "singer")
    assert {"categorie": "v", "mot": "sing"} in singer["ailleurs"]       # « singer » et « sing » : même lemme


@avec_base
def test_sonder_dit_le_mode_du_k(sonde):
    r, _ = sonde
    assert r[0]["k_mode"]["mode"] == "historique" and r[0]["k_mode"]["usage"] == "normal"


@avec_base
def test_sonder_n_ecrase_pas_et_refuse_les_options_inconnues(sonde, tmp_path):
    _, (echecs, faits, sortie) = sonde
    avant = sortie.read_bytes()
    p = swipl("outils/croise/sonder.pl", BASE, echecs, faits, sortie, check=False)
    assert p.returncode != 0 and "ne se r" in p.stderr and sortie.read_bytes() == avant
    p = swipl("outils/croise/sonder.pl", BASE, echecs, faits, tmp_path / "x.json", "--inconnue", check=False)
    assert p.returncode != 0 and not (tmp_path / "x.json").exists()
    p = swipl("outils/croise/sonder.pl", BASE, echecs, faits, tmp_path / "y.json", "--k-convention", "d31", check=False)
    assert p.returncode != 0 and not (tmp_path / "y.json").exists()


@avec_base
def test_sonder_echoue_si_un_echec_n_a_pas_de_faits(sonde, tmp_path):
    _, (echecs, _, _) = sonde
    faits = ecrire(tmp_path / "faits.json", [{"k": 2, "genre": "positif", "langue": "en", "faits": FAITS_CHIEN}])
    p = swipl("outils/croise/sonder.pl", BASE, echecs, faits, tmp_path / "z.json", check=False)
    assert p.returncode != 0 and not (tmp_path / "z.json").exists()


# ---------------------------------------------------------------------------------------------------------------------
# requetes/comparer.pl

def compilee(k, suffisante, langue="en"):
    return {"k": k, "notation": f"N{k}", "langue": langue, "type": "classe", "statut": "compilee", "famille": "classe-simple",
            "suffisante": suffisante, "necessaire": "aucune"}


def reference(k, suffisante, langue="en"):
    return {"k": k, "notation": f"N{k}", "langue": langue, "suffisante": suffisante}


def req(k, mot):
    return f"requete('N{k}', type(v(x), {mot}))"


@pytest.fixture(scope="module")
def comparaison(tmp_path_factory):
    d = tmp_path_factory.mktemp("comparer")
    # compilée / référence : égales ; teckel / animal ; animal / teckel ; teckel / chat. « dachshund » n'a qu'un sens (WordNet),
    # qui est un animal ; K : l'inclusion demande que chaque nœud du type atteigne l'autre type (avec « dog », sept sens, la
    # négation n'est pas transmise : indéterminé, ce que le comparateur dit)
    paires = [(1, "dachshund", "dachshund"), (2, "dachshund", "animal"), (3, "animal", "dachshund"), (4, "dachshund", "cat")]
    c = ecrire(d / "compilees.json", [compilee(k, req(k, a)) for k, a, _ in paires])
    r = ecrire(d / "reference.json", [reference(k, req(k, b)) for k, _, b in paires])
    sortie = d / "comparaison.json"
    swipl("outils/requetes/comparer.pl", BASE, c, r, sortie)
    return {x["k"]: x for x in json.loads(sortie.read_text(encoding="utf-8"))}, (c, r, sortie)


@avec_base
def test_comparer_rend_les_verdicts_de_l_inclusion(comparaison):
    v, _ = comparaison
    assert len(v) == 4
    assert v[1]["verdict"] == "exacte"
    assert v[2]["verdict"] == "trop_forte"          # compilée (teckel) ⊆ référence (animal) : sûre, elle manquera des cas
    assert v[3]["verdict"] == "trop_faible"         # référence (teckel) ⊆ compilée (animal) : dangereuse
    assert v[4]["verdict"] == "incomparable"        # ni l'une ni l'autre


@avec_base
def test_comparer_ne_perd_aucune_paire_en_echec(comparaison):
    v, _ = comparaison
    assert all(x["verdict"] != "echec" for x in v.values())
    assert all(x["k_mode"]["mode"] == "historique" for x in v.values())


@avec_base
def test_comparer_sans_normalisation_et_n_ecrase_pas(comparaison, tmp_path):
    _, (c, r, sortie) = comparaison
    s = tmp_path / "sans.json"
    swipl("outils/requetes/comparer.pl", BASE, c, r, s, "sans_normalisation")
    assert {x["k"]: x["verdict"] for x in json.loads(s.read_text(encoding="utf-8"))}[2] == "trop_forte"
    avant = sortie.read_bytes()
    p = swipl("outils/requetes/comparer.pl", BASE, c, r, sortie, check=False)
    assert p.returncode != 0 and "ne se r" in p.stderr and sortie.read_bytes() == avant


@avec_base
def test_comparer_refuse_deux_requetes_de_langues_differentes(tmp_path):
    c = ecrire(tmp_path / "c.json", [compilee(1, req(1, "dog"), "en")])
    r = ecrire(tmp_path / "r.json", [reference(1, req(1, "dog"), "fr")])
    p = swipl("outils/requetes/comparer.pl", BASE, c, r, tmp_path / "s.json", check=False)
    assert p.returncode != 0 and not (tmp_path / "s.json").exists()


# ---------------------------------------------------------------------------------------------------------------------
# vertical/coder.pl

@pytest.fixture(scope="module")
def codage(tmp_path_factory):
    if not TEXTES.exists():
        pytest.skip("les textes de développement manquent")
    fiche = next(f for f in json.loads(TEXTES.read_text(encoding="utf-8")) if int(f["k"]) == 51)
    d = tmp_path_factory.mktemp("coder")
    entree = ecrire(d / "textes.json", [{k: fiche[k] for k in ("k", "notation", "langue", "positif")}])
    sortie = d / "codage.json"
    swipl("outils/vertical/coder.pl", BASE, entree, sortie)
    return json.loads(sortie.read_text(encoding="utf-8")), json.loads((d / "codage.json.passe.json").read_text(encoding="utf-8")), \
        (entree, sortie)


@avec_base
def test_coder_compte_les_sens_supposes(codage):
    r, _, _ = codage
    pos = r[0]["positif"]
    assert pos["comptes"].get("conditionnel", 0) > 0                  # des codes conditionnels (K sans exhaustivité déclarée)
    assert pos["conditionnels_par_sens"] > 0                          # dont une preuve suppose un sens : hyp(lecture_sens, sens_suppose(...))


@avec_base
def test_coder_dit_le_mode_du_k(codage):
    _, passe, _ = codage
    assert passe["k_mode"]["mode"] == "historique" and passe["k_mode"]["module"] == "adaptateur_historique"


@avec_base
def test_coder_n_ecrase_pas_et_refuse_les_options_inconnues(codage, tmp_path):
    _, _, (entree, sortie) = codage
    avant = sortie.read_bytes()
    p = swipl("outils/vertical/coder.pl", BASE, entree, sortie, check=False)
    assert p.returncode != 0 and "ne se r" in p.stderr and sortie.read_bytes() == avant
    p = swipl("outils/vertical/coder.pl", BASE, entree, tmp_path / "x.json", "--k-convention", "d31", check=False)
    assert p.returncode != 0 and not (tmp_path / "x.json").exists()


# ---------------------------------------------------------------------------------------------------------------------
# noyau/injection.py : un motif introuvable est une erreur

@pytest.fixture(scope="module")
def injection():
    spec = importlib.util.spec_from_file_location("injection", R / "outils" / "noyau" / "injection.py")
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


def test_injection_tous_les_motifs_sont_dans_le_moteur(injection):
    assert injection.motifs_introuvables() == []
    assert sum(len(f) for _, _, f, _ in injection.CIBLES) == 58


def test_injection_un_motif_introuvable_est_signale(injection):
    cibles = (("moteur", "satisfaction.pl", {"défaut fictif": ("ce motif n'existe pas dans le moteur", "x")},
               injection.BANCS_NOYAU),)
    assert injection.motifs_introuvables(cibles) == [("satisfaction.pl", "défaut fictif", 0)]
    # un second motif introuvable (le premier existe) est trouvé aussi
    cibles = (("moteur", "satisfaction.pl", {"deux motifs": ("satisfaire(K, G, Q, Opts, R)", "x",
                                                           "ce motif n'existe pas non plus", "y")},
               injection.BANCS_NOYAU),)
    assert [m[2] for m in injection.motifs_introuvables(cibles)] == [1]


def test_injection_s_arrete_avec_le_code_2(injection, monkeypatch, capsys):
    monkeypatch.setattr(injection, "CIBLES", (("moteur", "satisfaction.pl", {"défaut fictif": ("introuvable", "x")},
                                               injection.BANCS_NOYAU),))
    assert injection.main([]) == 2                                      # avant tout test : aucune mesure
    assert "introuvable" in capsys.readouterr().err


def test_injection_en_ligne_de_commande_motifs():
    p = subprocess.run(["python3", str(R / "outils" / "noyau" / "injection.py"), "--motifs"], capture_output=True, text=True)
    assert p.returncode == 0 and "tous les motifs" in p.stdout
