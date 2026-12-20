"""Tests de normaliser_couples.py (campagne c5 du 19/12).
    cd etats && python3 -m pytest -q tests/test_normalisation.py
1. s1_b2 et le nombre d'hypothèses reproduisent 01_population.py (baseline du 14/12) sur un petit cas construit à la main.
2. Les comptes par texte de couples.jsonl de E0 concordent avec ceux de codage_preuves.jsonl (E0 doit avoir été rejoué)."""
import json, os, sys, subprocess, tempfile, unittest, collections, pathlib
ICI = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ICI / 'scripts_communs'))
import normaliser_couples as nc
POP = '/home/user/donnees/campagnes_1912/sources_1412/bancs_phase1/v3/precision_codage_libre/scripts/01_population.py'

def cle(i, w, t, alts):
    return {'id': i, 'lt': 'fr', 'lq': 'fr', 'cat': 'n', 'w': w, 't': t, 'alts': alts}
def alt(s0, ch, hf=(), extra='suppose'):
    return {'s0': s0, 'kind': 'couverture', 'ch': ch, 'nh': len(hf), 'hf': list(hf), 'extra': extra}
def appui(o, c, s0):
    return {'o': o, 'c': c, 'k': 'c', 's0': s0}

def petit_cas():
    # clés : 0 (mot = type, un seul nœud : S1), 1 (mot = type, inclusion : S2), 2 (mot différent du type : S2), 3 (mot = type, deux sens à faits communs)
    alts = [cle(0, 'lion', 'lion', [alt('s1', ['s1'], ['f1'])]),
            cle(1, 'chat', 'chat', [alt('s2', ['s2', 'p'], ['f2', 'f3'], 'inventorie')]),
            cle(2, 'ange', 'chute', [alt('s3', ['s3'], [], 'suppose')]),
            cle(3, 'arbre', 'arbre', [alt('s4', ['s4'], ['f1', 'f4']), alt('s5', ['s5'], ['f4'], 'inventorie')])]
    def code(n, *preuves):
        return {'n': n, 'ps': [{'j': list(p), 'n': [], 'sk': [], 'x': 0} for p in preuves]}
    codes = [code('A', [appui('o1', 0, 's1')]),                                    # S1, H = 1 fait + 1 lecture = 2
             code('B', [appui('o1', 1, 's2')]),                                    # S2 (inclusion), H = 2 faits + 1 inventorié = 3
             code('C', [appui('o2', 2, 's3')], [appui('o1', 0, 's1')]),            # une preuve S2, une preuve S1 : S1 (any) ; H min = min(1, 2) = 1
             code('D', []),                                                        # aucune preuve lexicale : S1 par vacuité (all([]))
             code('E', [appui('o1', 3, 's4'), appui('o2', 0, 's1')], [appui('o3', 3, 's5')])]   # H1 = faits {f1,f4} + lectures 2 = 4 ; H2 = f4 + inv 1 = 2 ; min 2
    lignes = [{'k': 2, 'g': 'positif', 'langue': 'fr', 'notation': '11H', 'v': {'statut': 'absent', 'comptes': {'conditionnel': len(codes)}},
               'conditionnels': codes, 'etablis': []},
              {'k': 2, 'g': 'negatif', 'langue': 'fr', 'notation': '11H', 'v': {'statut': 'interrompu', 'interruption': 'mur', 'phase': 'codage', 'temps': 301.0},
               'conditionnels': [], 'etablis': []}]
    return alts, lignes

class TestS1B2(unittest.TestCase):
    def test_reproduit_01_population(self):
        alts, lignes = petit_cas()
        with tempfile.TemporaryDirectory() as t:
            t = pathlib.Path(t)
            (t / 'rejeu').mkdir()
            with open(t / 'rejeu/alternatives.jsonl', 'w') as f:
                for a in alts: f.write(json.dumps(a) + '\n')
            with open(t / 'rejeu/codage_preuves.jsonl', 'w') as f:
                for l in lignes: f.write(json.dumps(l) + '\n')
            stock = [{'k': 2, 'langue': 'fr', 'positif': {'statut': 'absent', 'comptes': {'conditionnel': 5}},
                      'negatif': {'statut': 'interrompu'}, 'indetermine': {'statut': 'absent', 'comptes': {}}}]
            textes = [{'k': 2, 'langue': 'fr', 'positif': 'x', 'negatif': 'y', 'indetermine': 'z'}]
            json.dump(stock, open(t / 'stock.json', 'w')); json.dump(textes, open(t / 'textes.json', 'w'))
            src = open(POP, encoding='utf-8').read()
            src = src.replace("'/home/user/donnees/bancs_phase1/v3/mesure_noyau04_6f09031/selectivite/codage_c5_iconclass_pas1.json'", repr(str(t / 'stock.json')))
            src = src.replace("BASE + 'mesure_noyau04_6f09031/selectivite/codage_c5_iconclass_pas1.json'", repr(str(t / 'stock.json')))
            src = src.replace("REJEU = '/home/user/donnees/bancs_phase1/v3/precision_codage_libre/rejeu_6c9eadb/'", "REJEU = %r" % (str(t / 'rejeu') + '/'))
            src = src.replace("TEXTES = '/home/user/donnees/vertical/textes.json'", "TEXTES = %r" % str(t / 'textes.json'))
            assert str(t) in src, 'les chemins de 01_population.py n ont pas ete remplaces'
            (t / 'pop.py').write_text(src, encoding='utf-8')
            r = subprocess.run([sys.executable, '-I', str(t / 'pop.py'), str(t / 'sortie')], capture_output=True, text=True)
            self.assertEqual(r.returncode, 0, r.stderr)
            ref = {l['notation']: l for l in map(json.loads, open(t / 'sortie/population.jsonl'))}
            # notre normalisation, sur les mêmes fichiers
            for nom in ('alternatives.jsonl', 'codage_preuves.jsonl'):
                os.replace(t / 'rejeu' / nom, t / nom)
            couples, candidats, exclus, resume = nc.normaliser(str(t))
            mine = {c['notation']: c for c in couples}
        self.assertEqual(sorted(ref), sorted(mine))
        self.assertEqual(sorted(ref), ['A', 'B', 'C', 'D', 'E'])
        for n in ref:
            self.assertEqual(ref[n]['strate'] == 'S1', mine[n]['s1_b2'], n)
            self.assertEqual(ref[n]['nb_hypotheses'], mine[n]['nombre_hypotheses'], n)
            self.assertEqual(ref[n]['nb_preuves'], mine[n]['nombre_preuves'], n)
        self.assertEqual({n: mine[n]['s1_b2'] for n in mine}, {'A': True, 'B': False, 'C': True, 'D': True, 'E': True})
        self.assertEqual({n: mine[n]['nombre_hypotheses'] for n in mine}, {'A': 2, 'B': 3, 'C': 1, 'D': 0, 'E': 2})
        self.assertEqual(len(exclus), 1)   # le texte négatif interrompu est exclu et compté

class TestComptesE0(unittest.TestCase):
    def test_couples_e0_et_codage_preuves_concordent(self):
        dossier = ICI / 'E0'
        couples = [json.loads(l) for l in open(dossier / 'couples.jsonl', encoding='utf-8')]
        par_texte = collections.Counter((c['langue'], c['type_de_texte'], c['fiche']) for c in couples if c['statut'] == 'conditionnel')
        self.assertEqual(len(couples), len({(c['langue'], c['type_de_texte'], c['fiche'], c['notation']) for c in couples}), 'couple en double')
        n_textes = 0
        for l in open(dossier / 'codage_preuves.jsonl', encoding='utf-8'):
            d = json.loads(l); n_textes += 1
            k = (d['langue'], d['g'], d['k'])
            if d['v']['statut'] in ('interrompu', 'erreur'):
                self.assertEqual(par_texte.get(k, 0), 0, k)
            else:
                self.assertEqual(par_texte.get(k, 0), len(d['conditionnels']), k)
                self.assertEqual(len(d['conditionnels']), d['v']['comptes'].get('conditionnel', 0), k)
        self.assertEqual(n_textes, 400)

if __name__ == '__main__':
    unittest.main()
