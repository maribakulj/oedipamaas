"""Tests de fumée de construire_p_reel.py (§ 2 et § 3 du protocole c5 suivante). Données synthétiques, puis contrôle des sorties.

    PYTHONDONTWRITEBYTECODE=1 python3 -m pytest -q -p no:cacheprovider --basetemp /home/user/scratch/p-reel/pytest tests/test_p_reel.py
"""
import hashlib
import json
import os
import shutil
import subprocess
import sys

import pytest

ICI = os.path.dirname(os.path.abspath(__file__))
DOSSIER = os.path.dirname(ICI)
SCRIPT = os.path.join(DOSSIER, "scripts", "construire_p_reel.py")
SEL = "/home/user/donnees/campagnes_1912/sel_jeu"
sys.dont_write_bytecode = True

CASES = [("joconde", "fr", "notice"), ("palissy", "fr", "description_visuelle"), ("aic", "en", "cartel"),
         ("cleveland", "en", "cartel"), ("aic_alt", "en", "description_visuelle")]


def sha(s):
    return hashlib.sha256(s.encode("utf-8")).hexdigest()


def commun():
    sys.path.insert(0, os.path.join(SEL, "scripts"))
    import commun_texte
    return commun_texte


def phrase(cle):
    return " ".join("mot%s" % sha("%s-%d" % (cle, i))[:8] for i in range(20))


def jl(objets):
    return "".join(json.dumps(o, ensure_ascii=False) + "\n" for o in objets)


def monde(racine, modifier=None):
    """Réservoir synthétique : 45 textes titrés par strate ; pilote, P-comp, manifeste."""
    ct = commun()
    sel = racine / "sel"
    for d in ("scripts", "reservoir_v2", "pilote/etape1_textes"):
        (sel / d).mkdir(parents=True)
    for f in ("commun_texte.py", "regle_quasi_doublons.py"):
        shutil.copyfile(os.path.join(SEL, "scripts", f), sel / "scripts" / f)
    res = []
    for source, lg, genre in CASES:
        for i in range(45):
            ident = "%s:%d" % (source, i)
            res.append({"id": ident, "objet": ident, "source": source, "langue": lg, "genre": genre, "titre": "Titre %d" % i,
                        "texte": phrase(ident), "pilote": False})
    par = {t["id"]: t for t in res}
    par["aic:0"]["pilote"] = True
    par["aic:1"]["texte"] = par["aic:0"]["texte"] + " fin"   # quasi-doublon du pilote
    par["aic:2"]["texte"] = phrase("pcomp-en-0")             # quasi-doublon de P-comp
    par["aic:3"]["titre"] = "  "                             # titre vide
    if modifier:
        modifier(par)
    for t in res:
        t["sha256_texte"] = sha(t["texte"])
        t["empreinte_normalisee"] = ct.empreinte_normalisee(t["texte"])
    (sel / "reservoir_v2" / "reservoir_v2.jsonl").write_text(jl(res), encoding="utf-8")
    pil = "id\tlangue\tsha256_texte\naic:0\ten\t%s\n" % par["aic:0"]["sha256_texte"]
    (sel / "pilote/etape1_textes/pilote_textes_ids.tsv").write_text(pil, encoding="utf-8")
    man = {"notices": len(res), "reservoir_v2_jsonl_sha256": sha(jl(res)), "entrees": {"pilote_ids_sha256": sha(pil)}}
    (sel / "reservoir_v2" / "MANIFESTE_RESERVOIR_V2.json").write_text(json.dumps(man), encoding="utf-8")
    comp = racine / "comp"
    comp.mkdir()
    (comp / "lot.jsonl").write_text(jl([{"id": "%s-%d" % (lg, i), "langue": lg, "texte": phrase("pcomp-%s-%d" % (lg, i))}
                                        for lg, n in (("fr", 300), ("en", 100)) for i in range(n)]), encoding="utf-8")
    return sel, comp, par


def lancer(sel, comp, *reste):
    return subprocess.run([sys.executable, "-I", "-B", SCRIPT, "--sel-jeu", str(sel), "--p-comp", str(comp), *reste],
                          capture_output=True, text=True)


def lignes(chemin):
    return [json.loads(l) for l in open(chemin, encoding="utf-8")]


def exclus(dossier):
    return dict(l.rstrip("\n").split("\t") for l in open(os.path.join(dossier, "exclus.tsv"), encoding="utf-8"))


def test_partition_exclusions_formats_et_determinisme(tmp_path):
    sel, comp, par = monde(tmp_path)
    out = tmp_path / "out"
    r = lancer(sel, comp, "--empreintes-qualification", "aucune", "--sortie", str(out))
    assert r.returncode == 0, r.stderr
    e = exclus(out)
    assert e["aic:0"] == "jeu_sel_pilote" and e["aic:1"] == "quasi_doublon_jeu_sel"
    assert e["aic:2"] == "quasi_doublon_p_comp" and e["aic:3"] == "titre_vide"
    pop = lignes(out / "population.jsonl")
    assert len(pop) == 200
    aic = [p["id"] for p in pop if p["strate"] == "en_etiquette_aic"]
    assert aic == sorted((i for i in par if i.startswith("aic:") and i not in e), key=lambda i: sha("c5-reel-v1" + i))[:40]
    genres = {"joconde": "notice", "palissy": "description", "aic": "cartel", "cleveland": "cartel", "aic_alt": "description"}
    for p, s, c in zip(pop, lignes(out / "entrees_S.jsonl"), lignes(out / "entrees_C.jsonl")):
        assert p["texte"] == par[p["id"]]["texte"] and p["exclusion_qualification"] == "non_verifiee"
        assert s == {"id": p["id"], "langue": p["langue"], "titre": p["titre"], "description": p["texte"], "genre": genres[p["source"]]}
        assert c == {"id": p["id"], "langue": p["langue"], "texte": p["titre"] + ". " + p["texte"], "genre": "inconnu"}
    assert lancer(sel, comp, "--empreintes-qualification", "aucune", "--verifier", str(out)).returncode == 0
    assert lancer(sel, comp, "--empreintes-qualification", "aucune", "--sortie", str(out)).returncode != 0  # pas d'écrasement
    (out / "entrees_C.jsonl").write_bytes(b"")
    assert lancer(sel, comp, "--empreintes-qualification", "aucune", "--verifier", str(out)).returncode != 0


def test_strate_incomplete_prend_ce_qu_il_y_a(tmp_path):
    def vider(par):
        for i in range(45):
            par["palissy:%d" % i]["titre"] = ""
    sel, comp, _ = monde(tmp_path, vider)
    r = lancer(sel, comp, "--empreintes-qualification", "aucune", "--sortie", str(tmp_path / "out"))
    assert r.returncode == 0, r.stderr
    b = json.loads((tmp_path / "out" / "MANIFESTE.json").read_text(encoding="utf-8"))["comptes"]["strates"]["fr_description_palissy"]
    assert b["retenus"] == 0 and b["manquants"] == 40 and b["exclus_par_motif"]["titre_vide"] == 45


def test_exclusion_qualification(tmp_path):
    sel, comp, par = monde(tmp_path)
    ct = commun()
    liste = {"sha256_commun_texte": hashlib.sha256((sel / "scripts/commun_texte.py").read_bytes()).hexdigest(),
             "empreintes": [ct.empreinte_normalisee(par["aic:4"]["texte"])]}
    f = tmp_path / "q.json"
    f.write_text(json.dumps(liste), encoding="utf-8")
    r = lancer(sel, comp, "--empreintes-qualification", str(f), "--sortie", str(tmp_path / "out"))
    assert r.returncode == 0, r.stderr
    assert exclus(tmp_path / "out")["aic:4"] == "empreinte_qualification"
    assert all(p["exclusion_qualification"] == "verifiee_empreinte_exacte" for p in lignes(tmp_path / "out" / "population.jsonl"))
    for i, mauvais in enumerate(({"empreintes": []}, dict(liste, hachages_5grammes=[1]), dict(liste, empreintes=["x"]))):
        f.write_text(json.dumps(mauvais), encoding="utf-8")
        assert lancer(sel, comp, "--empreintes-qualification", str(f), "--sortie", str(tmp_path / ("o%d" % i))).returncode != 0
    assert lancer(sel, comp, "--empreintes-qualification", str(tmp_path / "absent"), "--sortie", str(tmp_path / "o9")).returncode != 0
    assert lancer(sel, comp, "--sortie", str(tmp_path / "o8")).returncode != 0  # l'option est obligatoire


def test_sorties_reelles():
    """Contrôle des sorties du dossier : textes inchangés, formats, empreintes du manifeste, quasi-doublons."""
    ct = commun()
    res = {t["id"]: t for t in lignes(os.path.join(SEL, "reservoir_v2", "reservoir_v2.jsonl"))}
    pop = lignes(os.path.join(DOSSIER, "population.jsonl"))
    man = json.load(open(os.path.join(DOSSIER, "MANIFESTE.json"), encoding="utf-8"))
    ajoutes = {"strate", "rang_c5_reel", "position_strate", "exclusion_qualification"}
    for p in pop:
        assert {k: v for k, v in p.items() if k not in ajoutes} == res[p["id"]]
        assert p["titre"].strip() and not p["pilote"]
    for nom in ("entrees_S.jsonl", "entrees_C.jsonl"):
        assert [x["id"] for x in lignes(os.path.join(DOSSIER, nom))] == [p["id"] for p in pop]
    assert len({p["id"] for p in pop}) == len(pop) == man["comptes"]["population"]
    for nom, h in man["sorties_sha256"].items():
        assert hashlib.sha256(open(os.path.join(DOSSIER, nom), "rb").read()).hexdigest() == h
    comp_dir = man["chemins_sources"]["p_comp"]
    autres = [x["texte"] for f in sorted(os.listdir(comp_dir)) for x in lignes(os.path.join(comp_dir, f))]
    autres += [t["texte"] for t in res.values() if t["pilote"]]
    sh = [ct.shingles(ct.jetons(t)) for t in autres]
    for p in pop:  # recalcul indépendant de l'index : comparaison exhaustive
        a = ct.shingles(ct.jetons(p["texte"]))
        assert max(len(a & b) / min(len(a), len(b)) for b in sh) < 0.5
