/*  Étude A (fidélité sémantique de la compilation) : mesure, notation par notation et par langue, de ce que la compilation
    garde et de ce qu'elle jette. Prolog (mesure sur les index chargés), pas de Python.

        swipl scripts/01_mesure_par_notation.pl DEPOT BASE ICONCLASS_DATA SORTIE.tsv

    DEPOT            le dépôt (main) : seul oedipamaas/socle/sujets.pl est LU comme texte (les listes de mots fermés sujets:ferme/2,
                     que le compilateur emploie par definitions:mot_ferme/1) et oedipamaas/socle/requetes.pl est chargé (atomes/2).
                     Aucun module du compilateur n'est chargé : la mesure ne passe pas par le code qu'elle mesure.
    BASE             /home/user/donnees/base (requetes_index.pl, libelles_lus.pl) : lecture seule. NE CHARGE PAS le K Iconclass.
    ICONCLASS_DATA   /home/user/donnees/iconclass-data (txt/en, txt/fr : texte brut des libellés)
    SORTIE.tsv       une ligne par (notation, langue) de requetes_index.pl.

    Définitions (toutes déterministes) :
      « définition » d'une ligne  = les parties du libellé que le compilateur lit : origine propre (rang 1) et gabarit (rang > 1)
                                    de libelles_lus:partie/7 ; les parties d'origine attribut (« possible attributes: … ») sont
                                    comptées à part (jamais lues par le compilateur).
      « construction »             = un drapeau, calculé sur les jetons de l'analyse (libelles_lus) et sur les marques de
                                    parenthèses (libelles_lus, 6e argument) ; la liste est dans drapeaux_jetons/3 et marques/3.
      « mot plein perdu »          = un jeton de classe ouverte (NOUN PROPN VERB ADJ ADV NUM INTJ X SYM) qui n'est pas un mot fermé
                                    (mot_ferme/1, copie conforme de definitions:mot_ferme/1), ni un titre, ni du métalangage, et
                                    dont ni la forme, ni le lemme, ni leur singulier naïf (sans accent ni casse) n'est l'un des mots
                                    d'un atome de la condition SUFFISANTE (type, propriete, evenement, nom, relation, role, genre).
                                    Pour une classe, les jetons avant le dernier « : » (la catégorie) sont comptés à part (perdu_cat_*) :
                                    la règle les écarte à dessein (requetes_iconclass:compiler_/7, clause classe).
*/
:- initialization(main, main).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- use_module(library(unicode)).
:- use_module(library(pairs)).
:- use_module(library(ordsets)).

:- dynamic ferme/2, brut/3, vu/2.

main :-
    current_prolog_flag(argv, [Depot, Base, Data, Sortie]),
    charger_ferme(Depot),
    atom_concat(Depot, '/oedipamaas/socle/requetes.pl', Rq), use_module(Rq),
    forall(member(L, [en, fr]), charger_brut(Data, L)),
    atom_concat(Base, '/requetes_index.pl', RI), load_files(RI, [silent(true)]),
    atom_concat(Base, '/libelles_lus.pl', LL), load_files(LL, [silent(true)]),
    setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]), ecrire(S), close(S)).

% --- Les mots fermés : lus dans sujets.pl comme du texte (aucune exécution de ce module) -------------------------------------
charger_ferme(Depot) :-
    atom_concat(Depot, '/oedipamaas/socle/sujets.pl', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_ferme(S), close(S)).
lire_ferme(S) :-
    repeat, catch(read_term(S, T, [syntax_errors(quiet)]), _, T = erreur),
    (   T == end_of_file -> !
    ;   T = (ferme(L, W) :- memberchk(W, Ws)), is_list(Ws) -> forall(member(X, Ws), assertz(ferme(L, X))), fail
    ;   fail
    ).

% --- Les textes bruts (txt/LANGUE/*.txt : « NOTATION|texte ») ---------------------------------------------------------------
charger_brut(Data, L) :-
    format(atom(D), "~w/txt/~w", [Data, L]), directory_files(D, Fs0), msort(Fs0, Fs),
    forall(( member(F, Fs), sub_atom(F, _, _, 0, '.txt'), \+ sub_atom(F, _, _, _, keys), \+ sub_atom(F, _, _, _, shakespeare) ),
           ( directory_file_path(D, F, P),
             setup_call_cleanup(open(P, read, S, [encoding(utf8)]), lire_brut(S, L), close(S)) )).
lire_brut(S, L) :-
    repeat, read_line_to_string(S, Ln),
    (   Ln == end_of_file -> !
    ;   sub_string(Ln, B, 1, A, "|") -> sub_string(Ln, 0, B, _, N0), B1 is B + 1, sub_string(Ln, B1, A, 0, T0),
        atom_string(N, N0), atom_string(T, T0), assertz(brut(N, L, T)), fail
    ;   fail
    ).

% --- Une ligne par (notation, langue) ------------------------------------------------------------------------------------
ecrire(S) :-
    format(S, "N\tL\tfam1\tfam2\ttype\tstatut\tforme\ttop\tnalt\tnat\tpreds\trels\traisons\tdrapeaux\tperdus\tnet\tbrut\tsuff\tnec~n", []),
    % l'index a 4 lignes en double (même notation, même langue, contenu identique : le libellé français est deux fois dans les données) :
    % la première seule est mesurée ; les doublons écartés sont comptés sur la sortie d'erreur
    forall(requetes_index:requete_compilee(N, L, T, Qs, Qn, St, Rs, Fa),
           (   vu(N, L) -> format(user_error, "doublon écarté : ~q ~w~n", [N, L])
           ;   assertz(vu(N, L)), ligne(S, N, L, T, Qs, Qn, St, Rs, Fa) )).

ligne(S, N, L, T, Qs, Qn, St, Rs, Fa) :-
    sub_atom(N, 0, 1, _, F1), ( sub_atom(N, 0, 2, _, F2) -> true ; F2 = F1 ),
    findall(R-O-Net-Ms-Ph, libelles_lus:partie(N, L, R, O, Net, Ms, Ph), Ps),
    (   Qs = requete(_, F) -> forme_de(F, Top, NAlt, NAt, Preds, Rels, Bag) ; Top = aucune, NAlt = 0, NAt = 0, Preds = [], Rels = [], Bag = [] ),
    drapeaux(L, T, Ps, Bag, Top, Fl0, Perdus),
    ( sub_atom(N, B, 1, A, ')'), A > 0, \+ sub_atom(N, 0, _, _, '(+') -> Fl = [notation_suffixe_apres_nom|Fl0] ; Fl = Fl0 ),
    findall(Fn, ( member(R, Rs), functor(R, Fn, _) ), Fns0), sort(Fns0, Fns),
    ( brut(N, L, Brut) -> true ; Brut = '' ),
    ( member(1-propre-Net1-_-_, Ps) -> true ; Net1 = '' ),
    ( Qs = requete(_, F0) -> format(atom(Su), "~q", [F0]) ; Su = aucune ),
    join(Preds, P1), join(Rels, R1), join(Fns, Rn), join(Fl, Fd),
    maplist(perdu_txt, Perdus, Pt), join(Pt, Pj),
    ( Qn = requete(_, Fn0) -> format(atom(Nc), "~q", [Fn0]) ; Nc = aucune ),
    format(S, "~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~d\t~d\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w~n",
           [N, L, F1, F2, T, St, Fa, Top, NAlt, NAt, P1, R1, Rn, Fd, Pj, Net1, Brut, Su, Nc]).

perdu_txt(p(Cat, Pos, Forme), X) :- format(atom(X), "~w:~w:~w", [Cat, Pos, Forme]).
join([], '-') :- !.
join(L, J) :- atomic_list_concat(L, ',', J).

% --- La forme de la requête suffisante --------------------------------------------------------------------------------------
forme_de(F, Top, NAlt, NAt, Preds, Rels, Bag) :-
    (   F = ou(As) -> Top = ou, length(As, NAlt) ; F = et(As) -> Top = et, length(As, NAlt) ; Top = atome, NAlt = 1 ),
    requetes:atomes(F, Xs), pairs_values(Xs, As1), length(As1, NAt),
    findall(P, ( member(A, As1), functor(A, P, _) ), Ps0), sort(Ps0, Preds),
    findall(R, ( member(A, As1), ( A = relation(_, R, _) ; A = role(_, R, _) ), atomic(R) ), Rs0), sort(Rs0, Rels),
    findall(W, ( member(A, As1), mots_d_atome(A, Ws), member(W, Ws) ), Bag0), sort(Bag0, Bag),
    ( Bag == [] -> true ; true ).

mots_d_atome(type(_, T), Ws) :- atom(T), mots_de(T, Ws).
mots_d_atome(propriete(_, T), Ws) :- atom(T), mots_de(T, Ws).
mots_d_atome(evenement(_, T), Ws) :- atom(T), mots_de(T, Ws).
mots_d_atome(genre(T), Ws) :- atom(T), mots_de(T, Ws).
mots_d_atome(relation(_, R, _), Ws) :- atom(R), mots_de(R, Ws).
mots_d_atome(role(_, R, _), [R]) :- atom(R).
mots_d_atome(nom(_, Ks), Ws) :- is_list(Ks), findall(W, ( member(K, Ks), atom(K), mots_de(K, Ws1), member(W, Ws1) ), Ws).

mots_de(T, Ws) :-
    plier(T, F), split_string(F, " -'_", " -'_", Ps0), exclude(==(""), Ps0, Ps), maplist(atom_string, Ws0, Ps),
    maplist(forme_canonique, Ws0, Ws).
% casse et accents ôtés ; « ’ » = « ' »
plier(A, F) :-
    downcase_atom(A, D), atom_string(D, Ds), string_codes(Ds, Cs0), maplist(apostrophe, Cs0, Cs), string_codes(S1, Cs),
    unicode_nfd(S1, S2), string_codes(S2, Cs2), exclude([C]>>( C >= 0x300, C =< 0x36F ), Cs2, Cs3), string_codes(F, Cs3).
apostrophe(0x2019, 0'') :- !.
apostrophe(C, C).
% du, des, d' valent « de » (articles contractés) : un atome « de » couvre « du » et « des »
forme_canonique(W, C) :- ( memberchk(W, [du, des, d]) -> C = de ; C = W ).

% --- Les mots fermés, les titres, le métalangage (copies conformes de definitions.pl / requetes_iconclass.pl) -----------------
mot_ferme(F) :- downcase_atom(F, W0), elision_retiree(W0, W), ( ferme(en, W) ; ferme(fr, W) ; atom_length(W, 1) ), !.
elision_retiree(W0, W) :- ( ( sub_atom(W0, B, 1, 0, '\'') ; sub_atom(W0, B, 1, 0, '’') ), B > 0 -> sub_atom(W0, 0, B, _, W1), elide(W1, W) ; W = W0 ).
elide(d, de) :- !. elide(l, le) :- !. elide(qu, que) :- !. elide(s, se) :- !. elide(n, ne) :- !. elide(j, je) :- !.
elide(m, me) :- !. elide(t, te) :- !. elide(c, ce) :- !. elide(W, W).
titre(F) :- downcase_atom(F, W), memberchk(W, ['st.', st, saint, sainte, ste, 'ste.', 's.']).
metalangage_mot(F) :- downcase_atom(F, W),
    memberchk(W, [other, others, autre, autres, specific, spécifique, various, divers, aspect, aspects, etc]).
alphabetique(F) :- atom_codes(F, Cs), Cs = [C|_], code_type(C, alpha), \+ code_type(C, digit(_)).

% --- Les drapeaux d'une ligne ---------------------------------------------------------------------------------------------
drapeaux(L, Type, Ps, Bag, Top, Fl, Perdus) :-
    findall(R-O-M, member(R-O-_-M-_, Ps), Ms),
    tokens_par_partie(Type, Ps, Toks),
    findall(Fd, ( member(tk(_, _, M, _, _), Toks), drapeaux_jetons(L, M, Fd) ), D1),
    findall(Fd, ( member(R-O-Mq, Ms), memberchk(O, [propre, gabarit]), marques(R, Mq, Fd) ), D2),
    findall(partie_gabarit, ( member(R-gabarit-_, Ms), R > 1 ), D3),
    findall(partie_attribut, member(_-attribut-_, Ms), D4),
    ( Toks = [] -> D5 = [sans_analyse] ; D5 = [] ),
    (   Top == aucune -> Perdus = [], D6 = []
    ;   perdus(L, Toks, Bag, Perdus), drapeaux_perdus(Perdus, D6)
    ),
    append([D1, D2, D3, D4, D5, D6], Fl0), sort(Fl0, Fl).

% les jetons de toutes les parties lues, avec ce qui les entoure : tk(Cat, Rang, Mot, Precedent, Suivant).
% Cat : cat   avant le dernier « : » de la partie 1 d'une CLASSE (la catégorie, que la compilation écarte à dessein :
%                requetes_iconclass:compiler_/7, definitions:defini/2) ;
%        ex    dans un segment « e.g. … » d'une CLASSE (un exemple n'est pas une alternative : definitions:segment_exemple/1) ;
%        hors  tout le reste
tokens_par_partie(Type, Ps, Toks) :-
    findall(tk(Cat, R, M, Pv, Sv), ( member(R-O-_-_-Phrases, Ps), memberchk(O, [propre, gabarit]),
                              member(phrase(Ms), Phrases), derniers_deux_points(Ms, Dp), debuts_exemples(Ms, Exs),
                              append(Ms, [rien], Ms2), append(_, [Pv, M, Sv|_], [rien|Ms2]),
                              M = mot(I, _, _, _, _, _, _, _, _),
                              (   Type == classe, R =:= 1, Dp > 0, I < Dp -> Cat = cat
                              ;   Type == classe, dans_exemple(Exs, Ms, I) -> Cat = ex
                              ;   Cat = hors ) ),
            Toks).
derniers_deux_points(Ms, Dp) :- findall(I, member(mot(I, ':', _, _, _, _, _, _, _), Ms), Is), ( Is == [] -> Dp = 0 ; max_list(Is, Dp) ).

% les débuts de segments-exemples (copie conforme de definitions:segment_exemple/1) : e . g, e.g., ex., p . ex
debuts_exemples(Ms, Is) :- findall(I, ( append(Av, Suite, Ms), segment_exemple(Suite), debut_de_segment(Av), Suite = [mot(I, _, _, _, _, _, _, _, _)|_] ), Is).
debut_de_segment([]) :- !.
debut_de_segment(Av) :- last(Av, mot(_, F, _, _, _, _, _, _, _)), downcase_atom(F, W), memberchk(W, [',', ';', and, or, et, ou, '&']).
segment_exemple([mot(_, E, _, _, _, _, _, _, _), mot(_, '.', _, _, _, _, _, _, _), mot(_, G, _, _, _, _, _, _, _)|_]) :-
    downcase_atom(E, e), downcase_atom(G, g), !.
segment_exemple([mot(_, F, _, _, _, _, _, _, _)|_]) :- downcase_atom(F, W), memberchk(W, ['e.g.', eg, exemple, example, ex]), !.
segment_exemple([mot(_, P, _, _, _, _, _, _, _), mot(_, '.', _, _, _, _, _, _, _), mot(_, E, _, _, _, _, _, _, _)|_]) :-
    downcase_atom(P, p), downcase_atom(E, ex), !.
% I est dans un segment-exemple : depuis un début jusqu'au prochain séparateur
dans_exemple(Exs, Ms, I) :-
    member(D, Exs), D =< I,
    \+ ( member(mot(J, F, _, _, _, _, _, _, _), Ms), J > D, J < I, downcase_atom(F, W), memberchk(W, [',', ';', and, or, et, ou, '&']) ), !.

drapeaux_jetons(L, mot(_, F0, _, C, Tr, _, Rel, _, _), Fd) :-
    downcase_atom(F0, F),
    (   memberchk(F, [and, et, '&']), C == 'CCONJ' -> Fd = coord_et
    ;   memberchk(F, [or, ou]), C == 'CCONJ' -> Fd = coord_ou
    ;   F == 'and/or' -> Fd = coord_et_ou
    ;   F == ',' -> Fd = virgule
    ;   F == ';' -> Fd = point_virgule
    ;   F == ':' -> Fd = deux_points
    ;   memberchk(F, [with, avec]), C == 'ADP' -> Fd = with_avec
    ;   memberchk(F, [of, de, du, des, 'd\'', 'd’']), memberchk(C, ['ADP', 'DET']) -> Fd = of_de
    ;   ( memberchk('Poss'='Yes', Tr) ; Rel == 'nmod:poss' ; memberchk(F, ['\'s', '’s', 's']), C == 'PART' ) -> Fd = possessif
    ;   L == en, F == as, memberchk(C, ['ADP', 'SCONJ']) -> Fd = as_comme
    ;   L == fr, F == comme -> Fd = as_comme
    ;   L == fr, F == en, C == 'ADP' -> Fd = en_prep_fr
    ;   memberchk(F, [in, on, at, before, behind, under, near, beside, dans, sur, devant, derrière, sous, près]), C == 'ADP' -> Fd = prep_lieu
    ;   memberchk(F, [after, après]) -> Fd = prep_apres
    ;   memberchk(F, [by, par]), C == 'ADP' -> Fd = prep_agent
    ;   ( memberchk('PronType'='Rel', Tr) ; sub_atom(Rel, _, _, _, relcl) ; memberchk(F, [who, whom, whose, which, qui, dont, 'où', lequel, laquelle]) ) -> Fd = relatif
    ;   ( negation_lex(F) ; sub_atom(F, 0, 4, _, 'non-') ) -> Fd = negation_lex
    ;   ( C == 'NUM' ; nombre_en_lettres(F) ), \+ ref_num(F) -> Fd = nombre
    ;   ref_num(F) -> Fd = ref_numerique
    ;   quantificateur(F) -> Fd = quantificateur
    ;   C == 'ADV', \+ mot_ferme(F) -> Fd = adverbe
    ;   ( memberchk('VerbForm'='Part', Tr) ; memberchk('VerbForm'='Ger', Tr) ) -> Fd = participe
    ;   memberchk(F, ['\'', '‘', '’', '"', '“', '”']) -> Fd = guillemets
    ).
drapeaux_jetons(_, mot(_, F, _, _, _, _, Rel, _, _), Fd2) :-       % drapeaux additionnels (non exclusifs du premier)
    ( sub_atom(Rel, 0, 5, _, appos), Fd2 = apposition ; memberchk(F, ['\'', '‘', '"', '“']), Fd2 = guillemets ).

negation_lex(W) :- memberchk(W, [without, sans, no, not, never, none, nor, neither, absent, absente, missing, except, excluding,
    nothing, jamais, aucun, aucune, ni, sauf, hors, pas, ne, nul, nulle, point]).
quantificateur(W) :- memberchk(W, [all, every, each, both, several, many, some, any, few, different, tout, toute, tous, toutes,
    chaque, plusieurs, quelques, différents, différentes, certains, certaines, diverses]).
nombre_en_lettres(W) :- memberchk(W, [two, three, four, five, six, seven, eight, nine, ten, eleven, twelve, thirteen, fourteen,
    fifteen, sixteen, twenty, thirty, forty, fifty, hundred, thousand, deux, trois, quatre, cinq, sept, huit, neuf,
    dix, onze, douze, treize, quatorze, quinze, seize, vingt, trente, quarante, cinquante, cent, mille]).
% une référence numérique : un jeton qui contient un chiffre (« 6-12 », « 16:1-13 », « 1 », « 1000 ») sauf s'il est un mot
ref_num(F) :- atom_codes(F, Cs), member(C, Cs), code_type(C, digit(_)), !.

% --- Les marques de parenthèses ---------------------------------------------------------------------------------------------
% R = 1 : la partie propre (le compilateur lit les « facultatif » pleins : parentheses_non_lues/3 ; il ne lit que celles-là)
% R > 1 : une partie de gabarit : aucune parenthèse n'y est lue (exceptées celles du préfixe « R = 1 »)
marques(R, Ms, Fd) :-
    member(M, Ms), marque_nom(M, K), ( R =:= 1 -> Pre = m_ ; Pre = mg_ ), atom_concat(Pre, K, Fd).
marque_nom(facultatif(C), K) :- !, ( facultatif_plein(C) -> K = facultatif_plein ; K = facultatif_vide ).
marque_nom(renvoi(ripa), renvoi_ripa) :- !.
marque_nom(M, K) :- functor(M, K, _).
% copie de definitions:mots_de_parenthese/3 (les mots pleins d'une parenthèse en minuscules)
facultatif_plein(C) :-
    split_string(C, " ,;:/", " ,;:/.()'", Ps), exclude(==(""), Ps, Ps1),
    member(P0, Ps1), atom_string(P, P0), \+ mot_ferme(P), alphabetique(P), \+ metalangage_mot(P), !.

% --- Les mots pleins perdus ----------------------------------------------------------------------------------------------------
ouvert(C) :- memberchk(C, ['NOUN', 'PROPN', 'VERB', 'ADJ', 'ADV', 'NUM', 'INTJ', 'X', 'SYM']).

perdus(L, Toks, Bag, Perdus) :-
    findall(p(Cat, C, F), ( member(tk(Cat, _, M, Pv, Sv), Toks), M = mot(_, F, Lem, C, _, _, _, _, _),
                            plein(M), \+ couvert(Bag, F, Lem), \+ soude(Bag, Pv, M, Sv), \+ radical_verbal(Bag, C, F) ), Ps0),
    findall(p(Cat, adp, F), ( member(tk(Cat, _, M, _, _), Toks), M = mot(_, F, _, 'ADP', _, _, Rel, _, _), memberchk(Rel, [case, mark, fixed]),
                              \+ adp_couvert(L, Bag, F) ), Ps1),
    append(Ps0, Ps1, Perdus).
% un composé écrit soudé dans la requête (« game bag » : gamebag, « cuff link » : cufflink) couvre ses deux mots
soude(Bag, Pv, M, Sv) :-
    (   mot_plie(Pv, A), mot_plie(M, B), atom_concat(A, B, X), ord_memberchk(X, Bag)
    ;   mot_plie(M, A), mot_plie(Sv, B), atom_concat(A, B, X), ord_memberchk(X, Bag) ), !.
% la forme fléchie d'un verbe (« forging », « marred », « stripped » : le lemme que la requête porte est corrigé par WordNet) : un mot de la
% requête qui est le début de la forme (au plus une lettre de moins que le plus court) couvre le verbe. Appliqué aux seuls VERB.
radical_verbal(Bag, 'VERB', F) :-
    plier(F, Ff), atom_string(A, Ff), member(W, Bag), atom_length(W, Lw), Lw >= 3, atom_length(A, La), La - Lw =< 5, La >= Lw - 1,
    prefixe_commun(W, A, K), K >= Lw - 1, !.
prefixe_commun(W, A, K) :- atom_codes(W, Cw), atom_codes(A, Ca), commun(Cw, Ca, 0, K).
commun([X|Xs], [X|Ys], K0, K) :- !, K1 is K0 + 1, commun(Xs, Ys, K1, K).
commun(_, _, K, K).
mot_plie(mot(_, F, _, _, _, _, _, _, _), A) :- plier(F, S), atom_string(A, S).

plein(mot(_, F, _, C, _, _, _, _, _)) :-
    ( ouvert(C) -> true ; fail ),
    \+ titre(F), \+ metalangage_mot(F),
    (   C == 'NUM', ref_num(F) -> true
    ;   \+ mot_ferme(F), ( alphabetique(F) -> true ; fail )
    ).

couvert(Bag, F, Lem) :-
    plier(F, Ff), plier(Lem, Fl),
    (   candidat(Ff, Bag) ; candidat(Fl, Bag) ), !.
candidat(Texte, Bag) :-
    split_string(Texte, " -'_", " -'_", Ps0), exclude(==(""), Ps0, Ps), Ps \== [],
    atom_string(Tout, Texte),
    (   forme_canonique(Tout, Tc), ord_memberchk(Tc, Bag)
    ;   Ps = [_|_], maplist(piece_couverte(Bag), Ps) ).
piece_couverte(Bag, P) :- atom_string(A, P), forme_canonique(A, Ac), ( ord_memberchk(Ac, Bag) ; singulier(Ac, S), ord_memberchk(S, Bag) ), !.
singulier(W, S) :- atom_concat(R, ies, W), atom_concat(R, y, S).
singulier(W, S) :- atom_concat(S, es, W), S \== ''.
singulier(W, S) :- atom_concat(S, s, W), \+ atom_concat(_, ss, W), S \== ''.
singulier(W, S) :- atom_concat(S, x, W), S \== ''.
singulier(W, S) :- atom_concat(R, aux, W), atom_concat(R, al, S).

% une préposition est rendue si elle est un mot d'un atome (relation, composé), ou si elle se lit comme un rôle présent (les cas de
% interpretation.pl : lieu_case, instrument_case, agent_case)
adp_couvert(_, Bag, F) :- downcase_atom(F, F0), elision_retiree(F0, F1), plier(F1, Ff), atom_string(A, Ff), forme_canonique(A, Ac), ord_memberchk(Ac, Bag), !.
adp_couvert(L, Bag, F) :- downcase_atom(F, F0), elision_retiree(F0, F1), plier(F1, Ff), atom_string(A, Ff), role_de_cas(L, A, Ro), ord_memberchk(Ro, Bag), !.
role_de_cas(_, A, lieu) :- memberchk(A, [dans, sur, devant, derriere, sous, pres, in, on, before, behind, under, near, at, beside]).
role_de_cas(_, A, instrument) :- memberchk(A, [avec, with]).
role_de_cas(_, A, agent) :- memberchk(A, [par, by]).

prefixe_perdu(hors, perdu_). prefixe_perdu(cat, perdu_cat_). prefixe_perdu(ex, perdu_ex_).
% les drapeaux perdu_* (hors catégorie) et perdu_cat_* (avant le deux-points d'une classe)
drapeaux_perdus(Perdus, Fl) :-
    findall(Fd, ( member(p(Cat, Pos, _), Perdus), cat_pos(Pos, K), prefixe_perdu(Cat, Pre), atom_concat(Pre, K, Fd) ), Fl0),
    (   member(p(hors, Pos, _), Perdus), Pos \== adp -> Fl1 = [perdu_plein] ; Fl1 = [] ),
    (   member(p(hors, Pos, _), Perdus), memberchk(Pos, ['NOUN', 'VERB', 'ADJ']) -> Fl2 = [perdu_nva] ; Fl2 = [] ),
    append([Fl0, Fl1, Fl2], Fl).
cat_pos('NOUN', nom). cat_pos('PROPN', propre). cat_pos('VERB', verbe). cat_pos('ADJ', adj). cat_pos('ADV', adv).
cat_pos('NUM', num). cat_pos(adp, prep).
cat_pos(P, autre) :- \+ memberchk(P, ['NOUN', 'PROPN', 'VERB', 'ADJ', 'ADV', 'NUM', adp]).
