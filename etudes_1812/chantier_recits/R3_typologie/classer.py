#!/usr/bin/env python3
"""Classement d'un code d'après sa trace (forme de la preuve minimale, requête compilée, source de l'appui).

Sortie : (forme, classe_protocole, composant_principal, composants_secondaires, explication).
Les règles sont écrites AVANT la lecture des comptes ; elles ne dépendent pas de l'étalon.
"""
import re

SOURCE = {'C1': 'description', 'C2': 'description+titre', 'C3': 'titre_comme_texte', 'C4': 'sujet_declare_comme_notice'}

def preuve_minimale(t):
    # la preuve qui demande le moins d'hypothèses ; à égalité, la moins longue
    return min(t['preuves'], key=lambda p: (p['n_hyp'], len(p['justifs'])))

def forme(t):
    p = preuve_minimale(t)
    js = p['justifs']
    atomes = [j['atome'].split('(')[0] for j in js]
    appuis = set(j['appui'] for j in js)
    rq = t.get('requete_type')
    suff = t.get('suff') or ''
    raisons = ' '.join(t['compilation']['raisons'])
    disj = suff.startswith('ou(')
    perdu = bool(re.search(r"non_couvert\((christ|jesus|marie|mary|[a-z]+)\)", raisons)) and not disj
    nom_seul = all(a == 'nom' for a in atomes)
    poly = 'chemin' in appuis
    a_nom = 'nom' in atomes
    a_type = any(a in ('type', 'evenement') for a in atomes)
    if nom_seul:
        if rq == 'individu': f = 'nom_seul_individu'
        elif rq == 'recit': f = 'nom_seul_recit'
        elif 'personne_heritee_non_liee' in raisons and not disj: f = 'nom_seul_personne_heritee'
        elif disj: f = 'nom_seul_disjonction'
        else: f = 'nom_seul_autre'
    elif a_nom and a_type:
        if rq == 'recit' or (rq == 'individu'): f = 'nom_plus_attribut'
        else: f = 'libelle_compositionnel_nom'
    else:
        # sans nom
        if re.search(r"non_couvert\(", raisons) and not disj and rq in ('classe', 'scene') and len(js) == 1:
            f = 'type_seul_libelle_tronque'
        elif disj:
            f = 'type_seul_disjonction'
        elif len(js) == 1:
            f = 'type_seul_libelle_un_mot'
        else:
            f = 'composition_sans_nom'
    return f, poly, p

NOMS_LIBELLE = re.compile(r"\b(Christ|Mary|Jesus|[A-Z][a-z]{2,})\b")

def nom_perdu(t):
    """Le libellé nomme un individu mais la requête compilée ne contient aucun atome nom/2."""
    lab = t.get('libelle') or ''
    noms = [m for m in NOMS_LIBELLE.findall(lab[1:]) if m not in ('Genesis', 'John', 'Kings', 'Samuel', 'Chron')]
    return bool(noms) and 'nom(' not in (t.get('suff') or '')

def classer(t):
    conf = t['config']
    f, poly, p = forme(t)
    lab = t.get('libelle') or ''
    suff = t.get('suff') or ''
    # précisions de forme (règles écrites avant les comptes, cf. TYPOLOGIE.md § 2)
    if f == 'nom_seul_autre':
        if re.fullmatch(r"nom\(v\(\w+\),\[[^\]]*\]\)", suff) and ('portrait' in lab or len(lab.split()) <= 2):
            f = 'nom_seul_individu'
        else:
            f = 'nom_seul_personne_heritee'
    if f == 'libelle_compositionnel_nom' and re.search(r"Christ-child|Christ as|Christ and", lab) and 'JESUS' in str(p['justifs']) :
        f = 'nom_plus_type_individu'
    if f == 'libelle_compositionnel_nom' and t['config'] in ('C3','C4'):
        # homonymie : le nom d'un individu tiré d'un autre référent (Méduse le navire -> Méduse la Gorgone)
        pass
    if f == 'type_seul_libelle_un_mot' and len(re.findall(r"[A-Za-z]+", re.sub(r"\(.*?\)", "", lab))) >= 2:
        f = 'type_seul_libelle_tronque'  # libellé de plusieurs mots compilé en un seul type (perte non déclarée ou déclarée)
    if f in ('composition_sans_nom', 'type_seul_libelle_un_mot', 'type_seul_disjonction') and nom_perdu(t):
        f = 'type_seul_libelle_tronque' if f != 'type_seul_disjonction' else f
    sec = []
    if poly: sec.append('K')  # appui par chemin d'hyperonymie sous lecture_sens
    if conf in ('C3', 'C4'):
        comp = 'qualificatifs_portee'  # E1 (C3) / E2 (C4) : texte non figuratif lu affirme+represente
        if f in ('nom_seul_individu', 'nom_plus_type_individu'):
            cl = 'identification_par_le_titre'; sec = ['designation'] + sec
        elif f in ('nom_seul_recit', 'nom_plus_attribut'):
            cl = 'recit_reduit_a_un_nom'; sec = ['compilation_libelles', 'designation'] + sec
        elif f in ('nom_seul_disjonction', 'nom_seul_personne_heritee', 'nom_seul_autre'):
            cl = 'recit_reduit_a_un_nom'; sec = ['compilation_libelles', 'designation'] + sec
        elif f == 'libelle_compositionnel_nom':
            cl = 'episode_reduit_a_un_mot' if not poly else 'transfert_titre_vers_figure'
            sec = ['compilation_libelles'] + sec
        elif f == 'type_seul_libelle_un_mot':
            cl = 'transfert_titre_vers_figure'
            sec = ['compilation_libelles'] + sec
        elif f in ('type_seul_libelle_tronque', 'type_seul_disjonction', 'composition_sans_nom'):
            cl = 'requete_affaiblie_a_la_compilation'; sec = ['compilation_libelles'] + sec
        else:
            cl = 'autre'
    else:
        if f in ('type_seul_libelle_tronque', 'type_seul_disjonction'):
            cl = 'requete_affaiblie_a_la_compilation'; comp = 'compilation_libelles'
        elif poly:
            cl = 'appui_par_sens_polysemique'; comp = 'K'; sec = [s for s in sec if s != 'K'] + ['satisfaction']
        elif f.startswith('nom'):
            cl = 'identification_par_le_titre' if conf == 'C2' else 'autre'; comp = 'designation'
        else:
            cl = 'autre'; comp = 'satisfaction'
        if poly and comp != 'K': sec = sorted(set(sec) | {'K'})
    return {'forme': f, 'polysemie': poly, 'classe': cl, 'composant': comp, 'secondaires': sorted(set(sec)),
            'hyp_natures': p['hyp_natures']}
