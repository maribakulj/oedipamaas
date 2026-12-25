:- encoding(utf8).
/*  outils/sel/preparer_contexte.pl : les tables des politiques X7.3 et X7.4, par la commande publique (extraire, puis tables),
    sur des ressources factices (WordNet, WOLF, K, DBnary, textes, faux UDPipe). Aucune donnée réelle n'est lue.

    Spécification (les valeurs attendues en sont tirées, calculées à la main ou par le générateur) :
      docs/mesures/SEL_X7_3_X7_4.md, § 2.1 (contexte), § 2.2 (Lesk étendu : voisins à distance 1, bases par langue, liaison
      DBnary-synset), § 2.3 (domaines : pointeurs « ;c » directs, profil hors lemme cible) et sa préinscription (idf ;
      « voisins : tous les synsets cibles d'un pointeur WordNet 3.0 du synset (tous les symboles) » ; « candidat : entrées
      dont le libellé a la clé de recherche du lemme » ; « voisin : toute entrée alignée » ; « lemme cible retiré
      (comparaison en minuscules) » ; « autres candidats : signature vide »).

    Graine des générateurs : fixée (20261225) et variable (OEDIPAMAAS_GRAINE_SEL, 7 par défaut).  */
:- use_module(library(plunit)).
:- use_module(library(yall)).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(aide_sel).
:- use_module('../../oedipamaas/socle/contexte_domaines', [profil_domaines/2]).

% =====================================================================================================================
% Construire un monde factice, lancer l'outil, relire ses tables
% =====================================================================================================================

% monde(Synsets, Wolf, Entrees, Definitions, Textes, Occurrences, Mots, CandidatsK)
%   Synsets     s(Offset, Type, [p(Symbole, Offset, Type)], Glose)
%   Wolf        w(OffsetType, Forme)                       « 00000001-n »
%   Entrees     e(Nom, Libelle, Pivot, Synset, Traduction, Sens)
%   Definitions d(Sens, Texte)
%   Textes      t(Id, Langue, Texte)
%   Occurrences o(Id, Texte, Langue, Lemme, [c(Nature, Identifiant)])
%   Mots        m(Texte, Langue, Cat, Lemme)               la liste des mots pleins du tirage (hors les occurrences)
%   CandidatsK  k(Langue, Cat, Lemme, Nature, Identifiant)
lexique_en([mot('The', the, 'DET'), mot('A', a, 'DET'), mot(a, a, 'DET'), mot(and, and, 'CCONJ'), mot(flew, fly, 'VERB')]).
lexique_fr([mot('La', le, 'DET'), mot(un, un, 'DET'), mot(pour, pour, 'ADP'), mot(de, de, 'ADP'), mot(dans, dans, 'ADP'),
            mot(frappe, frapper, 'VERB')]).

iri(N, Iri) :- atom_concat('http://kaiko.getalp.org/dbnary/fra/', N, Iri).

ligne_data(s(Off, Type, Ptrs, Glose), L) :-
    length(Ptrs, N),
    findall(T, ( member(p(Sym, O, P), Ptrs), format(atom(T), "~w ~w ~w 0000", [Sym, O, P]) ), Ts),
    atomic_list_concat(Ts, ' ', TP0), ( Ts == [] -> TP = '' ; atom_concat(TP0, ' ', TP) ),
    format(atom(L), "~w 05 ~w 01 mot 0 ~|~`0t~d~3+ ~w| ~w  ", [Off, Type, N, TP, Glose]).

ecrire_wordnet(D, Synsets) :-
    forall(member(Fichier-Types, ['data.noun'-[n], 'data.verb'-[v], 'data.adj'-[a, s], 'data.adv'-[r]]),
           ( findall(L, ( member(S, Synsets), S = s(_, T, _, _), memberchk(T, Types), ligne_data(S, L) ), Ls),
             atomic_list_concat(['  1 en-tete de licence factice'|Ls], '\n', C0), atom_concat(C0, '\n', C),
             atom_concat('wn/', Fichier, Rel), ecrire_texte(D, Rel, C) )).

ecrire_k(D, Entrees) :-
    findall(L, ( member(e(Nom, Lib, Pivot, Syn, Tr, _), Entrees), iri(Tr, IT),
                 format(atom(L), "alignement(al, dbnary_fr, x, ~q, ~q, x, ~q, x, x, [~q]).", [Nom, Pivot, Syn, IT])
               ; member(e(Nom, Lib, _, _, _, _), Entrees),
                 format(atom(L), "entree(dbnary_fr, x, ~q, ~q, x, [langue-fr]).", [Nom, Lib]) ), Ls0),
    sort(Ls0, Ls),
    atomic_list_concat(Ls, '\n', C0), atom_concat(C0, '\n', C),
    ecrire_texte(D, 'k.pl', C).

ecrire_dbnary(D, Entrees, Definitions) :-
    findall(L, ( member(e(_, _, _, _, Tr, S), Entrees), iri(Tr, IT), iri(S, IS),
                 format(atom(L), "<~w> <http://kaiko.getalp.org/dbnary#isTranslationOf> <~w> .", [IT, IS]) ), Ls1),
    findall(L, ( member(d(S, T), Definitions), iri(S, IS),
                 format(atom(L), "<~w> <http://www.w3.org/2004/02/skos/core#definition> \"~w\"@fr .", [IS, T]) ), Ls2),
    maplist({D}/[Nom-Ls]>>( atomic_list_concat(Ls, '\n', C0), atom_concat(C0, '\n', C), ecrire_texte(D, Nom, C),
                        directory_file_path(D, Nom, F), process_create(path(bzip2), ['-kf', F], []) ),
            ['enhancement.ttl'-Ls1, 'ontolex.ttl'-Ls2]).

position_du_lemme(Texte, Forme, D, F) :-
    sub_atom(Texte, D, N, _, Forme), atom_length(Forme, N), !, F is D + N.

ecrire_jeu(D, Textes, Occurrences, Mots, CandidatsK) :-
    findall(L, ( member(t(Id, La, T), Textes), format(atom(L), '{"id":"~w","langue":"~w","texte":"~w"}', [Id, La, T]) ), Js),
    atomic_list_concat(Js, '\n', J0), atom_concat(J0, '\n', J), ecrire_texte(D, 'textes.jsonl', J),
    findall(occ(O, Src, Id, La, W, Deb),
            ( member(o(O, Id, La, W, _), Occurrences), memberchk(t(Id, La, T), Textes),
              position_du_lemme(T, W, Deb, Fin), format(atom(Src), '~w#~d-~d', [Id, Deb, Fin]) ),
            Pos),
    findall([O, S, La, n, W, I, Nat],
            ( member(o(O, _, La, W, Cs), Occurrences), nth1(N, Cs, c(Nat, I)), format(atom(S), '~w-s~d', [O, N]) ),
            Noeuds),
    ecrire_tsv(D, 'noeuds.tsv', [occurrence, sens_fiche, langue, cat, lemme, identifiant, nature], Noeuds),
    findall([O, Src, Id, La], member(occ(O, Src, Id, La, _, _), Pos), LOcc),
    ecrire_tsv(D, 'occurrences.tsv', [occurrence, occurrence_source, texte, langue], LOcc),
    findall([Id, La, n, W, Deb, Src], member(occ(_, Src, Id, La, W, Deb), Pos), M1),
    % chaque ligne de la liste du tirage a sa propre occurrence
    findall([Id, La, C, W, 0, Src], ( nth1(N, Mots, m(Id, La, C, W)), format(atom(Src), '~w#hors~d', [Id, N]) ), M2),
    append(M1, M2, LM),
    ecrire_tsv(D, 'mots.tsv', [texte, langue, cat, lemme, debut, occurrence], LM),
    findall([La, C, W, Nat, I], member(k(La, C, W, Nat, I), CandidatsK), LK),
    ecrire_tsv(D, 'candidats_k.tsv', [langue, cat, lemme, nature, identifiant], LK).

% construire(+Monde, -Resultat) : r(Signatures, SansPropre, Contextes, Domaines, Idf)
construire(monde(Synsets, Wolf, Entrees, Definitions, Textes, Occurrences, Mots, CandidatsK), R) :-
    dossier_neuf(D),
    ecrire_wordnet(D, Synsets),
    findall([O, 'fra:lemma', F], member(w(O, F), Wolf), LW),
    ecrire_tsv(D, 'wolf.tab', ['# wolf factice', x, x], LW),
    ecrire_k(D, Entrees),
    ecrire_dbnary(D, Entrees, Definitions),
    ecrire_jeu(D, Textes, Occurrences, Mots, CandidatsK),
    lexique_en(En), ecrire_termes(D, 'modele_en', En),
    lexique_fr(Fr), ecrire_termes(D, 'modele_fr', Fr),
    faux_udpipe(D, Udpipe),
    findall(chemin(N, C),
            ( member(N-Rel, [k-'k.pl', ontolex-'ontolex.ttl.bz2', enhancement-'enhancement.ttl.bz2', noeuds-'noeuds.tsv',
                             candidats_k-'candidats_k.tsv', mots-'mots.tsv', textes-'textes.jsonl',
                             occurrences-'occurrences.tsv', wordnet-wn, wolf-'wolf.tab', modele_en-modele_en,
                             modele_fr-modele_fr]), directory_file_path(D, Rel, C)
            ; N = udpipe, C = Udpipe ),
            Chemins),
    ecrire_termes(D, 'config.pl', Chemins),
    directory_file_path(D, 'config.pl', Config),
    directory_file_path(D, tables, Sortie), make_directory(Sortie),
    outil('preparer_contexte.pl', Outil),
    forall(member(Cmd, [extraire, tables]),
           ( lancer_swipl([Outil, Cmd, Config, Sortie], Code, Err),
             ( Code == 0 -> true ; throw(error(outil_en_echec(Cmd, Code, Err), _)) ) )),
    lire_table(Sortie, 'signatures.pl', FS),
    lire_table(Sortie, 'contextes.pl', FC),
    lire_table(Sortie, 'domaines.pl', FD),
    lire_table(Sortie, 'idf.pl', FI),
    findall(k(L, W, I)-S, member(signature(L, W, I, S), FS), Sigs),
    findall(k(L, W, I)-S, member(signature_sans_propre(L, W, I, S), FS), Sans),
    R = r(Sigs, Sans, FC, FD, FI),
    delete_directory_and_contents(D).

lire_table(Sortie, Nom, Faits) :- directory_file_path(Sortie, Nom, F), lire_termes_de(F, Faits).

signature(r(S, _, _, _, _), L, W, I, V) :- memberchk(k(L, W, I)-V, S).
sans_propre(r(_, S, _, _, _), L, W, I, V) :- memberchk(k(L, W, I)-V, S).
profil(r(_, _, _, D, _), Occ, Profil) :- memberchk(mots_domaines(Occ, Mots), D), !, profil_domaines(Mots, Profil).

% =====================================================================================================================
% Le monde écrit à la main
% =====================================================================================================================

wn(N, Id) :- atomic_list_concat(['wn30:', N], Id).

monde_a_la_main(monde(Synsets, Wolf, Entrees, Definitions, Textes, Occurrences, Mots, K)) :-
    Synsets =
      [ s('00000001', n, [p('@', '00000002', n), p(';c', '00000009', n), p('#m', '00000006', n)], 'small flying animal'),
        s('00000002', n, [p('@', '00000005', n)], 'furry mammal'),                     % 5 est à distance 2 de 1
        s('00000003', n, [p('~', '00000004', n), p(';c', '00000008', n), p('+', '00000010', v)], 'wooden club'),
        s('00000004', n, [p('@', '00000003', n)], 'baseball stick'),
        s('00000005', n, [], 'warm vertebrate'),
        s('00000006', n, [], 'colony of creatures 42'),                                % « of » : lemme plein du faux ; « 42 » : non
        s('00000008', n, [], 'sport discipline'),
        s('00000009', n, [p(';c', '00000005', n)], 'zoology science'),                 % pas d'héritage de domaine
        s('00000020', n, [p(';c', '00000021', n)], 'dark hollow'),
        s('00000021', n, [], 'rock science'),
        s('00000022', n, [], 'wine cellar cave'),
        s('00000010', v, [], 'strike hard'),
        s('00000030', s, [], 'active by night'),
        s('00000040', r, [], 'every night') ],
    Wolf = [ w('00000001-n', 'chauve souris'), w('00000002-n', mammifere), w('00000008-n', jeu), w('00000010-v', cogner) ],
    wn('00000003-n', S3), wn('00000004-n', S4), wn('00000001-n', S1),
    Entrees = [ e(e_batte, 'Batte', wordnet30, S3, tr_batte, s_batte),
                e(e_gourdin, gourdin, wordnet30, S3, tr_gourdin, s_gourdin),
                e(e_baton, baton, wordnet30, S4, tr_baton, s_baton),
                e(e_faux, batte, wordnet31, S1, tr_faux, s_faux) ],              % autre pivot : jamais lié
    Definitions = [ d(s_batte, 'manche pour frapper'), d(s_gourdin, 'arme lourde'), d(s_baton, 'bois tourne'),
                    d(s_ouvert, 'tige de cirque'), d(s_faux, 'intrus interdit'), d(s_hors, 'autre chose') ],
    Textes = [ t('t-en', en, 'A dark cave . The bat flew . A Bat 42 .'),
               t('t-fr', fr, 'La batte frappe un baton . La grotte .'),
               t('t-autre', en, 'A dune .') ],
    iri(s_ouvert, IOuvert), iri(s_sans_definition, ISans),
    Occurrences =
      [ o('o-en', 't-en', en, bat, [c(wordnet, S1), c(wordnet, S3)]),
        o('o-fr', 't-fr', fr, batte, [c(wordnet, S3), c(wordnet, S1), c(ouvert_dbnary, IOuvert), c(ouvert_dbnary, ISans),
                                      c(aat, 'aat:300000001'), c(ouvert_autre, 'ouvert:1')]),
        o('o-fr2', 't-fr', fr, baton, [c(wordnet, S4)]) ],
    Mots = [ m('t-en', en, n, cave), m('t-en', en, v, fly), m('t-en', en, n, 'Bat'),
             m('t-fr', fr, v, frapper), m('t-fr', fr, n, grotte), m('t-autre', en, n, dune) ],
    wn('00000020-n', S20), wn('00000022-n', S22), wn('00000010-v', V10),
    % « Bat » (majuscule) a ses propres candidats de K : sans la comparaison en minuscules, il pèserait dans le profil
    K = [ k(en, n, bat, wordnet, S1), k(en, n, bat, wordnet, S3),
          k(en, n, 'Bat', wordnet, S1),
          k(en, n, cave, wordnet, S20), k(en, n, cave, ouvert_wordnet, S22), k(en, n, cave, aat, 'aat:300000002'),
          k(en, v, fly, wordnet, V10),
          k(en, n, dune, wordnet, S20),
          k(fr, n, batte, wordnet, S3), k(fr, n, batte, wordnet, S1), k(fr, n, batte, ouvert_dbnary, IOuvert),
          k(fr, n, baton, wordnet, S4),
          k(fr, v, frapper, wordnet, V10),
          k(fr, n, grotte, wordnet, S20), k(fr, n, grotte, wordnet, S22) ].

:- dynamic resultat_main/1.
monter :- retractall(resultat_main(_)), monde_a_la_main(M), construire(M, R), assertz(resultat_main(R)).

ens(L, S) :- sort(L, S).

% =====================================================================================================================
:- begin_tests(preparer_signatures, [setup(monter)]).

% § 2.2 : « les lemmes de sa base et des bases de ses voisins (toutes les cibles d'un pointeur, à distance 1) »
test(anglais_base_et_voisins_a_distance_1, V == Attendu) :-
    resultat_main(R), wn('00000001-n', I), signature(R, en, bat, I, V),
    ens([small, flying, animal, furry, mammal, zoology, science, colony, of, creatures], Attendu).

test(anglais_tous_les_symboles_de_pointeur, V == Attendu) :-
    resultat_main(R), wn('00000003-n', I), signature(R, en, bat, I, V),
    ens([wooden, club, baseball, stick, sport, discipline, strike, hard], Attendu).

test(voisin_a_distance_2_absent) :-
    resultat_main(R), wn('00000001-n', I), signature(R, en, bat, I, V),
    assertion(\+ memberchk(vertebrate, V)), assertion(\+ memberchk(warm, V)).

test(synset_sans_pointeur_la_base_seule_pour_les_voisins, V == []) :-
    % cas limite : le synset 4 n'a qu'un voisin ; la variante « voisins seuls » ne contient que celui-ci
    resultat_main(R), wn('00000004-n', I), sans_propre(R, fr, baton, I, V0),
    subtract(V0, [manche, frapper, arme, lourde], V).

% § 2.2 : français, « les définitions DBnary liées au sens si elles existent »
test(francais_definition_dbnary_liee_au_candidat, V == Attendu) :-
    resultat_main(R), wn('00000003-n', I), signature(R, fr, batte, I, V),
    % base : la seule définition de l'entrée « Batte » (clé du lemme « batte ») ; voisins : 4 par son entrée DBnary,
    % 8 et 10 (sans définition liée) par la glose anglaise et WOLF
    ens([manche, frapper, bois, tourne, sport, discipline, jeu, strike, hard, cogner], Attendu).

test(francais_candidat_ignore_les_entrees_d_un_autre_libelle) :-
    resultat_main(R), wn('00000003-n', I), signature(R, fr, batte, I, V),
    assertion(\+ memberchk(arme, V)), assertion(\+ memberchk(lourde, V)).

test(francais_voisin_toute_entree_alignee, V == Attendu) :-
    resultat_main(R), wn('00000004-n', I), signature(R, fr, baton, I, V),
    ens([bois, tourne, manche, frapper, arme, lourde], Attendu).

% § 2.2 : « sinon la glose anglaise du synset et les lemmes français WOLF » ; les formes composées sont découpées
test(francais_sans_definition_liee_glose_et_wolf, V == Attendu) :-
    resultat_main(R), wn('00000001-n', I), signature(R, fr, batte, I, V),
    ens([small, flying, animal, chauve, souris, furry, mammal, mammifere, zoology, science, colony, of, creatures], Attendu).

test(francais_alignement_d_un_autre_pivot_ignore) :-
    resultat_main(r(S, _, _, _, _)),
    assertion(\+ ( member(k(fr, _, _)-V, S), memberchk(intrus, V) )).

test(sens_ouvert_dbnary_sa_definition_sans_voisins, V-W == Attendu-[]) :-
    resultat_main(R), iri(s_ouvert, I), signature(R, fr, batte, I, V), sans_propre(R, fr, batte, I, W),
    ens([tige, cirque], Attendu).

test(sens_ouvert_dbnary_sans_definition_aat_et_autres_vides, Vs == [[], [], []]) :-
    resultat_main(R), iri(s_sans_definition, ISans),
    findall(V, ( member(I, [ISans, 'aat:300000001', 'ouvert:1']), signature(R, fr, batte, I, V) ), Vs).

:- end_tests(preparer_signatures).

% =====================================================================================================================
:- begin_tests(preparer_contextes, [setup(monter)]).

% § 2.1 : les lemmes pleins de la phrase qui contient le mot, puis ceux du texte ; minuscules, au moins une lettre
test(phrase_de_l_occurrence_puis_texte, P-T == PA-TA) :-
    resultat_main(r(_, _, C, _, _)),
    memberchk(contexte('o-en', en, bat, P0, T0), C),
    msort(P0, P), msort(T0, T),
    msort([bat, fly], PA), msort([dark, cave, bat, fly, bat], TA).

test(autre_phrase_hors_du_contexte_de_phrase) :-
    resultat_main(r(_, _, C, _, _)), memberchk(contexte('o-fr', fr, batte, P, T), C),
    assertion(\+ memberchk(grotte, P)), assertion(memberchk(grotte, T)).

% préinscription, idf : arrondi(10^6 ln((N+1)/(df+1))) ; en : N = gloses de WordNet ; fr : N = définitions de DBnary
test(idf_des_lemmes_de_contexte) :-
    resultat_main(r(_, _, _, _, I)),
    assertion(memberchk(documents(en, 14), I)), assertion(memberchk(documents(fr, 6), I)),
    Cave is round(1000000 * log(15 / 2)), Bat is round(1000000 * log(15 / 1)),
    assertion(memberchk(idf(en, cave, Cave), I)), assertion(memberchk(idf(en, bat, Bat), I)),
    Baton is round(1000000 * log(7 / 1)), assertion(memberchk(idf(fr, baton, Baton), I)),
    assertion(\+ memberchk(idf(en, vertebrate, _), I)).      % les seuls lemmes de contexte

:- end_tests(preparer_contextes).

% =====================================================================================================================
:- begin_tests(preparer_domaines, [setup(monter)]).

% § 2.3 : les cibles des pointeurs « ;c », directes, sans héritage
test(domaines_directs_des_candidats, Ds == [[D9], [D8], [], []]) :-
    % 9 porte lui-même « ;c » vers 5 : le domaine de 1 est 9 seul
    resultat_main(r(_, _, _, F, _)), wn('00000009-n', D9), wn('00000008-n', D8),
    wn('00000001-n', S1), wn('00000003-n', S3), wn('00000004-n', S4),
    findall(D, ( member(I, [S1, S3, S4, 'aat:300000001']), memberchk(domaines(I, D), F) ), Ds).

% § 2.3 : « hors lemme cible » ; le mot lui-même ne vote pas pour ses propres sens, même écrit avec une majuscule ;
% seuls les synsets WordNet de K se partagent le poids ; les mots d'un autre texte n'entrent pas
test(lemme_cible_hors_du_profil, P == [D21-W]) :-
    resultat_main(R), wn('00000021-n', D21), W is 1 rdiv 2,
    profil(R, 'o-en', P).

test(autre_lemme_du_meme_texte_dans_le_profil, P == Attendu) :-
    % pour l'occurrence de « baton », « batte » est un mot comme un autre ; pour celle de « batte », elle est exclue
    resultat_main(R), wn('00000008-n', D8), wn('00000009-n', D9), wn('00000021-n', D21), W is 1 rdiv 2,
    profil(R, 'o-fr2', P), Attendu = [D8-W, D9-W, D21-W].

test(la_cible_exclue_pour_sa_propre_occurrence, P == [D21-W]) :-
    resultat_main(R), wn('00000021-n', D21), W is 1 rdiv 2,
    profil(R, 'o-fr', P).

:- end_tests(preparer_domaines).

% =====================================================================================================================
% Propriétés sur des mondes tirés : la signature est la réunion de la base et des bases des voisins ; le profil ne contient
% jamais les sens du lemme cible
% =====================================================================================================================

offset(N, O) :- format(atom(O), "~|~`0t~d~8+", [N]).
mots_de(Prefixe, Mots) :- findall(M, ( member(C, [a, b, c, d, e, f, g, h, i, j, k, l]), atom_concat(Prefixe, C, M) ), Mots).

tirer_mots(Vocabulaire, Mots, Texte) :-
    random_between(1, 3, K), findall(M, ( between(1, K, _), random_member(M, Vocabulaire) ), L), sort(L, Mots),
    atomic_list_concat(Mots, ' ', Texte).

generer(Graine, monde(Synsets, Wolf, Entrees, Definitions, Textes, Occurrences, Mots, K), Attendu) :-
    set_random(seed(Graine)),
    mots_de(g, VG), mots_de(f, VF), mots_de(w, VW),
    N = 14,
    numlist(1, N, Ns),
    findall(syn(I, Glose, Ptrs),
            ( member(I, Ns), tirer_mots(VG, Glose, _), random_between(0, 3, NP),
              findall(Sym-J, ( between(1, NP, _), random_member(Sym, ['@', '~', '#m', '!', '=', ';c', '-c', '+']),
                               random_between(1, N, J) ), Ptrs) ),
            Syns),
    findall(s(O, n, Ps, G),
            ( member(syn(I, Glose, Ptrs), Syns), offset(I, O), atomic_list_concat(Glose, ' ', G),
              findall(p(Sym, OJ, n), ( member(Sym-J, Ptrs), offset(J, OJ) ), Ps) ),
            Synsets),
    findall(wo(I, F), ( member(I, Ns), maybe(0.6), tirer_mots(VW, Ms, _), member(F, Ms) ), Wolfs),
    findall(w(OT, F), ( member(wo(I, F), Wolfs), offset(I, O), atom_concat(O, '-n', OT) ), Wolf),
    % des entrées DBnary : libellé « cible » ou « autre », une ou deux par synset, chacune avec sa définition
    findall(ent(I, J, Lib, Def),
            ( member(I, Ns), maybe(0.6), random_between(1, 2, NE), between(1, NE, J),
              random_member(Lib, [cible, autre]), tirer_mots(VF, Def, _) ),
            Ents0),
    Ents = [ent(1, 9, cible, [fa])|Ents0],                % au moins un alignement et une définition
    findall(e(Nom, Lib, wordnet30, Syn, Tr, S)-d(S, T),
            ( member(ent(I, J, Lib, Def), Ents), offset(I, O), atomic_list_concat(['wn30:', O, '-n'], Syn),
              format(atom(Nom), "e~d_~d", [I, J]), format(atom(Tr), "tr~d_~d", [I, J]), format(atom(S), "s~d_~d", [I, J]),
              atomic_list_concat(Def, ' ', T) ),
            EDs),
    pairs_keys_values(EDs, Entrees, Definitions),
    findall(I, ( member(I, Ns), ( I =< 2 -> true ; maybe(0.5) ) ), Candidats),
    findall(c(wordnet, Id), ( member(I, Candidats), offset(I, O), atomic_list_concat(['wn30:', O, '-n'], Id) ), Cs),
    % le texte : la cible, deux autres mots, la cible encore
    findall(W-Ss, ( member(W, [ma, mb]), random_between(1, 3, NS), findall(S, ( between(1, NS, _), random_between(1, N, S) ), S0),
                    sort(S0, Ss) ), Autres),
    Textes = [ t(te, en, 'cible ma cible mb .'), t(tf, fr, 'cible ma cible mb .') ],
    Occurrences = [ o(oe, te, en, cible, Cs), o(of, tf, fr, cible, Cs) ],
    Mots = [ m(te, en, n, ma), m(te, en, n, mb), m(te, en, n, cible), m(tf, fr, n, ma), m(tf, fr, n, mb), m(tf, fr, n, cible) ],
    findall(k(L, n, W, wordnet, Id),
            ( member(L, [en, fr]),
              ( member(W-Ss, Autres), member(S, Ss) ; W = cible, member(S, Candidats) ),
              offset(S, O), atomic_list_concat(['wn30:', O, '-n'], Id) ),
            K),
    Attendu = attendu(Syns, Wolfs, Ents, Candidats, Autres).

% --- les valeurs attendues, d'après le § 2 -----------------------------------------------------------------------------
voisins(Syns, I, Vs) :- memberchk(syn(I, _, Ptrs), Syns), findall(J, member(_-J, Ptrs), J0), sort(J0, Vs).

glose(Syns, I, G) :- memberchk(syn(I, G, _), Syns).

base_fr(Syns, Wolfs, Ents, Filtre, I, B) :-
    findall(M, ( member(ent(I, _, Lib, Def), Ents), call(Filtre, Lib), member(M, Def) ), Ms0), sort(Ms0, Ms),
    (   Ms \== [] -> B = Ms
    ;   glose(Syns, I, G), findall(F, member(wo(I, F), Wolfs), Fs), append(G, Fs, L), sort(L, B) ).

libelle_cible(cible).
tout(_).

signature_attendue(en, attendu(Syns, _, _, _, _), I, Sans, Sig) :-
    voisins(Syns, I, Vs), findall(M, ( member(V, Vs), glose(Syns, V, G), member(M, G) ), L), sort(L, Sans),
    glose(Syns, I, G0), append(G0, Sans, L1), sort(L1, Sig).
signature_attendue(fr, attendu(Syns, Wolfs, Ents, _, _), I, Sans, Sig) :-
    voisins(Syns, I, Vs), findall(M, ( member(V, Vs), base_fr(Syns, Wolfs, Ents, tout, V, B), member(M, B) ), L), sort(L, Sans),
    base_fr(Syns, Wolfs, Ents, libelle_cible, I, B0), append(B0, Sans, L1), sort(L1, Sig).

profil_attendu(attendu(Syns, _, _, _, Autres), Profil) :-
    findall(D-W,
            ( member(_-Ss, Autres), length(Ss, NS), member(S, Ss), W is 1 rdiv NS,
              memberchk(syn(S, _, Ptrs), Syns), findall(T, member(';c'-T, Ptrs), T0), sort(T0, Ds),
              member(T, Ds), offset(T, O), atomic_list_concat(['wn30:', O, '-n'], D) ),
            Parts0),
    msort(Parts0, Parts), group_pairs_by_key(Parts, G),
    maplist([D-Ws, D-S]>>sum_list(Ws, S), G, Profil).

:- begin_tests(preparer_proprietes).

test(signatures_et_profil_sur_mondes_tires, [forall(graine(G))]) :-
    generer(G, M, A),
    construire(M, R),
    A = attendu(_, _, _, Candidats, _),
    forall(( member(L, [en, fr]), member(I, Candidats), offset(I, O), atomic_list_concat(['wn30:', O, '-n'], Id) ),
           ( signature_attendue(L, A, I, Sans, Sig),
             signature(R, L, cible, Id, V), sans_propre(R, L, cible, Id, W),
             assertion(graine_langue_synset(G, L, I, V) == graine_langue_synset(G, L, I, Sig)),
             assertion(graine_langue_synset(G, L, I, W) == graine_langue_synset(G, L, I, Sans)) )),
    profil_attendu(A, P),
    forall(member(Occ, [oe, of]),
           ( profil(R, Occ, Obtenu), assertion(graine_occurrence(G, Occ, Obtenu) == graine_occurrence(G, Occ, P)) )).

:- end_tests(preparer_proprietes).
