"""M1 (c), préparation : le manifeste de l'échantillon (graine, définitions, effectifs, sources et empreintes). Aucune annotation n'a été faite.

    python3 -I 05_manifeste.py M1C_DIR CODAGE_H_DIR CODAGE_R_DIR"""
import hashlib, json, pathlib, platform, subprocess, sys

D = pathlib.Path(sys.argv[1])
dH, dR = pathlib.Path(sys.argv[2]), pathlib.Path(sys.argv[3])
sha = lambda p: hashlib.sha256(open(p, 'rb').read()).hexdigest()
cle = json.load(open(D / 'cle' / 'cle_m1c.json', encoding='utf-8'))
stat = json.load(open(D / 'intermediaires' / 'stat_00.json', encoding='utf-8'))
man = {
    'objet': "M1 (c), préparation seulement : l'échantillon tiré au sort d'éléments (texte, occurrence, sens témoin) à annoter à l'aveugle, pour mesurer si le sens que la preuve emploie est celui du mot dans le texte, "
             "sous la politique historique et sous rang_traduction_cumule (docs/POLITIQUE_PREFERENCE.md, § 9, M1 (c)). AUCUNE ANNOTATION n'a été faite par cette mission.",
    'graine': stat['graine'],
    'graines': {'tirage': "random.Random('20261214:m1c:echantillon:<langue>:<strate>').sample(éléments triés par (langue, fiche, genre, nœud, sens), n)", 'identifiants': "random.Random('20261214:m1c:ids') : 8 caractères hexadécimaux, triés puis mélangés, attribués aux éléments triés",
                'ordre': "random.Random('20261214:m1c:ordre:<langue>').shuffle(éléments)"},
    'definitions': {
        'element': "(texte = (langue, fiche, genre), nœud o, sens témoin s0) d'un appui lexical (chemin ou couverture) d'une preuve d'un code conditionnel des passes de codage en calcul complet (mesure_pref.pl)",
        'strates': {'H_seul': "témoin dans la passe historique et dans aucune preuve de la passe rang_traduction_cumule", 'R_seul': "l'inverse", 'commun': 'témoin dans les deux passes'},
        'textes': 'les textes mesurés complets dans les deux passes (les textes interrompus par la garde de mur dans l\'une ou l\'autre sont exclus et listés dans intermediaires/stat_00.json)',
        'questions': "E1 et E2 de X7.1 (diagnostic_x71_dev) ; E3 et K non reprises",
        'blindage': "la feuille ne montre ni la politique, ni les règles, ni la strate, ni la passe, ni la notation ; la clé (cle/cle_m1c.json) porte strate, passes, rangs et lemmes français par source"},
    'effectifs': stat['elements_par_strate_et_langue'], 'elements_tires': stat['elements_tires'], 'n_par_strate_et_par_langue': stat['n_par_strate_et_par_langue'],
    'elements_total': len(cle), 'textes_exclus': stat['textes_exclus_interrompus_dans_une_passe'],
    'sources': {'codage_H': {'dossier': str(dH), 'codage.jsonl': sha(dH / 'codage.jsonl'), 'alternatives.jsonl': sha(dH / 'alternatives.jsonl'), 'commit': stat['commit_H']},
                'codage_R': {'dossier': str(dR), 'codage.jsonl': sha(dR / 'codage.jsonl'), 'alternatives.jsonl': sha(dR / 'alternatives.jsonl'), 'commit': stat['commit_R']},
                'textes.json': sha('/home/user/donnees/vertical/textes.json')},
    'python': platform.python_version(), 'plateforme': platform.platform(), 'swipl': subprocess.run(['swipl', '--version'], capture_output=True, text=True).stdout.strip(),
    'reste_a_faire': "l'annotation à l'aveugle par des annotateurs indépendants (feuilles/sens_fr.json, sens_en.json ; réponses attendues au format de l'en-tête), puis le dépouillement avec la clé "
                     "(strate, rangs) ; non fait ici, sur instruction.",
}
json.dump(man, open(D / 'MANIFESTE.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
