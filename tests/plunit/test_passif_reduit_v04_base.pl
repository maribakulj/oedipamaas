/*  TESTS DE SPÉCIFICATION de PR-1 sur la VRAIE base : les libellés que la spécification et la mission nomment.

    SPÉCIFICATION : SPEC_PASSIF_REDUIT.md, version v0.8 (23/12), SHA-256 c614952c9708a889f5379ca461d99b01ddefdf4a8f0ce0771ddf5b20904afe28,
    § 3 quater à § 3 octies. Le pendant sans base est test_passif_reduit_spec.pl ; les lectures choisies (L1 à L6) y sont écrites.

    v0.8 (§ 3 octies), sur le vrai WordNet 3.0. « by » : agent seulement si la tête est un nom propre ou un nom commun dont tous les sens sont
    person, animal ou group. servant (person, state), mother (person, substance, cognition), night (state, time), force, water, lightning, hand,
    bitch, elder ne sont donc PAS des agents. « in » : lieu seulement si la tête a un sens de lieu ou d'objet et aucun sens de forme ou
    d'attribut (L2) : likeness (artifact, attribute), shape (body, attribute…), presence (location, attribute…) n'en donnent pas ; house en donne.

    v0.7 (§ 3 septies) : le statut de definitions_index est lu par l'interface publique : outils/definitions/compiler_definitions.pl est lancé
    sur une base temporaire (liens vers iconclass, wordnet et ressources ; libelles_lus restreint aux notations nommées et à leurs ancêtres) ;
    la base désignée n'est pas modifiée.

    DEMANDE OEDIPAMAAS_BASE (iconclass.qlf, wordnet.qlf, ressources.qlf, libelles_lus, definitions_index) ; sinon tout est SAUTÉ, avec un
    message sur la sortie d'erreur. Depuis la v0.5, aucun attendu ne dépend d'une attestation de transitivité dans la base.

    11HH(ODILIA)32 (« St. Odilia baptized by bishop Erhard ») est à lettres doublées, donc non prise en charge par compiler/3 : ses analyses
    stockées sont lues par interpreter/7 avec l'option libelle_iconclass. « X set free by Y » et « by lightning » sur un participe sans
    auxiliaire n'ont pas de libellé réel : ils sont dans le fichier sans base.
    « by force » : le seul libellé réel (12A92, « conversion of Jews by force ») n'a pas de verbe ; « by night » et « in the house » n'ont pas de
    libellé à participe sans auxiliaire : analyses écrites à la main, lues sur la vraie base par interpreter/7.
*/
:- encoding(utf8).

:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(filesex)).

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
% v0.8 : « servant » a un sens d'état : aucun agent
test(bathsheba_by_servant) :-
    compiler('71H712', c(St, S, Nec, Rs)),
    verifier(raison, memberchk(by_non_agentif(_), Rs), St-Rs),
    verifier(partielle, St \== compilee, St-Rs),
    verifier(servant_pas_agent, ( \+ role(S, attend, agent, servant), \+ role(Nec, attend, agent, servant) ), S-Nec),
    verifier(bathsheba_patient, role(S, attend, patient, bathsheba), S-Rs).
% v0.8 : « bishop » a des sens de nourriture et d'objet : aucun agent ; R4 disparaît : la patiente n'est plus exigée sous son nom
test(odilia_by_bishop_erhard) :-
    lire('11HH(ODILIA)32', Fs),
    verifier(erhard_pas_agent, \+ ( role_f(Fs, baptize, agent, erhard) ; role_f(Fs, baptize, agent, bishop) ), Fs),
    verifier(odilia_pas_agent, \+ role_f(Fs, baptize, agent, odilia), Fs).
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
% v0.8 : R4 disparaît ; aucun agent désigné par le seul « st » (L4)
test(augustine_ambrose) :-
    compiler('11H(AUGUSTINE)32', c(_, S, _, Rs)),
    verifier(pas_d_agent_st, \+ agent_st_seul(S), S-Rs),
    verifier(augustine_patient, role(S, baptize, patient, augustine), S-Rs),
    verifier(augustine_pas_agent, \+ role(S, baptize, agent, augustine), S-Rs).
test(samuel_hannah) :-
    compiler('71F8131', c(_, S, _, Rs)),
    verifier(samuel_patient, role(S, suckle, patient, samuel), S-Rs),
    verifier(hannah_agent, role(S, suckle, agent, hannah), S-Rs),
    verifier(samuel_pas_agent, \+ role(S, suckle, agent, samuel), S-Rs).

% « beloved » reste lu (aucun verbe WordNet « beloved ») ; « shape » n'est pas un lieu
test(philyra_beloved) :-
    compiler('91B11121', c(_, S, Nec, Rs)),
    verifier(philyra_patient, role(S, beloved, patient, philyra), S-Rs),
    verifier(saturn_agent, role(S, beloved, agent, saturn), S-Rs),
    verifier(raison_lieu, memberchk(oblique_non_lu(_, in), Rs), Rs),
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
% v0.8 : « presence » a un sens d'attribut : plus de lieu (L2) ; l'agent « Moses » et le patient restent
test(joshua_presence) :-
    compiler('71E421', c(St, S, Nec, Rs)),
    verifier(raison, memberchk(oblique_non_lu(_, in), Rs), St-Rs),
    verifier(pas_compilee, St \== compilee, St-Rs),
    verifier(sans_lieu, ( \+ role(S, encourage, lieu, presence), \+ role(Nec, encourage, lieu, presence) ), S-Rs),
    verifier(joshua_patient, role(S, encourage, patient, joshua), S),
    verifier(moses_agent, role(S, encourage, agent, moses), S).

:- end_tests(passif_reduit_v05_base).

% ================================================================================================================================
% v0.7 (§ 3 septies) : definitions_index
% ================================================================================================================================

:- prolog_load_context(directory, D), atom_concat(D, '/../../outils/definitions/compiler_definitions.pl', S),
   assertz(script_definitions(S)).

% le conjoint lu par le seul sujet hérité (sans négation), et les lignes sous négation
herite('12B10', symbolize).
herite('71D12', take).
herite('73F3441', behead).
herite('31A25561', close).
nie('46C166').
nie('49D38').
nie('71O97').
nie('71O97(...)').

:- dynamic index_v07/4.                                     % N, Statut, Raisons, Def (définition anglaise)
indexer_v07 :- index_v07(_, _, _, _), !.
indexer_v07 :-
    charger,
    findall(N, ( herite(N, _) ; nie(N) ), Ns0), sort(Ns0, Ns),
    findall(M, ( member(N, Ns), ( M = N ; arbre:ancetre(N, M) ) ), Ms0), sort(Ms0, Ms),
    findall(partie(M, L, R, T, Net, Mq, Ph), ( member(M, Ms), libelles_lus:partie(M, L, R, T, Net, Mq, Ph) ), Cls),
    getenv('OEDIPAMAAS_BASE', Base0), absolute_file_name(Base0, Base, [file_type(directory), access(read)]),
    tmp_file(pr1_base, Dir),
    setup_call_cleanup(
        make_directory(Dir),
        ( forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']),
                 ( directory_file_path(Base, F, De), directory_file_path(Dir, F, Vers), link_file(De, Vers, symbolic) )),
          ecrire_libelles(Dir, Cls), lancer_definitions(Dir), lire_index(Dir, Ts) ),
        delete_directory_and_contents(Dir)),
    forall(member(N, Ns),
           ( memberchk(statut(N, en, St, Rs), Ts), memberchk(definition(N, en, Def), Ts), assertz(index_v07(N, St, Rs, Def)) )).
ecrire_libelles(Dir, Cls) :-
    directory_file_path(Dir, 'libelles_lus.pl', F),
    setup_call_cleanup(
        open(F, write, S, [encoding(utf8)]),
        ( format(S, ":- module(libelles_lus, [partie/7, type/2, aspect/3]).~n:- encoding(utf8).~n:- dynamic partie/7, type/2, aspect/3.~n", []),
          forall(member(C, Cls), format(S, "~q.~n", [C])) ),
        close(S)).
lancer_definitions(Dir) :-
    script_definitions(Script),
    process_create(path(swipl), [Script, Dir],
                   [environment(['LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8']), stdin(null), stdout(null), stderr(pipe(E)), process(P)]),
    set_stream(E, encoding(utf8)), read_string(E, _, Journal), close(E),
    process_wait(P, Statut),
    ( Statut == exit(0) -> true ; format(user_error, "~n  compiler_definitions : ~w~n~s~n", [Statut, Journal]), fail ).
lire_index(Dir, Ts) :-
    directory_file_path(Dir, 'definitions_index.pl', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_termes(S, Ts), close(S)).
lire_termes(S, Ts) :-
    read_term(S, T, []),
    (   T == end_of_file -> Ts = []
    ;   ( T = definition(_, _, _) ; T = statut(_, _, _, _) ) -> Ts = [T|R], lire_termes(S, R)
    ;   lire_termes(S, Ts)
    ).

graphe_index(N, St, Rs, G) :-
    indexer_v07, once(index_v07(N, St, Rs, def(scene, _, _, Cs, _))), memberchk(assertions(G), Cs).
sans_role_graphe(G, Lemme) :- \+ ( member(evenement(V, Lemme, _), G), member(role(V, _, _), G) ).
avec_evenement(G, Lemme) :- memberchk(evenement(_, Lemme, _), G).

:- begin_tests(passif_reduit_v07_base, [condition(base_disponible), setup(charger)]).

test(sujet_herite_index, [forall(herite(N, Lemme))]) :-
    graphe_index(N, St, Rs, G),
    verifier(N-evenement(Lemme), avec_evenement(G, Lemme), G),
    verifier(N-raison, memberchk(passif_reduit_sujet_herite(_), Rs), St-Rs),
    verifier(N-partielle, St == partielle, St-Rs).
test(sujet_herite_requete, [forall(herite(N, _))]) :-
    compiler(N, c(St, _, _, Rs)),
    verifier(N-pas_compilee, St \== compilee, St-Rs),
    ( St == partielle -> verifier(N-raison, memberchk(passif_reduit_sujet_herite(_), Rs), St-Rs) ; true ).
% « … not meant or mentioned above » : « mention » ne reçoit aucun rôle, ni dans l'index ni dans la requête
test(negation_index, [forall(nie(N))]) :-
    graphe_index(N, St, Rs, G),
    verifier(N-evenement_mention, avec_evenement(G, mention), G),
    verifier(N-mention_sans_role, sans_role_graphe(G, mention), G),
    verifier(N-pas_compilee, St \== compilee, St-Rs).
test(negation_requete, [forall(nie(N))]) :-
    compiler(N, c(St, S, Nec, Rs)),
    verifier(N-pas_compilee, St \== compilee, St-Rs),
    atomes(S, As), atomes(Nec, An),
    verifier(N-mention_sans_role,
             \+ ( member(L, [As, An]), member(evenement(V, mention), L), member(role(V, _, _), L) ), S-Nec).

:- end_tests(passif_reduit_v07_base).

% ================================================================================================================================
% v0.8 (§ 3 octies) : les principes sur le vrai WordNet
% ================================================================================================================================

% un agent désigné par le seul « st » (l'entité et celles que la requête dit la même)
agent_st_seul(Suff) :-
    atomes(Suff, As), member(role(_, agent, X), As), designations(As, X, Ws), Ws \== [],
    forall(member(W, Ws), memberchk(W, [st, 'st.'])), !.

aucun_agent(Atomes) :- atomes(Atomes, As), \+ member(role(_, agent, _), As).

% libellés réels dont le « by » n'est pas un agent : N, lemme, tête
by_reel('71W3121', strike, lightning).
by_reel('47D4', drive, water).
by_reel('31A262522', hold, hand).
by_reel('11H(AUGUSTINE)21', take, mother).
by_reel('71H712', attend, servant).
by_reel('98B(CYRUS)12', suckle, bitch).          % personne, animal, état, communication
by_reel('71H482', anoint, elder).                % personne, plante

% une analyse écrite à la main : « Samson led <prep> (the) <N> »
analyse(Prep, N, Net, [phrase([mot(1,'Samson','Samson','PROPN',['Number'='Sing'],2,nsubj,0,6),
                               mot(2,led,lead,'VERB',['Mood'='Ind','Tense'='Past','VerbForm'='Fin'],0,root,7,10),
                               mot(3,Prep,Prep,'ADP',[],5,case,11,13), mot(4,the,the,'DET',['Definite'='Def','PronType'='Art'],5,det,14,17),
                               mot(5,N,N,'NOUN',['Number'='Sing'],2,obl,18,Fin)])]) :-
    atom_length(N, L), Fin is 18 + L, atomic_list_concat(['Samson led', Prep, the, N], ' ', Net).
lire_main(Prep, N, Fs) :-
    charger, analyse(Prep, N, Net, Ph),
    once(interpretation:interpreter(Net, en, description, 0, Ph, Fs, [libelle_iconclass])).
lire_texte(Prep, N, Fs) :-
    charger, analyse(Prep, N, Net, Ph), once(interpretation:interpreter(Net, en, description, Ph, Fs)).

:- begin_tests(passif_reduit_v08_base, [condition(base_disponible), setup(charger)]).

test(by_reel_non_agentif, [forall(by_reel(N, Lemme, Tete))]) :-
    compiler(N, c(St, S, Nec, Rs)),
    verifier(N-raison, memberchk(by_non_agentif(_), Rs), St-Rs),
    verifier(N-pas_compilee, St \== compilee, St-Rs),
    verifier(N-pas_agent(Tete), ( \+ role(S, Lemme, agent, Tete), \+ role(Nec, Lemme, agent, Tete) ), S-Nec).
% « by his mother Monica » : aucun agent du tout ; « by Christ and Mary » et « by his friends » restent des agents
test(monica_aucun_agent) :-
    compiler('11H(AUGUSTINE)21', c(_, S, Nec, _)),
    verifier(aucun_agent, ( aucun_agent(S), aucun_agent(Nec) ), S-Nec).
test(agents_reels, [forall(member(N-Le-Q, ['73F2751'-crown-christ, '71T36'-mock-friend]))]) :-
    compiler(N, c(_, S, _, Rs)),
    verifier(N-agent, role(S, Le, agent, Q), S-Rs),
    verifier(N-pas_non_agentif, \+ memberchk(by_non_agentif(_), Rs), Rs).
% les dix mots de la mission, analyses écrites à la main, vrai WordNet
test(by_mot_non_agentif, [forall(member(N, [servant, mother, night, force, water, lightning, hand]))]) :-
    lire_main(by, N, Fs),
    verifier(N-pas_agent, \+ role_f(Fs, lead, agent, N), Fs),
    verifier(N-pas_patient, \+ role_f(Fs, lead, patient, N), Fs),
    verifier(N-samson_patient, role_f(Fs, lead, patient, samson), Fs).
test(by_mot_agentif, [forall(member(N, [shepherd, soldier, friend, angel, ox, crowd]))]) :-
    lire_main(by, N, Fs), verifier(N-agent, role_f(Fs, lead, agent, N), Fs),
    verifier(N-samson_patient, role_f(Fs, lead, patient, samson), Fs).
test(in_mot_sans_lieu, [forall(member(N, [likeness, shape]))]) :-
    lire_texte(in, N, T), verifier(N-lecture_actuelle_avec_lieu, role_f(T, lead, lieu, N), T),       % non-vacuité
    lire_main(in, N, Fs), verifier(N-sans_lieu, \+ role_f(Fs, lead, lieu, N), Fs).
test(in_house_lieu) :-
    lire_main(in, house, Fs), verifier(maison, role_f(Fs, lead, lieu, house), Fs).

:- end_tests(passif_reduit_v08_base).
