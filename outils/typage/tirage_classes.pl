/*  La sélection du tirage L1 (docs/SENS_LIBELLE_PAR_L_ARBRE.md, §4) : déterministe par la graine, par classes de décision,
    stratifiée par division. Pur : aucune lecture de fichier.

    fix(L, Id, Classe, Division) : une fixation (L = en | fr ; Id : clé stable ; Classe : la classe de décision).
    classes(+Graine, +Fixations, -Classes) : cl(L, Classe, Representant-Division, Effectif), le représentant étant la fixation
    de plus petit hachage.
    tirer(+Graine, +NParLangue, +Classes, -Tirees, -Quotas) : par langue, NParLangue classes (une langue trop courte est
    complétée par l'autre), réparties entre les divisions au prorata des classes (plus forts restes).  */
:- module(tirage_classes, [ classes/3, tirer/5, hachage/3, quotas_par_division/3 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(yall)).
:- use_module(library(error)).
:- use_module(library(sha)).

% le hachage d'un terme, à la graine : une suite hexadécimale
hachage(Graine, T, H) :-
    must_be(integer, Graine),
    must_be(ground, T),
    format(atom(A), "~d ~q", [Graine, T]),
    sha_hash(A, Octets, [algorithm(sha256), encoding(utf8)]),
    hex_bytes(H, Octets).

classes(Graine, Fixations, Classes) :-
    must_be(list, Fixations),
    ( Fixations \== [] -> true ; domain_error(ensemble_non_vide, fixations) ),
    findall((L-C)-(H-(Id-Div)),
            ( member(fix(L, Id, C, Div), Fixations), hachage(Graine, representant-Id, H) ),
            Paires0),
    sort(Paires0, Paires),
    length(Fixations, NF), ( length(Paires, NF) -> true ; domain_error(fixations_distinctes, Fixations) ),
    group_pairs_by_key(Paires, Groupes),
    maplist([(L-C)-Vs, cl(L, C, R, N)]>>( Vs = [_-R|_], length(Vs, N) ), Groupes, Classes).

% quotas_par_division(+Effectifs : [Division-N], +Total, -Quotas : [Division-Q]) : plus forts restes ; Total =< la somme
quotas_par_division(Effectifs, Total, Quotas) :-
    must_be(nonneg, Total),
    pairs_values(Effectifs, Ns), sum_list(Ns, Somme),
    ( Total =< Somme -> true ; domain_error(total_au_plus_la_somme, Total) ),
    findall(q(D, Base, Reste),
            ( member(D-N, Effectifs), Base is (Total * N) // Somme, Reste is (Total * N) mod Somme ),
            Qs),
    findall(B, member(q(_, B, _), Qs), Bs), sum_list(Bs, SB), K is Total - SB,
    findall(Cle-D, ( member(q(D, _, R), Qs), Cle = k(M, D), M is -R ), CD0), sort(CD0, CD),
    pairs_values(CD, Ordre), length(Sup, K), append(Sup, _, Ordre),
    findall(D-Q, ( member(q(D, B, _), Qs), ( memberchk(D, Sup) -> Q is B + 1 ; Q = B ) ), Quotas).

tirer(Graine, NParLangue, Classes, Tirees, quotas(Qen-Qfr, ParDivision)) :-
    must_be(positive_integer, NParLangue),
    include([cl(en, _, _, _)]>>true, Classes, En), include([cl(fr, _, _, _)]>>true, Classes, Fr),
    length(En, Den), length(Fr, Dfr), length(Classes, Tout),
    ( Den + Dfr =:= Tout -> true ; domain_error(langues, Classes) ),
    Qen0 is min(NParLangue, Den), Qfr0 is min(NParLangue, Dfr),
    Qen is min(Den, Qen0 + NParLangue - Qfr0), Qfr is min(Dfr, Qfr0 + NParLangue - Qen0),
    tirer_langue(Graine, Qen, En, Ten, Pen), tirer_langue(Graine, Qfr, Fr, Tfr, Pfr),
    append(Ten, Tfr, Tirees), append(Pen, Pfr, ParDivision).

tirer_langue(_, 0, _, [], []) :- !.
tirer_langue(Graine, Q, Classes, Tirees, ParDivision) :-
    findall(D-(H-C), ( member(C, Classes), C = cl(L, Cl, _-D, _), hachage(Graine, classe-L-Cl, H) ), P0),
    msort(P0, P), group_pairs_by_key(P, Groupes),
    maplist([D-Cs, D-N]>>length(Cs, N), Groupes, Effectifs),
    quotas_par_division(Effectifs, Q, Quotas),
    findall(Choisies,
            ( member(D-Cs, Groupes), memberchk(D-QD, Quotas), length(Pris, QD), append(Pris, _, Cs),
              pairs_values(Pris, Choisies) ),
            Listes),
    append(Listes, Tirees),
    Classes = [cl(Lang, _, _, _)|_],
    findall(div(Lang, D, N, QD), ( member(D-N, Effectifs), memberchk(D-QD, Quotas) ), ParDivision).
