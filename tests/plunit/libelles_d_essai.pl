/*  Aide des montages (SPEC_VERSIONS, amendement A3) : une notation sans libellé dans aucune langue n'a pas de version qui
    l'établisse. Une notation d'essai reçoit donc un libellé dans UNE seule langue, celle de la requête.

      libelle_d_essai(+N, +LQ)   la notation N a son libellé d'essai en LQ, et nulle part ailleurs ; un libellé posé par cette aide
                                 dans une autre langue est retiré ; un libellé qui ne vient pas d'elle est laissé tel quel.
      declarer_sans_registre     une base d'essai n'a pas de registre des défauts et le DÉCLARE (la déclaration de fidelite.pl, celle d'une base
                                 sans_registre) : sans elle, le moteur refuse d'examiner un statut etabli. libelle_d_essai/2 la pose.
      libeller_les_requetes      libelle_d_essai/2 pour chaque notation de requetes_index:requete_compilee/8. Une notation
                                 compilée dans plusieurs langues est une erreur : le montage doit dire la langue de sa requête.  */
:- module(libelles_d_essai, [ libelle_d_essai/2, libeller_les_requetes/0, declarer_sans_registre/0 ]).
:- dynamic fidelite:registre_absent_declare/0.
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(pairs)).
:- use_module(library(error)).

texte_d_essai('libellé d\'essai').

libelle_d_essai(N, LQ) :-
    must_be(atom, N), must_be(atom, LQ),
    texte_d_essai(T),
    retractall(iconclass:libelle(N, _, T)),
    (   iconclass:libelle(N, _, _) -> true ; assertz(iconclass:libelle(N, LQ, T)) ),
    declarer_sans_registre.

declarer_sans_registre :-
    (   fidelite:registre_absent_declare -> true ; assertz(fidelite:registre_absent_declare) ).

libeller_les_requetes :-
    findall(N-L, requetes_index:requete_compilee(N, L, _, _, _, _, _, _), NLs0), sort(NLs0, NLs),
    group_pairs_by_key(NLs, Groupes),
    forall(member(N-Ls, Groupes),
           (   Ls = [L] -> libelle_d_essai(N, L) ; domain_error(notation_d_essai_d_une_seule_langue, N-Ls) )).
