/*  La fidélité propre d'une définition (FDEF ; SPEC_FIDELITE_DEFINITIONS.md, § 4 et § 13 ;
    docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 16).

    Une définition compilee dit tout ce que le libellé exige, avec sa structure (compilation.pl). Ce module contrôle cette promesse sur la
    TRACE de la définition (definitions:definition_tracee/4) : il ne lit jamais la requête (I4), n'appelle pas requetes_iconclass:compiler/3,
    ne porte aucune liste de mots ni aucune notation (I6). Il ne fait que retirer : compilee devient au plus partielle.

        corriger_definition(+N, +L, +Def, +Statut0, +Raisons0, -Statut, -Raisons, -Lexique, -Structure)
        examiner_definition(+N, +L, +Def, -Lexique, -Structure)
        bilan_definition(+N, +L, +Def, -Bilan)    mot(Partie, Phrase, Rang, Forme, Categorie), un par mot des parties lues (I3)

    Lexique et Structure (les deux facettes) : complet | perte(Raisons) | hors_champ(Motif) | impossible(Raison).
    Raisons lexicales : mot_non_porte(Formes), unite_niee_exigee(Unites), parenthese_non_examinee(Formes), notice_non_examinee(Formes)
    (FDEF-8), nom_d_un_autre_referent(Nom, Cle) (FDEF-9), exclusion_non_representee, residuel_non_represente. Raisons de structure : lien_non_porte([lien(Niveau, Classe, Unite1, Unite2, Marque)]),
    coordination_non_resolue(Termes). Niveau : proche (même alternative, rien d'écrit) | separe (groupes ou alternatives différents).
    Classe : la relation de dépendance de base du lien, ou aspect | personne_heritee | parenthese pour le lien d'un groupe.

    Parties lues : la partie propre et les parties de gabarit. La partie propre d'un individu ou d'un recit (la notice) n'a que le bilan
    des mots, le nom exigé y comptant comme porté : ni liens, ni polarité ; ce qui reste n'est pas dit perdu, mais non examiné (FDEF-8).
    FDEF-10 : dans la partie propre, « other » et « autre » ne sont dispensés ni comme métalangage ni par leur fonction
    (bilan_par_couverture/5) ; en tête d'un aspect ils restent du métalangage.
    Catégorie d'un mot (FDEF-1) : dispense(Classe) (bilan_mots : de position, de fonction, de fréquence ; en plus
    implique_par_la_personne, lettre_doublee), porte (son occurrence est dans l'origine d'une unité de la trace ; un comparatif ou un
    superlatif dont la forme diffère du lemme doit de plus être porté par sa forme, DEG), marque_de_lien, reste(Classe).

    Limites : les unités ne viennent que de la première phrase d'une partie (sauf les titres cités, lus sur tout le libellé) ; une parenthèse n'a pas d'arbre : ses jetons qui ne donnent
    pas d'unité sont nommés, les liens entre ses unités et son degré ne sont pas jugés ; le choix des sens et la portée d'une épithète sur
    une coordination ne sont pas examinés ; un nom ne se porte que dans l'ordre de sa clé ; une épithète omise d'un nom n'est pas signalée.  */
:- module(fidelite_definitions, [ corriger_definition/9, examiner_definition/5, bilan_definition/4 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(pairs)).
:- use_module(library(error)).
:- use_module(definitions, []).
:- use_module(bilan_mots, [bilan_par_couverture/5]).
:- use_module(fidelite, []).
:- use_module(compilation, []).
:- use_module(interpretation, []).
:- use_module(requetes_iconclass, []).                  % son métalangage, que bilan_mots lit ; compiler/3 n'est jamais appelé
:- use_module(noms_relationnels, []).
:- use_module(raisonnement, []).

% --- Le statut (FDEF-6) ----------------------------------------------------------------------------------------------

% seules compilee et partielle sont examinées ; non_prise_en_charge et invalide ne changent pas (facettes : hors_champ(Statut)).
% Les raisons antérieures sont gardées, dans l'ordre (I8), celles de FDEF à la fin : lexicales, puis de structure.
corriger_definition(N, L, Def, St0, Rs0, St, Rs, Lexique, Structure) :-
    must_be(oneof([compilee, partielle, non_prise_en_charge, invalide]), St0), must_be(list, Rs0),
    (   memberchk(St0, [compilee, partielle])
    ->  examiner_definition(N, L, Def, Lexique, Structure),
        raisons_des_facettes(Lexique, Structure, Rn),
        (   Rn == [] -> St = St0, Rs = Rs0 ; St = partielle, append(Rs0, Rn, Rs) )
    ;   St = St0, Rs = Rs0, Lexique = hors_champ(St0), Structure = hors_champ(St0)
    ).

raisons_des_facettes(impossible(R), _, [R]) :- !.                  % l'examen impossible touche les deux facettes : une seule raison
raisons_des_facettes(Lexique, Structure, Rs) :-
    raisons_de_la_facette(Lexique, Rl), raisons_de_la_facette(Structure, Rs0), append(Rl, Rs0, Rs).
raisons_de_la_facette(perte(Rs), Rs).
raisons_de_la_facette(complet, []).
raisons_de_la_facette(hors_champ(_), []).

% --- L'examen (FDEF-7 : impossible, il est nommé ; jamais un silence) -------------------------------------------------

examiner_definition(N, L, Def, Lexique, Structure) :-
    must_be(atom, N), must_be(oneof([en, fr]), L), must_be(compound, Def),
    (   catch(examen(N, L, Def, Lx, Sx), E, ( relancer_si_fatale(E), Erreur = erreur(E) ))
    ->  (   nonvar(Erreur)
        ->  Erreur = erreur(Exception),
            Lexique = impossible(detecteur_en_erreur(fdef, Exception)), Structure = Lexique
        ;   Lexique = Lx, Structure = Sx
        )
    ;   Lexique = impossible(detecteur_en_echec(fdef)), Structure = Lexique
    ).

% la mémoire, la pile, l'abandon et l'arrêt sont ceux de l'environnement, pas de la ligne : relancés
relancer_si_fatale(E) :- ( fatale(E) -> throw(E) ; true ).
fatale(E) :- subsumes_term(error(resource_error(_), _), E), !.
fatale(E) :- subsumes_term(unwind(_), E), !.
fatale('$aborted').

examen(N, L, Def, Lexique, Structure) :-
    contexte(N, L, Def, X),
    b_setval(definitions_langue, L),
    x_parties(X, Parties), x_notices(X, Notices),
    formes_du_reste(X, Parties, Restes),
    formes_du_reste(X, Notices, Notice),                            % FDEF-8
    x_trace(X, Trace),
    autres_referents(N, Trace, R5),                                  % FDEF-9
    polarite(X, Niees),
    x_parentheses(X, Parentheses),
    fidelite:marques_non_representees(N, L, Marques),
    (   Restes == [] -> R1 = [] ; R1 = [mot_non_porte(Restes)] ),
    (   Niees == [] -> R2 = [] ; R2 = [unite_niee_exigee(Niees)] ),
    (   Parentheses == [] -> R3 = [] ; R3 = [parenthese_non_examinee(Parentheses)] ),
    (   Notice == [] -> R4 = [] ; R4 = [notice_non_examinee(Notice)] ),
    append([R1, R2, R3, R4, R5, Marques], Lex),
    liens(X, Liens),
    (   Liens == [] -> S1 = [] ; S1 = [lien_non_porte(Liens)] ),
    coordination(X, S2),
    append(S1, S2, Str),
    facette(Lex, Lexique),                                           % FDEF-8 : la partie propre réduite au nom est complète
    (   hors_champ_entier(X) -> Structure = hors_champ(biographie) ; facette(Str, Structure) ).

facette([], complet) :- !.
facette(Rs, perte(Rs)).

% un individu ou un recit sans aspect ni parenthèse exigée : rien de sa définition n'est dans le champ
hors_champ_entier(X) :-
    x_type(X, T), memberchk(T, [individu, recit]), x_parties(X, []), x_parentheses_exigees(X, []).

% --- Le contexte de l'examen ------------------------------------------------------------------------------------------

% x(N, L, Type, Contraintes, Exige, Trace, Unites par occurrence, Parties, Occurrences impliquées, Parenthèses exigées, jetons non lus,
%   Notices, Occurrences du nom)
x_n(x(N, _, _, _, _, _, _, _, _, _, _, _, _), N).
x_l(x(_, L, _, _, _, _, _, _, _, _, _, _, _), L).
x_type(x(_, _, T, _, _, _, _, _, _, _, _, _, _), T).
x_cs(x(_, _, _, Cs, _, _, _, _, _, _, _, _, _), Cs).
x_exige(x(_, _, _, _, E, _, _, _, _, _, _, _, _), E).
x_trace(x(_, _, _, _, _, Tr, _, _, _, _, _, _, _), Tr).
x_index(x(_, _, _, _, _, _, A, _, _, _, _, _, _), A).
x_parties(x(_, _, _, _, _, _, _, Ps, _, _, _, _, _), Ps).
x_impliquees(x(_, _, _, _, _, _, _, _, I, _, _, _, _), I).
x_parentheses_exigees(x(_, _, _, _, _, _, _, _, _, P, _, _, _), P).
x_parentheses(x(_, _, _, _, _, _, _, _, _, _, J, _, _), J).
x_notices(x(_, _, _, _, _, _, _, _, _, _, _, Ns, _), Ns).
x_noms(x(_, _, _, _, _, _, _, _, _, _, _, _, Os), Os).

contexte(N, L, Def, x(N, L, Type, Cs, Exige, Trace, Index, Parties, Impliquees, Parentheses, Jetons, Notices, Noms)) :-
    (   libelles_lus:partie(N, L, 1, _, _, Marques1, _) -> true ; existence_error(analyse_du_libelle, N-L) ),
    definitions:definition_tracee(N, L, Def2, Trace),
    controler_trace(N, L, Def, Def2, Trace),
    Def = def(Type, Exige, _, Cs, _),
    b_setval(definitions_langue, L),
    index_des_occurrences(Trace, Index),
    findall(p(R, Net, Ms, Ph), ( libelles_lus:partie(N, L, R, O, Net, Ms, Ph), dans_le_champ(Type, R, O) ), Parties),
    definitions:occurrences_impliquees(N, L, Occs),
    definitions:mots_du_gabarit_de_personne(N, L, Mg), Impliquees = impliques(Occs, Mg),
    parentheses(L, Marques1, Parentheses, Jetons),
    findall(p(1, Net, Ms, Ph), ( \+ dans_le_champ(Type, 1, propre), libelles_lus:partie(N, L, 1, _, Net, Ms, Ph) ), Notices),
    occurrences_du_nom_exige(Trace, Notices, Noms).

dans_le_champ(Type, 1, _) :- !, \+ memberchk(Type, [individu, recit]).
dans_le_champ(_, R, gabarit) :- R > 1.

% FDEF-7 : la trace doit rendre exactement la définition examinée, et chaque unité avoir une origine
controler_trace(N, L, Def, Def2, Trace) :-
    (   Def2 =@= Def, Def = def(_, Exige, _, _, _),
        findall(G-A-U, ( nth1(G, Exige, un_de(As)), nth1(A, As, Al), member(U, Al) ), Attendu),
        findall(G-A-U, member(u(G, A, U, _), Trace), Obtenu), Attendu =@= Obtenu,
        forall(member(u(_, _, _, O), Trace), origine(O))
    ->  true
    ;   throw(error(trace_differente_de_la_definition(N-L), context(fidelite_definitions:controler_trace/5, _)))
    ).
origine(heritee) :- !.
origine(biographie) :- !.
origine(parenthese(I)) :- !, integer(I).
origine([O|Os]) :- forall(member(X, [O|Os]), X = o(_, _, _)).

% les unités (u/4) de chaque occurrence
index_des_occurrences(Trace, A) :-
    findall(O-u(G, Al, U, Os), ( member(u(G, Al, U, Os), Trace), is_list(Os), member(O, Os) ), Ps0),
    keysort(Ps0, Ps), group_pairs_by_key(Ps, Gs), list_to_assoc(Gs, A).
entrees(X, Occ, Es) :- x_index(X, A), ( get_assoc(Occ, A, Es) -> true ; Es = [] ).

% les parenthèses exigées (celles que la définition transforme en unités) et leurs jetons qui ne donnent pas d'unité (FDEF-5)
parentheses(L, Marques, Exigees, Jetons) :-
    findall(C, ( member(facultatif(C), Marques), definitions:mots_de_parenthese(L, C, [_|_]) ), Exigees),
    findall(P, ( member(C, Exigees), definitions:jetons_de_parenthese(C, Ps), member(P, Ps), \+ definitions:jeton_lu(P),
                 mot_ecrit(P) ), Jetons).
% un jeton qui n'a ni lettre ni chiffre (« ~ ») n'est pas un mot
mot_ecrit(P) :- atom_codes(P, Cs), member(C, Cs), code_type(C, alnum), !.

% --- Porté (FDEF-1 ; DEG) ---------------------------------------------------------------------------------------------

porte(X, R, P, M) :-
    M = mot(I, _, _, _, _, _, _, _, _),
    (   entrees(X, o(R, P, I), Es), Es \== []
    ->  x_l(X, L),
        (   degre_synthetique(L, M) -> forme_portee(Es, M) ; true )
    ;   x_noms(X, Os), memberchk(o(R, P, I), Os)                   % FDEF-8 : le nom exigé d'une notice
    ).

% --- Le nom exigé dans la notice (FDEF-8) ------------------------------------------------------------------------------

% les occurrences, dans la partie propre d'un individu ou d'un récit, des mots qui écrivent l'un des noms que la définition admet pour
% elle (unité d'origine biographie), avec le titre qui les précède (D3). « & », « and » et « et » s'écrivent l'un pour l'autre.
occurrences_du_nom_exige(Trace, Notices, Os) :-
    findall(Ws, ( member(u(_, _, nom(Ks), biographie), Trace), member(K, Ks), K \== a_remplir, mots_du_nom(K, Ws), Ws \== [] ), Cles0),
    sort(Cles0, Cles),
    findall(o(1, P, I),
            ( member(p(1, _, _, Ph), Notices), nth1(P, Ph, phrase(Ms)), member(Cle, Cles), suite_du_nom(Ms, Cle, Is), member(I, Is) ),
            Os0),
    sort(Os0, Os).
% une suite de mots de Ms qui écrit la clé : ses rangs, titre précédent compris. Elle commence et finit par un mot du nom (ni titre ni
% ponctuation) : un titre qui suit le nom n'est pas porté avec lui
suite_du_nom(Ms, Cle, Is) :-
    length(Cle, NC), Max is NC + 4,
    append(_, Reste, Ms), Reste = [Premier|_], mot_de_bord(Premier),
    between(1, Max, K), length(Suite, K), append(Suite, _, Reste), last(Suite, Dernier), mot_de_bord(Dernier),
    definitions:noms_de(Suite, Nom), mots_du_nom(Nom, Cle),
    findall(I, member(mot(I, _, _, _, _, _, _, _, _), Suite), Is0), Is0 = [I0|_],
    definitions:titres_avant(Ms, I0, Ts),
    append(Ts, Is0, Is).
mot_de_bord(mot(_, F, _, _, _, _, _, _, _)) :- mot_ecrit(F), \+ definitions:titre(F).
% les mots d'une clé de nom : séparés comme ceux d'un nom de notation, le génitif détaché recollé, le coordinateur unifié
mots_du_nom(K, Ws) :-
    noms_relationnels:mots_de_kn(K, Ws0), recoller(Ws0, Ws1), maplist(coordinateur_unifie, Ws1, Ws).
recoller([A, B|T], R) :- ( sub_atom(B, 0, 1, _, '\'') ; sub_atom(B, 0, 1, _, '’') ), !, atom_concat(A, B, AB), recoller([AB|T], R).
recoller([A|T], [A|R]) :- !, recoller(T, R).
recoller([], []).
coordinateur_unifie(W, '&') :- coordinateur_de_cle(W), !.
coordinateur_unifie(W, W).
coordinateur_de_cle(W) :- memberchk(W, ['&', 'AND', 'ET']).

% --- Le nom d'un autre référent (FDEF-9) ---------------------------------------------------------------------------------

% une raison par couple : un nom K admis par la définition, strictement contenu dans le nom-clé de la notation, qui par la forme de la
% clé désigne un autre référent qu'elle (membre d'une coordination, groupe nommé avec un numéral, possesseur). Une épithète ou un titre
% omis n'est pas dans ce cas (même référent, désignation plus vague : limite écrite).
autres_referents(N, Trace, Rs) :-
    (   noms_relationnels:nom_de_la_notation(N, [Cle])
    ->  findall(nom_d_un_autre_referent(K, Cle),
                ( member(u(_, _, nom(Ks), _), Trace), member(K, Ks), K \== a_remplir, autre_referent(Cle, K) ),
                Rs0),
        sort(Rs0, Rs)
    ;   Rs = []
    ).
autre_referent(Cle, K) :-
    mots_sans_genitif(Cle, Cw), mots_sans_genitif(K, Kw), Kw \== [], Kw \== Cw, suite_dans(Kw, Cw),
    (   membre_de_coordination(Cw, Kw) -> true
    ;   groupe_avec_numeral(Cw, Kw) -> true
    ;   possesseur_dans_la_cle(Cle, Kw) -> true
    ).
mots_sans_genitif(K, Ws) :- noms_relationnels:mots_de_kn(K, Ws0), recoller(Ws0, Ws1), maplist(sans_genitif, Ws1, Ws).
sans_genitif(W, W0) :- ( noms_relationnels:genitif(W, G) -> W0 = G ; W0 = W ).
suite_dans(Ws, Tous) :- once(( append(_, Reste, Tous), append(Ws, _, Reste) )).
% la clé coordonne au moins deux membres et K est dans l'un d'eux
membre_de_coordination(Cw, Kw) :-
    membres(Cw, Ms), Ms = [_, _|_], member(M, Ms), suite_dans(Kw, M), !.
membres(Ws, [M|Ms]) :-
    append(M, [C|Reste], Ws), coordinateur_de_cle(C), !, membres(Reste, Ms).
membres(Ws, [Ws]).
% la clé dit un numéral cardinal (chiffres ou lettres : interpretation:valeur_numerale/3) que K ne dit pas ; un chiffre romain n'en est pas un
groupe_avec_numeral(Cw, Kw) :-
    member(W, Cw), \+ memberchk(W, Kw), interpretation:valeur_numerale(W, en, _), !.
% K est dans le possesseur : les mots jusqu'au génitif d'un segment de la clé, ou le X d'un nom relationnel « R OF X »
possesseur_dans_la_cle(Cle, Kw) :-
    atomic_list_concat(Segments, ',', Cle), member(S, Segments),
    noms_relationnels:mots_de_kn(S, Ws0), recoller(Ws0, Ws),
    append(Avant, [G|_], Ws), noms_relationnels:genitif(G, _),
    append(Avant, [G], Possesseur0), maplist(sans_genitif, Possesseur0, Possesseur), suite_dans(Kw, Possesseur), !.
possesseur_dans_la_cle(Cle, Kw) :-
    noms_relationnels:relationnel(Cle, definitions:cle_d_individu, X0, _),
    maplist(sans_genitif, X0, X), suite_dans(Kw, X), !.

degre_synthetique(L, M) :-
    M = mot(_, F, _, C, Tr, _, _, _, _), memberchk(C, ['ADJ', 'ADV']),
    ( memberchk('Degree'='Cmp', Tr) ; memberchk('Degree'='Sup', Tr) ), !,
    downcase_atom(F, Fm), definitions:lemme(L, M, W), Fm \== W.
% un terme d'une unité de l'occurrence dont les mots contiennent, à la suite, ceux de la forme
forme_portee(Es, mot(_, F, _, _, _, _, _, _, _)) :-
    mots_normalises(F, Forme), Forme \== [],
    member(u(_, _, U, _), Es), terme_d_unite(U, T), mots_normalises(T, Ws),
    append(_, Fin, Ws), append(Forme, _, Fin), !.
terme_d_unite(mot(W), W).
terme_d_unite(genre(W), W).
terme_d_unite(nom(Ks), K) :- is_list(Ks), member(K, Ks).
mots_normalises(A, Ws) :- raisonnement:normaliser_nom(A, K), requetes_iconclass:mots_du_terme(K, Ws).

% --- L'arbre ----------------------------------------------------------------------------------------------------------

base(D, B) :- ( sub_atom(D, A, _, _, ':') -> sub_atom(D, 0, A, _, B) ; B = D ).
mot_au(Ms, I, M) :- I > 0, M = mot(I, _, _, _, _, _, _, _, _), memberchk(M, Ms).

% le premier conjoint de la coordination dont M est membre (M lui-même s'il n'est pas un conjoint) ; un cycle est une erreur
premier_conjoint(Ms, M, P) :- length(Ms, N), premier_conjoint(Ms, N, M, P).
premier_conjoint(Ms, N, M, P) :-
    M = mot(_, _, _, _, _, H, D, _, _),
    (   \+ base(D, conj) -> P = M
    ;   N > 0, mot_au(Ms, H, MH) -> N1 is N - 1, premier_conjoint(Ms, N1, MH, P)
    ;   throw(error(domain_error(arbre_de_dependance, Ms), context(fidelite_definitions:premier_conjoint/3, 'conj sans tête ou cyclique')))
    ).

% le premier ancêtre porté à partir du mot au rang I (compris)
ancetre_porte(X, R, P, Ms, I, A) :- ancetre_porte_(X, R, P, Ms, I, [], A).
ancetre_porte_(X, R, P, Ms, I, Vus, A) :-
    mot_au(Ms, I, M), \+ memberchk(I, Vus),
    (   porte(X, R, P, M) -> A = M
    ;   M = mot(_, _, _, _, _, H, _, _, _), ancetre_porte_(X, R, P, Ms, H, [I|Vus], A)
    ).

% l'adposition ou le mark d'un mot : son premier dépendant case ou mark
marque_du_mot(Ms, I, C) :-
    member(C, Ms), C = mot(_, _, _, _, _, I, D, _, _), base(D, B), memberchk(B, [case, mark]), !.

% --- La couverture d'un mot (FDEF-1, 2 et 3) --------------------------------------------------------------------------

couverture(X, R, P, Ms, Positions, M, Categorie) :-
    (   porte(X, R, P, M) -> Categorie = porte
    ;   tete_de_locution(Ms, M, T), marque_de_lien_ou_dispense(X, R, P, Ms, Positions, T, C0) -> Categorie = C0
    ;   marque_de_lien_ou_dispense(X, R, P, Ms, Positions, M, C0) -> Categorie = C0
    ;   impliquee(X, R, P, M) -> Categorie = dispense(implique_par_la_personne)
    ).

% implique_par_la_personne : les mots que definitions:impliquee/2 écarte d'un aspect : l'occurrence d'une unité écartée, ou un mot dont le
% lemme est l'un de ceux du gabarit de la personne (un titre, « male saint », n'est jamais une unité : sa dispense se lit ici)
impliquee(X, R, P, M) :-
    R > 1, M = mot(I, _, _, _, _, _, _, _, _), x_impliquees(X, impliques(Occs, Mg)),
    (   memberchk(o(R, P, I), Occs) -> true
    ;   x_l(X, L), definitions:lemme(L, M, W), definitions:impliquee(Mg, mot(W))
    ).

% un membre fixed, flat ou goeswith d'une locution dont la tête est en case ou mark
tete_de_locution(Ms, M, T) :-
    M = mot(_, _, _, _, _, H, D, _, _), base(D, B), memberchk(B, [fixed, flat, goeswith]),
    mot_au(Ms, H, MH), MH = mot(_, _, _, _, _, _, DH, _, _), base(DH, BH),
    (   memberchk(BH, [case, mark]) -> T = MH ; tete_de_locution(Ms, MH, T) ).

% FDEF-1.3 : une adposition ou un mark qui ne nie pas, dont le complément et un gouverneur sont portés ; si son complément ou son
% gouverneur est dispensé par sa position, elle suit cette dispense
marque_de_lien_ou_dispense(X, R, P, Ms, Positions, mot(_, _, _, _, Tr, H, D, _, _), Categorie) :-
    base(D, B), memberchk(B, [case, mark]), \+ memberchk('Polarity'='Neg', Tr),
    mot_au(Ms, H, Complement),
    premier_conjoint(Ms, Complement, Premier), Premier = mot(_, _, _, _, _, G, _, _, _),
    (   porte(X, R, P, Complement), ancetre_porte(X, R, P, Ms, G, _) -> Categorie = marque_de_lien
    ;   ( Dispense = Complement ; mot_au(Ms, G, Dispense) ), classe_de_dispense(X, R, P, Positions, Dispense, Classe)
    ->  Categorie = dispense(Classe)
    ).
classe_de_dispense(X, R, P, Positions, M, Classe) :-
    M = mot(I, _, _, _, _, _, _, _, _),
    (   memberchk(I-Classe, Positions) -> true
    ;   impliquee(X, R, P, M) -> Classe = implique_par_la_personne
    ).

% --- Le bilan lexical (FDEF-1) ----------------------------------------------------------------------------------------

bilan_definition(N, L, Def, Bilan) :-
    must_be(atom, N), must_be(oneof([en, fr]), L), must_be(compound, Def),
    contexte(N, L, Def, X),
    b_setval(definitions_langue, L),
    bilans(X, Bilan).

% le bilan de toutes les parties lues : la notice d'un individu ou d'un récit (FDEF-8), puis les parties examinées
bilans(X, Bilan) :-
    x_notices(X, Notices), x_parties(X, Examinees),
    append(Notices, Examinees, Parties),
    bilans_de(X, Parties, Bilan).
formes_du_reste(X, Parties, Formes) :-
    bilans_de(X, Parties, Bilan),
    findall(F, member(mot(_, _, _, F, reste(_)), Bilan), Formes).
bilans_de(X, Parties, Bilan) :-
    maplist(bilan_de_partie(X), Parties, Bilans),
    append(Bilans, Bilan).

bilan_de_partie(X, p(R, Net, _, Ph), Bilan) :-
    (   R > 1, definitions:lettres_doublees(Net)
    ->  findall(mot(R, P, I, F, dispense(lettre_doublee)),
                ( nth1(P, Ph, phrase(Ms)), member(mot(I, F, _, _, _, _, _, _, _), Ms) ), Bilan)
    ;   x_l(X, L), type_du_bilan(X, R, Ph, Type),
        bilan_par_couverture(L, Type, Ph, couverture(X, R), B0),
        findall(mot(R, P, I, F, C), member(mot(P, I, F, C), B0), Bilan)
    ).

% le type que bilan_mots lit pour les dispenses de position : la classe dispense le contexte avant « : », sauf quand il n'est pas impliqué
% (FDEF-4, C5 : fidelite:contexte_coupe/3) : ses mots passent alors au reste ; une partie de gabarit est lue entière
type_du_bilan(_, R, _, aspect) :- R > 1, !.
type_du_bilan(X, 1, Ph, Type) :-
    x_type(X, T),
    (   T == classe, contexte_non_implique(X, Ph) -> Type = classe_au_contexte_exige ; Type = T ).
contexte_non_implique(X, Ph) :-
    x_l(X, L),
    definitions:mots(Ph, Ws0), definitions:defini(Ws0, Ws), definitions:segments_complets(L, Ws, Ss),
    fidelite:contexte_coupe(L, Ws0, Ss).

% --- La polarité (FDEF-2) ---------------------------------------------------------------------------------------------

% les unités exigées dont le lecteur, sur la seule lecture de leur partie, nie une occurrence
polarite(X, Valeurs) :-
    x_parties(X, Parties),
    maplist(occurrences_niees(X), Parties, Os0), append(Os0, Niees),
    x_trace(X, Trace),
    findall(V, ( member(u(_, _, U, Os), Trace), is_list(Os), member(O, Os), memberchk(O, Niees), terme_d_unite(U, V) ), Vs),
    sort(Vs, Valeurs).

occurrences_niees(X, p(R, Net, _, Ph), Niees) :-
    x_l(X, L), x_type(X, T), x_cs(X, Cs),
    (   R > 1, definitions:lettres_doublees(Net) -> Niees = []
    ;   (   R == 1, T == scene, memberchk(assertions(Fs0), Cs) -> Fs = Fs0     % la lecture de la partie propre, déjà faite
        ;   interpretation:interpreter(Net, L, description, Ph, Fs)
        ),
        findall(o(R, P, I), ( member(polarite(A, neg), Fs), position(A, P, I) ), Niees)
    ).

% le mot d'une assertion : e_P_I (entité), v_P_I (événement), q_P_I (propriété), n_e_P_I (nom)
position(A, P, I) :-
    atom(A), atomic_list_concat(Parts, '_', A),
    (   Parts = [K, SP, SI], memberchk(K, [e, v, q]) -> true ; Parts = [n, e, SP, SI] ),
    atom_number(SP, P), atom_number(SI, I).

% --- Les liens (FDEF-3) -----------------------------------------------------------------------------------------------

% les pertes de structure : les arcs de l'arbre entre unités portées qui ne sont ni internes ni écrits, puis le lien de chaque groupe
% qui ne vient pas de la partie propre
liens(X, Liens) :-
    x_parties(X, Parties),
    findall(Lien, ( member(p(R, Net, _, Ph), Parties), \+ ( R > 1, definitions:lettres_doublees(Net) ),
                    nth1(P, Ph, phrase(Ms)), member(M, Ms), lien_du_mot(X, R, P, Ms, M, Lien) ), Arcs),
    liens_des_groupes(X, Groupes),
    append(Arcs, Groupes, Tous),
    list_to_set(Tous, Liens).

lien_du_mot(X, R, P, Ms, M, lien(Niveau, Classe, U1, U2, Marque)) :-
    porte(X, R, P, M),
    gouverneur_du_lien(X, R, P, Ms, M, Classe, Gouverneur),
    niveau(X, R, P, Ms, M, Gouverneur, Niveau, U1, U2),
    memberchk(Niveau, [proche, separe]),
    M = mot(I, _, _, _, _, _, _, _, _),
    (   marque_du_mot(Ms, I, mot(_, F, _, _, _, _, _, _, _)) -> downcase_atom(F, Marque) ; Marque = '-' ).

% conj n'est pas un lien (FDEF-4), mais un conjoint qui a sa propre adposition a pour gouverneur celui du premier conjoint
gouverneur_du_lien(X, R, P, Ms, M, Classe, Gouverneur) :-
    M = mot(I, _, _, _, _, H, D, _, _),
    (   base(D, conj)
    ->  marque_du_mot(Ms, I, _),
        premier_conjoint(Ms, M, mot(_, _, _, _, _, G, DP, _, _)), base(DP, Classe)
    ;   base(D, Classe), G = H
    ),
    ancetre_porte(X, R, P, Ms, G, Gouverneur),
    Gouverneur \== M.

niveau(X, R, P, Ms, M, H, Niveau, U1, U2) :-
    M = mot(I, _, _, _, _, _, _, _, _), H = mot(J, _, _, _, _, _, _, _, _),
    entrees(X, o(R, P, I), Ei), entrees(X, o(R, P, J), Ej),
    (   member(u(_, _, _, Os), Ei), memberchk(o(R, P, J), Os) -> Niveau = interne
    ;   R == 1, ecrit(X, Ms, P, M, H) -> Niveau = ecrit
    ;   member(u(G, A, U1, _), Ei), member(u(G, A, U2, _), Ej) -> Niveau = proche
    ;   Niveau = separe, Ei = [u(_, _, U1, _)|_], Ej = [u(_, _, U2, _)|_]
    ).

% « écrit » : une contrainte dit CE lien entre CES occurrences (M : le dépendant, H : son gouverneur)
ecrit(X, Ms, P, M, H) :-
    x_cs(X, Cs), M = mot(I, _, _, _, _, _, _, _, _), H = mot(J, _, _, _, _, _, _, _, _),
    (   memberchk(assertions(Fd), Cs), ecrit_dans_le_graphe(Fd, Ms, P, I, J) -> true
    ;   ecrit_par_complement(X, Cs, Ms, P, I, J) -> true
    ;   ecrit_par_porteur(X, Cs, P, I, J)
    ).

ecrit_dans_le_graphe(Fd, Ms, P, I, J) :-
    member(F, Fd),
    (   F = role(A, _, B) -> entre(A, B, P, I, J)
    ;   F = coref(A, B) -> entre(A, B, P, I, J)
    ;   F = propriete(A, B, _, _) -> entre(A, B, P, I, J)
    ;   F = relation(_, A, Rel, B, _)                          % « relation de même préposition »
    ->  entre(A, B, P, I, J), marque_du_mot(Ms, I, mot(_, _, Lm, _, _, _, _, _, _)), downcase_atom(Lm, Prep),
        downcase_atom(Rel, Prep)
    ), !.
entre(A, B, P, I, J) :-
    position(A, P, PA), position(B, P, PB),
    ( PA == I, PB == J -> true ; PA == J, PB == I ).

% complement(r, Prép, c_K), K le rang de la préposition du dépendant : le complément est le premier nom commun après elle
% (definitions.pl) ; r est identifiable quand une seule unité de l'alternative est hors du complément, et c'est le gouverneur
ecrit_par_complement(X, Cs, Ms, P, I, J) :-
    marque_du_mot(Ms, I, mot(K, _, _, _, _, _, _, _, _)),
    atomic_list_concat([c, K], '_', C), memberchk(complement(r, _, C), Cs), memberchk(tete(C, _), Cs),
    complement_lu(Ms, K, T),
    entrees(X, o(1, P, I), Ei),
    (   T == I -> true ; member(u(_, _, _, Os), Ei), memberchk(o(1, P, T), Os) -> true ),
    member(u(G, A, _, _), Ei),
    x_exige(X, Exige), nth1(G, Exige, un_de(As)), nth1(A, As, Alt),
    findall(U, member(u(G, A, U, _), Ei), Complement),
    subtract(Alt, Complement, [Autre]),
    entrees(X, o(1, P, J), Ej), memberchk(u(G, A, Autre, _), Ej), !.
complement_lu(Ms, K, T) :-
    member(M, Ms), M = mot(T, _, _, _, _, _, _, _, _), T > K,
    definitions:nominal(M), \+ definitions:propre(M), !.

% porteur(r, p) : le lien d'une unité d'attribut (premier groupe) et d'une unité du porteur (second groupe)
ecrit_par_porteur(X, Cs, P, I, J) :-
    memberchk(porteur(r, p), Cs), once(( memberchk(nom(p, _), Cs) ; memberchk(tete(p, _), Cs) )),
    entrees(X, o(1, P, I), Ei), entrees(X, o(1, P, J), Ej),
    (   memberchk(u(1, _, _, _), Ei), memberchk(u(2, _, _, _), Ej)
    ;   memberchk(u(2, _, _, _), Ei), memberchk(u(1, _, _, _), Ej)
    ), !.

% un lien par groupe qui ne vient pas de la partie propre, avec le premier groupe : aspect, personne héritée, parenthèse
liens_des_groupes(X, Liens) :-
    x_trace(X, Trace),
    findall(G, member(u(G, _, _, _), Trace), Gs0), sort(Gs0, Gs),
    findall(lien(separe, Classe, U1, U2, '-'),
            ( member(G, Gs), G > 1, memberchk(u(G, _, U1, O), Trace), classe_du_groupe(O, Classe),
              memberchk(u(1, _, U2, _), Trace) ),
            Liens).
classe_du_groupe(heritee, personne_heritee).
classe_du_groupe(parenthese(_), parenthese).
classe_du_groupe([o(R, _, _)|_], aspect) :- R > 1.

% --- La coordination lue en union (FDEF-4, C1) ------------------------------------------------------------------------

% le premier groupe, qui vient de la partie propre, lu comme l'union de plusieurs segments : reconnue, ou nommée
coordination(X, Rs) :-
    x_n(X, N), x_l(X, L), x_type(X, T), x_exige(X, Exige),
    (   memberchk(T, [classe, genre, concept, attribut]), Exige = [un_de([_, _|_])|_],
        segments_de_l_union(N, L, T, Ss), fidelite:union_non_resolue(N, L, Ss, Termes)
    ->  Rs = [coordination_non_resolue(Termes)]
    ;   Rs = []
    ).
% les segments que la définition lit comme des alternatives (definitions.pl)
segments_de_l_union(N, L, T, Ss) :-
    (   libelles_lus:partie(N, L, 1, _, _, _, Ph) -> true ; existence_error(analyse_du_libelle, N-L) ),
    definitions:mots(Ph, Ws0),
    (   memberchk(T, [classe, attribut]) -> definitions:defini(Ws0, Ws), definitions:segments_complets(L, Ws, Ss)
    ;   T == genre -> definitions:segments_complets(L, Ws0, Ss)
    ;   definitions:segments(Ws0, Ss0), exclude(definitions:cite, Ss0, Ss)
    ).
