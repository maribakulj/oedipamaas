# Statistiques de structure de WordNet 3.0 utiles à la spécification O3 (lecture seule).
# Usage : python3 -I wn_stats.py /home/user/donnees/WordNet-3.0/dict
import sys, os, collections, json
d = sys.argv[1]
POS = {'noun': 'n', 'verb': 'v', 'adj': 'a', 'adv': 'r'}
out = {}
for fname, p in POS.items():
    syn_lemmas = {}          # offset -> [lemmes exacts]
    with open(os.path.join(d, 'data.' + fname), encoding='latin-1') as f:
        for line in f:
            if line.startswith('  '):
                continue
            parts = line.split(' ')
            off = parts[0]; wcnt = int(parts[3], 16)
            lem = []
            for i in range(wcnt):
                w = parts[4 + 2 * i]
                if p == 'a' and w.endswith(')') and '(' in w:
                    w = w[:w.rindex('(')]
                lem.append(w)
            syn_lemmas[off] = lem
    # lemme exact -> synsets ; lemme replié (minuscules, '_' -> ' ') -> synsets, formes exactes
    exact = collections.defaultdict(set)
    folded = collections.defaultdict(set)
    folded_forms = collections.defaultdict(set)
    for off, lem in syn_lemmas.items():
        for w in lem:
            exact[w].add(off)
            k = w.lower()
            folded[k].add(off)
            folded_forms[k].add(w)
    nsyn = len(syn_lemmas)
    multi = sum(1 for l in syn_lemmas.values() if len(l) >= 2)
    mono_exact = sum(1 for s in exact.values() if len(s) == 1)
    mono_fold = sum(1 for s in folded.values() if len(s) == 1)
    # clés repliées dont les formes exactes diffèrent (collision de casse)
    coll = [k for k, fs in folded_forms.items() if len(fs) > 1]
    # parmi elles : l'effet du repli sur le nombre de synsets
    gain = [(len(folded[k]), max(len(exact[w]) for w in folded_forms[k])) for k in coll]
    # lemmes repliés monosémiques exacts mais polysémiques repliés
    mono_exact_poly_fold = sum(1 for k, fs in folded_forms.items()
                               if len(folded[k]) > 1 and any(len(exact[w]) == 1 for w in fs))
    mean = lambda xs: sum(xs) / len(xs) if xs else 0
    out[p] = dict(synsets=nsyn, synsets_ge2_lemmes=multi, part_synsets_ge2=round(multi / nsyn, 3),
                  lemmes_exacts=len(exact), lemmes_repliés=len(folded),
                  part_monosemiques_exacts=round(mono_exact / len(exact), 3),
                  part_monosemiques_repliés=round(mono_fold / len(folded), 3),
                  cles_repliees_a_casses_multiples=len(coll),
                  synsets_moyens_par_cle_repliee_polysemique=round(mean([len(s) for s in folded.values() if len(s) > 1]), 2),
                  cles_monosemiques_exactes_mais_polysemiques_repliees=mono_exact_poly_fold)
json.dump(out, sys.stdout, ensure_ascii=False, indent=1)
