"""G0 : écrit MANIFESTE.json (sources et leurs SHA256, graines, effectifs, décisions de l'orchestrateur, pré-enregistrement, rôle de chaque fichier, limites).
Python : écriture de métadonnées, hors moteur. usage : python3 -I 24_g0_manifeste.py <x71> <precision> <g0>"""
import json, sys, hashlib, platform
D, P, G = sys.argv[1:4]
def sha(p): return hashlib.sha256(open(p, "rb").read()).hexdigest()
stat = json.load(open(f"{G}/cle/stat_construction.json")); ver = json.load(open(f"{G}/verification.json"))
M = {
 "objet": "G0 : annotation du critère E3 sur le SENS SEUL (sans texte), pour les 252 sens témoins distincts de X7.1, avec trois sous-critères séparés et le jugement global de la consigne d'origine. Exploratoire (même échantillon que celui qui a suggéré E3). Annotation non lancée.",
 "date": "2026-12-14", "etude": "etudes/critere_iconographique_1412/ETUDE_CRITERE_ICONOGRAPHIQUE.md, § 4.2 (G0)",
 "graine": stat["graine"], "graines": {"identifiants": "random.Random('20261214:g0:ids') : 8 caractères hexadécimaux, distincts de ceux de X7.1 et de l'échantillon de précision",
   "doublons": "random.Random('20261214:g0:doublons').sample(sens triés, 25)", "ordres": "random.Random('20261214:g0:ordre:A' ou ':B').shuffle ; reprise du tirage tant qu'un doublon est à moins de 10 lignes de son original"},
 "python": platform.python_version(),
 "effectifs": {k: stat[k] for k in ("sens_temoins_distincts_x71", "ecartes", "synsets_a_juger", "doublons_caches", "lignes_par_feuille")} | {"sens_par_langue_d_origine_x71": stat["langues_x71"]},
 "sens_ecarte": "mot(en,of) : mot outil sans synset ni glose, donc non jugeable (2 éléments de X7.1, en)",
 "sources": {n: {"chemin": p, "sha256": sha(p)} for n, p in {
   "x71/cle/cle_x71.json": f"{D}/cle/cle_x71.json", "x71/feuilles/sens_fr.json": f"{D}/feuilles/sens_fr.json", "x71/feuilles/sens_en.json": f"{D}/feuilles/sens_en.json",
   "x71/adjudication/decisions_x71.json": f"{D}/adjudication/decisions_x71.json", "precision/echantillon/cle.json (ids à éviter seulement)": f"{P}/echantillon/cle.json"}.items()},
 "contenu_d_une_ligne": "identifiant opaque, lemmes anglais, glose anglaise, hyperonyme(s) direct(s) (lemmes et glose). Ni texte, ni mot ou lemme d'origine, ni lemmes français, ni identifiant WordNet, ni notation, ni langue d'origine, ni statut.",
 "questions": {"representable": "E3a", "litteral": "E3b", "usuel": "E3c", "e3_global": "consigne d'origine de X7.1, sans texte"},
 "options_de_D1_recalculables_sans_reannoter": {"a_permissive_ou_origine": "e3_global", "b_usuelle": "representable ET litteral ET usuel", "c_descriptive": "representable ET litteral", "d_autres": "chaque sous-critère seul"},
 "decisions_de_l_orchestrateur_14_12": {"D3": "signaux tirés d'Iconclass en diagnostic seulement, avec exclusion complète de la lignée de la notation évaluée, en attendant la propriétaire",
   "D5": "critères C1 à C7 et seuils d'abandon de l'étude (§ 4.3) figés comme pré-enregistrement de développement ; non modifiés d'après les résultats ; la propriétaire peut les remplacer",
   "D8": "invariant I8 adopté comme invariant de conception de la préférence", "D1": "non tranchée : la fiche G0 sépare les sous-critères pour recalculer les options"},
 "preenregistrement_G0": {"C1": "κ ≥ 0,67 avec borne inférieure ≥ 0,60 par champ ; test-retest ≥ 0,85 ; « incertain » ≤ 15 %", "C5": "κ(E3 sens seul, E3 de X7.1) ≥ 0,60 et |écart de part de « oui »| ≤ 0,10",
   "abandon": "α (ou κ) < 0,50 après deux révisions du guide", "analyses": "scripts 22 et 23, inchangés ; mesures défavorables conservées ; deux lectures d'« incertain » (pas oui)"},
 "protocole": {"annotateurs": "deux agents isolés par feuille (A et B), dossiers de brouillon distincts, distincts des annotateurs de X7.1 ; adjudication d'un troisième agent sur feuille_adjudication.json (avis mélangés), ne voyant que les sens en désaccord",
   "a_donner": ["CONSIGNES_G0.md", "feuilles/feuille_A.md et feuille_A.json (annotateur A) ; feuilles/feuille_B.md et feuille_B.json (annotateur B)"],
   "a_ne_pas_donner": ["cle/", "scripts/", "verification.json", "MANIFESTE.json", "adjudication/", "tout le dossier etudes/ et bancs_phase1/"],
   "sorties_attendues": ["annotations/A.json", "annotations/B.json", "adjudication/decisions_g0.json (liste d'objets, mêmes champs que les annotations, pour les seuls sens de feuille_adjudication.json)"],
   "enchainement": ["python3 -I scripts/22_g0_accord.py <g0>", "adjudication", "python3 -I scripts/23_g0_comparaison_x71.py <g0> <x71> <g0>/resultats_g0.json"]},
 "verification_non_fuite": {"fichier": "verification.json", "tout_ok": ver["tout_ok"], "controles": len(ver["controles"])},
 "fichiers": {"CONSIGNES_G0.md": "à donner", "feuilles/": "à donner (A et B, JSON et MD)", "cle/cle_g0.json": "CACHÉE : id -> synset, doublon_de, éléments et langues de X7.1", "cle/stat_construction.json": "caché",
   "scripts/": "20 construire ; 21 vérifier ; 22 accord et feuille d'adjudication ; 23 comparaison avec X7.1 ; 24 manifeste ; lancer_g0.sh", "verification.json": "résultat de 21", "annotations/": "vide : sorties des annotateurs"},
 "limites": [
   "exploratoire : mêmes sens que ceux qui ont suggéré le critère ; ne démontre aucune généralisation",
   "annotateurs agents du même type : l'accord est un plafond de cohérence, un halo commun est invisible",
   "l'ordre des questions est imposé (trois sous-critères, puis le global) : le global de G0 peut être influencé par les sous-critères ; il n'est pas exactement dans les conditions de X7.1 (où il suivait E1 et E2 avec le texte)",
   "les exemples de CONSIGNES_G0.md définissent les sous-critères ; ils peuvent orienter les annotateurs ; ils sont hors échantillon",
   "pas de sens d'ancrage consensuels (choix : éviter d'écrire d'avance des réponses) ; le test-retest se mesure sur 25 doublons seulement (50 appariements par champ pour les deux annotateurs)",
   "un synset peut avoir plusieurs éléments dans X7.1 : la valeur de X7.1 au niveau du sens est la valeur unanime ; un sens à valeurs divergentes (1 sur 252) est exclu du pairage",
   "la ressemblance des lemmes avec le mot d'origine reste visible dans les lemmes du sens (inhérent au sens, non une fuite)"],
}
json.dump(M, open(f"{G}/MANIFESTE.json", "w"), ensure_ascii=False, indent=1)
print("MANIFESTE.json écrit")
