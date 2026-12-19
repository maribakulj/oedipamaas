/*  domaine.pl : le domaine D de la règle renforcee(variantes_virgule) (F-34), évalué sur les lignes candidates
    (extraire.pl), et les sources de l'option (c). Lecture seule ; aucune connaissance K n'est chargée.

        swipl -q -f none domaine.pl -- CANDIDATES MOTS_CLES_ET_LIBELLES SORTIE_DIR

    Définitions (PREUVE_VARIANTES_VIRGULE.md, § 3) :
      paire M1b     : meme(X, Y) de Q_s, X et Y ont chacun au moins un atome type/2 (motifs.pl, M1b) ;
      paire commune : paire M1b dont ni X ni Y n'a d'atome nom/2 ; sinon paire « nom » (relève de M1) ;
      X, Y          : pris dans l'ordre du libellé (comme C16, C17 : P-3, P-10) ;
      D(X, Y)       : d1 à d9 (ci-dessous) ;
      ligne dans D  : ligne compilee dont toutes les paires communes sont dans D, et qui en a au moins une.
    Le jeton est t(P, I, Forme, Lemme, Pos, Tete, Dep) (lecture brute ; pour une ligne compilee, la lecture corrigée n'en diffère
    que par des lemmes verbaux : D ne lit aucun lemme). */
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(occurs)).
:- use_module(library(aggregate)).
:- use_module(library(random)).
:- dynamic cand/9, mot_cle/3, libelle/3, participes/3, type_ligne/3.

% ---------------------------------------------------------------- positions et jetons
pos(V, P, I) :- atom(V), atomic_list_concat([K, A, B], '_', V), memberchk(K, [e, v]),
    catch((atom_number(A, P), atom_number(B, I)), _, fail), integer(P), integer(I).
ordre(VX, VY, VA, VB) :- ( pos(VX, P, I), pos(VY, P, J), J < I -> VA = VY, VB = VX ; VA = VX, VB = VY ).
jeton(Ts, P, I, T) :- memberchk(t(P, I, F, Le, Pos, H, D), Ts), T = t(P, I, F, Le, Pos, H, D).
base(D, B) :- ( sub_atom(D, Bf, _, _, ':') -> sub_atom(D, 0, Bf, _, B) ; B = D ).
enfants(Ts, P, I, Ks) :- findall(K, member(t(P, K, _, _, _, I, _), Ts), Ks).
descendants(Ts, P, I, Ds) :- enfants(Ts, P, I, Ks), foldl([K, A0, A]>>( descendants(Ts, P, K, Dk), append(A0, [K|Dk], A) ), Ks, [], Ds).
minus(F, W) :- downcase_atom(F, W).

% ---------------------------------------------------------------- paires
paires_m1b(Qs, Ps) :-
    findall(A-B, ( sub_term(meme(v(X), v(Y)), Qs), sub_term(type(v(X), _), Qs), sub_term(type(v(Y), _), Qs), ordre(X, Y, A, B) ), Ps0),
    sort(Ps0, Ps).
a_nom(Qs, V) :- sub_term(nom(v(V), _), Qs), !.
commune(Qs, X-Y) :- \+ a_nom(Qs, X), \+ a_nom(Qs, Y).
nb_meme(Qs, V, N) :- aggregate_all(count, ( sub_term(meme(v(A), v(B)), Qs), ( A == V ; B == V ) ), N).

% ---------------------------------------------------------------- D(X, Y) : la première condition qui échoue, ou dans_d
%   d1 positions : X et Y ont une position (e_P_I), dans la même phrase, X avant Y
%   d2 identite_unique : X et Y figurent chacun dans un seul meme de Q_s
%   d3 appos : le jeton de Y a pour tête X et pour relation appos (ou appos:…)
%   d4 virgule : le jeton qui suit X est « , » (PUNCT) et tout jeton entre la virgule et Y a Y pour tête
%   d5 racine : X est la racine de sa phrase (tête 0)
%   d6 premier_terme_nu : tout dépendant de X autre que Y est un déterminant (det) ou une ponctuation (punct)
%   d7 second_terme : tout dépendant direct de Y est det, amod (ADJ, non participe), nummod, compound, flat, punct, ou nmod introduit
%      seulement par de, d', du, des, of (le génitif propre de Y) ; toute autre dépendance (acl, nmod en à, in, avec…, appos, conj…) exclut
%   d8 sous_arbre_de_y : tout jeton de la phrase après Y appartient au sous-arbre de Y ou est une ponctuation finale
%   d9 langue : fr ou en (les deux langues du moteur)
%   conditions de ligne (contexte posé par ligne_contexte/3) :
%   d10 sans_f5a : la ligne ne porte aucune note limite_necessaire(_) (F-5 (a) n'a pas changé Q_n)
%   d11 scene : la requête est de type scene (Q_n est la conjonction plate des types et des noms)
%   d12 positions : toute variable de Q_s a une position (e_P_I ou v_P_I : ni aspect, ni variable héritée sans mot)
ligne_contexte(N, L, Rs) :- ( type_ligne(N, L, Ty) -> true ; Ty = inconnu ), b_setval(ligne, ctx(Ty, Rs)).
sans_f5a :- b_getval(ligne, ctx(_, Rs)), \+ memberchk(limite_necessaire(_), Rs).
de_type_scene :- b_getval(ligne, ctx(scene, _)).
toutes_positionnees(Qs) :- forall(sub_term(v(V), Qs), pos(V, _, _)).
condition_d(L, Qs, Ts, X-Y, R) :-
    (   \+ ( pos(X, P, I), pos(Y, P, J), I < J ) -> R = d1_positions
    ;   pos(X, P, I), pos(Y, P, J),
        (   \+ ( nb_meme(Qs, X, 1), nb_meme(Qs, Y, 1) ) -> R = d2_identite_unique
        ;   \+ ( jeton(Ts, P, J, t(_, _, _, _, _, I, DY)), base(DY, appos) ) -> R = d3_appos
        ;   \+ virgule(Ts, P, I, J) -> R = d4_virgule
        ;   \+ jeton(Ts, P, I, t(_, _, _, _, _, 0, _)) -> R = d5_racine
        ;   \+ premier_terme_nu(Ts, P, I, J) -> R = d6_premier_terme_nu
        ;   \+ second_terme(Ts, P, J) -> R = d7_second_terme
        ;   \+ sous_arbre_final(Ts, P, J) -> R = d8_sous_arbre_de_y
        ;   \+ memberchk(L, [fr, en]) -> R = d9_langue
        ;   \+ sans_f5a -> R = d10_sans_f5a
        ;   \+ de_type_scene -> R = d11_scene
        ;   \+ toutes_positionnees(Qs) -> R = d12_positions
        ;   R = dans_d
        )
    ).

virgule(Ts, P, I, J) :-
    I1 is I + 1, I1 < J, jeton(Ts, P, I1, t(_, _, ',', _, 'PUNCT', _, _)),
    forall(( between(I1, J, K), K > I1, K < J ), jeton(Ts, P, K, t(_, _, _, _, _, J, _))).

premier_terme_nu(Ts, P, I, J) :-
    forall(( member(t(P, K, _, _, Pos, I, D), Ts), K \== J ),
           ( base(D, B), memberchk(B, [det, punct]) -> true
           ; Pos == 'ADJ', base(D, amod), \+ participe(P, K), \+ ( member(t(P, _, _, _, _, K, Dk), Ts), base(Dk, Bk), Bk \== punct ) )).

second_terme(Ts, P, J) :-
    forall(member(t(P, K, _, _, Pos, J, D), Ts), dependant_admis(Ts, P, K, Pos, D)).
dependant_admis(_, _, _, _, D) :- base(D, B), memberchk(B, [det, nummod, compound, flat, punct]), !.
dependant_admis(Ts, P, K, 'ADJ', D) :- base(D, amod), \+ participe(P, K), \+ ( member(t(P, _, _, _, _, K, Dk), Ts), base(Dk, B), B \== punct ), !.
dependant_admis(Ts, P, K, Pos, D) :-
    memberchk(Pos, ['NOUN', 'PROPN']), base(D, nmod),
    findall(W, ( member(t(P, _, F, _, 'ADP', K, Dc), Ts), base(Dc, case), minus(F, W) ), Cs),
    findall(W, ( member(t(P, _, F, _, 'DET', K, Dd), Ts), base(Dd, det), minus(F, W), memberchk(W, [du, des]) ), Gs),
    (   Cs \== [] -> forall(member(W, Cs), memberchk(W, [de, 'd\'', 'd’', du, des, of])) ; Gs \== [] ).
participe(P, K) :- b_getval(participes, Ps), memberchk(P-K, Ps).

sous_arbre_final(Ts, P, J) :-
    descendants(Ts, P, J, Ds),
    forall(( member(t(P, K, _, _, Pos, _, _), Ts), K > J ), ( memberchk(K, Ds) ; Pos == 'PUNCT' )).


% toutes les conditions qui échouent (pour la mesure : les causes ne s'excluent pas)
echecs_d(L, Qs, Ts, X-Y, Rs) :-
    (   \+ ( pos(X, P, I), pos(Y, P, J), I < J ) -> Rs = [d1_positions]
    ;   pos(X, P, I), pos(Y, P, J),
        findall(R, ( member(R-G, [ d2_identite_unique-( nb_meme(Qs, X, 1), nb_meme(Qs, Y, 1) ),
                                   d3_appos-( jeton(Ts, P, J, t(_, _, _, _, _, I, DY)), base(DY, appos) ),
                                   d4_virgule-virgule(Ts, P, I, J),
                                   d5_racine-jeton(Ts, P, I, t(_, _, _, _, _, 0, _)),
                                   d6_premier_terme_nu-premier_terme_nu(Ts, P, I, J),
                                   d7_second_terme-second_terme(Ts, P, J),
                                   d8_sous_arbre_de_y-sous_arbre_final(Ts, P, J),
                                   d9_langue-memberchk(L, [fr, en]),
                                   d10_sans_f5a-sans_f5a, d11_scene-de_type_scene, d12_positions-toutes_positionnees(Qs) ]),
                     \+ call(G) ), Rs)
    ).

% ---------------------------------------------------------------- classement d'une ligne
%   hors_f34_nom : aucune paire commune (toutes les paires M1b ont un nom propre d'un côté : M1)
%   dans_d      : au moins une paire commune, toutes dans D
%   hors_d(R)   : une paire commune hors de D ; R est la condition de la première (dans l'ordre des paires)
classe_ligne(L, Qs, Ts, C, Details) :-
    paires_m1b(Qs, Ps), include(commune(Qs), Ps, Pc),
    findall(X-Y-R, ( member(X-Y, Pc), condition_d(L, Qs, Ts, X-Y, R) ), Details),
    (   Pc == [] -> C = hors_f34_nom
    ;   forall(member(_-_-R, Details), R == dans_d) -> C = dans_d
    ;   member(_-_-R, Details), R \== dans_d -> C = hors_d(R)
    ).

% ---------------------------------------------------------------- option (c) : les sources
%   s1 : le libellé de l'autre langue du moteur (fr <-> en) contient « or » / « ou » (mot)
%   s1x : un libellé d'une autre langue d'Iconclass (de, it, es, pt, cz, fi…) contient un mot de disjonction de sa langue
%   s2 : un libellé d'une autre langue (moteur ou non) n'a qu'un seul terme là où le libellé a « A, B » (pas de virgule)
%   s3 : les mots-clés de la notation, dans la langue de la ligne, contiennent les deux termes comme mots-clés séparés
disj(en, [or]). disj(fr, [ou]). disj(de, [oder]). disj(it, [o, oppure]). disj(es, [o, u]). disj(pt, [ou]). disj(cz, [nebo]).
disj(fi, [tai]). disj(nl, [of]).
mots(S, Ws) :- split_string(S, " ,;:()'’\"-.", " ,;:()'’\"-.", Ws0), exclude(==(""), Ws0, Ws1), maplist([A, B]>>( string_lower(A, B0), atom_string(B, B0) ), Ws1, Ws).
autre(fr, en). autre(en, fr).
source_s1(N, L) :- autre(L, L2), libelle(N, L2, Lib), atom_string(Lib, S), mots(S, Ws), disj(L2, Ds), member(D, Ds), memberchk(D, Ws), !.
source_s1x(N, L) :- libelle(N, L2, Lib), L2 \== L, \+ autre(L, L2), disj(L2, Ds), atom_string(Lib, S), mots(S, Ws), member(D, Ds), memberchk(D, Ws), !.
source_s2(N, L, Ls) :- findall(L2, ( libelle(N, L2, Lib), L2 \== L, L2 \== jp, \+ sub_atom(Lib, _, _, _, ','), \+ sub_atom(Lib, _, _, _, '、') ), Ls0), sort(Ls0, Ls), Ls \== [].
source_s3(N, L, FX, FY) :- minus(FX, WX), minus(FY, WY),
    mot_cle(N, L, K1), minus(K1, W1), prefixe_commun(WX, W1),
    mot_cle(N, L, K2), minus(K2, W2), W2 \== W1, prefixe_commun(WY, W2), !.
% le mot-clé commence par les cinq premières lettres du mot (au plus sa longueur ; un mot d'au moins quatre lettres)
prefixe_commun(W, K) :- atom_length(W, N), N >= 4, N4 is min(N, 5), sub_atom(W, 0, N4, _, Pre), sub_atom(K, 0, N4, _, Pre).

