% S4 : la règle « hierarchie » (compilation.pl, choisir/5, 2e clause) : qui la licencie, ce qu'elle garde.
:- consult(charger).
:- use_module(library(random)).
hier(L, N, W, Ss) :- definitions_index:sens(N, L, W, Ss, Os), memberchk(hierarchie, Os), \+ memberchk(bilingue, Os), Ss \== [].
cands(L, W, Cs) :- findall(S, compilation:sens_lex(L, W, _, S), C0), sort(C0, Cs).
% les mots d'ancêtres dont un sens couvre un sens gardé, et la profondeur (nombre d'ancêtres) de l'ancêtre
licences(N, L, Ss, Ls) :-
    findall(A-Wa-Sa, ( arbre:ancetre(N, A), compilation:mots_de(A, L, WsA), member(Wa, WsA), compilation:sens_lex(L, Wa, _, Sa),
                       once(( member(S, Ss), compilation:sous_sens(S, Sa) )) ), L0), sort(L0, Ls).
lexfiles(Ss, Lfs) :- findall(Lf, ( member(S, Ss), wordnet:lexfile(S, Lf) ), L0), sort(L0, Lfs).
nom1(S, W) :- ( wordnet:s(S, 1, W, _, _, _) -> true ; W = '?' ).
main :-
    forall(member(L, [en, fr]),
      ( aggregate_all(count, hier(L, _, _, _), T),
        aggregate_all(count, ( hier(L, _, W, [_]), cands(L, W, [_,_|_]) ), F),
        aggregate_all(count, ( hier(L, _, _, Ss), lexfiles(Ss, [_,_|_]) ), H),
        format("~w : ~d entrées « hierarchie » seule ; réduites à un sens ~d ; gardés sur plusieurs lexfiles ~d~n", [L, T, F, H]) )),
    set_random(seed(11)),
    findall(N-W-Ss, ( hier(en, N, W, Ss), Ss = [_], cands(en, W, [_,_|_]) ), Xs), random_permutation(Xs, P),
    length(Pk, 25), append(Pk, _, P),
    format("~nÉchantillon (graine 11) de 25 fixations « hierarchie » en anglais :~n", []),
    forall(member(N-W-[S], Pk),
      ( iconclass:libelle(N, en, Lb), nom1(S, Ws), wordnet:lexfile(S, Lf), cands(en, W, Cs), length(Cs, NC),
        licences(N, en, [S], Ls), findall(Wa/Sn, ( member(_-Wa-Sa, Ls), nom1(Sa, Sn) ), Lic0), sort(Lic0, Lic),
        format("  ~w « ~w » : ~q -> ~w (~w, ~w) sur ~d ; licencié par ~w~n", [N, Lb, W, S, Ws, Lf, NC, Lic]) )).
:- initialization((main, halt)).
