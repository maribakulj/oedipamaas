#!/usr/bin/env python3
"""Révision R3 : fautes suffisantes des 157 omissions (C1 M0 complet), par sonde quand une correction est constructible.

Tests (sonde_contrefactuelle.pl, graphe C1 M0 de la ligne) :
  compilation          requête CORRIGÉE du libellé (écrite ici, à la main, avant les résultats ; ou, pour le qualificatif
                       « ~ », les atomes du contexte a1_… retirés) ; drapeau 'exacte' (au moins aussi forte qu'une compilation
                       correcte : un succès établit la suffisance) ou 'plus_faible' (un succès n'établit rien ; un échec si).
  lecteur              graphe corrigé (lemme, tête inversée, portée d'un objet figuré) avec la requête de l'index.
  lecteur+compilation  les deux.
K et l'inférence de scène ne sont pas modifiables par une sonde (K chargé tel quel) : leur suffisance reste « présumée ».
Usage : omissions_cf.py entree | lire
"""
import sys, json, collections, re
sys.path.insert(0, '/home/user/scratch/formal-architect_recits_typologie')
from lib_trace import *
from contrefactuel import pl, atomes

# --- compilations corrigées (notation, langue) -> (requête, drapeau). Lecture : la mienne, déclarée ; variables fraîches.
CORR = {
 ('11G4', 'en'): ("type(v(c1),angel)", 'plus_faible'),
 ('11G4', 'fr'): ("type(v(c1),ange)", 'plus_faible'),
 ('43B31', 'en'): ("ou([type(v(c1),inn),type(v(c2),'coffee-house'),type(v(c3),'public house')])", 'exacte'),
 ('31B1', 'en'): ("ou([evenement(v(w1),sleep),type(v(c1),sleeping),propriete(v(c3),sleeping),type(v(c2),unconsciousness)])", 'exacte'),
 ('31B6214', 'en'): ("ou([evenement(v(w1),weep),type(v(c1),weeping),propriete(v(c2),weeping)])", 'exacte'),
 ('45H32', 'fr'): ("ou([type(v(c1),charge),evenement(v(w1),charger)])", 'exacte'),
 ('33B1', 'fr'): ("ou([type(v(c1),querelle),type(v(c2),dispute),evenement(v(w1),quereller),evenement(v(w2),disputer)])", 'exacte'),
 ('41C12', 'en'): ("ou([evenement(v(w1),drink),type(v(c1),drinking)])", 'exacte'),
 ('41D29', 'en'): ("et([type(v(c1),rag),evenement(v(w1),clothe)])", 'plus_faible'),
 ('41D92', 'en'): ("et([type(v(c1),woman),ou([propriete(v(c1),undressed),propriete(v(c1),nude),evenement(v(w1),undress)])])", 'exacte'),
 ('45H1', 'fr'): ("ou([type(v(c1),attaque),evenement(v(w1),attaquer)])", 'exacte'),
 ('49D53', 'en'): ("ou([evenement(v(w1),count),evenement(v(w2),calculate),type(v(c1),counting)])", 'exacte'),
 ('33A4', 'en'): ("ou([et([type(v(c1),gift),evenement(v(w1),bring),role(v(w1),patient,v(c1))]),et([type(v(c2),gift),evenement(v(w2),exchange),role(v(w2),patient,v(c2))])])", 'exacte'),
 ('33A4', 'fr'): ("ou([et([type(v(c1),'présent'),evenement(v(w1),apporter),role(v(w1),patient,v(c1))]),et([type(v(c2),cadeau),evenement(v(w2),'échanger'),role(v(w2),patient,v(c2))])])", 'exacte'),
 ('33B14', 'en'): ("ou([et([type(v(c1),behaviour),propriete(v(c1),threatening)]),evenement(v(w1),threaten),evenement(v(w2),challenge)])", 'exacte'),
 ('33B14', 'fr'): ("ou([et([type(v(c1),comportement),propriete(v(c1),'menaçant')]),evenement(v(w1),menacer),evenement(v(w2),'défier')])", 'exacte'),
 ('33B4', 'fr'): ("ou([type(v(c1),rapt),evenement(v(w1),enlever)])", 'exacte'),
 ('33B9', 'en'): ("ou([type(v(c1),flight),evenement(v(w1),run),evenement(v(w2),pursue)])", 'plus_faible'),
 ('33B9', 'fr'): ("ou([type(v(c1),fuite),evenement(v(w1),enfuir),type(v(c2),poursuite),evenement(v(w2),poursuivre)])", 'exacte'),
 ('41C5', 'en'): ("ou([type(v(c1),feast),type(v(c2),banquet),et([type(v(c3),meal),type(v(c4),celebration)])])", 'exacte'),
 ('41C52', 'en'): ("ou([type(v(c1),carousal),type(v(c2),'drinking-bout'),type(v(c3),orgy)])", 'exacte'),
 ('41C52', 'fr'): ("ou([type(v(c1),beuverie),type(v(c2),ribote),type(v(c3),orgie)])", 'exacte'),
 ('41D29', 'fr'): ("et([ou([type(v(c1),guenille),type(v(c2),haillon),type(v(c3),harde)]),ou([evenement(v(w1),'vêtir'),propriete(v(c4),'vêtu')])])", 'plus_faible'),
 ('46C131', 'en'): ("ou([et([evenement(v(w1),ride),ou([type(v(c1),horse),type(v(c2),ass),type(v(c3),mule)])]),type(v(c4),rider),type(v(c5),horseman)])", 'plus_faible'),
 ('46C131', 'fr'): ("ou([et([evenement(v(w1),monter),ou([type(v(c1),cheval),type(v(c2),'âne'),type(v(c3),mulet)])]),type(v(c4),cavalier)])", 'plus_faible'),
 ('46C2821', 'en'): ("et([type(v(c1),'position-finding'),ou([type(v(c2),star),type(v(c3),sun)])])", 'exacte'),
 ('46C2821', 'fr'): ("et([type(v(c1),'détermination'),type(v(c5),position),ou([type(v(c2),'étoile'),type(v(c3),soleil)])])", 'exacte'),
 ('49L12', 'en'): ("ou([et([type(v(c1),script),propriete(v(c1),roman)]),et([type(v(c2),alphabet),propriete(v(c2),roman)])])", 'exacte'),
 ('49L12', 'fr'): ("ou([et([type(v(c1),'écriture'),propriete(v(c1),romain)]),et([type(v(c2),alphabet),propriete(v(c2),romain)])])", 'exacte'),
 ('23U25', 'fr'): ("type(v(c1),montre)", 'exacte'),
 ('47I21111', 'fr'): ("type(v(c1),'bœuf')", 'exacte'),
 ('31A2763', 'en'): ("et([evenement(v(w1),float),type(v(c1),air)])", 'plus_faible'),
 ('31A2763', 'fr'): ("et([evenement(v(w1),flotter),type(v(c1),air)])", 'plus_faible'),
 ('31A54611', 'en'): ("et([type(v(c1),bubble),type(v(c2),soap)])", 'plus_faible'),
 ('31A54611', 'fr'): ("et([type(v(c1),bulle),type(v(c2),savon)])", 'plus_faible'),
 ('31D12', 'en'): ("ou([type(v(c1),youth),type(v(c2),adolescent),et([type(v(c3),man),propriete(v(c3),young)])])", 'exacte'),
 ('31D13', 'en'): ("ou([type(v(c1),adolescent),type(v(c2),maiden),et([type(v(c3),woman),propriete(v(c3),young)])])", 'exacte'),
 ('31D16', 'en'): ("et([type(v(c1),man),propriete(v(c1),old)])", 'exacte'),
 ('46C24', 'en'): ("ou([type(v(c1),sailboat),type(v(c2),'sailing ship'),et([type(v(c3),ship),type(v(c4),sail)]),et([type(v(c5),boat),type(v(c6),sail)])])", 'plus_faible'),
 ('11G19', 'en'): ("type(v(c1),angel)", 'exacte'),
 ('11G19', 'fr'): ("type(v(c1),ange)", 'exacte'),
 ('42A2119', 'en'): ("type(v(c1),birth)", 'plus_faible'),
 ('42A2119', 'fr'): ("type(v(c1),accouchement)", 'plus_faible'),
}
# --- corrections du lecteur : ligne -> réécritures (fait, ancien, nouveau) ; « portee:lemme » met la portée de l'entité à represente
LECT = {
 'david-goliath-F4.en': [('lemme', 'sl', 'sling')],
 'crucifixion-erection-F6.en': [('lemme', 'armoure', 'armoured')],
 'roue-fortune-F5.en': [('lemme', 'enthron', 'enthrone')],
 'salome-tete-F1.en': [('lemme', 'severe', 'sever')],
 'roue-fortune-F5.fr': [('lemme', 'haillons', 'haillon')],
 'david-goliath-F4.fr': [('lemme', 'enfuenir', 'enfuir')],
 'mort-cesar-F1.fr': [('lemme', 'enfuenir', 'enfuir')],
 'radeau-meduse-F5.en': [('lemme', 'older', 'old')],
 'sacrifice-isaac-F2.fr': [('echange', 'barbu', 'vieillard')],
 'salome-tete-F1.fr': [('portee', 'plat', None)],
}
LECT_CODES = {('david-goliath-F4.en', '45C11(SLING)'), ('crucifixion-erection-F6.en', '45C22'), ('roue-fortune-F5.en', '44B1212'),
              ('salome-tete-F1.en', '31E2362191'), ('roue-fortune-F5.fr', '41D29'), ('david-goliath-F4.fr', '33B9'),
              ('mort-cesar-F1.fr', '33B9'), ('radeau-meduse-F5.en', '31D16'), ('sacrifice-isaac-F2.fr', '31D16'),
              ('salome-tete-F1.fr', '31E2362191'), ('salome-tete-F1.fr', '41C5')}

def corriger_graphe(g, regles):
    ids_plat = set()
    out = []
    for x in g:
        x = {'f': x['f'], 'a': list(x['a'])}
        for kind, old, new in regles:
            if kind == 'lemme':
                if x['f'] in ('entite', 'evenement') and x['a'][1] == old: x['a'][1] = new
                if x['f'] == 'propriete' and x['a'][2] == old: x['a'][2] = new
            elif kind == 'echange':  # tête inversée : entite(barbu) + propriete(vieillard) -> entite(vieillard) + propriete(barbu)
                if x['f'] == 'entite' and x['a'][1] == old: x['a'][1] = new
                elif x['f'] == 'propriete' and x['a'][2] == new: x['a'][2] = old
            elif kind == 'portee':
                if x['f'] == 'entite' and x['a'][1] == old: ids_plat.add(x['a'][0])
        out.append(x)
    for kind, old, new in regles:
        if kind == 'portee':
            for x in out:
                if x['f'] == 'portee' and x['a'][0] in ids_plat: x['a'][1] = 'represente'
    return out

def sans_tilde(f):
    """Retire les atomes du contexte « ~ » (variables a1_…) ; None si rien ne reste."""
    if isinstance(f, T) and f.f in ('et', 'ou'):
        L = [y for y in (sans_tilde(x) for x in f.a[0]) if y is not None]
        if not L: return None
        return L[0] if len(L) == 1 else T(f.f, [L])
    return None if 'a1_' in repr(f) else f

def entree():
    G = graphes('complet', 'M0', 'C1')
    R = [json.loads(l) for l in open(OUT + '/typologie.jsonl')]
    O = [r for r in R if r['type_ecart'] == 'omission']
    meta = {}
    with open(OUT + '/travail/om_cf_entree.jsonl', 'w') as f:
        for r in O:
            lg, n = r['ligne'], r['notation']; lang = lang_de(lg)
            eid = 'omission|M0|C1|%s|%s' % (lg, n)
            corr, drap = CORR.get((n, lang), (None, None))
            if corr is None and r.get('sous_mecanisme') == 'qualificatif_tilde_conjoint':
                rq = requete(n, lang)
                st = sans_tilde(rq['suff'].a[1]) if rq else None
                if st is not None: corr, drap = pl(st), 'exacte'
            meta[eid] = {'correction': corr, 'drapeau': drap, 'lecteur': LECT.get(lg) if (lg, n) in LECT_CODES else None}
            g = G[lg]['graphe']
            tests = [{'tid': eid + '|orig', 'notation': n}]
            if corr: tests.append({'tid': eid + '|compilation', 'notation': n, 'requete': corr, 'detail': True})
            f.write(json.dumps({'id': eid + '|g', 'langue': lang, 'graphe': g, 'tests': tests}, ensure_ascii=False) + '\n')
            if meta[eid]['lecteur']:
                g2 = corriger_graphe(g, LECT[lg])
                t2 = [{'tid': eid + '|lecteur', 'notation': n, 'detail': True}]
                if corr: t2.append({'tid': eid + '|lecteur+compilation', 'notation': n, 'requete': corr, 'detail': True})
                f.write(json.dumps({'id': eid + '|gl', 'langue': lang, 'graphe': g2, 'tests': t2}, ensure_ascii=False) + '\n')
    json.dump(meta, open(OUT + '/travail/om_cf_meta.json', 'w'), ensure_ascii=False)
    print(len(meta), sum(1 for v in meta.values() if v['correction']), sum(1 for v in meta.values() if v['lecteur']))

# ------------------------------------------------------------------ lecture
RANG = {'lecteur': 0, 'portee': 1, 'compilation': 2, 'K': 3, 'K_scene': 3, 'satisfaction': 4, 'designation': 5, 'delai': 6}
NOM = {'compilation_libelles': 'compilation', 'lecteur': 'lecteur', 'K': 'K', 'inference': 'K_scene',
       'inference_de_scene': 'K_scene', 'garantie': 'satisfaction', 'designation': 'designation', 'codage_delai': 'delai'}
GENERIQUE_POLY = "expression polylexicale compilée en un seul type"

# succès d'une correction appuyés sur un chemin : sens jugé à la main (texte et synset lus), prime sur l'indice de dominance
SENS_JUGE = {
 'fils-prodigue-taverne-F6.en|41C12|compilation': False,   # drink <- hold (tenir une femme) : sens faux
 'jugement-salomon-F2.en|33B14|compilation': False,        # challenge <- raise (lever l'épée) : sens faux
 'sacrifice-isaac-F2.en|33B14|compilation': False,         # idem
 'monnaie-dictateur-F7.fr|49L12|compilation': False,       # écriture <- pièce (document) : sens faux
 'mort-harold-F7.fr|45H1|compilation': True,               # attaquer <- frapper (frapper l'ennemi dans la bataille)
 'naissance-bouddha-F3.en|31D111|compilation': True,       # baby <- child (nouveau-né)
 'naissance-bouddha-F3.fr|31D111|compilation': True,       # nouveau-né, bébé <- enfant (nouveau-né)
 'radeau-meduse-F5.en|31D16|compilation': True,            # old <- older (comparatif)
 'david-goliath-F4.en|45C11(SLING)|lecteur': True,         # weapon <- sling (la fronde, sens 2)
}

# faute restante identifiée à la main quand les corrections testées échouent (texte lu) : (composant, motif)
RESTANTE = {
 'retour-fils-prodigue-F3.en|31D16': ('K', "« elderly » ⇏ old (synonymie absente) ; la compilation corrigée exige old"),
 'david-goliath-F4.en|31D12': ('K', "« young shepherd » ⇏ young man (shepherd n'est pas sous man)"),
}

def preuves_du_detail(det):
    from contrefactuel import verdict_K
    t = parse(det)
    if not isinstance(t, T) or t.f != 'resultat': return []
    return [{'terme': pl(p)} for p in t.a[1]] if isinstance(t.a[1], list) else []

def lire():
    from contrefactuel import verdict_K
    meta = json.load(open(OUT + '/travail/om_cf_meta.json'))
    S = {}
    for l in open(OUT + '/travail/om_cf_sortie.jsonl'):
        x = json.loads(l); S[x['tid']] = x
    R = [json.loads(l) for l in open(OUT + '/typologie.jsonl')]
    out = open(OUT + '/travail/om_cf_resultats.jsonl', 'w')
    for r in R:
        if r['type_ecart'] != 'omission': continue
        lg, n = r['ligne'], r['notation']; lang = lang_de(lg)
        eid = 'omission|M0|C1|%s|%s' % (lg, n); m = meta[eid]
        def ok(k):
            x = S.get(eid + '|' + k)
            if not x or not x['statut'].startswith('etabli'): return (False, None) if x else (None, None)
            kv, det = verdict_K(preuves_du_detail(x.get('detail', '')), lang) if x.get('detail') else ('sans_detail', [])
            j = SENS_JUGE.get(eid[15:] + '|' + k)
            if j is not None: return j, 'juge:' + ('sens_correct' if j else 'sens_faux')
            return (kv != 'oui'), kv
        comp, kc = ok('compilation'); lect, kl = ok('lecteur'); both, kb = ok('lecteur+compilation')
        exacte = m['drapeau'] == 'exacte'
        # fautes présentes (révisées) : composant principal + secondaires, harmonisés ; « portée œuvre » = portée
        pres = [NOM.get(r['composant'], r['composant'])] + [NOM.get(x, x) for x in r['secondaires']]
        if r.get('sous_mecanisme') == 'portee_oeuvre': pres = ['portee' if c == 'lecteur' else c for c in pres]
        notes = []
        if comp and exacte and 'K_scene' in pres:
            pres = [c for c in pres if c != 'K_scene']; notes.append("inférence de scène non nécessaire : la compilation corrigée suffit (sonde)")
        if comp and exacte and 'lecteur' in pres and GENERIQUE_POLY in r['motif']:
            pres = [c for c in pres if c != 'lecteur']; notes.append("le lecteur (tête + propriété) n'était pas en faute : la compilation corrigée suffit (sonde)")
        if comp is not None and kc in ('oui', 'juge:sens_faux'):
            notes.append("la compilation corrigée n'est satisfaite que par un chemin de sens faux (" + kc + ") : succès non retenu")
        pres = sorted(set(pres), key=lambda c: RANG.get(c, 9))
        suff, etab = [], {}
        if r['classe'] == 'omission_interruption_delai':
            suff = ['delai']; etab['delai'] = 'sonde (requête satisfaite sur le graphe)'
        if comp and exacte: suff.append('compilation'); etab['compilation'] = 'sonde (compilation corrigée)'
        elif comp is False and exacte: etab['compilation'] = 'sonde : la compilation corrigée seule ne suffit pas'
        elif comp and not exacte: etab['compilation'] = 'sonde : correction plus faible que le libellé satisfaite (indéterminé)'
        elif comp is False: etab['compilation'] = 'sonde : correction plus faible que le libellé non satisfaite (ne suffit pas)'
        if lect: suff.append('lecteur'); etab['lecteur'] = 'sonde (graphe corrigé)'
        elif lect is False: etab['lecteur'] = 'sonde : le graphe corrigé seul ne suffit pas'
        conjointe = None
        if both and not comp and not lect: conjointe = ['lecteur', 'compilation']; etab['lecteur+compilation'] = 'sonde (les deux corrections ensemble)'
        teste_ko = set()
        if comp is False and exacte: teste_ko.add('compilation')
        if lect is False: teste_ko.add('lecteur')
        indetermine = bool(comp and not exacte)
        statut_b = 'etabli' if suff or conjointe else None
        if not suff and not conjointe:
            non_testees = [c for c in pres if c not in teste_ko]
            if indetermine:
                statut_b = 'indetermine'; etab['compilation'] = 'sonde : correction plus faible que le libellé satisfaite (indéterminé)'
            elif not non_testees and eid[15:] in RESTANTE:
                c, mot = RESTANTE[eid[15:]]
                pres = sorted(set(pres) | {c}, key=lambda c: RANG.get(c, 9))
                conjointe = pres; statut_b = 'presume'; etab['conjointe'] = 'présumé : corrections testées insuffisantes ; ' + mot
            elif not non_testees:
                statut_b = 'faute_restante_non_identifiee'
                etab['restante'] = 'les corrections testées (' + ', '.join(sorted(teste_ko)) + ') ne suffisent pas ; aucune autre faute relevée'
            elif len(pres) == 1:
                suff = list(pres); statut_b = 'presume'; etab[pres[0]] = 'présumé (une seule faute relevée ; non testable par sonde)'
            else:
                conjointe = pres; statut_b = 'presume'
                etab['conjointe'] = 'présumé (fautes non testables par sonde : ' + ', '.join(non_testees) + ')'
        premiere = pres[0] if pres else 'inconnue'
        out.write(json.dumps({'eid': eid, 'premiere_faute': premiere, 'fautes_presentes': pres, 'fautes_suffisantes': suff,
                              'correction_conjointe': conjointe, 'statut_b': statut_b, 'etablissement': etab, 'notes': notes,
                              'tests': {'compilation': comp, 'lecteur': lect, 'lecteur+compilation': both,
                                        'drapeau_compilation': m['drapeau'], 'K_du_succes': {'compilation': kc, 'lecteur': kl, 'lecteur+compilation': kb}},
                              'correction': m['correction'], 'regles_lecteur': m['lecteur']}, ensure_ascii=False) + '\n')
    print('écrit')

if __name__ == '__main__' and sys.argv[1] == 'entree': entree()
if __name__ == '__main__' and sys.argv[1] == 'lire': lire()
