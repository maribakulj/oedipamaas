/*  Test de monotonie de l'amendement 4 de D0-b (docs/CHANTIER_R.md, § 4.5, « Amendement 4 » et « Amendement 4 bis » ; ancrage requis : § 4.1).

    Propriété (§ 4.5, amendement 4 bis) : l'amendement 4 est STRICTEMENT SOUSTRACTIF sous ancrage requis. Pour toute entrée, l'ensemble des entités et
    des relations au statut `represente` (ancrées) avec la version courante est inclus dans celui de la base sans amendement (oedipamaas/socle/interpretation.pl
    du commit 64837c01, fusion avec main). Sous les autres réglages (ancrage par construction, sans option, genre description), les sorties sont IDENTIQUES.
    Cas positifs de la spécification : « Portrait de Charles Quint. » (portrait non_ancre), « Roman silver denarius, portrait of Augustus. » (denarius non_ancre,
    Auguste figuré), « On voit un portrait et un lion » (lion figuré), « On voit un lion, image de la force » (lion figuré), « Study of a lion. » (study
    non_ancre, aucune ancre nouvelle).

    Écrit d'après la spécification seule. Les valeurs attendues ne viennent ni du code testé ni de ses sorties.

    Mise en oeuvre.
    - La BASE est une copie figée de interpretation.pl au commit 64837c01 (donnees_amendement4/interpretation_base_64837c01.pl), dont le sha256 est vérifié ;
      le test la substitue, dans une copie temporaire du dossier oedipamaas/, au fichier courant, et lit chaque corpus dans un PROCESSUS SÉPARÉ pour chaque
      version (donnees_amendement4/lire_corpus.pl). Un test vérifie, si le commit est présent dans le dépôt, que la copie figée lui est identique.
    - Le CORPUS FIXÉ (donnees_amendement4/corpus.pl, sha256 vérifié ; généré par figer_corpus.pl) contient : les analyses en dépendances écrites à la main des tests
      D0-b et D-r (tests/plunit/test_d0b_dr_impl.pl au commit b7b65250), les contre-exemples de la revue ciblée (ce.pl) et des phrases nouvelles
      (nouvelles_phrases.pl) pour les cas du § 4.5.
    - Le GÉNÉRATEUR écrit des analyses en dépendances à partir de patrons (nom de pont, conjoint, apposition, copule, study/étude… avec de/pour/by, sujet
      oeuvre d'un pont, portée de récit). Graine fixée par défaut ; OEDIPAMAAS_GRAINE_A4=<entier> choisit une autre graine (affichée, donc reproductible) ;
      OEDIPAMAAS_N_A4=<entier> le nombre de phrases (défaut 120).

    Lancer :  cd tests/plunit && LANG=C.UTF-8 LC_ALL=C.UTF-8 swipl -g "run_tests,halt(0)" -t "halt(1)" test_amendement4_monotonie.pl  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(sha)).
:- use_module(library(random)).
:- encoding(utf8).

:- set_test_options([output(always)]).
:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

% --- empreintes et fichiers --------------------------------------------------------------------------------------------------------------------------
commit_base('64837c01').
sha_base('2ead6e6db7f13c937133ac081a306d4db32cbbd3ee3958210ff49a6213a0355e').   % git show 64837c01:oedipamaas/socle/interpretation.pl
sha_corpus('a655041243d8bd265bec73c18bbdf93954dc5f7f47537b8623fd1774528ac581').  % corpus.pl (figer_corpus.pl)

donnees(F, Chemin) :- dossier_des_tests(D), directory_file_path(D, donnees_amendement4, DD), directory_file_path(DD, F, Chemin).
racine_courante(R) :- dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R, [file_type(directory)]).

sha256_du_fichier(F, Hex) :-
    read_file_to_string(F, Octets, [encoding(octet)]),
    sha_hash(Octets, H, [algorithm(sha256), encoding(octet)]), hash_atom(H, Hex).

% --- exécution d'un corpus sous une racine, dans un processus séparé --------------------------------------------------------------------------------
:- dynamic resultat/5.      % resultat(Corpus, Version, Id, Reglage, Résultat)
:- dynamic prepare/1, texte_de/3, base_dir/1.

lancer(Racine, FichierCorpus, Sortie) :-
    donnees('lire_corpus.pl', Script), current_prolog_flag(executable, Exe),
    process_create(Exe, ['-q', Script, '--', FichierCorpus, Sortie],
                   [environment(['RACINE'=Racine, 'LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8']), stdout(null), stderr(pipe(Err)), process(Pid)]),
    read_string(Err, _, Msg), close(Err), process_wait(Pid, Statut),
    (   Statut == exit(0) -> true
    ;   format(user_error, "lire_corpus.pl a échoué (~w) sous ~w :~n~s~n", [Statut, Racine, Msg]), fail ).

charger(Corpus, Version, Sortie) :-
    setup_call_cleanup(open(Sortie, read, S, [encoding(utf8)]), charger_flux(S, Corpus, Version), close(S)).
charger_flux(S, Corpus, Version) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   T = res(Id, Reg, R), assertz(resultat(Corpus, Version, Id, Reg, R)), charger_flux(S, Corpus, Version) ).

% copie de oedipamaas/ sous un dossier temporaire, avec interpretation.pl remplacé par la base figée
preparer_base :-
    (   base_dir(_) -> true
    ;   racine_courante(R), tmp_file(a4_base, Tmp), make_directory_path(Tmp),
        directory_file_path(R, oedipamaas, Src),
        process_create(path(cp), ['-r', Src, Tmp], [stderr(null)]),
        directory_file_path(Tmp, 'oedipamaas/socle/interpretation.pl', Cible),
        donnees('interpretation_base_64837c01.pl', Base), copy_file(Base, Cible),
        directory_file_path(Tmp, 'oedipamaas/__pycache__', Py), ( exists_directory(Py) -> delete_directory_and_contents(Py) ; true ),
        assertz(base_dir(Tmp)) ).

% exécute un corpus (fichier) avec les deux versions et range les résultats
executer(Corpus, Fichier) :-
    (   resultat(Corpus, _, _, _, _) -> true
    ;   preparer_base, base_dir(Tmp), racine_courante(Cour),
        tmp_file(a4_res, T0), atom_concat(T0, '_base.pl', SB), atom_concat(T0, '_cour.pl', SC),
        lancer(Tmp, Fichier, SB), lancer(Cour, Fichier, SC),
        charger(Corpus, base, SB), charger(Corpus, courant, SC),
        delete_file(SB), delete_file(SC) ).

corpus_fixe :- donnees('corpus.pl', F), executer(fige, F), lire_textes(F, fige).

lire_textes(F, Corpus) :-
    (   texte_de(Corpus, _, _) -> true
    ;   setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_textes_flux(S, Corpus), close(S)) ).
lire_textes_flux(S, Corpus) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   ( T = phrase(Id, Origine, _, Texte, _) -> assertz(texte_de(Corpus, Id, Origine-Texte)) ; true ), lire_textes_flux(S, Corpus) ).

% --- propriétés sur les faits ----------------------------------------------------------------------------------------------------------------------
reglages_requis([requis_description, requis_notice_recit, requis_description_recit, requis_v2_description]).
reglages_autres([par_construction_notice, par_construction_notice_recit, par_construction_description, sans_option_notice, sans_option_description,
                 recit_description]).

ids(Corpus, Ids) :- findall(Id, resultat(Corpus, base, Id, requis_description, _), Ids0), sort(Ids0, Ids).

ancrees(faits(Fs), Ens) :- !, findall(A, member(portee(A, represente), Fs), L), sort(L, Ens).
ancrees(_, []).

libelle(faits(Fs), A, L) :-
    (   member(entite(A, Lib, _), Fs) -> L = Lib
    ;   member(nom(A, _, N, _), Fs) -> L = nom(N)
    ;   member(relation(A, E1, P, E2, _), Fs) -> libelle(faits(Fs), E1, L1), libelle(faits(Fs), E2, L2), L = rel(L1, P, L2)
    ;   L = A ).

% les violations de l'inclusion pour un corpus et un réglage requis : Id-[A-Libellé,...]
violations_inclusion(Corpus, Reg, Violations) :-
    ids(Corpus, Ids),
    findall(Id-Nouvelles,
            ( member(Id, Ids), resultat(Corpus, base, Id, Reg, RB), resultat(Corpus, courant, Id, Reg, RC),
              ancrees(RB, EB), ancrees(RC, EC), subtract(EC, EB, Nv), Nv \== [],
              findall(A-L, ( member(A, Nv), libelle(RC, A, L) ), Nouvelles) ),
            Violations).

% réglage requis : les deux versions doivent aussi réussir ou échouer ensemble (un échec nouveau est une rupture, pas une monotonie)
ruptures_de_statut(Corpus, Reg, Ruptures) :-
    ids(Corpus, Ids),
    findall(Id-(RB/RC), ( member(Id, Ids), resultat(Corpus, base, Id, Reg, RB), resultat(Corpus, courant, Id, Reg, RC),
                          ( RB = faits(_) -> RC \= faits(_) ; RC = faits(_) ) ), Ruptures).

differences_exactes(Corpus, Reg, Ids) :-
    ids(Corpus, Tous),
    findall(Id, ( member(Id, Tous), resultat(Corpus, base, Id, Reg, RB), resultat(Corpus, courant, Id, Reg, RC), RB \== RC ), Ids).

signaler_violations(Corpus, Reg, Violations) :-
    forall(member(Id-Nv, Violations),
           ( ( texte_de(Corpus, Id, O-T) -> true ; O = '?', T = '?' ),
             format(user_error, "  [~w] ~w (~w) ~q : ancré avec l'amendement seulement : ~q~n", [Reg, Id, O, T, Nv]) )).

% --- accès aux entités par leur lemme ou leur nom (cas positifs) --------------------------------------------------------------------------------------
resultat_courant(Id, Reg, Fs) :- once(resultat(fige, courant, Id, Reg, faits(Fs))).
resultat_base(Id, Reg, Fs) :- once(resultat(fige, base, Id, Reg, faits(Fs))).

portee_du_lemme(Fs, Lemme, P) :- member(entite(E, Lemme, _), Fs), member(portee(E, P), Fs).
portee_du_nom(Fs, Nom, P) :- member(nom(N, _, Nom, _), Fs), member(portee(N, P), Fs).
% toutes les portées d'un lemme (un lemme peut apparaître plusieurs fois)
portees_du_lemme(Fs, Lemme, Ps) :- findall(P, portee_du_lemme(Fs, Lemme, P), Ps).
% toutes les occurrences du lemme ont cette portée (et il y en a au moins une)
lemme_non_ancre(Fs, Lemme) :- portees_du_lemme(Fs, Lemme, Ps), Ps \== [], forall(member(P, Ps), P == non_ancre).
lemme_represente(Fs, Lemme) :- portees_du_lemme(Fs, Lemme, Ps), Ps \== [], forall(member(P, Ps), P == represente).
aucun_represente(Fs) :- \+ member(portee(_, represente), Fs).

:- begin_tests(a4_integrite).

test(base_figee_sha256) :- donnees('interpretation_base_64837c01.pl', F), sha256_du_fichier(F, H), sha_base(Attendu), assertion(H == Attendu).
test(corpus_fige_sha256) :- donnees('corpus.pl', F), sha256_du_fichier(F, H), sha_corpus(Attendu), assertion(H == Attendu).
% la copie figée est celle du commit 64837c01 (si le commit est présent ; sinon l'absence est signalée, non masquée)
test(base_figee_identique_au_commit) :-
    commit_base(C), racine_courante(R), atom_concat(C, ':oedipamaas/socle/interpretation.pl', Spec),
    catch(( process_create(path(git), ['-C', R, 'cat-file', '-t', C], [stdout(null), stderr(null), process(P0)]), process_wait(P0, S0) ), _, S0 = absent),
    (   S0 == exit(0)
    ->  process_create(path(git), ['-C', R, show, Spec], [stdout(pipe(O)), stderr(null), process(P1)]),
        set_stream(O, encoding(octet)), read_string(O, _, Octets), close(O), process_wait(P1, exit(0)),
        sha_hash(Octets, H, [algorithm(sha256), encoding(octet)]), hash_atom(H, Hex), sha_base(Attendu), assertion(Hex == Attendu)
    ;   format(user_error, "~nAVERTISSEMENT : le commit ~w est absent du dépôt ; la copie figée n'est pas recoupée avec git.~n", [C]) ).
% la version courante n'est pas la base (sinon le test ne compare rien)
test(version_courante_distincte_de_la_base) :-
    racine_courante(R), directory_file_path(R, 'oedipamaas/socle/interpretation.pl', F), sha256_du_fichier(F, H), sha_base(B),
    assertion(H \== B).
test(taille_du_corpus_fixe) :-
    corpus_fixe, ids(fige, Ids), length(Ids, N), assertion(N >= 100),
    findall(Id, texte_de(fige, Id, nouvelle-_), Ns), length(Ns, NN), assertion(NN >= 10),
    findall(Id, texte_de(fige, Id, ce_revue-_), Cs), length(Cs, NC), assertion(NC >= 11),
    findall(Id, texte_de(fige, Id, d0b_dr-_), Ds), length(Ds, ND), assertion(ND >= 60).
test(corpus_en_francais_et_en_anglais) :-
    donnees('corpus.pl', F), setup_call_cleanup(open(F, read, S, [encoding(utf8)]), langues(S, Ls), close(S)),
    assertion(memberchk(fr, Ls)), assertion(memberchk(en, Ls)).
langues(S, Ls) :- read_term(S, T, []), ( T == end_of_file -> Ls = [] ; T = phrase(_, _, L, _, _) -> Ls = [L|R], langues(S, R) ; langues(S, Ls) ).

:- end_tests(a4_integrite).

% --- la propriété sur le corpus fixé ------------------------------------------------------------------------------------------------------------------
:- begin_tests(a4_monotonie_corpus_fixe, [setup(corpus_fixe)]).

% POSITIF : sous chaque réglage à ancrage requis, rien n'est ancré avec l'amendement qui ne l'était pas dans la base
test(inclusion_sous_ancrage_requis, [forall(( reglages_requis(Rs), member(Reg, Rs) ))]) :-
    violations_inclusion(fige, Reg, V), signaler_violations(fige, Reg, V), assertion(V == []).
% la comparaison ne tient que si les deux versions réussissent ensemble
test(memes_statuts_sous_ancrage_requis, [forall(( reglages_requis(Rs), member(Reg, Rs) ))]) :-
    ruptures_de_statut(fige, Reg, Rs0), assertion(Rs0 == []).
% NÉGATIF : hors ancrage requis, les sorties (tous les faits) sont identiques
test(sorties_identiques_hors_ancrage_requis, [forall(( reglages_autres(Rs), member(Reg, Rs) ))]) :-
    differences_exactes(fige, Reg, Ids), forall(member(Id, Ids), format(user_error, "  [~w] ~w : sortie différente~n", [Reg, Id])), assertion(Ids == []).
% CAS LIMITE : les réglages à ancrage requis ne sont pas tous vides (la propriété ne tient pas par défaut de matière)
test(la_base_ancre_quelque_chose_sous_ancrage_requis) :-
    findall(Id, ( resultat(fige, base, Id, requis_description, R), ancrees(R, E), E \== [] ), Ids), length(Ids, N), assertion(N >= 20).
% CAS LIMITE : l'amendement retire effectivement quelque chose (sinon la version courante serait la base)
test(l_amendement_retire_de_l_ancrage_sur_le_corpus) :-
    findall(Id, ( resultat(fige, base, Id, requis_description, RB), resultat(fige, courant, Id, requis_description, RC),
                  ancrees(RB, EB), ancrees(RC, EC), subtract(EB, EC, Retires), Retires \== [] ), Ids), length(Ids, N), assertion(N >= 5).

:- end_tests(a4_monotonie_corpus_fixe).

% --- les cas positifs de la spécification (version courante, ancrage requis) ----------------------------------------------------------------------
:- begin_tests(a4_cas_de_la_specification, [setup(corpus_fixe)]).

% « Portrait de Charles Quint. » : portrait non_ancre ; son complément figuré reste figuré
test(portrait_de_charles_quint) :-
    resultat_courant(ws_portrait_cq, requis_description, Fs),
    assertion(lemme_non_ancre(Fs, portrait)), assertion(portee_du_nom(Fs, 'Charles Quint', represente)).
% sous ancrage par construction ou sans option, le portrait reste figuré (négatif de l'amendement)
test(portrait_de_charles_quint_hors_ancrage_requis) :-
    resultat_courant(ws_portrait_cq, par_construction_description, Fs), assertion(lemme_represente(Fs, portrait)),
    resultat_courant(ws_portrait_cq, sans_option_description, F2), assertion(lemme_represente(F2, portrait)).
% « Roman silver denarius, portrait of Augustus » : denarius non_ancre, Auguste figuré ; la relation dont le pont est une extrémité est non_ancre
test(denarius_et_auguste) :-
    resultat_courant(ws_denarius, requis_description, Fs),
    assertion(lemme_non_ancre(Fs, denarius)), assertion(lemme_non_ancre(Fs, portrait)),
    assertion(portee_du_nom(Fs, 'Augustus', represente)),
    assertion(( member(relation(R, E1, of, _, _), Fs), member(entite(E1, portrait, _), Fs), member(portee(R, non_ancre), Fs) )).
% « On voit un portrait et un lion » : le conjoint du pont reste figuré
test(on_voit_un_portrait_et_un_lion) :-
    resultat_courant(ws_portrait_et_lion, requis_description, Fs),
    assertion(lemme_represente(Fs, lion)), assertion(lemme_non_ancre(Fs, portrait)).
test(on_voit_un_lion_et_un_portrait) :-
    resultat_courant(ws_lion_et_portrait, requis_description, Fs),
    assertion(lemme_represente(Fs, lion)), assertion(lemme_non_ancre(Fs, portrait)).
% « On voit un lion, image de la force » (apposition) : le lion reste figuré
test(on_voit_un_lion_image_de_la_force) :-
    resultat_courant('A-fr', requis_description, Fs),
    assertion(lemme_represente(Fs, lion)), assertion(lemme_non_ancre(Fs, image)).
test(a_dog_an_image_of_fidelity) :-
    resultat_courant('A-en', requis_description, Fs), assertion(lemme_represente(Fs, dog)).
% copule : « la femme est une figuration de la Charité »
test(copule_la_femme_reste_figuree) :-
    resultat_courant('A2-fr', requis_description, Fs), assertion(lemme_represente(Fs, femme)).
% apposition rattachée au complément : « Portrait de Louis XIV, image du pouvoir absolu » : Louis XIV reste figuré
test(louis_xiv_reste_figure) :-
    resultat_courant('A3-fr', requis_description, Fs), assertion(portee_du_nom(Fs, 'Louis XIV', represente)),
    resultat_courant('A3-en', requis_description, Fs2), assertion(portee_du_nom(Fs2, 'Louis XIV', represente)).
% « Study of a lion. » : study non_ancre, aucune ancre nouvelle (0 code reste 0 code)
test(study_of_a_lion) :-
    resultat_courant(ws_study_lion, requis_description, Fs), resultat_base(ws_study_lion, requis_description, FsB),
    assertion(lemme_non_ancre(Fs, study)),
    ancrees(faits(Fs), EC), ancrees(faits(FsB), EB), subtract(EC, EB, Nv), assertion(Nv == []), assertion(EC == []).
test(etude_d_un_lion) :-
    resultat_courant(ws_etude_lion, requis_description, Fs), assertion(lemme_non_ancre(Fs, étude)), assertion(aucun_represente(Fs)).
% « Vasari a écrit une étude du siège de Florence » : rien d'ancré
test(etude_savante_ne_cree_aucune_ancre) :-
    resultat_courant('C-fr', requis_description, Fs), assertion(aucun_represente(Fs)),
    resultat_courant('C-en', requis_description, Fs2), assertion(aucun_represente(Fs2)).
% « À gauche, l'image et le texte montrent un lion » : texte reste non_ancre (le conjoint n'est pas ancré par l'amendement)
test(conjoint_d_un_sujet_oeuvre_reste_non_ancre) :-
    resultat_courant('B-fr', requis_description, Fs), assertion(lemme_non_ancre(Fs, texte)),
    resultat_courant('B-en', requis_description, Fs2), assertion(lemme_non_ancre(Fs2, caption)).
% étude pour un plafond : étude non_ancre, aucune ancre nouvelle
test(etude_pour_le_plafond) :-
    resultat_courant('D-fr', requis_description, Fs), resultat_base('D-fr', requis_description, FsB),
    ancrees(faits(Fs), EC), ancrees(faits(FsB), EB), subtract(EC, EB, Nv), assertion(Nv == []), assertion(lemme_non_ancre(Fs, étude)).
% nom de pont sans complément : non_ancre (« avec ou sans complément »)
test(un_portrait_sans_complement) :-
    resultat_courant(ws_un_portrait, requis_description, Fs), assertion(lemme_non_ancre(Fs, portrait)).
% CAS LIMITE : les noms de pont de la liste fermée sont non_ancre sous requis (étude, esquisse, sketch, self-portrait)
test(noms_de_la_liste_non_ancres, [forall(member(Id-Lemme, [n06_sketch_of_en-sketch, n07_esquisse_pour_fr-esquisse, n08_study_by_en-study,
                                                              n09_etude_par_fr-étude, n17_autoportrait_en-'self-portrait']))]) :-
    resultat_courant(Id, requis_description, Fs), assertion(lemme_non_ancre(Fs, Lemme)).

:- end_tests(a4_cas_de_la_specification).

% --- le générateur --------------------------------------------------------------------------------------------------------------------------------------
% Lexiques (analyses écrites par patron d'après les listes et les cas du § 4.5 ; aucune sortie du moteur)
lex(en, pont,     [portrait, image, picture, depiction, view, likeness, study, sketch, 'self-portrait', representation, illustration]).
lex(fr, pont,     [portrait, image, vue, effigie, figuration, autoportrait, étude, esquisse, représentation]).
lex(en, dual,     [image, picture]).      % à la fois noms de pont et noms d'oeuvre (contre-exemple B de la revue)
lex(fr, dual,     [image]).
lex(en, concret,  [lion, dog, horse, man, woman, saint]).
lex(fr, concret,  [lion, chien, cheval, homme, femme]).
lex(en, oeuvre,   [painting, caption, text, coin, panel]).
lex(fr, oeuvre,   [tableau, texte, légende, denier, panneau]).
lex(en, abstrait, [strength, fidelity, power]).
lex(fr, abstrait, [force, 'fidélité', pouvoir]).
lex(en, propre,   ['Augustus', 'Charles', 'Peter']).
lex(fr, propre,   ['Auguste', 'Charles', 'Pierre']).
lex(en, prep,     [of, for, by]).
lex(fr, prep,     [de, pour, par]).
mot(en, indef, a).        mot(fr, indef, un).
mot(en, def, the).        mot(fr, def, le).
mot(en, et, and).         mot(fr, et, et).
mot(en, cop, is).         mot(fr, cop, est).
mot(en, verbe_sg, shows). mot(fr, verbe_sg, montre).     % lemmes : show, montrer
mot(en, verbe_pl, show).  mot(fr, verbe_pl, montrent).
lemme_verbe(en, show).    lemme_verbe(fr, montrer).

choisir(L, Cat, X) :- lex(L, Cat, Xs), random_member(X, Xs).

% jeton : t(Clé, Forme, Lemme, Catégorie, CléTête-ou-root, Relation, Traits)
nom(Cl, Lem, Tete, Rel, t(Cl, Lem, Lem, 'NOUN', Tete, Rel, [])).
propre(Cl, Lem, Tete, Rel, t(Cl, Lem, Lem, 'PROPN', Tete, Rel, [])).
fonc(Cl, Forme, Lemme, Cat, Tete, Rel, t(Cl, Forme, Lemme, Cat, Tete, Rel, [])).
ponct(Cl, F, Tete, t(Cl, F, F, 'PUNCT', Tete, punct, [])).
verbe(Cle, Forme, Lemme, t(Cle, Forme, Lemme, 'VERB', root, root, ['Mood'='Ind', 'Tense'='Pres', 'VerbForm'='Fin'])).

% Det + Nom indéfini ; Cat dans {pont, concret, oeuvre, abstrait} ; Cle : la clé de la tête
gn(L, Pref, Cat, Tete, Rel, [D, N], Cle) :-
    atom_concat(Pref, '_n', Cle), atom_concat(Pref, '_d', CD), choisir(L, Cat, Lem), mot(L, indef, A),
    nom(Cle, Lem, Tete, Rel, N), fonc(CD, A, A, 'DET', Cle, det, D).
% complément prépositionnel (nmod de Tete) : Prép [Det] Nom, Cat2 dans {concret, abstrait, propre}
complement(L, Pref, Cat2, Tete, Toks) :-
    atom_concat(Pref, '_p', CP), atom_concat(Pref, '_c', CC), choisir(L, prep, P), fonc(CP, P, P, 'ADP', CC, case, Pr),
    (   Cat2 == propre -> choisir(L, propre, Nm), propre(CC, Nm, Tete, nmod, N), Toks = [Pr, N]
    ;   choisir(L, Cat2, Lem), atom_concat(Pref, '_cd', CDt), mot(L, indef, A), nom(CC, Lem, Tete, nmod, N), fonc(CDt, A, A, 'DET', CC, det, D), Toks = [Pr, D, N] ).

% ---- patrons : chacun renvoie la liste des jetons (dans l'ordre du texte) ----
% 1. « Pont prép X. » (avec de/pour/by selon le tirage)
patron(1, L, [N0|Rest]) :-
    choisir(L, pont, Lem), nom(r, Lem, root, root, N0), random_member(Cat2, [concret, abstrait, propre]), complement(L, c1, Cat2, r, Cp),
    ponct(fin, '.', r, Pt), append(Cp, [Pt], Rest).
% 2. apposition « Tête, Pont prép X. »
patron(2, L, Toks) :-
    random_member(Cat1, [concret, oeuvre]), gn(L, a, Cat1, root, root, T1, K1), gn(L, ap, pont, K1, appos, T2, Kap), ponct(vg, ',', Kap, Vg),
    random_member(Cat2, [concret, abstrait, propre]), complement(L, c2, Cat2, Kap, Cp), ponct(fin, '.', K1, Pt),
    append([T1, [Vg], T2, Cp, [Pt]], Toks).
% 3. copule « Le N est un Pont prép X. »
patron(3, L, Toks) :-
    random_member(Cs, [concret, oeuvre]), choisir(L, Cs, Lem), mot(L, def, Df), mot(L, cop, Cp0), mot(L, indef, A), choisir(L, pont, LP),
    nom(s, Lem, pt, nsubj, S), fonc(sd, Df, Df, 'DET', s, det, Sd), fonc(cop, Cp0, être, 'AUX', pt, cop, Co), fonc(pd, A, A, 'DET', pt, det, Pd),
    nom(pt, LP, root, root, P), random_member(Cat2, [concret, abstrait, propre]), complement(L, c3, Cat2, pt, Cmp), ponct(fin, '.', pt, Pt),
    append([[Sd, S, Co, Pd, P], Cmp, [Pt]], Toks).
% 4. conjoints en objet « Le N montre un A et un B [et un C]. » (chaque conjoint se rattache au premier ou au précédent)
patron(4, L, Toks) :-
    mot(L, def, Df), mot(L, verbe_sg, FV), lemme_verbe(L, LV), choisir(L, oeuvre, Lem),
    nom(s, Lem, v, nsubj, S), fonc(sd, Df, Df, 'DET', s, det, Sd), verbe(v, FV, LV, Vt),
    random_between(2, 3, K), items(K, Items), conjoints(L, Items, Cj), ponct(fin, '.', v, Pt),
    append([[Sd, S, Vt], Cj, [Pt]], Toks).
% 5. conjoints en sujet « Le A et le B montrent un lion. »
patron(5, L, Toks) :- patron5(L, T0), random_member(Cadre, [avec, sans]), ( Cadre == avec -> cadre(L, Cd), append(Cd, T0, Toks) ; Toks = T0 ).
% le cadre de l'image « À gauche, » / « On the left, » (le contre-exemple B de la revue : ancre le sujet oeuvre d'un pont)
cadre(en, [t(ca1, on, on, 'ADP', ca3, case, []), t(ca2, the, the, 'DET', ca3, det, []), t(ca3, left, left, 'NOUN', v, obl, []), t(ca4, ',', ',', 'PUNCT', v, punct, [])]).
cadre(fr, [t(ca1, 'À', à, 'ADP', ca2, case, []), t(ca2, gauche, gauche, 'NOUN', v, obl, []), t(ca3, ',', ',', 'PUNCT', v, punct, [])]).
patron5(L, [D1, N1, Cc, D2, N2, Vt, Od, O, Pt]) :-
    mot(L, def, Df), mot(L, et, Et), mot(L, verbe_pl, FV), lemme_verbe(L, LV), mot(L, indef, A),
    random_member(C1, [pont, oeuvre, dual]), random_member(C2, [pont, oeuvre, concret, dual]), choisir(L, C1, L1), choisir(L, C2, L2), choisir(L, concret, Lc),
    nom(a1, L1, v, nsubj, N1), fonc(d1, Df, Df, 'DET', a1, det, D1), nom(a2, L2, a1, conj, N2), fonc(d2, Df, Df, 'DET', a2, det, D2),
    fonc(et, Et, Et, 'CCONJ', a2, cc, Cc), verbe(v, FV, LV, Vt), nom(o, Lc, v, obj, O), fonc(od, A, A, 'DET', o, det, Od), ponct(fin, '.', v, Pt).
% 6. complément et conjoint « Pont prép X et un Y. » (le conjoint se rattache à X ou au pont)
patron(6, L, Toks) :-
    choisir(L, pont, LP), nom(r, LP, root, root, P), random_member(Cat2, [concret, propre]), complement(L, c6, Cat2, r, Cmp), cle_tete(Cmp, Tc),
    random_member(Att, [Tc, r]), mot(L, et, Et), mot(L, indef, A), choisir(L, concret, Ly),
    nom(y, Ly, Att, conj, Y), fonc(yd, A, A, 'DET', y, det, Yd), fonc(et6, Et, Et, 'CCONJ', y, cc, Cc), ponct(fin, '.', r, Pt),
    append([[P], Cmp, [Cc, Yd, Y, Pt]], Toks).
% 7. portée de récit « Selon Vasari, le N tient un A et un B. »
patron(7, L, Toks) :-
    mot(L, def, Df), choisir(L, concret, Lem), nom(s, Lem, v, nsubj, S), fonc(sd, Df, Df, 'DET', s, det, Sd),
    ( L == en -> verbe(v, holds, hold, Vt) ; verbe(v, tient, tenir, Vt) ),
    random_between(2, 3, K), items(K, Items), conjoints(L, Items, Cj), marqueur(L, Mq), ponct(fin, '.', v, Pt),
    append([Mq, [Sd, S, Vt], Cj, [Pt]], Toks).
% 8. portée de récit et sujet oeuvre d'un pont « Selon Vasari, l'image et le N montrent un lion. »
patron(8, L, Toks) :- patron(5, L, T5), marqueur(L, Mq), append(Mq, T5, Toks).
% 9. sens savant « Panofsky a écrit une étude de X. » (le nom de pont est un objet ; pas d'image)
patron(9, L, Toks) :-
    random_member(Pre, ['Panofsky', 'Vasari']), propre(s, Pre, v, nsubj, S), choisir(L, pont, LP), mot(L, indef, A),
    ( L == en -> Vt = t(v, wrote, write, 'VERB', root, root, ['Mood'='Ind', 'Tense'='Past', 'VerbForm'='Fin'])
    ; Vt = t(v, écrivit, écrire, 'VERB', root, root, ['Mood'='Ind', 'Tense'='Past', 'VerbForm'='Fin']) ),
    nom(o, LP, v, obj, O), fonc(od, A, A, 'DET', o, det, Od), random_member(Cat2, [concret, abstrait]), complement(L, c9, Cat2, o, Cmp), ponct(fin, '.', v, Pt),
    append([[S, Vt, Od, O], Cmp, [Pt]], Toks).

% items(K, Items) : K syntagmes dont au moins un nom de pont ; Items = [it(Préfixe, Catégorie), ...]
items(K, Items) :-
    length(Cats0, K), maplist([C]>>random_member(C, [pont, concret, oeuvre, pont, dual]), Cats0),
    ( memberchk(pont, Cats0) -> Cats = Cats0 ; Cats0 = [_|R], Cats = [pont|R] ),
    findall(it(Pr, C), ( nth1(I, Cats, C), atom_concat(it, I, Pr) ), Items).
% conjoints(L, Items, Toks) : « un X et un Y [et un Z] » ; le premier est l'objet du verbe v
conjoints(L, [it(P1, C1)|Reste], Toks) :-
    gn(L, P1, C1, v, obj, T1, K1), ajouter_conjoints(L, Reste, K1, K1, TR), append(T1, TR, Toks).
ajouter_conjoints(_, [], _, _, []).
ajouter_conjoints(L, [it(P, C)|R], Premier, Precedent, Toks) :-
    mot(L, et, Et), random_member(Att, [premier, precedent]), ( Att == premier -> Tete = Premier ; Tete = Precedent ),
    gn(L, P, C, Tete, conj, T, K), atom_concat(P, '_et', CE), fonc(CE, Et, Et, 'CCONJ', K, cc, Cc),
    ajouter_conjoints(L, R, Premier, K, TR), append([[Cc], T, TR], Toks).
cle_tete(Toks, Cle) :- last(Toks, t(Cle, _, _, _, _, _, _)).
% le marqueur de récit « According to Vasari, » / « Selon Vasari, » : rattaché à la racine du patron (relation obl) ; « root » est résolu par construire/3
marqueur(en, [A, To, S, V]) :- A = t(ma, 'According', accord, 'VERB', ms, case, ['VerbForm'='Ger']), To = t(mt, to, to, 'ADP', ma, fixed, []),
    S = t(ms, 'Vasari', 'Vasari', 'PROPN', root, obl, []), V = t(mv, ',', ',', 'PUNCT', root, punct, []).
marqueur(fr, [A, S, V]) :- A = t(ma, 'Selon', selon, 'ADP', ms, case, []), S = t(ms, 'Vasari', 'Vasari', 'PROPN', root, obl, []),
    V = t(mv, ',', ',', 'PUNCT', root, punct, []).

% mots et texte : positions de 1 à n, têtes résolues
construire(Toks0, Ws, Texte) :-
    member(t(Racine, _, _, _, root, root, _), Toks0), !,
    maplist(resoudre_racine(Racine), Toks0, Toks),
    findall(Cle-I, nth1(I, Toks, t(Cle, _, _, _, _, _, _)), Pos),
    maplist(vers_w(Pos), Toks, Ws), formes(Ws, Texte).
resoudre_racine(R, t(Cle, F, L, C, root, Rel, Tr), t(Cle, F, L, C, T, Rel, Tr)) :- Rel \== root, !, T = R.
resoudre_racine(_, T, T).
vers_w(Pos, t(_, F, L, C, Tete, Rel, Tr), w(F, L, C, Tr, H, Rel)) :-
    (   Tete == root -> H = 0 ; memberchk(Tete-H, Pos) -> true ; throw(tete_inconnue(Tete)) ).
formes(Ws, Texte) :- foldl(ajouter_forme, Ws, '', Texte).
ajouter_forme(w(F, _, _, _, _, R), Acc0, Acc) :-
    (   Acc0 == '' -> Acc = F
    ;   R == punct -> atom_concat(Acc0, F, Acc)
    ;   sub_atom(Acc0, _, 1, 0, '\'') -> atom_concat(Acc0, F, Acc)
    ;   atomic_list_concat([Acc0, ' ', F], Acc) ).

% génère N phrases avec la graine donnée : phrase(Id, genere, Langue, Texte, Ws)
generer(Graine, N, Phrases) :-
    set_random(seed(Graine)), findall(P, ( between(1, N, I), une_phrase(I, P) ), Phrases).
une_phrase(I, phrase(Id, genere, L, Texte, Ws)) :-
    repeat,
        random_member(L, [fr, en]), random_between(1, 9, K),
        catch(( once(patron(K, L, Toks)), once(construire(Toks, Ws, Texte)) ), _, fail), !,
    format(atom(Id), "g~`0t~d~4|_p~d_~w", [I, K, L]).

ecrire_corpus(Phrases, Fichier) :-
    setup_call_cleanup(open(Fichier, write, S, [encoding(utf8)]), forall(member(P, Phrases), format(S, "~q.~n", [P])), close(S)).

graine_variable(G) :- ( getenv('OEDIPAMAAS_GRAINE_A4', V), atom_number(V, G0), integer(G0) -> G = G0 ; G = 987654 ).
nombre_generees(N) :- ( getenv('OEDIPAMAAS_N_A4', V), atom_number(V, N0), integer(N0), N0 > 0 -> N = N0 ; N = 120 ).

:- dynamic genere_prepare/1.
preparer_genere(Nom, Graine) :-
    (   genere_prepare(Nom) -> true
    ;   nombre_generees(N), generer(Graine, N, Ps), tmp_file(a4_gen, T0), atom_concat(T0, '.pl', F), ecrire_corpus(Ps, F),
        format(user_error, "~nGénérateur de la monotonie (corpus ~w) : graine ~w, ~w phrases (OEDIPAMAAS_GRAINE_A4, OEDIPAMAAS_N_A4).~n", [Nom, Graine, N]),
        executer(Nom, F), lire_textes(F, Nom), assertz(genere_prepare(Nom)), delete_file(F) ).
genere_fixe :- preparer_genere(genere_fixe, 20241220).
genere_variable :- graine_variable(G), preparer_genere(genere_variable, G).

:- begin_tests(a4_generateur_sanite).
% le générateur produit bien des analyses bien formées et variées (sinon la propriété serait vérifiée sur du vide)
test(generateur_deterministe_pour_une_graine) :-
    generer(11, 25, P1), generer(11, 25, P2), assertion(P1 == P2).
test(generateur_varie_selon_la_graine) :-
    generer(11, 25, P1), generer(12, 25, P2), assertion(P1 \== P2).
test(analyses_bien_formees) :-
    generer(5, 90, Ps),
    forall(member(phrase(Id, _, _, _, Ws), Ps),
           ( length(Ws, N), assertion(N >= 3),
             findall(1, member(w(_, _, _, _, 0, root), Ws), Rs), length(Rs, NR), ( NR == 1 -> true ; format(user_error, "racines ~w : ~w~n", [Id, NR]), fail ),
             forall(member(w(_, _, _, _, H, _), Ws), assertion(( integer(H), H >= 0, H =< N ))) )),
    findall(K, ( between(1, 9, K), format(atom(Pat), "_p~d_", [K]), member(phrase(Id, _, _, _, _), Ps), sub_atom(Id, _, _, _, Pat) ), Ks0), sort(Ks0, Ks),
    length(Ks, NK), assertion(NK == 9),
    findall(L, member(phrase(_, _, L, _, _), Ps), Ls0), sort(Ls0, Ls), assertion(Ls == [en, fr]).
:- end_tests(a4_generateur_sanite).

:- begin_tests(a4_monotonie_generee_graine_fixee, [setup(genere_fixe)]).
test(inclusion_sous_ancrage_requis, [forall(( reglages_requis(Rs), member(Reg, Rs) ))]) :-
    violations_inclusion(genere_fixe, Reg, V), signaler_violations(genere_fixe, Reg, V), assertion(V == []).
test(memes_statuts_sous_ancrage_requis, [forall(( reglages_requis(Rs), member(Reg, Rs) ))]) :-
    ruptures_de_statut(genere_fixe, Reg, R0), assertion(R0 == []).
test(sorties_identiques_hors_ancrage_requis, [forall(( reglages_autres(Rs), member(Reg, Rs) ))]) :-
    differences_exactes(genere_fixe, Reg, Ids), forall(member(Id, Ids), format(user_error, "  [~w] ~w : sortie différente~n", [Reg, Id])), assertion(Ids == []).
:- end_tests(a4_monotonie_generee_graine_fixee).

:- begin_tests(a4_monotonie_generee_graine_variable, [setup(genere_variable)]).
test(inclusion_sous_ancrage_requis, [forall(( reglages_requis(Rs), member(Reg, Rs) ))]) :-
    violations_inclusion(genere_variable, Reg, V), signaler_violations(genere_variable, Reg, V), assertion(V == []).
test(memes_statuts_sous_ancrage_requis, [forall(( reglages_requis(Rs), member(Reg, Rs) ))]) :-
    ruptures_de_statut(genere_variable, Reg, R0), assertion(R0 == []).
test(sorties_identiques_hors_ancrage_requis, [forall(( reglages_autres(Rs), member(Reg, Rs) ))]) :-
    differences_exactes(genere_variable, Reg, Ids), forall(member(Id, Ids), format(user_error, "  [~w] ~w : sortie différente~n", [Reg, Id])), assertion(Ids == []).
:- end_tests(a4_monotonie_generee_graine_variable).
