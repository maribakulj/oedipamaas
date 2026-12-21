#!/usr/bin/env python3
"""Examen des codes perdus (avant -> apres) regroupés par (cause, notation, clé désignée) : lecture du code, du libellé et du contexte dans le texte ; AUCUNE référence n'est disponible,
le jugement est celui de la lecture (libellé de la notation + extrait du texte), pas une mesure de justesse. Le mapping jugement est écrit ici, en clair.
Usage : python3 -I examen_perdus.py TABLES_DIR SORTIE.tsv"""
import sys, csv, collections, os
T, OUT = sys.argv[1:3]
rows = list(csv.DictReader(open(os.path.join(T, 'perdus_tous_327.tsv'), encoding='utf-8'), delimiter='\t', quoting=csv.QUOTE_NONE))
cau = {(x['id'], x['notation']): x['cause'] for x in csv.DictReader(open(os.path.join(T, 'diff_causes.tsv'), encoding='utf-8'), delimiter='\t') if x['comparaison'] == 'total' and x['type'] == 'perdu'}
J = {  # (cause, notation prefix) -> (jugement, motif)
 ('D2_cle_retiree', '11H(JOSEPH)'): ('parasite retiré', "CHRIST est le complément du libellé (« foster-father of Christ ») : le texte parle du Christ, pas de Joseph"),
 ('D2_cle_retiree', '11H(DENIS)'): ('parasite retiré', "PARIS : lieu (« bishop of Paris », complément) ; les textes parlent de la ville de Paris"),
 ('D2_cle_retiree', '11H(EDWARD)'): ('parasite retiré', "ENGLAND : lieu, complément (« king of England ») ; les textes parlent de l'Angleterre"),
 ('D2_cle_retiree', '11H(JOACHIM)'): ('parasite retiré', "MARY : complément (« father of Mary ») ; le texte parle de Marie (ou d'une autre Mary) sans Joachim"),
 ('D2_cle_retiree', '11H(ZENOBIUS)'): ('parasite retiré', "FLORENCE : lieu, complément (« bishop of Florence ») ; la ville de Florence"),
 ('D2_cle_retiree', '98B(SEVEN SAGES)'): ('parasite retiré', "GREECE : lieu, complément (« sages of Greece ») ; la Grèce, sans sages"),
 ('D2_cle_retiree', '11H(LAZARUS)'): ('parasite retiré', "MARTHA : sœur de Lazare, autre personne ; sainte Marthe ou une Martha Hess"),
 ('D2_cle_retiree', '11H(FRANCIS OF SALES)'): ('parasite retiré', "GENEVA : lieu (Genève, Geneva NY) ; complément du libellé"),
 ('D2_cle_retiree', '11H(ILDEFONSO)'): ('parasite retiré', "TOLEDO : lieu (« archbishop of Toledo ») ; la ville de Tolède"),
 ('D2_cle_retiree', '11H(FOURTEEN HOLY HELPERS)'): ('retrait voulu (R-K), à confirmer par relecture', "clé d'un membre du groupe (George, Barbara, Blaise, Catherine, Denis, Gilles) : homonymes évidents (George C. Stevens, Maurice Denis, quartier Saint Gilles, église Saint Blaise) ; quelques textes citent le saint lui-même (Saint Catherine, Saints Barbara et George) : le code du groupe n'est plus déclenché par un membre seul, ce que la spécification (R-K) demande ; rappel éventuel non jugeable sans référence"),
 ('D2_cle_retiree', "11I62(NOAH'S SONS)"): ('parasite retiré (limite déclarée § 7)', "NOE : le père, autre personne que « les fils de Noé » ; texte français ; le § 7 déclare la limite (nombres de compléments différents)"),
 ('requete_recompilee', '11F81'): ('perte de rappel (régression de la recompilation D1b)', "la requête de 11F81 (« …the Madonna ») était nom MADONNA ; recompilée avec la lecture D1b du libellé elle devient type(na) + nom MADON (analyse du libellé en minuscule « madonna » découpée en « madon na ») : la clé MADONNA n'est plus cherchée ; les textes citent « the nursing Madonna » : perte réelle de rappel"),
 ('D1b_lecture_changee', '11F81'): ('perte de rappel (même cause que ci-dessus)', "même requête dégradée"),
 ('D1b_lecture_changee', '91A12'): ('parasite retiré', "EARTH en minuscule dans le texte (« earth ») : nom commun, plus lu comme nom propre (D1b) ; le code 91A12 (Gaea / Earth) ne se déclenche plus sur « earth » en minuscule"),
 ('D1b_lecture_changee', '48C91'): ('non jugeable', "texte « Greek god Apollo » lu « Apollo » + « Greek » ; la perte des 4 codes 48C91* suit le changement de lecture, sans jugement possible sur la justesse sans référence"),
 ('non_attribue', 'AUTRE'): ('non attribué (bruit d\'exécution probable)', "codes sans lien avec une liste de noms, une lecture de nom ou une requête recompilée ; regroupés dans 11 textes, dont 2 présents dans le contrôle où ils changent aussi entre deux exécutions identiques de l'état avant"),
}
g = collections.defaultdict(list)
for r in rows:
    c = cau[(r['id'], r['notation'])]
    g[(c, r['notation'] if c != 'non_attribue' else 'AUTRE', r['designee_retiree'] if c == 'D2_cle_retiree' else r['cles_designees'][:40])].append(r)
def jug(c, n):
    for (cc, p), v in J.items():
        if cc == c and (n.startswith(p) or p == 'AUTRE' and n == 'AUTRE'): return v
    return ('non jugé', '')
with open(OUT, 'w', encoding='utf-8') as f:
    f.write('cause\tnotation\tcle\tcodes\ttextes\ten\tfr\texemple_texte\tjugement\tmotif\n')
    for k, v in sorted(g.items(), key=lambda kv: -len(kv[1])):
        j = jug(k[0], k[1])
        f.write('\t'.join([k[0], k[1], k[2], str(len(v)), str(len({r['id'] for r in v})), str(sum(r['langue'] == 'en' for r in v)), str(sum(r['langue'] == 'fr' for r in v)), v[0]['id'], j[0], j[1]]) + '\n')
tot = collections.Counter()
for k, v in g.items(): tot[jug(k[0], k[1])[0]] += len(v)
print(tot)
# échantillon seedé de 50 (preparer_examen.py, graine 20261220) : même jugement par groupe
ech = list(csv.DictReader(open(os.path.join(T, 'perdus_echantillon50.tsv'), encoding='utf-8'), delimiter='\t', quoting=csv.QUOTE_NONE))
with open(os.path.join(T, 'perdus_echantillon50_juges.tsv'), 'w', encoding='utf-8') as f:
    f.write('id\tlangue\tnotation\tcause\tcle_designee\tlibelle\tcontexte\tjugement\n')
    ct = collections.Counter()
    for r in ech:
        c = cau[(r['id'], r['notation'])]; j = jug(c, r['notation'] if c != 'non_attribue' else 'AUTRE')[0]; ct[j] += 1
        f.write('\t'.join([r['id'], r['langue'], r['notation'], c, r['cles_designees'], (r['libelle_en'] if r['langue'] == 'en' else r['libelle_fr'])[:80], r['contexte'][:160], j]) + '\n')
print('échantillon', dict(ct))
