"""Attribution d'une omission (PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.3), d'après la sortie de outils/mesure/requete_fermee.pl (PR #82).

Repris de campagnes_2012/c5_suivante/rappel_ra/scripts/causes.py, avec les deux règles ajoutées par la PR #82 (§ 10.3, « Outil ») :
  - « La cause 3 (lecteur) n'est jamais donnée à un atome dont les candidats ne sont pas calculés (candidats: null) ou sont comptés plus
    strictement que par le noyau (candidats_plus_stricts_que_le_noyau) : ces atomes vont en « non attribuée », avec leur nombre » ;
  - « Une cause K n'est donnée qu'à un atome non satisfait ».
Table du § 10.3 (ordre = cause retenue en première cause) : 0 hors portée ; 1 compilation ; 2 K, lexicalisation / connaissances ;
3 lecteur ; 4 noyau ; 5 sélection (génération ; budget ou délai) ; « mixte » ; « non attribuée ».
Justification du langage : voir commun.py. Aucune sémantique n'est décidée ici au-delà des règles écrites."""
import collections

CAUSES = ['hors_portee', 'compilation', 'lexicalisation', 'connaissances', 'lecteur', 'noyau', 'selection_generation',
          'selection_budget_ou_delai', 'non_attribuee']
CONCLUS = ('etablie', 'etablie_sous_hypotheses')


def cause_atome(a, lecture):
    """(cause, lecteur_refuse) d'un atome manquant. lecteur_refuse : la règle aurait donné « lecteur » à un atome à candidats non
    calculés ou plus stricts que le noyau ; il va en « non attribuée » (§ 10.3). lecture : « litterale » (un seul mot candidat sans sens
    suffit à la lexicalisation) ou « stricte » (tous les candidats sans sens)."""
    if a.get('satisfait') is not False:
        raise ValueError('cause demandée pour un atome non manquant : %r' % a)
    plus_stricts = bool(a.get('candidats_plus_stricts_que_le_noyau'))
    lecteur = ('non_attribuee', True) if plus_stricts else ('lecteur', False)
    if a.get('candidats') is None:                       # genre(T) : candidats non calculés
        return 'non_attribuee', True
    if a['sorte'] == 'lexical':
        if a['candidats'] == 0:
            return lecteur
        sans = a['sans_sens']
        if (lecture == 'litterale' and sans > 0) or (lecture == 'stricte' and sans == a['mots_candidats']):
            return 'lexicalisation', False
        return ('connaissances' if a['atteignant'] == 0 else 'non_attribuee'), False
    if a['sorte'] in ('role', 'nom'):
        return lecteur if a['candidats'] == 0 else ('non_attribuee', False)
    return 'non_attribuee', False


def hors_portee(statut_compilation, suffisante):
    """§ 10.3, règle 0 : notation sans définition compilable par principe (statut non_prise_en_charge et aucune requête suffisante)."""
    return statut_compilation == 'non_prise_en_charge' and suffisante.strip() == 'aucune'


def attribuer(index, ligne, lecture, texte_interrompu=False):
    """(première cause, ensemble des causes, détail) d'une omission. index : entrée de requetes_index (None : notation sans requête
    compilée dans la base, clé ou nom libre : hors portée) ; ligne : la sortie de la requête fermée (None si index est None).
    texte_interrompu : « sélection, budget ou délai », seule cause."""
    det = {'atomes_manquants': 0, 'atomes_lecteur_refuses': 0, 'atomes_cause_K_marques_plus_stricts': 0, 'motif': None}
    if texte_interrompu:
        return 'selection_budget_ou_delai', {'selection_budget_ou_delai'}, det
    if index is None:
        det['motif'] = 'absente_de_l_index'
        return 'hors_portee', {'hors_portee'}, det
    if hors_portee(index['statut'], index['suffisante']):
        det['motif'] = index['raisons']
        return 'hors_portee', {'hors_portee'}, det
    ens = set()
    if index['statut'] != 'compilee':                    # § 10.3, règle 1
        ens.add('compilation')
    st = ligne['statut']
    if st in CONCLUS:                                    # règle 5 : la requête fermée conclut, le codage libre n'a pas le code
        ens.add('selection_generation')
    elif st == 'inconnue':
        manq = [a for a in ligne['atomes'] if not a['satisfait']]
        det['atomes_manquants'] = len(manq)
        if not manq:
            ens.add('noyau')                             # règle 4
        for a in manq:
            c, refus = cause_atome(a, lecture)
            det['atomes_lecteur_refuses'] += refus
            det['atomes_cause_K_marques_plus_stricts'] += (c in ('lexicalisation', 'connaissances')
                                                          and bool(a.get('candidats_plus_stricts_que_le_noyau')))
            ens.add(c)
    elif st == 'sans_requete':
        if index['statut'] == 'compilee':
            ens.add('non_attribuee')
    else:                                                # ecartee, contradictoire, incomplet, interrompu… : hors de la table
        ens.add('non_attribuee')
    if index['statut'] != 'compilee':
        return 'compilation', ens, det
    if len(ens) == 1:
        return next(iter(ens)), ens, det
    return ('mixte' if ens else 'non_attribuee'), ens, det


def comptes(liste):
    """[(première, ensemble)] -> première cause (mixte à part) et ensemble des causes (chaque cause comptée)."""
    prem = collections.Counter(p for p, _ in liste)
    chaque = collections.Counter(c for _, e in liste for c in e)
    return {'n': len(liste), 'premiere_cause': dict(sorted(prem.items())), 'ensemble_des_causes': dict(sorted(chaque.items()))}
