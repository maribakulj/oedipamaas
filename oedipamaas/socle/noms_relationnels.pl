/*  Les noms relationnels (R-P, docs/CAMPAGNE_B_RP.md), module partagé par les définitions (definitions.pl) et par le
    constructeur du lexique des noms joints (noms_joints.pl), pour qu'ils appliquent la même règle. Il ne lit qu'Iconclass
    (codes, libellés bruts, mots clés), WordNet et WOLF : jamais les libellés analysés (libelles_lus), que le lexique précède
    dans la chaîne de la base.

    Un nom est RELATIONNEL (§ 1) s'il a la forme « X'S R » (génitif, 'S ou S') ou « R OF X », « R DE X », « R D'X » : X une
    suite de mots de nom propre (au moins un), R une suite non vide dont la tête est un nom commun (lemme nom de WordNet en
    minuscules qui n'est pas lui-même la clé d'un individu). Ce dernier critère est donné par l'appelant (:Individu), les
    définitions et le lexique n'ayant pas la même source pour le type des notations.

    Les FORMES RELATIONNELLES d'un individu (§ 7, R-P3), formes_propres/5 : le nom de la notation (Kn), les mots clés en et
    fr de la notation qui ont la forme d'un nom relationnel (avec en plus « R DU X », « R DES X »), de même relation (tête R
    ou sa traduction) et de même possesseur ; en anglais seulement, l'alternant « X'S R » <=> « R OF X ». Aucune liste de
    noms, de relations ou de notations ; aucune traduction ajoutée ; aucune clé faite de X seul.
    Ces formes sont PARTAGÉES par toutes les notations qui portent le même nom entre parenthèses, racine et descendantes
    (§ 7.1), formes_du_nom/4 : le même individu.

    Demande : iconclass et wordnet chargés, la morphologie indexée ; ressources (WOLF) dès qu'une traduction est consultée :
    son absence lève une erreur, il n'y a pas de repli.  */
:- module(noms_relationnels, [ relationnel/4,            % +Kn, :Individu, -X, -Tete
                               nom_commun/2,             % +Mot, :Individu
                               nom_de_la_notation/2,     % +N, -[K] ou []
                               formes_propres/5,         % +N, +Kn, :Individu, -En, -Fr
                               formes_du_nom/4,          % +Kn, :Individu, -En, -Fr
                               tete_de_forme/3,          % +Cle, -Tete, -Sens (genitif | lien)
                               nombre_de_la_tete/2,      % +TeteDeKn, -singulier|pluriel (P-5 ; lexique et branche)
                               lemmes_de_r/2,            % +Tete, -Rs
                               contient_r/2,             % +Rs, +Cle
                             relation_de_forme/4,      % +Cle, :Individu, -X, -Tete
                               mot_de_synset_de_r/3,     % +Langue, +Rs, -Mot
                               meme_forme/2,             % +Mot, +Mot
                               premier_mot/2,            % +Cle, -Mot
                               mots_de_kn/2,             % +Kn, -Mots
                               sans_elision/2,           % +Mot, -Mot
                               genitif/2,                % +Mot, -MotSansMarque
                               lemmes_nom/2,             % +Mot, -Lemmes
                               titre/1, mot_ferme/1, alphabetique/1,
                               elision_retiree/2         % +MotMinuscule, -Mot : definitions.pl (prefixe_de_formes/3)
                             ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(yall)).
:- use_module(library(error)).
:- use_module(noms_propres, [normaliser_nom/2]).
:- use_module(sujets, []).

:- meta_predicate relationnel(+, 1, -, -), relation_de_forme(+, 1, -, -), nom_commun(+, 1), formes_propres(+, +, 1, -, -),
                  formes_du_nom(+, 1, -, -).

% --- Mots -----------------------------------------------------------------------------------------------------------

titre(F) :- downcase_atom(F, W), memberchk(W, ['st.', st, saint, sainte, ste, 'ste.', 's.']).

mot_ferme(F) :- downcase_atom(F, W0), elision_retiree(W0, W), ( sujets:ferme(en, W) ; sujets:ferme(fr, W) ; atom_length(W, 1) ), !.
% « d' », « l' », « qu' » : le mot élidé (de, le, que) ; « d » seul a une lettre
elision_retiree(W0, W) :- ( ( sub_atom(W0, B, 1, 0, '\'') ; sub_atom(W0, B, 1, 0, '’') ), B > 0 -> sub_atom(W0, 0, B, _, W1), elide(W1, W) ; W = W0 ).
elide(d, de) :- !. elide(l, le) :- !. elide(qu, que) :- !. elide(s, se) :- !. elide(n, ne) :- !. elide(j, je) :- !.
elide(m, me) :- !. elide(t, te) :- !. elide(c, ce) :- !. elide(W, W).
alphabetique(F) :- atom_codes(F, Cs), Cs = [C|_], code_type(C, alpha), \+ code_type(C, digit(_)).

% R5 (§ 6.3 de FONDEMENTS) : les lemmes nominaux de la morphologie ; absente (non chargée ou non indexée) elle lève
% l'exception du § 6.1 (sujets:morphologie_exigee/0), jamais un échec silencieux ; une autre erreur se propage
lemmes_nom(Mot, Ls) :- sujets:morphologie_exigee, morphologie:lemmes(Mot, n, Ls).

% les mots d'un nom de notation : séparés sur les espaces, la virgule, le point et les parenthèses
mots_de_kn(Kn, Ws) :-
    split_string(Kn, " ,.()", "", Ps0), exclude(==(""), Ps0, Ps), maplist([S, A]>>atom_string(A, S), Ps, Ws).
sans_elision(A0, A) :- ( sub_atom(A0, B, 1, _, '\''), B =< 2 -> sub_atom(A0, _, _, 0, A1), B1 is B + 1, sub_atom(A0, B1, _, 0, A), A1 = A1 ; A = A0 ).

% le nom d'une notation à nom : 11H(PETER) → PETER ; 61B2(PETRARCA, Francesco) → PETRARCA FRANCESCO
% (le nom est entre la première parenthèse et sa fermante, où qu'elle soit : 11H(PETER OF ALCANTARA)8)
nom_de_la_notation(N, [K]) :-
    sub_atom(N, B, 1, _, '('), B1 is B + 1, sub_atom(N, E, 1, _, ')'), E > B1, !,
    Lg is E - B1, sub_atom(N, B1, Lg, _, Nom),
    Nom \== '...', \+ sub_atom(Nom, 0, 1, _, '+'), !,
    normaliser_nom(Nom, K).
nom_de_la_notation(_, []).

% deux mots dont l'un est une forme de l'autre au sens de D-a
meme_forme(A, B) :-
    atom_codes(A, As), atom_codes(B, Bs), prefixe_commun(As, Bs, P),
    length(As, LA), length(Bs, LB), Min is min(LA, LB),
    P >= 4, P >= Min - 2.
premier_mot(K, W) :- ( sub_atom(K, B, _, _, ' ') -> sub_atom(K, 0, B, _, W) ; W = K ), !.
prefixe_commun([C|As], [C|Bs], P) :- !, prefixe_commun(As, Bs, P0), P is P0 + 1.
prefixe_commun(_, _, 0).

% --- La forme d'un nom relationnel ----------------------------------------------------------------------------------

% relationnel(+Kn, :Individu, -X, -Tete) : X, les mots du possesseur ; Tete, la tête de R ; échoue si Kn n'est pas
% relationnel. Kn est lu segment par segment (les virgules) : « AEDON, WIFE OF ZETHUS », « SWIFT, GULLIVER'S TRAVELS ».
relationnel(Kn, Individu, X, Tete) :-
    atomic_list_concat(Morceaux, ',', Kn),
    maplist([M, Ws]>>( atomic_list_concat(Ws0, ' ', M), exclude(==(''), Ws0, Ws) ), Morceaux, Segments),
    once(( append(_, [Seg|_], Segments), relation_dans(Seg, ['OF', 'DE'], Individu, X, Tete), nom_commun(Tete, Individu) )).

% la relation d'une suite de mots : génitif (« FILIPPO'S SON ») ou complément par l'un des liens Liens (ou « D' » collé)
relation_dans(Seg, _, Individu, X, Tete) :-
    append(Avant, [G|R], Seg), R \== [], genitif(G, G0),
    last(R, Tete),
    append(Avant, [G0], X0), mots_propres(X0, Individu, X).
relation_dans(Seg, Liens, Individu, X, Tete) :-
    append(Avant, [Lien|Ap], Seg), last(Avant, Tete),
    complement_de_kn(Liens, Lien, Ap, X0), mots_propres(X0, Individu, X).
genitif(G, G0) :-
    member(Suffixe-Garde, ['\'S'-0, '’S'-0, 'S\''-1, 'S’'-1]),
    atom_concat(Base, Suffixe, G), Base \== '', !,
    ( Garde =:= 1 -> atom_concat(Base, 'S', G0) ; G0 = Base ).
complement_de_kn(Liens, Lien, Ap, Ap) :- memberchk(Lien, Liens), !.
complement_de_kn(_, Mot, Ap, [Y|Ap]) :- member(D, ['D\'', 'D’']), atom_concat(D, Y, Mot), Y \== '', !.

% les mots de nom propre d'un X : tous, sauf les titres ; au moins un
mots_propres(X0, Individu, X) :-
    exclude(titre, X0, X), X \== [],
    forall(member(W, X), ( alphabetique(W), \+ mot_ferme(W), \+ nom_commun(W, Individu) )).

% un nom commun : un lemme (le mot ou son lemme nominal) que WordNet connaît comme nom EN MINUSCULES et qui n'est pas la
% clé d'un individu (JOHN, PETER : call(Individu, U))
nom_commun(Mot, Individu) :-
    downcase_atom(Mot, W),
    (   L = W ; lemmes_nom(W, Ls), member(L, Ls) ),
    wordnet:s(_, _, L, n, _, _),
    upcase_atom(L, U), \+ call(Individu, U), !.

% le nombre de la notation (P-5 ; docs/CAMPAGNE_B_RP.md, § 7.5) : celui de la tête de R dans Kn, par le lemme et la forme de
% WordNet (SONS a un lemme nom distinct de sa forme : pluriel ; SON : singulier). Partagé par la branche
% (designation_relationnelle.pl) et par le lexique (noms_joints.pl)
nombre_de_la_tete(Tete, Nb) :-
    must_be(atom, Tete), downcase_atom(Tete, W),
    (   lemmes_nom(W, Ls), member(L, Ls), L \== W, wordnet:s(_, _, L, n, _, _) -> Nb = pluriel ; Nb = singulier ).

% --- La traduction de R : même synset nominal de WordNet (anglais) ou de WOLF (français) ----------------------------

% les lemmes nominaux de la tête de R (« DAUGHTERS » : daughter ; « CHILDREN » : child)
lemmes_de_r(Tete, Rs) :-
    downcase_atom(Tete, W),
    findall(L, ( ( L = W ; lemmes_nom(W, Ls), member(L, Ls) ), wordnet:s(_, _, L, n, _, _) ), Rs0),
    sort(Rs0, Rs).
synset_de_r(Rs, S) :- member(R, Rs), wordnet:s(S, _, R, n, _, _).
% un mot d'un synset de R, dans la langue donnée
mot_de_synset_de_r(en, Rs, W) :- synset_de_r(Rs, S), wordnet:s(S, _, W, n, _, _).
mot_de_synset_de_r(fr, Rs, W) :- synset_de_r(Rs, S), ressources:wolf(S, W).

% la clé K contient R ou sa traduction (en mots, jamais en sous-chaîne ; pluriels compris) : R et ses synonymes anglais
% d'abord, puis WOLF
contient_r(Rs, K) :-
    mots_de_kn(K, Ws0), maplist(sans_elision, Ws0, Ws),
    (   member(R, Rs), upcase_atom(R, T), contient_le_terme(Ws, T) -> true
    ;   member(L, [en, fr]), mot_de_synset_de_r(L, Rs, M), normaliser_nom(M, T), contient_le_terme(Ws, T) -> true
    ).
% T (clé d'un ou plusieurs mots) se lit dans la suite de mots Ws
contient_le_terme(Ws, T) :-
    atomic_list_concat(Ts, ' ', T), append(_, Suite, Ws), formes_des_mots(Ts, Suite), !.
formes_des_mots([], _).
formes_des_mots([T|Ts], [W|Ws]) :- forme_du_mot(W, T), formes_des_mots(Ts, Ws).
% le mot W est le mot T ou son pluriel
forme_du_mot(W, T) :-
    (   W == T -> true
    ;   atom_concat(T, 'S', W) -> true
    ;   downcase_atom(W, Wm), lemmes_nom(Wm, Ls), member(L, Ls), upcase_atom(L, T) -> true
    ).

% --- R-P3 : les formes relationnelles d'un individu (§ 7) -----------------------------------------------------------

% formes_propres(+N, +Kn, :Individu, -En, -Fr) : les formes que la notation N, de nom Kn, apporte à la liste anglaise et à
% la liste française (triées, sans doublon) ; [] et [] quand Kn n'est pas relationnel. Kn est dans les deux ; une forme
% d'une langue n'est jamais dans l'autre ; l'alternant du génitif n'est ajouté qu'en anglais.
formes_propres(_, [], _, [], []) :- !.
formes_propres(N, [Kn], Individu, En, Fr) :-
    (   relationnel(Kn, Individu, X, Tete)
    ->  atomic_list_concat(X, ' ', KX),
        lemmes_de_r(Tete, Rs),
        possesseurs_traduits(N, Rs, Individu, Trads),
        formes_des_mots_cles(N, en, Rs, KX, Trads, Individu, McEn),
        formes_des_mots_cles(N, fr, Rs, KX, Trads, Individu, McFr),
        findall(A, ( member(F, [Kn|McEn]), alternant(F, Individu, A) ), Alts),
        append([[Kn], McEn, Alts], En0), sort(En0, En),
        sort([Kn|McFr], Fr)
    ;   En = [], Fr = []
    ).

% formes_du_nom(+Kn, :Individu, -En, -Fr) : § 7.1, les formes sont partagées par les notations du même nom : la réunion
% des formes_propres/5 de toutes les notations qui portent (Kn). Une forme attestée par un mot clé de l'une vaut pour
% toutes. Le possesseur d'un mot clé est jugé avec les libellés de la notation qui le porte (« la même notation », § 7.1).
formes_du_nom(Kn, Individu, En, Fr) :-
    must_be(atom, Kn),
    notations_du_nom(Kn, Ns),
    findall(E-F, ( member(N, Ns), formes_propres(N, [Kn], Individu, E, F) ), EFs),
    pairs_keys_values(EFs, Es, Fs),
    append(Es, E0), sort(E0, En),
    append(Fs, F0), sort(F0, Fr).

% toutes les notations qui portent le nom Kn ; aucune est une erreur (Iconclass non chargé, ou un nom qu'elle n'a pas)
notations_du_nom(Kn, Ns) :-
    findall(N, ( iconclass:n(N), nom_de_la_notation(N, [K]), K == Kn ), Ns),
    ( Ns == [] -> throw(error(existence_error(notations_du_nom, Kn), _)) ; true ).

% les mots clés de la langue L qui ont la forme d'un nom relationnel, avec la même relation (tête R ou sa traduction,
% contient_r/2 : un mot clé français n'est pas soumis au critère « nom commun » du WordNet anglais) et le même possesseur
formes_des_mots_cles(N, L, Rs, KX, Trads, Individu, Ks) :-
    findall(K, ( iconclass:mot_cle(N, L, Mc), forme_de_mot_cle(Mc, K),
                 relation_de_forme(K, Individu, Xk, Tk),
                 contient_r(Rs, Tk),
                 atomic_list_concat(Xk, ' ', KXk), meme_possesseur(KXk, KX, Trads) ),
            Ks0),
    sort(Ks0, Ks).

% la clé d'un mot clé : la convention d'inversion d'Iconclass (un article final entre parenthèses, « fils de Noé (les) »,
% est l'article initial « les fils de Noé ») et l'article ne fait pas partie de la clé. Un mot clé qui garde une
% parenthèse (« Nom (rôle) ») ou une virgule n'est pas lui-même de la forme relationnelle
forme_de_mot_cle(Mc, K) :-
    cle_typographique(Mc, K0),
    sans_article_final(K0, K1),
    sans_article_initial(K1, K),
    K \== '', \+ sub_atom(K, _, _, _, '('), \+ sub_atom(K, _, _, _, ',').

% la clé v1, avec l'apostrophe droite (les clés des listes et du lexique ; docs/CAMPAGNE_B_D1C.md, § 7)
cle_typographique(Texte, K) :-
    normaliser_nom(Texte, K0),
    atomic_list_concat(Ps, '’', K0), atomic_list_concat(Ps, '\'', K).

article_de_forme('THE'). article_de_forme('A'). article_de_forme('AN').
article_de_forme('LE'). article_de_forme('LA'). article_de_forme('LES'). article_de_forme('L\'').
article_de_forme('UN'). article_de_forme('UNE').

sans_article_final(K0, K) :-
    (   article_de_forme(A), atomic_list_concat([' (', A, ')'], Fin), atom_concat(K1, Fin, K0) -> K = K1 ; K = K0 ).
sans_article_initial(K0, K) :-
    (   article_de_forme(A), A \== 'L\'', atom_concat(A, ' ', P), atom_concat(P, K1, K0) -> K = K1
    ;   atom_concat('L\'', K1, K0) -> K = K1
    ;   K = K0
    ).

% la relation d'une forme entière (sans découpage en segments) : OF, DE, DU, DES, D'. La tête n'est pas jugée ici : les
% appelants exigent R ou sa traduction (contient_r/2)
relation_de_forme(K, Individu, X, Tete) :-
    atomic_list_concat(Ws, ' ', K),
    once(relation_dans(Ws, ['OF', 'DE', 'DU', 'DES'], Individu, X, Tete)).

% le même possesseur : X, une forme de X au sens de D-a, ou sa traduction ou sa variante entre parenthèses au sens du § 6
meme_possesseur(KXk, KX, Trads) :-
    (   KXk == KX -> true
    ;   premier_mot(KXk, A), premier_mot(KX, B), meme_forme(A, B) -> true
    ;   memberchk(KXk, Trads)
    ).

% ce que les libellés bruts de N (deux langues) donnent au possesseur, au sens du § 6 : le complément d'une relation dont la
% tête est R ou sa traduction (« les fils de Noé » : NOE), et la variante entre parenthèses qui le suit (« fils de Filippe
% (Philippe) » : PHILIPPE). Un libellé est lu par segments (ponctuation, et « - » entre espaces, qui sépare un aspect dans
% Iconclass : « filles de Protée - petite enfance ») ; les parenthèses initiales (« (story of) ») et l'article initial sont
% retirés.
possesseurs_traduits(N, Rs, Individu, Ks) :-
    findall(K, ( member(L, [en, fr]), iconclass:libelle(N, L, T), segment_brut(T, Seg),
                 possesseur_du_segment(Seg, Rs, Individu, K) ),
            Ks0),
    sort(Ks0, Ks).
segment_brut(T, Seg) :-
    atomic_list_concat(Aspects, ' - ', T), member(A, Aspects),
    split_string(A, ",;:.", " ", Ss), member(S0, Ss), sans_parentheses_initiales(S0, S), S \== "", atom_string(Seg, S).
sans_parentheses_initiales(S0, S) :-
    (   sub_string(S0, 0, 1, _, "("), sub_string(S0, _, 1, A, ")")
    ->  sub_string(S0, _, A, 0, S1), split_string(S1, "", " ", [S2]), sans_parentheses_initiales(S2, S)
    ;   S = S0
    ).
possesseur_du_segment(Seg, Rs, Individu, K) :-
    avant_la_parenthese(Seg, Principal, Variantes),
    cle_typographique(Principal, K0), sans_article_initial(K0, K1),
    relation_de_forme(K1, Individu, X, Tete), contient_r(Rs, Tete),
    atomic_list_concat(X, ' ', KX),
    (   K = KX
    ;   member(V, Variantes), cle_typographique(V, K)
    ).
% « fils de Filippe (Philippe) » : « fils de Filippe » et ["Philippe"] ; une parenthèse qui ne commence pas par une
% majuscule (une précision, « (hors du contexte biblique) ») n'est pas une variante
avant_la_parenthese(Seg, Principal, Variantes) :-
    (   sub_atom(Seg, B, _, _, ' (')
    ->  sub_atom(Seg, 0, B, _, Principal),
        findall(V, ( sub_atom(Seg, B1, 2, _, ' ('), B2 is B1 + 2, sub_atom(Seg, B2, _, 0, Reste),
                     once(sub_atom(Reste, F, 1, _, ')')), sub_atom(Reste, 0, F, _, V),
                     sub_atom(V, 0, 1, _, C), char_type(C, upper(_)) ),
                Variantes)
    ;   Principal = Seg, Variantes = []
    ).

% l'alternant du génitif anglais : « X'S R » <=> « R OF X » (la même construction de l'anglais). Seulement pour une forme
% entière (un nom « Auteur, Titre » n'en a pas). Le possessif d'un nom en S s'écrit avec l'apostrophe seule, comme
% Iconclass (CECROPS' DAUGHTERS).
alternant(F, Individu, A) :-
    \+ sub_atom(F, _, _, _, ','),
    atomic_list_concat(Ws, ' ', F),
    once(alternant_des_mots(Ws, Individu, As)),
    atomic_list_concat(As, ' ', A).
alternant_des_mots(Ws, Individu, As) :-                    % « X'S R » -> « R OF X »
    append(Avant, [G|R], Ws), R \== [], genitif(G, G0),
    append(Avant, [G0], Possesseur), mots_propres(Possesseur, Individu, _),
    append([R, ['OF'], Possesseur], As).
alternant_des_mots(Ws, Individu, As) :-                    % « R OF X » -> « X'S R »
    append(R, ['OF'|Possesseur], Ws), R \== [], Possesseur \== [],
    mots_propres(Possesseur, Individu, _),
    append(Debut, [Dernier], Possesseur), possessif(Dernier, G),
    append([Debut, [G], R], As).
possessif(W, G) :- ( atom_concat(_, 'S', W) -> atom_concat(W, '\'', G) ; atom_concat(W, '\'S', G) ).

% tete_de_forme(+Cle, -Tete, -Sens) : le mot de la clé d'une forme relationnelle qui est la tête de R, et la construction
% (genitif : le mot est le dernier de la suite ; lien : il précède le lien). Lecture syntaxique seule, pour le lecteur.
tete_de_forme(K, Tete, Sens) :-
    atomic_list_concat(Ws0, ' ', K), exclude(==(''), Ws0, Ws),
    (   append(_, [G|R], Ws), R \== [], genitif(G, _)
    ->  last(R, Tete0), Sens = genitif
    ;   append(Avant, [Lien|_], Ws), lien_de_forme(Lien), Avant \== []
    ->  last(Avant, Tete0), Sens = lien
    ),
    ( atom_concat(Tete, ',', Tete0) -> true ; Tete = Tete0 ).
lien_de_forme(L) :- memberchk(L, ['OF', 'DE', 'DU', 'DES']), !.
lien_de_forme(L) :- atom_concat('D\'', _, L).
