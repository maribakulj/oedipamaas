"""Qualification des couples : analyse descriptive de l'accord P2b avant adjudication. Écrit campagne_p2b/ANALYSE_ACCORD_P2B.md. Chemins absolus d'origine conservés.
JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5) : script Python d'expérimentation hors moteur (analyse d'une étude d'annotation) ; bibliothèque standard seulement.

    python3 -I 28_analyse_accord_p2b.py

Entrées : campagne_p2b/reponses/p2b_{A,B}.json et campagne_p2b/feuilles/p2b_{A,B}.json. La clé cle/ n'est pas ouverte : ni strate ni source. Aucune réponse n'est modifiée.
Les thèmes de désaccord sont repérés par des MARQUES MÉCANIQUES : une liste fixe de sous-chaînes (minuscules, apostrophes normalisées) cherchées dans les deux justifications ; un élément est rangé dans tous les thèmes dont une marque figure.
Aucun jugement sur la justesse d'un avis. Les rubriques « casse » et « indication » ajoutent des repères tirés de la feuille elle-même (casse du mot anglais et des lemmes du synset ; présence d'une indication jointe), sans lire les justifications."""
import json, collections, math, pathlib, importlib.util, re, sys

sys.dont_write_bytecode = True
O = pathlib.Path('/home/user/donnees/etudes/lexicalisation_fr_1412/qualification_couples')
spec = importlib.util.spec_from_file_location('est', O / 'scripts' / '04_estimateur.py'); est = importlib.util.module_from_spec(spec); spec.loader.exec_module(est)
A = {x['id']: x for x in json.load(open(O / 'campagne_p2b/reponses/p2b_A.json', encoding='utf-8'))}
B = {x['id']: x for x in json.load(open(O / 'campagne_p2b/reponses/p2b_B.json', encoding='utf-8'))}
FA = json.load(open(O / 'campagne_p2b/feuilles/p2b_A.json', encoding='utf-8')); FB = json.load(open(O / 'campagne_p2b/feuilles/p2b_B.json', encoding='utf-8'))
E = {e['id']: e for e in FA['elements']}
assert E == {e['id']: e for e in FB['elements']} and set(E) == set(A) == set(B)
ids = sorted(A); n = len(ids)
assert n == 613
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
assert (len(rep_diff), len(mot_diff), len(adj)) == (36, 27, 63)
mat = collections.Counter((A[i]['reponse'], B[i]['reponse']) for i in ids)
R = ['oui', 'non', 'indecidable']
nab = mat[('oui', 'non')]; nba = mat[('non', 'oui')]; m = nab + nba


def binom2(x, m):
    t = min(x, m - x); return min(1.0, 2 * sum(math.comb(m, j) for j in range(t + 1)) / 2 ** m)


p_sign = binom2(nab, m)
norm = lambda s: s.lower().replace('’', "'")
textes = {i: norm(A[i]['justification'] + ' ' + B[i]['justification']) for i in ids}

# ------------------------------------------------------------------ thèmes par marques (sous-chaînes de la justification, minuscules)
TH = collections.OrderedDict([
    ("indication jointe citée", ['indication']),
    ("le français a aussi le sens du synset (affirmé dans une justification)", ['désigne aussi', 'désigne bien', 'existe en français', 'existe aussi', 'abrège aussi', 'aussi un sens', 'sens français', 'sens du français', 'sens attesté', 'attesté en français', 'français a aussi', 'courant en français', 'sens courant', 'terme français']),
    ("deux lectures déclarées", ['deux lectures']),
    ("casse (majuscule, minuscule)", ['casse', 'majuscule', 'minuscule']),
    ("propre et figuré, sens étendu", ['propre et figuré', 'sens propre', 'figuré', 'figurée', 'étendu', 'par extension']),
    ("plus général, plus particulier, plus précis", ['plus particulier', 'cas particulier', 'plus général', 'plus précis', 'plus spécialisé']),
    ("action, agent, résultat, cause, effet", ['action', 'agent', 'résultat', 'cause', 'effet']),
    ("une relation est nommée (mot « relation »)", ['relation']),
    ("« sans relation nommable » ou « sans rapport »", ['relation nommable', 'sans relation', 'pas de relation', 'sans rapport', 'aucune relation', 'sans lien']),
    ("sens spécialisé, technique ou rare", ['spécialisé', 'technique', 'rare', 'domaine']),
])
MARQ = {t: {i: [x for x in ms if x in textes[i]] for i in ids if any(x in textes[i] for x in ms)} for t, ms in TH.items()}
DOUTE = {i for i in ids if 'doute' in textes[i]}
themes_de = collections.defaultdict(list)
for t, d in MARQ.items():
    for i in d:
        if i in set(adj):
            themes_de[i].append(t)
resid = [i for i in adj if i not in themes_de]


def fmt(i):
    e = E[i]; return '`%s` « %s » -> « %s »' % (i, e['mot'], e['traduction'])


def rb(i):
    return '%s / %s' % (A[i]['reponse'] + (' (%s)' % A[i]['motif'] if 'motif' in A[i] else ''), B[i]['reponse'] + (' (%s)' % B[i]['motif'] if 'motif' in B[i] else ''))


words = lambda D: [len(D[i]['justification'].split()) for i in ids]
dout = lambda D, S: sum('doute' in D[i]['justification'].lower() for i in S)
q, r = divmod(n, 5); tail = [q + 1 if j < r else q for j in range(5)]


def lots(F):
    o = [e['id'] for e in F['elements']]; res = []; k0 = 0
    for t in tail:
        res.append(sum(A[i]['reponse'] == B[i]['reponse'] and A[i].get('motif') == B[i].get('motif') for i in o[k0:k0 + t])); k0 += t
    return res


# ------------------------------------------------------------------ repères de la feuille : casse
def casse_cat(i):
    e = E[i]; w = e['traduction']; lem = e['sens_vise']['lemmes_en']
    if w in lem:
        return 'mot anglais identique à un lemme du synset, casse comprise'
    ci = [l for l in lem if l.lower() == w.lower()]
    if ci and w[:1].isupper():
        return 'casse inverse : mot anglais à majuscule initiale, lemme du synset en minuscules'
    if ci:
        return 'mot anglais en minuscules, lemme du synset à majuscule'
    return 'mot anglais absent des lemmes (hors casse) : forme plurielle, composée ou variante'


CC = collections.OrderedDict()
for i in ids:
    CC.setdefault(casse_cat(i), []).append(i)
ORDRE_CC = ['mot anglais identique à un lemme du synset, casse comprise', 'casse inverse : mot anglais à majuscule initiale, lemme du synset en minuscules', 'mot anglais en minuscules, lemme du synset à majuscule', 'mot anglais absent des lemmes (hors casse) : forme plurielle, composée ou variante']
assert set(CC) <= set(ORDRE_CC)
inv = CC.get(ORDRE_CC[1], [])
fr_maj = lambda i: E[i]['mot'][:1].isupper()
en_maj = lambda i: E[i]['traduction'][:1].isupper()


def ligne_repartition(S):
    """oui/oui, non/non, et chaque désaccord"""
    c = collections.Counter((A[i]['reponse'], B[i]['reponse']) for i in S)
    return c


# ------------------------------------------------------------------ repères de la feuille : indication
nind = lambda i: 0 if E[i]['indication_jointe_a_la_traduction'] == '(aucune)' else len(E[i]['indication_jointe_a_la_traduction'].split(' | '))
GI = collections.OrderedDict([('aucune indication', [i for i in ids if nind(i) == 0]), ('une indication', [i for i in ids if nind(i) == 1]), ('deux indications ou plus', [i for i in ids if nind(i) >= 2])])
assert sum(len(v) for v in GI.values()) == n

# ------------------------------------------------------------------ rédaction
L = []
w = L.append
w("# Accord des deux annotateurs sur la campagne P2b (descriptif, avant adjudication)\n")
w("Sources : `campagne_p2b/reponses/p2b_A.json` et `p2b_B.json` (613 réponses chacune, fusionnées par `scripts/24_lots_p2b.py` avec contrôles), feuilles `campagne_p2b/feuilles/p2b_A.json|md` et `p2b_B.json|md` pour les éléments. La clé `cle/` n'est pas ouverte : ce document ne parle ni de strate ni de source. **Ce document ne contient aucun taux d'erreur de K** : les étiquettes finales ne sont connues qu'après l'adjudication. Il ne doit pas être remis à l'adjudicateur. Aucune réponse n'est modifiée. Le regroupement par thème (§ 5) se fait par des marques mécaniques dans les justifications des deux annotateurs, sans juger qui a raison. Produit par `scripts/28_analyse_accord_p2b.py`.\n")
w("## 1. Accord global\n")
w("- Réponse identique : **%d sur %d** (%.1f %%, Wilson à 95 %% : %.1f à %.1f) ; κ de Cohen (`kappa` de `04_estimateur.py`, trois étiquettes oui / non / indecidable) **%.3f**." % (acc, n, 100 * acc / n, 100 * lo, 100 * hi, k))
w("- Réponses : A, %s ; B, %s." % (', '.join('%d %s' % (collections.Counter(rep(A))[x], x) for x in R), ', '.join('%d %s' % (collections.Counter(rep(B))[x], x) for x in R)))
w("- Désaccords de réponse : **%d**, dont %d (A oui, B non) et %d (A non, B oui) ; sur ces deux sens seulement (%d), test des signes bilatéral exact : p = %.2g. Restent %d désaccords qui mettent en jeu `indecidable` (voir § 4)." % (len(rep_diff), nab, nba, m, p_sign, len(rep_diff) - m))
cn = [i for i in ids if A[i]['reponse'] == B[i]['reponse'] == 'non']
w("- Motifs : sur %d « non » communs, **%d identiques** (%.1f %%) ; %d différents (voir § 3)." % (len(cn), len(cn) - len(mot_diff), 100 * (len(cn) - len(mot_diff)) / len(cn), len(mot_diff)))
w("- Éléments à adjudiquer : **%d** (%d réponses différentes + %d motifs différents), soit %.1f %% des 613 unités. Ni A ni B n'est identifié dans les fichiers remis à l'adjudicateur." % (len(adj), len(rep_diff), len(mot_diff), 100 * len(adj) / n))
w("- Justifications : A %.1f mots en moyenne (maximum %d), B %.1f (maximum %d) ; %d justifications de A et %d de B dépassent 30 mots. « doute » figure dans %d justifications de A (%.1f %%) et %d de B (%.1f %%) ; parmi les %d éléments à adjudiquer, %d (A) et %d (B) ; hors de ces %d éléments, %d (A) et %d (B) sur %d." % (
    sum(words(A)) / n, max(words(A)), sum(words(B)) / n, max(words(B)), sum(x > 30 for x in words(A)), sum(x > 30 for x in words(B)),
    dout(A, ids), 100 * dout(A, ids) / n, dout(B, ids), 100 * dout(B, ids) / n, len(adj), dout(A, adj), dout(B, adj), len(adj),
    dout(A, ids) - dout(A, adj), dout(B, ids) - dout(B, adj), n - len(adj)))
w("- Concordance complète (même réponse et même motif) par lot de la feuille (lots de %s) : ordre A, %s ; ordre B, %s. Les deux ordres couvrent les mêmes éléments dans des lots différents." % (', '.join(map(str, tail)), ', '.join(map(str, lots(FA))), ', '.join(map(str, lots(FB)))))
w("\n## 2. Matrice des réponses (lignes : A ; colonnes : B)\n")
w("| A \\ B | oui | non | indecidable | total A |\n|---|---:|---:|---:|---:|")
for a in R:
    w("| %s | %d | %d | %d | %d |" % (a, mat[(a, 'oui')], mat[(a, 'non')], mat[(a, 'indecidable')], sum(mat[(a, b)] for b in R)))
w("| total B | %d | %d | %d | %d |" % (tuple(sum(mat[(a, b)] for a in R) for b in R) + (n,)))
w("\nDiagonale : %d + %d + %d = %d. Hors diagonale : %d." % (mat[('oui', 'oui')], mat[('non', 'non')], mat[('indecidable', 'indecidable')], acc, n - acc))
w("\n## 3. Motifs\n")
MA = collections.Counter(A[i]['motif'] for i in ids if A[i]['reponse'] == 'non'); MB = collections.Counter(B[i]['motif'] for i in ids if B[i]['reponse'] == 'non')
codes = list(FA['motifs_si_non'])
w("- Motifs employés (A / B) : " + ' ; '.join('`%s` %d / %d' % (c, MA[c], MB[c]) for c in codes) + ".")
w("- Sur les %d « non » communs : " % len(cn) + ' ; '.join('`%s` %d' % (c, v) for c, v in collections.Counter(A[i]['motif'] for i in cn if A[i]['motif'] == B[i]['motif']).most_common()) + " (motifs identiques).")
pm = collections.Counter((A[i]['motif'], B[i]['motif']) for i in mot_diff)
w("- Motifs différents (%d, A contre B) : " % len(mot_diff) + ' ; '.join('A `%s` contre B `%s` : %d' % (a, b, v) for (a, b), v in pm.most_common()) + ".")
un = collections.Counter()
for i in rep_diff:
    if A[i]['reponse'] == 'non' and B[i]['reponse'] != 'non': un[('A', A[i]['motif'])] += 1
    if B[i]['reponse'] == 'non' and A[i]['reponse'] != 'non': un[('B', B[i]['motif'])] += 1
w("- Quand un seul des deux dit « non » (%d éléments), le motif donné est : " % sum(un.values()) + ' ; '.join('%s `%s` %d' % (an, mo, v) for (an, mo), v in sorted(un.items(), key=lambda kv: (kv[0][0], -kv[1]))) + ".")
frontiere = sum(1 for i in adj if 'non' in (A[i]['reponse'], B[i]['reponse']) and {A[i].get('motif'), B[i].get('motif')} >= {'sens_voisin', 'autre_sens_du_mot_anglais'})
w("- Frontière `sens_voisin` / `autre_sens_du_mot_anglais` : sur les %d éléments à adjudiquer, %d ont un `non` de chaque côté avec ces deux motifs (A `sens_voisin` contre B `autre_sens_du_mot_anglais` : %d ; l'inverse : %d)." % (
    len(adj), sum(v for (a, b), v in pm.items() if {a, b} == {'sens_voisin', 'autre_sens_du_mot_anglais'}), pm[('sens_voisin', 'autre_sens_du_mot_anglais')], pm[('autre_sens_du_mot_anglais', 'sens_voisin')]))
w("\n## 4. Indécidables\n")
ia = [i for i in ids if A[i]['reponse'] == 'indecidable']; ib = [i for i in ids if B[i]['reponse'] == 'indecidable']
w("- A : %d ; B : %d ; **les deux** : %d." % (len(ia), len(ib), len(set(ia) & set(ib))))
w("- Un seul des deux : %d élément(s) (désaccords), listé(s) au § 9 ; avec `oui` %d, avec `non` %d." % (len(set(ia) ^ set(ib)), mat[('oui', 'indecidable')] + mat[('indecidable', 'oui')], mat[('non', 'indecidable')] + mat[('indecidable', 'non')]))
for i in sorted(set(ia) | set(ib)):
    w("  - %s ; A / B : %s ; A : « %s » ; B : « %s »." % (fmt(i), rb(i), A[i]['justification'], B[i]['justification']))
w("\n## 5. Désaccords par thème (marques mécaniques dans les justifications)\n")
w("Chaque thème est une **liste fixe de marques** (sous-chaînes en minuscules, apostrophes normalisées) cherchées dans les justifications de A et de B ; un élément est rangé dans **tous** les thèmes dont une marque figure dans l'une des deux justifications (un élément peut figurer dans plusieurs thèmes ; les effectifs ne s'additionnent donc pas). Les marques ont été choisies après une première lecture des justifications des 63 éléments, puis appliquées mécaniquement aux 613 : elles sont données pour qu'on puisse les contester ; une marque courte (« action », « cause », « rare », « agent », « relation ») peut aussi apparaître hors du sens visé, **les effectifs sont des bornes hautes de repérage, non des jugements**. Aucun jugement sur la justesse d'un avis. Les éléments sont désignés par l'identifiant de la feuille P2b.\n")
w("| thème | éléments à adjudiquer | dont réponses différentes | dont motifs différents | sur les 613 : éléments repérés | dont à adjudiquer (%) |\n|---|---:|---:|---:|---:|---:|")
for t, d in MARQ.items():
    s = [i for i in d if i in set(adj)]
    w("| %s | %d | %d | %d | %d | %.1f |" % (t, len(s), sum(i in rep_diff for i in s), sum(i in mot_diff for i in s), len(d), 100 * len(s) / len(d) if d else 0))
w("| reste : aucun des thèmes ci-dessus | %d | %d | %d | | |" % (len(resid), sum(i in rep_diff for i in resid), sum(i in mot_diff for i in resid)))
w("| *pour mémoire* : « doute » dans une justification | %d | %d | %d | %d | %.1f |" % (len(DOUTE & set(adj)), len(DOUTE & set(rep_diff)), len(DOUTE & set(mot_diff)), len(DOUTE), 100 * len(DOUTE & set(adj)) / len(DOUTE)))
w("\nÉléments rangés dans au moins un thème : %d ; dans plusieurs : %d ; dans aucun (reste) : %d ; total %d.\n" % (len(themes_de), sum(len(v) > 1 for v in themes_de.values()), len(resid), len(adj)))
for t, d in MARQ.items():
    s = [i for i in d if i in set(adj)]
    w("**%s** (%d)\n" % (t, len(s)))
    for i in sorted(s, key=lambda i: E[i]['mot'].lower()):
        w("- %s ; A / B : %s ; marques : %s." % (fmt(i), rb(i), ', '.join('« %s »' % x for x in d[i])))
    w("")
w("**reste : aucun des thèmes ci-dessus** (%d)\n" % len(resid))
for i in sorted(resid, key=lambda i: E[i]['mot'].lower()):
    w("- %s ; A / B : %s." % (fmt(i), rb(i)))
w("\n## 6. Casse (repère tiré de la feuille, indépendant des justifications)\n")
w("Pour chaque élément, on compare le **mot anglais** de la traduction aux **lemmes anglais du synset visé**, casse comprise. **Casse inverse** : le mot anglais commence par une majuscule alors que le lemme du synset qui lui correspond est en minuscules (par exemple « Pride » face au synset « pride »). Le repère ne dit pas quelle réponse est juste.\n")
w("| catégorie | éléments | concordance complète | oui / oui | non / non (même motif) | désaccords de réponse | motifs différents | dont à adjudiquer (%) |\n|---|---:|---:|---:|---:|---:|---:|---:|")
for c in ORDRE_CC:
    S = CC.get(c, [])
    if not S: continue
    cc = ligne_repartition(S)
    w("| %s | %d | %d | %d | %d | %d | %d | %.1f |" % (c, len(S), sum(i not in set(adj) for i in S), cc[('oui', 'oui')], sum(i in cn and i not in set(mot_diff) for i in S), sum(i in rep_diff for i in S), sum(i in mot_diff for i in S), 100 * sum(i in set(adj) for i in S) / len(S)))
w("\nCasse inverse (%d éléments) : réponses (A / B) : %s." % (len(inv), ' ; '.join('%s %d' % ('/'.join(kv[0]), kv[1]) for kv in sorted(ligne_repartition(inv).items(), key=lambda kv: -kv[1]))))
w("Parmi eux, à adjudiquer : %d. Mot français à majuscule : %d ; mot français en minuscules : %d (le mot anglais est à majuscule dans tous les cas)." % (sum(i in set(adj) for i in inv), sum(fr_maj(i) for i in inv), sum(not fr_maj(i) for i in inv)))
w("\n| élément | mot français : majuscule ? | A / B | à adjudiquer |\n|---|---|---|---|")
for i in sorted(inv, key=lambda i: E[i]['mot'].lower()):
    w("| %s | %s | %s | %s |" % (fmt(i), 'oui' if fr_maj(i) else 'non', rb(i), 'oui' if i in set(adj) else 'non'))
mc = [i for i in ids if 'casse' in textes[i] or 'majuscule' in textes[i] or 'minuscule' in textes[i]]
w("\nRepère croisé : des %d éléments dont une justification parle de casse, de majuscule ou de minuscule, %d sont à adjudiquer et %d concordent ; %d d'entre eux sont dans la catégorie « casse inverse » ci-dessus." % (len(mc), sum(i in set(adj) for i in mc), sum(i not in set(adj) for i in mc), len(set(mc) & set(inv))))
w("Casse inverse sans désaccord (même réponse et même motif) : %s." % (', '.join('`%s` (%s)' % (i, rb(i)) for i in inv if i not in set(adj)) if any(i not in set(adj) for i in inv) else 'pour aucun élément'))
w("\n## 7. Indication jointe contre synset (repère tiré de la feuille)\n")
w("L'indication jointe accompagne la traduction ; elle peut viser un autre sens du mot français que le synset visé. Le repère ci-dessous est la seule présence d'une indication (colonne de la feuille) ; la mention « indication » dans une justification est comptée au § 5 (thème « indication jointe citée »).\n")
w("| groupe | éléments | à adjudiquer | % | réponse oui de A (%) | réponse oui de B (%) |\n|---|---:|---:|---:|---:|---:|")
for g, S in GI.items():
    w("| %s | %d | %d | %.1f | %.1f | %.1f |" % (g, len(S), sum(i in set(adj) for i in S), 100 * sum(i in set(adj) for i in S) / len(S), 100 * sum(A[i]['reponse'] == 'oui' for i in S) / len(S), 100 * sum(B[i]['reponse'] == 'oui' for i in S) / len(S)))
ind_cit = MARQ["indication jointe citée"]
w("\nJustifications qui citent l'indication (marque « indication ») : %d éléments sur 613, dont %d à adjudiquer ; parmi ceux-là, A / B : %s." % (len(ind_cit), sum(i in set(adj) for i in ind_cit), ' ; '.join('%s %d' % ('/'.join(kv[0]), kv[1]) for kv in sorted(ligne_repartition(list(ind_cit)).items(), key=lambda kv: -kv[1]))))
w("Parmi les %d éléments à adjudiquer qui citent l'indication : %s." % (sum(i in set(adj) for i in ind_cit), ', '.join(fmt(i) for i in sorted((i for i in ind_cit if i in set(adj)), key=lambda i: E[i]['mot'].lower()))))
w("\n## 8. Propre et figuré (marques dans les justifications)\n")
pf = MARQ["propre et figuré, sens étendu"]
S = list(pf)
w("Marques : %s. Sur les 613 éléments, %d ont une justification qui en contient une ; %d sont à adjudiquer (%.1f %%) ; hors de ce thème, %d sur %d (%.1f %%) sont à adjudiquer." % (
    ', '.join('« %s »' % x for x in TH["propre et figuré, sens étendu"]), len(S), sum(i in set(adj) for i in S), 100 * sum(i in set(adj) for i in S) / len(S),
    len(adj) - sum(i in set(adj) for i in S), n - len(S), 100 * (len(adj) - sum(i in set(adj) for i in S)) / (n - len(S))))
w("Parmi les %d éléments repérés : A / B : %s." % (len(S), ' ; '.join('%s %d' % ('/'.join(kv[0]), kv[1]) for kv in sorted(ligne_repartition(S).items(), key=lambda kv: -kv[1]))))
w("Éléments repérés et à adjudiquer :")
for i in sorted((i for i in S if i in set(adj)), key=lambda i: E[i]['mot'].lower()):
    w("- %s ; A / B : %s ; marques : %s." % (fmt(i), rb(i), ', '.join('« %s »' % x for x in pf[i])))
w("\n## 9. Les %d éléments (réponses de A et de B ; thèmes)\n" % len(adj))
w("| élément | A / B | thèmes |\n|---|---|---|")
for i in sorted(adj, key=lambda i: E[i]['mot'].lower()):
    w("| %s | %s | %s |" % (fmt(i), rb(i), ' ; '.join(themes_de[i]) if i in themes_de else 'reste'))
w("\n## 10. Limites\n")
w("- Aucun incident d'isolation déclaré n'est consigné dans les fichiers lus ; s'il y en a, l'orchestrateur les ajoute.\n- Le κ dépend de la prévalence de `oui` (%.1f %% des réponses de A, %.1f %% de celles de B) : il n'est pas comparable à celui de P1 ou de P2a sans précaution. Le désaccord de réponse est très asymétrique (%d fois A `oui` et B `non`, %d fois l'inverse) : c'est un fait de mesure, qui ne dit pas laquelle des deux réponses est la bonne.\n- Les thèmes sont des marques de surface : une justification peut parler de casse sans que la casse fasse le désaccord, ou ne pas employer le mot. D'autres lectures sont possibles ; les marques sont données pour qu'on puisse les contester. Rien ici ne dit la justesse des réponses.\n- Le repère « casse inverse » compare des chaînes de caractères (mot anglais, lemmes du synset) ; il ne tient compte ni des lemmes qui diffèrent par la forme, ni de la casse du mot français." % (100 * collections.Counter(rep(A))['oui'] / n, 100 * collections.Counter(rep(B))['oui'] / n, nab, nba))
(O / 'campagne_p2b' / 'ANALYSE_ACCORD_P2B.md').write_text(re.sub(r'(?<=\d)\.(?=\d)', ',', '\n'.join(L) + '\n'), encoding='utf-8')
print(k, acc, len(adj), len(resid), len(themes_de), {t: len([i for i in d if i in set(adj)]) for t, d in MARQ.items()}, {c: len(v) for c, v in CC.items()})
