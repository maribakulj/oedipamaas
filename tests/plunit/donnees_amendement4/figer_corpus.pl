/*  Figeage du corpus du test de monotonie de l'amendement 4 (docs/CHANTIER_R.md, § 4.5, « Amendement 4 bis »).
    Usage :  swipl figer_corpus.pl -- TEST_D0B_DR_IMPL CE_PL NOUVELLES_PHRASES SORTIE
    - TEST_D0B_DR_IMPL : le fichier tests/plunit/test_d0b_dr_impl.pl tel qu'au commit b7b65250 (git show b7b65250:tests/plunit/test_d0b_dr_impl.pl) ;
      on en extrait chaque clause  nom(Ws) :- Ws = [w(...), ...]  (analyse en dépendances écrite à la main) et le texte du commentaire « ... » qui la précède ;
    - CE_PL : les contre-exemples de la revue ciblée (clauses ce/4) ;
    - NOUVELLES_PHRASES : nouvelles_phrases.pl (ce dossier) ;
    - SORTIE : corpus.pl (une clause phrase(Id, Origine, Langue, Texte, Ws) par phrase).
    La langue est déduite des mots de l'analyse (mots-outils distinctifs) ; l'orchestrateur relit la liste (sortie standard). Aucune sortie du moteur n'entre ici. */
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(readutil)).

main :-
    current_prolog_flag(argv, [Tests, Ce, Nouvelles, Sortie|_]),
    lire_termes(Tests, TermesT),
    findall(phrase(Id, d0b_dr, La, Texte, Ws),
            ( member(t(H :- (Ws0 = Ws), Cs), TermesT), H =.. [Id, Ws0], Ws0 = Ws1, Ws = Ws1, is_list(Ws), Ws = [w(_,_,_,_,_,_)|_],
              texte_du_commentaire(Cs, Id, Ws, Texte), langue(Ws, La) ), PT),
    findall(phrase(Id, d0b_dr, La, Texte, Ws),
            ( member(t((H :- Corps), _), TermesT), ( H = test(Id) ; H = test(Id, _) ), atom(Id), conj_liste(Corps, Gs),
              analyse_en_ligne(Gs, none, Texte, Ws), langue(Ws, La) ), PI),
    lire_termes(Ce, TermesC),
    findall(phrase(Id, ce_revue, La, Texte, Ws), ( member(t(ce(Id, La, Texte, Ws), _), TermesC) ), PC),
    lire_termes(Nouvelles, TermesN),
    findall(phrase(Id, nouvelle, La, Texte, Ws), ( member(t(nouvelle(Id, La, Texte, Ws0), _), TermesN), maplist(etendre, Ws0, Ws) ), PN),
    append([PT, PI, PC, PN], Tous),
    verifier(Tous),
    setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
        ( format(S, "% Corpus figé du test de monotonie de l'amendement 4 (généré par figer_corpus.pl ; ne pas modifier à la main).~n:- encoding(utf8).~n", []),
          forall(member(P, Tous), format(S, "~q.~n", [P])) ),
        close(S)),
    length(PT, NT), length(PI, NI), length(PC, NC), length(PN, NN),
    format("phrases : ~w (clauses ws_) + ~w (en ligne) des tests D0-b/D-r, ~w de la revue, ~w nouvelles~n", [NT, NI, NC, NN]),
    forall(member(phrase(Id, O, La, Tx, _), Tous), format("~w ~w ~w ~w~n", [O, La, Id, Tx])).

conj_liste((A, B), L) :- !, conj_liste(A, LA), conj_liste(B, LB), append(LA, LB, L).
conj_liste(G, [G]).
% les analyses écrites dans le corps d'un test : « T = 'texte', Ws = [w(...), ...] » (le texte est celui du dernier T = atome rencontré)
analyse_en_ligne([G|Gs], _, Texte, Ws) :- G = (_ = T), atom(T), !, analyse_en_ligne(Gs, T, Texte, Ws).
analyse_en_ligne([G|Gs], T0, Texte, Ws) :- G = (_ = L), is_list(L), L = [w(_,_,_,_,_,_)|_], T0 \== none,
    ( Texte = T0, Ws = L ; analyse_en_ligne(Gs, T0, Texte, Ws) ).
analyse_en_ligne([_|Gs], T0, Texte, Ws) :- analyse_en_ligne(Gs, T0, Texte, Ws).

etendre(f(F, L, C, H, R), w(F, L, C, [], H, R)).
etendre(fv(F, L, H, R), w(F, L, 'VERB', ['Mood'='Ind','Tense'='Pres','VerbForm'='Fin'], H, R)).
etendre(fvp(F, L, H, R), w(F, L, 'VERB', ['Mood'='Ind','Tense'='Past','VerbForm'='Fin'], H, R)).

lire_termes(Fichier, Termes) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_flux(S, Termes), close(S)).
lire_flux(S, Termes) :-
    catch(read_term(S, T, [comments(Cs), term_position(P), syntax_errors(quiet)]), _, (T = '$erreur', Cs = [], P = '$stream_position'(0,0,0,0))),
    (   T == end_of_file -> Termes = []
    ;   stream_position_data(char_count, P, Debut),
        Termes = [t(T, Cs-Debut)|R], lire_flux(S, R) ).

% le commentaire « ... » qui précède : celui dont la position est la plus proche avant le terme
texte_du_commentaire(Cs-Debut, _, _, Texte) :-
    findall(Pos-Tx, ( member(Pos0-Str, Cs), stream_position_data(char_count, Pos0, Pos), Pos < Debut, citation(Str, Tx) ), L0),
    L0 \== [], !, keysort(L0, L1), last(L1, _-Texte0), atom_string(Texte, Texte0).
texte_du_commentaire(_, Id, _, _) :- format(user_error, "pas de texte pour ~w~n", [Id]), fail.

% la première citation « ... » de la dernière ligne du commentaire qui en contient une (un bloc de lignes % consécutives forme un seul commentaire)
citation(Str, Tx) :-
    split_string(Str, "\n", "", Lignes), include([L]>>sub_string(L, _, _, _, "« "), Lignes, Avec), Avec \== [], last(Avec, Ligne),
    sub_string(Ligne, B, _, _, "« "), !, B1 is B + 2, sub_string(Ligne, B1, _, 0, Reste),
    sub_string(Reste, A, _, _, " »"), !, sub_string(Reste, 0, A, _, Tx).

langue(Ws, La) :-
    findall(1, ( member(w(F, L, _, _, _, _), Ws), ( fr_mot(F) ; fr_mot(L) ) ), Fr), length(Fr, NF),
    findall(1, ( member(w(F, L, _, _, _, _), Ws), ( en_mot(F) ; en_mot(L) ) ), En), length(En, NE),
    ( NF > NE -> La = fr ; NE > NF -> La = en ; La = en ).
fr_mot(M) :- memberchk(M, [le, la, les, un, une, des, du, au, aux, selon, 'à', est, qui, 'l\'', 'd\'', 'Portrait', 'Il', 'Elle', 'Au', 'Le', 'La', 'Un', 'Une', 'Selon', 'On', on, il, elle, y, 'parmi', 'sur', par, pour, 'dans', 'après', 'd\'après']).
en_mot(M) :- memberchk(M, [the, a, an, of, to, with, by, is, was, who, he, she, we, for, from, after, in, 'The', 'A', 'An', 'According', 'In', 'He', 'We', 'On']).

verifier(Tous) :-
    findall(Id, member(phrase(Id, _, _, _, _), Tous), Ids), sort(Ids, Us), length(Ids, N), length(Us, N0),
    ( N == N0 -> true ; format(user_error, "identifiants en double~n", []), halt(2) ).
:- initialization((main, halt)).
