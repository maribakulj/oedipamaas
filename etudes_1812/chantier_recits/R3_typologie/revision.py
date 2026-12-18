#!/usr/bin/env python3
"""Révision R3 après vérification indépendante : réécrit typologie.jsonl avec, pour chaque écart,
  classe_v1 / composant_v1      le classement de la première version (conservé) ;
  classe                        la classe révisée (ordre de priorité écrit dans TYPOLOGIE.md, § R.3) ;
  premiere_faute (a)            convention déclarée : première faute PRÉSENTE dans l'ordre de la chaîne
                                lecteur -> portée -> compilation -> K -> satisfaction -> désignation ;
  fautes_suffisantes (b)        composants dont la SEULE correction supprime l'écart (sonde ou trace ; « statut_b ») ;
  correction_conjointe          quand aucune correction seule ne suffit : l'ensemble qu'il faut corriger ensemble.
L'ancienne version est gardée dans typologie_v1.jsonl (copie faite une fois, jamais réécrite).
"""
import sys, json, re, os, shutil, collections
sys.path.insert(0, '/home/user/scratch/formal-architect_recits_typologie')
from lib_trace import OUT, lib, requete, lang_de

V1 = OUT + '/typologie_v1.jsonl'
if not os.path.exists(V1):
    shutil.copy(OUT + '/typologie.jsonl', V1)

NARRATIF = re.compile(r"^(7[1-3]|9[1-8])|^1[12][A-Z]+\d*\([^)]+\)\d")
FORMES_NOM_RECIT = ('nom_seul_recit', 'nom_plus_attribut', 'nom_seul_disjonction', 'nom_seul_personne_heritee', 'nom_seul_autre')

def narratif(n, lang):
    rq = requete(n, lang)
    return bool(NARRATIF.search(n)) or (rq is not None and rq['type'] == 'recit')

def classe_produit(r, kv):
    """Classe révisée d'un code produit (transfert, attribution). Priorité : identification > récit réduit à un nom (code
    narratif seulement) > épisode réduit à un mot > appui par sens polysémique (K suffisant) > requête affaiblie > transfert
    du titre vers la figure > autre."""
    f, conf, n = r['forme'], r['config'], r['notation']
    lang = lang_de(r['ligne'])
    if conf in ('C3', 'C4', 'C2') and f in ('nom_seul_individu', 'nom_plus_type_individu'):
        return 'identification_par_le_titre'
    if conf in ('C3', 'C4') and f in FORMES_NOM_RECIT:
        return 'recit_reduit_a_un_nom' if narratif(n, lang) else 'requete_affaiblie_a_la_compilation'
    if conf in ('C3', 'C4') and f == 'libelle_compositionnel_nom' and not r.get('polysemie_K'):
        return 'episode_reduit_a_un_mot'
    if kv == 'oui':
        return 'appui_par_sens_polysemique'
    if f in ('type_seul_libelle_tronque', 'type_seul_disjonction', 'composition_sans_nom') or f in FORMES_NOM_RECIT:
        return 'requete_affaiblie_a_la_compilation'
    if conf in ('C3', 'C4') and f in ('type_seul_libelle_un_mot', 'libelle_compositionnel_nom'):
        return 'transfert_titre_vers_figure'
    return r['classe'] if conf == 'C1' else 'autre'

CL_OM = {'lecteur': 'omission_lecture', 'portee': 'omission_lecture', 'compilation': 'omission_compilation', 'K': 'omission_K',
         'K_scene': 'omission_inference_de_scene', 'delai': 'omission_interruption_delai', 'satisfaction': 'omission_garantie',
         'designation': 'omission_lecture'}

def main():
    cf = {json.loads(l)['eid']: json.loads(l) for l in open(OUT + '/travail/cf_resultats.jsonl')}
    om = {json.loads(l)['eid']: json.loads(l) for l in open(OUT + '/travail/om_cf_resultats.jsonl')}
    out = []
    for l in open(V1):
        r = json.loads(l)
        r['classe_v1'] = r['classe']; r['composant_v1'] = r.get('composant')
        eid = '%s|%s|%s|%s|%s' % (r['type_ecart'], r.get('mode'), r.get('config'), r['ligne'], r['notation'])
        if r['type_ecart'] in ('transfert', 'attribution_sans_figuration', 'surgeneration_hors_etalon'):
            x = cf[eid]
            r.update({'premiere_faute': x['premiere_faute'], 'fautes_presentes': x['fautes_presentes'],
                      'fautes_suffisantes': x['fautes_suffisantes'], 'tests_contrefactuels': x['tests'],
                      'etablissement': x['etablissement'], 'requete_stricte': x['requete_stricte'],
                      'chemins_et_dominance': x['chemins']})
            t = x['tests']
            if 'K' in x['fautes_suffisantes']: r['statut_b'] = 'presume_K'          # K : indice de dominance (trace)
            elif x['fautes_suffisantes']: r['statut_b'] = 'etabli'                  # portée, compilation : sonde
            elif t['compilation'] == 'indetermine' or t['K'] == 'indetermine': r['statut_b'] = 'indetermine'
            else: r['statut_b'] = 'aucune_faute_suffisante_etablie'
            if r['type_ecart'] != 'surgeneration_hors_etalon':
                r['classe'] = classe_produit(r, x['tests']['K'])
        elif r['type_ecart'] == 'omission':
            x = om[eid]
            r.update({'premiere_faute': x['premiere_faute'], 'fautes_presentes': x['fautes_presentes'],
                      'fautes_suffisantes': x['fautes_suffisantes'], 'correction_conjointe': x['correction_conjointe'],
                      'statut_b': x['statut_b'], 'etablissement': x['etablissement'], 'notes_revision': x['notes'],
                      'tests_contrefactuels': x['tests'], 'requete_corrigee': x['correction'], 'regles_lecteur': x['regles_lecteur']})
            if r['classe'] == 'omission_interruption_delai':
                pass
            elif 'K_scene' in x['fautes_presentes'] and x['statut_b'] != 'etabli':
                r['classe'] = 'omission_inference_de_scene'
            else:
                r['classe'] = CL_OM.get(x['premiere_faute'], r['classe'])
        elif r['type_ecart'] == 'contraint':
            r['premiere_faute'] = 'delai' if r['classe'] == 'omission_interruption_delai' else 'mesure'
            r['fautes_presentes'] = [r['premiere_faute']]; r['fautes_suffisantes'] = [r['premiere_faute']]
            r['statut_b'] = 'etabli_trace'
        out.append(r)
    with open(OUT + '/typologie.jsonl', 'w') as f:
        for r in out: f.write(json.dumps(r, ensure_ascii=False) + '\n')
    # tableaux avant / après
    def tab(sel, cle):
        return collections.Counter(cle(r) for r in out if sel(r))
    res = {}
    for nom, sel in (('transfert M0 C1', lambda r: r['type_ecart'] == 'transfert' and r['mode'] == 'M0' and r['config'] == 'C1'),
                     ('transfert M0 C3', lambda r: r['type_ecart'] == 'transfert' and r['mode'] == 'M0' and r['config'] == 'C3'),
                     ('transfert M0 C4', lambda r: r['type_ecart'] == 'transfert' and r['mode'] == 'M0' and r['config'] == 'C4'),
                     ('transfert M1 C1', lambda r: r['type_ecart'] == 'transfert' and r['mode'] == 'M1' and r['config'] == 'C1'),
                     ('transfert M1 C3', lambda r: r['type_ecart'] == 'transfert' and r['mode'] == 'M1' and r['config'] == 'C3'),
                     ('transfert M1 C4', lambda r: r['type_ecart'] == 'transfert' and r['mode'] == 'M1' and r['config'] == 'C4'),
                     ('attribution C3', lambda r: r['type_ecart'] == 'attribution_sans_figuration' and r['config'] == 'C3'),
                     ('attribution C4', lambda r: r['type_ecart'] == 'attribution_sans_figuration' and r['config'] == 'C4'),
                     ('omission', lambda r: r['type_ecart'] == 'omission'),
                     ('surgeneration', lambda r: r['type_ecart'] == 'surgeneration_hors_etalon'),
                     ('contraint', lambda r: r['type_ecart'] == 'contraint')):
        res[nom] = {'n': sum(1 for r in out if sel(r)),
                    'classe_v1': dict(tab(sel, lambda r: r['classe_v1'])), 'classe': dict(tab(sel, lambda r: r['classe'])),
                    'composant_v1': dict(tab(sel, lambda r: r.get('composant_v1'))),
                    'a_premiere_faute': dict(tab(sel, lambda r: r.get('premiere_faute'))),
                    'b_fautes_suffisantes': dict(tab(sel, lambda r: '+'.join(r.get('fautes_suffisantes') or []) or
                                                     ('conjointe:' + '&'.join(r['correction_conjointe']) if r.get('correction_conjointe') else 'aucune'))),
                    'b_statut': dict(tab(sel, lambda r: r.get('statut_b'))),
                    'b_par_composant': {c: sum(1 for r in out if sel(r) and c in (r.get('fautes_suffisantes') or []))
                                        for c in ('lecteur', 'portee', 'compilation', 'K', 'K_scene', 'designation', 'delai', 'mesure')}}
    json.dump(res, open(OUT + '/travail/comptes_revision.json', 'w'), ensure_ascii=False, indent=1)
    for k, v in res.items():
        print('==', k, v['n'])
        for kk in ('classe_v1', 'classe', 'composant_v1', 'a_premiere_faute', 'b_fautes_suffisantes', 'b_par_composant', 'b_statut'):
            print('  ', kk, dict(sorted(v[kk].items(), key=lambda t: -t[1] if isinstance(t[1], int) else 0)))

main()
