/*  Les corrections conservatrices de la compilation des libellés (chantier A ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md).

    Décision de la propriétaire du 14/12 : « signaler explicitement comme partielles les compilations dont une perte sémantique
    est démontrée ». Chaque correction RETIRE des conclusions (compilee -> partielle, ou non_prise_en_charge pour C7) et n'en
    ajoute aucune : aucune requête n'est modifiée, aucune notation qui reste compilee ne change. Une perte se démontre par un
    CRITÈRE ÉCRIT ET DÉTERMINISTE (ci-dessous) ; à défaut de reconnaître la construction, on s'abstient (partielle).

    Ce module porte les critères qui ne dépendent pas du graphe de la requête (requetes_iconclass.pl les appelle) :
      C1  union_non_resolue/4        une coordination n'est une union que si la fonction « énumération ou alternative » est reconnue
      C5  contexte_coupe/3           le contexte avant le dernier « : » n'est abandonné que si le terme défini est son hyponyme (K)
      C6  marques_non_representees/3 une exclusion ou un résiduel du libellé n'est pas représenté
      C7  reference_textuelle/2      une tête de libellé qui est un livre suivi de numéros n'est pas prise en charge
      C8, C9  corriger_voisinage/2   (sur l'ensemble des compilations) collision de sœurs, divergence des deux langues
    C2 (la couverture), C3 (le genre) et C4 (le gabarit) sont dans requetes_iconclass.pl, où se trouvent leurs données.

    ----------------------------------------------------------------------------------------------------------------------
    C1 -- CRITÈRE DE RECONNAISSANCE D'UNE UNION (énumération taxonomique ou alternative)
    Une coordination de classes (au moins deux segments après « : », une fois la coordination elliptique complétée) est lue
    comme un « ou » SEULEMENT si les quatre conditions suivantes valent ; sinon raison coordination_non_resolue(Termes) :
      (a) aucun contre-indice lexical dans aucun segment : un possessif (trait Poss=Yes, ou his, her, son, sa, ses, leur…) ;
          « as », « comme », « tant » (en tant que) ; un verbe ou un auxiliaire (VERB, AUX) ; un numéral (NUM, ou un nombre
          dit en lettres) ; une préposition autre que of, de, du, des, d' (with, in, on, à…) ;
      (b) aucun nom propre (PROPN, ou mot à majuscule qui n'est pas le premier du libellé), SAUF si chaque segment n'est qu'un
          nom propre (« Isaiah, Jeremiah ») ; dans ce cas le critère (d1) est exigé, et lui seul (ni (d2) ni (d3)) ;
      (c) le libellé de l'autre langue, s'il existe, a le MÊME nombre de segments bruts (coupés aux seuls séparateurs « , »,
          « ; », and, or, et, ou, sans les heuristiques de jointure : l'étiqueteur se trompe parfois), sans contre-indice (a)
          (« flint and steel » : le français « briquet » n'a qu'un segment) ;
      (d) au moins un indice positif :
            (d1) co-hyponymie dans K : pour toute paire de segments, des sens de leurs têtes (WordNet en anglais, WOLF en
                 français) ont un hyperonyme (ou une classe, pour une instance) commun à DEUX niveaux au plus de chacun, et cet
                 hyperonyme est à quatre niveaux au moins sous la racine (il n'est pas « entity », « object », « person »…) ;
            (d2) mots-clés : chaque segment (ses mots pleins, lemmatisés ou tels quels) est un mot clé d'Iconclass de la
                 notation dans la langue ;
            (d3) l'autre langue existe (et vérifie (c)) : elle énumère aussi.
      (e) pas de paire lexicalisée : « tête1 and tête2 » (« et » en français) n'est pas un mot de K (« cup and saucer »).
    Une union qui ne vérifie pas ces conditions n'est ni reconnue énumération ni alternative : la fonction est ambiguë (coprésence
    « Scylla and Charybdis », composé « flint and steel », thème « Christ and prayer », possession « Mercury and his children »,
    portée de « or » « four or six wings ») et la requête, plus faible que la lecture la plus exigeante, n'est pas exploitable.

    C5 -- CONTEXTE AVANT « : »
    Le libellé « contexte: terme, terme » n'abandonne le contexte que si TOUS les termes définis sont, dans K, des hyponymes (ou des
    instances) de la tête de l'un des segments du contexte (« beasts of prey: lion » : lion est sous beast of prey). Un terme sans
    sens dans K, ou sans lien de hyponymie, laisse le contexte exigé et non lu : raison contexte_coupe.

    C6 -- toute partie du libellé (partie principale ou de gabarit) qui porte la marque exclusion(_) ou residuel de
    libelles_iconclass:pretraiter/3 : raisons exclusion_non_representee, residuel_non_represente (le langage n'a pas de négation).

    C7 -- le libellé tout entier est un livre de la liste fermée ci-dessous suivi de numéros (éventuellement entre
    parenthèses ; « Exode (2ième part.) : … » n'en est pas un, il décrit) : « Judges 6-12 », « Revelation 1-3 », « Apocalypse 4-5 », « Juges (6-12) ». Raison reference_textuelle, statut non_prise_en_charge (jamais type(judge)).

    C8 -- collision de sœurs : deux notations de même parent, de même langue, TOUTES DEUX compilee, dont les conditions suffisantes
    sont identiques à un renommage des variables et à l'ordre des conjoints/disjoints près, et dont les libellés ne sont pas
    synonymes (les mêmes mots, dans un autre ordre, sont synonymes) : au moins l'une a perdu sa différence (S2). Raison
    collision_de_soeurs(N2), une par sœur en collision. (L'identité syntaxique est une condition SUFFISANTE de l'équivalence que
    décide le comparateur du noyau ; elle en est un sous-ensemble : on ne signale jamais plus que lui.)

    C9 -- divergence des deux langues : la même notation, TOUTES DEUX compilee dans les deux langues, dont les conditions
    suffisantes diffèrent par : (i) une union d'un côté et une conjonction de l'autre (racine ou / racine et) ; (ii) une relation
    (relation, role, meme) présente d'un seul côté ; (iii) le nombre de variables. L'une au moins est infidèle : les deux sont
    à adjuger. Raison divergence_des_langues.

    Les unités déjà partielles, non prises en charge ou invalides ne changent pas (ni statut ni raisons) : l'index avant et après
    ne diffère que par des passages compilee -> partielle ou non_prise_en_charge, avec les raisons ajoutées.
*/
:- module(fidelite, [ union_non_resolue/4, contexte_coupe/3, marques_non_representees/3, reference_textuelle/2,
                      corriger_voisinage/2, canon_requete/2, signature_requete/2, divergence/2 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(pcre)).
:- use_module(library(assoc)).
:- use_module(requetes, []).
:- use_module(definitions, []).
:- use_module(compilation, []).
:- use_module(libelles_iconclass, []).
:- use_module(arbre, []).

% --- les mots -------------------------------------------------------------------------------------------------------------

% un mot plein : alphabétique, ni classe fermée, ni métalangage, ni titre (St., saint)
mot_plein(mot(_, F, _, _, _, _, _, _, _)) :-
    definitions:alphabetique(F), \+ definitions:mot_ferme(F), \+ definitions:metalangage(F), \+ definitions:titre(F).

nom_propre(M) :-
    mot_plein(M), M = mot(I, _, _, C, _, _, _, _, _),
    (   C == 'PROPN' ; I > 1, definitions:propre(M) ), !.

prep_admise(W) :- memberchk(W, [of, de, du, des, 'd\'', 'd’']).

% (a) un contre-indice lexical
contre_mot(M) :-
    M = mot(_, F, _, C, Fs, _, _, _, _), downcase_atom(F, W),
    (   memberchk('Poss'='Yes', Fs)
    ;   memberchk(W, [his, her, hers, its, their, theirs, whose, son, sa, ses, leur, leurs, mon, ma, mes, ton, ta, tes, notre,
                      nos, votre, vos])
    ;   memberchk(W, [as, comme, tant])
    ;   memberchk(C, ['VERB', 'AUX'])
    ;   libelles_iconclass:verbe(M)
    ;   C == 'NUM'
    ;   compilation:nombre_de(W, _)
    ;   C == 'ADP', \+ prep_admise(W)
    ), !.

% --- K ---------------------------------------------------------------------------------------------------------------------

sens_nom(en, W, S) :- wordnet:s(S, _, W, n, _, _).
sens_nom(fr, W, S) :- ressources:wolf(S, W), S // 100000000 =:= 1.

parent_wn(S, P) :- ( wordnet:hyp(S, P) ; wordnet:ins(S, P) ).

% le synset et ses ancêtres à deux niveaux au plus
ancetres2(S, As) :-
    findall(A, ( A = S ; parent_wn(S, P), ( A = P ; parent_wn(P, A) ) ), As0), sort(As0, As).

% la profondeur minimale sous la racine de WordNet (entity)
:- table profondeur_min(_, min).
profondeur_min(100001740, 0).
profondeur_min(S, D) :- parent_wn(S, P), profondeur_min(P, D0), D is D0 + 1.

% les formes sous lesquelles la tête d'un segment se cherche dans K (le lemme du composé, la forme en minuscules, la forme écrite)
formes_de_tete(L, S, Fs) :-
    definitions:tete_segment(L, S, T, _, _), definitions:lemme_de_tete(L, S, T, W),
    T = mot(_, F, _, _, _, _, _, _, _), downcase_atom(F, Fm),
    sort([W, Fm, F], Fs).

sens_des_formes(L, Fs, Ss) :- findall(S, ( member(F, Fs), sens_nom(L, F, S) ), Ss0), sort(Ss0, Ss).

% (d1) deux segments sont proches dans K
proches(Ss1, Ss2) :-
    member(S1, Ss1), ancetres2(S1, A1), member(S2, Ss2), ancetres2(S2, A2),
    member(H, A1), memberchk(H, A2), profondeur_min(H, D), D >= 4, !.

tetes_proches(L, Ss) :-
    maplist(sens_de_segment(L), Ss, Sns),
    \+ ( append(_, [X|R], Sns), member(Y, R), \+ proches(X, Y) ).
sens_de_segment(L, S, Sn) :- formes_de_tete(L, S, Fs), sens_des_formes(L, Fs, Sn), Sn \== [].

% (d2) chaque segment est un mot clé de la notation
mots_cles_separes(N, L, Ss) :-
    findall(K, ( iconclass:mot_cle(N, L, K0), downcase_atom(K0, K1), sans_s_facultatif(K1, K) ), Ks), Ks \== [],
    forall(member(S, Ss), ( variantes_du_segment(L, S, Vs), member(V, Vs), memberchk(V, Ks) )).
sans_s_facultatif(K1, K) :- ( atom_concat(K, '(s)', K1) -> true ; K = K1 ).
variantes_du_segment(L, S, Vs) :-
    findall(W, ( member(M, S), mot_plein(M), definitions:lemme(L, M, W) ), Ws),
    findall(F, ( member(M, S), mot_plein(M), M = mot(_, F0, _, _, _, _, _, _, _), downcase_atom(F0, F) ), Fs),
    Ws \== [],
    atomic_list_concat(Ws, ' ', V1), atomic_list_concat(Fs, ' ', V2), sort([V1, V2], Vs).

% (e) une paire lexicalisée
paire_lexicalisee(L, Ss) :-
    findall(W, ( member(S, Ss), definitions:tete_segment(L, S, T, _, _), definitions:lemme_de_tete(L, S, T, W) ), Ws),
    member(A, Ws), member(B, Ws), A \== B,
    ( L == en -> Et = and ; Et = et ), atomic_list_concat([A, Et, B], ' ', P),
    sens_nom(L, P, _), !.

% --- l'autre langue ---------------------------------------------------------------------------------------------------------

avec_langue(L, Goal) :-
    ( nb_current(definitions_langue, Old) -> true ; Old = L ),
    b_setval(definitions_langue, L), once(Goal), b_setval(definitions_langue, Old).

autre(en, fr). autre(fr, en).

% les segments d'un libellé coupés aux seuls séparateurs (« , », « ; », and, or, et, ou), sans les heuristiques de jointure ni
% d'ellipse (l'étiqueteur se trompe parfois : « religieuses » étiqueté adjectif joint les deux segments) ; sans les exemples
segments_bruts(N, L, Ss) :-
    libelles_lus:partie(N, L, 1, _, _, _, Ph), definitions:mots(Ph, Ws0), definitions:defini(Ws0, Ws),
    definitions:segments(Ws, Ss0), exclude(definitions:segment_exemple, Ss0, Ss).

segments_de_l_autre(N, L, Autre) :-
    autre(L, L2),
    (   catch(segments_bruts(N, L2, Ss2), _, fail) -> Autre = segments(Ss2) ; Autre = absente ).

% --- C1 --------------------------------------------------------------------------------------------------------------------

% union_non_resolue(+N, +L, +Segments, -Termes) : la coordination de ces segments n'est pas reconnue (échec si elle l'est)
union_non_resolue(N, L, Ss, Termes) :-
    Ss = [_, _|_],
    maplist(terme_du_segment, Ss, Termes),
    \+ union_reconnue(N, L, Ss).

terme_du_segment(S, T) :-
    findall(W, ( member(mot(_, F, _, _, _, _, _, _, _), S), downcase_atom(F, W) ), Ws), atomic_list_concat(Ws, ' ', T).

union_reconnue(N, L, Ss) :-
    \+ ( member(S, Ss), member(M, S), contre_mot(M) ),                                              % (a)
    noms_propres(Ss, Noms),                                                                        % (b)
    segments_de_l_autre(N, L, Autre),                                                              % (c)
    (   Autre = absente -> true
    ;   Autre = segments(Ss2), segments_bruts(N, L, Ss1), length(Ss1, K), length(Ss2, K),
        \+ ( member(S2, Ss2), member(M2, S2), contre_mot(M2) )
    ),
    \+ paire_lexicalisee(L, Ss),                                                                   % (e)
    (   Noms == oui -> tetes_proches(L, Ss)                                                         % (d1) seul
    ;   Autre = segments(_) -> true                                                                % (d3)
    ;   tetes_proches(L, Ss) -> true                                                                % (d1)
    ;   mots_cles_separes(N, L, Ss)                                                                % (d2)
    ), !.

% (b) non : aucun nom propre ; oui : tous les segments ne sont que des noms propres ; échec sinon
noms_propres(Ss, Noms) :-
    (   \+ ( member(S, Ss), member(M, S), nom_propre(M) ) -> Noms = non
    ;   forall(member(S, Ss), nom_seul(S)) -> Noms = oui
    ).
nom_seul(S) :- findall(M, ( member(M, S), mot_plein(M) ), Ms), Ms \== [], forall(member(M, Ms), nom_propre(M)).

% --- C5 --------------------------------------------------------------------------------------------------------------------

% contexte_coupe(+L, +MotsDuLibelle, +SegmentsDefinis) : le libellé a un contexte avant le dernier « : » et il n'est pas impliqué
contexte_coupe(L, Ws0, Ss) :-
    append(Av, [mot(_, ':', _, _, _, _, _, _, _)|D0], Ws0), \+ memberchk(mot(_, ':', _, _, _, _, _, _, _), D0), !,
    include(mot_plein, Av, Pleins), Pleins \== [],
    definitions:segments(Av, CSs),
    findall(Sens, ( member(CS, CSs), formes_de_tete(L, CS, Fs), sens_des_formes(L, Fs, Sens), Sens \== [] ), Contextes),
    \+ (   Ss \== [],
           forall(member(S, Ss),
                  (   formes_de_tete(L, S, Fs), sens_des_formes(L, Fs, Sd), Sd \== [],
                      member(Sc, Contextes), member(A, Sc), member(B, Sd), compilation:sous_sens(B, A) ))).

% --- C6 --------------------------------------------------------------------------------------------------------------------

marques_non_representees(N, L, Rs) :-
    findall(R, ( libelles_lus:partie(N, L, _, _, _, Ms, _),
                 (   member(exclusion(_), Ms), R = exclusion_non_representee
                 ;   memberchk(residuel, Ms), R = residuel_non_represente ) ), Rs0),
    sort(Rs0, Rs).

% --- C7 --------------------------------------------------------------------------------------------------------------------

% la liste fermée des livres : la Bible (canon et deutérocanoniques), en anglais et en français
livres([ 'Genesis', 'Exodus', 'Leviticus', 'Numbers', 'Deuteronomy', 'Joshua', 'Judges', 'Ruth', 'Samuel', 'Kings', 'Chronicles',
         'Ezra', 'Nehemiah', 'Tobit', 'Judith', 'Esther', 'Maccabees', 'Job', 'Psalms', 'Psalm', 'Proverbs', 'Ecclesiastes',
         'Wisdom', 'Sirach', 'Ecclesiasticus', 'Isaiah', 'Jeremiah', 'Lamentations', 'Baruch', 'Ezekiel', 'Daniel', 'Hosea',
         'Joel', 'Amos', 'Obadiah', 'Jonah', 'Micah', 'Nahum', 'Habakkuk', 'Zephaniah', 'Haggai', 'Zechariah', 'Malachi',
         'Matthew', 'Mark', 'Luke', 'John', 'Acts', 'Romans', 'Corinthians', 'Galatians', 'Ephesians', 'Philippians',
         'Colossians', 'Thessalonians', 'Timothy', 'Titus', 'Philemon', 'Hebrews', 'James', 'Peter', 'Jude', 'Revelation',
         'Apocalypse',
         'Genèse', 'Exode', 'Lévitique', 'Nombres', 'Deutéronome', 'Josué', 'Juges', 'Rois', 'Chroniques', 'Esdras',
         'Néhémie', 'Tobie', 'Maccabées', 'Psaumes', 'Proverbes', 'Ecclésiaste', 'Sagesse', 'Siracide', 'Isaïe', 'Jérémie',
         'Ézéchiel', 'Osée', 'Joël', 'Abdias', 'Jonas', 'Michée', 'Habacuc', 'Sophonie', 'Aggée', 'Zacharie', 'Malachie',
         'Matthieu', 'Marc', 'Luc', 'Jean', 'Actes', 'Romains', 'Corinthiens', 'Galates', 'Éphésiens', 'Philippiens',
         'Colossiens', 'Thessaloniciens', 'Timothée', 'Tite', 'Philémon', 'Hébreux', 'Jacques', 'Pierre' ]).

% Le libellé lu (libelles_lus:partie/7) : « Judges 6-12 » en entier, ou « Juges » dont les numéros étaient entre parenthèses
% (« Juges (6-12) » : la parenthèse « 6-12 » est une marque facultatif(_) ou numero(_)). Un libellé qui continue
% (« Exode (2ième part.) : la marche d'Israël… ») décrit, il n'est pas une référence.
reference_textuelle(N, L) :-
    libelles_lus:partie(N, L, 1, _, Net, Ms, _),
    livres(Ls), atomic_list_concat(Ls, '|', Alt),
    atomic_list_concat(['^(?:[1-3] ?)?(?:', Alt, ')'], Tete),
    (   atomic_list_concat([Tete, '\\.? +[0-9]+(?:[-:,.][0-9]+)*$'], Re1), re_match(Re1, Net)
    ;   atomic_list_concat([Tete, '$'], Re2), re_match(Re2, Net),
        (   member(numero(_), Ms)
        ;   member(facultatif(C), Ms), re_match("^[0-9]+(?:[-:,.][0-9]+)*$", C) )
    ), !.

% --- C8, C9 : sur l'ensemble des compilations -----------------------------------------------------------------------------

% canon_requete(+F, -Cle) : la formule à un renommage des variables et à l'ordre des conjoints/disjoints près
canon_requete(F, Cle) :-
    trier(F, T), renommer(T, [], _, Cle).
trier(F, T) :-
    (   ( F = et(Fs) ; F = ou(Fs) )
    ->  F =.. [Op|_], maplist(trier, Fs, Ts0), maplist([X, K-X]>>effacer(X, K), Ts0, Ps), msort(Ps, Ps1), pairs_values(Ps1, Ts),
        T =.. [Op, Ts]
    ;   T = F
    ).
effacer(T, E) :- ( T = v(_) -> E = v ; compound(T) -> T =.. [Fn|As], maplist(effacer, As, Es), E =.. [Fn|Es] ; E = T ).
% les variables numérotées dans l'ordre de leur première rencontre
renommer(T, M0, M, R) :-
    (   T = v(X) -> ( memberchk(X-I, M0) -> R = v(I), M = M0 ; length(M0, I), R = v(I), M = [X-I|M0] )
    ;   compound(T) -> T =.. [Fn|As], foldl([A, M1-Rs0, M2-Rs1]>>( renommer(A, M1, M2, Ra), append(Rs0, [Ra], Rs1) ), As, M0-[], M-Rs),
        R =.. [Fn|Rs]
    ;   R = T, M = M0
    ).

% la signature de structure d'une condition suffisante (C9)
signature_requete(F, sig(Genre, NV, Rel)) :-
    (   F = ou(_) -> Genre = ou ; F = et(_) -> Genre = et ; Genre = atome ),
    requetes:variables(F, Vs), length(Vs, NV),
    requetes:atomes(F, As),
    (   member(_-A, As), functor(A, P, _), memberchk(P, [relation, role, meme]) -> Rel = oui ; Rel = non ).

divergence(F1, F2) :-
    signature_requete(F1, sig(G1, V1, R1)), signature_requete(F2, sig(G2, V2, R2)),
    (   memberchk(G1-G2, [ou-et, et-ou]) ; R1 \== R2 ; V1 =\= V2 ), !.

% libellés synonymes : les mêmes mots (minuscules, sans ponctuation), dans un ordre quelconque
mots_du_libelle(N, L, Ws) :-
    iconclass:libelle(N, L, T), downcase_atom(T, T1),
    split_string(T1, " \t,;:.()'’\"-/~", " \t,;:.()'’\"-/~", Ps), exclude(==(""), Ps, Ps1), msort(Ps1, Ws).
non_synonymes(N1, N2, L) :-
    (   mots_du_libelle(N1, L, W1), mots_du_libelle(N2, L, W2) -> W1 \== W2 ; true ).

% corriger_voisinage(+Compilations0, -Compilations) : C8 et C9 sur la liste de compilation/8. Les deux se décident sur l'état
% de l'ensemble avant C8 et C9 (l'ordre des deux est sans effet) ; seules les compilations compilee changent.
corriger_voisinage(Cs0, Cs) :-
    findall((N-L)-F, member(compilation(N, L, _, requete(_, F), _, compilee, _, _), Cs0), Pleines0),
    sort(1, @=<, Pleines0, Pleines1), remove_dups_cle(Pleines1, Pleines),       % l'index a des lignes en double (même N, même langue)
    list_to_assoc(Pleines, Assoc),
    % C9
    findall((N-L)-divergence_des_langues,
            ( member((N-en)-Fen, Pleines), get_assoc(N-fr, Assoc, Ffr), divergence(Fen, Ffr), member(L, [en, fr]) ), A9),
    % C8 : par (parent, langue, clé canonique)
    findall(k(P, L, Cle)-N,
            ( member((N-L)-F, Pleines), once(arbre:parent(N, P)), canon_requete(F, Cle) ), Ks0),
    keysort(Ks0, Ks), group_pairs_by_key(Ks, Groupes),
    findall((N-L)-collision_de_soeurs(N2),
            ( member(k(_, L, _)-Ns, Groupes), Ns = [_, _|_], member(N, Ns), member(N2, Ns), N \== N2, non_synonymes(N, N2, L) ), A8),
    append(A9, A8, As0), keysort(As0, As), group_pairs_by_key(As, Ajouts),
    list_to_assoc(Ajouts, AjA),
    maplist(appliquer(AjA), Cs0, Cs).

% une seule ligne par clé (la première)
remove_dups_cle([], []).
remove_dups_cle([K-V|T], [K-V|R]) :- drop_cle(K, T, T1), remove_dups_cle(T1, R).
drop_cle(K, [K1-_|T], R) :- K1 == K, !, drop_cle(K, T, R).
drop_cle(_, T, T).

appliquer(AjA, compilation(N, L, T, S, Ne, compilee, Rs, Fa), C) :-
    get_assoc(N-L, AjA, Rajoutes), !,
    sort(Rajoutes, Rs1), append(Rs, Rs1, Rs2),
    C = compilation(N, L, T, S, Ne, partielle, Rs2, Fa).
appliquer(_, C, C).
