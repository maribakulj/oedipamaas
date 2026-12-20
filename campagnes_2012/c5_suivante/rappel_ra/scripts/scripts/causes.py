"""Attribution des omissions par la requête fermée (PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.3) : bibliothèque commune à R-A1 et R-A2.

Justification du langage (docs/ARCHITECTURE_LANGAGES.md, § 5) : outil de mesure indépendant du moteur ; il lit des sorties JSON (celles de
complement.pl, de mesurer_moteur.py et de l'index des requêtes) et y applique la règle d'attribution du protocole ; aucune sémantique n'y est
décidée au-delà des règles écrites.

Règles (§ 10.3, citées par numéro d'ordre) :
  0  hors portée : la notation n'a pas de définition compilable par principe. Lue dans l'index : statut de compilation
     non_prise_en_charge ET suffisante « aucune », c'est-à-dire une raison de pas_pris_en_charge/3 de
     oedipamaas/socle/requetes_iconclass.pl (cle, gabarit_a_remplir, type(rubrique|attribut|concept|inconnu), lettres_doublees) ;
  1  compilation : la définition n'est pas compilée en entier (statut de compilation autre que « compilee », hors cas 0) ;
  2  K, lexicalisation : un mot candidat de la bonne sorte n'a aucun sens dans K ; K, connaissances : les mots ont des sens, aucun
     n'atteint le type requis ;
  3  lecteur : aucune assertion candidate de la bonne sorte dans le graphe du texte ;
  4  noyau : tous les atomes sont satisfaits un à un, la requête fermée n'est pas établie ;
  5  sélection, génération : la requête fermée conclut (etablie, etablie_sous_hypotheses), le codage libre ne produit pas le code ;
  —  mixte : plusieurs atomes manquent pour des causes différentes ; non attribuée : aucune règle ne s'applique.
Les causes 2 et 3 par atome reprennent exactement la fonction cause_atome de etude_compilation_ceae221/causes.py (mesure NOYAU 0.4) :
lecture « littérale » (un seul mot candidat sans sens suffit pour la lexicalisation) et lecture « stricte » (tous les candidats sans sens).
Trois lectures : première cause (tableau), ensemble des causes (une omission mixte compte dans chacune), stricte contre littérale.
"""
import collections

ORDRE = ['hors_portee', 'compilation', 'lexicalisation', 'connaissances', 'lecteur', 'noyau', 'selection_generation', 'non_attribuee']


def cause_atome(a, lecture):
    """Cause d'un atome manquant (a : l'objet « atomes » de complement.pl) ; lecture : « litterale » ou « stricte »."""
    if a['sorte'] == 'lexical':
        if a['candidats'] == 0:
            return 'lecteur'
        sans = a['sans_sens']
        if lecture == 'litterale':
            if sans > 0:
                return 'lexicalisation'
        elif sans == a['mots_candidats']:
            return 'lexicalisation'
        return 'connaissances' if a['atteignant'] == 0 else 'non_attribuee'
    if a['sorte'] in ('role', 'nom'):
        return 'lecteur' if a['candidats'] == 0 else 'non_attribuee'
    return 'non_attribuee'


def causes_requete_fermee(statut, atomes, lecture):
    """Les causes données par la seule requête fermée (étapes 2 à 5), un ensemble."""
    if statut in ('etablie', 'etablie_sous_hypotheses'):
        return {'selection_generation'}
    if statut == 'inconnue':
        manq = [x for x in atomes if not x.get('satisfait')]
        if not manq:
            return {'noyau'}
        return {cause_atome(x, lecture) for x in manq}
    return {'non_attribuee'}          # ecartee, contradictoire, non_certifiee, incomplet, erreur : hors de la table du § 10.3


def hors_portee(statut_comp, suffisante):
    return statut_comp == 'non_prise_en_charge' and suffisante.strip() == 'aucune'


def attribuer(statut_comp, suffisante, statut_noyau, atomes, lecture, texte_interrompu=False):
    """(première cause, ensemble des causes) d'une omission.
    texte_interrompu : le texte n'a pas été mené à bout (cause 5 : budget ou délai), seule cause alors."""
    if texte_interrompu:
        return 'selection_budget_ou_delai', {'selection_budget_ou_delai'}
    if hors_portee(statut_comp, suffisante):
        return 'hors_portee', {'hors_portee'}
    ens = set()
    if statut_comp != 'compilee':
        ens.add('compilation')
    if statut_noyau != 'sans_requete':
        ens |= causes_requete_fermee(statut_noyau, atomes, lecture)
    if statut_comp != 'compilee':
        return 'compilation', ens
    reste = ens
    if len(reste) == 1:
        return next(iter(reste)), ens
    return ('mixte' if reste else 'non_attribuee'), ens


def comptes(liste):
    """liste : [(première, ensemble)] -> tableaux : première cause (mixte à part) et chaque cause comptée."""
    prem = collections.Counter(p for p, _ in liste)
    chaque = collections.Counter(c for _, e in liste for c in e)
    return {'n': len(liste), 'premiere_cause': dict(sorted(prem.items(), key=lambda x: (-x[1], x[0]))),
            'chaque_cause_comptee': dict(sorted(chaque.items(), key=lambda x: (-x[1], x[0])))}
