/*  TESTS DE SPÉCIFICATION de PR-1 sur la VRAIE base : les libellés que la spécification et la mission nomment.

    SPÉCIFICATION : SPEC_PASSIF_REDUIT.md, version 0.6 (23/12), SHA-256 8c90287345dd4505791a98ec446b0c66e3e22e82c547b7b3e621fcc38b1ac427,
    § 3 quater à § 3 sexies. Le pendant sans base est test_passif_reduit_spec.pl.

    DEMANDE OEDIPAMAAS_BASE (iconclass.qlf, wordnet.qlf, ressources.qlf, libelles_lus, definitions_index) ; sinon tout est SAUTÉ, avec un
    message sur la sortie d'erreur. Depuis la v0.5, aucun attendu ne dépend d'une attestation de transitivité dans la base.

    11HH(ODILIA)32 (« St. Odilia baptized by bishop Erhard ») est à lettres doublées, donc non prise en charge par compiler/3 : ses analyses
    stockées sont lues par interpreter/7 avec l'option libelle_iconclass. « X set free by Y » et « by lightning » sur un participe sans
    auxiliaire n'ont pas de libellé réel : ils sont dans le fichier sans base.
    « by force » : le seul libellé réel (12A92, « conversion of Jews by force ») n'a pas de verbe ; fichier sans base.
*/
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
    use_module(socle_pr1(interpretation), []),
    assertz(chargee).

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

verifier(Quoi, But, Obtenu) :-
    ( \+ But -> format(user_error, "~n  ECHEC ~q : obtenu ~q~n", [Quoi, Obtenu]), fail ; true ).

% la lecture des analyses stockées d'un libellé, avec l'option de définition
lire(N, Fs) :-
    charger, once(libelles_lus:partie(N, en, 1, _, Net, _, Ph)),
    once(interpretation:interpreter(Net, en, description, 0, Ph, Fs, [libelle_iconclass])).
role_f(Fs, Lemme, Role, Qui) :-
    member(evenement(V, Lemme, _), Fs), member(role(V, Role, E), Fs),
    ( member(nom(_, E, K, _), Fs) ; member(entite(E, K, _), Fs) ),
    downcase_atom(K, C), atomic_list_concat(Ws, ' ', C), memberchk(Qui, Ws), !.

sans_raison_passive(Rs) :-
    \+ memberchk(passif_reduit_avec_attribut(_), Rs), \+ memberchk(passif_reduit_voix_indeterminee(_), Rs),
    \+ memberchk(passif_reduit_indetermine(_), Rs), \+ memberchk(passif_reduit_patient_ambigu(_), Rs),
    \+ memberchk(oblique_non_lu(_, _), Rs).

% ================================================================================================================================

:- begin_tests(passif_reduit_v05_base, [condition(base_disponible), setup(charger)]).

% R1 : « set » (forme = lemme) sans agent « by » : la lecture actuelle
test(jehoram_set_out) :-
    compiler('71L1521', c(_, S, _, Rs)),
    verifier(jehoram_pas_patient, \+ role(S, set, patient, jehoram), S-Rs),
    verifier(jehoram_agent, role(S, set, agent, jehoram), S-Rs),
    verifier(sans_raison_passive, sans_raison_passive(Rs), Rs).
% R1 et R2 : « by night Joshua and his army come to the rescue of Gibeon »
test(joshua_come) :-
    compiler('71E5293', c(_, S, _, Rs)),
    verifier(night_pas_agent, \+ role(S, come, agent, night), S-Rs),
    verifier(joshua_pas_patient, \+ role(S, come, patient, joshua), S-Rs),
    verifier(joshua_agent, role(S, come, agent, joshua), S-Rs),
    verifier(sans_raison_passive, sans_raison_passive(Rs), Rs).
% R2 : « Jonathan designated by lot as the perjurer »
test(jonathan_by_lot) :-
    compiler('71G235', c(St, S, Nec, Rs)),
    verifier(raison, memberchk(by_non_agentif(_), Rs), St-Rs),
    verifier(partielle, St \== compilee, St-Rs),
    verifier(lot_pas_agent, ( \+ role(S, designate, agent, lot), \+ role(Nec, designate, agent, lot) ), S-Nec),
    verifier(jonathan_pas_agent, \+ role(S, designate, agent, jonathan), S),
    verifier(jonathan_patient, role(S, designate, patient, jonathan), S-Rs).
% « by servant » reste agent
test(bathsheba_by_servant) :-
    compiler('71H712', c(_, S, _, Rs)),
    verifier(servant_agent, role(S, attend, agent, servant), S-Rs),
    verifier(bathsheba_patient, role(S, attend, patient, bathsheba), S-Rs),
    verifier(pas_non_agentif, \+ memberchk(by_non_agentif(_), Rs), Rs).
% « by bishop Erhard » reste agent
test(odilia_by_bishop_erhard) :-
    lire('11HH(ODILIA)32', Fs),
    verifier(erhard_agent, ( role_f(Fs, baptize, agent, erhard) ; role_f(Fs, baptize, agent, bishop) ), Fs),
    verifier(odilia_pas_agent, \+ role_f(Fs, baptize, agent, odilia), Fs),
    % v0.6 : R4 s'applique au nom complété par le participe
    verifier(odilia_patient, role_f(Fs, baptize, patient, odilia), Fs),
    verifier(st_pas_patient, \+ ( role_f(Fs, baptize, patient, st) ; role_f(Fs, baptize, patient, 'st.') ), Fs).
% R3 précisée : NOUN « of » PROPN garde son patient
test(queen_of_sheba) :-
    compiler('71I333', c(_, S, _, Rs)),
    verifier(queen_patient, role(S, enthrone, patient, queen), S-Rs),
    verifier(pas_ambigu, \+ memberchk(passif_reduit_patient_ambigu(_), Rs), Rs).
test(head_of_john) :-
    compiler('73C1337', c(St, S, _, Rs)),
    verifier(head_patient, role(S, bring, patient, head), St-S-Rs),
    verifier(pas_ambigu, \+ memberchk(passif_reduit_patient_ambigu(_), Rs), Rs).
% R3 : aucun patient, raison nommée. 71E114231 porte aussi « Moses may be shown fleeing » (construction modale) : la ligne peut rester
% `non_prise_en_charge` ; elle ne doit pas être `compilee`
test(miracle_of_the_rod) :-
    compiler('71E114231', c(St, S, Nec, Rs)),
    verifier(raison, memberchk(passif_reduit_patient_ambigu(_), Rs), St-Rs),
    verifier(pas_compilee, St \== compilee, St-Rs),
    forall(( member(Q, [miracle, rod]), member(R, [patient, agent]) ),
           verifier(sans(R, Q), ( \+ role(S, change, R, Q), \+ role(Nec, change, R, Q) ), S-Nec)).
test(ex_voto_of_the_woman) :-
    compiler('11D316', c(St, S, Nec, Rs)),
    verifier(raison, memberchk(passif_reduit_patient_ambigu(_), Rs), St-Rs),
    verifier(partielle, St == partielle, St-Rs),
    forall(( member(Q, ['ex-voto', woman]), member(R, [patient, agent]) ),
           verifier(sans(R, Q), ( \+ role(S, heal, R, Q), \+ role(Nec, heal, R, Q) ), S-Nec)).
% R4 : « St. Augustine baptized by St. Ambrose of Milan »
test(augustine_ambrose) :-
    compiler('11H(AUGUSTINE)32', c(_, S, _, Rs)),
    verifier(ambrose_agent, role(S, baptize, agent, ambrose), S-Rs),
    verifier(augustine_patient, role(S, baptize, patient, augustine), S-Rs),
    verifier(augustine_pas_agent, \+ role(S, baptize, agent, augustine), S-Rs).
test(samuel_hannah) :-
    compiler('71F8131', c(_, S, _, Rs)),
    verifier(samuel_patient, role(S, suckle, patient, samuel), S-Rs),
    verifier(hannah_agent, role(S, suckle, agent, hannah), S-Rs),
    verifier(samuel_pas_agent, \+ role(S, suckle, agent, samuel), S-Rs).

% « beloved » reste lu (exception en « -ed ») ; « in the shape of » n'est pas un lieu
test(philyra_beloved) :-
    compiler('91B11121', c(_, S, Nec, Rs)),
    verifier(philyra_patient, role(S, beloved, patient, philyra), S-Rs),
    verifier(saturn_agent, role(S, beloved, agent, saturn), S-Rs),
    forall(member(Q, [shape, horse]),
           verifier(sans_lieu(Q), ( \+ role(S, _, lieu, Q), \+ role(Nec, _, lieu, Q) ), S-Rs)).
% « God the Father enthroned, usually with sceptre and/or globe » : pas d'instrument
test(dieu_trone_sans_instrument) :-
    compiler('11C211', c(_, S, Nec, Rs)),
    forall(member(Q, [sceptre, globe]),
           verifier(sans_instrument(Q), ( \+ role(S, _, instrument, Q), \+ role(Nec, _, instrument, Q) ), S-Rs)).
% « … not mentioned or meant under 31 A 25 1 up to 31 A 25 6 » : le fragment de notation ne reçoit aucun rôle
test(fragment_de_notation) :-
    compiler('31A259', c(_, S, Nec, Rs)),
    forall(member(Q, [a, '31', '25', '1', '6']),
           verifier(sans_role(Q), ( \+ role(S, _, _, Q), \+ role(Nec, _, _, Q) ), S-Rs)).

% v0.6 : « in the likeness of » n'est pas un lieu (« Iris fetched in the likeness of Laodice »)
test(iris_likeness) :-
    compiler('94F311', c(St, S, Nec, Rs)),
    verifier(raison, memberchk(oblique_non_lu(_, in), Rs), St-Rs),
    verifier(pas_compilee, St \== compilee, St-Rs),
    forall(member(Q, [likeness, laodice]),
           verifier(sans_lieu(Q), ( \+ role(S, _, lieu, Q), \+ role(Nec, _, lieu, Q) ), S-Nec)).
% v0.6 : « in the presence of » n'entre pas dans la liste : le lieu reste
test(joshua_presence) :-
    compiler('71E421', c(_, S, _, Rs)),
    verifier(lieu_presence, role(S, encourage, lieu, presence), S-Rs),
    verifier(pas_oblique_non_lu, \+ memberchk(oblique_non_lu(_, _), Rs), Rs),
    verifier(joshua_patient, role(S, encourage, patient, joshua), S),
    verifier(moses_agent, role(S, encourage, agent, moses), S).

:- end_tests(passif_reduit_v05_base).
