"""Tests indépendants, de bout en bout par la commande, d'après la spécification seule (SPEC_IMPL_I3_I5_TEMOIN.md, notée
SPEC, amendements v0.2 compris ; docs/CHEMIN_COMPLET_2612.md, § 3, I-1 à I-6) : versions.politique (I-3), approbation par langue et par schéma (I-4),
statuts et preuves inchangés (I-1, I-2), témoins et sans_lien_lexical (§ 3), non-régression contre la configuration C0.

Données (hors dépôt) : base et K du chemin 26/12, UDPipe et ses modèles. Absents, les tests sont sautés.
    OEDIPAMAAS_BASE_CHEMIN   défaut /home/user/donnees/chemin_2612/base
    OEDIPAMAAS_K_CHEMIN      défaut /home/user/donnees/chemin_2612/k/p1_022
    OEDIPAMAAS_C0            défaut /home/user/donnees/chemin_2612 (entrees et sorties 1.8 de C0)
    OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES
Générateurs : graine fixée 2612, et graine variable par OEDIPAMAAS_GRAINE_TEMOIN (dite dans les messages d'échec).
Durée : trois lancements de la commande, une dizaine de minutes."""
import copy
import json
import os
import random
import re
import shutil
import subprocess
import unicodedata
from pathlib import Path

import pytest

RACINE = Path(__file__).resolve().parents[1]
SOCLE = RACINE / "oedipamaas" / "socle"
BASE = Path(os.environ.get("OEDIPAMAAS_BASE_CHEMIN", "/home/user/donnees/chemin_2612/base"))
K = Path(os.environ.get("OEDIPAMAAS_K_CHEMIN", "/home/user/donnees/chemin_2612/k/p1_022"))
C0 = Path(os.environ.get("OEDIPAMAAS_C0", "/home/user/donnees/chemin_2612"))
UDPIPE = os.environ.get("OEDIPAMAAS_UDPIPE", "")
MODELES = os.environ.get("OEDIPAMAAS_MODELES", "")
ENV = {**os.environ, "LANG": "C.UTF-8", "LC_ALL": "C.UTF-8", "OEDIPAMAAS_INDEX_PERIME": "accepter"}
GRAINE_VARIABLE = int(os.environ.get("OEDIPAMAAS_GRAINE_TEMOIN") or random.SystemRandom().randrange(10 ** 6))

pytestmark = [
    pytest.mark.skipif(shutil.which("swipl") is None, reason="swipl absent"),
    pytest.mark.skipif(not (BASE / "requetes_index.pl").exists(), reason=f"base compilée absente ({BASE})"),
    pytest.mark.skipif(not (K / "k.pl").exists(), reason=f"K absent ({K})"),
    pytest.mark.skipif(not (UDPIPE and os.access(UDPIPE, os.X_OK)), reason="OEDIPAMAAS_UDPIPE absent ou non exécutable"),
    pytest.mark.skipif(not (MODELES and Path(MODELES).is_dir()), reason="OEDIPAMAAS_MODELES absent"),
]

TYPES_APPUI = {"mot_egal", "chemin_de_sens", "couverture", "designation", "alias", "egalite", "contrainte"}
CONTRAINTES = ("distincts(", "meme(", "nombre(")     # SPEC v0.2 : « distincts, meme... » ; nombre/2 : contrainte de nombre
CLES_TEMOIN = {"atome", "referent", "assertion", "champ", "debut", "fin", "mot", "portee", "type_appui"}


# ----------------------------------------------------------------------------------------------------------------------
# Les documents
# ----------------------------------------------------------------------------------------------------------------------

def doc(i, langue, **champs):
    return {"protocole": "1.0", "id": i, "langue": langue, **champs}


DOCS_FIXES = [
    doc("peinture_en", "en", texte="The painting depicts another painting."),
    doc("peinture_fr", "fr", texte="Le tableau représente un autre tableau."),
    # limite : blancs de tête, caractère hors du plan de base, accents, le champ « description » à côté d'un titre
    doc("peinture_desc", "en", titre="Saint George", description="  \n🎨 A lion. The painting depicts another painting.\n"),
    doc("george_en", "en", texte="Saint George slays the dragon."),
    doc("george_fr", "fr", texte="Saint Georges terrasse le dragon."),
    # limite : accents décomposés (NFD), ligatures, apostrophe typographique, espaces insécables
    doc("nfd", "fr", texte=unicodedata.normalize("NFD", "Une église décorée. Un évêque et un lion.")),
    doc("ligatures", "fr", texte="L’œuvre : l’évêque près d’un lion."),
    doc("blancs", "en", texte="A lion\u00a0and\u00a0a\u200bdog… and\ta  horse.\r\n"),
    doc("balises", "en", texte="<p>A lion.</p> A dog &amp; a horse."),
]


def docs_generes(graine, n, prefixe):
    r = random.Random(graine)
    noms = {"en": ["lion", "dog", "horse", "king", "angel", "ship", "painting", "cross"],
            "fr": ["lion", "chien", "cheval", "roi", "ange", "navire", "tableau", "crucifix"]}
    gabarits = {"en": ["The {a} depicts another {a}.", "A {a} and a {b}.", "A {a}. Another {a}.", "{n} holds a {a}."],
                "fr": ["Le {a} représente un autre {a}.", "Un {a} et un {b}.", "Un {a}. Un autre {a}.", "{n} tient un {a}."]}
    res = []
    for i in range(n):
        lg = r.choice(["en", "fr"])
        a, b = r.sample(noms[lg], 2)
        t = r.choice(gabarits[lg]).format(a=a, b=b, n=r.choice(["Saint George", "Saint Michael", "Judith"]))
        t = r.choice(["", "  ", "\n\n", "Décor — ", "🎨 ", "Étude.\n"]) + t + r.choice(["", " \n"])
        champ = r.choice(["texte", "description"])
        res.append(doc(f"{prefixe}{i}", lg, **{champ: t}))
    return res


def echantillon_c0():
    """Des documents de C0 dont la sortie est complète (le délai n'y joue pas) : [(entree, sortie_1_8)]."""
    r = random.Random(2612)
    res = []
    for nom, n in (("tc5_400", 25), ("reel_300", 15)):
        e, s = C0 / f"entree_{nom}.jsonl", C0 / f"sortie_{nom}" / "s.jsonl"
        if not (e.exists() and s.exists()):
            return []
        entrees = {d["id"]: d for d in lire_jsonl(e)}
        sorties = [o for o in lire_jsonl(s) if o["erreur"] is None and o["complet"] and o["complet_diagnostic"]
                   and o["couts_ms"] and o["couts_ms"].get("raisonnement", 10 ** 9) < 8000]
        res += [(entrees[o["document"]], o) for o in r.sample(sorties, n)]
    return res


def lire_jsonl(chemin):
    return [json.loads(l) for l in Path(chemin).read_text(encoding="utf-8").split("\n") if l.strip()]


def ecrire_jsonl(chemin, lignes):
    chemin.write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in lignes), encoding="utf-8")


# ----------------------------------------------------------------------------------------------------------------------
# Les lancements
# ----------------------------------------------------------------------------------------------------------------------

def commande(dossier, nom, docs, politique=None):
    """La commande publique ; avec politique (texte Prolog d'une liste), la même après assertz dans codage:familles_justifiees/1."""
    entree, sortie = dossier / f"{nom}.entree.jsonl", dossier / f"{nom}.sortie.jsonl"
    ecrire_jsonl(entree, docs)
    args = ["--base", str(BASE), "--k", str(K), "--entree", str(entree), "--sortie", str(sortie), "--delai-ms", "30000"]
    if politique is None:
        lance = ["swipl", str(SOCLE / "commande.pl")]
    else:
        script, fichier = dossier / f"{nom}_politique.pl", dossier / f"{nom}.politique"
        script.write_text(
            f":- use_module('{SOCLE}/oedipamaas').\n:- use_module('{SOCLE}/codage', []).\n:- initialization(main, main).\n"
            "main :- current_prolog_flag(argv, [F|Argv]),\n"
            "    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), read_term(S, P, []), close(S)),\n"
            "    assertz(codage:familles_justifiees(P)), oedipamaas:main(Argv).\n", encoding="utf-8")
        fichier.write_text(politique + ".\n", encoding="utf-8")
        lance = ["swipl", str(script), str(fichier)]
    p = subprocess.run(lance + args, capture_output=True, text=True, env=ENV, cwd=RACINE, timeout=3600)
    manifeste = dossier / f"{nom}.sortie.manifeste.json"
    return {"code": p.returncode, "stderr": p.stderr,
            "lignes": lire_jsonl(sortie) if sortie.exists() else [],
            "manifeste": json.loads(manifeste.read_text(encoding="utf-8")) if manifeste.exists() else None}


def prolog(dossier, nom, texte, *args):
    f = dossier / f"{nom}.pl"
    f.write_text(texte, encoding="utf-8")
    # « -- » : sans lui, swipl chargerait comme script un argument en .pl
    p = subprocess.run(["swipl", str(f), "--", *map(str, args)], capture_output=True, text=True, env=ENV, cwd=RACINE, timeout=900)
    assert p.returncode == 0, p.stderr[-3000:]
    return p.stdout


@pytest.fixture(scope="module")
def dossier(tmp_path_factory):
    return tmp_path_factory.mktemp("politique_temoin")


@pytest.fixture(scope="module")
def docs():
    return DOCS_FIXES + docs_generes(2612, 8, "gfix") + docs_generes(GRAINE_VARIABLE, 8, "gvar")


@pytest.fixture(scope="module")
def c0():
    e = echantillon_c0()
    if not e:
        pytest.skip(f"sorties de C0 absentes ({C0})")
    return e


@pytest.fixture(scope="module")
def sans(dossier, docs):
    """La commande telle quelle (liste vide), sur les documents construits et l'échantillon de C0."""
    reels = [d for d, _ in echantillon_c0()]
    r = commande(dossier, "sans", docs + reels)
    assert r["code"] == 0, r["stderr"][-3000:]
    erreurs = [(o["document"], o["erreur"]) for o in r["lignes"] if o["erreur"]]
    assert not erreurs, erreurs
    assert len(r["lignes"]) == len(docs) + len(reels)
    r["docs"] = {d["id"]: d for d in docs + reels}
    r["par_id"] = {o["document"]: o for o in r["lignes"]}
    return r


def preuves(lignes):
    for o in lignes:
        for c in o["codes"]:
            for p in c["satisfaction"]["preuves"]:
                yield o, c, p


@pytest.fixture(scope="module")
def jugements(dossier, sans):
    """Pour chaque terme de preuve : ses j(...) (atome écrit, référent) et s'il cite un chemin ou une couverture ; lu du terme."""
    termes = sorted({p["terme"] for _, _, p in preuves(sans["lignes"])})
    fichier = dossier / "termes.jsonl"
    ecrire_jsonl(fichier, [{"t": t} for t in termes])
    sortie = prolog(dossier, "lire_termes", """
:- use_module(library(json)).
:- initialization(main, main).
main([F]) :- set_stream(user_output, encoding(utf8)), open(F, read, S, [encoding(utf8)]),
    repeat, read_line_to_string(S, L), ( L == end_of_file -> ! ; atom_json_dict(L, D, []), un(D.t), fail ).
un(T0) :- term_string(preuve(_, _, _, _, Js, _), T0),
    findall(_{atome: As, referent: R}, ( member(j(_, A, Ap), Js), format(string(As), "~q", [A]),
            ( Ap = appui(_, E, _, _) -> format(string(R), "~w", [E]) ; R = null ) ), Xs),
    ( ( sub_term(X, Js), nonvar(X), ( X = chemin(_, _) ; X = couverture(_, _, _) ) ) -> Lex = true ; Lex = false ),
    json_write_dict(user_output, _{j: Xs, lexical: Lex}, [width(0)]), nl.
""", fichier)
    lus = [json.loads(l) for l in sortie.split("\n") if l.strip()]
    assert len(lus) == len(termes)
    return dict(zip(termes, lus))


# ----------------------------------------------------------------------------------------------------------------------
# § 3 : les témoins
# ----------------------------------------------------------------------------------------------------------------------

def occurrences(texte, mot):
    return [(m.start(), m.end()) for m in re.finditer(mot, texte)]


@pytest.mark.parametrize("i, champ, mot", [("peinture_en", "texte", "painting"), ("peinture_fr", "texte", "tableau"),
                                           ("peinture_desc", "description", "painting")])
def test_deux_occurrences_deux_decalages(sans, i, champ, mot):
    d, o = sans["docs"][i], sans["par_id"][i]
    attendues = occurrences(d[champ], mot)          # les places du mot, lues dans le champ tel que reçu
    assert len(attendues) == 2
    code = [c for c in o["codes"] if c["notation"] == "48C514"]
    assert code, "48C514 attendu sur cette phrase"
    ts = [t for p in code[0]["satisfaction"]["preuves"] for t in p["temoins"] if t["mot"] == mot]
    assert {(t["champ"], t["debut"], t["fin"]) for t in ts} == {(champ, a, b) for a, b in attendues}
    par_referent = {}
    for t in ts:
        par_referent.setdefault(t["referent"], set()).add((t["debut"], t["fin"]))
    assert len(par_referent) == 2 and all(len(v) == 1 for v in par_referent.values()), par_referent


def test_chaque_temoin_designe_son_passage(sans):
    """Tous les témoins de tous les documents (construits, générés, réels) : champ[debut:fin] == mot ; absent : null et raison."""
    fautes, n = [], 0
    for o, c, p in preuves(sans["lignes"]):
        d = sans["docs"][o["document"]]
        assert p["temoins"], (o["document"], c["notation"])
        for t in p["temoins"]:
            n += 1
            if not CLES_TEMOIN <= set(t):
                fautes.append((o["document"], c["notation"], "champs absents", CLES_TEMOIN - set(t)))
            elif t["debut"] is None:
                if not (t["fin"] is None and isinstance(t.get("raison"), str) and t["raison"]):
                    fautes.append((o["document"], c["notation"], "décalage absent sans raison", t))
            elif not (t["champ"] in ("texte", "description") and 0 <= t["debut"] < t["fin"] <= len(d[t["champ"]])
                      and d[t["champ"]][t["debut"]:t["fin"]] == t["mot"]):
                fautes.append((o["document"], c["notation"], t, d.get(t["champ"])))
    assert n > 1000
    assert not fautes, f"graine variable {GRAINE_VARIABLE} ; {len(fautes)} faute(s), premières : {fautes[:3]}"


def test_un_temoin_par_jugement(sans, jugements):
    """SPEC § 3 : « une entrée par atome de la requête satisfait (les j(...) du terme) », avec son atome et son référent."""
    fautes = []
    for o, c, p in preuves(sans["lignes"]):
        attendu = sorted((j["atome"], str(j["referent"])) for j in jugements[p["terme"]]["j"])
        obtenu = sorted((t["atome"], str(t["referent"])) for t in p["temoins"])
        if attendu != obtenu:
            fautes.append((o["document"], c["notation"], attendu, obtenu))
    assert not fautes, fautes[:3]


def test_sans_lien_lexical_d_apres_le_terme(sans, jugements):
    """SPEC § 3 : « vrai si la preuve ne cite aucun chemin ni aucune couverture » : sur toutes les preuves."""
    fautes = [(o["document"], c["notation"], p["sans_lien_lexical"], p["terme"]) for o, c, p in preuves(sans["lignes"])
              if p["sans_lien_lexical"] is not (not jugements[p["terme"]]["lexical"])]
    assert not fautes, fautes[:2]


@pytest.mark.parametrize("i", ["george_en", "george_fr"])
def test_nom_propre_sans_lien_lexical(sans, i):
    code = [c for c in sans["par_id"][i]["codes"] if c["notation"] == "11H(GEORGE)"]
    assert code, "11H(GEORGE) attendu"
    for p in code[0]["satisfaction"]["preuves"]:
        assert p["sans_lien_lexical"] is True, p
        assert p["type_preuve"] in ("designation", "alias"), p          # plus « mot égal »
    assert code[0]["usage"]["sans_lien_lexical"] is True


def test_chemin_de_sens_a_un_lien_lexical(sans):
    """Négatif et limite : un chemin de sens (et un chemin d'un seul nœud, « mot_egal ») n'est pas « sans lien lexical »."""
    vus = set()
    for p in [p for c in sans["par_id"]["peinture_en"]["codes"] if c["notation"] == "48C514" for p in c["satisfaction"]["preuves"]]:
        if p["type_preuve"] in ("chemin_de_sens", "mot_egal"):
            vus.add(p["type_preuve"])
            assert p["sans_lien_lexical"] is False, p
    assert vus == {"chemin_de_sens", "mot_egal"}, vus


def types_non_contraintes(p):
    return {t["type_appui"] for t in p["temoins"] if t["type_appui"] != "contrainte"}


def test_types_d_appui_et_de_preuve(sans):
    """SPEC § 3 et v0.2 : une contrainte, et elle seule, a type_appui « contrainte », des décalages null et une raison ; elle
    n'entre pas dans le calcul de « mixte »."""
    fautes, n_contraintes = [], 0
    for o, c, p in preuves(sans["lignes"]):
        ou = (o["document"], c["notation"])
        types = {t["type_appui"] for t in p["temoins"]}
        if not types <= TYPES_APPUI:
            fautes.append((*ou, "type d'appui hors liste", types))
            continue
        for t in p["temoins"]:
            contrainte = t["atome"].startswith(CONTRAINTES)
            if contrainte is not (t["type_appui"] == "contrainte"):
                fautes.append((*ou, "contrainte mal typée", t))
            if contrainte:
                n_contraintes += 1
                if not (t["debut"] is None and t["fin"] is None and t.get("raison")):
                    fautes.append((*ou, "contrainte sans null ni raison", t))
        nc = types_non_contraintes(p)
        if p["type_preuve"] != (next(iter(nc)) if len(nc) == 1 else "mixte"):
            fautes.append((*ou, p["type_preuve"], types))
    assert n_contraintes > 0, "aucune contrainte exercée"
    assert not fautes, f"{len(fautes)} faute(s), premières : {fautes[:3]}"


def test_usage_sans_lien_lexical(sans):
    """SPEC § 3 : usage.sans_lien_lexical est celui de la preuve qui donne la classe (cas sans ambiguïté : les preuves acceptées
    de la classe sont d'accord)."""
    fautes, vus = [], set()
    for o in sans["lignes"]:
        for c in o["codes"]:
            assert "sans_lien_lexical" in c["usage"]
            donnent = {p["sans_lien_lexical"] for p in c["satisfaction"]["preuves"]
                       if p["verificateur"] == "accepte" and p["appui_lexical"] == c["usage"]["appui_lexical"]}
            if len(donnent) == 1:
                v = donnent.pop()
                vus.add(v)
                if c["usage"]["sans_lien_lexical"] is not v:
                    fautes.append((o["document"], c["notation"], v, c["usage"]))
    assert vus == {True, False}
    assert not fautes, fautes[:3]


# ----------------------------------------------------------------------------------------------------------------------
# § 2 : la politique dans la sortie (liste vide), le protocole écrit (1.10)
# ----------------------------------------------------------------------------------------------------------------------

def test_politique_vide_au_document_et_au_manifeste(sans):
    p = sans["manifeste"]["versions"]["politique"]
    assert p["identifiant"] == "aucune" and p["familles"] == [] and re.fullmatch(r"sha256:[0-9a-f]{64}", p["empreinte"]), p
    assert all(o["protocole"] == "1.11" and o["versions"]["politique"] == p for o in sans["lignes"])
    assert all(c["qualification"]["famille_justifiee"] is False for o in sans["lignes"] for c in o["codes"])


def valider(dossier, nom, lignes):
    fichier = dossier / f"{nom}.jsonl"
    ecrire_jsonl(fichier, lignes)
    sortie = prolog(dossier, "valider", f"""
:- use_module('{SOCLE}/protocole').
:- use_module(library(json)).
:- initialization(main, main).
main([F]) :- open(F, read, S, [encoding(utf8)]),
    repeat, read_line_to_string(S, L), ( L == end_of_file -> ! ; atom_json_dict(L, D, []), valider_sortie(D, E),
        length(E, N), writeln(N), fail ).
""", fichier)
    return [int(x) for x in sortie.split()]


def test_protocole_1_9_exige_la_politique(dossier, sans):
    ligne = sans["par_id"]["george_en"]
    sans_politique = copy.deepcopy(ligne)
    del sans_politique["versions"]["politique"]
    nulle = copy.deepcopy(ligne)
    nulle["versions"]["politique"] = None          # limite : présente mais nulle, avec le noyau
    bonne, absente, nul = valider(dossier, "v19", [ligne, sans_politique, nulle])
    assert bonne == 0 and absente > 0 and nul > 0


def test_les_sorties_1_8_restent_valides(dossier, c0):
    assert valider(dossier, "v18", [o for _, o in c0]) == [0] * len(c0)


# ----------------------------------------------------------------------------------------------------------------------
# Invariant de la PR : 1.9 moins les champs ajoutés == 1.8 de C0 (codes, statuts, classes, termes de preuve)
# ----------------------------------------------------------------------------------------------------------------------

def sans_ajouts(codes):
    codes = copy.deepcopy(codes)
    for c in codes:
        c["usage"].pop("sans_lien_lexical", None)
        c.pop("categorie", None)                      # la 1.10
        c.pop("versions_libelle", None)               # la 1.10 (VER-26)
        for p in c["satisfaction"]["preuves"]:
            for k in ("temoins", "type_preuve", "sans_lien_lexical", "identites", "meme_sens_suppose"):
                p.pop(k, None)
    return codes


def test_non_regression_contre_c0(sans, c0):
    fautes = []
    for d, ancienne in c0:
        neuve = sans["par_id"][d["id"]]
        if not neuve["complet"]:
            fautes.append((d["id"], "incomplet"))
        elif sans_ajouts(neuve["codes"]) != ancienne["codes"] or neuve["ecartes"] != ancienne["ecartes"]:
            a = {c["notation"]: c for c in ancienne["codes"]}
            n = {c["notation"]: c for c in sans_ajouts(neuve["codes"])}
            diff = sorted(x for x in set(a) | set(n) if a.get(x) != n.get(x))
            fautes.append((d["id"], diff[:5], "ordre" if not diff else ""))
    assert not fautes, f"{len(fautes)} document(s) sur {len(c0)} : {fautes[:5]}"


# ----------------------------------------------------------------------------------------------------------------------
# Politique non vide : I-3, I-4, I-5 (autre schéma), I-1, I-2
# ----------------------------------------------------------------------------------------------------------------------

@pytest.fixture(scope="module")
def signatures(dossier, sans, docs):
    """{notation: {langue: signature de sa suffisante compilée}} pour les codes des documents construits."""
    notations = sorted({c["notation"] for d in docs for c in sans["par_id"][d["id"]]["codes"]})
    fichier = dossier / "notations.jsonl"
    ecrire_jsonl(fichier, [{"n": n} for n in notations])
    sortie = prolog(dossier, "signatures", f"""
:- use_module(library(yall)).                        % SPEC v0.2 : avant le module, l'ordre qui échouait
:- use_module('{SOCLE}/codage', []).
:- use_module('{SOCLE}/signature_famille', []).
:- use_module(library(json)).
:- initialization(main, main).
main([Index, F]) :- set_stream(user_output, encoding(utf8)), load_files(Index, [redefine_module(true)]),
    open(F, read, S, [encoding(utf8)]),
    repeat, read_line_to_string(S, L), ( L == end_of_file -> ! ; atom_json_dict(L, D, []), atom_string(N, D.n),
        forall(( member(Lg, [en, fr]), requetes_index:requete_compilee(N, Lg, _, requete(I, Q), _, _, _, Type/_/_) ),
               ( signature_famille:signature(Type, requete(I, Q), Sig),
                 json_write_dict(user_output, _{{n: N, l: Lg, s: Sig}}, [width(0)]), nl )), fail ).
""", BASE / "requetes_index.pl", fichier)
    res = {}
    for l in sortie.split("\n"):
        if l.strip():
            x = json.loads(l)
            res.setdefault(x["n"], {})[x["l"]] = x["s"]
    assert res
    return res


def test_saint_georges_meme_signature_en_fr_et_en_en(signatures):
    """SPEC v0.2 : la liste de variantes d'un nom est un seul emplacement : 11H(GEORGE) (trois variantes en anglais, deux en
    français dans la base) a la même signature dans les deux langues."""
    s = signatures["11H(GEORGE)"]
    assert s["en"] == s["fr"] and re.search(r"nom\(v\d+,w\d+\)", s["en"]), s      # v0.3 : mots indicés (w1, w2…)


@pytest.fixture(scope="module")
def paires(dossier, signatures):
    """1.10 : {signature: "aucune" | "simple" | "coargumentale"}, d'après ses paires libres : l'entrée d'arité 2 n'est admise que sans
    paire libre ; une paire simple demande un régime ; une paire coargumentale n'est approuvable sous aucun."""
    toutes = sorted({s for par_langue in signatures.values() for s in par_langue.values()})
    fichier = dossier / "sigs_paires.jsonl"
    ecrire_jsonl(fichier, [{"s": s} for s in toutes])
    sortie = prolog(dossier, "paires", f"""
:- use_module('{SOCLE}/codage', []).
:- use_module('{SOCLE}/identite_famille').
:- use_module(library(json)).
:- initialization(main, main).
main([F]) :- set_stream(user_output, encoding(utf8)), open(F, read, S, [encoding(utf8)]),
    repeat, read_line_to_string(S, L), ( L == end_of_file -> ! ; atom_json_dict(L, D, []), atom_string(A, D.s), atom_string(A, Sig),
        paires_libres_de_signature(Sig, Ps),
        ( Ps == [] -> P = aucune ; memberchk(paire(_, _, coargumentale), Ps) -> P = coargumentale ; P = simple ),
        json_write_dict(user_output, _{{s: Sig, p: P}}, [width(0)]), nl, fail ).
""", fichier)
    res = {x["s"]: x["p"] for x in (json.loads(l) for l in sortie.split("\n") if l.strip())}
    assert set(res) == set(toutes)
    return res


@pytest.fixture(scope="module")
def approuvees(sans, signatures, paires, docs):
    """Des signatures anglaises approuvées en anglais seulement : une « centrale », identique en français pour un code rendu dans
    les deux langues (cas central d'I-4), celle de saint Georges (nom propre, v0.2) et la moitié des autres (graine 2612) ; le
    reste n'est pas approuvé (autre schéma). La première est aussi approuvée dans la langue d'essai « essai » (voir avec)."""
    rendus = {lg: {c["notation"] for d in docs if d["langue"] == lg for c in sans["par_id"][d["id"]]["codes"]} for lg in ("en", "fr")}
    communs = sorted(n for n in rendus["en"] & rendus["fr"]
                     if "en" in signatures.get(n, {}) and signatures[n]["en"] == signatures[n].get("fr"))
    assert communs, "aucun code rendu dans les deux langues avec la même signature"
    centrale = signatures["48C514" if "48C514" in communs else communs[0]]["en"]
    georges = signatures["11H(GEORGE)"]["en"]
    assert paires[centrale] != "coargumentale" and paires[georges] != "coargumentale", (centrale, georges)
    autres = sorted({s["en"] for s in signatures.values() if "en" in s and paires[s["en"]] != "coargumentale"} - {centrale, georges})
    assert len(autres) >= 2
    return list(dict.fromkeys([centrale, georges])) + random.Random(2612).sample(autres, len(autres) // 2)


@pytest.fixture(scope="module")
def avec(dossier, docs, approuvees, paires):
    entrees = [(s, "en") for s in approuvees] + [(approuvees[0], "essai")]       # v0.2 : tout atome de langue
    # 1.10 : sans paire libre, l'arité 2 ; avec des paires simples, le régime qui admet toutes les preuves
    terme = "[" + ", ".join(f"famille_justifiee({json.dumps(s)}, {lg})" if paires[s] == "aucune"
                            else f"famille_justifiee({json.dumps(s)}, {lg}, coreference_comprise)" for s, lg in entrees) + "]"
    r = commande(dossier, "avec", docs, politique=terme)
    r["par_id"] = {o["document"]: o for o in r["lignes"]}
    return r


def exiger_sans_erreur(avec, docs):
    erreurs = [(o["document"], o["erreur"]) for o in avec["lignes"] if o["erreur"]]
    assert not erreurs, f"politique non vide : {len(erreurs)} document(s) en erreur sur {len(docs)}, premier : {erreurs[:1]}"
    assert avec["code"] == 0 and len(avec["lignes"]) == len(docs), (avec["code"], avec["stderr"][-2000:])


def test_une_politique_non_vide_sert(avec, docs):
    """Positif le plus simple : avec une famille approuvée, la commande rend les mêmes documents, sans erreur."""
    exiger_sans_erreur(avec, docs)


def test_politique_non_vide_dans_la_sortie(sans, avec, docs, approuvees):
    """I-3 : changer la seule liste change l'empreinte ; familles {signature, langue, empreinte} au document et au manifeste."""
    assert avec["lignes"], (avec["code"], avec["stderr"][-2000:])
    vide = sans["manifeste"]["versions"]["politique"]
    p = avec["lignes"][0]["versions"]["politique"]
    assert p["identifiant"] != "aucune" and p["empreinte"] != vide["empreinte"]
    attendues = [(s, "en") for s in approuvees] + [(approuvees[0], "essai")]
    assert sorted((f["signature"], f["langue"]) for f in p["familles"]) == sorted(attendues)
    # v0.2 : l'empreinte est celle du couple (Signature, Langue) : une par famille, même signature en deux langues comprise
    empreintes = [f["empreinte"] for f in p["familles"]]
    assert all(re.fullmatch(r"sha256:[0-9a-f]{64}", e) for e in empreintes), empreintes
    assert len(set(empreintes)) == len(empreintes), p["familles"]
    assert all(o["versions"]["politique"] == p for o in avec["lignes"])
    assert avec["manifeste"] and avec["manifeste"]["versions"]["politique"] == p


def test_sortie_avec_une_langue_d_essai_reste_valide_1_9(dossier, avec, docs):
    """SPEC v0.2 : pas de liste close fr/en : une politique qui nomme la langue « essai » donne une sortie 1.9 valide."""
    exiger_sans_erreur(avec, docs)
    assert "essai" in {f["langue"] for f in avec["lignes"][0]["versions"]["politique"]["familles"]}
    assert valider(dossier, "essai", avec["lignes"]) == [0] * len(avec["lignes"])


def test_approbation_limitee_a_sa_langue_et_a_son_schema(avec, docs, signatures, approuvees):
    """I-4, I-5 : famille_justifiee vrai si et seulement si le document est anglais et la signature exacte approuvée."""
    exiger_sans_erreur(avec, docs)
    fautes, vus = [], set()
    for d in docs:
        for c in avec["par_id"][d["id"]]["codes"]:
            sig = signatures.get(c["notation"], {}).get(d["langue"])
            attendu = d["langue"] == "en" and sig in approuvees
            vus.add((d["langue"], attendu, sig in approuvees))
            if c["qualification"]["famille_justifiee"] is not attendu:
                fautes.append((d["id"], c["notation"], sig, attendu))
    assert {("en", True, True), ("en", False, False), ("fr", False, True)} <= vus, vus
    assert not fautes, fautes[:3]


def test_la_politique_ne_change_ni_statut_ni_preuves(sans, avec, docs):
    """I-1, I-2 : codes, statuts, hypothèses, preuves et exploitabilité identiques ; un code à hypothèse n'est jamais établi."""
    exiger_sans_erreur(avec, docs)

    def sans_famille(codes):
        codes = copy.deepcopy(codes)
        for c in codes:
            c["qualification"].pop("famille_justifiee")
            c["categorie"].pop("raison")          # 1.10 : la raison dit la première condition manquante, qui peut être la famille
            c.pop("versions_libelle")             # 1.10 (VER-26) : nul sans famille justifiée, l'état des versions avec
        return codes

    for d in docs:
        a, b = sans["par_id"][d["id"]], avec["par_id"][d["id"]]
        assert sans_famille(a["codes"]) == sans_famille(b["codes"]), d["id"]
        for c in b["codes"]:
            if c["hypotheses"]:
                assert c["satisfaction"]["statut"] != "etabli" and c["exploitabilite"]["exploitable"] is False, (d["id"], c)


@pytest.mark.parametrize("politique", ["[scene/1/[[type]]]", "[famille_justifiee(classe/1/[[type]], en)]",
                                       '[famille_justifiee("signature(classe,type(v1,w1))", en), classe/1/[[type]]]',
                                       '[famille_justifiee("signature(classe,type(v1,w1))", lang(en))]',     # v0.2 : non atomique
                                       '[famille_justifiee("signature(classe,type(v1,w1))", _)]'],           # v0.2 : non instancié
                         ids=["ancienne", "ancienne_enveloppee", "melee", "langue_composee", "langue_libre"])
def test_commande_refuse_une_entree_invalide(dossier, request, politique):
    """SPEC § 1 et v0.2 : une erreur explicite, pas de repli : aucune ligne réussie, aucun manifeste « aucune », code de sortie non nul."""
    r = commande(dossier, "vieux_" + request.node.callspec.id, [DOCS_FIXES[3]], politique=politique)
    assert r["code"] != 0
    assert "famille_justifiee" in r["stderr"] + json.dumps(r["lignes"])
    assert not [o for o in r["lignes"] if o["erreur"] is None]
