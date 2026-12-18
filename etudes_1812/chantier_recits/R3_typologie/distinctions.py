#!/usr/bin/env python3
"""D1–D6 : pour chaque assertion de référence des lignes de développement, cherche sa contrepartie dans les graphes du
moteur (C1, C2, C3, C4 ; M0), lue par le lecteur du moteur lui-même (travail/assertions_lues.txt, contenu sans le cadre
méta), et range l'assertion en :
  exprimee_compatible   contrepartie trouvée, portée et modalité conformes au niveau
  exprimee_contraire    contrepartie trouvée avec une portée/modalité contraire au niveau (ou une valeur contraire)
  sans_expression       aucun atome du moteur ne peut l'exprimer (niveau sans représentation), ou rien trouvé
Appariement (heuristique, déclarée) : un événement de même lemme dont au moins un participant (rôle agent/patient/…)
s'apparie par lemme ou par nom ; sinon une propriété de même lemme sur une entité appariée ; sinon toutes les entités
de contenu appariées. Écrit distinctions.jsonl et imprime les comptes.
"""
import sys, json, re, unicodedata, collections
sys.path.insert(0, '/home/user/scratch/formal-architect_recits_typologie')
from lib_trace import *

META = set('récit référence reference story image titre title sujet subject œuvre oeuvre work tableau painting scène scene épisode episode '
           'texte text version source variante variant convention lettre letter auteur passage verset verse chapitre chapter livre book '
           'description gn gen mt lc jn luke john matthew genèse genesis plutarque plutarch ovide ovid'.split())

def norm(s):
    s = unicodedata.normalize('NFD', str(s).lower()); s = ''.join(c for c in s if unicodedata.category(c) != 'Mn')
    return s.replace('œ', 'oe').replace('æ', 'ae')

def lire_assertions():
    out = {}; cur = None; facts = []
    for l in open(OUT + '/travail/assertions_lues.txt', encoding='utf-8'):
        if l.startswith('=== '):
            if cur: out[cur] = facts
            cur = l[4:].split(' (fin du titre')[0]; facts = []
        elif l.startswith('  ') and cur:
            try: facts.append(parse(l.strip()))
            except Exception: pass
    if cur: out[cur] = facts
    return out

class Vue:
    def __init__(self, facts):
        self.ent = {}; self.ev = {}; self.nom = {}; self.q = collections.defaultdict(dict); self.role = []; self.prop = []
        for f in facts:
            a = [atom(x) for x in f.a]
            if f.f == 'entite': self.ent[a[0]] = norm(a[1])
            elif f.f == 'evenement': self.ev[a[0]] = norm(a[1])
            elif f.f == 'nom': self.nom.setdefault(a[1], []).append(norm(a[2]))
            elif f.f == 'role': self.role.append((a[0], a[1], a[2]))
            elif f.f == 'propriete': self.prop.append((a[1], norm(a[2])))
            elif f.f in ('modalite', 'portee', 'polarite'): self.q[a[0]][f.f] = a[1]
    @classmethod
    def du_graphe(cls, g):
        v = cls([])
        G = Graphe(g)
        for i, (l, p) in G.entite.items(): v.ent[i] = norm(l)
        for i, (l, p) in G.evenement.items(): v.ev[i] = norm(l)
        for i, (e, s, p) in G.nom.items(): v.nom.setdefault(e, []).append(norm(s))
        v.role = list(G.role); v.prop = [(p[1], norm(p[2])) for p in G.propriete]
        for i, q in G.q.items(): v.q[i] = q
        return v
    def cles(self, e):
        s = set()
        if e in self.ent and self.ent[e] != 'nom_propre': s.add(self.ent[e])
        for n in self.nom.get(e, []): s.add(n); s.update(n.split())
        return s
    def contenu(self):
        return [e for e in self.ent if (self.cles(e) - META)]

def apparier(A, G):
    """Renvoie (trouve, noeuds_du_graphe) selon la règle déclarée."""
    gcles = {e: G.cles(e) for e in G.ent}
    def match_ent(ea):
        ka = A.cles(ea) - META
        return [eg for eg, kg in gcles.items() if ka & kg]
    # événements
    for va, la in A.ev.items():
        parts = [e for (v, r, e) in A.role if v == va and (A.cles(e) - META)]
        for vg, lg in G.ev.items():
            if lg != la: continue
            if not parts: return True, [vg]
            gparts = {e for (v, r, e) in G.role if v == vg}
            for pa in parts:
                if set(match_ent(pa)) & gparts: return True, [vg]
    # propriétés
    for ea, pa in A.prop:
        if pa in META: continue
        for eg in match_ent(ea):
            if (eg, pa) in G.prop: return True, [eg]
    # entités seules (si l'assertion n'a ni événement ni propriété de contenu)
    if not A.ev and not [p for p in A.prop if p[1] not in META]:
        ents = A.contenu()
        if ents:
            ms = [match_ent(e) for e in ents]
            if all(ms): return True, [m[0] for m in ms]
    return False, []

def qual(G, nodes):
    qs = [(G.q[n].get('modalite'), G.q[n].get('portee'), G.q[n].get('polarite')) for n in nodes]
    return qs

NEG = re.compile(r"\b(ne|n'|pas|aucun|aucune|not|no|does not|doesn't|never|jamais|sans|without)\b", re.I)

if __name__ == '__main__':
    lus = lire_assertions()
    ent = {}
    for d in jl(M + '/entree_developpement.jsonl'):
        for a in d['assertions']: ent[(d['id'], a['id'])] = a['texte']
    ref = [r for r in jl(R + '/R2_reference/v1_1/reference_v1_1.jsonl') if (r['id_ligne'], r['id_assertion']) in ent]
    vues = {c: {l: Vue.du_graphe(g) for l, g in graphes('complet', 'M0', c).items()} for c in ('C1', 'C2', 'C3', 'C4')}
    # codes de sujet (étalon) produits en C3/C4 : la désignation d'épisode résolue comme figure
    E = etalon()
    codes = {c: {} for c in ('C3', 'C4')}
    for c in codes:
        for l, d in brut('complet', 'M0', c).items():
            codes[c][l] = {x['notation'] for x in d['codes'] if x['satisfaction']['statut'] in ('etabli', 'etablissable', 'candidat', 'conditionnel')}
    out = []
    for r in ref:
        l, a = r['id_ligne'], r['id_assertion']; t = ent[(l, a)]
        A = Vue(lus.get('%s|%s' % (l, a), []))
        neg = bool(NEG.search(t))
        res = {}
        for c in ('C1', 'C2', 'C3', 'C4'):
            G = vues[c][l]; ok, nodes = apparier(A, G)
            res[c] = {'trouve': ok, 'qual': qual(G, nodes) if ok else []}
        niv, val = r['niveau'], r['valeur']
        def figure_aff(c):
            return res[c]['trouve'] and any(q[0] == 'affirme' and q[1] == 'represente' and q[2] == 'pos' for q in res[c]['qual'])
        def titre_mod(c):
            return res[c]['trouve'] and any(q[0] == 'titre' for q in res[c]['qual'])
        if niv == 'recit':
            # D4 : aucune portée « récit/source » n'est produite ; contraire si le contenu est en portée represente affirmée
            src = [c for c in ('C3', 'C4') if figure_aff(c)]
            cat = 'exprimee_contraire' if src else 'sans_expression'
            detail = {'contrepartie_figuree_dans': src, 'coincide_avec_C1': figure_aff('C1')}
        elif niv == 'figure':
            if neg:
                cat = 'sans_expression'; detail = {'motif': 'assertion négative ou d\'absence : monde ouvert, aucune expression'}
            elif figure_aff('C1'):
                cat = 'exprimee_compatible' if val == 'vrai' else 'exprimee_contraire'
                detail = {'C1': res['C1']['qual']}
            elif res['C1']['trouve']:
                cat = 'exprimee_contraire'; detail = {'C1': res['C1']['qual'], 'motif': 'portée ou modalité non figurée'}
            else:
                cat = 'sans_expression'; detail = {'motif': 'contrepartie non trouvée dans le graphe C1'}
        elif niv == 'designation_individu':
            # D2 : l'identité « la figure décrite est N » n'a pas d'atome (aucune coréférence titre/description) ;
            # contraire si N est une entité figurée affirmée en C3/C4 (le nom du titre/sujet devient un individu figuré)
            noms = {n for ns in A.nom.values() for n in ns}
            src = [c for c in ('C3', 'C4') if any(noms & set(vues[c][l].nom.get(e, [])) and vues[c][l].q[e].get('portee') == 'represente' for e in vues[c][l].nom)] if noms else []
            cat = 'exprimee_contraire' if src else 'sans_expression'
            detail = {'noms': sorted(noms), 'nom_figure_affirme_dans': src}
        elif niv == 'designation_recit':
            suj = {x['notation'] for x in E[cas_de(l)]['codes_sujet']}
            src = [c for c in ('C3', 'C4') if suj & codes[c][l]]
            cat = 'exprimee_contraire' if src else 'sans_expression'
            detail = {'codes_sujet_produits_comme_figure_dans': src, 'codes_sujet': sorted(suj)}
        elif niv == 'documentaire':
            src = ['C4'] if any(vues['C4'][l].q[e].get('portee') == 'represente' for e in vues['C4'][l].ent) else []
            cat = 'exprimee_contraire' if (src and figure_aff('C4')) else 'sans_expression'
            detail = {'C4_contenu_figure': bool(src), 'contrepartie_C4': res['C4']['qual']}
        elif niv == 'compositionnel':
            if neg:
                cat = 'sans_expression'; detail = {'motif': "affirmation d'absence (le titre ne dit pas X) : monde ouvert"}
            elif titre_mod('C2'):
                cat = 'exprimee_compatible'; detail = {'C2': res['C2']['qual'], 'C3': res['C3']['qual']}
            elif figure_aff('C3'):
                cat = 'exprimee_contraire'; detail = {'C3': res['C3']['qual'], 'motif': 'contenu littéral du titre affirmé comme figuré (E1)'}
            else:
                cat = 'sans_expression'; detail = {'motif': 'contrepartie non trouvée'}
        out.append({'ligne': l, 'assertion': a, 'niveau': niv, 'valeur': val, 'piege': r['piege'], 'texte': t,
                    'categorie': cat, 'detail': detail, 'apparie': {c: res[c]['trouve'] for c in res}})
    with open(OUT + '/distinctions.jsonl', 'w') as f:
        for x in out: f.write(json.dumps(x, ensure_ascii=False) + '\n')
    c = collections.Counter((x['niveau'], x['categorie']) for x in out)
    for k, v in sorted(c.items()): print(k, v)
    c2 = collections.Counter((x['niveau'], x['valeur'], x['categorie']) for x in out)
    for k, v in sorted(c2.items()): print('  ', k, v)
