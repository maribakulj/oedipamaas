:- encoding(utf8).
/*  outils/sel/classer_x7_67.pl : les classements X7.6 (cohérence), X7.7 (préférences de sélection) et « rôles », par la
    commande publique, sur des ressources factices (textes, arbres, cadres verbaux, WordNet, candidats de K, faux UDPipe).
    Aucune donnée réelle n'est lue.

    Spécification (les valeurs attendues en sont tirées, calculées à la main ou par le générateur) :
    docs/mesures/SEL_X7_6_X7_7.md, § 2.1 à § 2.4, et sa préinscription (« frères : toutes les autres occurrences du même
    (texte, langue, catégorie, lemme) dans occurrences_candidates.tsv, échantillonnées ou non ; la phrase de chaque frère » ;
    « bonus : […] l'occurrence elle-même est exclue » ; « principale : (cohérence, puis première passe) » ; « le français ne
    lit que sujet et objet » ; « les cadres des classes mères sont compris » ; « hyperonymie et hyperonymie d'instance » ;
    « anglais : le numéro du mot est celui du lemme dans le synset ou 0 ; français : tous les cadres du synset » ;
    « somebody : sens sous person, animal, spiritual_being ou imaginary_being » ; « sans rôle : abstention » ; « un lemme absent de ce fichier est sans
    information, compté » ; « le jeton qui commence au début de l'occurrence, sinon celui qui le contient ; sinon
    occurrence non alignée »).

    Amendement daté (PREINSCRIPTION_AMENDEMENT_2512.json), lu dans le monde 3 : « quand le lecteur ne donne aucun a1, un
    pronom personnel sujet lu dans l'arbre UD le réalise » (he : somebody) ; « si une seule des positions ou un seul des
    verbes dont le nom est argument laisse la position libre, l'occurrence n'a aucune restriction attendue » ; « un verbe
    sans classe n'ajoute rien ».

    Graine des générateurs : fixée (20261225) et variable (OEDIPAMAAS_GRAINE_SEL, 7 par défaut).  */
:- use_module(library(plunit)).
:- use_module(library(yall)).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(json)).
:- use_module(aide_sel).

% =====================================================================================================================
% Construire un jeu factice, lancer l'outil, relire ses sorties
% =====================================================================================================================

% monde(Textes, Occurrences, AutresOccurrences, Sens, CandidatsK, Cadres, Noms, Verbes, Signatures | aucune)
%   Textes       t(Id, Langue, [Phrase]) ; Phrase : [m(Forme, Lemme, Upos, Tete, Relation)]
%   Occurrences  o(Id, Texte, Cat, Lemme, Position)    Position : mot(Phrase, Rang) | dans(Phrase, Rang, Decalage)
%                                                                 | hors(Phrase, Rang) (le blanc qui précède le mot)
%   Autres       a(Texte, Cat, Lemme, mot(Phrase, Rang))     occurrences candidates non échantillonnées
%   Sens         s(Langue, Cat, Lemme, [Identifiant-CleB2])  les candidats d'un lemme, clé de B2 comprise
%   CandidatsK   k(Langue, Cat, Lemme, Identifiant)
%   Noms         n(Offset, [Symbole-Offset])                 data.noun
%   Verbes       v(Offset, [Mot])                            data.verb
plein(U) :- memberchk(U, ['NOUN', 'PROPN', 'VERB', 'ADJ', 'ADV']).

texte_de_phrases(Phrases, Texte) :-
    findall(F, ( member(P, Phrases), member(m(F, _, _, _, _), P) ), Fs), atomic_list_concat(Fs, ' ', Texte).

% position en caractères du Rang-ième mot de la Phrase-ième phrase
debut(Phrases, NP, Rang, D, Fin) :-
    findall(NPi-I-F, ( nth1(NPi, Phrases, P), nth1(I, P, m(F, _, _, _, _)) ), Mots),
    append(Avant, [NP-Rang-Forme|_], Mots), !,
    foldl([_-_-F, A0, A]>>( atom_length(F, L), A is A0 + L + 1 ), Avant, 0, D),
    atom_length(Forme, L), Fin is D + L.

position(Phrases, mot(P, R), D, F) :- debut(Phrases, P, R, D, F).
position(Phrases, dans(P, R, K), D, F) :- debut(Phrases, P, R, D0, F), D is D0 + K.
position(Phrases, hors(P, R), D, F) :- debut(Phrases, P, R, D0, _), D is D0 - 1, F = D0.

lemmes_pleins(P, Ls) :- findall(L, ( member(m(_, L0, U, _, _), P), plein(U), downcase_atom(L0, L) ), Ls).

lexique_et_arbres(Textes, Langue, Table) :-
    findall(phrase(Ts),
            ( member(t(_, Langue, Ps), Textes), member(P, Ps),
              findall(t(F, L, U, H, R, Traits), ( member(m(F, L, U, H, R), P), traits_factices(F, Traits) ), Ts) ),
            Table0),
    sort(Table0, Table).

% les traits CoNLL-U des formes factices : aucun, sauf le pronom personnel (tel qu'UDPipe l'étiquette)
traits_factices('He', "Case=Nom|Gender=Masc|Number=Sing|Person=3|PronType=Prs") :- !.
traits_factices(_, "_").

id_wn(Offset, P, Id) :- atomic_list_concat(['wn30:', Offset, -, P], Id).

ecrire_wordnet(D, Noms, Verbes) :-
    findall(L, ( member(n(O, Ptrs), Noms), length(Ptrs, N),
                 findall(T, ( member(S-C, Ptrs), format(atom(T), "~w ~w n 0000 ", [S, C]) ), Ts), atomic_list_concat(Ts, TP),
                 format(atom(L), "~w 05 n 01 mot 0 ~|~`0t~d~3+ ~w| glose", [O, N, TP]) ), LN),
    findall(L, ( member(v(O, Mots), Verbes), length(Mots, N),
                 findall(T, ( member(M, Mots), format(atom(T), "~w 0 ", [M]) ), Ts), atomic_list_concat(Ts, TM),
                 format(atom(L), "~w 29 v ~|~`0t~16r~2+ ~w000 | glose", [O, N, TM]) ), LV),
    forall(member(Nom-Ls, ['wn/data.noun'-LN, 'wn/data.verb'-LV]),
           ( atomic_list_concat(['  1 en-tete'|Ls], '\n', C0), atom_concat(C0, '\n', C), ecrire_texte(D, Nom, C) )).

ecrire_jeu(D, Textes, Occurrences, Autres, Sens, K) :-
    findall(L, ( member(t(Id, La, Ps), Textes), texte_de_phrases(Ps, T),
                 format(atom(L), '{"id":"~w","langue":"~w","texte":"~w"}', [Id, La, T]) ), Js),
    atomic_list_concat(Js, '\n', J0), atom_concat(J0, '\n', J), ecrire_texte(D, 'jeu/cle/etape1/textes_sel.jsonl', J),
    findall(x(O, Src, Id, La, C, W, Deb),
            ( member(o(O, Id, C, W, Pos), Occurrences), memberchk(t(Id, La, Ps), Textes), position(Ps, Pos, Deb, Fin),
              format(atom(Src), '~w#~d-~d', [Id, Deb, Fin]) ),
            Xs),
    findall([O, SF, SF, La, C, W, I],
            ( member(x(O, _, _, La, C, W, _), Xs), memberchk(s(La, C, W, Cs), Sens), nth1(N, Cs, I-_),
              format(atom(SF), '~w-s~d', [O, N]) ),
            Noeuds),
    findall([O, SF, Cle, N],
            ( member(x(O, _, _, La, C, W, _), Xs), memberchk(s(La, C, W, Cs), Sens), nth1(N, Cs, _-Cle),
              format(atom(SF), '~w-s~d', [O, N]) ),
            B2),
    ecrire_tsv(D, 'jeu/cle/sel_noeuds.tsv', [occurrence, sens, sens_fiche, langue, cat, lemme, identifiant], Noeuds),
    ecrire_tsv(D, 'jeu/cle/classements/classements.tsv', [occurrence, sens, cle_b2, rang_b3], B2),
    findall([O, Src, Id, La], member(x(O, Src, Id, La, _, _, _), Xs), LO),
    ecrire_tsv(D, 'jeu/cle/sel_occurrences.tsv', [occurrence, occurrence_source, texte, langue], LO),
    findall([Id, La, C, W, Deb], member(x(_, _, Id, La, C, W, Deb), Xs), M1),
    findall([Id, La, C, W, Deb],
            ( member(a(Id, C, W, Pos), Autres), memberchk(t(Id, La, Ps), Textes), position(Ps, Pos, Deb, _) ), M2),
    append(M1, M2, M),
    ecrire_tsv(D, 'jeu/cle/etape1/occurrences_candidates.tsv', [texte, langue, cat, lemme, debut], M),
    findall([La, C, W, wordnet, I], member(k(La, C, W, I), K), LK),
    ecrire_tsv(D, 'jeu/cle/etape2_candidats/candidats_k.tsv', [langue, cat, lemme, nature, identifiant], LK).

% les tables de X7.4 : signatures données, idf à 1000 pour chaque lemme des textes, contextes d'après le § 2.1
ecrire_tables(D, Textes, Occurrences, Sens, Sigs, Fautif) :-
    findall(signature(La, W, I, S),
            ( member(s(La, _, W, Cs), Sens), member(I-_, Cs), ( memberchk(La-W-I-S0, Sigs) -> S = S0 ; S = [] ) ), FS0),
    sort(FS0, FS), ecrire_termes(D, 'tables/signatures.pl', FS),
    findall(idf(La, L, 1000), ( member(t(_, La, Ps), Textes), member(P, Ps), lemmes_pleins(P, Ls), member(L, Ls) ), FI0),
    sort(FI0, FI), ecrire_termes(D, 'tables/idf.pl', FI),
    findall(contexte(O, La, W, Phrase, Texte),
            ( member(o(O, Id, _, W, Pos), Occurrences), memberchk(t(Id, La, Ps), Textes), arg(1, Pos, NP), nth1(NP, Ps, P),
              ( O == Fautif -> Phrase = [faux] ; lemmes_pleins(P, Phrase) ),
              maplist(lemmes_pleins, Ps, Tous), append(Tous, Texte) ),
            FC),
    ecrire_termes(D, 'tables/contextes.pl', FC).

% lancer(+Monde, +Fautif, -Code, -Erreurs, -Dossier)
lancer(monde(Textes, Occurrences, Autres, Sens, K, Cadres, Noms, Verbes, Sigs), Fautif, Code, Err, D) :-
    dossier_neuf(D),
    ecrire_wordnet(D, Noms, Verbes),
    ecrire_jeu(D, Textes, Occurrences, Autres, Sens, K),
    ecrire_termes(D, 'cadres.pl', Cadres),
    lexique_et_arbres(Textes, en, En), ecrire_termes(D, 'modeles/english-ewt-ud-2.5-191206.udpipe', En),
    lexique_et_arbres(Textes, fr, Fr), ecrire_termes(D, 'modeles/french-gsd-ud-2.5-191206.udpipe', Fr),
    ecrire_texte(D, 'noms_joints_index.pl',
                 ':- module(noms_joints_index, [nom_joint/1]).\nnom_joint(\'nom de fabrique\').\n'),
    faux_udpipe(D, Udpipe),
    (   Sigs == aucune -> Tables = aucune
    ;   ecrire_tables(D, Textes, Occurrences, Sens, Sigs, Fautif), directory_file_path(D, tables, Tables) ),
    directory_file_path(D, sortie, Sortie), make_directory(Sortie),
    outil('classer_x7_67.pl', Outil),
    findall(A, ( member(N-V, [jeu-jeu, cadres-'cadres.pl', wordnet-wn, modeles-modeles, 'noms-joints'-'noms_joints_index.pl',
                              sortie-sortie]),
                 directory_file_path(D, V, C), format(atom(A), '--~w=~w', [N, C]) ), As),
    format(atom(ATables), '--tables=~w', [Tables]), format(atom(AUdpipe), '--udpipe=~w', [Udpipe]),
    lancer_swipl([Outil, ATables, AUdpipe|As], Code, Err).

% r(Classements, Occurrences, Manifeste)
construire(Monde, r(Cl, Occ, Ma)) :-
    lancer(Monde, aucun, Code, Err, D),
    ( Code == 0 -> true ; throw(error(outil_en_echec(Code, Err), _)) ),
    directory_file_path(D, 'sortie/classements.tsv', FC), lire_tsv_de(FC, Cl),
    directory_file_path(D, 'sortie/occurrences.tsv', FO), lire_tsv_de(FO, Occ),
    directory_file_path(D, 'sortie/MANIFESTE.json', FM),
    setup_call_cleanup(open(FM, read, S, [encoding(utf8)]), json_read_dict(S, Ma), close(S)),
    delete_directory_and_contents(D).

% les groupes d'une politique : les rangs des sens (1, 2, … dans l'ordre de s/4), du préféré au dernier
groupes(r(Cl, _, _), O, Politique, Groupes) :-
    findall(N-K, ( member([O, SF, Politique, G], Cl), atom_concat(O, Suite, SF), atom_concat('-s', NA, Suite),
                   atom_number(NA, K), atom_number(G, N) ), P0),
    P0 \== [], sort(P0, P), group_pairs_by_key(P, G), pairs_values(G, Groupes).

% info(R, O, aligne-A, …)
info(r(_, Occ, _), O, i(Aligne, Frere, NF, Conc, Dep, RConc, RDep)) :-
    memberchk([O, _, _, Aligne, _, Frere, NF, Conc, Dep, RConc, RDep], Occ).

% =====================================================================================================================
% Monde 1 : la cohérence
% =====================================================================================================================

% « The bank river . » etc. Trois sens : s1 (rivière), s2 (argent), s3 (sans glose)
phrase_nom(Lemme, Autre, [m('The', the, 'DET', 2, det), m(Lemme, Lemme, 'NOUN', 0, root), m(Autre, Autre, 'NOUN', 2, dep),
                          m('.', '.', 'PUNCT', 2, punct)]).

monde_coherence(monde(Textes, Occs, Autres, Sens, K, Cadres, Noms, Verbes, Sigs)) :-
    phrase_nom(bank, river, BR), phrase_nom(bank, money, BM), phrase_nom(port, river, PR), phrase_nom(port, money, PM),
    BV = [m('They', they, 'PRON', 2, nsubj), m(bank, bank, 'VERB', 0, root), m('.', '.', 'PUNCT', 2, punct)],
    Textes = [ t(t1, en, [BR, BM, BM, BV]), t(t2, en, [BR, BM]), t(t3, en, [PR, PM, PM]), t(t4, en, [PR]) ],
    Occs = [ o('o-bank', t1, n, bank, mot(1, 2)), o('o-autre-texte', t2, n, bank, mot(1, 2)),
             o('o-port', t3, n, port, mot(1, 2)), o('o-seul', t4, n, port, mot(1, 2)) ],
    % les frères non échantillonnés : deux « bank » noms de t1, un « bank » verbe (pas un frère), un « bank » de t2
    Autres = [ a(t1, n, bank, mot(2, 2)), a(t1, n, bank, mot(3, 2)), a(t1, v, bank, mot(4, 2)), a(t2, n, bank, mot(2, 2)),
               a(t3, n, port, mot(2, 2)), a(t3, n, port, mot(3, 2)) ],
    % bank : B2 total s1 < s2 < s3 ; port : B2 met s1 et s2 à égalité devant s3
    Sens = [ s(en, n, bank, ['x:riviere'-1, 'x:argent'-2, 'x:autre'-3]),
             s(en, n, port, ['x:riviere'-1, 'x:argent'-1, 'x:autre'-2]) ],
    Sigs = [ en-bank-'x:riviere'-[river], en-bank-'x:argent'-[money], en-port-'x:riviere'-[river],
             en-port-'x:argent'-[money] ],
    K = [ k(en, n, bank, 'wn30:00000001-n') ],
    cadres_factices(Cadres), Noms = [n('00000001', ['@'-'00000002']), n('00000002', [])], Verbes = [v('00000001', [be])].

:- dynamic resultat_coherence/1, resultat_arguments/1.
monter_coherence :-
    retractall(resultat_coherence(_)), monde_coherence(M), construire(M, R), assertz(resultat_coherence(R)).

gr(Occ, Politique, G) :- resultat_coherence(R), groupes(R, Occ, Politique, G).

:- begin_tests(classer_coherence, [setup(monter_coherence)]).

% § 2.1 : les autres occurrences du même (texte, langue, catégorie, lemme), échantillonnées ou non ; elle-même exclue ; ni
% le verbe « bank » du même texte, ni les « bank » d'un autre texte
test(freres_du_meme_texte_de_la_meme_categorie_sans_soi, V == [oui-'2', oui-'1', oui-'2', non-'0']) :-
    resultat_coherence(R),
    findall(F-N, ( member(O, ['o-bank', 'o-autre-texte', 'o-port', 'o-seul']), info(R, O, i(_, F, N, _, _, _, _)) ), V).

% chaque frère est classé avec SA phrase (« money ») : le bonus promeut s2, alors que la phrase de l'occurrence dit « river »
test(chaque_frere_avec_sa_propre_phrase, G == [[2], [1, 3]]) :- gr('o-bank', coh_lpb, G).

test(seconde_passe_principale_coherence_puis_premiere_passe, G == [[2], [1], [3]]) :- gr('o-bank', coh_puis_lpb, G).

test(seconde_passe_secondaire_premiere_passe_puis_coherence, G == [[1], [2], [3]]) :- gr('o-bank', lpb_puis_coh, G).

% la première passe secondaire (B2, Lesk) donne aux frères la tête de B2 (s1), non celle de Lesk
test(premiere_passe_secondaire_b2_puis_lesk, G1-G2-G3 == [[1], [2, 3]]-[[1], [2], [3]]-[[1], [2], [3]]) :-
    gr('o-bank', coh_bpl, G1), gr('o-bank', coh_puis_bpl, G2), gr('o-bank', bpl_puis_coh, G3).

test(ordres_des_compositions_avec_b2_a_egalite, A-B-C == [[2], [1], [3]]-[[1], [2], [3]]-[[2], [1], [3]]) :-
    gr('o-port', coh_puis_bpl, A), gr('o-port', bpl_puis_coh, B), gr('o-port', coh_puis_lpb, C).

test(sans_frere_la_coherence_s_abstient, C-S-P == [[1, 2, 3]]-[[1], [2], [3]]-[[1], [2], [3]]) :-
    gr('o-seul', coh_lpb, C), gr('o-seul', coh_puis_lpb, S), gr('o-seul', lesk_puis_b2, P).

% le classement ne retire aucun candidat (§ 1)
test(aucun_retrait) :-
    resultat_coherence(r(Cl, _, _)),
    findall(P, member(['o-bank', _, P, _], Cl), Ps0), sort(Ps0, Ps),
    assertion(length(Ps, 17)),
    forall(member(P, Ps), ( gr('o-bank', P, G), append(G, L), msort(L, T), assertion(P-T == P-[1, 2, 3]) )).

% le contrôle : le contexte recalculé doit être celui de la table de X7.4, sinon l'outil s'arrête
test(contexte_different_de_la_table_arrete_l_outil, true(Code \== 0)) :-
    monde_coherence(M), lancer(M, 'o-bank', Code, Err, D),
    assertion(sub_string(Err, _, _, _, "contexte_de_la_table")),
    directory_file_path(D, 'sortie/classements.tsv', F), assertion(\+ exists_file(F)),
    delete_directory_and_contents(D).

:- end_tests(classer_coherence).

% =====================================================================================================================
% Monde 2 : préférences de sélection, rôles, alignement
% =====================================================================================================================

personne('00007846'). animal('00015388'). imaginaire('09483738'). aliment('00021265'). chose('00001930').

noms([ n('00007846', []), n('00015388', []), n('09483738', []), n('00021265', []), n('00001930', []),
       n('07000001', ['@i'-'00021265']),        % « rock » nourriture : par hyperonymie d'INSTANCE
       n('09000001', ['@'-'00001930']),         % « rock » pierre
       n('10000001', ['@'-'00007846']),         % « man » personne
       n('09000003', ['@'-'00001930']),         % « man » objet
       n('02000001', ['@'-'00015388']),         % « dog » : animal
       n('06000001', ['@'-'00001930']),         % « book » objet
       n('09000002', ['@'-'09483738']) ]).      % « book » être imaginaire

verbes([ v('00000100', [read]), v('00000200', [read]), v('00000300', [read, scan]), v('00000400', [read]),
         v('00000500', [eat]), v('00000600', [swallow]) ]).

cadres_factices(
    [ schema_cadre(1, somebody, [objet(something)], x), schema_cadre(2, something, [], x),
      schema_cadre(3, something, [objet(something)], x),
      cadre_wn(200000100, 1, 1, x),            % le mot 1, « read »
      cadre_wn(200000200, 0, 2, x),            % le synset entier
      cadre_wn(200000300, 2, 1, x),            % le mot 2, « scan » : pas « read »
      cadre_wn(200000400, 0, 3, x),
      vn_classe('eat-39', aucune, x), vn_classe('devour-39.1', 'eat-39', x),
      vn_appartenance('eat-39', eat, x), vn_appartenance('devour-39.1', devour, x),
      vn_membre('eat-39', eat, [sens(200000500, certaine)], x),
      vn_role('eat-39', 'Agent', r(+, animate), x), vn_role('eat-39', 'Patient', r(+, comestible), x),
      vn_role('eat-39', 'Location', r(+, comestible), x),
      vn_role('devour-39.1', 'Patient', r(+, comestible), x),
      vn_cadre('eat-39', 1, [f(sujet, role('Agent', [])), verbe, f(objet, role('Patient', []))], x),
      vn_cadre('eat-39', 2, [f(sujet, role('Agent', [])), verbe, f(pp(quelconque), role('Location', []))], x) ]).

% phrases : sujet verbe objet ; sujet verbe préposition complément
svo(Det, Sujet, USujet, Verbe, Lemme, Det2, Objet, LObjet,
    [m(Det, the, 'DET', 2, det), m(Sujet, Sujet, USujet, 3, nsubj), m(Verbe, Lemme, 'VERB', 0, root),
     m(Det2, a, 'DET', 5, det), m(Objet, LObjet, 'NOUN', 3, obj), m('.', '.', 'PUNCT', 3, punct)]).
svp(Sujet, Verbe, Lemme, Prep, Nom, LNom,
    [m('The', the, 'DET', 2, det), m(Sujet, Sujet, 'NOUN', 3, nsubj), m(Verbe, Lemme, 'VERB', 0, root),
     m(Prep, Prep, 'ADP', 6, case), m(the, the, 'DET', 6, det), m(Nom, LNom, 'NOUN', 3, obl),
     m('.', '.', 'PUNCT', 3, punct)]).

monde_arguments(monde(Textes, Occs, Autres, Sens, K, Cadres, Noms, Verbes, aucune)) :-
    svo('The', man, 'NOUN', eats, eat, a, rock, rock, E1),
    svo('The', man, 'NOUN', devours, devour, a, rock, rock, E2),
    E3 = [m('A', a, 'DET', 2, det), m(rock, rock, 'NOUN', 0, root), m('.', '.', 'PUNCT', 2, punct)],
    svo('The', man, 'NOUN', reads, read, a, book, book, E4),
    svo('The', stone, 'NOUN', reads, read, a, book, book, E5),
    svo('The', angel, 'NOUN', reads, read, a, book, book, E11),
    svo('The', guard, 'NOUN', reads, read, a, book, book, E12),
    E6 = [m('Read', read, 'VERB', 0, root), m(with, with, 'ADP', 4, case), m(a, a, 'DET', 4, det),
          m(book, book, 'NOUN', 1, obl), m('.', '.', 'PUNCT', 1, punct)],
    svp(man, eats, eat, in, rock, rock, E7),
    svo('The', man, 'NOUN', eats, eat, a, 'sea-rock', 'sea-rock', E8),
    svo('The', dog, 'NOUN', reads, read, a, book, book, E9),
    svo('The', dog, 'NOUN', sleeps, sleep, a, book, book, E10),
    svo('L', homme, 'NOUN', mange, manger, une, pierre, pierre, F1),
    svp(homme, mange, manger, dans, pierre, pierre, F2),
    svo('L', homme, 'NOUN', gobe, gober, une, pierre, pierre, F3),
    svo('L', homme, 'NOUN', lit, lire, un, livre, livre, F4),
    svo('La', pierre, 'NOUN', lit, lire, un, livre, livre, F5),
    Textes = [ t(e1, en, [E1]), t(e2, en, [E2]), t(e3, en, [E3]), t(e4, en, [E4]), t(e5, en, [E5]), t(e6, en, [E6]),
               t(e7, en, [E7]), t(e8, en, [E8]), t(e9, en, [E9]), t(e10, en, [E10]), t(e11, en, [E11]), t(e12, en, [E12]),
               t(f1, fr, [F1]), t(f2, fr, [F2]), t(f3, fr, [F3]), t(f4, fr, [F4]), t(f5, fr, [F5]) ],
    Occs = [ o('o-man', e1, n, man, mot(1, 2)), o('o-rock', e1, n, rock, mot(1, 5)),
             o('o-eats', e1, v, eat, mot(1, 3)),
             o('o-devour', e2, n, rock, mot(1, 5)),
             o('o-sans-verbe', e3, n, rock, mot(1, 2)),
             o('o-personne', e4, v, read, mot(1, 3)), o('o-book', e4, n, book, mot(1, 5)),
             o('o-chose', e5, v, read, mot(1, 3)),
             o('o-ange', e11, v, read, mot(1, 3)), o('o-garde', e12, v, read, mot(1, 3)),
             o('o-instrument', e6, v, read, mot(1, 1)),
             o('o-in', e7, n, rock, mot(1, 6)),
             o('o-dans-le-jeton', e8, n, rock, dans(1, 5, 4)),
             o('o-non-aligne', e8, n, man, hors(1, 2)),
             o('o-dog-reads', e9, v, read, mot(1, 3)), o('o-dog', e9, n, dog, mot(1, 2)),
             o('o-dog-sleeps', e10, n, dog, mot(1, 2)),
             o('o-pierre', f1, n, pierre, mot(1, 5)), o('o-dans', f2, n, pierre, mot(1, 6)),
             o('o-gobe', f3, n, pierre, mot(1, 5)), o('o-lit', f4, v, lire, mot(1, 3)),
             o('o-pierre-lit', f5, v, lire, mot(1, 3)) ],
    Autres = [],
    maplist([N, I]>>id_wn(N, n, I),
            ['07000001', '09000001', '10000001', '09000003', '02000001', '06000001', '09000002'],
            [Food, Stone, Person, Object, Dog, Book, Imaginary]),
    maplist([N, I]>>id_wn(N, v, I), ['00000100', '00000200', '00000300', '00000400', '00000500', '00000600'],
            [V1, V2, V3, V4, Eat, Swallow]),
    Rock = [Stone-1, Food-2, 'aat:300000001'-3],
    Lire = [V1-1, V2-2, V3-3, V4-4],
    Sens = [ s(en, n, rock, Rock), s(fr, n, pierre, Rock),
             s(en, n, man, [Object-1, Person-2]), s(en, n, dog, [Dog-1, Object-2]),
             s(en, n, book, [Imaginary-1, Book-2, 'aat:300000002'-3]),
             s(en, v, eat, [Eat-1]), s(en, v, read, Lire), s(fr, v, lire, Lire) ],
    findall(k(L, C, W, I), ( member(s(L, C, W, Cs), Sens), W \== dog, W \== man, member(I-_, Cs), atom_concat('wn30:', _, I) ),
            K0),
    append(K0, [ k(en, n, man, Person), k(en, n, dog, Dog),
                 k(en, n, stone, Stone), k(en, n, angel, Imaginary), k(en, n, guard, Person), k(en, n, guard, Stone),
                 k(fr, v, manger, Eat), k(fr, v, gober, Swallow),
                 k(fr, n, homme, Person), k(fr, n, livre, Book) ], K),
    cadres_factices(Cadres), noms(Noms), verbes(Verbes).

monter_arguments :-
    retractall(resultat_arguments(_)), monde_arguments(M), construire(M, R), assertz(resultat_arguments(R)).

ga(Occ, Politique, G) :- resultat_arguments(R), groupes(R, Occ, Politique, G).
ia(Occ, I) :- resultat_arguments(R), info(R, Occ, I).

:- begin_tests(classer_selection, [setup(monter_arguments)]).

% § 2.2 : clé 0 compatible (ici par hyperonymie d'instance), 1 inconnu (sens sans synset), 2 incompatible
test(objet_compatible_inconnu_incompatible, G-C-D == [[2], [3], [1]]-oui-oui) :-
    ga('o-rock', selection, G), ia('o-rock', i(_, _, _, C, D, _, _)).

test(compositions_selection_et_b2, A-B == [[2], [3], [1]]-[[1], [2], [3]]) :-
    ga('o-rock', selection_puis_b2, A), ga('o-rock', b2_puis_selection, B).

test(sujet_anime, G == [[2], [1]]) :- ga('o-man', selection, G).

% « les cadres des classes mères sont compris »
test(cadres_de_la_classe_mere, G-C == [[2], [3], [1]]-oui) :-
    ga('o-devour', selection, G), ia('o-devour', i(_, _, _, C, _, _, _)).

% population : les noms arguments d'un verbe
test(nom_sans_verbe_et_verbe_abstention, G-C-GV-CV == [[1, 2, 3]]-non-[[1]]-non) :-
    ga('o-sans-verbe', selection, G), ia('o-sans-verbe', i(_, _, _, C, _, _, _)),
    ga('o-eats', selection, GV), ia('o-eats', i(_, _, _, CV, _, _, _)).

% « le français ne lit que sujet et objet » ; l'anglais lit aussi la préposition
test(anglais_lit_la_preposition, G-C == [[2], [3], [1]]-oui) :-
    ga('o-in', selection, G), ia('o-in', i(_, _, _, C, _, _, _)).

test(francais_objet_par_les_synsets_de_k, G-C == [[2], [3], [1]]-oui) :-
    ga('o-pierre', selection, G), ia('o-pierre', i(_, _, _, C, _, _, _)).

test(francais_preposition_ignoree, G-C == [[1, 2, 3]]-non) :-
    ga('o-dans', selection, G), ia('o-dans', i(_, _, _, C, _, _, _)).

test(francais_verbe_dont_aucun_synset_n_est_membre, G-C == [[1, 2, 3]]-non) :-
    ga('o-gobe', selection, G), ia('o-gobe', i(_, _, _, C, _, _, _)).

% alignement : le jeton qui contient la position ; sinon non alignée, comptée, abstention
test(occurrence_au_milieu_d_un_jeton, A-C == oui-oui) :- ia('o-dans-le-jeton', i(A, _, _, C, _, _, _)).

test(occurrence_non_alignee, A-C-D-R-G == non-non-non-non-[[1, 2]]) :-
    ia('o-non-aligne', i(A, _, _, C, D, R, _)), ga('o-non-aligne', selection, G).

% sans tables de X7.4 : ni Lesk ni cohérence, les autres politiques sont rendues
test(sans_tables_pas_de_coherence, Ps == [b2, b2_puis_roles, b2_puis_selection, b3, roles, roles_puis_b2, selection,
                                          selection_puis_b2]) :-
    resultat_arguments(r(Cl, _, _)), findall(P, member(['o-rock', _, P, _], Cl), Ps0), sort(Ps0, Ps).

:- end_tests(classer_selection).

:- begin_tests(classer_roles, [setup(monter_arguments)]).

% § 2.3 : 0 compatible, 1 sens sans cadre, 2 aucun cadre compatible ; anglais : le cadre du mot « scan » n'est pas un cadre
% de « read » ; « The man » : somebody
test(verbe_sujet_personne, G-C == [[1], [3], [2, 4]]-oui) :-
    ga('o-personne', roles, G), ia('o-personne', i(_, _, _, _, _, C, _)).

test(verbe_sujet_chose, G == [[4], [3], [1, 2]]) :- ga('o-chose', roles, G).

% § 3.4, « il existe un sens » : un sujet dont un sens est une personne et un autre une chose satisfait les deux cadres
test(verbe_sujet_des_deux_sortes, G == [[1, 4], [3], [2]]) :- ga('o-garde', roles, G).

% « somebody » : sous person, animal, spiritual_being ou imaginary_being
test(verbe_sujet_animal_est_somebody, G == [[1], [3], [2, 4]]) :- ga('o-dog-reads', roles, G).

test(verbe_sujet_etre_imaginaire_est_somebody, G == [[1], [3], [2, 4]]) :- ga('o-ange', roles, G).

% français : tous les cadres du synset, quel que soit le numéro du mot ; « L homme » : somebody
test(francais_tous_les_cadres_du_synset, G == [[1, 3], [2, 4]]) :- ga('o-lit', roles, G).

% le sens 3 n'a qu'un cadre du mot 2 : lu en français (incompatible avec un sujet inanimé), il n'est pas « sans cadre »
test(francais_le_cadre_d_un_autre_mot_est_lu, G == [[4], [1, 2, 3]]) :- ga('o-pierre-lit', roles, G).

test(compositions_roles_et_b2, A-B == [[4], [3], [1], [2]]-[[1], [2], [3], [4]]) :-
    ga('o-chose', roles_puis_b2, A), ga('o-chose', b2_puis_roles, B).

% cas limite : un seul rôle « instrument » : sans agent, patient ni destinataire, abstention
test(verbe_sans_role_contraignant_abstention, G-C-D == [[1, 2, 3, 4]]-non-non) :-
    ga('o-instrument', roles, G), ia('o-instrument', i(_, _, _, _, _, C, D)).

% nom patient : une seule sorte attendue (something) : 0 cette sorte, 1 sans synset, 2 l'autre (ici un être imaginaire)
test(nom_patient_sorte_unique, G-C == [[2], [3], [1]]-oui) :-
    ga('o-book', roles, G), ia('o-book', i(_, _, _, _, _, C, _)).

% nom agent : les cadres attendent somebody ou something : abstention
test(nom_agent_deux_sortes_abstention, G-C == [[1, 2]]-non) :-
    ga('o-dog', roles, G), ia('o-dog', i(_, _, _, _, _, C, _)).

% « un lemme absent de ce fichier est sans information, compté » : « sleep » n'a pas de candidat de K
test(lemme_sans_candidat_compte_au_manifeste) :-
    resultat_arguments(r(_, _, Ma)),
    assertion(memberchk(["en", "v", "sleep"], Ma.lemmes_sans_candidat)),
    assertion(\+ memberchk(["en", "v", "read"], Ma.lemmes_sans_candidat)).

:- end_tests(classer_roles).

% =====================================================================================================================
% Monde 3 : ce que l'outil fait du module (sujet pronom ; union avec une position libre)
% =====================================================================================================================

monde_pronom_et_union(monde(Textes, Occs, [], Sens, K, Cadres, Noms, Verbes, aucune)) :-
    Pronom = [m('He', he, 'PRON', 2, nsubj), m(reads, read, 'VERB', 0, root), m(a, a, 'DET', 4, det),
              m(book, book, 'NOUN', 2, obj), m('.', '.', 'PUNCT', 2, punct)],
    deux_verbes(sees, see, Libre), deux_verbes(sleeps, sleep, SansClasse),
    Textes = [ t(g1, en, [Pronom]), t(u1, en, [Libre]), t(u2, en, [SansClasse]) ],
    Occs = [ o('o-il-lit', g1, v, read, mot(1, 2)), o('o-man-libre', u1, n, man, mot(1, 2)),
             o('o-man-sans-classe', u2, n, man, mot(1, 2)) ],
    maplist([N, I]>>id_wn(N, n, I), ['10000001', '09000003', '06000001', '09000002'], [Person, Object, Book, Imaginary]),
    maplist([N, I]>>id_wn(N, v, I), ['00000100', '00000200', '00000300', '00000400'], [V1, V2, V3, V4]),
    Sens = [ s(en, v, read, [V1-1, V2-2, V3-3, V4-4]), s(en, n, man, [Object-1, Person-2]) ],
    K = [ k(en, n, man, Person), k(en, n, book, Book), k(en, n, book, Imaginary) ],
    cadres_factices(Cadres0),
    % une classe dont le sujet n'a aucune restriction de sélection déclarée
    append(Cadres0, [ vn_classe('see-30', aucune, x), vn_appartenance('see-30', see, x), vn_role('see-30', 'Experiencer', et([]), x),
                      vn_cadre('see-30', 1, [f(sujet, role('Experiencer', [])), verbe], x) ], Cadres),
    noms(Noms), verbes(Verbes).

% « The man eats and Vs . » : le sujet de « eats » (animé attendu) est aussi celui du verbe coordonné
deux_verbes(Forme, Lemme,
    [m('The', the, 'DET', 2, det), m(man, man, 'NOUN', 3, nsubj), m(eats, eat, 'VERB', 0, root), m(and, and, 'CCONJ', 5, cc),
     m(Forme, Lemme, 'VERB', 3, conj), m('.', '.', 'PUNCT', 3, punct)]).

:- dynamic resultat_pronom_et_union/1.
monter_pronom_et_union :-
    retractall(resultat_pronom_et_union(_)), monde_pronom_et_union(M), construire(M, R),
    assertz(resultat_pronom_et_union(R)).

gu(Occ, Politique, G) :- resultat_pronom_et_union(R), groupes(R, Occ, Politique, G).
iu(Occ, I) :- resultat_pronom_et_union(R), info(R, Occ, I).

:- begin_tests(classer_pronom_et_union, [setup(monter_pronom_et_union)]).

% « He » : somebody. Sens 1 (somebody, objet) compatible ; 3 sans cadre de « read » ; 2 (sans objet) et 4 (sujet something)
% incompatibles. Sans le pronom, le sens 4 serait compatible lui aussi.
test(sujet_pronom_realise_a1, G-C-D == [[1], [3], [2, 4]]-oui-oui) :-
    gu('o-il-lit', roles, G), iu('o-il-lit', i(_, _, _, _, _, C, D)).

% un verbe dont la classe laisse le sujet libre rend libre l'union : aucune restriction, malgré « eats »
test(position_libre_d_un_autre_verbe_libere_l_union, G-C-D == [[1, 2]]-non-non) :-
    gu('o-man-libre', selection, G), iu('o-man-libre', i(_, _, _, C, D, _, _)).

% témoin : un verbe sans classe n'ajoute rien et ne libère pas
test(verbe_sans_classe_ne_libere_pas, G-C-D == [[2], [1]]-oui-oui) :-
    gu('o-man-sans-classe', selection, G), iu('o-man-sans-classe', i(_, _, _, C, D, _, _)).

:- end_tests(classer_pronom_et_union).

% =====================================================================================================================
% Propriété : sur des textes tirés, les frères sont exactement les autres occurrences du même (texte, langue, catégorie,
% lemme), et la seconde passe suit le bonus calculé à la main
% =====================================================================================================================

tirer_texte(Id, t(Id, en, Phrases)) :-
    random_between(1, 5, N),
    findall(P, ( between(1, N, _), random_member(L, [bank, port]), random_member(A, [river, money]), phrase_nom(L, A, P) ),
            Phrases).

generer(Graine, monde(Textes, Occs, Autres, Sens, K, Cadres, Noms, Verbes, Sigs), Attendus) :-
    set_random(seed(Graine)),
    findall(T, ( between(1, 6, I), atom_concat(g, I, Id), tirer_texte(Id, T) ), Textes),
    findall(x(Id, L, A, NP), ( member(t(Id, _, Ps), Textes), nth1(NP, Ps, [_, m(L, _, _, _, _), m(A, _, _, _, _), _]) ), Tous),
    % la première phrase de chaque texte est échantillonnée, les autres ne le sont pas
    findall(o(O, Id, n, L, mot(1, 2)), ( member(x(Id, L, _, 1), Tous), atom_concat('o-', Id, O) ), Occs),
    findall(a(Id, n, L, mot(NP, 2)), ( member(x(Id, L, _, NP), Tous), NP > 1 ), Autres),
    monde_coherence(monde(_, _, _, _, K, Cadres, Noms, Verbes, Sigs)),
    Sens = [ s(en, n, bank, ['x:riviere'-1, 'x:argent'-2, 'x:autre'-3]),
             s(en, n, port, ['x:riviere'-1, 'x:argent'-2, 'x:autre'-3]) ],
    findall(O-att(NF, G),
            ( member(x(Id, L, _, 1), Tous), atom_concat('o-', Id, O),
              findall(A, ( member(x(Id, L, A, NP), Tous), NP > 1 ), Freres), length(Freres, NF),
              % chaque frère préfère (Lesk, B2) le sens de son mot : le bonus est le nombre de frères de ce mot
              findall(M-I, ( member(I-A, [1-river, 2-money, 3-aucun]),
                             aggregate_all(count, member(A, Freres), C), M is -C ), Paires0),
              keysort(Paires0, Paires), group_pairs_by_key(Paires, Gr), pairs_values(Gr, G) ),
            Attendus).

:- begin_tests(classer_proprietes).

test(freres_et_bonus_sur_textes_tires, [forall(graine(G))]) :-
    generer(G, M, Attendus),
    construire(M, R),
    forall(member(O-att(NF, Gr), Attendus),
           ( info(R, O, i(_, _, N0, _, _, _, _)), atom_number(N0, N), assertion(G-O-N == G-O-NF),
             groupes(R, O, coh_lpb, Obtenu), assertion(G-O-Obtenu == G-O-Gr) )).

:- end_tests(classer_proprietes).
