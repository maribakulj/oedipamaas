/*  Aide des tests (protocole 1.9 ; docs/CHEMIN_COMPLET_2612.md, I-4, I-5) : la politique d'approbation d'un test porte des signatures
    calculées sur les requêtes réellement posées, dans leur langue, jamais une constante.

      famille_de_l_index(+Type, +Formule, -Famille)   la famille (8e argument de requete_compilee/8) telle que l'index la porte :
                                                      requetes_iconclass:famille/3 (Type/NA/Formes), Type-aucune sans suffisante
      entree_de_politique(+Type, +Requete, +LQ, -E)   famille_justifiee(Signature, LQ) de cette requête
      entrees_de_l_index(-Entrees)                    celles de toutes les suffisantes installées dans requetes_index
      approuver_les_requetes                          la politique approuve les requêtes installées AU MOMENT OÙ ELLE EST LUE (la
                                                      clause recalcule : le test peut installer l'index après l'approbation) ; elle se
                                                      retire comme toute clause (retractall(codage:familles_justifiees(_)))

    Les copies figées (tests/plunit/references/sortie_noyau_*.pl.ref) appellent codage:famille_justifiee/1 (la famille de l'index), qui
    n'existe plus : adaptateur_des_copies_figees/0 la pose, au chargement de la copie, sans toucher au fichier ni à son empreinte. Elle
    dit vrai si les requêtes installées de cette famille sont approuvées par la règle courante (codage:famille_de_requete_justifiee/3) ;
    aucune requête de cette famille, ou des réponses différentes entre elles, est une erreur : pas de repli.  */
:- module(familles_d_essai, [ famille_de_l_index/3, entree_de_politique/4, entrees_de_l_index/1, approuver_les_requetes/0,
                              adaptateur_des_copies_figees/0, famille_des_copies_figees/1 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).

famille_de_l_index(Type, aucune, Type-aucune) :- !.
famille_de_l_index(Type, requete(_, F), Famille) :- !, famille_de_l_index(Type, F, Famille).
famille_de_l_index(Type, F, Famille) :- requetes_iconclass:famille(Type, F, Famille).

entree_de_politique(Type, Requete, LQ, famille_justifiee(Sig, LQ)) :-
    must_be(atom, LQ),
    requetes_iconclass:signature(Type, Requete, Sig).

% les requêtes mal formées n'ont pas de signature (la compilation les dit invalides) : la règle courante ne les approuve jamais
entrees_de_l_index(Entrees) :-
    findall(E, ( requete_installee(_, L, Ty, Q, _), requetes:bien_formee(Q, []), entree_de_politique(Ty, Q, L, E) ), Es),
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
