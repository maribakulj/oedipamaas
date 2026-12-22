"""Tests de fumée de construire_p_reel.py (§ 2 et § 3 du protocole c5 suivante ; décision p-reel-2 sur les titres).
Données synthétiques, puis contrôle des sorties.

    python3 -I -B -m pytest -q -p no:cacheprovider --basetemp /home/user/scratch/p-reel/pytest tests/test_p_reel.py
"""
import collections
import csv
import glob
import hashlib
import io
import json
import os
import shutil
import subprocess
import sys
import tarfile

ICI = os.path.dirname(os.path.abspath(__file__))
DOSSIER = os.path.dirname(ICI)
SCRIPT = os.path.join(DOSSIER, "scripts", "construire_p_reel.py")
SEL = "/home/user/donnees/campagnes_1912/sel_jeu"
sys.dont_write_bytecode = True

CASES = [("joconde", "joconde", "fr", "notice"), ("palissy", "palissy", "fr", "description_visuelle"),
         ("aic", "aic", "en", "cartel"), ("cleveland", "cma", "en", "cartel"),
         ("aic_alt", "aic_alt", "en", "description_visuelle"), ("cooperhewitt", "cooperhewitt", "en", "description_visuelle")]
REPRIS = ("palissy", "aic_alt", "cooperhewitt")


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


def deposer(dossier, fichiers, pages=False):
    """Écrit des fichiers bruts et leur MANIFESTE.json (empreintes), comme sous sel_jeu/brut*."""
    dossier.mkdir(parents=True, exist_ok=True)
    entrees = []
    for nom, octets in fichiers.items():
        (dossier / nom).write_bytes(octets)
        entrees.append({"fichier": nom, "sha256": hashlib.sha256(octets).hexdigest()})
    (dossier / "MANIFESTE.json").write_text(json.dumps({"pages" if pages else "fichiers": entrees}), encoding="utf-8")


def ecrire_brut(sel, notices):
    """notices : {identifiant du réservoir : {source, n, titre, texte, nom (nom d'objet), libelle}}."""
    def de(source):
        return [x for x in notices.values() if x["source"] == source]

    for source, dossier, nom, champ in (("joconde", "brut/joconde_20261219", "joconde.csv", "Titre"),
                                        ("palissy", "brut_2012/pop_palissy_20261220", "palissy.csv", "Titre_editorial")):
        f = io.StringIO()
        w = csv.writer(f, delimiter="|")
        w.writerow(["Reference", "Description", "Denomination", champ])
        for x in de(source):
            w.writerow([x["n"], x["texte"], x["nom"], x["titre"]])
        deposer(sel / dossier, {nom: f.getvalue().encode("utf-8")})
    aic = [{"id": x["n"], "description": x["texte"], "title": x["titre"], "artwork_type_title": x["nom"], "classification_titles": ["autre"]} for x in de("aic")]
    cle = [{"id": x["n"], "description": x["texte"], "title": x["titre"], "type": x["nom"]} for x in de("cleveland")]
    for dossier, donnees in (("brut/aic_20261219", aic), ("brut/cleveland_20261219", cle)):
        deposer(sel / dossier, {"page_00000.json": json.dumps({"data": donnees}).encode("utf-8")}, pages=True)
    tampon = io.BytesIO()
    with tarfile.open(fileobj=tampon, mode="w:bz2") as t:
        for x in de("aic_alt"):
            o = json.dumps({"id": x["n"], "title": x["titre"], "classification_title": x["nom"], "thumbnail": {"alt_text": x["texte"]}}).encode("utf-8")
            info = tarfile.TarInfo("d/json/artworks/%d.json" % x["n"])
            info.size = len(o)
            t.addfile(info, io.BytesIO(o))
    deposer(sel / "brut_2012/aic_dump_20261220", {"artic-api-data.tar.bz2": tampon.getvalue()})
    si = [{"id": "edan-%d" % x["n"], "content": {
        "descriptiveNonRepeating": {"record_ID": str(x["n"]), "title": {"label": x["libelle"], "content": x["titre"]}},
        "freetext": {"notes": [{"label": "Description", "content": x["texte"]}], "objectType": [{"content": x["nom"]}]}}} for x in de("cooperhewitt")]
    deposer(sel / "brut_2012/smithsonian_20261220", {"chndm_00.txt": jl(si).encode("utf-8")})


def monde(racine, modifier=None, modifier_brut=None):
    """Réservoir et fichiers bruts synthétiques : 45 textes titrés par source ; pilote, P-comp, manifestes."""
    ct = commun()
    sel = racine / "sel"
    for d in ("scripts", "reservoir_v2", "pilote/etape1_textes"):
        (sel / d).mkdir(parents=True)
    for f in ("commun_texte.py", "regle_quasi_doublons.py"):
        shutil.copyfile(os.path.join(SEL, "scripts", f), sel / "scripts" / f)
    res = []
    for source, prefixe, lg, genre in CASES:
        for i in range(45):
            ident = "%s:%d" % (prefixe, i)
            res.append({"id": ident, "objet": ident, "source": source, "langue": lg, "genre": genre,
                        "titre": "" if source in REPRIS else "Titre %d" % i, "texte": phrase(ident), "pilote": False})
    par = {t["id"]: t for t in res}
    par["aic:0"]["pilote"] = True
    par["aic:1"]["texte"] = par["aic:0"]["texte"] + " fin"   # quasi-doublon du pilote
    par["aic:2"]["texte"] = phrase("pcomp-en-0")             # quasi-doublon de P-comp
    par["aic:3"]["titre"] = "  "                             # titre vide dans la source
    if modifier:
        modifier(par)
    for t in res:
        t["sha256_texte"] = sha(t["texte"])
        t["empreinte_normalisee"] = ct.empreinte_normalisee(t["texte"])
    notices = {t["id"]: {"source": t["source"], "n": int(t["id"].split(":")[1]), "texte": t["texte"], "nom": "chose",
                         "libelle": "Title", "titre": "Titre %s" % t["id"].split(":")[1] if t["source"] in REPRIS else t["titre"]}
               for t in res}
    if modifier_brut:
        modifier_brut(notices)
    ecrire_brut(sel, notices)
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
    def brut(n):
        del n["palissy:0"]                          # identifiant sans notice brute
        n["palissy:1"]["titre"] = ""                # notice sans titre
        n["aic_alt:2"]["titre"] = "   "
    sel, comp, par = monde(tmp_path, modifier_brut=brut)
    out = tmp_path / "out"
    r = lancer(sel, comp, "--empreintes-qualification", "aucune", "--sortie", str(out))
    assert r.returncode == 0, r.stderr
    e = exclus(out)
    assert e["aic:0"] == "jeu_sel_pilote" and e["aic:1"] == "quasi_doublon_jeu_sel"
    assert e["aic:2"] == "quasi_doublon_p_comp" and e["aic:3"] == "titre_absent"
    assert e["palissy:0"] == e["palissy:1"] == e["aic_alt:2"] == "titre_absent"
    pop = lignes(out / "population.jsonl")
    assert len(pop) == 200
    aic = [p["id"] for p in pop if p["strate"] == "en_etiquette_aic"]
    assert aic == sorted((i for i in par if i.startswith("aic:") and i not in e), key=lambda i: sha("c5-reel-v1" + i))[:40]
    genres = {"joconde": "notice", "palissy": "description", "aic": "cartel", "cleveland": "cartel", "aic_alt": "description", "cooperhewitt": "description"}
    for p, s, c in zip(pop, lignes(out / "entrees_S.jsonl"), lignes(out / "entrees_C.jsonl")):
        assert p["texte"] == par[p["id"]]["texte"] and p["exclusion_qualification"] == "non_verifiee"
        assert p["titre"] == "Titre %s" % p["id"].split(":")[1] and p["titre_nom_objet"] is False
        assert p["titre_provenance"].startswith("brut") and p["titre_provenance"].rsplit(":", 1)[1].split(".")[-1] in (
            "Titre", "Titre_editorial", "title", "content")
        assert s == {"id": p["id"], "langue": p["langue"], "titre": p["titre"], "description": p["texte"], "genre": genres[p["source"]]}
        assert c == {"id": p["id"], "langue": p["langue"], "texte": p["titre"] + ". " + p["texte"], "genre": "inconnu"}
    assert lancer(sel, comp, "--empreintes-qualification", "aucune", "--verifier", str(out)).returncode == 0
    assert lancer(sel, comp, "--empreintes-qualification", "aucune", "--sortie", str(out)).returncode != 0  # pas d'écrasement
    (out / "entrees_C.jsonl").write_bytes(b"")
    assert lancer(sel, comp, "--empreintes-qualification", "aucune", "--verifier", str(out)).returncode != 0


def test_strate_incomplete_prend_ce_qu_il_y_a(tmp_path):
    def vider(n):
        for i in range(45):
            n["palissy:%d" % i]["titre"] = ""
    sel, comp, _ = monde(tmp_path, modifier_brut=vider)
    r = lancer(sel, comp, "--empreintes-qualification", "aucune", "--sortie", str(tmp_path / "out"))
    assert r.returncode == 0, r.stderr
    b = json.loads((tmp_path / "out" / "MANIFESTE.json").read_text(encoding="utf-8"))["comptes"]["strates"]["fr_description_palissy"]
    assert b["retenus"] == 0 and b["manquants"] == 40 and b["exclus_par_motif"]["titre_absent"] == 45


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


def test_titre_nom_objet_et_titre_tel_quel(tmp_path):
    def brut(n):
        for i in range(45):
            pair = i % 2 == 0
            if pair:
                n["joconde:%d" % i]["nom"] = "TITRE %d" % i                  # égal à la casse près
                n["palissy:%d" % i]["nom"] = "objet;titre %d" % i            # un segment de Denomination
                n["aic:%d" % i]["nom"] = "titre %d" % i
                n["cma:%d" % i]["nom"] = "Titre %d" % i
                n["aic_alt:%d" % i]["nom"] = "titre %d" % i
                n["cooperhewitt:%d" % i]["libelle"] = "Object Name"          # étiquette de la source
            n["palissy:%d" % i]["titre"] = " <I>Titre %d</I> " % i if not pair else "Titre %d" % i
    sel, comp, _ = monde(tmp_path, modifier_brut=brut)
    r = lancer(sel, comp, "--empreintes-qualification", "aucune", "--sortie", str(tmp_path / "out"))
    assert r.returncode == 0, r.stderr
    pop = lignes(tmp_path / "out" / "population.jsonl")
    for p in pop:
        i = int(p["id"].split(":")[1])
        assert p["titre_nom_objet"] is (i % 2 == 0), p["id"]
        if p["source"] == "palissy" and i % 2:
            assert p["titre"] == " <I>Titre %d</I> " % i
    b = json.loads((tmp_path / "out" / "MANIFESTE.json").read_text(encoding="utf-8"))["comptes"]["strates"]
    n = sum(p["source"] == "palissy" and int(p["id"].split(":")[1]) % 2 == 1 for p in pop)
    assert b["fr_description_palissy"]["titres_avec_balises_html"] == b["fr_description_palissy"]["titres_avec_espaces_de_bord"] == n


def test_incoherences_avec_le_brut_arretent_la_construction(tmp_path):
    def autre_texte(n):
        n["palissy:5"]["texte"] = "un autre texte"

    def autre_titre(n):
        n["aic:5"]["titre"] = "Autre"

    def notice_manquante(n):
        del n["cma:5"]

    for i, (modif, message) in enumerate(((autre_texte, "texte différent"), (autre_titre, "titre différent du brut"),
                                          (notice_manquante, "notice brute introuvable"))):
        sel, comp, _ = monde(tmp_path / str(i), modifier_brut=modif)
        r = lancer(sel, comp, "--empreintes-qualification", "aucune", "--sortie", str(tmp_path / str(i) / "out"))
        assert r.returncode != 0 and message in r.stderr, r.stderr
    sel, comp, _ = monde(tmp_path / "sha")
    with open(sel / "brut_2012/pop_palissy_20261220/palissy.csv", "ab") as f:
        f.write(b"x")
    r = lancer(sel, comp, "--empreintes-qualification", "aucune", "--sortie", str(tmp_path / "sha" / "out"))
    assert r.returncode != 0 and "empreinte du fichier brut fausse" in r.stderr


def titres_bruts_relus(ids):
    """Relecture des titres des trois sources reprises, par un chemin de code distinct de celui du script."""
    titres = {}
    csv.field_size_limit(10 ** 8)
    with open(os.path.join(SEL, "brut_2012/pop_palissy_20261220/palissy.csv"), encoding="utf-8", newline="") as fh:
        lecteur = csv.reader(fh, delimiter="|")
        entete = next(lecteur)
        ref, titre = entete.index("Reference"), entete.index("Titre_editorial")
        for ligne in lecteur:
            ident = "palissy:" + ligne[ref].strip()
            if ident in ids:
                titres.setdefault(ident, ligne[titre])
    with tarfile.open(os.path.join(SEL, "brut_2012/aic_dump_20261220/artic-api-data.tar.bz2"), "r|bz2") as t:
        for m in t:
            ident = "aic_alt:" + os.path.basename(m.name)[:-5]
            if "/json/artworks/" in m.name and ident in ids:
                titres[ident] = json.load(t.extractfile(m))["title"]
    for f in glob.glob(os.path.join(SEL, "brut_2012/smithsonian_20261220/*.txt")):
        with open(f, encoding="utf-8") as fh:
            for ligne in fh:
                if '"descriptiveNonRepeating"' not in ligne:
                    continue
                d = json.loads(ligne)["content"]["descriptiveNonRepeating"]
                for source in ("cooperhewitt", "nmaahc", "nmafa", "hac"):
                    ident = "%s:%s" % (source, d.get("record_ID"))
                    if ident in ids:
                        titres[ident] = d["title"]["content"]
    return titres


def test_sorties_reelles():
    """Contrôle des sorties du dossier : textes inchangés, titres, formats, empreintes du manifeste, quasi-doublons."""
    ct = commun()
    res = {t["id"]: t for t in lignes(os.path.join(SEL, "reservoir_v2", "reservoir_v2.jsonl"))}
    pop = lignes(os.path.join(DOSSIER, "population.jsonl"))
    man = json.load(open(os.path.join(DOSSIER, "MANIFESTE.json"), encoding="utf-8"))
    ajoutes = {"strate", "rang_c5_reel", "position_strate", "exclusion_qualification", "titre_provenance", "titre_nom_objet", "titre"}
    for p in pop:
        assert {k: v for k, v in p.items() if k not in ajoutes} == {k: v for k, v in res[p["id"]].items() if k != "titre"}
        assert p["titre"].strip() and not p["pilote"]
        assert isinstance(p["titre_nom_objet"], bool) and p["titre_provenance"].startswith("brut")
    repris = {p["id"] for p in pop if not res[p["id"]]["titre"]}
    relus = titres_bruts_relus(repris)
    assert set(relus) == repris and len(repris) == 80
    for p in pop:
        assert p["titre"] == (relus[p["id"]] if p["id"] in repris else res[p["id"]]["titre"])
    assert len(pop) == 200 and set(collections.Counter(p["strate"] for p in pop).values()) == {40}
    # les trois strates déjà titrées gardent la sélection de la version à 120 textes (le titre ne change pas le rang)
    anciens = [p["id"] for p in lignes(os.path.join(DOSSIER, "ancien_v1_120", "population.jsonl"))]
    assert [p["id"] for p in pop if p["id"] not in repris] == anciens
    s = lignes(os.path.join(DOSSIER, "entrees_S.jsonl"))
    c = lignes(os.path.join(DOSSIER, "entrees_C.jsonl"))
    for p, es, ec in zip(pop, s, c):
        assert es["id"] == ec["id"] == p["id"] and es["titre"] == p["titre"] and es["description"] == p["texte"]
        assert ec["texte"] == p["titre"] + ". " + p["texte"] and ec["genre"] == "inconnu"
    assert len(s) == len(c) == len({p["id"] for p in pop}) == man["comptes"]["population"]
    for nom, h in man["sorties_sha256"].items():
        assert hashlib.sha256(open(os.path.join(DOSSIER, nom), "rb").read()).hexdigest() == h
    comp_dir = man["chemins_sources"]["p_comp"]
    autres = [x["texte"] for f in sorted(os.listdir(comp_dir)) for x in lignes(os.path.join(comp_dir, f))]
    autres += [t["texte"] for t in res.values() if t["pilote"]]
    sh = [ct.shingles(ct.jetons(t)) for t in autres]
    for p in pop:  # recalcul indépendant de l'index : comparaison exhaustive
        a = ct.shingles(ct.jetons(p["texte"]))
        assert max(len(a & b) / min(len(a), len(b)) for b in sh) < 0.5
