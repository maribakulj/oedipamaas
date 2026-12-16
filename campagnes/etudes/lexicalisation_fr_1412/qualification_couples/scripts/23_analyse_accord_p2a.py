"""Qualification des couples : analyse descriptive de l'accord P2a avant adjudication (écrit par l'ingénieur Python, versé par l'orchestrateur). Chemins absolus d'origine conservés.
JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5) : script Python d'expérimentation hors moteur ; bibliothèque standard seulement."""
import json, collections, math, pathlib, importlib.util, re, sys
O = pathlib.Path('/home/user/donnees/etudes/lexicalisation_fr_1412/qualification_couples')
spec = importlib.util.spec_from_file_location('est', O / 'scripts' / '04_estimateur.py'); est = importlib.util.module_from_spec(spec); spec.loader.exec_module(est)
A = {x['id']: x for x in json.load(open(O / 'campagne_p2a/reponses/p2a_A.json', encoding='utf-8'))}
B = {x['id']: x for x in json.load(open(O / 'campagne_p2a/reponses/p2a_B.json', encoding='utf-8'))}
FA = json.load(open(O / 'feuilles/p2a_A.json', encoding='utf-8')); FB = json.load(open(O / 'feuilles/p2a_B.json', encoding='utf-8'))
E = {e['id']: e for e in FA['elements']}
ids = sorted(A); n = len(ids)
rep = lambda D: [D[i]['reponse'] for i in ids]
k = est.kappa(rep(A), rep(B))
acc = sum(A[i]['reponse'] == B[i]['reponse'] for i in ids)
def wilson(x, n, z=1.96):
    p = x / n; d = 1 + z * z / n; c = (p + z * z / (2 * n)) / d; h = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d
    return c - h, c + h
lo, hi = wilson(acc, n)
rep_diff = [i for i in ids if A[i]['reponse'] != B[i]['reponse']]
mot_diff = [i for i in ids if A[i]['reponse'] == B[i]['reponse'] == 'non' and A[i]['motif'] != B[i]['motif']]
adj = sorted(set(rep_diff) | set(mot_diff))
mat = collections.Counter((A[i]['reponse'], B[i]['reponse']) for i in ids)
R = ['oui', 'non', 'indecidable']
# test des signes
nab = mat[('oui', 'non')]; nba = mat[('non', 'oui')]; m = nab + nba
def binom2(x, m):
    t = min(x, m - x); return min(1.0, 2 * sum(math.comb(m, j) for j in range(t + 1)) / 2 ** m)
p_sign = binom2(nab, m)
# thèmes : {theme: {id: marque}} ; la marque est une sous-chaîne (minuscules) qui doit figurer dans une des deux justifications
T = collections.OrderedDict([
 ('casse entre français et anglais', {'fab066a7': 'majuscule', '54eb478c': 'majuscule', 'ad995f00': 'minuscule', '98ae6ce5': 'majuscule', 'f32659e3': 'majuscule', '012a5b9a': 'majuscule'}),
 ('emprunts', {'89b318a9': 'emprunt', '98ae6ce5': 'anglicisme'}),
 ('genre (hero / heroine)', {'242b13ce': 'forme masculine'}),
 ('sigles et mots rares ou inconnus', {'fab066a7': 'inconnu', 'cf170a32': 'sigle', '428c4008': 'sigle', '89b318a9': 'rare', '54eb478c': 'inconnu', 'ad995f00': 'je ne sais pas'}),
 ('faux amis', {'2aeec1b0': 'faux ami', '9525ae02': 'faux ami'}),
 ('équivalent moins courant (usage, âge)', {'2aeec1b0': 'vieilli', 'f849649f': 'archaïque', '3d1abdb6': 'vieilli', '318276ac': 'plus rare', '91d37728': 'plus usuels', '991da2e9': 'vieilli', '74b5884b': 'plus usuel',
                                         'ebe5ebdd': 'moins courant', 'beaa678f': 'usuel', '9525ae02': 'plus courant', '00fa741c': 'plus courant'}),
 ('variété britannique ou américaine (hors liste de la spécification)', {'97a4206b': 'britannique', '9f18ca5f': 'américain', 'a272b1d1': 'américain', 'ce8dee20': 'britannique', 'd2b29637': 'britannique'}),
 ("l'anglais traduit un autre mot français voisin (hors liste)", {'91d37728': 'traduit administrateur', '3b11bfa3': 'traduit prémisse', '6052d7f4': 'traduit épiscopalien'}),
])
for th, d in T.items():
    for i, mq in d.items():
        assert i in adj, (th, i)
        assert mq in (A[i]['justification'] + ' ' + B[i]['justification']).lower(), (th, i, mq)
themes_de = collections.defaultdict(list)
for th, d in T.items():
    for i in d: themes_de[i].append(th)
RESID = "reste : aucun des thèmes ci-dessus"
resid = [i for i in adj if i not in themes_de]
def fmt(i): e = E[i]; return '`%s` « %s » -> « %s »' % (i, e['mot'], e['traduction'])
def rb(i): return '%s / %s' % (A[i]['reponse'] + (' (%s)' % A[i]['motif'] if 'motif' in A[i] else ''), B[i]['reponse'] + (' (%s)' % B[i]['motif'] if 'motif' in B[i] else ''))
words = lambda D: [len(D[i]['justification'].split()) for i in ids]
dout = lambda D, S: sum('doute' in D[i]['justification'].lower() for i in S)
# lots
q, r = divmod(n, 6); tail = [q + 1 if j < r else q for j in range(6)]
def lots(F):
    o = [e['id'] for e in F['elements']]; res = []; k0 = 0
    for t in tail:
        res.append(sum(A[i]['reponse'] == B[i]['reponse'] for i in o[k0:k0 + t])); k0 += t
    return res
L = []
w = L.append
w("# Accord des deux annotateurs sur la campagne P2a (descriptif, avant adjudication)\n")
w("Sources : `campagne_p2a/reponses/p2a_A.json` et `p2a_B.json` (687 réponses chacune, fusionnées par `scripts/19_lots_p2a.py` avec contrôles), feuilles `feuilles/p2a_A.json|md` et `p2a_B.json|md` pour les éléments. La clé `cle/` n'est pas ouverte : ce document ne parle ni de strate ni de source. **Ce document ne contient aucun taux d'erreur de K** : les étiquettes finales ne sont connues qu'après l'adjudication. Il ne doit pas être remis à l'adjudicateur. Aucune réponse n'est modifiée. Le regroupement par thème (§ 5) se fait d'après les justifications des deux annotateurs, sans juger qui a raison.\n")
w("## 1. Accord global\n")
w("- Réponse identique : **%d sur %d** (%.1f %%, Wilson à 95 %% : %.1f à %.1f) ; κ de Cohen (`kappa` de `04_estimateur.py`, trois étiquettes oui / non / indecidable) **%.3f**." % (acc, n, 100 * acc / n, 100 * lo, 100 * hi, k))
w("- Réponses : A, %s ; B, %s." % (', '.join('%d %s' % (collections.Counter(rep(A))[x], x) for x in R), ', '.join('%d %s' % (collections.Counter(rep(B))[x], x) for x in R)))
w("- Désaccords de réponse : **%d**, dont %d (A oui, B non) et %d (A non, B oui) ; sur ces deux sens seulement (%d), test des signes bilatéral exact : p = %.4f. Les %d autres mettent en jeu `indecidable` (voir § 4)." % (len(rep_diff), nab, nba, m, p_sign, len(rep_diff) - m))
cn = [i for i in ids if A[i]['reponse'] == B[i]['reponse'] == 'non']
w("- Motifs : sur %d « non » communs, **%d identiques** (%.1f %%) ; %d différents (voir § 3)." % (len(cn), len(cn) - len(mot_diff), 100 * (len(cn) - len(mot_diff)) / len(cn), len(mot_diff)))
w("- Éléments à adjudiquer : **%d** (%d réponses différentes + %d motifs différents), soit %.1f %% des 687 unités. Le plan supposait environ 15 %% de désaccords (hypothèse non mesurée) : la mesure est %.1f %%." % (len(adj), len(rep_diff), len(mot_diff), 100 * len(adj) / n, 100 * len(adj) / n))
w("- Justifications : A %.1f mots en moyenne (maximum %d), B %.1f (maximum %d) ; %d justifications de A et %d de B dépassent 30 mots. « doute » figure dans %d justifications de A (%.1f %%) et %d de B (%.1f %%) ; parmi les 44 éléments à adjudiquer, %d (A) et %d (B)." % (
    sum(words(A)) / n, max(words(A)), sum(words(B)) / n, max(words(B)), sum(x > 30 for x in words(A)), sum(x > 30 for x in words(B)),
    dout(A, ids), 100 * dout(A, ids) / n, dout(B, ids), 100 * dout(B, ids) / n, dout(A, adj), dout(B, adj)))
w("- Accord par lot de la feuille (nombre d'accords ; lots de 115, 115, 115, 114, 114, 114) : ordre A, %s ; ordre B, %s. Les deux ordres couvrent les mêmes éléments dans des lots différents." % (', '.join(map(str, lots(FA))), ', '.join(map(str, lots(FB)))))
w("\n## 2. Matrice des réponses (lignes : A ; colonnes : B)\n")
w("| A \\ B | oui | non | indecidable | total A |\n|---|---:|---:|---:|---:|")
for a in R: w("| %s | %d | %d | %d | %d |" % (a, mat[(a, 'oui')], mat[(a, 'non')], mat[(a, 'indecidable')], sum(mat[(a, b)] for b in R)))
w("| total B | %d | %d | %d | %d |" % (tuple(sum(mat[(a, b)] for a in R) for b in R) + (n,)))
w("\nDiagonale : %d + %d + %d = %d. Hors diagonale : %d." % (mat[('oui', 'oui')], mat[('non', 'non')], mat[('indecidable', 'indecidable')], acc, n - acc))
w("\n## 3. Motifs\n")
MA = collections.Counter(A[i]['motif'] for i in ids if A[i]['reponse'] == 'non'); MB = collections.Counter(B[i]['motif'] for i in ids if B[i]['reponse'] == 'non')
w("- Motifs employés (A / B) : " + ' ; '.join('`%s` %d / %d' % (c, MA[c], MB[c]) for c in FA['motifs_si_non']) + ".")
w("- Sur les %d « non » communs : " % len(cn) + ' ; '.join('`%s` %d' % (c, v) for c, v in collections.Counter(A[i]['motif'] for i in cn if A[i]['motif'] == B[i]['motif']).most_common()) + " (motifs identiques).")
w("- Motifs différents (2) : " + " ; ".join("%s, A `%s` contre B `%s`" % (fmt(i), A[i]['motif'], B[i]['motif']) for i in mot_diff) + ".")
un = collections.Counter()
for i in rep_diff:
    if A[i]['reponse'] == 'non' and B[i]['reponse'] != 'non': un[('A', A[i]['motif'])] += 1
    if B[i]['reponse'] == 'non' and A[i]['reponse'] != 'non': un[('B', B[i]['motif'])] += 1
w("- Quand un seul des deux dit « non » (%d éléments), le motif donné est : " % sum(un.values()) + ' ; '.join('%s `%s` %d' % (an, mo, v) for (an, mo), v in sorted(un.items(), key=lambda kv: (kv[0][0], -kv[1]))) + ".")
w("\n## 4. Indécidables\n")
ia = [i for i in ids if A[i]['reponse'] == 'indecidable']; ib = [i for i in ids if B[i]['reponse'] == 'indecidable']
w("- A : %d ; B : %d ; **les deux** : %d (%s)." % (len(ia), len(ib), len(set(ia) & set(ib)), ', '.join(fmt(i) for i in sorted(set(ia) & set(ib)))))
w("- Un seul des deux : %d éléments (désaccords), listés au § 6 ; avec `oui` %d, avec `non` %d." % (len(set(ia) ^ set(ib)), mat[('oui', 'indecidable')] + mat[('indecidable', 'oui')], mat[('non', 'indecidable')] + mat[('indecidable', 'non')]))
for i in sorted(set(ia) & set(ib)):
    w("  - %s : A : « %s » ; B : « %s »." % (fmt(i), A[i]['justification'], B[i]['justification']))
w("\n## 5. Désaccords par thème (d'après les justifications)\n")
w("Chaque élément à adjudiquer est rangé dans **tous** les thèmes que ses justifications nomment (un élément peut figurer dans plusieurs thèmes ; les effectifs ne s'additionnent donc pas). L'affectation est faite à la lecture, mais chaque rattachement est **vérifié mécaniquement** : une marque (mot ou groupe de mots) doit figurer dans l'une des deux justifications (colonne « marque »). Les six premiers thèmes sont ceux de la demande ; les deux suivants apparaissent dans les justifications et sont ajoutés ; le dernier groupe est le reste. Aucun jugement sur la justesse d'un avis. Les éléments sont désignés par l'identifiant de la feuille P2a.\n")
w("| thème | éléments | dont réponses différentes | dont motifs différents |\n|---|---:|---:|---:|")
for th, d in T.items(): w("| %s | %d | %d | %d |" % (th, len(d), sum(i in rep_diff for i in d), sum(i in mot_diff for i in d)))
w("| %s | %d | %d | %d |" % (RESID, len(resid), sum(i in rep_diff for i in resid), sum(i in mot_diff for i in resid)))
w("\nÉléments rangés dans au moins un thème : %d ; dans plusieurs : %d ; dans aucun (reste) : %d ; total %d.\n" % (len(themes_de), sum(len(v) > 1 for v in themes_de.values()), len(resid), len(adj)))
for th, d in T.items():
    w("**%s** (%d)\n" % (th, len(d)))
    for i, mq in sorted(d.items(), key=lambda kv: E[kv[0]]['mot'].lower()):
        w("- %s ; A / B : %s ; marque : « %s »." % (fmt(i), rb(i), mq))
    w("")
w("**%s** (%d)\n" % (RESID, len(resid)))
for i in sorted(resid, key=lambda i: E[i]['mot'].lower()):
    w("- %s ; A / B : %s." % (fmt(i), rb(i)))
w("\n## 6. Les 44 éléments (réponses de A et de B ; thèmes)\n")
w("| élément | A / B | thèmes |\n|---|---|---|")
for i in sorted(adj, key=lambda i: E[i]['mot'].lower()):
    w("| %s | %s | %s |" % (fmt(i), rb(i), ' ; '.join(themes_de[i]) if i in themes_de else 'reste'))
w("\n## 7. Limites\n")
w("- Aucun incident d'isolation déclaré n'est consigné dans les fichiers lus ; s'il y en a, l'orchestrateur les ajoute.\n- Le κ dépend de la prévalence de `oui` (%.1f %% des réponses de A) : il n'est pas comparable à celui de P1 sans précaution.\n- Le regroupement par thème est une lecture des justifications : d'autres lectures sont possibles, et les marques sont données pour qu'on puisse la contester. Il ne dit rien de la justesse des réponses." % (100 * collections.Counter(rep(A))['oui'] / n))
(O / 'campagne_p2a' / 'ANALYSE_ACCORD_P2A.md').write_text(re.sub(r'(?<=\d)\.(?=\d)', ',', '\n'.join(L) + '\n'), encoding='utf-8')
print(k, acc, len(adj), len(resid), len(themes_de))
