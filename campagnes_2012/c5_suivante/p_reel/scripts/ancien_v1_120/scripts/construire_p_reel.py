"""Construction de la population P-réel et de ses entrées doubles (campagne c5 suivante). Aucune exécution du moteur.

    python3 -I -B construire_p_reel.py --sel-jeu DOSSIER --p-comp DOSSIER --empreintes-qualification aucune|FICHIER (--sortie DOSSIER | --verifier DOSSIER)

Spécification : docs/mesures/PROTOCOLE_C5_SUIVANTE_RAPPEL.md (projet 0.3, commit 16a44c86), § 2 (« Entrées ») et § 3 ;
format d'entrée : docs/INTEGRATION_NOYAU.md, § 3 ; quasi-doublons : campagnes_1912/sel_jeu/PROTOCOLE_SEL.md, § 3.6.
Justification du langage (docs/ARCHITECTURE_LANGAGES.md, § 5) : extraction et échantillonnage de données, hors moteur ;
le code de normalisation de sel_jeu (Python) est réemployé tel quel, importé sans être modifié ni copié.
--verifier refait tout le calcul en mémoire et compare octet pour octet avec un dossier existant, sans rien écrire.
"""
import argparse
import collections
import hashlib
import json
import os
import sys
import unicodedata

sys.dont_write_bytecode = True  # ne rien écrire dans campagnes_1912/

# § 3 : « rang = SHA-256(« c5-reel-v1 » ‖ identifiant) » (concaténation sans séparateur, UTF-8).
GRAINE = "c5-reel-v1"
# § 3 : « 40 textes par strate ».
PAR_STRATE = 40
# § 3 : strates langue × genre de source. Cinq strates : « soit 200 textes » (§ 3) et « 12 par strate » pour 60 textes
# (§ 10.2) imposent que l'étiquette AIC et l'étiquette Cleveland soient deux strates distinctes.
# Valeurs : (langue, genre du réservoir, sources du réservoir, genre de la commande).
STRATES = collections.OrderedDict([
    ("fr_notice_joconde", ("fr", "notice", ("joconde",), "notice")),
    ("fr_description_palissy", ("fr", "description_visuelle", ("palissy",), "description")),
    ("en_etiquette_aic", ("en", "cartel", ("aic",), "cartel")),
    ("en_etiquette_cleveland", ("en", "cartel", ("cleveland",), "cartel")),
    ("en_description_visuelle", ("en", "description_visuelle", ("aic_alt", "cooperhewitt", "hac", "nmaahc", "nmafa"), "description")),
])
JUSTIFICATION_GENRES = {
    "fr_notice_joconde": "réservoir genre=notice (notice Joconde) -> « notice » (même nom dans le vocabulaire de la commande)",
    "fr_description_palissy": "réservoir genre=description_visuelle (champ Description de Palissy) -> « description » (la commande n'a pas de genre « description visuelle »)",
    "en_etiquette_aic": "réservoir genre=cartel (champ description d'AIC, l'étiquette du § 3) -> « cartel »",
    "en_etiquette_cleveland": "réservoir genre=cartel (champ description de Cleveland, l'étiquette du § 3) -> « cartel »",
    "en_description_visuelle": "réservoir genre=description_visuelle (texte alternatif AIC, champs Description du Smithsonian) -> « description »",
}
# Ordre fixe des motifs : un texte écarté porte le premier qui s'applique.
MOTIFS = ("jeu_sel_pilote", "quasi_doublon_jeu_sel", "quasi_doublon_p_comp", "empreinte_qualification", "titre_vide")
# § 3 : « P-comp : ... (fr 300, en indéterminé 100) ».
P_COMP_ATTENDU = {"fr": 300, "en": 100}
FICHIERS = ("population.jsonl", "entrees_S.jsonl", "entrees_C.jsonl", "exclus.tsv", "MANIFESTE.json")


def exiger(condition, message):
    """Aucun repli silencieux : toute incohérence arrête la construction."""
    if not condition:
        raise SystemExit("ERREUR : " + message)


def sha256_octets(b):
    return hashlib.sha256(b).hexdigest()


def lire(chemin):
    with open(chemin, "rb") as f:
        return f.read()


def lire_jsonl(octets):
    return [json.loads(l) for l in octets.decode("utf-8").split("\n") if l.strip()]


def jsonl(objets):
    return "".join(json.dumps(o, ensure_ascii=False, sort_keys=True) + "\n" for o in objets).encode("utf-8")


def rang(identifiant):
    return hashlib.sha256((GRAINE + identifiant).encode("utf-8")).hexdigest()


def strate_de(texte):
    trouvees = [n for n, (lg, genre, sources, _) in STRATES.items()
                if texte["langue"] == lg and texte["genre"] == genre and texte["source"] in sources]
    exiger(len(trouvees) == 1, "texte %s sans strate unique" % texte["id"])
    return trouvees[0]


def exclusions_qualification(chemin, sha_commun_texte):
    """Champ et fonction réservés à l'exclusion ultérieure (§ 3 : « dès que la liste existe, avec les empreintes
    normalisées côté qualification »). « aucune » : la liste n'existe pas, rien n'est exclu et le manifeste le dit.
    Un FICHIER est la sortie de sel_jeu/paquet_qualification/empreintes_entree.py (empreintes exactes seulement)."""
    if chemin == "aucune":
        return set(), {"statut": "non_fournie", "exclusion_appliquee": False,
                       "note": "la liste d'empreintes côté qualification n'existe pas encore ; P-réel n'est PAS vérifiée contre la qualification"}
    octets = lire(chemin)
    d = json.loads(octets.decode("utf-8"))
    exiger(isinstance(d, dict) and isinstance(d.get("empreintes"), list), "liste de qualification : clé « empreintes » absente")
    exiger(d.get("sha256_commun_texte") == sha_commun_texte, "liste de qualification : normalisation différente de celle du développement")
    exiger("hachages_5grammes" not in d, "liste de qualification : variante par 5-grammes non autorisée sans accord écrit (PROTOCOLE_SEL.md, § 3.5)")
    exiger(all(isinstance(e, str) and len(e) == 64 and set(e) <= set("0123456789abcdef") for e in d["empreintes"]), "liste de qualification : empreinte mal formée")
    return set(d["empreintes"]), {"statut": "fournie", "exclusion_appliquee": True, "sha256_fichier": sha256_octets(octets),
                                  "n_empreintes": len(set(d["empreintes"])), "portee": "empreinte normalisée exacte seulement"}


def entree_S(t):
    """§ 2, « Entrées » : « avec le titre en champ séparé et le genre déclaré d'après la source » ; le genre est celui de
    la source (§ 3), jamais celui que le moteur infère. Champs : docs/INTEGRATION_NOYAU.md, § 3."""
    return {"id": t["id"], "langue": t["langue"], "titre": t["titre"], "description": t["texte"], "genre": STRATES[strate_de(t)][3]}


def entree_C(t):
    """§ 2, « Entrées » : « avec le titre concaténé au texte et le genre inconnu »."""
    return {"id": t["id"], "langue": t["langue"], "texte": t["titre"] + ". " + t["texte"], "genre": "inconnu"}


def construire(sel_jeu, p_comp, qualification):
    """Rend {nom de fichier: octets} ; aucune écriture."""
    scripts = os.path.join(sel_jeu, "scripts")
    sys.path.insert(0, scripts)
    import commun_texte
    import regle_quasi_doublons
    exiger(os.path.dirname(os.path.abspath(commun_texte.__file__)) == os.path.abspath(scripts), "commun_texte importé d'un autre dossier")
    jetons, shingles = commun_texte.jetons, commun_texte.shingles
    empreinte, sha_texte = commun_texte.empreinte_normalisee, commun_texte.sha256_texte
    seuil = regle_quasi_doublons.SEUIL_INCLUSION
    exiger(seuil == 0.5, "le seuil de sel_jeu n'est plus 0,5 (§ 3)")

    chemin_res = os.path.join(sel_jeu, "reservoir_v2", "reservoir_v2.jsonl")
    octets_res = lire(chemin_res)
    octets_man = lire(os.path.join(sel_jeu, "reservoir_v2", "MANIFESTE_RESERVOIR_V2.json"))
    man = json.loads(octets_man.decode("utf-8"))
    exiger(sha256_octets(octets_res) == man["reservoir_v2_jsonl_sha256"], "le réservoir ne correspond pas à son manifeste")
    reservoir = lire_jsonl(octets_res)
    par_id = {t["id"]: t for t in reservoir}
    exiger(len(par_id) == len(reservoir) == man["notices"], "identifiants du réservoir non uniques ou compte différent")
    for t in reservoir:
        exiger(sha_texte(t["texte"]) == t["sha256_texte"] and empreinte(t["texte"]) == t["empreinte_normalisee"], "empreinte fausse : " + t["id"])

    # Jeu SEL : le jeu principal n'est pas tiré (PROTOCOLE_SEL.md, § 9 et § 12) ; seuls les 60 textes du pilote sont désignés.
    chemin_pilote = os.path.join(sel_jeu, "pilote", "etape1_textes", "pilote_textes_ids.tsv")
    octets_pil = lire(chemin_pilote)
    exiger(sha256_octets(octets_pil) == man["entrees"]["pilote_ids_sha256"], "liste du pilote différente de celle du manifeste du réservoir")
    lignes = [l.split("\t") for l in octets_pil.decode("utf-8").split("\n") if l.strip()]
    exiger(lignes[0] == ["id", "langue", "sha256_texte"], "en-tête du fichier du pilote inattendu")
    pilote = {l[0] for l in lignes[1:]}
    exiger(pilote == {t["id"] for t in reservoir if t["pilote"]}, "pilote : la liste et le champ « pilote » du réservoir divergent")
    for l in lignes[1:]:
        exiger(par_id[l[0]]["sha256_texte"] == l[2], "pilote : texte différent dans le réservoir : " + l[0])
    objets_pilote = {par_id[i]["objet"] for i in pilote}

    index_sel = regle_quasi_doublons.IndexRetenus()
    for i in sorted(pilote):
        index_sel.ajouter(i, shingles(jetons(par_id[i]["texte"])))

    fichiers_comp = sorted(f for f in os.listdir(p_comp) if f.endswith(".jsonl"))
    exiger(fichiers_comp, "aucun fichier P-comp")
    comp, empreintes_comp = {}, {}
    for nom in fichiers_comp:
        octets = lire(os.path.join(p_comp, nom))
        empreintes_comp[nom] = sha256_octets(octets)
        for e in lire_jsonl(octets):
            exiger(comp.get(e["id"], e) == e, "P-comp : deux textes différents pour " + e["id"])
            comp[e["id"]] = e
    comptes_comp = dict(collections.Counter(e["langue"] for e in comp.values()))
    exiger(comptes_comp == P_COMP_ATTENDU, "P-comp : comptes %r, attendu %r" % (comptes_comp, P_COMP_ATTENDU))
    index_comp = regle_quasi_doublons.IndexRetenus()
    for i in sorted(comp):
        index_comp.ajouter(i, shingles(jetons(comp[i]["texte"])))

    sha_ct = sha256_octets(lire(os.path.join(scripts, "commun_texte.py")))
    qual, champ_qual = exclusions_qualification(qualification, sha_ct)

    exclus, candidats = [], collections.defaultdict(list)
    par_strate = {n: collections.Counter() for n in STRATES}
    for t in reservoir:
        nom = strate_de(t)
        par_strate[nom]["reservoir"] += 1
        s = shingles(jetons(t["texte"]))
        motif = None
        if t["id"] in pilote or t["objet"] in objets_pilote:
            motif = "jeu_sel_pilote"
        elif index_sel.meilleur(s)[0] >= seuil:  # § 3 : inclusion de 5-grammes >= 0,5 avec le jeu SEL
            motif = "quasi_doublon_jeu_sel"
        elif index_comp.meilleur(s)[0] >= seuil:  # contrat p-reel : même règle avec les textes de P-comp
            motif = "quasi_doublon_p_comp"
        elif t["empreinte_normalisee"] in qual:
            motif = "empreinte_qualification"
        elif not (t.get("titre") or "").strip():  # titre nécessaire à l'ablation D0 (§ 2)
            motif = "titre_vide"
        if motif:
            exclus.append((t["id"], motif))
            par_strate[nom][motif] += 1
        else:
            candidats[nom].append(t)

    population, bilan = [], collections.OrderedDict()
    for nom in STRATES:
        ordre = sorted(candidats[nom], key=lambda t: rang(t["id"]))
        retenus = ordre[:PAR_STRATE]
        for position, t in enumerate(retenus, 1):
            p = dict(t)
            exiger(not {"strate", "rang_c5_reel", "position_strate", "exclusion_qualification"} & set(p), "champ réservé déjà présent : " + t["id"])
            p.update(strate=nom, rang_c5_reel=rang(t["id"]), position_strate=position,
                     exclusion_qualification="verifiee_empreinte_exacte" if champ_qual["exclusion_appliquee"] else "non_verifiee")
            population.append(p)
        c = par_strate[nom]
        bilan[nom] = {"reservoir": c["reservoir"], "exclus_par_motif": {m: c[m] for m in MOTIFS}, "candidats": len(ordre),
                      "retenus": len(retenus), "manquants": PAR_STRATE - len(retenus), "non_tires_au_rang": len(ordre) - len(retenus)}

    # Contrôle : la population ne contient aucune paire de quasi-doublons.
    interne = regle_quasi_doublons.IndexRetenus()
    for p in population:
        s = shingles(jetons(p["texte"]))
        exiger(interne.meilleur(s)[0] < seuil, "quasi-doublon interne à P-réel : " + p["id"])
        interne.ajouter(p["id"], s)

    sorties = collections.OrderedDict()
    sorties["population.jsonl"] = jsonl(population)
    sorties["entrees_S.jsonl"] = jsonl(entree_S(p) for p in population)
    sorties["entrees_C.jsonl"] = jsonl(entree_C(p) for p in population)
    sorties["exclus.tsv"] = ("id\tmotif\n" + "".join("%s\t%s\n" % e for e in sorted(exclus))).encode("utf-8")
    manifeste = {
        "objet": "population P-réel et entrées doubles (campagne c5 suivante)",
        "specification": {"document": "docs/mesures/PROTOCOLE_C5_SUIVANTE_RAPPEL.md", "version": "projet 0.3", "commit": "16a44c86", "sections": ["2", "3"]},
        "graine": GRAINE,
        "regles": {
            "rang": "SHA-256 de l'UTF-8 de la graine concaténée à l'identifiant, sans séparateur ; ordre croissant",
            "par_strate": PAR_STRATE,
            "motifs_dans_l_ordre": list(MOTIFS),
            "jeu_sel": "jeu principal non tiré et sans partition déclarée ; sont exclus les %d textes du pilote (et les textes de même objet). Le tirage du jeu principal devra exclure P-réel et ses quasi-doublons : cette réservation n'est inscrite dans aucune version de PROTOCOLE_SEL.md" % len(pilote),
            "quasi_doublons": "inclusion de 5-grammes de mots >= 0,5 sur le champ « texte » (sel_jeu : commun_texte.py, regle_quasi_doublons.py)",
            "titre": "titre non vide après retrait des espaces ; titre et texte recopiés sans modification dans les entrées",
            "entree_C": "titre + \". \" + texte, sans retouche de la ponctuation",
        },
        "correspondance_strates_genres": {n: {"langue": v[0], "genre_reservoir": v[1], "sources": list(v[2]), "genre_commande": v[3], "justification": JUSTIFICATION_GENRES[n]} for n, v in STRATES.items()},
        "exclusion_qualification": champ_qual,
        "comptes": {"strates": bilan, "population": len(population), "vises": PAR_STRATE * len(STRATES), "exclus": len(exclus),
                    "p_comp_textes_distincts": comptes_comp, "jeu_sel_textes": len(pilote),
                    "entrees_C_titre_finissant_par_ponctuation": sum(p["titre"].rstrip().endswith((".", "!", "?", "…")) for p in population)},
        "sources_sha256": {"reservoir_v2.jsonl": sha256_octets(octets_res), "MANIFESTE_RESERVOIR_V2.json": sha256_octets(octets_man),
                           "pilote_textes_ids.tsv": sha256_octets(octets_pil), "commun_texte.py": sha_ct,
                           "regle_quasi_doublons.py": sha256_octets(lire(os.path.join(scripts, "regle_quasi_doublons.py"))),
                           "p_comp": empreintes_comp, "construire_p_reel.py": sha256_octets(lire(os.path.abspath(__file__)))},
        "chemins_sources": {"sel_jeu": os.path.abspath(sel_jeu), "p_comp": os.path.abspath(p_comp)},
        "unicode": unicodedata.unidata_version,
        "sorties_sha256": {n: sha256_octets(b) for n, b in sorties.items()},
        "conservation": "textes français : conservation privée (réserve POP, § 3) ; ce dossier ne se publie pas",
    }
    sorties["MANIFESTE.json"] = (json.dumps(manifeste, ensure_ascii=False, indent=1, sort_keys=True) + "\n").encode("utf-8")
    exiger(tuple(sorties) == FICHIERS, "liste des sorties inattendue")
    return sorties


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--sel-jeu", required=True)
    ap.add_argument("--p-comp", required=True)
    ap.add_argument("--empreintes-qualification", required=True, help="« aucune » (la liste n'existe pas) ou le fichier d'empreintes")
    g = ap.add_mutually_exclusive_group(required=True)
    g.add_argument("--sortie")
    g.add_argument("--verifier")
    a = ap.parse_args()
    if a.sortie:
        for nom in FICHIERS:
            exiger(not os.path.exists(os.path.join(a.sortie, nom)), "la sortie existe déjà : " + nom)
    sorties = construire(a.sel_jeu, a.p_comp, a.empreintes_qualification)
    if a.verifier:
        differents = [n for n, b in sorties.items() if lire(os.path.join(a.verifier, n)) != b]
        exiger(not differents, "sorties différentes à l'octet : " + ", ".join(differents))
        print("identiques à l'octet : " + ", ".join(sorties))
        return
    os.makedirs(a.sortie, exist_ok=True)
    for nom, b in sorties.items():
        with open(os.path.join(a.sortie, nom), "xb") as f:
            f.write(b)
    print(json.dumps(json.loads(sorties["MANIFESTE.json"])["comptes"], ensure_ascii=False))


if __name__ == "__main__":
    main()
