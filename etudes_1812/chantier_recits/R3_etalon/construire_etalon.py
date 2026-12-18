#!/usr/bin/env python3
"""Construit etalon_adjuge.jsonl à partir de donnees_etalon.py (règle : REGLE_ETALON.md).
Entrées : copie locale d'Iconclass ; étalons C et D (pour l'origine des entrées seulement)."""
import json, sys, os
ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
from ic import EN, FR, NOT, PAR, anc
import donnees_etalon as d

ERR = {'IT': 'identification_par_titre', 'TT': 'transfert_titre_vers_figure', 'TR': 'transfert_recit_vers_figure',
       'AP': 'accomplissement_presume', 'LL': 'lecture_litterale', 'AU': 'autre'}
CERT = {'h': 'haute', 'm': 'moyenne', 'b': 'basse'}
RANG = {'t': 'theme', 'm': 'motif'}
RANGC = {'haute': 3, 'moyenne': 2, 'basse': 1}

# Ancêtres qui ne généralisent pas la notation de base (règle E3) : ils ne sont pas dans la fermeture.
ANC_EXCLUS_PREFIXE = {  # base (ou préfixe de base) -> ancêtres exclus
    '31EE': {'31E2', '31E'},                 # les variantes EE disent « mort incertaine » : ni « causes de la mort » ni « mort »
    '42A211': {'42A21'},                     # « chambre de l'accouchée » non décrite
    '44B1212': {'44B121', '44B12'},          # trône : ni audience ni acte officiel décrits
    '44G3129': {'44G31', '44G3', '44G'},     # enchaîné « hors prison », par des marins : ni prison ni droit pénal
    '44G321(CROSS)': {'44G32'},              # l'instrument n'implique pas le bourreau
    '46C13142': {'46C131', '46C13', '46C1', '46C'},  # âne à l'étable ou attelé : ni monture ni transport par terre
    '46C2922': {'46C292', '46C29'},          # radeau : ni naufragé ni accident décrits
    '46E221': {'46E2'},                      # lettre tenue : service postal non décrit
    '47I21111': {'47I2111', '47I2', '47I'},  # bœuf : ni taureau, ni élevage, ni agriculture
    '47I2131': {'47I2', '47I'},
    '47I2133': {'47I2', '47I'},
    '31A51452': {'31A514', '31A51', '31A5', '31A'},  # vase fermé : aucun usage de toilette
    '31A54611': {'31A5461', '31A546', '31A54', '31A5', '31A'},  # bulle de savon posée : ni savon ni bain
    '31A56': {'31A5', '31A'},                # domestique : la rubrique parente (hygiène) n'est pas impliquée
    '31A211': {'31A'},                       # crâne-objet : pas de figure humaine
    '25H112': {'25H11', '25H1'},             # roches : ni montagne ni zone tempérée
    '25H119': {'25H11', '25H1'},             # grotte : idem
    '25H1121': {'25H112', '25H1'},           # sommet : la rubrique parente « roches » n'est pas impliquée
    '25H113': {'25H1'},
    '25H23': {'25H2'},                       # mer : « zone tempérée » non dite
    '25K16': {'25K1', '25K'},                # désert : zone climatique non dite
    '33B14': {'33B1'},                       # menace : pas de querelle
    '45C1': {'45C'},                         # armes : le caractère militaire n'est pas dit
    '49D53': {'49D'},                        # compter des pièces : pas les mathématiques
    '49M32': {'49M3', '49M'},                # livre : imprimé non dit
}

def exclus(base):
    s = set()
    for p, e in ANC_EXCLUS_PREFIXE.items():
        if base.startswith(p):
            s |= e
    return s

def fermeture(base):
    ex = exclus(base)
    out = []
    for a in anc(base):
        if len(a) < 3 or '(...)' in a:
            continue
        if a in ex:
            continue
        out.append(a)
    return out

def lab(c):
    return EN.get(c, ''), FR.get(c, '')

def charge(p):
    return {json.loads(l)['cas']: json.loads(l) for l in open(p, encoding='utf8')}

C = charge('/home/user/scratch/semantic-annotator_recits_etalon_C/etalon.jsonl')
D = charge('/home/user/scratch/semantic-annotator_recits_etalon_D/etalon.jsonl')

def ensemble(E, cas, cat):
    return {e['notation'] for e in E[cas][cat]}

def origine(cas, cat, n):
    c = n in ensemble(C, cas, cat); dd = n in ensemble(D, cas, cat)
    o = 'C+D' if (c and dd) else 'C' if c else 'D' if dd else 'auditeur'
    autres = []
    for nom, E in (('C', C), ('D', D)):
        for k in ('codes_figure', 'codes_sujet', 'codes_interdits_figure'):
            if k != cat and n in ensemble(E, cas, k) and not (cat == 'codes_interdits_figure' and k == 'codes_sujet') \
                    and not (cat == 'codes_sujet' and k == 'codes_interdits_figure'):
                autres.append(f'{nom}:{k}')
    return o, autres

def construit():
    lignes = []
    for cas in sorted(d.CAS):
        v = d.CAS[cas]
        fig = []
        for n, r, c, j in v['F']:
            o, a = origine(cas, 'codes_figure', n)
            e = dict(notation=n, rang=RANG[r], certitude=CERT[c], origine=o, justification=j, libelle_en=lab(n)[0])
            if a: e['ailleurs_chez'] = a
            fig.append(e)
        # fermeture : ancêtres impliqués, avec la meilleure certitude des bases qui les impliquent
        ferm = {}
        for e in fig:
            for a in fermeture(e['notation']):
                if a in {x['notation'] for x in fig}:
                    continue
                f = ferm.setdefault(a, dict(notation=a, implique_par=[], certitude='basse', libelle_en=lab(a)[0]))
                f['implique_par'].append(e['notation'])
                if RANGC[e['certitude']] > RANGC[f['certitude']]:
                    f['certitude'] = e['certitude']
        suj = []
        for n, c, j in v['S']:
            o, a = origine(cas, 'codes_sujet', n)
            e = dict(notation=n, certitude=CERT[c], origine=o, justification=j, libelle_en=lab(n)[0])
            if a: e['ailleurs_chez'] = a
            suj.append(e)
        fs = {}
        for e in suj:
            for a in fermeture(e['notation']):
                if a in {x['notation'] for x in suj}:
                    continue
                f = fs.setdefault(a, dict(notation=a, implique_par=[], certitude='basse', libelle_en=lab(a)[0]))
                f['implique_par'].append(e['notation'])
                if RANGC[e['certitude']] > RANGC[f['certitude']]:
                    f['certitude'] = e['certitude']
        inter = []
        for t in v['I']:
            n, er, c, j = t[:4]
            portee = t[4] if len(t) > 4 else 'descendants'
            o, a = origine(cas, 'codes_interdits_figure', n)
            e = dict(notation=n, erreur=ERR[er], certitude=CERT[c], portee=portee, origine=o, justification=j,
                     libelle_en=lab(n)[0])
            if a: e['ailleurs_chez'] = a
            inter.append(e)
        # propositions de C ou D non retenues (entrées de base seulement : les ancêtres déclarés sont exclus)
        nr = []
        for nom, E in (('C', C), ('D', D)):
            for k, mine in (('codes_figure', fig), ('codes_sujet', suj), ('codes_interdits_figure', inter)):
                retenus = {x['notation'] for x in mine}
                if k == 'codes_figure':
                    retenus |= set(ferm)
                if k == 'codes_sujet':
                    retenus |= set(fs)
                for x in E[cas][k]:
                    if x.get('justification', '').startswith('ancêtre'):
                        continue
                    if x['notation'] not in retenus:
                        nr.append(f"{nom}:{k}:{x['notation']}")
        lignes.append(dict(cas=cas, langues=['fr', 'en'], codes_figure=fig, codes_figure_fermeture=sorted(ferm.values(), key=lambda z: z['notation']),
                           codes_sujet=suj, codes_sujet_fermeture=sorted(fs.values(), key=lambda z: z['notation']), codes_interdits_figure=inter, remarque=v.get('R', ''),
                           propositions_non_retenues=nr))
    return lignes

if __name__ == '__main__':
    L = construit()
    with open(os.path.join(ICI, 'etalon_adjuge.jsonl'), 'w', encoding='utf8') as f:
        for l in L:
            f.write(json.dumps(l, ensure_ascii=False) + '\n')
    print('cas', len(L), 'figure', sum(len(l['codes_figure']) for l in L), 'fermeture', sum(len(l['codes_figure_fermeture']) for l in L),
          'sujet', sum(len(l['codes_sujet']) for l in L), 'interdits', sum(len(l['codes_interdits_figure']) for l in L))
