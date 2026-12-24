:- encoding(utf8).
/*  Le vérificateur de typage (docs/ETAPE2_SENS_LIBELLES.md, §§ 4.7 et 6.3) sur le monde d'essai de tests/typage/mutants/ :
    la ressource valide est acceptée sans réserve (sinon les refus des mutants ne prouveraient rien), chaque mutant est
    refusé pour la raison dite, et le résultat est déterministe. */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(filesex)).
:- use_module('../../oedipamaas/typage/verificateur_typage').

:- prolog_load_context(directory, D), assertz(ici(D)).
dossier(F) :- ici(D), atomic_list_concat([D, '/../typage/mutants'], F).
monde(F) :- dossier(D), atom_concat(D, '/monde', F).
options(Options) :- monde(M), options(M, Options).
options(M, [config(C), table(T), attestation(A), morphologie(M), empreinte(ignorer)]) :-
    atom_concat(M, '/config.pl', C), atom_concat(M, '/sortes.pl', T), atom_concat(M, '/provenance_lexicale.pl', A).

valide(Faits) :- monde(M), atom_concat(M, '/typage_libelles.pl', F), lire_ressource(F, Faits).

mutants(Ms) :-
    dossier(D), atom_concat(D, '/mutants.pl', F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire(S, Ms), close(S)),
    assertion(Ms \== []).
lire(S, Ms) :- read_term(S, T, [syntax_errors(error)]), ( T == end_of_file -> Ms = [] ; Ms = [T|R], lire(S, R) ).

% l'application d'une opération : un motif qui ne retire rien est une erreur du mutant, pas un succès
appliquer(Faits0, ajouter(F), Faits) :- append(Faits0, [F], Faits).
appliquer(Faits0, retirer(Motif), Faits) :-
    partition(subsumes_term(Motif), Faits0, Retires, Faits), assertion(Retires \== []).
appliquer(Faits0, premisses(P, V, Op), Faits) :-
    partition(exclusion_de(P, V), Faits0, [exclusion(P, V, C, Pr0)], Reste),
    modifier(Op, Pr0, Pr), append(Reste, [exclusion(P, V, C, Pr)], Faits).
appliquer(Faits0, fondement(Pr, F), Faits) :-
    selectchk(premisse(Pr, _), Faits0, Reste), append(Reste, [premisse(Pr, F)], Faits).
exclusion_de(P, V, exclusion(P1, V1, _, _)) :- P1 == P, V1 == V.
modifier(aucune, _, []).
modifier(sans(X), Pr0, Pr) :- selectchk(X, Pr0, Pr).
modifier(avec(X), Pr0, [X|Pr0]).

verifier(Faits, R) :- monde(M), options(O), verifier_ressource(M, Faits, O, R).

attendu(rapport(Verdicts, _, _, _), refus(P, V, Raison)) :- !,
    assertion(memberchk(verdict(P, V, _, _), Verdicts)),
    assertion(( member(verdict(P, V, _, refusee(R)), Verdicts), subsumes_term(Raison, R) )).
attendu(rapport(_, Violations, _, _), violation(Motif)) :-
    assertion(( member(Vi, Violations), subsumes_term(Motif, Vi) )).

% une copie du monde dans un dossier temporaire, dont un fichier est réécrit ; détruite ensuite
avec_monde_modifie(Fichier, Transformer, But) :-
    monde(M), tmp_file(monde_typage, Tmp),
    setup_call_cleanup(
        copier(M, Tmp),
        ( directory_file_path(Tmp, Fichier, F),
          setup_call_cleanup(open(F, read, E, [encoding(utf8)]), read_string(E, _, S0), close(E)),
          call(Transformer, S0, S1),
          setup_call_cleanup(open(F, write, W, [encoding(utf8)]), write(W, S1), close(W)),
          call(But, Tmp) ),
        delete_directory_and_contents(Tmp)).
copier(M, Tmp) :-
    make_directory(Tmp),
    forall(directory_member(M, F, [file_type(regular)]),
           ( file_base_name(F, B), directory_file_path(Tmp, B, G), copy_file(F, G) )).

sans_ligne(Prefixe, S0, S) :-
    split_string(S0, "\n", "", Ls0),
    exclude({Prefixe}/[L]>>sub_string(L, 0, _, _, Prefixe), Ls0, Ls), length(Ls0, N0), length(Ls, N), assertion(N < N0),
    atomics_to_string(Ls, "\n", S).
remplacer(A, B, S0, S) :-
    assertion(sub_string(S0, _, _, _, A)), atomic_list_concat(P, A, S0), atomic_list_concat(P, B, S1),
    atom_string(S1, S).

violations_de(Base, Violations) :-
    atom_concat(Base, '/typage_libelles.pl', F), lire_ressource(F, Faits),
    options(Base, O), verifier_ressource(Base, Faits, O, rapport(_, Violations, _, _)).
constate(Motif, Base) :-
    violations_de(Base, V), assertion(( member(X, V), subsumes_term(Motif, X) )).

:- begin_tests(verificateur_typage).

test(la_ressource_valide_est_acceptee, [nondet]) :-
    valide(Faits), verifier(Faits, rapport(Verdicts, Violations, _, Comptes)),
    exclude([verdict(_, _, _, acceptee)]>>true, Verdicts, Refus),
    assertion(Refus == []), assertion(Violations == []),
    % les comptes du monde d'essai : 8 + 6 + 4 + 8 exclusions, aucune oubliée ; un seul lien français attesté
    memberchk(exclusions-N, Comptes), assertion(N == 26),
    memberchk(points-Np, Comptes), assertion(Np == 68),
    memberchk(liens_en_attestes-LA, Comptes), assertion(LA == 5),
    memberchk(liens_fr_attestes-LF, Comptes), assertion(LF == 1),
    memberchk(liens_fr_hypotheses-LH, Comptes), assertion(LH == 3),
    memberchk(exclusions_dont_tous_les_liens_sont_attestes-XL, Comptes), assertion(XL == 16),
    memberchk(exclusions_dont_toutes_les_premisses_sont_certaines-XC, Comptes), assertion(XC == 0).

test(chaque_mutant_est_refuse, [nondet]) :-
    valide(Faits), mutants(Ms),
    length(Ms, N), assertion(N == 65),
    forall(member(mutant(Nom, Ops, Attendus), Ms),
           ( foldl([Op, F0, F]>>appliquer(F0, Op, F), Ops, Faits, Mutes),
             verifier(Mutes, R),
             assertion(Attendus \== []),
             (   forall(member(A, Attendus), attendu(R, A)) -> true
             ;   throw(error(mutant_non_refuse_comme_prevu(Nom, R), _)) ) )).

test(deux_verifications_identiques) :-
    valide(Faits), verifier(Faits, R1), verifier(Faits, R2), assertion(R1 =@= R2).

test(sans_fichier_d_attestation_aucun_lien_francais_n_est_atteste, [nondet]) :-
    monde(M), valide(Faits), options(O0), exclude([attestation(_)]>>true, O0, O),
    verifier_ressource(M, Faits, O, rapport(Verdicts, Violations, _, _)),
    assertion(( member(verdict(_, _, _, refusee(lien_presente_comme_atteste(_))), Verdicts) )),
    assertion(memberchk(premisse_enregistree_non_fondee(lien_presente_comme_atteste(sens(fr, serpent, 100000101))),
                        Violations)).

% § 4.7 : « fichier d'attestation vide (aucune assertion) : lu par le calcul et par le vérificateur ; tous les liens restent en
% hypothèse » : le même rapport que sans fichier (le lien présenté comme attesté par la ressource est refusé)
test(attestation_vide_comme_sans_fichier,
     [nondet, forall(member(Nom-Contenu, [zero_octet-"", version_seule-"version(accord_0_1).\n"]))]) :-
    monde(M), valide(Faits), options(O0), exclude([attestation(_)]>>true, O0, Sans),
    tmp_file(attestation_vide, F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), write(S, Contenu), close(S)),
    verifier_ressource(M, Faits, [attestation(F)|Sans], rapport(Verdicts, Violations, _, _)),
    verifier_ressource(M, Faits, Sans, rapport(Verdicts0, Violations0, _, _)),
    assertion(Nom-Verdicts =@= Nom-Verdicts0), assertion(Nom-Violations =@= Nom-Violations0),
    assertion(memberchk(premisse_enregistree_non_fondee(lien_presente_comme_atteste(sens(fr, serpent, 100000101))),
                        Violations)).

% § 4.7 : un fichier sans assertion est lu ; une ressource dont tous les liens sont en hypothèse est acceptée sans réserve
test(attestation_sans_assertion_lue_et_liens_en_hypothese,
     [nondet, forall(member(Contenu, ["", "version(accord_0_1).\n",
                                      "version(accord_0_1).\ndivergence(l, s, []).\n"]))]) :-
    monde(M), valide(Faits0), options(O0), exclude([attestation(_)]>>true, O0, Sans),
    appliquer(Faits0, fondement(sens(fr, serpent, 100000101), hypothese(lien_non_atteste, prov(wolf, omw_1_4), [])), Faits),
    tmp_file(attestation_vide, F),
    setup_call_cleanup(
        setup_call_cleanup(open(F, write, S, [encoding(utf8)]), write(S, Contenu), close(S)),
        verifier_ressource(M, Faits, [attestation(F)|Sans], rapport(Verdicts, Violations, _, Comptes)),
        delete_file(F)),
    assertion(Violations == []),
    assertion(forall(member(verdict(_, _, _, R), Verdicts), R == acceptee)),
    memberchk(liens_fr_attestes-LF, Comptes), assertion(LF == 0),
    memberchk(liens_fr_hypotheses-LH, Comptes), assertion(LH == 4).

% un lien validé sans règle d'accord déclarée reste une erreur
test(lien_valide_sans_version_refuse, [error(existence_error(terme_d_attestation, version))]) :-
    monde(M), valide(Faits), options(O0), exclude([attestation(_)]>>true, O0, Sans),
    tmp_file(attestation_sans_version, F),
    setup_call_cleanup(
        setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                           format(S, "assertion(fr, serpent, 'wn30:00000101-n', validee_independamment, p, []).~n", []),
                           close(S)),
        verifier_ressource(M, Faits, [attestation(F)|Sans], _),
        delete_file(F)).

test(parenthese_non_analysee_refusee, [nondet]) :-
    avec_monde_modifie('typage_parentheses.pl', sans_ligne("parenthese('2G'"),
                       constate(parenthese_non_analysee('2G', en, 1, 1))).

test(axiome_de_sortes_dans_la_table_refuse, [nondet]) :-
    avec_monde_modifie('sortes.pl', remplacer("paire_declaree(animal, personne, indice)",
                                              "paire_declaree(animal, personne, axiome)"),
                       constate(table(axiome_declare_dans_la_table(animal, personne)))).

test(inv_s1_refuse_une_paire_qui_partage_un_concept, [nondet]) :-
    avec_monde_modifie('sortes.pl', remplacer("sorte(plante, 100000300).", "sorte(plante, 100000101)."),
                       constate(table(inv_s1(_, _, _)))).

test(ressource_illisible_refusee, throws(error(domain_error(en_tete_de_typage_libelles, _), _))) :-
    dossier(D), atom_concat(D, '/mutants.pl', F), lire_ressource(F, _).

% § 4.8, « Variante sans entrée » : des retraits que la variante vide empêchait. Un pluriel sans sens (« tiaras », lemme
% « tiara »), et un mot qui n'a de sens qu'à majuscule (« acer », genre « Acer » : la variante à casse exacte ne compte pas)
accepte(Ajouts, Exclues) :-
    valide(Faits0), append(Faits0, Ajouts, Faits),
    verifier(Faits, rapport(Verdicts, Violations, _, _)),
    assertion(Violations == []),
    forall(member(P-V, Exclues), assertion(memberchk(verdict(P, V, _, acceptee), Verdicts))),
    assertion(forall(member(verdict(_, _, _, R), Verdicts), R == acceptee)).

test(pluriel_sans_sens_ne_bloque_plus, [nondet]) :-
    F = p('2ZA', fr, p_1_1),
    accepte(
       [point(p('2ZA',en,p_1_1), '2ZA', en, p_1_1, n, tiara),
        point(p('2ZA',fr,p_1_1), '2ZA', fr, p_1_1, n, front),
        domaine_initial(p('2ZA',en,p_1_1), [100000511, 100000512], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        domaine_initial(p('2ZA',fr,p_1_1), [100000512, 100000513, bot], ouvert),
        domaine(p('2ZA',en,p_1_1), [100000511, 100000512], inchange),
        domaine(p('2ZA',fr,p_1_1), [100000511, 100000512], ouvert),
        appariement('2ZA', p('2ZA',en,p_1_1), p('2ZA',fr,p_1_1), vitale([p('2ZA',en,p_1_1)-p('2ZA',fr,p_1_1)])),
        premisse(appariement('2ZA', p('2ZA',en,p_1_1), p('2ZA',fr,p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), [])),
        premisse(exhaustif(sens(en, n, tiara)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])),
        premisse(sens(en, tiara, 100000512), attestee(prov(wordnet30, synset))),
        premisse(sens(fr, front, 100000512), hypothese(lien_non_atteste, prov(wolf, omw_1_4), [])),
        exclusion(p('2ZA',fr,p_1_1), 100000513, trad(p('2ZA',en,p_1_1)), [exhaustif(sens(en, n, tiara)), appariement('2ZA', p('2ZA',en,p_1_1), p('2ZA',fr,p_1_1)), sens(en, tiara, 100000512), sens(fr, front, 100000512)]),
        exclusion(p('2ZA',fr,p_1_1), bot, trad(p('2ZA',en,p_1_1)), [exhaustif(sens(en, n, tiara)), appariement('2ZA', p('2ZA',en,p_1_1), p('2ZA',fr,p_1_1)), sens(en, tiara, 100000512), sens(fr, front, 100000512)]),
        temoin(comp(p('2ZA',en,p_1_1)), [p('2ZA',en,p_1_1)-100000512, p('2ZA',fr,p_1_1)-100000512])],
       [F-100000513, F-bot]).

test(variante_a_casse_exacte_sans_sens_ne_compte_pas, [nondet]) :-
    F = p('2Y(ACER)', fr, cle('ACER')),
    accepte(
       [point(p('2Y(ACER)',en,p_1_1), '2Y(ACER)', en, p_1_1, n, tree),
        point(p('2Y(ACER)',en,cle('ACER')), '2Y(ACER)', en, cle('ACER'), n, acer),
        point(p('2Y(ACER)',fr,p_1_1), '2Y(ACER)', fr, p_1_1, n, arbre),
        point(p('2Y(ACER)',fr,cle('ACER')), '2Y(ACER)', fr, cle('ACER'), n, 'érable'),
        domaine_initial(p('2Y(ACER)',en,p_1_1), [100000606], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        domaine_initial(p('2Y(ACER)',en,cle('ACER')), [100000604], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        domaine_initial(p('2Y(ACER)',fr,p_1_1), [100000606, bot], ouvert),
        domaine_initial(p('2Y(ACER)',fr,cle('ACER')), [100000604, 100000605, bot], ouvert),
        domaine(p('2Y(ACER)',en,p_1_1), [100000606], fixe),
        domaine(p('2Y(ACER)',en,cle('ACER')), [100000604], fixe),
        domaine(p('2Y(ACER)',fr,p_1_1), [100000606, bot], inchange),
        domaine(p('2Y(ACER)',fr,cle('ACER')), [100000604], fixe),
        appariement('2Y(ACER)', p('2Y(ACER)',en,cle('ACER')), p('2Y(ACER)',fr,cle('ACER')), vitale([p('2Y(ACER)',en,cle('ACER'))-p('2Y(ACER)',fr,cle('ACER')), p('2Y(ACER)',en,p_1_1)-p('2Y(ACER)',fr,p_1_1)])),
        premisse(appariement('2Y(ACER)', p('2Y(ACER)',en,cle('ACER')), p('2Y(ACER)',fr,cle('ACER'))), hypothese(connaissance_non_attestee, adaptateur(p_trad), [])),
        premisse(exhaustif(sens(en, n, acer)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])),
        premisse(sens(en, acer, 100000604), attestee(prov(wordnet30, synset))),
        premisse(sens(fr, 'érable', 100000604), hypothese(lien_non_atteste, prov(wolf, omw_1_4), [])),
        exclusion(p('2Y(ACER)',fr,cle('ACER')), 100000605, trad(p('2Y(ACER)',en,cle('ACER'))), [exhaustif(sens(en, n, acer)), appariement('2Y(ACER)', p('2Y(ACER)',en,cle('ACER')), p('2Y(ACER)',fr,cle('ACER'))), sens(en, acer, 100000604), sens(fr, 'érable', 100000604)]),
        exclusion(p('2Y(ACER)',fr,cle('ACER')), bot, trad(p('2Y(ACER)',en,cle('ACER'))), [exhaustif(sens(en, n, acer)), appariement('2Y(ACER)', p('2Y(ACER)',en,cle('ACER')), p('2Y(ACER)',fr,cle('ACER'))), sens(en, acer, 100000604), sens(fr, 'érable', 100000604)]),
        temoin(comp(p('2Y(ACER)',en,cle('ACER'))), [p('2Y(ACER)',en,cle('ACER'))-100000604, p('2Y(ACER)',fr,cle('ACER'))-100000604]),
        temoin(comp(p('2Y(ACER)',en,p_1_1)), [p('2Y(ACER)',en,p_1_1)-100000606]),
        temoin(comp(p('2Y(ACER)',fr,p_1_1)), [p('2Y(ACER)',fr,p_1_1)-100000606])],
       [F-100000605, F-bot]).

% § 4.8, précisions après la revue finale : l'union de toutes les règles de détachement et de toutes les listes d'exceptions
% (adverbes compris) ; ni première règle seulement, ni exception qui exclut les règles. Les bases d'une règle sont des mots
% de WordNet du monde d'essai. Les listes d'exceptions se lisent au séparateur près, et un nom en « ful » prend les bases de
% ce qui précède « ful », listes comprises (morphy(7WN))
test(formes_de_base_union,
     [forall(member(Forme-Attendues,
                    [ brows-[brow], 'Brows'-[brow], browses-[brows, browse], axes-[ax, axis], 'finger rings'-['finger ring'],
                      brow-[], glass-[], zzzs-[], best-[well],
                      bases-[base], turning-[turn], turned-[turn], turns-[turn], ran-[run], better-[good, well],
                      'men-of-war'-['man of war'], 'men of war'-['man of war'], 'aides de camp'-['aide-de-camp'],
                      teethful-[toothful] ]))]) :-
    monde(M), options(O), verificateur_typage:charger_monde(M, O),
    verificateur_typage:bases_anglaises(Forme, Bs), assertion(Bs == Attendues).

% en français, le singulier régulier (« s » ou « x » final) de la forme et du lemme est une variante, tel qu'écrit et en
% minuscules ; pas en anglais
test(singulier_regulier_francais,
     [forall(member(L-Forme-Lemme-Attendues,
                    [ fr-bandelettes-bandelettes-[bandelette, bandelettes],
                      fr-'Choux'-chou-['Chou', 'Choux', chou, choux],
                      fr-s-s-[s],
                      en-zzzs-zzzs-[zzzs] ]))]) :-
    monde(M), options(O), verificateur_typage:charger_monde(M, O),
    verificateur_typage:mots_du_jeton(L, t(Forme, Lemme, 'NOUN', 0, 1, t(1, 0, 1, 1)), Ms), assertion(Ms == Attendues).

% § 4.8, précisions : la composition entre notations sœurs sur-approche la lecture jointe, quel que soit l'ordre des
% notations. cQ (anglais, clos {951, 952}), cP (français, ouvert {951, 954}) ; une seule notation a l'arête, qui écrit 952
% dans cP par transfert ; ⊥ couvre 952 dans l'autre, qui ne doit donc pas le retirer
test(composition_des_soeurs_sans_dependance_a_l_ordre,
     [forall(member(Avec-Sans, [a-z, z-a]))]) :-
    monde(M), options(O), verificateur_typage:charger_monde(M, O),
    V = verificateur_typage,
    Dom = [cP-[951, 954], cQ-[951, 952]],
    msort([Avec, Sans], Ns), findall(N-C, ( member(N, Ns), member(C, [cP, cQ]) ), NC),
    setup_call_cleanup(
        ( assertz(V:pt(cQ, h, en, a, n, eel)), assertz(V:pt(cP, h, fr, a, n, anguille)),
          assertz(V:options_classe(cQ, [o([951, 952], [951, 952])])), assertz(V:options_classe(cP, [o([951, 954], [951, 954])])),
          assertz(V:issues(Avec, [issue(Dom, [cQ-cP], [], [])])), assertz(V:issues(Sans, [issue(Dom, [], [], [])])) ),
        V:union_du_groupe(tout, NC, Ns, Union),
        ( retractall(V:pt(_, _, _, _, _, _)), retractall(V:options_classe(_, _)), retractall(V:issues(_, _)) )),
    assertion(Union == [cP-[951, 952], cQ-[951, 952]]).

% le mot retenu d'un point : forme, lemme ou forme de base de la forme, jeton par jeton, les jetons séparés le restant
test(mot_retenu_admis,
     [forall(member(Cas-Attendu-L-W-Jetons,
        [ 1-oui-fr-base-[t(bases, base, 'NOUN', 0, 5, t(1, 0, 1, 1))],
          2-oui-fr-'Bases'-[t(bases, base, 'NOUN', 0, 5, t(1, 0, 1, 1))],
          3-non-fr-bas-[t(bases, base, 'NOUN', 0, 5, t(1, 0, 1, 1))],
          4-oui-en-brow-[t(brows, brows, 'NOUN', 0, 5, t(1, 0, 1, 1))],
          5-non-fr-brow-[t(brows, brows, 'NOUN', 0, 5, t(1, 0, 1, 1))],
          6-oui-en-'brow band'-[t(brow, brow, 'NOUN', 0, 4, t(1, 0, 1, 1)), t(band, band, 'NOUN', 5, 9, t(1, 0, 1, 2))],
          7-oui-en-'brow-band'-[t(brow, brow, 'NOUN', 0, 4, t(1, 0, 1, 1)), t(band, band, 'NOUN', 5, 9, t(1, 0, 1, 2))],
          8-non-en-browband-[t(brow, brow, 'NOUN', 0, 4, t(1, 0, 1, 1)), t(band, band, 'NOUN', 5, 9, t(1, 0, 1, 2))],
          9-oui-en-browband-[t(brow, brow, 'NOUN', 0, 4, t(1, 0, 1, 1)), t(band, band, 'NOUN', 4, 8, t(1, 0, 1, 2))],
          10-non-en-brow-[t(brow, brow, 'NOUN', 0, 4, t(1, 0, 1, 1)), t(band, band, 'NOUN', 5, 9, t(1, 0, 1, 2))] ]))]) :-
    monde(M), options(O), verificateur_typage:charger_monde(M, O),
    ( verificateur_typage:mot_conforme(L, n, Jetons, W) -> R = oui ; R = non ), assertion(Cas-R == Cas-Attendu).

% § 4.7, la casse : l'inventaire d'un mot réunit les synsets de tous ses lemmes, quelle que soit leur casse
test(inventaire_sans_casse, [forall(member(Mot, [cross, 'Cross', 'CROSS']))]) :-
    monde(M), options(O), verificateur_typage:charger_monde(M, O),
    findall(S, verificateur_typage:sens_k(en, n, Mot, S), Ss), assertion(Ss == [[100000551, 100000552]]).

% sans dossier de morphologie, ou sans une de ses listes, le vérificateur échoue explicitement
test(liste_d_exceptions_absente_refusee, [error(existence_error(file, _))]) :-
    avec_monde_modifie('noun.exc', [S, S]>>true,
                       [Base]>>( atom_concat(Base, '/noun.exc', F), delete_file(F), options(Base, O),
                                 verificateur_typage:charger_monde(Base, O) )).

:- end_tests(verificateur_typage).
