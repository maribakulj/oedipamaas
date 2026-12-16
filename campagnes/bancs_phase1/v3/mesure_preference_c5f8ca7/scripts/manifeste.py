"""Le MANIFESTE.json de la mesure : commit, empreintes des entrées, versions, passes (durée, mémoire, charge de la machine, code de sortie), suite de tests.

    python3 -I manifeste.py DOSSIER_DE_MESURE > DOSSIER_DE_MESURE/MANIFESTE.json

Python (stdlib seulement) : outil de mesure hors du moteur ; il ne fait que lire les journaux (.out), les ressources (chrono.py) et les empreintes des fichiers."""
import glob, hashlib, json, os, platform, re, subprocess, sys

O = sys.argv[1]
sha = lambda p: hashlib.sha256(open(p, "rb").read()).hexdigest()
sh = lambda *c, cwd=None: subprocess.run(c, capture_output=True, text=True, cwd=cwd).stdout.strip()
W = "/home/user/oedipamaas-pref-wt"
B = "/home/user/donnees/base_pref"


def passe(nom, base):
    """durée, mémoire, charge de la machine d'une passe (NOM.out, NOM.ressources.json)"""
    out = {}
    if os.path.exists(base + ".ressources.json"):
        out["ressources"] = json.load(open(base + ".ressources.json", encoding="utf-8"))
        out["ressources"].pop("commande", None)
    if os.path.exists(base + ".out"):
        ls = open(base + ".out", encoding="utf-8").read().splitlines()
        for l in ls:
            if l.startswith("debut"):
                out["debut"] = l
            if l.startswith("code"):
                out["fin"] = l
    return out


m = {
    "objet": "Mesures M0 à M7 de la politique de préférence entre preuves (docs/POLITIQUE_PREFERENCE.md, § 9 et § 13) : historique contre rang_traduction_cumule, en calcul complet et aux réglages de production",
    "role": "python-engineer",
    "commit": sh("git", "rev-parse", "HEAD", cwd=W), "branche": sh("git", "rev-parse", "--abbrev-ref", "HEAD", cwd=W), "arbre_propre": sh("git", "status", "--short", cwd=W) == "",
    "k": {"dossier": "/home/user/donnees/k/iconclass_04", "k.pl_sha256": sha("/home/user/donnees/k/iconclass_04/k.pl"), "attendu": "34d8056abeb5f10dfb0924090c037579f599ca3964e147f34f0b98077fec13a0"},
    "base": {"dossier": B, **{f: sha(os.path.join(B, f)) for f in ("libelles_lus.pl", "rangs_sens.pl", "definitions_index.pl", "requetes_index.pl", "wordnet.pl", "iconclass.pl")}},
    "index_rangs_reconstruit_sur_dossier_vierge_identique_octet_pour_octet": {"sha256": sha(os.path.join(B, "rangs_sens.pl")), "journal": "brut/construire_rangs.log", "ressources": "brut/construire_rangs.ressources.json"},
    "entrees": {"textes.json": sha("/home/user/donnees/vertical/textes.json"), "docs_production.jsonl": sha(os.path.join(O, "docs_production.jsonl")),
                "entree_paires_c5.json": sha(os.path.join(O, "entree_paires_c5.json")), "resultats_c5_iconclass.json (source des paires)": sha("/home/user/donnees/bancs_phase1/v3/mesure_noyau04_6f09031/resultats_c5_iconclass.json")},
    "donnees_extraites_k": {f: sha(os.path.join(O, "donnees_extraites_k", f)) for f in sorted(os.listdir(os.path.join(O, "donnees_extraites_k"))) if not f.endswith(".pkl")},
    "versions": {"swipl": sh("swipl", "--version"), "python": platform.python_version(), "plateforme": platform.platform(), "coeurs": os.cpu_count()},
    "reglages": {
        "calcul_complet_codage": "outils de mesure (scripts/mesure_pref.pl), codage de 600 textes : budget par défaut du noyau (300 000, codage:coder sans budget(...)), pas de délai du noyau, garde-fou de mur OEDIPAMAAS_DELAI=300 s par texte (comme la mesure c5 mesure_noyau04_6f09031) : « sous budget seul », propositions 1 à 3 et 5",
        "calcul_complet_paires": "satisfaire avec budget(inf), temps(120), 1e9 inférences, langue_requete (1494 paires de resultats_c5_iconclass.json)",
        "production": "commande publique oedipamaas/socle/commande.pl : budget 300 000, délai 30 000 ms, garde dure 65 s (défauts) ; paires : budget par défaut + echeance(now+30 s)",
        "ressources": "swipl --stack-limit=3g, ulimit -v 7300000, LANG=LC_ALL=C.UTF-8 ; machine de 4 coeurs partagée avec d'autres agents (charge notée au début et à la fin de chaque passe)"},
    "passes": {},
    "suite_de_tests": {"commande": "python3 -m pytest -q -rs -p no:cacheprovider --junitxml=… (ICONCLASS_DATA, WORDNET_PROLOG, WORDNET_DICT, OEDIPAMAAS_BASE=/home/user/donnees/base_pref, OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES, OEDIPAMAAS_CI_CHAINE=1, OEDIPAMAAS_K_VERTICALE_DIR vers des K verticaux reconstruits dans le brouillon)",
                       "journal": "brut/pytest_suite_complete.log", "junit": "brut/pytest_suite_complete.junit.xml"},
}
j = os.path.join(O, "brut", "pytest_suite_complete.junit.xml")
if os.path.exists(j):
    t = re.search(r'<testsuite [^>]*>', open(j, encoding="utf-8").read())
    if t:
        m["suite_de_tests"]["resultat"] = {k: v for k, v in re.findall(r'(errors|failures|skipped|tests|time|timestamp)="([^"]*)"', t.group(0))}
for n in ("codage_H_complet", "codage_R_complet", "paires_H_complet", "paires_R_complet", "paires_H_production", "paires_R_production", "commande_H_production", "commande_R_production"):
    m["passes"][n] = passe(n, os.path.join(O, "brut", n))
m["passes"]["commande_H_production"]["note"] = m["passes"]["commande_R_production"]["note"] = ("ÉCHEC : un seul lot de 600 documents, « Stack limit (3.0Gb) exceeded » (voir .err) ; conservé. "
                                                                                                    "Remplacé par des lots (brut/commande_production/).")
lots = {}
for p in ("R", "H"):
    for f in sorted(glob.glob(os.path.join(O, "brut", "commande_production", p, "lot_*.out")), key=lambda x: int(re.search(r"lot_(\d+)", x)[1])):
        lots["%s/%s" % (p, os.path.basename(f)[:-4])] = passe("", f[:-4])
m["commande_production_lots"] = lots
print(json.dumps(m, ensure_ascii=False, indent=1))
