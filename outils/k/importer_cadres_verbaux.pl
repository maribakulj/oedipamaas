:- encoding(utf8).
/*  L'import des cadres verbaux de WordNet 3.0 et de VerbNet 3.3, avec leur provenance (docs/CADRES_VERBAUX.md ; lecture :
    oedipamaas/k/cadres_verbaux.pl, version cadres_0_1).

        swipl outils/k/importer_cadres_verbaux.pl --sortie /home/user/donnees/k/cadres_2412 \
              [--wordnet DICT] [--wnprolog DOSSIER] [--verbnet DOSSIER] [--date AAAA-MM-JJ]

    Défauts : --wordnet /home/user/donnees/WordNet-3.0/dict (verb.Framestext, index.sense), --wnprolog /home/user/donnees/prolog
    (wn_fr.pl, wn_s.pl : WordNet 3.0 en Prolog, Princeton), --verbnet /home/user/donnees/ressources/verbnet/x/verbnet3.3.

    Sortie (--sortie) : cadres_verbaux.pl, MANIFESTE.pl, rapport.txt. Chaque fait porte sa provenance, dernier argument :
      prov(Lignee, Nature, Source)  Lignee : la liste des sources dont le fait dépend (configs/lignees_0_2.pl) ;
                                    Nature : originale | derivee(Comment) | correspondance(certaine | incertaine).
      cadre_wn(Synset, NumMot, NumCadre, Prov)            NumMot 0 : tout le synset (convention de WordNet)
      schema_cadre(NumCadre, Sujet, Complements, Prov)    lu par la grammaire de cadres_verbaux.pl sur verb.Framestext
      vn_classe(Classe, Parent, Prov)                     Parent : aucune pour une classe de tête
      vn_membre(Classe, Lemme, SensWN, Prov)              SensWN : [sens(Synset, NumMot)] ou aucune ; Prov = correspondance(...)
                                                          quand SensWN vient d'une clé de VerbNet, originale si aucune (pas de clé,
                                                          ou aucune clé trouvée : chaque membre du XML a au moins un fait)
      vn_role(Classe, Role, Restrictions, Prov)           propres à la classe (originale) ou hérités (derivee(heritage(Parent))) ;
                                                          lignée [verbnet, levin, wordnet30] dès qu'il y a une restriction
      vn_cadre(Classe, Construction, Liaison, Prov)       Construction : la description primaire (« NP V NP »)
      vn_appartenance(Classe, CleLemme, Prov)             un lemme membre de la classe, sa clé par cle_lemme/2 ; Prov toujours
                                                          prov([verbnet, levin], originale, Fichier) : à lire seul pour
                                                          l'appartenance (vn_membre porte la lignée du rattachement au sens)
      cle_vn_non_trouvee(Classe, Lemme, Cle)              une clé de VerbNet absente de WordNet 3.0 (rapportée, jamais devinée)
    Deux exécutions sur les mêmes entrées donnent les mêmes octets.  */
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(pairs)).
:- use_module(library(sgml)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module('../../oedipamaas/k/cadres_verbaux').
:- use_module('../../oedipamaas/k/flux', [empreinte_fichier/2]).
:- use_module(garde_sortie).

:- if(\+ current_prolog_flag(importer_cadres_bibliotheque, true)).
:- initialization(main, main).
:- endif.

:- dynamic fait_/1.

% le dossier de cette commande (outils/k), noté au chargement, quel que soit le module qui la charge
:- prolog_load_context(directory, D), retractall(dossier_outil(_)), assertz(dossier_outil(D)).

main :-
    current_prolog_flag(argv, Argv),
    (   catch(options(Argv, Sortie, DWn, DPl, DVn, Lic, Date), E0, ( print_message(error, E0), halt(2) ))
    ->  true
    ;   format(user_error, 'usage : swipl outils/k/importer_cadres_verbaux.pl --sortie DOSSIER [--wordnet D] [--wnprolog D] [--verbnet D] [--licence-verbnet F] [--date J]~n', []), halt(2)
    ),
    (   catch_with_backtrace(importer(Sortie, DWn, DPl, DVn, Lic, Date), E, ( print_message(error, E), fail )) -> halt(0) ; halt(1) ).

options(Argv, Sortie, DWn, DPl, DVn, Lic, Date) :-
    options_connues(Argv, ['--sortie', '--wordnet', '--wnprolog', '--verbnet', '--licence-verbnet', '--date']),
    append(_, ['--sortie', S0|_], Argv), absolute_file_name(S0, Sortie),
    opt_ou(Argv, '--wordnet', '/home/user/donnees/WordNet-3.0/dict', DWn),
    opt_ou(Argv, '--wnprolog', '/home/user/donnees/prolog', DPl),
    opt_ou(Argv, '--verbnet', '/home/user/donnees/ressources/verbnet/x/verbnet3.3', DVn),
    opt_ou(Argv, '--licence-verbnet', '/home/user/donnees/ressources/verbnet/license.3.0.txt', Lic),
    ( append(_, ['--date', Date|_], Argv) -> true ; get_time(T), format_time(atom(Date), '%F', T) ),
    dossier_outil(D1), file_directory_name(D1, D2), file_directory_name(D2, Depot),
    garde_sortie(Sortie, [], Depot).
opt_ou(Argv, N, D, V) :- ( append(_, [N, V0|_], Argv) -> V = V0 ; V = D ).

importer(Sortie, DWn, DPl, DVn, Lic, Date) :-
    retractall(fait_(_)),
    make_directory_path(Sortie),
    directory_file_path(DWn, 'verb.Framestext', FFr), directory_file_path(DWn, 'index.sense', FIdx),
    directory_file_path(DPl, 'wn_fr.pl', FWfr), directory_file_path(DPl, 'wn_s.pl', FWs),
    % 1. les schémas des 35 cadres
    read_file_to_string(FFr, TFr, [encoding(utf8)]), split_string(TFr, "\n", "\r ", LFr),
    forall(( member(L, LFr), L \== "", split_string(L, " ", "", [NS|Rest]), number_string(N, NS) ),
           ( exclude(==(""), Rest, R1), atomic_list_concat(R1, ' ', Txt), schema_du_cadre(Txt, Su, Cs),
             assertz(fait_(schema_cadre(N, Su, Cs, prov([wordnet30], derivee(grammaire_des_cadres(Txt)), 'verb.Framestext')))) )),
    % 2. les cadres des sens de WordNet
    lire_faits(FWfr, fr/3, Frs),
    forall(member(fr(S, W, F), Frs), assertz(fait_(cadre_wn(S, W, F, prov([wordnet30], originale, 'wn_fr.pl'))))),
    % l'index des sens verbaux : clé -> synset (index.sense) ; (synset, lemme) -> numéro du mot (wn_s.pl)
    read_file_to_string(FIdx, TIdx, [encoding(utf8)]), split_string(TIdx, "\n", "\r", LIdx),
    findall(K-Sid, ( member(L, LIdx), split_string(L, " ", "", [KS, OffS|_]), sub_string(KS, B, _, _, "%2:"), B > 0,
                     atom_string(K, KS), number_string(Off, OffS), Sid is 200000000 + Off ), KP),
    list_to_assoc(KP, IdxCle),
    lire_faits(FWs, s/6, Ss),
    findall((Sid-Mot)-W, ( member(s(Sid, W, Mot0, v, _, _), Ss), downcase_atom(Mot0, Mot) ), SW0),
    sort(SW0, SW1), list_to_assoc(SW1, NumMot),
    % 3. VerbNet
    directory_files(DVn, Fs0), include([F]>>file_name_extension(_, xml, F), Fs0, Fs1), sort(Fs1, FsVn),
    forall(member(F, FsVn), ( directory_file_path(DVn, F, P), load_xml(P, [Doc], [space(remove)]), classe(Doc, aucune, [], F, IdxCle, NumMot) )),
    % écriture
    findall(T, fait_(T), Ts0), msort(Ts0, Ts),
    directory_file_path(Sortie, 'cadres_verbaux.pl', FO), directory_file_path(Sortie, 'rapport.txt', FR), directory_file_path(Sortie, 'MANIFESTE.pl', FM),
    version_cadres(V),
    file_directory_name(DWn, DWnRacine), directory_file_path(DWnRacine, 'LICENSE', FLicWn),
    setup_call_cleanup(open(FO, write, O, [encoding(utf8)]),
        ( format(O, '% Cadres verbaux de WordNet 3.0 et de VerbNet 3.3 avec provenance (~w, outils/k/importer_cadres_verbaux.pl).~n', [V]),
          % les deux licences exigent la mention, les déclarations et l'avertissement sur toute copie : recopiées en entier
          format(O, '%~n% Texte de la licence de VerbNet (~w) :~n', [Lic]), recopier_en_commentaire(O, Lic),
          format(O, '%~n% Texte de la licence de WordNet 3.0 (~w) :~n', [FLicWn]), recopier_en_commentaire(O, FLicWn),
          format(O, '%~n', []),
          forall(member(T, Ts), ( write_term(O, T, [quoted(true), ignore_ops(true)]), write(O, '.'), nl(O) )) ),
        close(O)),
    findall(N-C, ( member(N, [schema_cadre, cadre_wn, vn_classe, vn_appartenance, vn_membre, vn_role, vn_cadre, cle_vn_non_trouvee]),
                   aggregate_all(count, ( member(T, Ts), functor(T, N, _) ), C) ), Cs),
    aggregate_all(count, member(vn_membre(_, _, aucune, _), Ts), NSans),
    aggregate_all(count, member(vn_membre(_, _, _, prov(_, correspondance(incertaine), _)), Ts), NInc),
    setup_call_cleanup(open(FR, write, RS, [encoding(utf8)]),
        ( format(RS, 'Import des cadres verbaux (~w), le ~w~n~n', [V, Date]),
          forall(member(N-C, Cs), format(RS, '~w : ~d~n', [N, C])),
          format(RS, '~nmembres VerbNet sans correspondance WordNet : ~d ; correspondances marquees incertaines par VerbNet : ~d~n', [NSans, NInc]) ),
        close(RS)),
    findall(f(Fi, H), ( member(Fi, [FFr, FIdx, FWfr, FWs, FLicWn, Lic]), empreinte_fichier(Fi, H) ), E1),
    findall(f(F, H), ( member(F, FsVn), directory_file_path(DVn, F, P), empreinte_fichier(P, H) ), E2),
    sha_liste(E2, HVn),
    findall(f(Fi, H), ( member(Fi, [FO, FR]), empreinte_fichier(Fi, H) ), E3),
    setup_call_cleanup(open(FM, write, M, [encoding(utf8)]),
        forall(member(T, [version(V), date(Date), entrees_wordnet(E1), verbnet(DVn, fichiers(E2), empreinte_liste(HVn)), sorties(E3)]),
               ( write_term(M, T, [quoted(true), ignore_ops(true)]), write(M, '.'), nl(M) )),
        close(M)).

recopier_en_commentaire(O, F) :-
    read_file_to_string(F, T, [encoding(utf8)]), split_string(T, "\n", "\r", Ls),
    forall(member(L0, Ls), ( split_string(L0, "", " \t", [L]), format(O, '%   ~s~n', [L]) )).

sha_liste(Fs, H) :- format(atom(T), '~q', [Fs]), crypto_data_hash(T, H, [algorithm(sha256), encoding(utf8)]).

% les faits de WNprolog, lus sans les exécuter
lire_faits(F, N/A, Ts) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_faits_(S, N, A, Ts), close(S)).
lire_faits_(S, N, A, Ts) :-
    read_term(S, T, []),
    (   T == end_of_file -> Ts = []
    ;   functor(T, N, A) -> Ts = [T|R], lire_faits_(S, N, A, R)
    ;   lire_faits_(S, N, A, Ts)
    ).

% une classe ou une sous-classe de VerbNet, avec les rôles hérités
classe(element(Nom, A, C), Parent, RolesHerites, Fic, IdxCle, NumMot) :-
    memberchk(Nom, ['VNCLASS', 'VNSUBCLASS']),
    memberchk('ID'=Id, A),
    Lig = [verbnet, levin],
    LigR = [verbnet, levin, wordnet30],              % restrictions de sélection : WordNet déclaré par précaution (lignees_0_2.pl)
    assertz(fait_(vn_classe(Id, Parent, prov(Lig, originale, Fic)))),
    % les rôles propres, puis les hérités qui ne sont pas redéfinis
    (   memberchk(element('THEMROLES', _, TR), C) -> true ; TR = [] ),
    findall(R-Rs, ( member(element('THEMROLE', RA, RC), TR), memberchk(type=R, RA),
                    ( memberchk(element('SELRESTRS', SA, SC), RC) -> restrictions(element('SELRESTRS', SA, SC), Rs) ; Rs = et([]) ) ), Propres),
    forall(member(R-Rs, Propres), ( lignee_role(Rs, Lig, LigR, L), assertz(fait_(vn_role(Id, R, Rs, prov(L, originale, Fic)))) )),
    pairs_keys(Propres, KP),
    findall(R-Rs-Src, ( member(R-Rs-Src, RolesHerites), \+ memberchk(R, KP) ), Herites),
    forall(member(R-Rs-Src, Herites), ( lignee_role(Rs, Lig, LigR, L), assertz(fait_(vn_role(Id, R, Rs, prov(L, derivee(heritage(Src)), Fic)))) )),
    findall(R-Rs-Id, member(R-Rs, Propres), H1), findall(R-Rs-Src, member(R-Rs-Src, Herites), H2), append(H1, H2, PourEnfants),
    % les membres
    (   memberchk(element('MEMBERS', _, MC), C) -> true ; MC = [] ),
    forall(member(element('MEMBER', MA, _), MC), membre(Id, MA, Fic, IdxCle, NumMot)),
    % les cadres
    (   memberchk(element('FRAMES', _, FC), C) -> true ; FC = [] ),
    forall(member(element('FRAME', _, FrC), FC),
           ( memberchk(element('DESCRIPTION', DA, _), FrC), memberchk(primary=Constr, DA),
             memberchk(element('SYNTAX', _, SyC), FrC), liaison_du_cadre(SyC, Liaison),
             assertz(fait_(vn_cadre(Id, Constr, Liaison, prov(Lig, originale, Fic)))) )),
    % les sous-classes
    (   memberchk(element('SUBCLASSES', _, SubC), C) -> true ; SubC = [] ),
    forall(member(E, SubC), ( E = element('VNSUBCLASS', _, _) -> classe(E, Id, PourEnfants, Fic, IdxCle, NumMot) ; true )).

% un rôle sans restriction ne dépend que de VerbNet ; un rôle restreint porte la lignée des restrictions
lignee_role(et([]), Lig, _, Lig) :- !.
lignee_role(_, _, LigR, LigR).

% Un membre : un fait vn_membre par clé trouvée dans WordNet ; une clé introuvable, ou dont le lemme n'est pas dans le synset,
% est rapportée (cle_vn_non_trouvee), jamais devinée ; un membre dont aucune clé n'aboutit garde son fait, avec SensWN = aucune.
membre(Id, MA, Fic, IdxCle, NumMot) :-
    memberchk(name=Lemme, MA),
    % l'appartenance du lemme à la classe : donnée propre de VerbNet, une seule lignée, clé de lemme commune (cle_lemme/2)
    cle_lemme(Lemme, CleL),
    assertz(fait_(vn_appartenance(Id, CleL, prov([verbnet, levin], originale, Fic)))),
    ( memberchk(wn=W, MA) -> true ; W = '' ),
    cles_wn(W, Cles),
    (   Cles == []
    ->  assertz(fait_(vn_membre(Id, Lemme, aucune, prov([verbnet, levin], originale, Fic))))
    ;   findall(K-Etat-Sid-NM, ( member(cle(K, Etat), Cles), get_assoc(K, IdxCle, Sid),
                                 sub_atom(K, B, _, _, '%'), sub_atom(K, 0, B, _, L0), atomic_list_concat(Ps, '_', L0),
                                 atomic_list_concat(Ps, ' ', L1), downcase_atom(L1, L2), get_assoc(Sid-L2, NumMot, NM) ), Trouvees),
        forall(( member(cle(K, _), Cles), \+ memberchk(K-_-_-_, Trouvees) ), assertz(fait_(cle_vn_non_trouvee(Id, Lemme, K)))),
        (   Trouvees == []
        ->  assertz(fait_(vn_membre(Id, Lemme, aucune, prov([verbnet, levin], originale, Fic))))
        ;   forall(member(_-Etat-Sid-NM, Trouvees),
                   assertz(fait_(vn_membre(Id, Lemme, [sens(Sid, NM)], prov([verbnet, levin, wordnet30], correspondance(Etat), Fic)))))
        )
    ).
