#!/usr/bin/env python3
"""Ajoute au registre 1.0.1 les entrées de la famille F-PROETUS-PROTEE-FR (version 1.1.0).
Usage : python3 -I ajouter_proetus_102.py <registre.jsonl entrée> <registre.jsonl sortie>.
Python : le registre et ses scripts (construire_registre.py, verifier_registre.py) sont en Python ; on garde la même chaîne."""
import sys, json
D = '/home/user/donnees/'
IC = 'iconclass-data/'
def lire(rel):
    return open(D + rel, encoding='utf-8').read().split('\n')
def trouver(rel, notation):
    for i, l in enumerate(lire(rel), 1):
        if l.startswith(notation + '|'):
            return i, l.split('|', 1)[1]
    return None
def tous(rel, notation):
    return [(i, l.split('|', 1)[1]) for i, l in enumerate(lire(rel), 1) if l.startswith(notation + '|')]
src, dst = sys.argv[1], sys.argv[2]
reg = [json.loads(l) for l in open(src, encoding='utf-8')]
n = max(int(e['id'][4:]) for e in reg)
fr9, en9 = IC + 'txt/fr/txt_fr_9.txt', IC + 'txt/en/txt_en_9.txt'
racine = "95B(PROETUS' DAUGHTERS)"
cibles = [nt for _, l in enumerate(lire(fr9)) for nt in [l.split('|', 1)[0]] if nt.startswith(racine) and nt != racine]
cibles += ['94S21', '94S211', '95A(MELAMPUS)53']
autres = {'cz': 'txt/cz/text_cz_9.txt', 'de': 'txt/de/txt_de_9.txt', 'it': 'txt/it/txt_it_9.txt',
          'jp': 'txt/jp/txt_jp_9.txt', 'pt': 'txt/pt/txt_pt_9.txt'}
SOURCES = ("Fait lexical : Proétos (grec Προῖτος, latin Prœtus, parfois francisé en Prétus), roi de Tirynthe, époux de "
           "Sthénébée, père des Prœtides (https://fr.wikipedia.org/wiki/Prœtos, consulté le 26/12/2026, qui cite P. Grimal, "
           "Dictionnaire de la mythologie grecque et romaine, PUF, p. 64, et Apollodore, Bibliothèque, II, 2, 2) ; "
           "Protée (grec Πρωτεύς) est une divinité marine (https://fr.wikipedia.org/wiki/Protée_(mythologie), consulté le "
           "26/12/2026). Grimal n'a pas été lu directement.")
nouveaux = []
for nt in cibles:
    lf, tf = trouver(fr9, nt); le, te = trouver(en9, nt)
    assert 'Protée' in tf and 'Proetus' in te, nt
    al = {}
    for lg, rel in autres.items():
        r = trouver(IC + rel, nt)
        if r: al[lg] = {'fichier': IC + rel, 'ligne': r[0], 'texte': r[1]}
    alignes = sorted(lg for lg, t in al.items() if 'Proteus' not in t['texte'] and 'Proteo' not in t['texte'])
    confondus = sorted(lg for lg in al if lg not in alignes)
    kw = {'fr': [{'fichier': IC + 'kw/fr/kw_fr_9.txt', 'ligne': i, 'valeur': v} for i, v in tous(IC + 'kw/fr/kw_fr_9.txt', nt)],
          'en': [{'fichier': IC + 'kw/en/kw_en_9.txt', 'ligne': i, 'valeur': v} for i, v in tous(IC + 'kw/en/kw_en_9.txt', nt)]}
    n += 1
    nouveaux.append({
        'id': 'RES-%04d' % n, 'notation': nt, 'notations_liees': ['92H4'], 'langues': ['fr'],
        'categorie': 'erreur_de_traduction', 'famille': 'F-PROETUS-PROTEE-FR',
        'textes_originaux': [
            {'langue': 'fr', 'notation': nt, 'texte': tf, 'fichier': fr9, 'ligne': lf, 'role': 'concerne'},
            {'langue': 'en', 'notation': nt, 'texte': te, 'fichier': en9, 'ligne': le, 'role': 'reference'}],
        'autres_langues': al, 'mots_cles': kw,
        'constat': ("Le libellé fr rend « Proetus » (en) par « Protée ». Proetus (Proétos), roi de Tirynthe, n'est pas Protée, "
                    "le dieu marin (92H4 « Protée »). Langues alignées sur en (Proetus, Preto, Proeta, プロイトス) : %s ; "
                    "langues qui portent aussi Proteus ou Proteo : %s. Le même rendu est constant dans le fr de toute la "
                    "famille (95B(PROETUS' DAUGHTERS) et ses enfants, 94S21, 94S211, 95A(MELAMPUS)53).")
                   % (', '.join(alignes) or 'aucune', ', '.join(confondus) or 'aucune'),
        'critere_de_decision': ("Même énoncé, un seul élément mal rendu (le nom propre), lecture de référence établie par "
                                "plusieurs langues indépendantes et par un fait lexical : erreur_de_traduction (arbre, "
                                "question 3). Non erreur_confirmee : le libellé n'est pas celui d'une autre notation. "
                                "Non ambiguite_du_referentiel : le défaut n'est pas dans toutes les langues, et aucune "
                                "source consultée ne donne « Protée » comme graphie française de Proetus. " + SOURCES),
        'verification': {'statut': 'verifiee', 'par': 'orchestrateur', 'date': '2026-12-26',
                         'methode': "Lecture des lignes citées (fr, en, cz, de, it, jp, pt) du commit 0595358b de iconclass-data ; deux pages de référence consultées.",
                         'resultat': "Rendu « Protée » confirmé en fr ; en, cz, pt et jp portent Proetus."},
        'verification_anterieure': {'statut': 'proposee', 'par': 'fil campagne B (R-P)', 'date': '2026-12-26',
                                    'ref': '/mnt/project-files/campagne_b_rp/defauts/PROPOSITION_REGISTRE_PROETUS.md, entrée 1'},
        'effet_traitements': ("Un lecteur fr lit le dieu marin Protée ; un lecteur en lit le roi Proetus. Chaque langue est "
                              "jugée sur son propre libellé ; le moteur n'aligne pas le fr sur l'anglais. Les mots-clés fr "
                              "qui portent « Protée » suivent le défaut."),
        'provenance': [{'type': 'releve_chantier_B', 'ref': 'campagne B, R-P, proposition du 26/12',
                        'chemin': '/mnt/project-files/campagne_b_rp/defauts/PROPOSITION_REGISTRE_PROETUS.md'}],
        'correction_proposable': 'a_etudier',
        'note_correction': ("Aucune forme française correcte (Proétos, Prœtos) n'existe dans la ressource : aucune "
                            "correction n'est inventée (LISEZMOI, § 4)."),
        'version_introduite': '1.1.0'})
with open(dst, 'w', encoding='utf-8') as fh:
    for e in reg + nouveaux:
        fh.write(json.dumps(e, ensure_ascii=False, sort_keys=True) + '\n')
print(len(nouveaux), 'entrées ajoutées :', nouveaux[0]['id'], 'à', nouveaux[-1]['id'])
for e in nouveaux: print(e['id'], e['notation'], e['constat'][130:230])
