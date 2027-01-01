/*  Aide des tests (protocole 1.9 ; docs/CHEMIN_COMPLET_2612.md, I-4, I-5) : la politique d'approbation d'un test porte des signatures
    calculées sur les requêtes réellement posées, dans leur langue, jamais une constante.

      famille_de_l_index(+Type, +Formule, -Famille)   la famille (8e argument de requete_compilee/8) telle que l'index la porte :
                                                      requetes_iconclass:famille/3 (Type/NA/Formes), Type-aucune sans suffisante
      entree_de_politique(+Type, +Requete, +LQ, -E)   l'entrée de cette requête qui approuve toutes ses preuves (entree_de_signature/3) ;
                                                      une requête qu'aucun régime n'approuve (paire libre coargumentale) est une erreur
      entree_de_signature(+Sig, +LQ, -E)              famille_justifiee(Sig, LQ) sans paire libre ; sinon, protocole 1.10,
                                                      famille_justifiee(Sig, LQ, coreference_comprise) : toute preuve y est, comme avant
                                                      le régime d'identité ; échec si une paire libre est coargumentale, ou si une
                                                      sélection porte deux événements
      entrees_de_l_index(-Entrees)                    celles de toutes les suffisantes APPROUVABLES installées dans requetes_index
      approuver_les_requetes                          la politique approuve les requêtes installées AU MOMENT OÙ ELLE EST LUE (la
                                                      clause recalcule : le test peut installer l'index après l'approbation) ; elle se
                                                      retire comme toute clause (retractall(codage:familles_justifiees(_)))

    Les copies figées (tests/plunit/references/sortie_noyau_*.pl.ref) appellent codage:famille_justifiee/1 (la famille de l'index), qui
    n'existe plus : adaptateur_des_copies_figees/0 la pose, au chargement de la copie, sans toucher au fichier ni à son empreinte. Elle
    dit vrai si les requêtes installées de cette famille sont approuvées par la règle courante (codage:famille_de_requete_justifiee/3) ;
    aucune requête de cette famille, ou des réponses différentes entre elles, est une erreur : pas de repli.  */
:- module(familles_d_essai, [ famille_de_l_index/3, entree_de_politique/4, entree_de_signature/3, entrees_de_l_index/1, approuver_les_requetes/0,
                              adaptateur_des_copies_figees/0, famille_des_copies_figees/1 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/identite_famille', [paires_libres_de_signature/2, deux_evenements_dans_une_selection/1]).

famille_de_l_index(Type, aucune, Type-aucune) :- !.
famille_de_l_index(Type, requete(_, F), Famille) :- !, famille_de_l_index(Type, F, Famille).
famille_de_l_index(Type, F, Famille) :- requetes_iconclass:famille(Type, F, Famille).

entree_de_politique(Type, Requete, LQ, E) :-
    must_be(atom, LQ),
    requetes_iconclass:signature(Type, Requete, Sig),
    (   entree_de_signature(Sig, LQ, E) -> true ; domain_error(requete_approuvable, Requete) ).

entree_de_signature(Sig, LQ, E) :-
    paires_libres_de_signature(Sig, Paires),
    \+ memberchk(paire(_, _, coargumentale), Paires),
    \+ deux_evenements_dans_une_selection(Sig),
    (   Paires == [] -> E = famille_justifiee(Sig, LQ) ; E = famille_justifiee(Sig, LQ, coreference_comprise) ).

% les requêtes mal formées n'ont pas de signature (la compilation les dit invalides) : la règle courante ne les approuve jamais ; celles à
% paire libre coargumentale non plus (1.10 : la distinction doit d'abord être écrite dans la requête)
entrees_de_l_index(Entrees) :-
    findall(E, ( requete_installee(_, L, Ty, Q, _), requetes:bien_formee(Q, []), requetes_iconclass:signature(Ty, Q, Sig),
                 entree_de_signature(Sig, L, E) ), Es),
    sort(Es, Entrees).

requete_installee(N, L, Ty, Q, Famille) :-
    current_predicate(requetes_index:requete_compilee/8),
    requetes_index:requete_compilee(N, L, Ty, Q, _, _, _, Famille),
    Q \== aucune.

approuver_les_requetes :-
    assertz((codage:familles_justifiees(Es) :- familles_d_essai:entrees_de_l_index(Es))).

adaptateur_des_copies_figees :-
    (   predicate_property(codage:famille_justifiee(_), defined) -> true
    ;   assertz((codage:famille_justifiee(Famille) :- familles_d_essai:famille_des_copies_figees(Famille)))
    ).

famille_des_copies_figees(Famille) :-
    findall(Oui, ( requete_installee(_, L, _, Q, Famille0), Famille0 =@= Famille,
                   ( codage:famille_de_requete_justifiee(Famille0, Q, L) -> Oui = true ; Oui = false ) ), Ouis0),
    sort(Ouis0, Ouis),
    (   Ouis = [Oui] -> Oui == true
    ;   Ouis == [] -> existence_error(requete_de_la_famille, Famille)
    ;   domain_error(famille_d_une_seule_approbation, Famille)
    ).
