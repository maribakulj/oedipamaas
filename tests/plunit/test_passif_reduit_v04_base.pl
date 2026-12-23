/*  TESTS DE SPÉCIFICATION de PR-1 v0.4 sur la VRAIE base : les libellés que la spécification et la mission nomment.

    SPÉCIFICATION : SPEC_PASSIF_REDUIT.md, version 0.4 (23/12), SHA-256 c3f4fafc395933848f5bb724290dde3f2e4fe8943543959308185b8e8dcfc965,
    § 3 quater (R1 à R4, rôles obliques, prudence). Le pendant sans base, à attestations posées, est test_passif_reduit_spec.pl.

    DEMANDE OEDIPAMAAS_BASE (iconclass.qlf, wordnet.qlf, ressources.qlf, libelles_lus, definitions_index) ; sinon tout est SAUTÉ, avec un
    message sur la sortie d'erreur.

    CE QUE CES TESTS SUPPOSENT, ET QUE LA BASE DU 15/12 DÉMENT EN PARTIE. R1 ne lit le passif que pour un lemme attesté avec `obj`. Les
    exemples supposent : « set out » et « come » NON attestés ; « heal », « change », « baptize », « suckle » attestés ; et, pour que les
    obliques soient corrigés, « beloved », « enthrone » et « mean » (ou « mention ») lus par la règle. Les comptes d'attestation de la base
    chargée sont écrits au début du passage et à chaque échec (compte brut : analyse de la base, lemmes corrigés par analyse_corrigee).
    Un échec dont la supposition est fausse dans la base n'est pas, à lui seul, une faute de l'implémentation : la spécification est à
    décider. Ces tests ne sont pas ajustés à la base.

    Groupes : passif_reduit_v04_base (les exemples que la spécification nomme) ; passif_reduit_v04_base_a_decider (les obliques sur des
    verbes que la lettre de R1 ne fait peut-être pas lire par la règle).  */
:- encoding(utf8).

:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).

base_disponible :-
    getenv('OEDIPAMAAS_BASE', B), B \== '',
    forall(member(F, ['/iconclass.qlf', '/wordnet.qlf', '/ressources.qlf']), ( atom_concat(B, F, C), exists_file(C) )),
    forall(member(F, ['/libelles_lus', '/definitions_index']),
           ( member(E, ['.qlf', '.pl']), atomic_list_concat([B, F, E], C), exists_file(C) -> true )).

:- ( base_disponible -> true
   ; format(user_error, "test_passif_reduit_v04_base : OEDIPAMAAS_BASE absente ou incomplète, tests sautés~n", []) ).

:- dynamic chargee/0.

charger :- chargee, !.
charger :-
    source_file(charger, Ici), !, file_directory_name(Ici, Dir),
    atom_concat(Dir, '/../../oedipamaas/socle', Socle),
    asserta(user:file_search_path(socle_pr1, Socle)),
    use_module(socle_pr1(oedipamaas), []),
    getenv('OEDIPAMAAS_BASE', B),
    oedipamaas:charger_base(B),
    forall(member(F, ['/ressources.qlf', '/libelles_lus', '/definitions_index']), ( atom_concat(B, F, C), load_files(C, []) )),
    use_module(socle_pr1(requetes_iconclass), []),
    use_module(socle_pr1(analyse_corrigee), []),
    assertz(chargee),
    forall(member(U, [suckle, baptize, heal, change, 'set out', come, beloved, enthrone, mention, mean]),
           ( attestations(U, N), format(user_error, "  base : « ~w » avec obj : ~d~n", [U, N]) )).

% attestations(+Unite, -N) : propositions anglaises où le lemme (et sa particule compound:prt) a un `obj`
attestations(U, N) :-
    findall(x, ( libelles_lus:partie(_, en, _, _, _, _, Ph0), Ph0 \== [],
                 ( catch(analyse_corrigee:corriger_analyse(en, Ph0, Ph), _, fail) -> true ; Ph = Ph0 ),
                 member(phrase(Ms), Ph), member(mot(V, _, L, Cat, _, _, _, _, _), Ms), Cat == 'VERB', unite(Ms, V, L, U),
                 member(mot(_, _, _, _, _, V, obj, _, _), Ms) ), Xs),
    length(Xs, N).
unite(Ms, V, L, U) :-
    ( member(mot(_, _, P, _, _, V, 'compound:prt', _, _), Ms) -> downcase_atom(P, P1), atomic_list_concat([L, P1], ' ', U) ; U = L ).

% --- la compilation et ses rôles ------------------------------------------------------------------------------------------------------

compiler(N, c(St, S, Nec, Rs)) :-
    charger,
    once(requetes_iconclass:compiler(N, en, compilation(N, en, _, S, Nec, St, Rs, _))).

atomes(aucune, []).
atomes(requete(_, F), As) :- formule(F, As).
formule(F, As) :- ( ( F = et(Fs) ; F = ou(Fs) ) -> maplist(formule, Fs, Ass), append(Ass, As) ; As = [F] ).

memes(As, X0, Xs) :-
    findall(Y, ( member(X, X0), ( member(meme(X, Y), As) ; member(meme(Y, X), As) ), \+ member(Y, X0) ), N0),
    sort(N0, N), ( N == [] -> Xs = X0 ; append(X0, N, X1), memes(As, X1, Xs) ).
designations(As, X, Ws) :-
    memes(As, [X], Xs),
    findall(W, ( member(Y, Xs), ( member(nom(Y, Ks), As), member(K, Ks) ; member(type(Y, K), As) ),
                 downcase_atom(K, C), atomic_list_concat(Ws0, ' ', C), member(W, Ws0) ), Ws).
role(S, Lemme, Role, Qui) :-
    atomes(S, As), member(evenement(V, Lemme), As), member(role(V, Role, X), As), designations(As, X, Ws), memberchk(Qui, Ws), !.

verifier(Quoi, Lemmes, But, Obtenu) :-
    (   \+ But
    ->  findall(U-N, ( member(U, Lemmes), attestations(U, N) ), Cs),
        format(user_error, "~n  ECHEC ~q : attestations ~w ; obtenu ~q~n", [Quoi, Cs, Obtenu]), fail
    ;   true ).

% ================================================================================================================================

:- begin_tests(passif_reduit_v04_base, [condition(base_disponible), setup(charger)]).

% R1 : « Jehoram set out » : la lecture actuelle (Jehoram agent)
test(jehoram_set_out) :-
    compiler('71L1521', c(_, S, _, Rs)),
    verifier(jehoram_pas_patient, ['set out'], \+ role(S, set, patient, jehoram), S-Rs),
    verifier(jehoram_agent, ['set out'], role(S, set, agent, jehoram), S-Rs).
% R1 et R2 : « by night Joshua and his army come to the rescue of Gibeon »
test(joshua_come) :-
    compiler('71E5293', c(_, S, _, Rs)),
    verifier(night_pas_agent, [come], \+ role(S, come, agent, night), S-Rs),
    verifier(joshua_pas_patient, [come], \+ role(S, come, patient, joshua), S-Rs),
    verifier(joshua_agent, [come], role(S, come, agent, joshua), S-Rs).
% R3 : aucun patient, raison nommée. 71E114231 porte aussi « Moses may be shown fleeing » (construction modale) : la ligne peut rester
% `non_prise_en_charge` ; elle ne doit pas être `compilee`
test(miracle_of_the_rod) :-
    compiler('71E114231', c(St, S, Nec, Rs)),
    verifier(raison, [change], memberchk(passif_reduit_patient_ambigu(_), Rs), St-Rs),
    verifier(pas_compilee, [change], St \== compilee, St-Rs),
    forall(( member(Q, [miracle, rod]), member(R, [patient, agent]) ),
           verifier(sans(R, Q), [change], ( \+ role(S, change, R, Q), \+ role(Nec, change, R, Q) ), S-Nec)).
test(ex_voto_of_the_woman) :-
    compiler('11D316', c(St, S, Nec, Rs)),
    verifier(raison, [heal], memberchk(passif_reduit_patient_ambigu(_), Rs), St-Rs),
    verifier(partielle, [heal], St == partielle, St-Rs),
    forall(( member(Q, ['ex-voto', woman]), member(R, [patient, agent]) ),
           verifier(sans(R, Q), [heal], ( \+ role(S, heal, R, Q), \+ role(Nec, heal, R, Q) ), S-Nec)).
% R4 : « St. Augustine baptized by St. Ambrose of Milan »
test(augustine_ambrose) :-
    compiler('11H(AUGUSTINE)32', c(_, S, _, Rs)),
    verifier(ambrose_agent, [baptize], role(S, baptize, agent, ambrose), S-Rs),
    verifier(augustine_patient, [baptize], role(S, baptize, patient, augustine), S-Rs),
    verifier(augustine_pas_agent, [baptize], \+ role(S, baptize, agent, augustine), S-Rs).
test(samuel_hannah) :-
    compiler('71F8131', c(_, S, _, Rs)),
    verifier(samuel_patient, [suckle], role(S, suckle, patient, samuel), S-Rs),
    verifier(hannah_agent, [suckle], role(S, suckle, agent, hannah), S-Rs),
    verifier(samuel_pas_agent, [suckle], \+ role(S, suckle, agent, samuel), S-Rs).

:- end_tests(passif_reduit_v04_base).

:- begin_tests(passif_reduit_v04_base_a_decider, [condition(base_disponible), setup(charger)]).

% « Philyra beloved by Saturn, occasionally in the shape of a horse » : pas de lieu
test(philyra_sans_lieu) :-
    compiler('91B11121', c(_, S, Nec, Rs)),
    forall(member(Q, [shape, horse]),
           verifier(sans_lieu(Q), [beloved], ( \+ role(S, _, lieu, Q), \+ role(Nec, _, lieu, Q) ), S-Rs)).
% « God the Father enthroned, usually with sceptre and/or globe » : pas d'instrument
test(dieu_trone_sans_instrument) :-
    compiler('11C211', c(_, S, Nec, Rs)),
    forall(member(Q, [sceptre, globe]),
           verifier(sans_instrument(Q), [enthrone], ( \+ role(S, _, instrument, Q), \+ role(Nec, _, instrument, Q) ), S-Rs)).
% « … not mentioned or meant under 31 A 25 1 up to 31 A 25 6 » : le fragment de notation ne reçoit aucun rôle
test(fragment_de_notation) :-
    compiler('31A259', c(_, S, Nec, Rs)),
    forall(member(Q, [a, '31', '25', '1', '6']),
           verifier(sans_role(Q), [mention, mean], ( \+ role(S, _, _, Q), \+ role(Nec, _, _, Q) ), S-Rs)).

:- end_tests(passif_reduit_v04_base_a_decider).
