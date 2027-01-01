:- encoding(utf8).
/*  Propositions en deux rangs dans la règle de sortie (protocole 1.7, 25/12). Tests écrits d'après la spécification seule,
    indépendamment de l'implémentation :
      - SPEC.md d'orchestration « propositions en deux rangs » (dite « SPEC » : A1 à A3, B1 à B5, C1, C2, D1) et ses deux
        révisions (« R1 » : deux passes et fusion E1 à E4, la règle 5 ne retire que les règles 1 et 2, C1 modifiée ;
        « R2 » : dans un document fusionné, le rang est celui de la passe ; « R3 » : F1 à F4, réserves de la revue Opus ;
        « R4 » : F1 précisé (toute preuve de la passe 1, acceptée ou non, est de rang 1), F3 remplacé (deux comptes de
        nécessaires interrompues) ; « F5 » : le second compte est obligatoire dans un document fusionné) ;
      - les quatre contrôles de la réserve R5 de la revue (REVUE_RANGS.md) : sortie filtrée par `usages`, un seul K par
        passe, passe déjà fusionnée, identifiant répété ;
      - docs/USAGES_SORTIE.md de origin/main 2e4d5751, §§ 2 à 4 (dite « US » : règles 1 à 4, protocoles 1.0 à 1.6).
    La référence des règles 1 à 4 (B3 : « inchangées, octet pour octet ») est la version précédente, FIGÉE :
    references/sortie_noyau_1_6.pl.ref, copie exacte de oedipamaas/socle/sortie_noyau.pl de origin/main au commit 2e4d5751,
    empreinte contrôlée au chargement (absente ou altérée : le groupe ÉCHOUE, il n'est jamais sauté).

    INTERFACES (la SPEC ne les fixe pas ; seuls les « adaptateurs » ci-dessous les nomment) :
      sortie_noyau : rang_d_une_preuve/3, rang_d_un_code/2, usage_d_un_code/8 (Rang en 7e argument), k_rangs/2,
                     codes_vers_json/5 (liste déjà dans l'ordre de B4) ;
      protocole    : versions_protocole/1, version_protocole/1, valider_sortie/2, valider_manifeste/2 ;
      outil        : swipl outils/sortie/fusion_rangs.pl --passe1 S1 --k1 K1 [--passe2 S2 --k2 K2] --sortie F --rapport R ;
                     codes 0, 1, 2 (Révision 6 : K1, K2 dossiers contenant manifeste.pl) ;
                     rapport : codes_rang_1, codes_rang_2, codes_rang_2_sans_preuve_acceptee, documents_sans_rang_2.

    CE QUE LA SPEC NE FIXE PAS, et comment les tests le traitent :
      - usage_d_un_code/8 au rang 2 sans preuve acceptée (classe nulle), entrée contraire à A2 en passage unique :
        « hors_usage » au rang 2 ou une erreur explicite sont admis, aucune autre classe ;
      - « la mention de ce qui l'aurait donnée » (B1) : la suite de la raison contient « règle 2 », « appui_lexical_direct »
        ou « appui lexical » ;
      - le compte « à part » des codes de rang 2 sans preuve acceptée (R2) : codes_rang_2 peut les comprendre ou non ;
      - versions.k_rangs au manifeste : les deux formes sont admises.

    Exécution (depuis n'importe où) :
      OEDIPAMAAS_RACINE=/chemin/du/depot swipl -g run_tests -t halt test_rangs_spec.pl
    Dans tests/plunit/ (avec references/), la racine se déduit de la place du fichier.
    Graine : OEDIPAMAAS_GRAINE_RANGS (défaut 20261225) ; nombre de cas : OEDIPAMAAS_CAS_RANGS (défaut 1000).

    Groupes :
      rangs_preuve       A1 (et R1) : positif, négatif, limites ;
      rangs_k            entrée de K : publies / absents ;
      rangs_code         A2, A3 ;
      rangs_regle5       B1 (R1), B2, B3 : table complète (10 statuts × exploitable × complet × 4 classes × sans-appui ×
                         3 compilations) ;
      rangs_traduction   B3, B5 : de bout en bout par codes_vers_json/5 ;
      rangs_traduction_r1  R1 de bout en bout (règle 4 au rang 2 ; provenance fusionnée) ;
      rangs_ordre        B4 ;
      rangs_validateur   C1 (R1, R2), C2 ;
      rangs_fusion       E1 à E3 (R1), R2 : l'outil, sur des sorties JSONL jouettes, un processus par cas ;
      rangs_fusion_generative  E3, R2 sur des paires de passes tirées au hasard ;
      rangs_generatif    A1, A2, B1, B4, C1, E3 sur des cas tirés au hasard ; B3 ;
      rangs_f1, rangs_f2 F1 (R3, R4) et F2 : rangs publiés, deux K distincts, même k_mode, aucune preuve de rang 2 en passe 1 ;
      rangs_f3, rangs_f5 F3 remplacé (R4) et F5 : deux comptes de nécessaires interrompues, champ obligatoire ;
      rangs_r5           les quatre contrôles de la réserve R5 ;
      rangs_reserves_generative  F1, F2, F3, F5 sur des cas tirés au hasard (mêmes graine et variables que ci-dessus) ;
      rangs_a1_par_fait  Révision 5 de A1 (docs/PIVOT_SENS_A_SENS.md § 3 bis) : le rang d'un fait, « toutes les relations
                         citées » ; rang_relation(R, N) avec N différent de 2 ; générateur (marquage tiré au hasard) ;
      rangs_revision_6   Révision 6 : G1 (la fusion contrôle les manifestes des deux K) et G2 (un rang_relation(R, N) avec N
                         différent de 2 refuse la sortie, même si R n'est cité par aucune preuve) ;
      rangs_revision_7   Révision 7 : G4 (les deux K ont les mêmes entrées) et G5 (versions.k recalculée du manifeste) ;
      rangs_revision_7_reel  trois documents des sorties réelles et les manifestes réels (OEDIPAMAAS_DONNEES_RANGS, défaut
                         /home/user/donnees/modes_2612/essai : sorties en 1.8, que la fusion exige depuis la Révision 9) ; non
                         exécuté, avec un avis au chargement, si les données sont absentes.

    Les appels de la fusion des autres groupes passent --k1 / --k2 avec des manifestes conformes, déduits de la première ligne
    de chaque passe (k_conforme/4) ; l'étiquette écrite dans versions.k (« empreinte(11) ») y est remplacée par l'empreinte du
    manifeste jouet, cohérente comme celle d'un vrai K (Révision 8).

    Chaque test de refus de la fusion vérifie le NOM de l'erreur fusion_rangs(...) qu'il vise (erreur_attendue/2) ; un
    manifeste muté est re-scellé (sauf mutation d'empreinte_k), et le même manifeste sans la mutation est accepté (temoin/4).  */

:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(yall)).
:- use_module(library(crypto)).
:- use_module(library(readutil)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(json)).
:- use_module(library(aggregate)).
:- use_module(library(pairs)).
:- use_module(library(option)).

:- dynamic dossier_des_tests/1, ref_chargee/0.
:- prolog_load_context(directory, D), assertz(dossier_des_tests(D)).

% la racine du code testé : OEDIPAMAAS_RACINE, sinon deux niveaux au-dessus du fichier ; jamais un repli ailleurs
racine_testee(R) :-
    (   getenv('OEDIPAMAAS_RACINE', R0) -> true ; dossier_des_tests(D), atom_concat(D, '/../..', R0) ),
    absolute_file_name(R0, R, [file_type(directory), access(read)]).
module_socle(Nom, F) :-
    racine_testee(R), atomic_list_concat([R, '/oedipamaas/socle/', Nom, '.pl'], F),
    ( exists_file(F) -> true ; throw(error(existence_error(code_teste, F), _)) ).

:- module_socle(protocole, F), use_module(F).
:- module_socle(codage, F), use_module(F, []).
:- use_module(familles_d_essai, []).
:- module_socle(sortie_noyau, F), use_module(F, []).
% l'empreinte d'un manifeste jouet se calcule comme celle d'un vrai K (Révision 8 : connaissances_k:verifier_manifeste/1)
:- racine_testee(R), atom_concat(R, '/oedipamaas/k/format_k.pl', F), use_module(F, [empreinte_terme/2]).
:- racine_testee(R), format(user_error, "test_rangs_spec : code testé sous ~w~n", [R]).

% ------------------------------------------------------------------------------------------------------------------
% Adaptateurs (les seuls endroits à changer si l'interface diffère)

rang_preuve(K, P, R)        :- sortie_noyau:rang_d_une_preuve(K, P, R).
rang_code(Rs, R)            :- sortie_noyau:rang_d_un_code(Rs, R).
usage8(St, Ex, Co, Cl, Sa, Cs, Rang, U) :- sortie_noyau:usage_d_un_code(St, Ex, Co, Cl, Sa, Cs, Rang, U).
k_rangs_de(K, V)            :- sortie_noyau:k_rangs(K, V).
ordonner_codes(Js, Js).                                   % codes_vers_json/5 rend déjà l'ordre de B4

% ------------------------------------------------------------------------------------------------------------------
% Les K d'essai : mêmes connaissances (vides), trois publications de rang

:- dynamic k_rg:rang_relation/2, k_rg:sens/4, k_rg:exhaustif/1, k_rg:inclus/2, k_rg:sous/2, k_rg:fondement/2.
:- dynamic k_vide:rang_relation/2, k_vide:sens/4, k_vide:exhaustif/1, k_vide:inclus/2, k_vide:sous/2, k_vide:fondement/2.
:- dynamic k_absent:sens/4, k_absent:exhaustif/1, k_absent:inclus/2, k_absent:sous/2, k_absent:fondement/2.
:- dynamic k_autre:rang_relation/2, k_autre:sens/4, k_autre:exhaustif/1, k_autre:inclus/2, k_autre:sous/2, k_autre:fondement/2.
:- dynamic requetes_index:requete_compilee/8.

k_rg:version(rangs_essai).       k_vide:version(rangs_essai).
k_absent:version(rangs_essai).   k_autre:version(rangs_essai).
k_rg:rang_relation(r2a, 2).      k_rg:rang_relation(r2b, 2).
k_autre:rang_relation(r1a, 2).

% hypothèses du noyau : de connaissance (avec provenance) ou de lecture (sans provenance)
hk(I, Items, Jugs, hyp(connaissance_non_attestee, connaissance(inclus(a, I), prov_k(Items, Jugs), conditions(fr, p)))).
hk(I, Items, H) :- hk(I, Items, [], H).
hkc(I, Items, hyp(connaissance_contestee, connaissance(inclus(c, I), prov_k(Items, []), conditions(fr, p)))).
hl(I, hyp(lecture_sens, sens_suppose(o, I, t))).

preuve_fx(I, Hs, preuve(p0, [noyau(n), connaissances(c), graphe(g), langues(fr, fr)], r, [v(x)-E],
                        [j([1], type(r, a), appui(e, e, p, chemin(a, [s1])))], Hs)) :-
    atom_concat(e_, I, E).

p_rang2(I, P) :- hk(I, [rel(r2a)], H), preuve_fx(I, [H], P).
p_rang1(I, P) :- hk(I, [rel(r1a)], H), preuve_fx(I, [H], P).

% ------------------------------------------------------------------------------------------------------------------
% La traduction. Un code d'essai : c(Notation, Statut, ListeDe(Preuve-Verdict), Compilation)
% (verdict « aucun » : aucune vérification notée)

% la famille des codes d'essai est justifiée, sauf celle des etablissable (un etablissable à famille justifiée demanderait
% une note renforcee(_) : hors sujet ici). Protocole 1.9 : la famille est la signature exacte, type du libellé compris : les codes dont la
% famille est justifiée sont des libellés « classe » (approuvés), les etablissable des libellés « scene » (autre famille, non approuvée)
type_du_code(St, T) :- ( St == etablissable -> T = scene ; T = classe ).
approbation_d_essai(Entree) :- familles_d_essai:entree_de_politique(classe, requete(n, type(v(x), a)), fr, Entree).

code_du_noyau(c(N, St, PVs, _), code(N, St, Ps, annexe(Co, Ne))) :-
    pairs_keys(PVs, Ps), ( St == incomplet -> Co = incomplet, Ne = aucune ; Co = complet, Ne = etablie ).

verdicts(Cs, Vs) :-
    findall(H-V, ( member(c(_, _, PVs, _), Cs), member(P-V, PVs), V \== aucun, variant_sha1(P, H) ), Vs).

installer(c(N, St, _, CompSt)) :-
    ( CompSt == compilee -> Raisons = [] ; Raisons = [detecteur_d_essai] ),
    type_du_code(St, Ty), familles_d_essai:famille_de_l_index(Ty, type(v(x), a), Fam),
    assertz(requetes_index:requete_compilee(N, fr, Ty, requete(N, type(v(x), a)), aucune, CompSt, Raisons, Fam)).
desinstaller(c(N, _, _, _)) :- retractall(requetes_index:requete_compilee(N, _, _, _, _, _, _, _)).

traduire(Cible, K, Cs, Js) :-
    maplist(code_du_noyau, Cs, Codes), verdicts(Cs, Vds), approbation_d_essai(Entree),
    setup_call_cleanup(
        ( maplist(installer, Cs), asserta(codage:familles_justifiees([Entree]), Ref) ),
        (   Cible:codes_vers_json(fr, reglage(300000, 30000, [], Vds), Codes, kctx(K, "rangs-essai", "normal"),
                                  sortie(Js0, _, _, _)) -> true ; throw(traduction_en_echec) ),
        ( erase(Ref), maplist(desinstaller, Cs) )),
    Js = Js0.
json(K, Cs, Js) :- traduire(sortie_noyau, K, Cs, Js0), ordonner_codes(Js0, Js).
json1(K, C, J) :- json(K, [C], [J]).

rang_json(J, R) :- get_dict(usage, J, U), get_dict(rang, U, R).
rangs_des_preuves_json(J, Rs) :- findall(R, ( member(P, J.satisfaction.preuves), get_dict(rang, P, R) ), Rs).
notations(Js, Ns) :- findall(N, ( member(J, Js), atom_string(N, J.notation) ), Ns).

sans_rang_preuve(P0, P) :- ( del_dict(rang, P0, _, P) -> true ; P = P0 ).
% la sortie privée des champs de rang
sans_rangs(J0, J) :-
    get_dict(satisfaction, J0, S0), get_dict(preuves, S0, Ps0), maplist(sans_rang_preuve, Ps0, Ps),
    put_dict(preuves, S0, Ps, S), put_dict(satisfaction, J0, S, J1),
    get_dict(usage, J1, U0), ( del_dict(rang, U0, _, U) -> true ; U = U0 ), put_dict(usage, J1, U, J).

prefixe_regle_5("règle 5 : rang 2, seules des preuves de second rang").
commence_par(S, P) :- once(sub_string(S, 0, _, _, P)).
contient(S, P) :- once(sub_string(S, _, _, _, P)).
mention_regle_2(R) :- ( contient(R, "règle 2") -> true ; contient(R, "appui_lexical_direct") -> true ; contient(R, "appui lexical") ).

% une erreur explicite : ni un succès, ni un échec, ni l'absence du prédicat ou une erreur d'instanciation / de type accidentelle
erreur_explicite(G) :-
    catch(( call(G) -> R = succes ; R = echec ), E, R = leve(E)),
    R = leve(E1),
    (   nonvar(E1), E1 = error(F, _)
    ->  \+ F = existence_error(_, _), F \== instantiation_error, \+ F = type_error(_, _)
    ;   true ).

% ------------------------------------------------------------------------------------------------------------------
% La référence 1.6 figée (B3)

empreinte_ref('6549af4631586e005fbce8a6b535a8a431248f8608df9504ffdb0cc75f3d167d').

% la copie figée appelle codage:famille_justifiee/1 (la famille de l'index), qui n'existe plus depuis la 1.9 : un adaptateur explicite la
% pose (familles_d_essai.pl) ; le fichier figé et son empreinte sont inchangés
charger_ref :-
    familles_d_essai:adaptateur_des_copies_figees,
    (   ref_chargee -> true
    ;   dossier_des_tests(D),
        absolute_file_name('references/sortie_noyau_1_6.pl.ref', F, [relative_to(D), access(read)]),
        crypto_file_hash(F, H, [algorithm(sha256), encoding(octet)]),
        ( empreinte_ref(H) -> true ; throw(error(reference_alteree(F, H), _)) ),
        read_file_to_string(F, T0, [encoding(utf8)]),
        module_socle(protocole, FP), module_socle(renforcement, FR), module_socle(alias_refutes, FA),
        remplacer(":- module(sortie_noyau,", ":- module(sortie_noyau_ref16,", T0, T1),
        format(string(LP), ":- use_module('~w').", [FP]), remplacer(":- use_module(protocole).", LP, T1, T2),
        format(string(LR), ":- use_module('~w', []).", [FR]), remplacer(":- use_module(renforcement, []).", LR, T2, T3),
        format(string(LA), ":- use_module('~w', []).", [FA]), remplacer(":- use_module(alias_refutes, []).", LA, T3, T4),
        tmp_file(sortie_noyau_ref16, Base), atom_concat(Base, '.pl', Tmp),
        setup_call_cleanup(open(Tmp, write, O, [encoding(utf8)]), write(O, T4), close(O)),
        load_files(Tmp, [encoding(utf8), silent(true), imports([])]),
        delete_file(Tmp), assertz(ref_chargee)
    ).
remplacer(Ancien, Nouveau, S0, S) :- atomic_list_concat(Parts, Ancien, S0), atomic_list_concat(Parts, Nouveau, S).

% ------------------------------------------------------------------------------------------------------------------
% La table des entrées (US § 3)

statuts_regle_3([etabli, conditionnel, etablissable, candidat]).
statuts_regle_4([rejete_par_le_verificateur, incomplet, suffisante_ecartee, contradictoire, non_certifie, suffisante_mal_formee]).
statuts(Ss) :- statuts_regle_3(A), statuts_regle_4(B), append(A, B, Ss).
compilations([compilee, partielle, non_prise_en_charge]).
classes([mot_egal_type, direct, inclusion, null]).
booleens([true, false]).

tuple(St, Ex, Co, Cl, Sa, Cs) :-
    statuts(Ss), member(St, Ss), booleens(B), member(Ex, B), member(Co, B), classes(Ks), member(Cl, Ks),
    member(Sa, B), compilations(Ls), member(Cs, Ls).

regle_2_vaudrait(St, Co, Cl, Cs) :- memberchk(St, [etabli, conditionnel]), Co == true, Cl == mot_egal_type, Cs == compilee.

% ce que la SPEC (B1, R1) impose pour un code de rang 2 non exploitable ; [] si conforme, sinon la liste des écarts.
% R1 : la règle 5 ne retire que les règles 1 et 2 ; le code passe aux règles 3 et 4 comme les autres : exploratoire s'il a une
% preuve acceptée (classe non nulle) et un statut de la règle 3, hors_usage sinon.
ecarts_rang_2(St, Co, Cl, Sa, Cs, Ecarts) :-
    (   catch(usage8(St, false, Co, Cl, Sa, Cs, 2, U), E, true)
    ->  (   nonvar(E)
        ->  ( Cl == null, E = error(F, _), nonvar(F), F \= existence_error(_, _), F \= type_error(_, _) -> Ecarts = [] ; Ecarts = [erreur(E)] )
        ;   findall(M, ecart_rang_2(St, Co, Cl, Sa, Cs, U, M), Ecarts) )
    ;   Ecarts = [echec] ).

attendue_rang_2(St, Cl, Classe) :-
    ( statuts_regle_3(S), memberchk(St, S), Cl \== null -> Classe = "exploratoire" ; Classe = "hors_usage" ).

ecart_rang_2(_, _, _, _, _, U, champs(Ks)) :-
    dict_pairs(U, _, Ps), pairs_keys(Ps, Ks0), msort(Ks0, Ks), Ks \== [appui_lexical, classe, nature, raison, rang].
ecart_rang_2(_, _, _, _, _, U, rang(R)) :- get_dict(rang, U, R), R \== 2.
ecart_rang_2(St, _, Cl, _, _, U, classe(attendue(A), observee(C))) :-
    attendue_rang_2(St, Cl, A), get_dict(classe, U, C), C \== A.
ecart_rang_2(_, _, Cl, _, _, U, appui_lexical(L)) :-
    get_dict(appui_lexical, U, L), ( Cl == null -> L \== null ; atom_string(Cl, S), L \== S ).
ecart_rang_2(_, _, _, _, _, U, nature(N)) :- get_dict(nature, U, N), N \== "presentation".
ecart_rang_2(St, _, Cl, _, _, U, raison_sans_prefixe(R)) :-
    attendue_rang_2(St, Cl, "exploratoire"), get_dict(raison, U, R), prefixe_regle_5(P), \+ commence_par(R, P).
% hors_usage : la règle 4 « comme les autres », raison comprise (celle de la référence 1.6 pour les mêmes entrées)
ecart_rang_2(St, Co, Cl, Sa, Cs, U, raison_de_la_regle_4(attendue(A), observee(R))) :-
    Cl \== null, attendue_rang_2(St, Cl, "hors_usage"), charger_ref,
    sortie_noyau_ref16:usage_d_un_code(St, false, Co, Cl, Sa, Cs, URef), A = URef.raison, get_dict(raison, U, R), R \== A.
ecart_rang_2(St, Co, Cl, _, Cs, U, mention_de_la_regle_2_absente(R)) :-
    regle_2_vaudrait(St, Co, Cl, Cs), get_dict(raison, U, R), prefixe_regle_5(P), string_concat(P, Suite, R),
    \+ mention_regle_2(Suite).
ecart_rang_2(St, Co, Cl, _, Cs, U, mention_de_la_regle_2_a_tort(R)) :-
    \+ regle_2_vaudrait(St, Co, Cl, Cs), get_dict(raison, U, R),
    ( contient(R, "règle 2") -> true ; contient(R, "appui_lexical_direct") ).

% ------------------------------------------------------------------------------------------------------------------
:- begin_tests(rangs_preuve).

% A1, positif : une hypothèse dont la provenance contient rel(R) de rang 2
test(une_hypothese_de_rang_2, [forall(member(R, [r2a, r2b]))]) :-
    hk(1, [rel(R)], H), preuve_fx(1, [H], P), rang_preuve(k_rg, P, Rang), assertion(Rang == 2).

test(hypothese_contestee_de_rang_2) :-
    hkc(1, [rel(r2a)], H), preuve_fx(1, [H], P), rang_preuve(k_rg, P, Rang), assertion(Rang == 2).

% « au moins une de ses hypothèses » : dans les deux ordres, au milieu d'hypothèses sans provenance
test(plusieurs_hypotheses_une_de_rang_2) :-
    hk(1, [rel(r1a)], A), hk(2, [rel(r2a)], B), hl(3, C),
    forall(permutation([A, B, C], Hs), ( preuve_fx(1, Hs, P), rang_preuve(k_rg, P, R), assertion(R == 2) )).

% Révision 5 (PIVOT_SENS_A_SENS § 3 bis) : TOUTES les relations citées, pas seulement la première ni une seule
% (attendu corrigé : avant, une relation de rang 2 citée suffisait)
test(plusieurs_rel_dans_une_provenance,
     [forall(member(L-Att, [[rel(r1a), rel(r2a)]-1, [rel(r2a), rel(r1a)]-1, [regle(x), rel(r1a), rel(r2b)]-1,
                            [individu(i), rel(r2a)]-2]))]) :-
    hk(1, L, H), preuve_fx(1, [H], P), rang_preuve(k_rg, P, R), assertion(R == Att).

% A1, négatif
test(aucune_relation_de_rang_2,
     [forall(member(L, [[], [rel(r1a)], [rel(r1a), rel(autre)], [regle(r2a)], [individu(r2a)], [postulat(r2a, x)], [r2a]]))]) :-
    hk(1, L, H), preuve_fx(1, [H], P), rang_preuve(k_rg, P, R), assertion(R == 1).

% hors du domaine de la SPEC (« R : l'identifiant atomique ») : jamais le rang 2 ; le rang 1 ou une erreur sont admis
test(un_rel_non_atomique_ne_donne_pas_le_rang_2) :-
    hk(1, [rel(rel(r2a))], H), preuve_fx(1, [H], P),
    catch(( rang_preuve(k_rg, P, R) -> Res = rang(R) ; Res = echec ), error(F, _), Res = leve(F)),
    assertion(( Res == rang(1) ; Res = leve(_) )).

test(rel_dans_les_jugements_de_la_provenance_ne_compte_pas) :-      % prov_k(L, _) : seule L
    hk(1, [rel(r1a)], [rel(r2a)], H), preuve_fx(1, [H], P), rang_preuve(k_rg, P, R), assertion(R == 1).

test(hypotheses_sans_provenance) :-
    hl(1, A), hl(2, B), preuve_fx(1, [A, B], P), rang_preuve(k_rg, P, R), assertion(R == 1).

% limites
test(preuve_sans_hypothese) :-
    preuve_fx(1, [], P), rang_preuve(k_rg, P, R), assertion(R == 1).

test(k_qui_publie_zero_relation) :-
    p_rang2(1, P), rang_preuve(k_vide, P, R), assertion(R == 1).

test(k_sans_rang_relation) :-                                       % prédicat absent : pas une erreur
    p_rang2(1, P), rang_preuve(k_absent, P, R), assertion(R == 1).

test(le_rang_vient_du_k_donne) :-                                   % aucun état global : deux K, deux réponses
    p_rang1(1, P1), p_rang2(2, P2),
    rang_preuve(k_autre, P1, A), rang_preuve(k_autre, P2, B), rang_preuve(k_rg, P1, C), rang_preuve(k_rg, P2, D),
    assertion([A, B, C, D] == [2, 1, 1, 2]).

% « les hypothèses sont celles de la preuve elle-même, pas celles du code »
test(le_rang_est_propre_a_chaque_preuve) :-
    p_rang1(1, P1), p_rang2(2, P2), preuve_fx(3, [], P3),
    json1(k_rg, c('rp_1', conditionnel, [P1-"accepte", P2-"accepte", P3-"accepte"], compilee), J),
    rangs_des_preuves_json(J, Rs), assertion(Rs == [1, 2, 1]).

test(une_preuve_rejetee_ou_non_verifiee_a_quand_meme_son_rang, [forall(member(V, ["rejete", "non_verifie", aucun]))]) :-
    p_rang1(1, P1), p_rang2(2, P2),
    json1(k_rg, c('rp_2', rejete_par_le_verificateur, [P1-V, P2-V], compilee), J),
    rangs_des_preuves_json(J, Rs), assertion(Rs == [1, 2]).

:- end_tests(rangs_preuve).

% ------------------------------------------------------------------------------------------------------------------
:- begin_tests(rangs_k).

test(publies) :- k_rangs_de(k_rg, V), assertion(V == "publies").
test(publies_meme_vide) :- k_rangs_de(k_vide, V), assertion(V == "publies").
test(absents) :- k_rangs_de(k_absent, V), assertion(V == "absents").

% « un K qui ne définit pas rang_relation/2 » : une définition dans user n'est pas une définition de K (précédent US § 1 sur
% alias/2 : « seul l'héritage de user ou de system est exclu »)
test(un_rang_relation_de_user_n_est_pas_celui_de_k,
     [ setup(assertz(user:rang_relation(r2a, 2))), cleanup(abolish(user:rang_relation/2)) ]) :-
    k_rangs_de(k_absent, V), p_rang2(1, P), rang_preuve(k_absent, P, R),
    assertion(V == "absents"), assertion(R == 1).

:- end_tests(rangs_k).

% ------------------------------------------------------------------------------------------------------------------
:- begin_tests(rangs_code).

test(table_de_a2,
     [forall(member(Rs-Att, [[]-1, [1]-1, [2]-2, [1, 2]-1, [2, 1]-1, [2, 2]-2, [2, 2, 2]-2, [1, 1]-1, [2, 2, 1, 2]-1]))]) :-
    rang_code(Rs, R), assertion(R == Att).

test(au_moins_une_acceptee_de_rang_1) :-
    p_rang2(1, P2), p_rang1(2, P1), p_rang2(3, P3),
    json1(k_rg, c('rc_1', conditionnel, [P2-"accepte", P1-"accepte", P3-"accepte"], compilee), J),
    rang_json(J, R), assertion(R == 1).

test(toutes_les_acceptees_de_rang_2, [forall(member(N, [1, 3]))]) :-
    numlist(1, N, Is), maplist([I, P-"accepte"]>>p_rang2(I, P), Is, PVs),
    json1(k_rg, c('rc_2', conditionnel, PVs, compilee), J), rang_json(J, R), assertion(R == 2).

test(une_rang_1_non_acceptee_est_ignoree,
     [forall(( member(V, ["rejete", "non_verifie", aucun]), member(St, [rejete_par_le_verificateur, incomplet, conditionnel]) ))]) :-
    p_rang1(1, P1), p_rang2(2, P2),
    json1(k_rg, c('rc_3', St, [P2-"accepte", P1-V], compilee), J), rang_json(J, R), assertion(R == 2).

test(une_rang_2_non_acceptee_est_ignoree, [forall(member(V, ["rejete", "non_verifie", aucun]))]) :-
    p_rang1(1, P1), p_rang2(2, P2),
    json1(k_rg, c('rc_4', rejete_par_le_verificateur, [P1-"accepte", P2-V], compilee), J), rang_json(J, R), assertion(R == 1).

% limite : « ou si le code n'a aucune preuve acceptée » → 1
test(aucune_preuve_acceptee, [forall(member(V, ["rejete", "non_verifie", aucun]))]) :-
    p_rang2(1, P2), p_rang2(2, Q2),
    json1(k_rg, c('rc_5', rejete_par_le_verificateur, [P2-V, Q2-V], compilee), J),
    rang_json(J, R), assertion(R == 1), assertion(J.usage.classe == "hors_usage").

test(aucune_preuve_du_tout, [forall(member(St, [non_certifie, suffisante_mal_formee]))]) :-
    json1(k_rg, c('rc_6', St, [], compilee), J), rang_json(J, R), assertion(R == 1).

% A3 : entier 1 ou 2 sur chaque code et chaque preuve ; appui_lexical des preuves inchangé
test(les_champs_sont_des_entiers, [forall(member(K, [k_rg, k_vide, k_absent]))]) :-
    p_rang1(1, P1), p_rang2(2, P2),
    json(K, [ c('rc_7', conditionnel, [P1-"accepte"], compilee), c('rc_8', conditionnel, [P2-"accepte"], compilee),
              c('rc_9', non_certifie, [], partielle) ], Js),
    forall(member(J, Js),
           ( assertion(( rang_json(J, R), integer(R), memberchk(R, [1, 2]) )),
             forall(member(P, J.satisfaction.preuves),
                    ( assertion(( get_dict(rang, P, Rp), integer(Rp), memberchk(Rp, [1, 2]) )),
                      assertion(P.appui_lexical == "mot_egal_type") )) )).

:- end_tests(rangs_code).

% ------------------------------------------------------------------------------------------------------------------
:- begin_tests(rangs_regle5).

% B3 : rang 1, les règles 1 à 4 inchangées, octet pour octet, raisons comprises (référence 1.6 figée)
test(rang_1_identique_a_la_1_6, [setup(charger_ref)]) :-
    findall(T-Att-Obs,
            ( tuple(St, Ex, Co, Cl, Sa, Cs), T = t(St, Ex, Co, Cl, Sa, Cs),
              sortie_noyau_ref16:usage_d_un_code(St, Ex, Co, Cl, Sa, Cs, URef), dict_pairs(URef, _, PsR),
              append(PsR, [rang-1], Ps0), msort(Ps0, Att),
              (   catch(usage8(St, Ex, Co, Cl, Sa, Cs, 1, U), E, true)
              ->  ( nonvar(E) -> Obs = erreur(E) ; dict_pairs(U, _, Obs0), msort(Obs0, Obs) )
              ;   Obs = echec ),
              Att \== Obs ),
            Ecarts),
    length(Ecarts, N), premiers(Ecarts, E5), assertion(N-E5 == 0-[]).

% B1 : rang 2, non exploitable, toute la table
test(rang_2_table_complete) :-
    findall(t(St, Co, Cl, Sa, Cs)-Es,
            ( tuple(St, false, Co, Cl, Sa, Cs), ecarts_rang_2(St, Co, Cl, Sa, Cs, Es), Es \== [] ),
            Ecarts),
    length(Ecarts, N), premiers(Ecarts, E5), assertion(N-E5 == 0-[]).

test(rang_2_exemple_etabli_compile_complet_mot_egal_type) :-        % là où la règle 2 aurait valu
    usage8(conditionnel, false, true, mot_egal_type, false, compilee, 2, U),
    prefixe_regle_5(P), assertion(U.classe == "exploratoire"), assertion(commence_par(U.raison, P)),
    assertion(( string_concat(P, Suite, U.raison), mention_regle_2(Suite) )).

% R1 : statut de la règle 4 avec une preuve acceptée : hors_usage (la règle 5 ne retire que les règles 1 et 2)
test(rang_2_statut_de_la_regle_4_reste_hors_usage, [forall(( statuts_regle_4(Ss), member(St, Ss) ))]) :-
    usage8(St, false, false, mot_egal_type, false, compilee, 2, U), assertion(U.classe == "hors_usage"), assertion(U.rang == 2).

test(rang_2_statut_de_la_regle_3_reste_exploratoire, [forall(( statuts_regle_3(Ss), member(St, Ss), member(Cs, [compilee, partielle, non_prise_en_charge]) ))]) :-
    usage8(St, false, true, direct, false, Cs, 2, U), assertion(U.classe == "exploratoire"), assertion(U.rang == 2).

% limite : la règle 2 ne vaut pas (appui direct) : pas de mention
test(rang_2_sans_mention_quand_la_regle_2_ne_vaut_pas) :-
    usage8(conditionnel, false, true, inclusion, false, compilee, 2, U),
    prefixe_regle_5(P), assertion(commence_par(U.raison, P)), assertion(\+ contient(U.raison, "règle 2")),
    assertion(\+ contient(U.raison, "appui_lexical_direct")).

% B2 : rang 2 et exploitable : erreur explicite, quel que soit le reste
test(rang_2_exploitable_est_une_erreur) :-
    findall(t(St, Co, Cl, Sa, Cs),
            ( tuple(St, true, Co, Cl, Sa, Cs), \+ erreur_explicite(usage8(St, true, Co, Cl, Sa, Cs, 2, _)) ),
            Ecarts),
    length(Ecarts, N), premiers(Ecarts, E5), assertion(N-E5 == 0-[]).

% B2, négatif : rang 1 exploitable reste certifie, sans erreur
test(rang_1_exploitable_reste_certifie) :-
    usage8(etabli, true, true, mot_egal_type, false, compilee, 1, U), assertion(U.classe == "certifie"), assertion(U.rang == 1).

test(rang_hors_domaine, [forall(member(R, [0, 3, -1, "2", '2', null, 2.0, deux]))]) :-       
    catch(( usage8(conditionnel, false, true, mot_egal_type, false, compilee, R, U) -> Res = ok(U) ; Res = echec ),
          E, Res = leve(E)),
    assertion(Res = leve(error(_, _))), assertion(\+ Res = leve(error(existence_error(_, _), _))).

test(rang_non_instancie_n_est_pas_lie) :-                                                    
    catch(( usage8(conditionnel, false, true, mot_egal_type, false, compilee, R, U) -> Res = ok(U) ; Res = echec ),
          E, Res = leve(E)),
    assertion(Res = leve(error(_, _))), assertion(\+ Res = leve(error(existence_error(_, _), _))), assertion(var(R)).

% US § 3, totalité : conservée au rang 2
test(statut_ou_compilation_inconnus_au_rang_2,
     [forall(member(St-Cs, [statut_inconnu-compilee, sans_suffisante-compilee, conditionnel-inconnue, etabli-compile]))]) :-
    assertion(erreur_explicite(usage8(St, false, true, mot_egal_type, false, Cs, 2, _))).

premiers(L, P) :- ( length(P, 5), append(P, _, L) -> true ; P = L ).

:- end_tests(rangs_regle5).

% ------------------------------------------------------------------------------------------------------------------
:- begin_tests(rangs_traduction).

test(rang_2_retrograde_un_appui_direct) :-
    p_rang2(1, P),
    C = c('rt_1', conditionnel, [P-"accepte"], compilee),
    json1(k_rg, C, J), json1(k_absent, C, J0),
    assertion(J0.usage.classe == "appui_lexical_direct"), assertion(J0.usage.rang == 1),
    assertion(J.usage.classe == "exploratoire"), assertion(J.usage.rang == 2),
    prefixe_regle_5(Pre), assertion(commence_par(J.usage.raison, Pre)).

% B5 : aucun statut, preuve, hypothèse, exploitabilité, qualification, raison ne change ; aucun code retiré
test(b5_seule_la_presentation_change,
     [forall(member(St-V, [conditionnel-"accepte", candidat-"accepte", etablissable-"accepte",
                           rejete_par_le_verificateur-"rejete", incomplet-"non_verifie"]))]) :-
    p_rang2(1, P),
    C = c('rt_2', St, [P-V], partielle),
    json1(k_rg, C, A), json1(k_absent, C, B),
    sans_rangs(A, SA), sans_rangs(B, SB),
    del_dict(usage, SA, UA, RA), del_dict(usage, SB, UB, RB),
    assertion(RA =@= RB), assertion(UA.appui_lexical == UB.appui_lexical), assertion(UA.nature == UB.nature).

% B3, de bout en bout : un code de rang 1 sort comme en 1.6, aux champs `rang` près
test(rang_1_de_bout_en_bout_identique_a_la_1_6,
     [ setup(charger_ref),
       forall(member(c(N, St, PVs0, Cs), [ c('rt_3', conditionnel, [r1-"accepte"], compilee),
                                           c('rt_4', conditionnel, [r1-"accepte", r2-"accepte"], partielle),
                                           c('rt_5', etabli, [nu-"accepte"], compilee),
                                           c('rt_6', candidat, [r1-"rejete"], non_prise_en_charge),
                                           c('rt_7', rejete_par_le_verificateur, [r2-"rejete"], compilee),
                                           c('rt_8', non_certifie, [], compilee) ])) ]) :-
    maplist([T-V, P-V]>>preuve_de_type(T, P), PVs0, PVs),
    Code = c(N, St, PVs, Cs),
    traduire(sortie_noyau_ref16, k_rg, [Code], [Ref]),
    json1(k_rg, Code, J), assertion(J.usage.rang == 1),
    sans_rangs(J, SJ), assertion(SJ =@= Ref).

preuve_de_type(r1, P) :- p_rang1(1, P).
preuve_de_type(r2, P) :- p_rang2(2, P).
preuve_de_type(nu, P) :- preuve_fx(3, [], P).

test(un_code_certifie_reste_certifie_avec_un_k_a_rangs) :-           % B2, négatif : sans hypothèse, rang 1
    preuve_fx(1, [], P),
    json1(k_rg, c('rt_9', etabli, [P-"accepte"], compilee), J),
    assertion(J.usage.classe == "certifie"), assertion(J.usage.rang == 1), assertion(J.exploitabilite.exploitable == true).

:- end_tests(rangs_traduction).

:- begin_tests(rangs_traduction_r1).

test(de_bout_en_bout_rejete_avec_une_acceptee_de_rang_2) :-
    p_rang2(1, A), p_rang2(2, B),
    json1(k_rg, c('ra_1', rejete_par_le_verificateur, [A-"accepte", B-"rejete"], compilee), J),
    assertion(J.usage.rang == 2), assertion(J.usage.classe == "hors_usage").

% Révision 5 (§ 3 bis) : un fait porté par une relation de rang 1 ET une de rang 2 est de rang 1
% (attendu corrigé : R1 demandait le rang 2)
test(provenance_fusionnee_au_plus_prudent) :-
    hk(1, [rel(r1a), individu(i), rel(r2a)], H), preuve_fx(1, [H], P),
    json1(k_rg, c('ra_2', conditionnel, [P-"accepte"], compilee), J),
    % au rang 1, les règles 1 à 4 s'appliquent : règle 2 (conditionnel, complet, compilé, appui mot_egal_type)
    assertion(J.usage.rang == 1), assertion(J.usage.classe == "appui_lexical_direct").

:- end_tests(rangs_traduction_r1).

% ------------------------------------------------------------------------------------------------------------------
:- begin_tests(rangs_ordre).

code_de_rang(N, 1, c(N, conditionnel, [P-"accepte"], compilee)) :- p_rang1(1, P).
code_de_rang(N, 2, c(N, conditionnel, [P-"accepte"], compilee)) :- p_rang2(2, P).

ordre_observe(Spec, K, Ns) :-
    maplist([N-R, C]>>code_de_rang(N, R, C), Spec, Cs), json(K, Cs, Js), notations(Js, Ns).

% notations en ordre décroissant ou mêlé : un tri par notation se verrait
test(rang_1_avant_rang_2_ordre_relatif_garde) :-
    ordre_observe(['z9'-2, 'y8'-1, 'm5'-2, 'b2'-1, 'x7'-2, 'a1'-1], k_rg, Ns),
    assertion(Ns == ['y8', 'b2', 'a1', 'z9', 'm5', 'x7']).

test(limites_sans_changement,
     [forall(member(Spec, [[], ['a1'-2], ['c3'-1, 'b2'-1, 'a1'-1], ['c3'-2, 'a1'-2, 'b2'-2], ['b'-1, 'a'-2]]))]) :-
    ordre_observe(Spec, k_rg, Ns), pairs_keys(Spec, Att), assertion(Ns == Att).

test(sans_rangs_publies_ordre_actuel, [forall(member(K, [k_absent, k_vide]))]) :-
    ordre_observe(['z9'-2, 'y8'-1, 'm5'-2, 'a1'-1], K, Ns), assertion(Ns == ['z9', 'y8', 'm5', 'a1']).

test(aucun_code_retire_ni_ajoute) :-
    ordre_observe(['d'-2, 'c'-1, 'b'-2, 'a'-1], k_rg, Ns), msort(Ns, S), assertion(S == [a, b, c, d]).

:- end_tests(rangs_ordre).

% ------------------------------------------------------------------------------------------------------------------
% Les documents, écrits à la main d'après INTEGRATION_NOYAU § 3, US § 4 et SPEC C1, C2

fx_t1t2([ _{code: "modalite", disponible: false, detail: "non fournie"},
          _{code: "alternative", disponible: false, detail: "non fournie"},
          _{code: "portee", disponible: false, detail: "non fournie"},
          _{code: "ambigu", disponible: false, detail: "non fournie"} ]).

fx_preuve(Hs, Certifiee, Verif,
          _{ referents: _{x: "e_1"}, belnap: "V", derivation: _{positive: true, negative: false},
             certification: _{positive: Certifiee, negative: false}, verificateur: Verif, hypotheses: Hs,
             terme: "chose_decrite(e_1)", appui_lexical: "mot_egal_type" }).

% code_16(+Notation, +Sorte, -Code) : un code 1.6 cohérent. Sortes : certifie, appui_direct, exploratoire, sans_acceptee,
% sous_connaissance (conditionnel sous une hypothèse de connaissance, compilé, mot_egal_type, classé exploratoire)
% rejete_avec_acceptee : un code rejeté a une preuve non acceptée (règle 1.x) et, ici, une acceptée
code_16(N, rejete_avec_acceptee, C) :- !,
    code_16(N, rejete_base, C0), get_dict(satisfaction, C0, S0), get_dict(preuves, S0, [P]),
    put_dict(_{verificateur: "rejete", certification: _{positive: false, negative: false}}, P, Q),
    put_dict(preuves, S0, [P, Q], S), put_dict(satisfaction, C0, S, C).
code_16(N, Sorte, C) :-
    fx_t1t2(T),
    H_lect = _{nature: "lecture_sens", contenu: "sens_suppose(o,w,t)"},
    H_conn = _{nature: "connaissance_non_attestee", contenu: "connaissance(inclus(a,b))", fait: "inclus(a,b)",
               provenance: "prov_k([rel(r2a)],[])", conditions: "conditions(fr,p)"},
    Req = _{code: "hypothese_requise", disponible: true, detail: _{hypotheses: ["h"]}},
    (   Sorte == certifie
    ->  St = "etabli", Hs = [], Ex = true, FJ = true, P = [true, "accepte"], Cl = "certifie", AL = "mot_egal_type", RNE = [], NA = []
    ;   Sorte == appui_direct
    ->  St = "conditionnel", Hs = [H_lect], Ex = false, FJ = false, P = [false, "accepte"], Cl = "appui_lexical_direct",
        AL = "mot_egal_type", RNE = [Req|T], NA = []
    ;   Sorte == exploratoire
    ->  St = "etablissable", Hs = [], Ex = false, FJ = false, P = [true, "accepte"], Cl = "exploratoire", AL = "mot_egal_type",
        RNE = T, NA = []
    ;   Sorte == rejete_base
    ->  St = "rejete_par_le_verificateur", Hs = [], Ex = false, FJ = false, P = [false, "accepte"], Cl = "hors_usage",
        AL = "mot_egal_type", RNE = T, NA = []
    ;   Sorte == sans_acceptee
    ->  St = "candidat", Hs = [], Ex = false, FJ = false, P = [false, "non_verifie"], Cl = "hors_usage", AL = null, RNE = T, NA = []
    ;   Sorte == sous_connaissance
    ->  St = "conditionnel", Hs = [H_conn], Ex = false, FJ = false, P = [false, "accepte"], Cl = "exploratoire",
        AL = "mot_egal_type", RNE = [Req|T], NA = ["inclus(a,b)"]
    ),
    P = [Certif, Verif], fx_preuve(Hs, Certif, Verif, Pr),
    C = _{ notation: N,
           satisfaction: _{statut: St, preuves: [Pr], necessaire: true, necessaire_etat: "calculee"},
           compilation: _{statut: "compilee", raisons: []},
           qualification: _{k: "k-04", famille_justifiee: FJ, connaissances_non_attestees: NA, connaissances_contestees: [],
                            postulats: []},
           exploitabilite: _{exploitable: Ex, raison: "raison d'essai"},
           hypotheses: Hs, complet: true, complet_diagnostic: true,
           raisons_non_etablissement: RNE,
           usage: _{classe: Cl, appui_lexical: AL, raison: "règle du § 3", nature: "presentation"} }.

% code_17(+Notation, +Sorte, +Rang, -Code) : le même avec usage.rang et preuve.rang
code_17(N, Sorte, Rang, C) :-
    code_16(N, Sorte, C0), poser_rang_code(Rang, C0, C1), get_dict(satisfaction, C1, S1), get_dict(preuves, S1, Ps),
    findall(Rang, member(_, Ps), Rs), poser_rangs_preuves(Rs, C1, C).
poser_rang_code(R, C0, C) :- get_dict(usage, C0, U0), put_dict(rang, U0, R, U), put_dict(usage, C0, U, C).
poser_rangs_preuves(Rs, C0, C) :-
    get_dict(satisfaction, C0, S0), get_dict(preuves, S0, Ps0),
    maplist([P0, R, P]>>put_dict(rang, P0, R, P), Ps0, Rs, Ps),
    put_dict(preuves, S0, Ps, S), put_dict(satisfaction, C0, S, C).
% plusieurs preuves à partir de la première : Verdict-Rang
avec_preuves(VRs, C0, C) :-
    get_dict(satisfaction, C0, S0), get_dict(preuves, S0, [P0|_]),
    maplist(variante_de_preuve(P0), VRs, Ps),
    put_dict(preuves, S0, Ps, S), put_dict(satisfaction, C0, S, C).
variante_de_preuve(P0, V-R, P) :-
    put_dict(_{verificateur: V, rang: R}, P0, P1),
    ( V == "accepte" -> P = P1 ; put_dict(certification, P1, _{positive: false, negative: false}, P) ).

versions_16(V) :-
    atom_codes(Z, "0000000000000000000000000000000000000000000000000000000000000000"), atom_concat('sha256:', Z, E0),
    atom_string(E0, E),
    V = _{ moteur: "1.1.0", noyau: "0.4", regles: "sha256:ab", base: "iconclass x", k: "k-04", analyseur: "udpipe 1.4",
           reglages: _{refonte: false, genre_par_defaut: "inconnu", surete: [], budget: 300000, delai_ms: 30000, garde_ms: 65000,
                       delai_doux: "noyau"},
           k_mode: _{mode: "attestees_seules", options: [], usage: "normal"}, langues: _{texte: "fr", requete: "fr"},
           marqueurs_recit: _{version: 1, empreinte: E} }.

document_de(V, Versions, Codes,
    _{ protocole: V, document: "d1", raisonneur: "noyau-0.4", qualification: "noyau 0.4, non qualifié pour la production ; aucune famille justifiée",
       versions: Versions, complet: true, codes: Codes, ecartes: [], diagnostic: null,
       couts_ms: _{lecture: 1, compilation: 1, indexation: 1, raisonnement: 1, verification: 1},
       interruption: null, erreur: null, complet_diagnostic: true, interruption_diagnostique: null,
       lecture: _{genre: "description", ancrage: "par_construction", strict: false, marqueurs_sans_portee: 0} }).

doc16(Codes, D) :- versions_16(V), document_de("1.6", V, Codes, D).
doc17(Codes, D) :- doc17("publies", Codes, D).
doc17(KR, Codes, D) :- versions_16(V0), put_dict(k_rangs, V0, KR, V), document_de("1.7", V, Codes, D).

erreurs(D, Es) :- valider_sortie(D, Es).
sous_chemin(Es, Prefixe) :- member(erreur(Ch, _), Es), format(atom(A), "~w", [Ch]), sub_atom(A, 0, _, _, Prefixe), !.
accepte(D) :- erreurs(D, Es), assertion(Es == []).
refuse(D, Prefixe) :- erreurs(D, Es), assertion(Es \== []), assertion(sous_chemin(Es, Prefixe)).

% au manifeste, versions.langues porte des listes (les langues du lot)
manifeste_de(P, Versions0,
    _{ protocole: P, raisonneur: "noyau-0.4", versions: Versions, entree: "x.jsonl", documents: 0, erreurs: 0, incomplets: 0,
       lignes_vides: 0, codes: _{}, duree_s: 1,
       couts_ms: _{chargement: 1, lecture: null, compilation: null, indexation: null, raisonnement: null, verification: null},
       sha256_sortie: "ab", codes_appui_lexical_direct_sans_appui_lexical: 0, codes_omis_par_usage: _{},
       incomplets_diagnostiques: 0, documents_sans_description: 0,
       documents_par_ancrage: _{requis: 0, par_construction: 0} }) :-
    put_dict(langues, Versions0, _{texte: ["fr"], requete: ["fr"]}, Versions).

avec_versions_rangs(R, D0, D) :- get_dict(versions, D0, V0), put_dict(rangs, V0, R, V), put_dict(versions, D0, V, D).
% F5 : versions.rangs.necessaires_interrompues_rang_2 est obligatoire dans un document fusionné
fusionne(D0, D) :- fusionne_avec(0, D0, D).
fusionne_avec(N2, D0, D) :-
    avec_versions_rangs(_{passe_1: "k-passe-1", passe_2: "k-passe-2", necessaires_interrompues_rang_2: N2}, D0, D1),
    accorder_second_rang(D1, D).
% protocole 1.8 (M2) : un document fusionné accorde second_rang à versions.rangs ; les versions antérieures n'ont pas ce champ
accorder_second_rang(D0, D) :-
    (   get_dict(protocole, D0, "1.8"), get_dict(versions, D0, V), get_dict(rangs, V, R)
    ->  ( get_dict(passe_2, R, null) -> S = "non_calcule" ; S = "calcule" ), changer_version(second_rang, S, D0, D)
    ;   D = D0 ).
% protocole 1.8 (M2) : une passe 1 qui montre un rang 2 n'est conforme que si elle se dit « passage_unique » (la sortie d'un K marqué
% présentée comme passe 1) ; le contrôle F1 de la fusion la refuse toujours pour ce qu'elle montre
montrant_un_rang_2(D0, D) :- changer_version(second_rang, "passage_unique", D0, D).

% un code de rang 2 sans aucune preuve acceptée : non vérifiée, rejetée, ou aucune preuve
sans_acceptee_de_rang_2(non_verifiee, C) :- code_17("1A", sans_acceptee, 2, C).
sans_acceptee_de_rang_2(rejetees, C) :- code_17("1A", sans_acceptee, 2, C0), avec_preuves(["rejete"-2, "rejete"-1], C0, C).
sans_acceptee_de_rang_2(aucune_preuve, C) :- code_sans_preuve("1A", 2, C).

code_sans_preuve(N, Rang, C) :-
    code_17(N, sans_acceptee, Rang, C0), get_dict(satisfaction, C0, S0),
    put_dict(_{preuves: [], statut: "non_certifie"}, S0, S), put_dict(satisfaction, C0, S, C).

:- begin_tests(rangs_validateur).

test(la_commande_ecrit_la_1_11) :- version_protocole(V), assertion(V == "1.11").
test(versions_acceptees) :-
    versions_protocole(Vs), assertion(Vs == ["1.0", "1.1", "1.2", "1.3", "1.4", "1.5", "1.6", "1.7", "1.8", "1.9", "1.10", "1.11"]).

% témoin : la forme 1.6 des mêmes codes (sans rang) est toujours acceptée
test(temoin_1_6_sans_rang,
     [forall(member(S, [certifie, appui_direct, exploratoire, sans_acceptee, sous_connaissance]))]) :-
    code_16("1A", S, C), doc16([C], D), accepte(D).

test(conforme_rang_1, [forall(member(S, [certifie, appui_direct, exploratoire, sans_acceptee, sous_connaissance]))]) :-
    code_17("1A", S, 1, C), doc17([C], D), accepte(D).

test(conforme_rang_2) :- code_17("1A", sous_connaissance, 2, C), doc17([C], D), accepte(D).

test(conforme_melange_et_sans_code, [forall(member(KR, ["publies", "absents"]))]) :-
    code_17("1A", certifie, 1, A), code_17("2B", sans_acceptee, 1, B), code_17("3C", sous_connaissance, 2, C),
    doc17(KR, [A, B, C], D), accepte(D), doc17(KR, [], D0), accepte(D0).

test(usage_rang_absent,
     [forall(member(S, [certifie, appui_direct, sans_acceptee, sous_connaissance]))]) :-
    code_17("1A", S, 1, C0), get_dict(usage, C0, U0), del_dict(rang, U0, _, U), put_dict(usage, C0, U, C),
    doc17([C], D), refuse(D, 'codes/1/').

test(usage_rang_hors_domaine, [forall(member(R, [0, 3, "1", "2", null, 1.0, true]))]) :-
    code_17("1A", exploratoire, 1, C0), poser_rang_code(R, C0, C), doc17([C], D), refuse(D, 'codes/1/').

test(preuve_rang_absent) :-                                                    % A3, S7
    code_17("1A", exploratoire, 1, C0), code_16("1A", exploratoire, C1), get_dict(satisfaction, C1, S),
    put_dict(satisfaction, C0, S, C), doc17([C], D), refuse(D, 'codes/1/').

test(preuve_rang_hors_domaine, [forall(member(R, [0, 3, "1", null]))]) :-
    code_17("1A", exploratoire, 1, C0), avec_preuves(["accepte"-1, "accepte"-R], C0, C), doc17([C], D), refuse(D, 'codes/1/').

test(rang_2_en_appui_lexical_direct) :-
    code_17("1A", appui_direct, 2, C), doc17([C], D), refuse(D, 'codes/1/').

test(rang_2_certifie) :-
    code_17("1A", certifie, 2, C), doc17([C], D), refuse(D, 'codes/1/').

% C1 (R1) : rang 2 => classe exploratoire ou hors_usage. Avec une preuve acceptée de rang 2 et un statut de la règle 4 :
test(rang_2_hors_usage_avec_preuve_acceptee) :-
    code_17("1A", rejete_avec_acceptee, 2, C), doc17([C], D), accepte(D), fusionne(D, F), accepte(F).

% R2, hors fusion : A2 vaut (« ou si le code n'a aucune preuve acceptée » : rang 1) ; un rang 2 sans preuve acceptée n'est donc
% admis QUE dans un document fusionné (versions.rangs présent)
test(rang_2_sans_acceptee_refuse_hors_fusion, [forall(sans_acceptee_de_rang_2(_, C))]) :-
    doc17([C], D), refuse(D, 'codes/1/').

test(rang_2_sans_acceptee_accepte_dans_une_fusion, [forall(sans_acceptee_de_rang_2(_, C))]) :-
    doc17([C], D), fusionne(D, F), accepte(F).

test(fusion_rang_2_sans_acceptee_n_est_que_hors_usage, [forall(member(Cl, ["exploratoire", "appui_lexical_direct", "certifie"]))]) :-
    code_17("1A", sans_acceptee, 2, C0), get_dict(usage, C0, U0), put_dict(classe, U0, Cl, U), put_dict(usage, C0, U, C),
    doc17([C], D), fusionne(D, F), refuse(F, 'codes/1/').

% les règles de C1 valent dans une fusion comme hors d'elle
test(fusion_rang_2_refuse_les_classes_des_regles_1_et_2, [forall(member(S, [certifie, appui_direct]))]) :-
    code_17("1A", S, 2, C), doc17([C], D), fusionne(D, F), refuse(F, 'codes/1/').

test(fusion_rang_2_avec_une_acceptee_de_rang_1) :-
    code_17("1A", sous_connaissance, 2, C0), avec_preuves(["accepte"-2, "accepte"-1], C0, C), doc17([C], D),
    fusionne(D, F), refuse(F, 'codes/1/').

% E3, F5 : versions.rangs = {passe_1: empreinte de K, passe_2: empreinte de K | null, necessaires_interrompues_rang_2}
test(versions_rangs_conforme, [forall(member(P2, ["k-b", null]))]) :-
    code_17("1A", exploratoire, 1, C), doc17([C], D),
    avec_versions_rangs(_{passe_1: "k-a", passe_2: P2, necessaires_interrompues_rang_2: 0}, D, F), accepte(F).

test(versions_rangs_mal_forme,
     [forall(member(R0, [ _{passe_1: null, passe_2: "b"}, _{passe_1: "a"}, _{passe_2: "b"}, _{passe_1: 1, passe_2: null},
                          _{passe_1: "a", passe_2: 2}, _{passe_1: "a", passe_2: "b", passe_3: "c"}, "a", null, [] ]))]) :-
    % chaque forme fautive porte par ailleurs le champ de F5 : un seul défaut par cas
    ( is_dict(R0) -> put_dict(necessaires_interrompues_rang_2, R0, 0, R) ; R = R0 ),
    code_17("1A", exploratoire, 1, C), doc17([C], D), avec_versions_rangs(R, D, F), refuse(F, 'versions').

test(rang_2_avec_une_acceptee_de_rang_1, [forall(member(VRs, [["accepte"-2, "accepte"-1], ["accepte"-1]]))]) :-
    code_17("1A", sous_connaissance, 2, C0), avec_preuves(VRs, C0, C), doc17([C], D), refuse(D, 'codes/1/').

test(rang_2_avec_une_rang_1_non_acceptee_est_conforme, [forall(member(V, ["rejete", "non_verifie"]))]) :-
    code_17("1A", sous_connaissance, 2, C0), avec_preuves(["accepte"-2, V-1], C0, C), doc17([C], D), accepte(D).

test(rang_1_avec_seules_des_acceptees_de_rang_2,
     [forall(member(VRs, [["accepte"-2], ["accepte"-2, "accepte"-2], ["rejete"-1, "accepte"-2]]))]) :-
    code_17("1A", sous_connaissance, 1, C0), avec_preuves(VRs, C0, C), doc17([C], D), refuse(D, 'codes/1/').

test(rang_1_sans_acceptee_avec_preuves_de_rang_2) :-                           % limite de C1
    code_17("1A", sans_acceptee, 1, C0), avec_preuves(["non_verifie"-2, "rejete"-2], C0, C), doc17([C], D), accepte(D).

test(rang_1_mixte_est_conforme) :-
    code_17("1A", sous_connaissance, 1, C0), avec_preuves(["accepte"-2, "accepte"-1], C0, C), doc17([C], D), accepte(D).

test(le_code_fautif_est_le_deuxieme) :-
    code_17("1A", exploratoire, 1, A), code_17("2B", appui_direct, 2, B), doc17([A, B], D),
    erreurs(D, Es), assertion(sous_chemin(Es, 'codes/2/')), assertion(\+ sous_chemin(Es, 'codes/1/')).

% C2
test(k_rangs_absent_en_1_7) :-
    code_17("1A", exploratoire, 1, C), versions_16(V), document_de("1.7", V, [C], D), refuse(D, 'versions').

test(k_rangs_hors_vocabulaire, [forall(member(KR, ["inconnu", "", null, true, "Publies"]))]) :-
    code_17("1A", exploratoire, 1, C), doc17(KR, [C], D), refuse(D, 'versions').

% « règles 1.0 à 1.6 inchangées » : schéma fermé, les champs nouveaux sont hors de la forme avant la 1.7
test(document_1_6_avec_usage_rang_refuse) :-
    code_16("1A", exploratoire, C0), poser_rang_code(1, C0, C), doc16([C], D), refuse(D, 'codes/1/').
test(document_1_6_avec_preuve_rang_refuse) :-
    code_16("1A", exploratoire, C0), poser_rangs_preuves([1], C0, C), doc16([C], D), refuse(D, 'codes/1/').
test(document_1_6_avec_versions_rangs_refuse) :-
    code_16("1A", exploratoire, C), doc16([C], D), fusionne(D, F), refuse(F, 'versions').
test(document_1_6_avec_k_rangs_refuse) :-
    code_16("1A", exploratoire, C), versions_16(V0), put_dict(k_rangs, V0, "publies", V), document_de("1.6", V, [C], D),
    refuse(D, 'versions').

% la 1.6 reste en vigueur dans la 1.7 : ses règles de cohérence valent aussi
test(regle_1_6_conservee_en_1_7) :-
    code_17("1A", appui_direct, 1, C0), put_dict(compilation, C0, _{statut: "partielle", raisons: ["d"]}, C),
    doc17([C], D), refuse(D, 'codes/1/').

test(manifeste_1_6_temoin) :- versions_16(V), manifeste_de("1.6", V, M), valider_manifeste(M, Es), assertion(Es == []).
% la SPEC ne dit pas si versions.k_rangs va au manifeste : l'une des deux formes est acceptée
test(manifeste_1_7) :-
    versions_16(V0), put_dict(k_rangs, V0, "publies", V1),
    manifeste_de("1.7", V0, M0), manifeste_de("1.7", V1, M1), valider_manifeste(M0, E0), valider_manifeste(M1, E1),
    assertion(( E0 == [] ; E1 == [] )).

:- end_tests(rangs_validateur).

% ------------------------------------------------------------------------------------------------------------------
% La fusion (R1 : E1 à E3 ; R2). Des sorties JSONL jouettes, écrites à la main d'après la spécification.

% deux passes : même moteur, mêmes base et réglages ; K différent (version)
% F1 (R3) : les deux passes ont k_rangs "publies" (le K de la passe 1 définit rang_relation/2, sans relation de rang 2 visible)
% Révision 6 (G1 a) : versions.k contient « empreinte(<hex>) », l'empreinte_k du manifeste de la passe
% Révision 7 (G5) : versions.k est la version de K recalculée du manifeste (k_nomme, mode, usage, empreinte_k)
k_de_passe(1, "k_essai ; noyau 0.4 ; specification 0.3 ; mode(attestees_seules) ; perimetre(p) ; usage(normal) ; empreinte(11)").
k_de_passe(2, "k_essai ; noyau 0.4 ; specification 0.3 ; mode(attestees_seules) ; perimetre(p) ; usage(normal) ; empreinte(22)").
% protocole 1.8 (Révision 9, M3) : la passe 1 est « non_calcule » (K en cache), la passe 2 « passage_unique » (K marqué)
second_rang_de_passe(1, "non_calcule").
second_rang_de_passe(2, "passage_unique").
versions_de_passe(P, V) :-
    versions_16(V0), k_de_passe(P, K), second_rang_de_passe(P, S), V = V0.put(_{k: K, k_rangs: "publies", second_rang: S}).

% la version de la passe P telle que l'outil la reçoit (étiquette remplacée par l'empreinte du manifeste jouet)
k_scellee(P, S) :-
    etiquette_de_passe(P, E), empreinte_jouet(P, E, H),
    format(string(S), "k_essai ; noyau 0.4 ; specification 0.3 ; mode(attestees_seules) ; perimetre(p) ; usage(normal) ; empreinte(~w)", [H]).
etiquette_de_passe(1, "11").
etiquette_de_passe(2, "22").

doc_de_passe(P, Id, Codes, D) :- versions_de_passe(P, V), document_de("1.8", V, Codes, D0), put_dict(document, D0, Id, D).

% les sortes de code d'une passe : p1(N, Sorte) est de rang 1 ; p2(N, Sorte, R) porte usage.rang et preuve.rang R
c1(N, S, C) :- code_17(N, S, 1, C).
c2(N, S, C) :- code_17(N, S, 2, C).
% un code de la passe 2 sans preuve acceptée : en passage unique, rang 1 (A2), hors_usage
c2_nu(N, C) :- code_17(N, sans_acceptee, 1, C).

interrompu(D0, D) :- put_dict(_{complet: false, ecartes: null, interruption: _{cause: "delai", phase: "satisfaction"}}, D0, D).
en_erreur(D0, D) :-
    del_dict(lecture, D0, _, D1),                       % une ligne en erreur n'a pas de lecture (règle 1.x)
    put_dict(_{complet: false, complet_diagnostic: false, codes: [], ecartes: null,
               erreur: _{code: "delai_depasse", champ: null, message: "délai dépassé"}}, D1, D).
necessaire_interrompue(C0, C) :-
    get_dict(satisfaction, C0, S0), put_dict(_{necessaire: null, necessaire_etat: "interrompue"}, S0, S),
    put_dict(_{satisfaction: S, complet_diagnostic: false}, C0, C1), C = C1.put(complet_diagnostic, false).
avec_complet_diagnostic(C0, C) :- ( get_dict(complet_diagnostic, C0, _) -> C = C0 ; put_dict(complet_diagnostic, C0, true, C) ).

% en 1.3 et suivantes, chaque code porte complet_diagnostic : on l'ajoute s'il manque
completer(D0, D) :-
    get_dict(codes, D0, Cs0), maplist(avec_complet_diagnostic, Cs0, Cs), put_dict(codes, D0, Cs, D).

ecrire_jsonl(F, Ds) :-
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]),
                       forall(member(D, Ds), ( json_write_dict(O, D, [width(0)]), nl(O) )), close(O)).
lire_jsonl(F, Ds) :-
    read_file_to_string(F, T, [encoding(utf8)]),
    split_string(T, "\n", "", L0), exclude(==(""), L0, L),
    maplist([S, D]>>atom_json_dict(S, D, []), L, Ds).

avec_dossier(Dossier, Goal) :-
    setup_call_cleanup(( tmp_file(fusion_rangs, Dossier), make_directory(Dossier) ), Goal,
                       delete_directory_and_contents(Dossier)).

lancer_outil(Args, Code, Err) :-
    racine_testee(R), atom_concat(R, '/outils/sortie/fusion_rangs.pl', Outil),
    ( exists_file(Outil) -> true ; throw(error(existence_error(code_teste, Outil), _)) ),
    current_prolog_flag(executable, Swipl),
    process_create(Swipl, [Outil|Args], [stdin(null), stdout(null), stderr(pipe(S)), process(Pid), environment(['LANG'='C.UTF-8'])]),
    call_cleanup(( set_stream(S, encoding(utf8)), read_string(S, _, Err) ), close(S)),
    process_wait(Pid, Statut), ( Statut = exit(Code) -> true ; Code = Statut ).

% fusion(+Docs1, +Docs2OuAucune, -Resultat) : ok(DocsFusionnes, Rapport, Lus1) | refus(Code, Erreur, SortiePresente)
fusion(Ds1, Ds2, Res) :-
    avec_dossier(Dos, fusion_dans(Dos, Ds1, Ds2, Res)).
fusion_dans(Dos, Ds1, Ds2, Res) :-
    directory_file_path(Dos, 's1.jsonl', F1), directory_file_path(Dos, 's2.jsonl', F2),
    directory_file_path(Dos, 'f.jsonl', F), directory_file_path(Dos, 'r.json', R),
    ( Ds1 = [Premiere|_], empreinte_de_ligne(Premiere, E1) -> true ; E1 = aucune ),
    maplist(sceller_ligne(1, E1), Ds1, S1), ecrire_jsonl(F1, S1), k_conforme(Dos, 1, Ds1, K1),
    (   Ds2 == aucune -> A2 = []
    ;   maplist(sceller_ligne(2, E1), Ds2, S2), ecrire_jsonl(F2, S2), k_conforme(Dos, 2, Ds2, K2),
        A2 = ['--passe2', F2, '--k2', K2] ),
    append([['--passe1', F1, '--k1', K1], A2, ['--sortie', F, '--rapport', R]], Args),
    lancer_outil(Args, Code, Err),
    (   Code == 0
    ->  lire_jsonl(F, Fs), read_file_to_string(R, TR, [encoding(utf8)]), atom_json_dict(TR, Rap, []),
        lire_jsonl(F1, L1s), Res = ok(Fs, Rap, L1s)
    ;   ( exists_file(F) -> Presente = true ; Presente = false ), Res = refus(Code, Err, Presente) ).

% Révision 6 (G1) : les manifestes jouets. Le manifeste conforme de la passe P, distingué des autres par une étiquette.
% Révision 8 : cohérent comme un vrai manifeste (empreinte_k en dernier, empreinte des termes qui précèdent) ; l'étiquette
% est portée par comptes/2 (entier), que G4 ne compare pas.
manifeste_conforme(P, Etiquette, T) :-
    term_hash(Etiquette, E), rang_2_de_passe(P, R2),
    sceller([ version_specification('0.3'), mode(attestees_seules), usage(normal),
              k_nomme(k_essai, [], [], [], p, attestees_seules),
              regle_pivot_dbnary(pivot_sens_a_sens_0_2), pivot_rang_2(R2), comptes(etiquette, E) ], T).
sceller(T0, T) :- exclude(est_empreinte_k, T0, Corps), empreinte_terme(Corps, H), append(Corps, [empreinte_k(H)], T).
est_empreinte_k(empreinte_k(_)).
empreinte_de(T, S) :- once(member(empreinte_k(H), T)), atom_string(H, S).
rang_2_de_passe(1, cache).
rang_2_de_passe(2, visible_marque).

ecrire_manifeste(K, Termes) :-
    make_directory(K), directory_file_path(K, 'manifeste.pl', F),
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]),
                       forall(member(T, Termes), format(O, "~q.~n", [T])), close(O)).

% Les lignes d'essai écrivent une étiquette (« empreinte(11) », « empreinte(aa) ») ; au moment de lancer l'outil, elle est
% remplacée par l'empreinte d'un manifeste jouet cohérent. Une étiquette égale à celle de la première ligne de la passe 1
% désigne le même K, même écrite en passe 2. Une empreinte déjà remplacée (sortie relue) est reconnue.
:- dynamic etiquette_connue/3.                                          % Empreinte, Passe, Etiquette
manifeste_de_l_etiquette(P, E, T) :- ( etiquette_connue(E, P0, E0) -> true ; P0 = P, E0 = E ), manifeste_conforme(P0, E0, T).
empreinte_jouet(P, E, H) :-
    manifeste_conforme(P, E, T), empreinte_de(T, H),
    ( etiquette_connue(H, _, _) -> true ; assertz(etiquette_connue(H, P, E)) ).

sceller_ligne(P, E1, D0, D) :-
    (   empreinte_de_ligne(D0, E), \+ etiquette_connue(E, _, _)
    ->  ( E == E1 -> Q = 1 ; Q = P ), empreinte_jouet(Q, E, H), get_dict(versions, D0, V), get_dict(k, V, S0),
        format(string(A), "empreinte(~w)", [E]), format(string(B), "empreinte(~w)", [H]),
        once(sub_string(S0, Av, L, Ap, A)), string_length(A, L), sub_string(S0, 0, Av, _, Debut),
        sub_string(S0, _, Ap, 0, Fin), atomics_to_string([Debut, B, Fin], S), changer_version(k, S, D0, D)
    ;   D = D0 ).

% le dossier K conforme d'une passe : le manifeste de l'étiquette de sa première ligne (une ligne qui en diffère reste fautive)
k_conforme(Dos, P, [D|_], K) :-
    empreinte_de_ligne(D, E), manifeste_de_l_etiquette(P, E, Termes),
    atom_concat(k, P, Nom), directory_file_path(Dos, Nom, K), ecrire_manifeste(K, Termes).
empreinte_de_ligne(D, H) :-
    get_dict(versions, D, V), get_dict(k, V, S),
    once(sub_string(S, B, L, _, "empreinte(")), Debut is B + L, sub_string(S, Debut, _, 0, Reste),
    split_string(Reste, ")", "", [H|_]).

fusion_ok(Ds1, Ds2, Fs, Rap) :-
    fusion(Ds1, Ds2, Res),
    (   Res = ok(Fs, Rap, _) -> true
    ;   format(user_error, "fusion refusée : ~q~n", [Res]), assertion(Res = ok(_, _, _)), fail ).

% un refus ne vaut que si chaque ligne d'entrée est conforme : sinon il viendrait du jeu d'essai, pas du contrôle visé ;
% et s'il porte le nom de l'erreur visée (Attendu : un terme qui doit subsumer celui que l'outil écrit)
refus_nomme(Ds1, Ds2, Attendu) :-
    maplist(doc_conforme, Ds1), ( Ds2 == aucune -> true ; maplist(doc_conforme, Ds2) ),
    fusion(Ds1, Ds2, Res),
    assertion(Res = refus(1, _, false)),
    ( Res = refus(_, Err, _) -> erreur_attendue(Attendu, Err) ; true ).

erreur_de_fusion(Err, E) :-
    once(sub_string(Err, B, L, _, "fusion_rangs : ")), D is B + L, sub_string(Err, D, _, 0, R),
    split_string(R, "\n", "", [Ligne|_]), term_string(E, Ligne).
erreur_attendue(Attendu, Err) :-
    (   erreur_de_fusion(Err, E), subsumes_term(Attendu, E) -> true
    ;   format(user_error, "erreur attendue : ~q~nobservée : ~w~n", [Attendu, Err]),
        assertion(erreur_de_nom_attendu) ).
erreur_de_nom_attendu :- fail.
erreur_attendue_parmi(Attendus, Err) :-
    (   erreur_de_fusion(Err, E), member(A, Attendus), subsumes_term(A, E) -> true
    ;   format(user_error, "erreur attendue parmi ~q~nobservée : ~w~n", [Attendus, Err]), assertion(erreur_de_nom_attendu) ).

notations_de(D, Ns) :- maplist([C, N]>>get_dict(notation, C, N), D.codes, Ns).
rangs_de_doc(D, Rs) :- get_dict(codes, D, Cs), maplist(notation_rang, Cs, Rs).
notation_rang(C, N-R) :- get_dict(notation, C, N), get_dict(usage, C, U), get_dict(rang, U, R).
code_de(D, N, C) :- member(C, D.codes), C.notation == N, !.
doc_conforme(D) :- valider_sortie(D, Es), assertion(Es == []).
ids_sans_rang_2(Rap, Ids) :-
    maplist([E, I]>>( is_dict(E) -> get_dict(document, E, I) ; I = E ), Rap.documents_sans_rang_2, Ids0), msort(Ids0, Ids).

base_1(Id, D) :- c1("1A", appui_direct, A), c1("2B", sans_acceptee, B), doc_de_passe(1, Id, [A, B], D0), completer(D0, D).
% passe 2 : 1A présent aussi (autre classe : ignoré), 3C nouveau, 4D nouveau ; 2B absent de la passe 2
base_2(Id, D) :-
    c2("1A", sous_connaissance, A), c2("3C", sous_connaissance, C), c2("4D", rejete_avec_acceptee, E),
    doc_de_passe(2, Id, [C, A, E], D0), completer(D0, D).

:- begin_tests(rangs_fusion).

% témoin : les sorties jouettes des deux passes sont conformes au validateur 1.7
test(temoin_passes_conformes) :-
    base_1("d1", A), base_2("d1", B), doc_conforme(A), doc_conforme(B),
    interrompu(A, I), doc_conforme(I), en_erreur(A, E), doc_conforme(E).

% E3, positif : rang 1 = les codes de la passe 1, tels quels ; rang 2 = ceux de la passe 2 absents de la passe 1, ensuite
test(rang_1_est_la_passe_1_rang_2_la_difference) :-
    base_1("d1", A), base_2("d1", B), fusion([A], [B], Res), assertion(Res = ok(_, _, _)),
    Res = ok([F], Rap, [L1]),
    rangs_de_doc(F, Rs), assertion(Rs == ["1A"-1, "2B"-1, "3C"-2, "4D"-2]),
    length(Premiers, 2), append(Premiers, Seconds, F.codes), assertion(Premiers =@= L1.codes),
    atom_json_dict_de(B, B1),
    forall(member(S, Seconds), assertion(( code_de(B1, S.notation, S2), S2 =@= S ))),
    assertion(Rap.codes_rang_1 == 2), assertion(Rap.codes_rang_2 == 2),
    assertion(Rap.codes_rang_2_sans_preuve_acceptee == 0), assertion(Rap.documents_sans_rang_2 == []),
    doc_conforme(F).

% E1, E2 : sans passe 2, tous de rang 1, passe_2 null
test(sans_passe_2) :-
    base_1("d1", A), fusion([A], aucune, Res), assertion(Res = ok(_, _, _)), Res = ok([F], Rap, [L1]),
    assertion(F.codes =@= L1.codes),
    k_scellee(1, K1), assertion(F.versions.rangs.passe_1 == K1), assertion(F.versions.rangs.passe_2 == null),
    assertion(Rap.codes_rang_2 == 0), doc_conforme(F).

% E3 : versions.rangs = les empreintes des deux K ; les autres champs sont ceux de la passe 1 (R2)
test(les_champs_du_document_sont_ceux_de_la_passe_1) :-
    base_1("d1", A0), base_2("d1", B0),
    put_dict(_{diagnostic: _{sans_suffisante: ["3C"], preuves_avant_interruption: []}}, A0, A),
    put_dict(_{diagnostic: _{sans_suffisante: ["9Z"], preuves_avant_interruption: []},
               couts_ms: _{lecture: 7, compilation: 7, indexation: 7, raisonnement: 7, verification: 7}}, B0, B),
    fusion([A], [B], Res), assertion(Res = ok(_, _, _)), Res = ok([F], _, [L1]),
    k_scellee(1, K1), k_scellee(2, K2),
    assertion(F.versions.rangs.passe_1 == K1),
    assertion(F.versions.rangs.passe_2 == K2),
    % protocole 1.8 (M3) : avec une passe 2, la fusion écrit second_rang « calcule » ; les autres versions restent celles de la passe 1
    assertion(F.versions.second_rang == "calcule"), assertion(L1.versions.second_rang == "non_calcule"),
    del_dict(rangs, F.versions, _, Va), del_dict(second_rang, Va, _, V), del_dict(second_rang, L1.versions, _, V1),
    assertion(V =@= V1),
    del_dict(versions, F, _, F1), del_dict(codes, F1, _, F2),
    del_dict(versions, L1, _, M1), del_dict(codes, M1, _, M2),
    assertion(F2 =@= M2), doc_conforme(F).

% limite : la passe 2 n'apporte rien (mêmes notations, ou aucun code)
test(passe_2_sans_code_nouveau, [forall(member(Ns, [["1A", "2B"], ["2B"], []]))]) :-
    base_1("d1", A), maplist([N, C]>>c2(N, sous_connaissance, C), Ns, Cs), doc_de_passe(2, "d1", Cs, B0), completer(B0, B),
    fusion([A], [B], Res), assertion(Res = ok(_, _, _)), Res = ok([F], Rap, [L1]),
    assertion(F.codes =@= L1.codes), k_scellee(2, K2), assertion(F.versions.rangs.passe_2 == K2),
    assertion(Rap.codes_rang_2 == 0), assertion(Rap.documents_sans_rang_2 == []), doc_conforme(F).

test(passe_1_sans_code) :-
    doc_de_passe(1, "d1", [], A), base_2("d1", B), c2("1A", sous_connaissance, _),
    fusion_ok([A], [B], [F], Rap),
    rangs_de_doc(F, Rs), assertion(Rs == ["3C"-2, "1A"-2, "4D"-2]), assertion(Rap.codes_rang_1 == 0),
    assertion(Rap.codes_rang_2 == 3), doc_conforme(F).

% « pour chaque document » : la différence se prend dans le même document, apparié par son identifiant
test(par_document, [forall(member(Ordre, [meme, inverse]))]) :-
    c1("1A", appui_direct, A1), c1("2B", appui_direct, B1),
    c2("1A", sous_connaissance, A2), c2("2B", sous_connaissance, B2), c2("3C", sous_connaissance, C2),
    maplist([Id-Cs-P, D]>>( doc_de_passe(P, Id, Cs, D0), completer(D0, D) ),
            ["d1"-[A1]-1, "d2"-[B1]-1, "d1"-[A2, B2]-2, "d2"-[A2, B2, C2]-2], [P1, P2, Q1, Q2]),
    ( Ordre == meme -> Passe2 = [Q1, Q2] ; Passe2 = [Q2, Q1] ),
    fusion_ok([P1, P2], Passe2, [F1, F2], Rap),
    assertion([F1.document, F2.document] == ["d1", "d2"]),
    rangs_de_doc(F1, R1), rangs_de_doc(F2, R2),
    assertion(R1 == ["1A"-1, "2B"-2]), assertion(R2 == ["2B"-1, "1A"-2, "3C"-2]),
    assertion(Rap.codes_rang_1 == 2), assertion(Rap.codes_rang_2 == 3), doc_conforme(F1), doc_conforme(F2).

test(un_certifie_de_la_passe_1_reste_certifie) :-
    c1("1A", certifie, C), doc_de_passe(1, "d1", [C], A0), completer(A0, A), base_2("d1", B),
    fusion_ok([A], [B], [F], _), code_de(F, "1A", J), assertion(J.usage.classe == "certifie"), assertion(J.usage.rang == 1),
    doc_conforme(F).

% R2 : le rang est celui de la passe : un code sans preuve acceptée de la passe 2 (A2 y donne 1) est de rang 2 et hors_usage
test(sans_preuve_acceptee_de_la_passe_2_en_rang_2_hors_usage) :-
    base_1("d1", A), c2_nu("5E", N1), code_sans_preuve("6F", 1, N2), c2("3C", sous_connaissance, C),
    c2_nu("2B", DejaLa),
    doc_de_passe(2, "d1", [N1, C, N2, DejaLa], B0), completer(B0, B), doc_conforme(B),
    fusion_ok([A], [B], [F], Rap),
    rangs_de_doc(F, Rs), assertion(Rs == ["1A"-1, "2B"-1, "5E"-2, "3C"-2, "6F"-2]),
    forall(member(N, ["5E", "6F"]), ( code_de(F, N, J), assertion(J.usage.classe == "hors_usage") )),
    % compté à part
    assertion(Rap.codes_rang_2_sans_preuve_acceptee == 2), assertion(memberchk(Rap.codes_rang_2, [1, 3])),
    assertion(Rap.codes_rang_1 == 2), doc_conforme(F).

% sans_suffisante et la différence : la notation est prise en rang 2 même si la passe 1 la dit sans suffisante (limite écrite)
% (couvert par les_champs_du_document_sont_ceux_de_la_passe_1)

% E3, le contrôle : un code de rang 2 par la fusion, avec une preuve acceptée, doit avoir usage.rang = 2 dans la passe 2
test(controle_e3_un_code_nouveau_de_rang_1_arrete, [forall(member(S, [sous_connaissance, appui_direct, rejete_avec_acceptee]))]) :-
    base_1("d1", A), code_17("7G", S, 1, C), doc_de_passe(2, "d1", [C], B0), completer(B0, B), doc_conforme(B),
    refus_nomme([A], [B], code_absent_de_la_passe_1_sans_usage_rang_2("d1", "7G", _)).

test(controle_e3_au_deuxieme_document) :-
    base_1("d1", A1), base_1("d2", A2), base_2("d1", B1), c1("7G", appui_direct, C), doc_de_passe(2, "d2", [C], B0),
    completer(B0, B2), refus_nomme([A1, A2], [B1, B2], code_absent_de_la_passe_1_sans_usage_rang_2("d2", "7G", _)).

% négatif : un code de rang 1 de la passe 2 qui est déjà dans la passe 1 est ignoré, pas contrôlé
test(code_de_rang_1_de_la_passe_2_deja_en_passe_1_ignore) :-
    base_1("d1", A), c1("1A", exploratoire, C), doc_de_passe(2, "d1", [C], B0), completer(B0, B),
    fusion_ok([A], [B], [F], _), fusion_ok([A], aucune, [G], _), assertion(F.codes =@= G.codes).

% E1 : « tous ses codes sont de rang 1 » : une passe 1 qui porte un rang 2 n'en est pas une
test(passe_1_avec_un_code_de_rang_2) :-
    c2("1A", sous_connaissance, C), doc_de_passe(1, "d1", [C], A0), completer(A0, A1), montrant_un_rang_2(A1, A),
    base_2("d1", B), doc_conforme(A),
    refus_nomme([A], [B], passe_1_avec_code_de_rang_2("d1", "1A")),
    refus_nomme([A], aucune, passe_1_avec_code_de_rang_2("d1", "1A")).

% « un document interrompu ou en erreur dans l'une des passes est fusionné sans rang 2 et listé »
test(document_interrompu_ou_en_erreur_sans_rang_2,
     [forall(member(Passe-Etat, [1-interrompu, 2-interrompu, 1-en_erreur, 2-en_erreur]))]) :-
    base_1("d1", A1), base_1("d2", A2), base_2("d1", B1), base_2("d2", B2),
    ( Passe == 1 -> call(Etat, A1, A), Ds1 = [A, A2], Ds2 = [B1, B2] ; call(Etat, B1, B), Ds1 = [A1, A2], Ds2 = [B, B2] ),
    fusion(Ds1, Ds2, Res), assertion(Res = ok(_, _, _)), Res = ok([F1, F2], Rap, [L1, _]),
    assertion(F1.codes =@= L1.codes), assertion(F1.complet == L1.complet), assertion(F1.erreur =@= L1.erreur),
    notations_de(F2, N2), assertion(N2 == ["1A", "2B", "3C", "4D"]),
    ids_sans_rang_2(Rap, Ids), assertion(Ids == ["d1"]),
    assertion(Rap.codes_rang_2 == 2), doc_conforme(F1), doc_conforme(F2).

% limite : interrompu dans les deux passes : un seul document listé, sans rang 2
test(document_interrompu_dans_les_deux_passes) :-
    base_1("d1", A0), base_2("d1", B0), interrompu(A0, A), interrompu(B0, B),
    fusion([A], [B], Res), assertion(Res = ok(_, _, _)), Res = ok([F], Rap, [L1]),
    assertion(F.codes =@= L1.codes), ids_sans_rang_2(Rap, Ids), assertion(Ids == ["d1"]), doc_conforme(F).

% limite : une nécessaire interrompue n'est pas une interruption (1.3 : diagnostique) : le rang 2 est ajouté, et le document
% fusionné reste conforme au validateur
test(necessaire_interrompue_n_est_pas_une_interruption) :-
    base_1("d1", A), c2("3C", sous_connaissance, C0), necessaire_interrompue(C0, C),
    doc_de_passe(2, "d1", [C], B0),
    put_dict(_{complet_diagnostic: false, interruption_diagnostique: _{cause: "delai", necessaires_interrompues: 1}}, B0, B),
    doc_conforme(B),
    fusion_ok([A], [B], [F], Rap),
    notations_de(F, Ns), assertion(Ns == ["1A", "2B", "3C"]), assertion(Rap.documents_sans_rang_2 == []),
    assertion(F.complet == true), assertion(F.complet_diagnostic == false), doc_conforme(F).

% « même commit, même base, même corpus, mêmes réglages, hors K : sinon arrêt »
test(reglages_differents_arret,
     [forall(member(Chemin-Valeur,
                    [ moteur-"1.2.0", noyau-"0.5", regles-"sha256:cd", base-"iconclass y", analyseur-"udpipe 1.5",
                      reglages/budget-1000, reglages/delai_ms-10000, reglages/genre_par_defaut-"description",
                      reglages/surete-["x"], reglages/refonte-true,
                      marqueurs_recit/version-2, preference-_{politique: "historique", version: 1, index: null} ]))]) :-
    base_1("d1", A), base_2("d1", B0), changer_version(Chemin, Valeur, B0, B),
    ( Chemin = Champ/_ -> true ; Champ = Chemin ),
    refus_nomme([A], [B], passes_incompatibles(passe_2, "d1", Champ, _, _)).

% ... au deuxième document aussi
test(reglages_differents_au_deuxieme_document) :-
    base_1("d1", A1), base_1("d2", A2), base_2("d1", B1), base_2("d2", B0), changer_version(base, "iconclass y", B0, B2),
    refus_nomme([A1, A2], [B1, B2], passes_incompatibles(passe_2, "d2", base, _, _)).

test(corpus_different_arret, [forall(member(Cas, [manque, en_trop, autre_id]))]) :-
    base_1("d1", A1), base_1("d2", A2), base_2("d1", B1), base_2("d2", B2), base_2("d3", B3),
    (   Cas == manque -> Ds2 = [B1], Seuls1 = ["d2"], Seuls2 = []
    ;   Cas == en_trop -> Ds2 = [B1, B2, B3], Seuls1 = [], Seuls2 = ["d3"]
    ;   Ds2 = [B1, B3], Seuls1 = ["d2"], Seuls2 = ["d3"] ),
    refus_nomme([A1, A2], Ds2, corpus_different(seulement_passe_1(Seuls1), seulement_passe_2(Seuls2), _)).

test(meme_identifiant_autre_langue_ou_genre_arret, [forall(member(Cas, [langue, genre]))]) :-
    base_1("d1", A), base_2("d1", B0),
    (   Cas == langue -> changer_version(langues, _{texte: "en", requete: "en"}, B0, B)
    ;   get_dict(lecture, B0, L0), put_dict(genre, L0, "inconnu", L), put_dict(lecture, B0, L, B) ),
    ( Cas == langue -> Champ = langues ; Champ = lecture_genre ),
    refus_nomme([A], [B], document_different("d1", Champ, _, _)).

test(passe_d_un_protocole_anterieur_arret) :-
    base_1("d1", A), code_16("3C", exploratoire, C), doc16([C], B0), avec_k("22", B0, B), refus_nomme([A], [B], ligne_hors_protocole_1_8_du_noyau(passe_2, 1)).

test(ligne_illisible_arret) :-
    base_1("d1", A),
    avec_dossier(Dos, illisible(Dos, A, Code, Err, Presente)),
    assertion(Code \== 0), assertion(Presente == false), erreur_attendue(ligne_illisible(passe_2, 1), Err).

test(erreur_d_usage) :-
    lancer_outil(['--sortie', '/tmp/rangs_jamais_ecrit.jsonl'], Code, Err), assertion(Code == 2), assertion(contient(Err, "usage : ")).

:- end_tests(rangs_fusion).

illisible(Dos, A, Code, Err, Presente) :-
    directory_file_path(Dos, 's1.jsonl', F1), directory_file_path(Dos, 's2.jsonl', F2),
    directory_file_path(Dos, 'f.jsonl', F), directory_file_path(Dos, 'r.json', R),
    empreinte_de_ligne(A, E1), sceller_ligne(1, E1, A, S), ecrire_jsonl(F1, [S]),
    setup_call_cleanup(open(F2, write, O, [encoding(utf8)]), format(O, "{pas du json~n", []), close(O)),
    k_conforme(Dos, 1, [A], K1), manifeste_conforme(2, "22", T2), directory_file_path(Dos, k2, K2), ecrire_manifeste(K2, T2),
    lancer_outil(['--passe1', F1, '--k1', K1, '--passe2', F2, '--k2', K2, '--sortie', F, '--rapport', R], Code, Err),
    ( exists_file(F) -> Presente = true ; Presente = false ).

atom_json_dict_de(D0, D) :-
    with_output_to(string(S), ( current_output(O), json_write_dict(O, D0, [width(0)]) )), atom_json_dict(S, D, []).

changer_version(K/Sk, V, D0, D) :- !,
    get_dict(versions, D0, Vs0), get_dict(K, Vs0, X0),
    ( Sk == delai_ms -> G is 2 * V + 5000, put_dict(_{delai_ms: V, garde_ms: G}, X0, X) ; put_dict(Sk, X0, V, X) ),
    put_dict(K, Vs0, X, Vs), put_dict(versions, D0, Vs, D).
changer_version(K, V, D0, D) :- get_dict(versions, D0, Vs0), put_dict(K, Vs0, V, Vs), put_dict(versions, D0, Vs, D).

% ------------------------------------------------------------------------------------------------------------------
% La fusion sur des sorties tirées au hasard : l'attendu est écrit d'après E3 et R2
:- begin_tests(rangs_fusion_generative).

test(fusion_suit_e3_et_r2) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N0), N is max(60, N0 // 5),
    numlist(1, N, Is), maplist(paire_de_documents, Is, Ds1, Ds2, Attendus),
    random_permutation(Ds2, Melange),
    fusion_ok(Ds1, Melange, Fs, Rap),
    length(Fs, NF), assertion(NF == N),
    maplist(verifier_fusion(G), Is, Fs, Attendus),
    aggregate_all(sum(X), member(att(_, X, _, _, _), Attendus), T1),
    aggregate_all(sum(Y), member(att(_, _, Y, _, _), Attendus), T2),
    aggregate_all(sum(Z), member(att(_, _, _, Z, _), Attendus), TN),
    findall(Id, member(att(_, _, _, _, sans(Id)), Attendus), Sans0), msort(Sans0, Sans),
    assertion(Rap.codes_rang_1 == T1), assertion(Rap.codes_rang_2_sans_preuve_acceptee == TN),
    T2sans is T2 - TN, assertion(memberchk(Rap.codes_rang_2, [T2, T2sans])),
    ids_sans_rang_2(Rap, Ids), assertion(Ids == Sans),
    forall(member(F, Fs), doc_conforme(F)).

:- end_tests(rangs_fusion_generative).

pool(["1A", "2B", "3C", "4D", "5E", "6F", "7G"]).

sous_ensemble_melange(L) :-
    pool(P), include([_]>>maybe(0.5), P, S), random_permutation(S, L).

code_de_passe_1(N, C) :- un_de([appui_direct, exploratoire, sous_connaissance, sans_acceptee, rejete_avec_acceptee], S), c1(N, S, C).
% passe 2 : un code absent de la passe 1 et qui a une preuve acceptée y est de rang 2 (E3) ; sans preuve acceptée, rang 1 (A2) ;
% un code déjà en passe 1 peut être n'importe quoi
code_de_passe_2(Ns1, N, C) :-
    (   memberchk(N, Ns1) -> code_de_passe_1(N, C0), ( maybe(0.5) -> C = C0 ; c2(N, sous_connaissance, C) )
    ;   un_de([nouveau, nouveau, nu], T),
        ( T == nu -> ( maybe(0.5) -> c2_nu(N, C) ; code_sans_preuve(N, 1, C) )
        ; un_de([sous_connaissance, exploratoire, rejete_avec_acceptee], S), c2(N, S, C) ) ).

paire_de_documents(I, D1, D2, att(Rangs, N1, N2, NS, Sans)) :-
    format(string(Id), "doc~w", [I]),
    sous_ensemble_melange(Ns1), sous_ensemble_melange(Ns2),
    maplist(code_de_passe_1, Ns1, C1), maplist(code_de_passe_2(Ns1), Ns2, C2),
    doc_de_passe(1, Id, C1, A0), completer(A0, A), doc_de_passe(2, Id, C2, B0), completer(B0, B),
    random_between(1, 10, E),
    (   E =:= 1 -> ( maybe(0.5) -> interrompu(A, D1), D2 = B ; D1 = A, interrompu(B, D2) )
    ;   E =:= 2 -> ( maybe(0.5) -> en_erreur(A, D1), D2 = B ; D1 = A, en_erreur(B, D2) )
    ;   D1 = A, D2 = B ),
    findall(N-1, ( member(C, D1.codes), N = C.notation ), R1),
    (   E =< 2 -> R2 = [], Sans = sans(Id), NS = 0
    ;   findall(N-2, ( member(N, Ns2), \+ memberchk(N, Ns1) ), R2), Sans = aucun,
        aggregate_all(count, ( member(C, C2), N = C.notation, \+ memberchk(N, Ns1), \+ code_avec_acceptee(C) ), NS) ),
    append(R1, R2, Rangs), length(R1, N1), length(R2, N2).

code_avec_acceptee(C) :- member(P, C.satisfaction.preuves), P.verificateur == "accepte", !.

verifier_fusion(G, I, F, att(Rangs, _, _, _, _)) :-
    rangs_de_doc(F, Obs),
    ( Obs == Rangs -> true ; echec_du_cas(G, I, fusion(attendu(Rangs), observe(Obs))) ),
    forall(( member(C, F.codes), C.usage.rang == 2, \+ code_avec_acceptee(C) ),
           ( C.usage.classe == "hors_usage" -> true ; echec_du_cas(G, I, rang_2_sans_preuve_pas_hors_usage(C.notation)) )).

% ------------------------------------------------------------------------------------------------------------------
% Révisions 3 et 4, F5 et réserve R5. Chaque refus est apparié à un témoin accepté qui n'en diffère que par le défaut visé.

% la forme réelle de versions.k : deux K d'une même configuration ne diffèrent que par l'empreinte
version_k(E, S) :-
    format(string(S), "k_essai ; noyau 0.4 ; specification 0.3 ; mode(attestees_seules) ; perimetre(p) ; usage(normal) ; empreinte(~w)", [E]).
avec_k(E, D0, D) :- version_k(E, S), changer_version(k, S, D0, D).

% passes d'un seul document, et de deux
passe1(D) :- base_1("d1", D).
passe2(D) :- base_2("d1", D).
deux_passes1([A, B]) :- base_1("d1", A), base_1("d2", B).
deux_passes2([A, B]) :- base_2("d1", A), base_2("d2", B).

acceptee(Ds1, Ds2) :- maplist(doc_conforme, Ds1), ( Ds2 == aucune -> true ; maplist(doc_conforme, Ds2) ), fusion_ok(Ds1, Ds2, _, _).

% une passe 1 dont le code 1A porte les preuves VRs (Verdict-Rang), rang du code 1
passe1_avec_preuves(Id, Sorte, VRs, D) :-
    code_17("1A", Sorte, 1, C0), avec_preuves(VRs, C0, C), doc_de_passe(1, Id, [C], D0), completer(D0, D1),
    ( memberchk(_-2, VRs) -> montrant_un_rang_2(D1, D) ; D = D1 ).
% une passe 1 interrompue avec des preuves d'avant interruption de rangs Rs (INTEGRATION_NOYAU : diagnostic par code)
passe1_avant_interruption(Id, Rs, D) :-
    base_1(Id, D0), interrompu(D0, D1),
    code_17("9Z", sous_connaissance, 1, C), get_dict(satisfaction, C, S), get_dict(preuves, S, [P0|_]),
    maplist({P0}/[R, P]>>put_dict(rang, P0, R, P), Rs, Ps),
    put_dict(diagnostic, D1, _{sans_suffisante: null, preuves_avant_interruption:
        [ _{notation: "9Z", mention: "calcul incomplet : d'autres solutions, peut-être sans hypothèse, n'ont pas été cherchées",
            preuves: Ps} ]}, D2),
    ( memberchk(2, Rs) -> montrant_un_rang_2(D2, D) ; D = D2 ).

:- begin_tests(rangs_f1).

test(rangs_publies_dans_les_deux_passes_accepte) :- passe1(A), passe2(B), acceptee([A], [B]), acceptee([A], aucune).

test(rangs_non_publies_arret, [forall(member(Passe-AvecSeconde, [1-oui, 2-oui, 1-non]))]) :-
    passe1(A0), passe2(B0),
    ( Passe == 1 -> changer_version(k_rangs, "absents", A0, A), B = B0 ; A = A0, changer_version(k_rangs, "absents", B0, B) ),
    ( AvecSeconde == oui -> Ds2 = [B] ; Ds2 = aucune ),
    ( Passe == 1 -> P = passe_1 ; P = passe_2 ),
    refus_nomme([A], Ds2, rangs_non_publies(P, "absents")).

% limite : un seul document sur deux, le second, ne publie pas les rangs
test(rangs_non_publies_au_deuxieme_document_arret, [forall(member(Passe, [1, 2]))]) :-
    deux_passes1([A1, A2]), deux_passes2([B1, B2]),
    % un k_rangs différent d'un document à l'autre est nommé « plusieurs K dans la passe », et cite les deux valeurs
    Deux = [k(_, _, "absents"), k(_, _, "publies")],
    (   Passe == 1 -> changer_version(k_rangs, "absents", A2, A2x),
        refus_nomme([A1, A2x], [B1, B2], plusieurs_k_dans_une_passe(passe_1, Deux)),
        refus_nomme([A1, A2x], aucune, plusieurs_k_dans_une_passe(passe_1, Deux))
    ;   changer_version(k_rangs, "absents", B2, B2x),
        refus_nomme([A1, A2], [B1, B2x], plusieurs_k_dans_une_passe(passe_2, Deux)) ).

test(deux_k_d_empreintes_differentes_accepte) :-
    passe1(A0), passe2(B0), avec_k("aa", A0, A), avec_k("bb", B0, B), acceptee([A], [B]).

% Les deux tests suivants donnent aux deux passes la même versions.k. Le refus obtenu vient de G5 : les lignes de la passe 2 ne
% sont pas du K de --k2. Ils n'atteignent pas le contrôle meme_k_dans_les_deux_passes de la fusion. Celui-ci est une défense
% redondante, inaccessible tant que tiennent G5 (versions.k de chaque ligne = version recalculée sur le manifeste de sa passe)
% et G1 (empreinte_k recalculée sur le manifeste ; pivot_rang_2 différent d'une passe à l'autre, donc deux empreintes).
test(lignes_de_passe_2_portant_le_k_de_passe_1_arret) :-
    passe1(A0), passe2(B0), avec_k("aa", A0, A), avec_k("aa", B0, B),
    refus_nomme([A], [B], version_de_k_differente_du_manifeste(passe_2, "d1", _, _, _)).

% limite : le même K, la passe 2 n'apportant aucun code : arrêt quand même
test(meme_k_sans_code_nouveau_arret) :-
    passe1(A0), avec_k("aa", A0, A), doc_de_passe(2, "d1", [], B0), avec_k("aa", B0, B),
    refus_nomme([A], [B], version_de_k_differente_du_manifeste(passe_2, "d1", _, _, _)).

% A1-A2 en passe 1 : positif (tout de rang 1), négatif et limites (une seule preuve de rang 2, acceptée ou non : F1, R4)
test(preuves_toutes_de_rang_1_acceptees_ou_non_accepte) :-
    passe1_avec_preuves("d1", sous_connaissance, ["accepte"-1, "rejete"-1, "non_verifie"-1], A), passe2(B),
    acceptee([A], [B]), acceptee([A], aucune).

test(une_preuve_de_rang_2_en_passe_1_arret,
     [forall(member(Sorte-VRs, [ sous_connaissance-["accepte"-1, "accepte"-2],
                                 sous_connaissance-["accepte"-1, "rejete"-2],
                                 sous_connaissance-["accepte"-1, "non_verifie"-2],
                                 sous_connaissance-["accepte"-1, "accepte"-1, "non_verifie"-2],
                                 sans_acceptee-["non_verifie"-2],
                                 sans_acceptee-["rejete"-1, "rejete"-2] ]))]) :-
    passe1_avec_preuves("d1", Sorte, VRs, A), passe2(B), E = passe_1_avec_preuve_de_rang_2("d1", "1A"),
    refus_nomme([A], [B], E), refus_nomme([A], aucune, E).

test(preuve_de_rang_2_au_deuxieme_document_arret) :-
    passe1(A1), passe1_avec_preuves("d2", sous_connaissance, ["accepte"-1, "rejete"-2], A2), deux_passes2(B),
    refus_nomme([A1, A2], B, passe_1_avec_preuve_de_rang_2("d2", "1A")).

test(preuves_avant_interruption_de_rang_1_accepte) :-
    passe1_avant_interruption("d1", [1, 1], A), passe2(B),
    maplist(doc_conforme, [A, B]), fusion_ok([A], [B], [F], Rap),
    notations_de(F, Ns), assertion(Ns == ["1A", "2B"]), ids_sans_rang_2(Rap, Ids), assertion(Ids == ["d1"]),
    acceptee([A], aucune).

test(preuve_de_rang_2_avant_interruption_arret, [forall(member(Rs, [[2], [1, 2], [2, 1]]))]) :-
    passe1_avant_interruption("d1", Rs, A), passe2(B), E = passe_1_avec_preuve_de_rang_2("d1", "9Z"),
    refus_nomme([A], [B], E), refus_nomme([A], aucune, E).

% F1 vise la passe 1 : en passe 2, les preuves de rang 2 sont attendues, y compris d'un code déjà dans la passe 1 (ignoré)
test(preuve_de_rang_2_en_passe_2_admise) :-
    passe1(A), c2("1A", sous_connaissance, C0), avec_preuves(["accepte"-2, "rejete"-2], C0, C),
    doc_de_passe(2, "d1", [C], B0), completer(B0, B), maplist(doc_conforme, [A, B]),
    fusion_ok([A], [B], [F], _), rangs_de_doc(F, Rs), assertion(Rs == ["1A"-1, "2B"-1]).

:- end_tests(rangs_f1).

:- begin_tests(rangs_f2).

test(meme_mode_accepte, [forall(member(Mode-Usage, ["attestees_seules"-"normal", "complet"-"normal", "complet"-"tests"]))]) :-
    passe1(A0), passe2(B0),
    maplist({Mode, Usage}/[D0, D]>>( changer_version(k_mode/mode, Mode, D0, D1), changer_version(k_mode/usage, Usage, D1, D) ), [A0, B0], [A, B]),
    acceptee([A], [B]).

test(mode_de_k_different_arret,
     [forall(member(Champ-V1-V2, [ mode-"attestees_seules"-"complet", mode-"complet"-"attestees_seules",
                                   usage-"normal"-"tests" ]))]) :-
    passe1(A0), passe2(B0),
    changer_version(k_mode/Champ, V1, A0, A), changer_version(k_mode/Champ, V2, B0, B),
    refus_nomme([A], [B], modes_de_k_differents(passe_1(_), passe_2(_))).

% limite : « versions.k_mode doit être égal » : même mode, options différentes (seul le K historique en a)
test(options_de_k_mode_differentes_arret) :-
    passe1(A0), passe2(B0), changer_version(k_mode/mode, "historique", A0, A), changer_version(k_mode/mode, "historique", B0, B1),
    acceptee([A], [B1]),
    changer_version(k_mode/options, ["une_option"], B1, B),
    refus_nomme([A], [B], modes_de_k_differents(passe_1(_), passe_2(_))).

test(sans_passe_2_un_seul_mode_quelconque) :-
    passe1(A0), changer_version(k_mode/mode, "complet", A0, A), acceptee([A], aucune).

:- end_tests(rangs_f2).

% F3 (R4) : deux comptes. Des codes dont la nécessaire est interrompue ou non, et le compte de la passe 1 (qui peut compter des
% codes non écrits : Plus).
code_de_compte(P, N-Int, C) :-
    ( P == 1 -> c1(N, appui_direct, C0) ; c2(N, sous_connaissance, C0) ),
    ( Int == oui -> necessaire_interrompue(C0, C) ; C = C0 ).
passe_de_comptes(P, Id, Specs, Plus, D) :-
    maplist(code_de_compte(P), Specs, Cs), aggregate_all(count, member(_-oui, Specs), N0), N is N0 + Plus,
    doc_de_passe(P, Id, Cs, D0), completer(D0, D1),
    (   N =:= 0 -> D = D1
    ;   put_dict(_{complet_diagnostic: false, interruption_diagnostique: _{cause: "delai", necessaires_interrompues: N}}, D1, D) ).

% l'attendu : le compte de la passe 1 inchangé, le second = codes ajoutés interrompus, complet_diagnostic selon la somme
verifier_comptes(F, N1, N2) :-
    assertion(F.versions.rangs.necessaires_interrompues_rang_2 == N2),
    (   N1 + N2 =:= 0
    ->  assertion(F.complet_diagnostic == true), assertion(F.interruption_diagnostique == null)
    ;   assertion(F.complet_diagnostic == false),
        (   is_dict(F.interruption_diagnostique)
        ->  assertion(F.interruption_diagnostique.necessaires_interrompues == N1),
            assertion(F.interruption_diagnostique.cause == "delai")
        ;   assertion(is_dict(F.interruption_diagnostique)) ) ),
    doc_conforme(F).

:- begin_tests(rangs_f3).

test(deux_comptes_separes) :-
    passe_de_comptes(1, "d1", ["1A"-oui, "2B"-non], 0, A),
    % 1A, déjà en passe 1, est ignoré : son interruption en passe 2 n'entre dans aucun compte
    passe_de_comptes(2, "d1", ["1A"-oui, "3C"-oui, "4D"-oui, "5E"-non], 0, B),
    maplist(doc_conforme, [A, B]), fusion_ok([A], [B], [F], _), verifier_comptes(F, 1, 2).

test(aucune_interruption_compte_a_zero) :-
    passe_de_comptes(1, "d1", ["1A"-non], 0, A), passe_de_comptes(2, "d1", ["3C"-non], 0, B),
    fusion_ok([A], [B], [F], _), verifier_comptes(F, 0, 0).

% limite : seule la passe 2 en apporte
test(seule_la_passe_2_apporte) :-
    passe_de_comptes(1, "d1", ["1A"-non], 0, A), passe_de_comptes(2, "d1", ["3C"-oui], 0, B),
    fusion_ok([A], [B], [F], _), verifier_comptes(F, 0, 1).

% limite : le code ajouté est un sans_suffisante de la passe 1, déjà compté par elle : plus d'arrêt, le compte 1 reste tel quel
test(sans_suffisante_de_la_passe_1_ajoute_au_rang_2) :-
    passe_de_comptes(1, "d1", ["1A"-non], 1, A0),
    put_dict(diagnostic, A0, _{sans_suffisante: ["3C"], preuves_avant_interruption: []}, A),
    passe_de_comptes(2, "d1", ["3C"-oui], 0, B),
    maplist(doc_conforme, [A, B]), fusion_ok([A], [B], [F], _), verifier_comptes(F, 1, 1).

test(sans_passe_2_compte_a_zero) :-
    passe_de_comptes(1, "d1", ["1A"-oui], 2, A), fusion_ok([A], aucune, [F], _), verifier_comptes(F, 3, 0).

test(document_sans_rang_2_compte_a_zero, [forall(member(Passe, [1, 2]))]) :-
    passe_de_comptes(1, "d1", ["1A"-oui], 0, A0), passe_de_comptes(2, "d1", ["3C"-oui], 0, B0),
    ( Passe == 1 -> interrompu(A0, A), B = B0 ; A = A0, interrompu(B0, B) ),
    maplist(doc_conforme, [A, B]), fusion_ok([A], [B], [F], _), verifier_comptes(F, 1, 0).

:- end_tests(rangs_f3).

% un document fusionné écrit à la main : codes de rang 1 et 2 (Specs1, Specs2), compte de la passe 1 N1, second compte N2
% (absent : sans le champ)
doc_fusionne_a_la_main(Specs1, Specs2, N1, N2, F) :-
    maplist(code_de_compte(1), Specs1, C1), maplist(code_de_compte(2), Specs2, C2), append(C1, C2, Cs),
    doc17(Cs, D0), completer(D0, D1),
    ( N2 == absent -> Somme = N1 ; integer(N2) -> Somme is N1 + N2 ; Somme = N1 ),
    (   Somme =:= 0 -> D2 = D1
    ;   put_dict(_{complet_diagnostic: false, interruption_diagnostique: _{cause: "delai", necessaires_interrompues: N1}}, D1, D2) ),
    Base = _{passe_1: "k-a", passe_2: "k-b"},
    ( N2 == absent -> R = Base ; put_dict(necessaires_interrompues_rang_2, Base, N2, R) ),
    avec_versions_rangs(R, D2, F).

:- begin_tests(rangs_f5).

test(champ_present_accepte, [forall(member(N1-S1-S2-N2, [ 0-["1A"-non]-["3C"-non]-0, 1-["1A"-oui]-["3C"-oui]-1,
                                                          0-["1A"-non]-["3C"-oui]-1, 2-["1A"-non]-["3C"-non]-0 ]))]) :-
    doc_fusionne_a_la_main(S1, S2, N1, N2, F), accepte(F).

% F5 : absent, le document est refusé, pas de valeur par défaut, même quand zéro serait la bonne valeur
test(champ_absent_refuse, [forall(member(N1-S1-S2, [ 0-["1A"-non]-["3C"-non], 0-[]-[], 1-["1A"-oui]-[] ]))]) :-
    doc_fusionne_a_la_main(S1, S2, N1, absent, F), refuse(F, 'versions').

test(champ_absent_refuse_sans_passe_2) :-
    code_17("1A", exploratoire, 1, C), doc17([C], D), avec_versions_rangs(_{passe_1: "k-a", passe_2: null}, D, F),
    refuse(F, 'versions').

% limite : « entier >= 0 »
test(champ_hors_domaine_refuse, [forall(member(N, [-1, null, "0", 1.0, true, []]))]) :-
    doc_fusionne_a_la_main(["1A"-non], [], 0, N, F), refuse(F, 'versions').

% F3 (R4), validateur : les deux comptes sont rapprochés des codes écrits
test(comptes_incoherents_refuses, [forall(member(N1-S1-S2-N2, [ 0-[]-["3C"-oui]-0,          % le second compte manque un code
                                                                1-[]-["3C"-oui]-0,          % compté au mauvais endroit
                                                                0-[]-["3C"-non]-1,          % second compte sans code
                                                                0-["1A"-oui]-["3C"-oui]-1,  % somme trop petite
                                                                0-[]-["3C"-oui]-2 ]))]) :-  % trop grand
    doc_fusionne_a_la_main(S1, S2, N1, N2, F), erreurs(F, Es), assertion(Es \== []).

:- end_tests(rangs_f5).

% filtre de sortie `usages` (USAGES_SORTIE, § 4) : les codes des classes non retenues sont omis et comptés
classe_de(C, Cl) :- get_dict(usage, C, U), get_dict(classe, U, Cl).
classe_retenue(Retenus, C) :- classe_de(C, Cl), memberchk(Cl, Retenus).
filtre(Retenus, D0, D) :-
    get_dict(codes, D0, Cs0), include(classe_retenue(Retenus), Cs0, Cs),
    findall(K-N, ( member(S, ["certifie", "appui_lexical_direct", "exploratoire", "hors_usage"]), \+ memberchk(S, Retenus),
                   aggregate_all(count, ( member(Co, Cs0), classe_de(Co, S) ), N), atom_string(K, S) ), Paires),
    dict_pairs(Omis, _, Paires),
    put_dict(_{codes: Cs, usages_filtres: _{retenus: Retenus, omis: Omis}}, D0, D).

doc_fusionne_d_une_passe(D, F) :- fusion_ok([D], aucune, [F], _).

:- begin_tests(rangs_r5).

% 1. sortie filtrée : avec une passe 2, un code omis de la passe 1 passerait pour absent
test(temoin_sans_filtre) :- deux_passes1(A), deux_passes2(B), acceptee(A, B).

test(passe_1_filtree_arret) :-
    passe1(A0), filtre(["appui_lexical_direct"], A0, A), c2("2B", sous_connaissance, C), doc_de_passe(2, "d1", [C], B0),
    completer(B0, B), refus_nomme([A], [B], sortie_filtree_par_usages(passe_1, "d1")).

test(sortie_filtree_arret, [forall(member(Quelle-Retenus, [ passe_2-["exploratoire"], les_deux-["exploratoire", "hors_usage"],
                                  % limite : un filtre qui n'omet rien est quand même un filtre
                                  passe_1-["appui_lexical_direct", "exploratoire", "hors_usage"],
                                  passe_2-["appui_lexical_direct", "exploratoire", "hors_usage"] ]))]) :-
    passe1(A0), passe2(B0),
    ( Quelle == passe_2 -> A = A0 ; filtre(Retenus, A0, A) ), ( Quelle == passe_1 -> B = B0 ; filtre(Retenus, B0, B) ),
    ( Quelle == passe_2 -> P = passe_2 ; P = passe_1 ),                  % les deux filtrées : la première passe est nommée
    refus_nomme([A], [B], sortie_filtree_par_usages(P, "d1")).

test(filtre_au_deuxieme_document_arret, [forall(member(Passe, [1, 2]))]) :-
    deux_passes1([A1, A2]), deux_passes2([B1, B2]), Tout = ["appui_lexical_direct", "exploratoire", "hors_usage"],
    (   Passe == 1 -> filtre(Tout, A2, A2x), refus_nomme([A1, A2x], [B1, B2], sortie_filtree_par_usages(passe_1, "d2"))
    ;   filtre(Tout, B2, B2x), refus_nomme([A1, A2], [B1, B2x], sortie_filtree_par_usages(passe_2, "d2")) ).

% 2. un seul K par passe
test(un_k_par_passe_accepte) :-
    deux_passes1(A0), deux_passes2(B0), maplist(avec_k("aa"), A0, A), maplist(avec_k("bb"), B0, B), acceptee(A, B), acceptee(A, aucune).

test(deux_k_dans_une_passe_arret, [forall(member(E1-E2-F1-F2, [ "aa"-"a2"-"bb"-"bb", "aa"-"aa"-"bb"-"b2", "a2"-"aa"-"bb"-"bb",
                                                                 % limite : le second K de la passe 2 est celui de la passe 1
                                                                 "aa"-"aa"-"bb"-"aa" ]))]) :-
    deux_passes1([A1, A2]), deux_passes2([B1, B2]),
    avec_k(E1, A1, X1), avec_k(E2, A2, X2), avec_k(F1, B1, Y1), avec_k(F2, B2, Y2),
    ( E1 \== E2 -> P = passe_1 ; P = passe_2 ),
    refus_nomme([X1, X2], [Y1, Y2], plusieurs_k_dans_une_passe(P, _)).

test(deux_k_dans_la_passe_1_seule_arret) :-
    deux_passes1([A1, A2]), avec_k("aa", A1, X1), avec_k("a2", A2, X2),
    refus_nomme([X1, X2], aucune, plusieurs_k_dans_une_passe(passe_1, _)).

% 3. une passe déjà fusionnée n'est pas une passe
test(passe_deja_fusionnee_arret) :-
    passe1(A), doc_fusionne_d_une_passe(A, F), refus_nomme([F], aucune, passe_deja_fusionnee(passe_1, 1)).

test(deux_passes_deja_fusionnees_arret) :-
    passe1(A), passe2(B), doc_fusionne_d_une_passe(A, FA),
    % protocole 1.8 : B porte des codes de rang 2, son document « déjà fusionné » ne peut donc être qu'un document à passe 2 (« calcule »)
    put_dict(passe_2, FA.versions.rangs, "k-passe-2", RB),
    put_dict(rangs, B.versions, RB, VB), put_dict(versions, B, VB, FB0), accorder_second_rang(FB0, FB),
    refus_nomme([FA], [FB], passe_deja_fusionnee(passe_1, 1)).

test(passe_2_seule_deja_fusionnee_arret) :-
    passe1(A), passe2(B0), fusionne(B0, B), refus_nomme([A], [B], passe_deja_fusionnee(passe_2, 1)).

test(deuxieme_document_deja_fusionne_arret) :-
    deux_passes1([A1, A2]), doc_fusionne_d_une_passe(A2, F2), refus_nomme([A1, F2], aucune, passe_deja_fusionnee(passe_1, 2)).

% 4. un identifiant de document répété
test(identifiants_distincts_accepte) :- deux_passes1(A), deux_passes2(B), acceptee(A, B), acceptee(A, aucune).

test(identifiant_repete_dans_les_deux_passes_arret) :-
    passe1(A), passe2(B), refus_nomme([A, A], [B, B], document_repete(passe_1, "d1")).

test(identifiant_repete_sans_passe_2_arret) :- passe1(A), refus_nomme([A, A], aucune, document_repete(passe_1, "d1")).

test(identifiant_repete_non_consecutif_arret) :-
    deux_passes1([A1, A2]), deux_passes2([B1, B2]), E = document_repete(passe_1, "d1"),
    refus_nomme([A1, A2, A1], [B1, B2, B1], E), refus_nomme([A1, A2, A1], aucune, E).

test(identifiant_repete_dans_la_passe_2_arret) :-
    passe1(A), passe2(B), refus_nomme([A], [B, B], document_repete(passe_2, "d1")).

% limite : deux lignes en erreur sans identifiant ne répètent pas un identifiant
test(deux_lignes_sans_identifiant_admises) :-
    passe1(A), en_erreur(A, E0), put_dict(document, E0, null, E), doc_conforme(E),
    fusion_ok([E, E], aucune, Fs, _), length(Fs, N), assertion(N == 2).

:- end_tests(rangs_r5).

% ------------------------------------------------------------------------------------------------------------------
:- begin_tests(rangs_reserves_generative).

% F1, F2 : la fusion accepte si et seulement si aucune des conditions n'est violée ; un processus par cas
test(f1_f2_acceptation) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N0), N is max(60, N0 // 16),
    forall(between(1, N, I), un_cas_de_reserve(G, I)).

un_cas_de_reserve(G, I) :-
    tire(0.9, "publies", "absents", KR1), tire(0.9, "publies", "absents", KR2),
    un_de(["aa", "aa", "aa", "bb"], E2), tire(0.85, "attestees_seules", "complet", M2),
    un_de([oui, oui, oui, non], Seconde),
    un_de([aucune, aucune, aucune, aucune, preuve, avant_interruption], Rg2),
    random_between(1, 2, Ou),
    defaut_de_passe_1(Rg2, "d1", Ou, 1, A1), defaut_de_passe_1(Rg2, "d2", Ou, 2, A2),
    passe2(B1), base_2("d2", B2),
    maplist({KR1}/[D0, D]>>( avec_k("bb", D0, D1), changer_version(k_rangs, KR1, D1, D) ), [A1, A2], As),
    maplist({E2, M2, KR2}/[D0, D]>>( avec_k(E2, D0, D1), changer_version(k_mode/mode, M2, D1, D2), changer_version(k_rangs, KR2, D2, D) ),
            [B1, B2], Bs),
    ( Seconde == oui -> Ds2 = Bs ; Ds2 = aucune ),
    (   KR1 == "publies", Rg2 == aucune,
        ( Seconde == non -> true ; KR2 == "publies", E2 \== "bb", M2 == "attestees_seules" )
    ->  Att = 0 ; Att = 1 ),
    maplist(doc_conforme, As), maplist(doc_conforme, Bs),
    findall(N, nom_attendu_de_reserve(KR1, KR2, E2, M2, Seconde, Rg2, N), Noms),
    fusion(As, Ds2, Res), ( Res = ok(_, _, _) -> Obs = 0 ; Res = refus(Obs, _, _) ),
    (   Att == Obs, ( Obs == 0 -> true ; Res = refus(_, Err, _), erreur_de_fusion(Err, T), functor(T, Nom, _), memberchk(Nom, Noms) )
    ->  true
    ;   echec_du_cas(G, I, reserve(KR1, KR2, E2, M2, Seconde, Rg2, Ou, attendu(Att, Noms), Res)) ).

nom_attendu_de_reserve(KR1, _, _, _, _, _, rangs_non_publies) :- KR1 == "absents".
nom_attendu_de_reserve(_, KR2, _, _, oui, _, rangs_non_publies) :- KR2 == "absents".
nom_attendu_de_reserve(_, _, "bb", _, oui, _, version_de_k_differente_du_manifeste).
nom_attendu_de_reserve(_, _, _, "complet", oui, _, modes_de_k_differents).
nom_attendu_de_reserve(_, _, _, _, _, preuve, passe_1_avec_preuve_de_rang_2).
nom_attendu_de_reserve(_, _, _, _, _, avant_interruption, passe_1_avec_preuve_de_rang_2).

tire(P, A, B, X) :- ( maybe(P) -> X = A ; X = B ).
% le document Ou de la passe 1 porte le défaut
defaut_de_passe_1(preuve, Id, Ou, Ou, D) :- !,
    un_de(["accepte", "rejete", "non_verifie"], V), passe1_avec_preuves(Id, sous_connaissance, ["accepte"-1, V-2], D).
defaut_de_passe_1(avant_interruption, Id, Ou, Ou, D) :- !, un_de([[2], [1, 2], [2, 1, 1]], Rs), passe1_avant_interruption(Id, Rs, D).
defaut_de_passe_1(_, Id, _, _, D) :- base_1(Id, D).

% F3 : sur des passes tirées au hasard, les deux comptes
test(f3_deux_comptes) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N0), N is max(60, N0 // 5),
    numlist(1, N, Is), maplist(paire_de_comptes, Is, As, Bs, Attendus),
    maplist(doc_conforme, As), maplist(doc_conforme, Bs),
    fusion_ok(As, Bs, Fs, _),
    maplist(verifier_paire_de_comptes(G), Is, Fs, Attendus).

paire_de_comptes(I, A, B, att(N1, N2)) :-
    format(string(Id), "doc~w", [I]),
    sous_ensemble_melange(Ns1), sous_ensemble_melange(Ns2),
    maplist([N, N-X]>>un_de([oui, non], X), Ns1, S1), maplist([N, N-X]>>un_de([oui, non], X), Ns2, S2),
    un_de([0, 0, 1, 2], Plus),
    passe_de_comptes(1, Id, S1, Plus, A), passe_de_comptes(2, Id, S2, 0, B),
    aggregate_all(count, member(_-oui, S1), C1), N1 is C1 + Plus,
    aggregate_all(count, ( member(N-oui, S2), \+ memberchk(N, Ns1) ), N2).

verifier_paire_de_comptes(G, I, F, att(N1, N2)) :-
    ( F.versions.rangs.necessaires_interrompues_rang_2 == N2 -> true ; echec_du_cas(G, I, second_compte(N2, F.versions.rangs)) ),
    (   N1 + N2 =:= 0
    ->  ( F.complet_diagnostic == true, F.interruption_diagnostique == null -> true ; echec_du_cas(G, I, complet_attendu) )
    ;   F.complet_diagnostic == false, F.interruption_diagnostique.necessaires_interrompues == N1 -> true
    ;   echec_du_cas(G, I, compte_de_la_passe_1(N1, F.interruption_diagnostique)) ).

% F3 : le validateur accepte un document fusionné si et seulement si le second compte vaut le nombre des codes de rang 2
% interrompus et le compte de la passe 1 couvre ceux de rang 1
test(f3_validateur) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N0), N is max(200, N0 // 2),
    forall(between(1, N, I), un_cas_de_comptes(G, I, present)).

% F5 : sans le champ, refusé, quels que soient les codes et le compte de la passe 1
test(f5_validateur_champ_absent) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N0), N is max(50, N0 // 10),
    forall(between(1, N, I), un_cas_de_comptes(G, I, absent)).

un_cas_de_comptes(G, I, Champ) :-
    random_between(0, 2, L1), random_between(0, 2, L2),
    length(Ns1, L1), append(Ns1, _, ["1A", "2B"]), length(Ns2, L2), append(Ns2, _, ["3C", "4D"]),
    maplist([Nn, Nn-X]>>un_de([oui, non], X), Ns1, S1), maplist([Nn, Nn-X]>>un_de([oui, non], X), Ns2, S2),
    aggregate_all(count, member(_-oui, S1), C1), aggregate_all(count, member(_-oui, S2), C2),
    random_between(0, 3, N1), ( Champ == absent -> N2 = absent ; un_de([0, 1, 2, 3, C2, C2, C2], N2) ),
    doc_fusionne_a_la_main(S1, S2, N1, N2, F),
    ( N2 == C2, N1 >= C1 -> Att = accepte ; Att = refuse ),
    valider_sortie(F, Es), ( Es == [] -> Obs = accepte ; Obs = refuse ),
    ( Att == Obs -> true ; echec_du_cas(G, I, comptes(S1, S2, N1, N2, attendu(Att), Es)) ).

:- end_tests(rangs_reserves_generative).

% ------------------------------------------------------------------------------------------------------------------
graine(G) :- ( getenv('OEDIPAMAAS_GRAINE_RANGS', A), atom_number(A, G) -> true ; G = 20261225 ).
nombre_de_cas(N) :- ( getenv('OEDIPAMAAS_CAS_RANGS', A), atom_number(A, N) -> true ; N = 1000 ).
un_de(L, X) :- random_member(X, L).

% éléments de provenance ; de rang 2 pour k_rg : rel(r2a), rel(r2b) seulement
element_de_provenance(E) :-
    un_de([rel(r1a), rel(r1b), rel(r1a), rel(r2a), rel(r2b), regle(r2a), regle(x), individu(r2b)], E).

hyp_au_hasard(I, H) :-
    random_between(1, 5, S),
    (   S =:= 1 -> hl(I, H)
    ;   random_between(1, 3, N), length(L, N), maplist(element_de_provenance, L),
        random_between(0, 1, J), ( J =:= 1 -> Jugs = [rel(r2a)] ; Jugs = [] ),
        hk(I, L, Jugs, H) ).

% la référence de A1 et de A2, écrite d'après la SPEC
rang_ref_preuve(preuve(_, _, _, _, _, Hs), 2) :-      % Révision 5 : toutes les relations citées, au moins une
    member(hyp(_, connaissance(_, prov_k(L, _), _)), Hs),
    findall(R, member(rel(R), L), Rels), Rels \== [], subtract(Rels, [r2a, r2b], []), !.
rang_ref_preuve(_, 1).
rang_ref_code(PVs, R) :-
    findall(Rp, ( member(P-"accepte", PVs), rang_ref_preuve(P, Rp) ), Rs),
    ( Rs \== [], \+ memberchk(1, Rs) -> R = 2 ; R = 1 ).

% un code au hasard ; Min : nombre minimal d'hypothèses par preuve (1 pour que le document soit valide : un conditionnel
% n'a aucune preuve certifiée)
code_au_hasard(I, Min, c(N, St, PVs, Cs)) :-
    format(atom(N), "g~|~`0t~d~4+", [I]),
    random_between(1, 4, Np), numlist(1, Np, Js),
    maplist(preuve_au_hasard(I, Min), Js, PVs0),
    un_de([conditionnel, conditionnel, candidat, etablissable, rejete_par_le_verificateur], St),
    (   St == rejete_par_le_verificateur, forall(member(_-V0, PVs0), V0 == "accepte")
    ->  preuve_au_hasard(I, Min, 9, P9-_), append(PVs0, [P9-"rejete"], PVs)
    ;   PVs = PVs0 ),
    compilations(Ls), un_de(Ls, Cs).

preuve_au_hasard(I, Min, J, P-V) :-
    K is I * 100 + J, random_between(Min, 3, Nh), numlist_ou_vide(Nh, Xs), maplist(hyp_numerotee(K), Xs, Hs0),
    sort(Hs0, Hs), preuve_fx(K, Hs, P),
    un_de(["accepte", "accepte", "accepte", "rejete", "non_verifie"], V).
numlist_ou_vide(0, []) :- !.
numlist_ou_vide(N, L) :- numlist(1, N, L).
hyp_numerotee(K, X, H) :- Id is K * 10 + X, hyp_au_hasard(Id, H).

melange(N, Min, Cs) :-
    numlist(1, N, Is), maplist(code_numerote(Min), Is, Cs0), random_permutation(Cs0, Cs).
code_numerote(Min, I, C) :- code_au_hasard(I, Min, C).

echec_du_cas(G, I, Quoi) :- format(user_error, "graine ~w, cas ~w : ~q~n", [G, I, Quoi]), fail.

:- begin_tests(rangs_generatif).

% A1, A2, B1, B4, B5 de bout en bout
test(traduction_suit_la_reference) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N0), N is max(50, N0 // 4),
    forall(between(1, N, I), un_cas_de_traduction(G, I)).

un_cas_de_traduction(G, I) :-
    random_between(1, 6, Nc), melange(Nc, 0, Cs),
    json(k_rg, Cs, Js),
    % B4 : partition stable
    findall(Nn, ( member(R, [1, 2]), member(c(Nn, _, PVs, _), Cs), rang_ref_code(PVs, R) ), OrdreAtt),
    notations(Js, Ordre),
    ( Ordre == OrdreAtt -> true ; echec_du_cas(G, I, ordre(attendu(OrdreAtt), observe(Ordre), Cs)) ),
    forall(member(c(Nn, St, PVs, CompSt), Cs), verifier_code(G, I, Nn, St, PVs, CompSt, Js)).

verifier_code(G, I, N, St, PVs, CompSt, Js) :-
    atom_string(N, NS), ( member(J, Js), J.notation == NS -> true ; echec_du_cas(G, I, code_absent(N)) ),
    pairs_keys(PVs, Ps), maplist(rang_ref_preuve, Ps, RpsAtt), rangs_des_preuves_json(J, Rps),
    ( Rps == RpsAtt -> true ; echec_du_cas(G, I, rangs_des_preuves(Ps, attendu(RpsAtt), observe(Rps))) ),
    rang_ref_code(PVs, RAtt), ( rang_json(J, R) -> true ; R = absent ),
    ( R == RAtt -> true ; echec_du_cas(G, I, rang_du_code(PVs, attendu(RAtt), observe(R))) ),
    ( RAtt =:= 2
    ->  prefixe_regle_5(Pre),
        (   St == rejete_par_le_verificateur
        ->  ( J.usage.classe == "hors_usage" -> true ; echec_du_cas(G, I, regle_4_au_rang_2(St, PVs, J.usage)) )
        ;   J.usage.classe == "exploratoire", commence_par(J.usage.raison, Pre) -> true
        ;   echec_du_cas(G, I, regle_5(St, CompSt, PVs, J.usage)) )
    ;   J.usage.raison = Raison, ( \+ contient(Raison, "règle 5") -> true ; echec_du_cas(G, I, regle_5_a_tort(J.usage)) ) ).

% C1 de bout en bout : ce que la commande traduit forme un document 1.7 valide
test(la_traduction_forme_un_document_1_7_valide) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N0), N is max(30, N0 // 10),
    forall(between(1, N, I),
           ( random_between(0, 4, Nc), ( Nc =:= 0 -> Cs = [] ; melange(Nc, 1, Cs) ),
             json(k_rg, Cs, Js), doc17(Js, D0),
             ( member(J, Js), J.complet == false -> interrompu(D0, D) ; D = D0 ), valider_sortie(D, Es),
             ( Es == [] -> true ; echec_du_cas(G, I, document_refuse(Es, Cs)) ) )).

% C1 : sur des codes écrits à la main, refusé si et seulement si une règle 1.7 est violée
test(le_validateur_suit_c1) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N),
    forall(between(1, N, I), un_cas_de_validation(G, I)).

un_cas_de_validation(G, I) :-
    % base : une sorte de code ; rang du code, rangs et verdicts de ses preuves, et la fusion, tirés indépendamment
    un_de([sous_connaissance, exploratoire, appui_direct, rejete_avec_acceptee, sans_acceptee], Sorte),
    un_de([1, 2], Rang), un_de([true, false], Fusion),
    random_between(1, 3, Np), length(VRs, Np),
    maplist(paire_au_hasard, VRs),
    % la sorte sans_acceptee n'a aucune preuve acceptée ; les autres ont au moins la première (la classe de la base le suppose)
    (   Sorte == sans_acceptee
    ->  maplist([_-R0, "non_verifie"-R0]>>true, VRs, Preuves)
    ;   VRs = [_-R1|Reste], Preuves = ["accepte"-R1|Reste] ),
    ( Sorte == rejete_avec_acceptee -> append(Preuves, ["rejete"-1], Preuves1) ; Preuves1 = Preuves ),
    code_17("1A", Sorte, Rang, C0), avec_preuves(Preuves1, C0, C),
    findall(Rp, member("accepte"-Rp, Preuves), Acc),
    attendu_c1(Rang, Sorte, Acc, Fusion, Att),
    doc17([C], D0), ( Fusion == true -> fusionne(D0, D) ; D = D0 ),
    valider_sortie(D, Es), ( Es == [] -> Obs = accepte ; Obs = refuse ),
    ( Att == Obs -> true ; echec_du_cas(G, I, validation(Sorte, rang(Rang), Preuves, fusion(Fusion), attendu(Att), Es)) ).

% C1 (R1, R2)
attendu_c1(2, Sorte, Acc, Fusion, Att) :- !,
    (   Sorte == appui_direct -> Att = refuse
    ;   Acc == [] -> ( Fusion == true, Sorte == sans_acceptee -> Att = accepte ; Att = refuse )
    ;   memberchk(1, Acc) -> Att = refuse
    ;   Att = accepte ).
attendu_c1(1, _, Acc, _, Att) :- ( Acc \== [], \+ memberchk(1, Acc) -> Att = refuse ; Att = accepte ).

paire_au_hasard(V-R) :- un_de(["accepte", "accepte", "rejete", "non_verifie"], V), un_de([1, 2], R).

% B3 : usage/8 au rang 1 = 1.6, sur des cas tirés, statuts et compilations inconnus compris
test(rang_1_suit_la_1_6, [setup(charger_ref)]) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N),
    statuts(Ss), compilations(Ls), append(Ss, [statut_inconnu], Sts), append(Ls, [inconnue], Css),
    forall(between(1, N, I),
           ( un_de(Sts, St), un_de([true, false], Ex), un_de([true, false], Co), classes(Ks), un_de(Ks, Cl),
             un_de([true, false], Sa), un_de(Css, Cs),
             observe(sortie_noyau_ref16:usage_d_un_code(St, Ex, Co, Cl, Sa, Cs, U0), U0, Att0),
             ( Att0 = usage(Ps0) -> msort([rang-1|Ps0], Ps1), Att = usage(Ps1) ; Att = Att0 ),
             observe(usage8(St, Ex, Co, Cl, Sa, Cs, 1, U), U, Obs),
             ( Att == Obs -> true ; echec_du_cas(G, I, rang_1(St, Ex, Co, Cl, Sa, Cs, attendu(Att), observe(Obs))) ) )).

observe(Goal, U, Obs) :-
    (   catch(Goal, error(F, _), true)
    ->  ( nonvar(F) -> functor(F, Nom, _), Obs = erreur(Nom) ; dict_pairs(U, _, Ps0), msort(Ps0, Ps), Obs = usage(Ps) )
    ;   Obs = echec ).

:- end_tests(rangs_generatif).

% ------------------------------------------------------------------------------------------------------------------
% Révision 5 de A1 (docs/PIVOT_SENS_A_SENS.md § 3 bis, précision 0.3.1) : une hypothèse de connaissance est de rang 2 ssi
% les relations rel(R) de prov_k(Items, _) sont en nombre non nul et TOUTES marquées rang_relation(R, 2) dans K.

:- dynamic k_gen:rang_relation/2, k_gen:sens/4, k_gen:exhaustif/1, k_gen:inclus/2, k_gen:sous/2, k_gen:fondement/2.
:- dynamic k_mauvais:rang_relation/2, k_mauvais:sens/4, k_mauvais:exhaustif/1, k_mauvais:inclus/2, k_mauvais:sous/2,
           k_mauvais:fondement/2.
k_gen:version(rangs_essai).      k_mauvais:version(rangs_essai).

% une preuve ayant une hypothèse de connaissance par liste d'items
preuve_de_provenances(Ls, P) :-
    length(Ls, N), numlist_ou_vide(N, Is), maplist([I, L, H]>>hk(I, L, H), Is, Ls, Hs), preuve_fx(1, Hs, P).
rang_de_provenances(K, Ls, R) :- preuve_de_provenances(Ls, P), rang_preuve(K, P, R).

marquer(K, Faits) :- retractall(K:rang_relation(_, _)), forall(member(R-N, Faits), assertz(K:rang_relation(R, N))).

:- begin_tests(rangs_a1_par_fait).

test(tout_rang_2_est_de_rang_2,
     [forall(member(L, [[rel(r2a)], [rel(r2a), rel(r2b)], [rel(r2b), rel(r2a)], [rel(r2a), rel(r2a)]]))]) :-
    rang_de_provenances(k_rg, [L], R), assertion(R == 2).

test(melange_de_rang_1_et_de_rang_2_est_de_rang_1,
     [forall(member(L, [[rel(r1a), rel(r2a)], [rel(r2a), rel(r1a)], [rel(r2a), rel(r2b), rel(r1a)],
                        [rel(r1a), rel(r2a), rel(r2b)], [rel(r2a), rel(autre)]]))]) :-
    rang_de_provenances(k_rg, [L], R), assertion(R == 1).

test(aucune_relation_citee_est_de_rang_1,          % « toutes » serait vrai à vide : rang 1 par convention (0.3.1)
     [forall(member(L, [[], [individu(r2a)], [regle(r2a), individu(r2b)], [postulat(r2a, x)], [r2a]]))]) :-
    rang_de_provenances(k_rg, [L], R), assertion(R == 1).

test(les_items_non_rel_sont_ignores,
     [forall(member(L-Att, [ [regle(x), individu(r1a), rel(r2a), postulat(r1a, x), rel(r2b)]-2,
                             [rel(r2a), regle(r1a)]-2, [r1a, rel(r2a)]-2,
                             [individu(r2a), rel(r1a), regle(r2b)]-1, [regle(r2a), rel(r1a)]-1 ]))]) :-
    rang_de_provenances(k_rg, [L], R), assertion(R == Att).

test(une_hypothese_toute_de_rang_2_suffit,
     [forall(member(Autre, [[rel(r1a)], [rel(r1a), rel(r2a)], [], [individu(r1a)]]))]) :-
    forall(permutation([Autre, [rel(r2a), rel(r2b)]], Ls), ( rang_de_provenances(k_rg, Ls, R), assertion(R == 2) )).

% le rang se décide hypothèse par hypothèse : deux mélanges ne font pas un rang 2
test(aucune_hypothese_toute_de_rang_2,
     [forall(member(Ls, [ [[rel(r2a), rel(r1a)], [rel(r2b), rel(r1b)]], [[rel(r2a), rel(r1a)], []],
                          [[rel(r1a)], [individu(r2a)]] ]))]) :-
    rang_de_provenances(k_rg, Ls, R), assertion(R == 1).

test(hypothese_contestee_mixte_est_de_rang_1) :-
    hkc(1, [rel(r2a), rel(r1a)], H), preuve_fx(1, [H], P), rang_preuve(k_rg, P, R), assertion(R == 1).

test(k_sans_aucun_marquage_tout_rang_1, [forall(member(K, [k_absent, k_vide]))]) :-
    rang_de_provenances(K, [[rel(r2a)], [rel(r2a), rel(r2b)]], R), assertion(R == 1).

% de bout en bout : le code (A2) suit le rang par fait
test(code_dont_la_preuve_est_mixte_reste_de_rang_1) :-
    preuve_de_provenances([[rel(r2a), rel(r1a)]], P),
    json1(k_rg, c('a1_mixte', conditionnel, [P-"accepte"], compilee), J),
    rangs_des_preuves_json(J, Rs),
    assertion(Rs == [1]), assertion(J.usage.rang == 1), assertion(\+ contient(J.usage.raison, "règle 5")).

test(code_dont_la_preuve_est_toute_de_rang_2) :-
    preuve_de_provenances([[rel(r2a), individu(r1a), rel(r2b)]], P),
    json1(k_rg, c('a1_deux', conditionnel, [P-"accepte"], compilee), J),
    prefixe_regle_5(Pre),
    assertion(J.usage.rang == 2), assertion(commence_par(J.usage.raison, Pre)).

test(code_avec_une_preuve_mixte_et_une_de_rang_2) :-
    preuve_de_provenances([[rel(r2a), rel(r1a)]], P1), preuve_de_provenances([[rel(r2b)]], P2),
    json1(k_rg, c('a1_les_deux', conditionnel, [P2-"accepte", P1-"accepte"], compilee), J),
    rangs_des_preuves_json(J, Rs), assertion(Rs == [2, 1]), assertion(J.usage.rang == 1).

% rang_relation(R, N) avec N différent de 2 : erreur (témoin positif : N = 2)
test(marquage_2_accepte, [cleanup(marquer(k_mauvais, []))]) :-
    marquer(k_mauvais, [r2a-2]), rang_de_provenances(k_mauvais, [[rel(r2a)]], R), assertion(R == 2).

test(marquage_autre_que_2_est_une_erreur,
     [forall(member(N, [1, 3, 0, "2", '2', 2.0, null])), cleanup(marquer(k_mauvais, []))]) :-
    marquer(k_mauvais, [r2a-N]), issue_de_rang(k_mauvais, [[rel(r2a)]], Issue), assertion(Issue = erreur(_)).

test(deux_marquages_dont_un_autre_que_2_est_une_erreur,
     [forall(member(Faits, [[r2a-2, r2a-1], [r2a-1, r2a-2]])), cleanup(marquer(k_mauvais, []))]) :-
    marquer(k_mauvais, Faits), issue_de_rang(k_mauvais, [[rel(r2a)]], Issue), assertion(Issue = erreur(_)).

% générateur : marquage, provenances et nombre d'hypothèses tirés au hasard ; oracle écrit ci-dessous
test(generatif_rang_par_fait, [cleanup(marquer(k_gen, []))]) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N),
    numlist(1, N, Is), maplist(cas_a1(G), Is, Classes0), append(Classes0, Classes),
    % le tirage n'est pas vide de sens : chaque sorte de provenance et les deux rangs ont été rencontrés
    ( N >= 200 -> forall(member(C, [tout_2, melange, tout_1, sans_rel, preuve_1, preuve_2]),
                         assertion(memberchk(C, Classes)))
    ; true ).

:- end_tests(rangs_a1_par_fait).

% un fait ou une erreur ; ni l'absence d'un prédicat ni une instanciation manquante ne comptent comme l'erreur attendue
issue_de_rang(K, Ls, Issue) :-
    preuve_de_provenances(Ls, P),
    catch(( rang_preuve(K, P, R) -> Issue = rang(R) ; Issue = echec ), error(F, _),
          ( nonvar(F), F \= existence_error(_, _), F \== instantiation_error -> Issue = erreur(F) ; Issue = autre(F) )).

relations_a1([g1, g2, g3, g4, g5, g6]).

item_a1(E) :-
    relations_a1(Rs), un_de(Rs, X),
    un_de([rel(X), rel(X), rel(X), regle(X), individu(X), postulat(X, a)], E).

hyp_a1(I, H, Items) :-
    random_between(1, 6, S),
    (   S =:= 1 -> hl(I, H), Items = lecture
    ;   random_between(0, 4, N), length(Items, N), maplist(item_a1, Items),
        ( maybe -> relations_a1(Rs), un_de(Rs, X), Jugs = [rel(X)] ; Jugs = [] ),
        ( maybe(0.2) -> H = hyp(connaissance_contestee, connaissance(inclus(c, I), prov_k(Items, Jugs), conditions(fr, p)))
        ; hk(I, Items, Jugs, H) ) ).

% l'oracle de la Révision 5 : la sorte d'une provenance, d'après l'ensemble des relations citées et l'ensemble marqué
sorte_a1(Marquees, Items, Sorte) :-
    findall(R, member(rel(R), Items), Rs0), sort(Rs0, Citees),
    (   Citees == [] -> Sorte = sans_rel
    ;   ord_subtract(Citees, Marquees, Non),
        ( Non == [] -> Sorte = tout_2 ; Non == Citees -> Sorte = tout_1 ; Sorte = melange ) ).

cas_a1(G, I, [Classe|Sortes]) :-
    relations_a1(Rels), include([_]>>maybe(0.6), Rels, Marquees),
    ( maybe(0.1) -> K = k_absent, Vues = [] ; K = k_gen, Vues = Marquees, findall(R-2, member(R, Marquees), Fs), marquer(k_gen, Fs) ),
    random_between(0, 3, Nh), numlist_ou_vide(Nh, Xs), maplist(hyp_a1, Xs, Hs, Provs),
    preuve_fx(I, Hs, P),
    findall(S, ( member(L, Provs), L \== lecture, sorte_a1(Vues, L, S) ), Sortes),
    ( memberchk(tout_2, Sortes) -> Att = 2, Classe = preuve_2 ; Att = 1, Classe = preuve_1 ),
    ( rang_preuve(K, P, Obs) -> true ; Obs = echec ),
    (   Obs == Att -> true
    ;   echec_du_cas(G, I, rang_par_fait(k(K, Marquees), provenances(Provs), attendu(Att), observe(Obs))) ).

% ------------------------------------------------------------------------------------------------------------------
% Révision 6.
% G1 : « --k1 obligatoire ; --k2 obligatoire ssi --passe2. K1/K2 sont des dossiers contenant manifeste.pl. Exigences, chacune
% refusée par code de sortie 1, aucune sortie écrite, message « fusion_rangs : ... » : (a) empreinte_k du manifeste =
% l'empreinte écrite dans versions.k de chaque ligne de la passe ; (b) passe 1 : regle_pivot_dbnary(pivot_sens_a_sens_0_2) et
% pivot_rang_2(cache) ; passe 2 : pivot_sens_a_sens_0_2 et visible_marque ; terme absent, autre valeur => refus. Option
% manquante => code 2. Le rapport cite les deux manifestes. »
% G2 : « Une sortie 1.7 produite avec un K dont un fait rang_relation(R, N) a N différent de 2 est refusée (erreur) même si R
% n'est cité par aucune preuve. »

% les empreintes des manifestes jouets cohérents (Révision 8) : 1 et 2, des deux passes ; 3, d'un autre K
h_r6(1, H) :- manifeste_conforme(1, r6_1, T), empreinte_de(T, H).
h_r6(2, H) :- manifeste_conforme(2, r6_2, T), empreinte_de(T, H).
h_r6(3, H) :- manifeste_conforme(1, r6_3, T), empreinte_de(T, H).

% les lignes : deux documents par passe, versions.k à l'empreinte voulue
lignes_r6(P, H1, H2, [A, B]) :-
    ( P == 1 -> base_1("d1", A0), base_1("d2", B0) ; base_2("d1", A0), base_2("d2", B0) ),
    avec_k(H1, A0, A), avec_k(H2, B0, B).
lignes_r6(P, Ds) :- h_r6(P, H), lignes_r6(P, H, H, Ds).
manifeste_r6(P, T) :- atom_concat(r6_, P, E), manifeste_conforme(P, E, T).

% retire le seul terme visé : Nom/Arité, ou un terme donné avec sa valeur ; il faut qu'il y en ait exactement un
sans_terme(Vise, T0, T) :-
    partition(terme_vise(Vise), T0, Retires, T),
    ( Retires = [_] -> true ; throw(error(jeu_d_essai(sans_terme(Vise, retires(Retires))), _)) ).
terme_vise(Nom/Arite, X) :- !, functor(X, Nom, Arite).
terme_vise(Terme, X) :- X == Terme.
% remplace, à sa place, le seul terme de même foncteur et arité ; la valeur doit changer
changer_terme(Nouveau, T0, T) :-
    functor(Nouveau, Nom, A), sans_terme(Nom/A, T0, _),
    ( memberchk(Nouveau, T0) -> throw(error(jeu_d_essai(changer_terme_sans_effet(Nouveau)), _)) ; true ),
    once(( append(Avant, [X|Apres], T0), functor(X, Nom, A) )), append(Avant, [Nouveau|Apres], T).

% lancer_r6(+Lignes1, +K1, +Lignes2, +K2, -res(Code, Erreur, SortiePresente, TexteRapport, Docs, Dossiers))
% K : termes(Ts) | sans_option (pas de --kN) | sans_manifeste (dossier vide) ; Lignes2 : aucune (pas de --passe2)
lancer_r6(Ds1, K1, Ds2, K2, Res) :- avec_dossier(Dos, lancer_r6_dans(Dos, Ds1, K1, Ds2, K2, Res)).
lancer_r6_dans(Dos, Ds1, K1, Ds2, K2, res(Code, Err, Presente, TexteR, Fs, [D1, D2])) :-
    directory_file_path(Dos, 's1.jsonl', F1), directory_file_path(Dos, 's2.jsonl', F2),
    directory_file_path(Dos, 'f.jsonl', F), directory_file_path(Dos, 'r.json', R),
    directory_file_path(Dos, 'manifeste_k_premier', D1), directory_file_path(Dos, 'manifeste_k_second', D2),
    ecrire_jsonl(F1, Ds1), option_k_r6('--k1', D1, K1, O1),
    ( Ds2 == aucune -> P2 = [] ; ecrire_jsonl(F2, Ds2), P2 = ['--passe2', F2] ),
    option_k_r6('--k2', D2, K2, O2),
    append([['--passe1', F1], O1, P2, O2, ['--sortie', F, '--rapport', R]], Args),
    lancer_outil(Args, Code, Err),
    ( exists_file(F) -> Presente = true ; Presente = false ),
    ( exists_file(R) -> read_file_to_string(R, TexteR, [encoding(utf8)]) ; TexteR = "" ),
    ( Code == 0, Presente == true -> lire_jsonl(F, Fs) ; Fs = [] ).
option_k_r6(_, _, sans_option, []).
option_k_r6(Opt, D, termes(Ts), [Opt, D]) :- ecrire_manifeste(D, Ts).
option_k_r6(Opt, D, sans_manifeste, [Opt, D]) :- make_directory(D).

% refus d'une exigence : code 1, l'erreur visée, aucune sortie écrite
refus_r6(Ds1, K1, Ds2, K2, Attendu) :-
    maplist(doc_conforme, Ds1), ( Ds2 == aucune -> true ; maplist(doc_conforme, Ds2) ),
    lancer_r6(Ds1, K1, Ds2, K2, res(Code, Err, Presente, _, _, _)),
    assertion(Code-Presente == 1-false), erreur_attendue(Attendu, Err).
usage_r6(Ds1, K1, Ds2, K2) :-
    lancer_r6(Ds1, K1, Ds2, K2, res(Code, Err, Presente, _, _, _)),
    assertion(Code-Presente == 2-false), assertion(contient(Err, "usage : ")).

% contrôle positif, mémorisé par entrées identiques : sans la mutation, les mêmes manifestes et lignes sont acceptés
:- dynamic temoin_accepte/1.
temoin(Ds1, T1, Ds2, K2) :-
    variant_sha1(Ds1-T1-Ds2-K2, Cle),
    (   temoin_accepte(Cle) -> true
    ;   lancer_r6(Ds1, termes(T1), Ds2, K2, res(Code, Err, Presente, _, _, _)),
        ( Code == 0 -> true ; format(user_error, "témoin refusé : ~w~n", [Err]) ),
        assertion(Code-Presente == 0-true), assertertemoin(Code, Cle) ).
assertertemoin(0, Cle) :- !, assertz(temoin_accepte(Cle)).
assertertemoin(_, _).

% La mutation porte sur le manifeste de la passe Passe, ou de la passe 1 seule (Passe = seule). Les lignes de sa passe portent
% l'empreinte écrite dans le manifeste muté, qui est re-scellé sauf si la mutation porte sur empreinte_k : seul le défaut visé
% subsiste.
refus_du_manifeste(Passe, Defaut, Attendu) :-
    lignes_r6(1, Ds1), lignes_r6(2, Ds2), manifeste_r6(1, T1), manifeste_r6(2, T2),
    ( Passe == 2 -> temoin(Ds1, T1, Ds2, termes(T2)), T0 = T2, L0 = Ds2
    ; Passe == 1 -> temoin(Ds1, T1, Ds2, termes(T2)), T0 = T1, L0 = Ds1
    ; temoin(Ds1, T1, aucune, sans_option), T0 = T1, L0 = Ds1 ),
    call(Defaut, T0, X0), sceller_si_possible(T0, X0, X, L0, L),
    ( Passe == 2 -> refus_r6(Ds1, termes(T1), L, termes(X), Attendu)
    ; Passe == 1 -> refus_r6(L, termes(X), Ds2, termes(T2), Attendu)
    ; refus_r6(L, termes(X), aucune, sans_option, Attendu) ).
sceller_si_possible(T0, X0, X, L0, L) :-
    memberchk(empreinte_k(H0), T0),
    ( memberchk(empreinte_k(H1), X0), H1 == H0 -> sceller(X0, X) ; X = X0 ),
    ( memberchk(empreinte_k(H), X) -> atom_string(H, S), maplist(avec_k(S), L0, L) ; L = L0 ).

nom_passe(1, passe_1).
nom_passe(seule, passe_1).
nom_passe(2, passe_2).

% production d'une sortie 1.7 par le module de sortie : versions.k_rangs et les codes traduits
issue_production(K, Cs, Issue) :-
    catch(( k_rangs_de(K, _), json(K, Cs, Js) -> Issue = sortie(Js) ; Issue = echec ), E,
          ( E = error(F, _), nonvar(F), F \= existence_error(_, _), F \== instantiation_error
            -> Issue = erreur(F) ; Issue = autre(E) )).

terme_exige(Nom/Ar) :- member(Nom/Ar, [regle_pivot_dbnary/1, pivot_rang_2/1, empreinte_k/1, k_nomme/6, mode/1, usage/1]).

repeter(Nom/Ar, Ou, T0, T) :-
    functor(M, Nom, Ar), memberchk(M, T0), M =.. [F, V0|As],
    ( Ou == identique -> X = M ; autre_valeur(V0, V), X =.. [F, V|As] ),
    (   Ou == apres -> once(append(Avant, [empreinte_k(H)], T0)), append(Avant, [X, empreinte_k(H)], T) ; T = [X|T0] ).

% le manifeste écrit par un K de règle 0.1, puis réécrit à la main en 0.2 : son empreinte_k reste celle du 0.1
reecrit_depuis_la_regle_0_1(T0, T) :-
    changer_terme(regle_pivot_dbnary(pivot_traduction_anglaise_0_1), T0, X0), sceller(X0, X),
    once(append(Avant, [empreinte_k(H)], X)),
    once(select(regle_pivot_dbnary(_), Avant, regle_pivot_dbnary(pivot_sens_a_sens_0_2), Reecrit)),
    append(Reecrit, [empreinte_k(H)], T).
ajoute_a_un_k_sans_rang_2(T0, T) :-
    sans_terme(pivot_rang_2/1, T0, X0), sceller(X0, X), once(append(Avant, [empreinte_k(H)], X)),
    append(Avant, [pivot_rang_2(cache), empreinte_k(H)], T).

codes_g2(sans_code, []).
codes_g2(sans_preuve, [c('g2_nu', non_certifie, [], compilee)]).
codes_g2(rang_1, [c('g2_r1', conditionnel, [P-"accepte"], compilee)]) :- p_rang1(1, P).
codes_g2(rang_2, [c('g2_r2', conditionnel, [P-"accepte"], compilee)]) :- p_rang2(1, P).
codes_g2(lecture_seule, [c('g2_le', conditionnel, [P-"accepte"], compilee)]) :- hl(1, H), preuve_fx(1, [H], P).

:- begin_tests(rangs_revision_6).

% --- G1, positifs ---------------------------------------------------------------------------------------------------
test(g1_conforme_accepte) :-
    lignes_r6(1, Ds1), lignes_r6(2, Ds2), manifeste_r6(1, T1), manifeste_r6(2, T2),
    maplist(doc_conforme, Ds1), maplist(doc_conforme, Ds2),
    lancer_r6(Ds1, termes(T1), Ds2, termes(T2), res(Code, Err, Presente, _, Fs, _)),
    ( Code == 0 -> true ; format(user_error, "refus inattendu : ~w~n", [Err]) ),
    assertion(Code-Presente == 0-true), assertion(length(Fs, 2)),
    forall(member(F, Fs), ( rangs_de_doc(F, Rs), assertion(Rs == ["1A"-1, "2B"-1, "3C"-2, "4D"-2]), doc_conforme(F) )).

test(g1_sans_passe2_k1_conforme_accepte) :-
    lignes_r6(1, Ds1), manifeste_r6(1, T1),
    lancer_r6(Ds1, termes(T1), aucune, sans_option, res(Code, _, Presente, _, Fs, _)),
    assertion(Code-Presente == 0-true), assertion(length(Fs, 2)),
    forall(member(F, Fs), ( rangs_de_doc(F, Rs), assertion(Rs == ["1A"-1, "2B"-1]), doc_conforme(F) )).

% « le rapport cite les deux manifestes » : la forme n'est pas fixée ; l'empreinte ou le dossier de chacun doit y figurer
test(g1_le_rapport_cite_les_deux_manifestes) :-
    lignes_r6(1, Ds1), lignes_r6(2, Ds2), manifeste_r6(1, T1), manifeste_r6(2, T2), h_r6(1, H1), h_r6(2, H2),
    lancer_r6(Ds1, termes(T1), Ds2, termes(T2), res(Code, _, _, Texte, _, [D1, D2])),
    assertion(Code == 0),
    assertion(( contient(Texte, H1) -> true ; contient(Texte, D1) )),
    assertion(( contient(Texte, H2) -> true ; contient(Texte, D2) )).

% --- G1, négatifs -----------------------------------------------------------------------------------------------------
test(g1_k1_et_k2_inverses_refuse) :-
    lignes_r6(1, Ds1), lignes_r6(2, Ds2), manifeste_r6(1, T1), manifeste_r6(2, T2), temoin(Ds1, T1, Ds2, termes(T2)),
    refus_r6(Ds1, termes(T2), Ds2, termes(T1),
             manifeste_inattendu(passe_1, _, pivot_rang_2(visible_marque), attendu(cache))).

test(g1_regle_0_1_refusee, [forall(member(Passe, [1, 2]))]) :-
    nom_passe(Passe, P), R = regle_pivot_dbnary(pivot_traduction_anglaise_0_1),
    refus_du_manifeste(Passe, changer_terme(R), manifeste_inattendu(P, _, R, attendu(pivot_sens_a_sens_0_2))).

test(g1_passe1_en_regle_0_1_sans_passe2_refusee) :-
    R = regle_pivot_dbnary(pivot_traduction_anglaise_0_1),
    refus_du_manifeste(seule, changer_terme(R), manifeste_inattendu(passe_1, _, R, attendu(pivot_sens_a_sens_0_2))).

% CE-A' (contre-vérification des Révisions 6 et 7) : passe 1 seule, manifeste complet d'un K de règle 0.1
test(g1_ce_a_prime_passe1_seule_de_regle_0_1_refusee) :-
    base_r7(1, B), sceller(B, T), lignes_r7(1, T, L), temoin(L, T, aucune, sans_option),
    R = regle_pivot_dbnary(pivot_traduction_anglaise_0_1),
    changer_terme(R, T, X0), sceller(X0, X), lignes_r7(1, X, LX),
    refus_r6(LX, termes(X), aucune, sans_option, manifeste_inattendu(passe_1, _, R, attendu(pivot_sens_a_sens_0_2))).

test(g1_pivot_rang_2_d_une_autre_valeur_refuse,
     [forall(member(Passe-V-Att, [1-visible_marque-cache, 2-cache-visible_marque, 1-visible-cache, 2-visible-visible_marque,
                                  seule-visible_marque-cache]))]) :-
    nom_passe(Passe, P),
    refus_du_manifeste(Passe, changer_terme(pivot_rang_2(V)),
                       manifeste_inattendu(P, _, pivot_rang_2(V), attendu(Att))).

test(g1_passe1_visible_marque_sans_passe2_refusee) :-
    refus_du_manifeste(seule, changer_terme(pivot_rang_2(visible_marque)),
                       manifeste_inattendu(passe_1, _, pivot_rang_2(visible_marque), attendu(cache))).

% un terme exigé absent (« K antérieur aux rangs »), dans chaque passe et en passe 1 seule
test(g1_terme_absent_refuse,
     [forall(( member(Passe, [1, 2, seule]), terme_exige(Nom/Ar) ))]) :-
    nom_passe(Passe, P),
    refus_du_manifeste(Passe, sans_terme(Nom/Ar), manifeste_sans_terme(P, _, Nom/Ar)).

% un terme exigé répété (« une seule fois chacun ») : autre valeur avant ou après, ou la même valeur deux fois
test(g1_terme_repete_refuse,
     [forall(( member(Passe, [1, 2, seule]), terme_exige(Nom/Ar), Nom \== empreinte_k, member(Ou, [avant, apres, identique]) ))]) :-
    nom_passe(Passe, P),
    refus_du_manifeste(Passe, repeter(Nom/Ar, Ou), manifeste_terme_repete(P, _, Nom/Ar)).

% (a) « chaque ligne » : une seule ligne diffère, la première ou la seconde
test(g1_empreinte_differente_sur_une_seule_ligne_refusee,
     [forall(( member(Passe, [1, 2]), member(Ligne, [premiere, seconde]) ))]) :-
    h_r6(Passe, H), h_r6(3, X),
    ( Ligne == premiere -> lignes_r6(Passe, X, H, Ds) ; lignes_r6(Passe, H, X, Ds) ),
    manifeste_r6(1, T1), manifeste_r6(2, T2), lignes_r6(1, L1), lignes_r6(2, L2), temoin(L1, T1, L2, termes(T2)),
    ( Passe == 1 -> Ds1 = Ds, Ds2 = L2 ; Ds1 = L1, Ds2 = Ds ),
    nom_passe(Passe, P),
    refus_r6(Ds1, termes(T1), Ds2, termes(T2), plusieurs_k_dans_une_passe(P, _)).

% (a) seul : toutes les lignes portent le même K, le manifeste (cohérent) est celui d'un autre K
test(g1_manifeste_d_un_autre_k_refuse, [forall(member(Passe, [1, 2, seule]))]) :-
    nom_passe(Passe, P), lignes_r6(1, L1), lignes_r6(2, L2), manifeste_r6(1, T1), manifeste_r6(2, T2),
    ( Passe == 2 -> manifeste_conforme(2, r6_autre, X) ; manifeste_conforme(1, r6_autre, X) ),
    E = version_de_k_differente_du_manifeste(P, "d1", _, _, _),
    ( Passe == 1 -> temoin(L1, T1, L2, termes(T2)), refus_r6(L1, termes(X), L2, termes(T2), E)
    ; Passe == 2 -> temoin(L1, T1, L2, termes(T2)), refus_r6(L1, termes(T1), L2, termes(X), E)
    ; temoin(L1, T1, aucune, sans_option), refus_r6(L1, termes(X), aucune, sans_option, E) ).

% limites : empreinte_k réécrite (autre, préfixe, prolongement) sans que le reste change : manifeste incohérent (Révision 8)
test(g1_manifeste_d_une_autre_empreinte_refuse,
     [forall(( member(Passe, [1, 2]), member(Cas, [autre, prefixe, prolongee]) ))]) :-
    h_r6(Passe, H),
    (   Cas == autre -> h_r6(3, X)
    ;   Cas == prefixe -> sub_string(H, 0, 16, _, X)
    ;   string_concat(H, "0", X) ),
    atom_string(A, X), nom_passe(Passe, P),
    refus_du_manifeste(Passe, changer_terme(empreinte_k(A)), manifeste_incoherent(P, _, empreinte_k_differente)).

% limite : versions.k sans « empreinte(...) » : rien à comparer, pas d'acceptation silencieuse
test(g1_versions_k_sans_empreinte_refuse, [forall(member(Passe-K, [1-"k-04", 2-"k-04", 1-nue, 2-nue]))]) :-
    ( K == nue -> h_r6(Passe, S) ; S = K ),                  % l'empreinte écrite hors de « empreinte(...) »
    lignes_r6(1, L1), lignes_r6(2, L2), manifeste_r6(1, T1), manifeste_r6(2, T2), temoin(L1, T1, L2, termes(T2)),
    (   Passe == 1 -> maplist(changer_version(k, S), L1, Ds1), Ds2 = L2
    ;   Ds1 = L1, maplist(changer_version(k, S), L2, Ds2) ),
    nom_passe(Passe, P),
    refus_r6(Ds1, termes(T1), Ds2, termes(T2), version_de_k_differente_du_manifeste(P, "d1", _, _, _)).

% limite : dossier sans manifeste.pl, ou manifeste vide : tous les termes sont absents
test(g1_sans_manifeste_refuse, [forall(( member(Passe, [1, 2]), member(Cas, [sans_manifeste, termes([])]) ))]) :-
    lignes_r6(1, Ds1), lignes_r6(2, Ds2), manifeste_r6(1, T1), manifeste_r6(2, T2), temoin(Ds1, T1, Ds2, termes(T2)),
    ( Passe == 1 -> K1 = Cas, K2 = termes(T2) ; K1 = termes(T1), K2 = Cas ),
    nom_passe(Passe, P),
    ( Cas == sans_manifeste -> E = manifeste_absent(P, _) ; E = manifeste_sans_terme(P, _, _) ),
    refus_r6(Ds1, K1, Ds2, K2, E).

% --- Révision 8 : empreinte_k recalculée du manifeste (comme connaissances_k:verifier_manifeste/1) -----------------------
% CE-F1 : un manifeste de règle 0.1 réécrit en 0.2, empreinte_k non recalculée
test(g1_ce_f1_manifeste_reecrit_refuse, [forall(member(Passe, [1, 2, seule]))]) :-
    nom_passe(Passe, P),
    refus_du_manifeste(Passe, reecrit_depuis_la_regle_0_1, manifeste_incoherent(P, _, empreinte_k_differente)).

% un K antérieur au rang 2, auquel pivot_rang_2 est ajouté à la main
test(g1_pivot_rang_2_ajoute_a_la_main_refuse, [forall(member(Passe, [1, seule]))]) :-
    refus_du_manifeste(Passe, ajoute_a_un_k_sans_rang_2, manifeste_incoherent(passe_1, _, empreinte_k_differente)).

% empreinte_k juste, mais un terme écrit après elle : elle doit être le dernier terme
test(g1_empreinte_k_non_derniere_refusee, [forall(member(Passe, [1, 2, seule]))]) :-
    nom_passe(Passe, P),
    lignes_r6(1, L1), lignes_r6(2, L2), manifeste_r6(1, T1), manifeste_r6(2, T2), temoin(L1, T1, L2, termes(T2)),
    ( Passe == 2 -> append(T2, [comptes(c_apres, 1)], X) ; append(T1, [comptes(c_apres, 1)], X) ),
    E = manifeste_incoherent(P, _, empreinte_k_absente),
    ( Passe == 1 -> refus_r6(L1, termes(X), L2, termes(T2), E)
    ; Passe == 2 -> refus_r6(L1, termes(T1), L2, termes(X), E)
    ; refus_r6(L1, termes(X), aucune, sans_option, E) ).

% --- G1, erreurs d'usage ----------------------------------------------------------------------------------------------
test(g1_k2_manquant_avec_passe2_code_2) :-
    lignes_r6(1, Ds1), lignes_r6(2, Ds2), manifeste_r6(1, T1), usage_r6(Ds1, termes(T1), Ds2, sans_option).

test(g1_k1_manquant_code_2) :-
    lignes_r6(1, Ds1), lignes_r6(2, Ds2), manifeste_r6(2, T2),
    usage_r6(Ds1, sans_option, Ds2, termes(T2)), usage_r6(Ds1, sans_option, aucune, sans_option).

% --- G1, générateur : défauts tirés au hasard ; l'outil accepte si et seulement si aucune exigence n'est violée --------
test(g1_generatif) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N0), N is max(60, N0 // 16),
    numlist(1, N, Is), maplist(cas_g1(G), Is, Attendus),
    assertion(( memberchk(0, Attendus), memberchk(1, Attendus) )).

cas_g1(G, I, Att) :-
    un_de([oui, oui, oui, non], Seconde),
    manifeste_au_hasard(1, T1, H1, E1), ligne_au_hasard(1, Ds1, H1, L1),
    (   Seconde == oui -> manifeste_au_hasard(2, T2, H2, E2), ligne_au_hasard(2, Ds2, H2, L2), K2 = termes(T2)
    ;   Ds2 = aucune, K2 = sans_option, E2 = [], L2 = [] ),
    append([E1, E2, L1, L2], Admises),
    ( Admises == [] -> Att = 0 ; Att = 1 ),
    lancer_r6(Ds1, termes(T1), Ds2, K2, res(Code, Err, Presente, _, _, _)),
    ( Att == 0 -> PresAtt = true ; PresAtt = false ),
    (   Code-Presente == Att-PresAtt,
        ( Att == 0 -> true ; erreur_de_fusion(Err, E), member(A, Admises), subsumes_term(A, E) )
    ->  true
    ;   echec_du_cas(G, I, g1(manifestes(T1, K2), attendu(Att, Admises), observe(Code, Presente, Err))) ).

% le manifeste de la passe P : conforme le plus souvent ; H : l'empreinte que ses lignes doivent porter ; Erreurs : les erreurs
% qui nomment le défaut injecté (aucune : conforme). Un défaut hors empreinte_k est re-scellé.
manifeste_au_hasard(P, T, H, Erreurs) :-
    manifeste_r6(P, T0), nom_passe(P, Np),
    (   maybe(0.75) -> T = T0, Erreurs = []
    ;   rang_2_de_passe(P, Bon), ( Bon == cache -> Autre = visible_marque ; Autre = cache ),
        h_r6(3, X), atom_string(AX, X),
        R01 = regle_pivot_dbnary(pivot_traduction_anglaise_0_1),
        un_de([ sans(pivot_rang_2/1) - manifeste_sans_terme(Np, _, pivot_rang_2/1),
                sans(regle_pivot_dbnary/1) - manifeste_sans_terme(Np, _, regle_pivot_dbnary/1),
                sans(empreinte_k/1) - manifeste_sans_terme(Np, _, empreinte_k/1),
                mis(R01) - manifeste_inattendu(Np, _, R01, _),
                mis(pivot_rang_2(autre)) - manifeste_inattendu(Np, _, pivot_rang_2(autre), _),
                mis(pivot_rang_2(Autre)) - manifeste_inattendu(Np, _, pivot_rang_2(Autre), _),
                mis(empreinte_k(AX)) - manifeste_incoherent(Np, _, empreinte_k_differente) ], D-Erreur),
        ( D = sans(V) -> sans_terme(V, T0, T1) ; D = mis(Terme), changer_terme(Terme, T0, T1) ),
        ( ( D = sans(empreinte_k/1) ; D = mis(empreinte_k(_)) ) -> T = T1 ; sceller(T1, T) ),
        Erreurs = [Erreur] ),
    ( D == sans(empreinte_k/1) -> empreinte_de(T0, H) ; var(D) -> empreinte_de(T, H)
    ; D = mis(empreinte_k(_)) -> empreinte_de(T0, H) ; empreinte_de(T, H) ).

ligne_au_hasard(P, Ds, H, Erreurs) :-
    h_r6(3, X), nom_passe(P, Np),
    (   maybe(0.85) -> lignes_r6(P, H, H, Ds), Erreurs = []
    ;   un_de([1-1, 1-0, 0-1], M),
        (   M == 1-1 -> lignes_r6(P, X, X, Ds), Erreurs = [version_de_k_differente_du_manifeste(Np, _, _, _, _)]
        ;   ( M == 1-0 -> lignes_r6(P, X, H, Ds) ; lignes_r6(P, H, X, Ds) ),
            Erreurs = [plusieurs_k_dans_une_passe(Np, _)] ) ).

% --- G2 ---------------------------------------------------------------------------------------------------------------
% positif : des faits de rang 2 seulement, dont sur une relation que personne ne cite
test(g2_tous_les_faits_a_2_accepte, [forall(member(S, [sans_code, sans_preuve, rang_1, rang_2, lecture_seule])),
                                     cleanup(marquer(k_mauvais, []))]) :-
    marquer(k_mauvais, [r2a-2, jamais_citee-2]), codes_g2(S, Cs), issue_production(k_mauvais, Cs, Issue),
    assertion(Issue = sortie(_)).

% négatif et limites : la relation fautive n'est citée par aucune preuve ; y compris sans code et sans preuve
test(g2_fait_autre_que_2_non_cite_refuse,
     [forall(( member(S, [sans_code, sans_preuve, rang_1, rang_2, lecture_seule]), member(N, [1, 3]) )),
      cleanup(marquer(k_mauvais, []))]) :-
    marquer(k_mauvais, [r2a-2, jamais_citee-N]), codes_g2(S, Cs), issue_production(k_mauvais, Cs, Issue),
    assertion(Issue = erreur(_)).

test(g2_valeur_autre_que_l_entier_2_refusee,
     [forall(member(N, [0, -2, "2", '2', 2.0, null])), cleanup(marquer(k_mauvais, []))]) :-
    marquer(k_mauvais, [jamais_citee-N]), codes_g2(rang_1, Cs), issue_production(k_mauvais, Cs, Issue),
    assertion(Issue = erreur(_)).

% limite : le fait fautif vient après de nombreux faits conformes, ou après un fait conforme de la même relation citée
test(g2_fait_fautif_lu_tard_refuse,
     [forall(member(S-Cas, [rang_1-apres_cent, rang_2-apres_cent, sans_code-apres_cent,
                            rang_2-meme_relation, rang_1-meme_relation, sans_code-meme_relation])),
      cleanup(marquer(k_mauvais, []))]) :-
    (   Cas == apres_cent
    ->  numlist(1, 100, Js), maplist([J, R-2]>>atom_concat(rg_, J, R), Js, F0), append(F0, [tardive-3], Faits)
    ;   Faits = [r2a-2, r2b-2, r2a-3] ),
    marquer(k_mauvais, Faits), codes_g2(S, Cs), issue_production(k_mauvais, Cs, Issue), assertion(Issue = erreur(_)).

% « une erreur dès le premier document » (USAGES_SORTIE, « Entrée venant de K »), et pour chaque document : l'échec du
% contrôle est rejoué à chaque appel. Un appelant peut écarter la première erreur (échauffement) : aucun appel suivant ne
% rend pour autant une sortie.
test(g2_succes_rendu_a_chaque_appel,
     [forall(member(Docs, [[rang_1, rang_1], [sans_code, rang_2], [rang_2, sans_code, lecture_seule, sans_preuve]])),
      cleanup(marquer(k_mauvais, []))]) :-
    marquer(k_mauvais, [r2a-2, jamais_citee-2]), maplist(issue_du_document(k_mauvais), Docs, Issues),
    assertion(forall(member(I, Issues), subsumes_term(sortie(_), I))).

test(g2_echec_rejoue_a_chaque_appel,
     [forall(( member(Docs, [[rang_1, rang_1], [sans_code, rang_1], [rang_1, sans_code],
                             [sans_code, sans_code, rang_2, lecture_seule, sans_preuve]]),
               member(N, [3, 1, "2", 2.0]) )),
      cleanup(marquer(k_mauvais, []))]) :-
    marquer(k_mauvais, [r2a-2, jamais_citee-N]), maplist(issue_du_document(k_mauvais), Docs, Issues),
    assertion(forall(member(I, Issues), subsumes_term(erreur(_), I))).

test(g2_generatif, [cleanup(marquer(k_mauvais, []))]) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N0), N is max(100, N0 // 4),
    numlist(1, N, Is), maplist(cas_g2(G), Is, Attendus),
    assertion(( memberchk(sortie, Attendus), memberchk(erreur, Attendus) )).

cas_g2(G, I, Att) :-
    random_between(0, 6, Nf), numlist_ou_vide(Nf, Xs),
    maplist([X, R-2]>>( un_de([r1b, r2a, r2b, zz1, zz2], B), atom_concat(B, '', R), integer(X) ), Xs, Bons),
    (   maybe(0.5)
    ->  Att = erreur, un_de([r1b, r2a, r2b, zz1, zz3], Rm), un_de([1, 3, 0, -1, "2", 2.0, trois], Nm),
        random_between(0, Nf, Pos), length(Avant, Pos), append(Avant, Apres, Bons), append(Avant, [Rm-Nm|Apres], Faits)
    ;   Att = sortie, Faits = Bons ),
    marquer(k_mauvais, Faits),
    random_between(0, 3, Nc), ( Nc =:= 0 -> Cs = [] ; melange(Nc, 0, Cs) ),
    % deux appels successifs sur le même K : la même issue attendue aux deux
    issue_production(k_mauvais, Cs, Issue1), issue_production(k_mauvais, Cs, Issue2),
    (   functor(Issue1, Att, 1), functor(Issue2, Att, 1) -> true
    ;   echec_du_cas(G, I, g2(faits(Faits), codes(Cs), attendu(Att), observe(Issue1, Issue2))) ).
issue_du_document(K, Sorte, Issue) :- codes_g2(Sorte, Cs), issue_production(K, Cs, Issue).

:- end_tests(rangs_revision_6).

% ------------------------------------------------------------------------------------------------------------------
% Révision 7.
% G4 : « Avec --passe2, les manifestes K1/manifeste.pl et K2/manifeste.pl doivent être égaux (ensembles de termes, ordre
% indifférent) sur : empreinte_code/1, version_constructeur/1, version_specification/1, k_nomme/6, empreinte_jugements/1,
% mode/1, usage/1, ressource/_, licence/_, regle_passage/_, regle_statut/_, regle_exhaustivite/7, regle_pivot_dbnary/1,
% index/4, et tous les fichier/5 sauf le fichier de configuration (au plus un fichier/5 de catégorie redaction propre à chaque
% passe, et autant des deux côtés). Ne sont PAS comparés : comptes, anomalie, signalement, violations, sortie,
% hors_extraction, empreinte_k, empreinte_configuration, pivot_rang_2. Toute différence => code 1, message
% "fusion_rangs : entrees_de_k_differentes(...)", aucune sortie écrite. »
% G5 : « versions.k de chaque ligne doit être égale à la chaîne recalculée depuis le manifeste ; une ligne dont versions.k
% diffère => code 1, rien d'écrit. »

familles_comparees([ empreinte_code, version_constructeur, version_specification, k_nomme, empreinte_jugements, mode, usage,
                     ressource, licence, regle_passage, regle_statut, regle_exhaustivite, regle_pivot_dbnary, index, obligation, historique_aucun, fichier ]).
familles_non_comparees([ comptes, anomalie, signalement, violations, sortie, hors_extraction, empreinte_k,
                         empreinte_configuration, pivot_rang_2 ]).
% les familles que G1 / G5 exigent une fois chacune : leur retrait ou leur répétition est refusé avant G4
famille_exigee(F) :- memberchk(F, [k_nomme, mode, usage, regle_pivot_dbnary]).

configuration_r7(1, fichier('f:redaction:c04.pl', redaction, 'c04.pl', h_conf_1, 100)).
configuration_r7(2, fichier('f:redaction:c04_marque.pl', redaction, 'c04_marque.pl', h_conf_2, 120)).

termes_communs_r7([
    version_constructeur('construire 0.2'), empreinte_code(h_code), empreinte_jugements(h_jugements),
    ressource(wordnet30, '3.0', 'WordNet', wordnet, 'https://exemple', '2026-11-23'),
    ressource(redaction, '0.1', 'propre', redaction, 'ecrit a la main', '2026-12-06'),
    ressource(graines_iconclass, '0.4', 'CC0', redaction, 'graines', '2026-12-06'),
    licence(wordnet30, 'WordNet', oui, non, avec_attribution),
    regle_passage(rp, '0.1', enonce, justification, hyperonymie, inclusion, [contre_exemple]),
    regle_statut(rs, '0.1', 'texte'),
    regle_exhaustivite(re1, '0.1', enonce, justification, wordnet30, fr, [contre_exemple]),
    index('i.trie', 'v1', h_index, 32),
    obligation(wordnet30, attribution), historique_aucun('aucun jugement'),
    fichier('f:wordnet30:data.noun', wordnet30, 'data.noun', h_noun, 1000),
    fichier('f:redaction:jugements.pl', redaction, 'jugements.pl', h_jug, 47),
    fichier('f:graines_iconclass:graines.pl', graines_iconclass, 'graines.pl', h_graines, 500),
    comptes(c_un, 7), anomalie(a_une, b, c), signalement('INV-N1', 3), violations(0, 0, 9),
    sortie('k.pl', h_sortie, 1234), hors_extraction(dbnary_fr, p, motif, 4) ]).

base_r7(P, T) :-
    h_r6(P, H), manifeste_conforme(P, H, T0), termes_communs_r7(C), configuration_r7(P, Conf),
    atom_concat(h_empreinte_conf_, P, EC),
    append([T0, C, [Conf, empreinte_configuration(EC)]], T).

% la version de K recalculée du manifeste (G5) ; « noyau 0.4 ; specification 0.3 » est la forme des sorties (voir k_de_passe/2)
version_r7(T, S) :-
    once(member(k_nomme(N, _, _, _, P, _), T)), once(member(mode(M), T)), once(member(usage(U), T)),
    once(member(empreinte_k(H), T)),
    format(string(S), "~w ; noyau 0.4 ; specification 0.3 ; mode(~w) ; perimetre(~w) ; usage(~w) ; empreinte(~w)",
           [N, M, P, U, H]).

lignes_r7(P, T, [A, B]) :-
    version_r7(T, S),
    ( P == 1 -> base_1("d1", A0), base_1("d2", B0) ; base_2("d1", A0), base_2("d2", B0) ),
    changer_version(k, S, A0, A), changer_version(k, S, B0, B).

% les deux manifestes sont scellés (Révision 8) avant d'écrire les lignes et de lancer l'outil
lancer_r7(T1, T2, Res) :-
    sceller(T1, S1), sceller(T2, S2), lignes_r7(1, S1, Ds1), lignes_r7(2, S2, Ds2),
    lancer_r6(Ds1, termes(S1), Ds2, termes(S2), Res).

% la base sans mutation, scellée, avec ses lignes, acceptée
base_scellee(S1, S2, L1, L2) :-
    base_r7(1, T1), base_r7(2, T2), sceller(T1, S1), sceller(T2, S2), lignes_r7(1, S1, L1), lignes_r7(2, S2, L2).
temoin_r7 :- base_scellee(S1, S2, L1, L2), temoin(L1, S1, L2, termes(S2)).

accepte_r7(T1, T2) :-
    lancer_r7(T1, T2, res(Code, Err, Presente, _, Fs, _)),
    ( Code == 0 -> true ; format(user_error, "refus inattendu : ~w~n", [Err]) ),
    assertion(Code-Presente == 0-true), assertion(length(Fs, 2)),
    forall(member(F, Fs), ( rangs_de_doc(F, Rs), assertion(Rs == ["1A"-1, "2B"-1, "3C"-2, "4D"-2]), doc_conforme(F) )).

% rien d'écrit : ni la sortie ni le rapport
rien_ecrit(res(Code, _, Presente, Rapport, _, _)) :- assertion(Code-Presente == 1-false), assertion(Rapport == "").

% refus de G4 : l'erreur cite les termes propres à chaque passe de la famille Famille (le premier foncteur différent)
refus_g4(T1, T2, Famille) :-
    temoin_r7,
    lancer_r7(T1, T2, Res), rien_ecrit(Res), Res = res(_, Err, _, _, _, _),
    erreur_attendue(entrees_de_k_differentes(passe_1(_), passe_2(_)), Err),
    (   erreur_de_fusion(Err, entrees_de_k_differentes(passe_1(A), passe_2(B))), append(A, B, AB), AB \== [],
        forall(member(X, AB), functor(X, Famille, _))
    ->  true
    ;   format(user_error, "famille attendue : ~w ; observé : ~w~n", [Famille, Err]), assertion(famille_citee) ).
famille_citee :- fail.

% le terme visé par une mutation : le premier de la famille ; pour fichier, le fichier de ressource non rédigée
cible_r7(fichier, T, X) :- !, X = fichier(_, wordnet30, _, _, _), memberchk(X, T).
cible_r7(F, T, X) :- member(X, T), functor(X, F, _), !.

autre_valeur(X, Y) :- ( integer(X) -> Y is X + 1 ; is_list(X) -> Y = [autre|X] ; atom_concat(X, '_autre', Y) ).

% remplace l'argument I du terme X de T
muter_argument(T0, X, I, T) :-
    X =.. [F|As0], nth1(I, As0, A0, R), autre_valeur(A0, A), nth1(I, As, A, R), Y =.. [F|As],
    select(X, T0, Y, T), !.

positions(Familles, F-I) :-
    member(F, Familles), base_r7(2, T), cible_r7(F, T, X), functor(X, _, N), between(1, N, I).

mutation_comparee(F-I) :- familles_comparees(Fs), positions(Fs, F-I).
mutation_non_comparee(F-I) :- familles_non_comparees(Fs), positions(Fs, F-I).

% les valeurs de pivot_rang_2 sont fixées par G1 : la différence entre les passes est déjà dans le manifeste conforme ;
% empreinte_k est recalculée à chaque lancement (Révision 8)
appliquer(pivot_rang_2-_, _, T, T) :- !.
appliquer(empreinte_k-_, _, T, T) :- !.       % deux passes n'ont jamais la même empreinte (pivot_rang_2) : déjà différente
appliquer(F-I, _, T0, T) :- cible_r7(F, T0, X), muter_argument(T0, X, I, T).

% un terme de plus, propre à la passe
terme_en_plus(F, T, Y) :-
    cible_r7(F, T, X), X =.. [F, A0|As], autre_valeur(A0, A), Y =.. [F, A|As].

:- begin_tests(rangs_revision_7).

% --- G4, positifs -----------------------------------------------------------------------------------------------------
test(g4_conforme_accepte) :- base_r7(1, T1), base_r7(2, T2), accepte_r7(T1, T2).

% empreinte_k n'est pas comparée entre les K : elle diffère dans la base acceptée
test(g4_temoin_empreintes_des_passes_differentes) :-
    base_scellee(S1, S2, _, _), empreinte_de(S1, H1), empreinte_de(S2, H2), assertion(H1 \== H2).

test(g4_temoin_chaque_famille_presente) :-
    base_r7(1, T1), base_r7(2, T2), familles_comparees(A), familles_non_comparees(B),
    forall(( member(F, A) ; member(F, B) ),
           ( assertion(( member(X, T1), functor(X, F, _) )), assertion(( member(Y, T2), functor(Y, F, _) )) )),
    assertion(memberchk(pivot_rang_2(cache), T1)), assertion(memberchk(pivot_rang_2(visible_marque), T2)).

test(g4_ordre_des_termes_indifferent, [forall(member(Cas, [inverse_k2, inverse_k1, melange]))]) :-
    base_r7(1, A), base_r7(2, B), graine(G), set_random(seed(G)),
    ( Cas == inverse_k2 -> T1 = A, reverse(B, T2)
    ; Cas == inverse_k1 -> reverse(A, T1), T2 = B
    ; random_permutation(A, T1), random_permutation(B, T2) ),
    accepte_r7(T1, T2).

% limite : « ensembles de termes » : un terme comparé écrit deux fois d'un côté ne change pas l'ensemble
test(g4_terme_repete_meme_ensemble_accepte, [forall(member(F, [index, ressource, licence, empreinte_code]))]) :-
    base_r7(1, T1), base_r7(2, T2), cible_r7(F, T2, X), accepte_r7(T1, [X|T2]).

% --- G4, négatifs : chaque famille comparée, chaque argument, dans K2 seul --------------------------------------------
test(g4_famille_comparee_modifiee_refusee, [forall(mutation_comparee(F-I))]) :-
    base_r7(1, T1), base_r7(2, T2), appliquer(F-I, 2, T2, X), assertion(X \== T2),
    (   F == regle_pivot_dbnary
    ->  memberchk(regle_pivot_dbnary(V), X),
        refus_quelconque_r7(T1, X, manifeste_inattendu(passe_2, _, regle_pivot_dbnary(V), attendu(pivot_sens_a_sens_0_2)))
    ;   refus_g4(T1, X, F) ).

test(g4_famille_comparee_modifiee_dans_k1_refusee, [forall(member(F, [empreinte_code, index, fichier]))]) :-
    base_r7(1, T1), base_r7(2, T2), appliquer(F-1, 1, T1, X), refus_g4(X, T2, F).

test(g4_famille_comparee_retiree_de_k2_refusee, [forall(( familles_comparees(Fs), member(F, Fs) ))]) :-
    base_r7(1, T1), base_r7(2, T2), cible_r7(F, T2, X), selectchk(X, T2, Y),
    (   famille_exigee(F) -> functor(X, _, Ar),
        refus_quelconque_r7_sans_lignes(T1, T2, Y, manifeste_sans_terme(passe_2, _, F/Ar))
    ;   refus_g4(T1, Y, F) ).

test(g4_famille_comparee_ajoutee_a_k2_refusee, [forall(( familles_comparees(Fs), member(F, Fs) ))]) :-
    base_r7(1, T1), base_r7(2, T2), terme_en_plus(F, T2, Y),
    (   famille_exigee(F) -> functor(Y, _, Ar),
        refus_quelconque_r7_sans_lignes(T1, T2, [Y|T2], manifeste_terme_repete(passe_2, _, F/Ar))
    ;   refus_g4(T1, [Y|T2], F) ).

% --- G4, familles non comparées : la mutation est acceptée ------------------------------------------------------------
test(g4_famille_non_comparee_modifiee_acceptee, [forall(mutation_non_comparee(F-I))]) :-
    base_r7(1, T1), base_r7(2, T2), appliquer(F-I, 2, T2, X), accepte_r7(T1, X).

test(g4_famille_non_comparee_retiree_ou_ajoutee_acceptee,
     [forall(( member(F, [comptes, anomalie, signalement, violations, sortie, hors_extraction, empreinte_configuration]),
               member(Op, [retiree, ajoutee]) ))]) :-
    base_r7(1, T1), base_r7(2, T2),
    ( Op == retiree -> cible_r7(F, T2, X), selectchk(X, T2, Y) ; terme_en_plus(F, T2, Z), Y = [Z|T2] ),
    accepte_r7(T1, Y).

% --- G4, le fichier de configuration ----------------------------------------------------------------------------------
test(g4_fichiers_de_redaction_acceptes, [forall(member(Cas, [noms_differents, meme_nom, identiques, absents]))]) :-
    base_r7(1, T1), base_r7(2, T2), configuration_r7(1, C1), configuration_r7(2, C2),
    (   Cas == noms_differents -> X1 = T1, X2 = T2
    ;   Cas == meme_nom -> X1 = T1, selectchk(C2, T2, fichier('f:redaction:c04.pl', redaction, 'c04.pl', h_conf_2, 120), X2)
    ;   Cas == identiques -> X1 = T1, selectchk(C2, T2, C1, X2)
    ;   selectchk(C1, T1, X1), selectchk(C2, T2, X2) ),
    accepte_r7(X1, X2).

test(g4_deux_redactions_propres_refusees, [forall(member(Cas, [k2_en_plus, k1_en_plus, deux_contre_deux]))]) :-
    base_r7(1, T1), base_r7(2, T2),
    E1 = fichier('f:redaction:e1.pl', redaction, 'e1.pl', h_e1, 1), E2 = fichier('f:redaction:e2.pl', redaction, 'e2.pl', h_e2, 2),
    (   Cas == k2_en_plus -> X1 = T1, X2 = [E2|T2]
    ;   Cas == k1_en_plus -> X1 = [E1|T1], X2 = T2
    ;   X1 = [E1|T1], X2 = [E2|T2] ),
    refus_g4(X1, X2, fichier).

test(g4_redaction_propre_d_un_seul_cote_refusee, [forall(member(Passe, [1, 2]))]) :-
    base_r7(1, T1), base_r7(2, T2), configuration_r7(Passe, C),
    ( Passe == 1 -> selectchk(C, T1, X), refus_g4(X, T2, fichier) ; selectchk(C, T2, X), refus_g4(T1, X, fichier) ).

test(g4_jugements_ou_graines_differents_en_plus_de_la_configuration_refuses,
     [forall(member(Id-H, ['f:redaction:jugements.pl'-h_jug, 'f:graines_iconclass:graines.pl'-h_graines]))]) :-
    base_r7(1, T1), base_r7(2, T2), X = fichier(Id, R, N, H, L), selectchk(X, T2, fichier(Id, R, N, autre, L), Y),
    refus_g4(T1, Y, fichier).

% --- G4, générateur : mutations tirées au hasard d'un côté ; acceptée ssi aucune différence sur les entrées comparées ---
test(g4_generatif) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N0), N is max(60, N0 // 16),
    numlist(1, N, Is), maplist(cas_g4(G), Is, Attendus),
    assertion(( memberchk(accepte, Attendus), memberchk(refus, Attendus) )).

% --- G5 ---------------------------------------------------------------------------------------------------------------
test(g5_versions_k_recalculees_acceptees, [forall(member(M-U, [complet-normal, attestees_seules-essai]))]) :-
    base_r7(1, A), base_r7(2, B), maplist({M, U}/[T0, T]>>( selectchk(mode(_), T0, mode(M), Tm), selectchk(usage(_), Tm, usage(U), T) ), [A, B], [T1, T2]),
    accepte_r7(T1, T2).

% témoin : la chaîne recalculée des manifestes toy est celle de k_de_passe/2 quand l'empreinte et le nom sont les mêmes
test(g5_temoin_forme_de_la_version) :-
    k_scellee(1, K), manifeste_conforme(1, "11", T), version_r7(T, S), assertion(S == K).

test(g5_ligne_alteree_refusee,
     [forall(( alteration(A), member(Passe, [1, 2]), member(Lignes, [premiere, seconde, toutes]) ))]) :-
    base_r7(1, T1), base_r7(2, T2), sceller(T1, W1), sceller(T2, W2), lignes_r7(1, W1, L1), lignes_r7(2, W2, L2),
    (   Passe == 1 -> alterer(A, Lignes, L1, X1), X2 = L2 ; X1 = L1, alterer(A, Lignes, L2, X2) ),
    assertion(X1-X2 \== L1-L2),
    sceller(T1, S1), sceller(T2, S2), temoin(L1, S1, L2, termes(S2)),
    lancer_r6(X1, termes(S1), X2, termes(S2), Res), rien_ecrit(Res),
    Res = res(_, Err, _, _, _, _), nom_passe(Passe, P), nom_d_alteration(Lignes, P, E), erreur_attendue(E, Err).

test(g5_sans_passe2_ligne_alteree_refusee, [forall(alteration(A))]) :-
    base_r7(1, T1), sceller(T1, S1), lignes_r7(1, S1, L1), alterer(A, toutes, L1, X1), temoin(L1, S1, aucune, sans_option),
    lancer_r6(X1, termes(S1), aucune, sans_option, Res), rien_ecrit(Res), Res = res(_, Err, _, _, _, _),
    erreur_attendue(version_de_k_differente_du_manifeste(passe_1, "d1", _, _, _), Err).

% sens inverse : le manifeste d'un K dit un autre mode, usage, nom ou périmètre ; les lignes gardent le réglage d'origine et
% portent l'empreinte du manifeste lancé. Les deux manifestes mutés : seule G5 est violée. Un seul muté, avec passe 2 : G4
% (les deux K diffèrent) l'est aussi, la spécification ne fixe pas laquelle est nommée.
test(g5_manifeste_d_un_autre_reglage_refuse,
     [forall(( member(F-I, [mode-1, usage-1, k_nomme-1, k_nomme-5]), member(Passe, [1, 2, deux, seule]) ))]) :-
    base_scellee(S1, S2, L1, L2),
    ( Passe == seule -> temoin(L1, S1, aucune, sans_option) ; temoin(L1, S1, L2, termes(S2)) ),
    ( Passe == 2 -> Y1 = S1 ; appliquer(F-I, 1, S1, X1), sceller(X1, Y1) ),
    ( ( Passe == 1 ; Passe == seule ) -> Y2 = S2 ; appliquer(F-I, 2, S2, X2), sceller(X2, Y2) ),
    lignes_de_reglage(1, S1, Y1, D1), lignes_de_reglage(2, S2, Y2, D2),
    ( Passe == seule -> lancer_r6(D1, termes(Y1), aucune, sans_option, Res) ; lancer_r6(D1, termes(Y1), D2, termes(Y2), Res) ),
    rien_ecrit(Res), Res = res(_, Err, _, _, _, _),
    (   ( Passe == deux ; Passe == seule ) -> erreur_attendue(version_de_k_differente_du_manifeste(passe_1, "d1", _, _, _), Err)
    ;   Passe == 1 -> erreur_attendue_parmi([ version_de_k_differente_du_manifeste(passe_1, "d1", _, _, _),
                                              entrees_de_k_differentes(passe_1(_), passe_2(_)) ], Err)
    ;   erreur_attendue_parmi([ version_de_k_differente_du_manifeste(passe_2, "d1", _, _, _),
                                entrees_de_k_differentes(passe_1(_), passe_2(_)) ], Err) ).

test(g5_generatif) :-
    graine(G), set_random(seed(G)), nombre_de_cas(N0), N is max(60, N0 // 16),
    numlist(1, N, Is), maplist(cas_g5(G), Is, Attendus),
    assertion(( memberchk(0, Attendus), memberchk(1, Attendus) )).

:- end_tests(rangs_revision_7).

% les lignes de la passe P : réglage du manifeste Origine, empreinte du manifeste Lance
lignes_de_reglage(P, Origine, Lance, Ds) :-
    memberchk(empreinte_k(H), Lance), select(empreinte_k(_), Origine, empreinte_k(H), T), !, lignes_r7(P, T, Ds).

% retrait ou répétition d'un terme exigé : les lignes restent celles du manifeste conforme (G1 refuse, quel que soit le message)
refus_quelconque_r7_sans_lignes(T1, T2, X2, Attendu) :-
    temoin_r7, sceller(T1, S1), sceller(T2, S2), sceller(X2, Y2), lignes_r7(1, S1, L1),
    lignes_de_reglage(2, S2, Y2, L2),     % réglage d'origine, empreinte du manifeste muté
    lancer_r6(L1, termes(S1), L2, termes(Y2), Res), rien_ecrit(Res),
    Res = res(_, Err, _, _, _, _), erreur_attendue(Attendu, Err).
% un défaut de règle : les lignes portent la version du manifeste muté
refus_quelconque_r7(T1, T2, Attendu) :-
    temoin_r7, lancer_r7(T1, T2, Res), rien_ecrit(Res), Res = res(_, Err, _, _, _, _), erreur_attendue(Attendu, Err).

% une ligne altérée : « plusieurs K » quand les lignes de la passe diffèrent entre elles, sinon version différente du manifeste
nom_d_alteration(toutes, P, version_de_k_differente_du_manifeste(P, "d1", _, _, _)).
nom_d_alteration(premiere, P, plusieurs_k_dans_une_passe(P, _)).
nom_d_alteration(seconde, P, plusieurs_k_dans_une_passe(P, _)).

% les altérations de versions.k (l'empreinte reste écrite, sauf la dernière)
alteration(remplacer("mode(attestees_seules)", "mode(complet)")).
alteration(remplacer("usage(normal)", "usage(essai)")).
alteration(remplacer("k_essai", "k_autre")).
alteration(remplacer("k_essai", "k_essa")).
alteration(remplacer("perimetre(p)", "perimetre(q)")).
alteration(remplacer("noyau 0.4", "noyau 0.5")).
alteration(remplacer("specification 0.3", "specification 0.2")).
alteration(remplacer(" ; usage(normal)", "")).
alteration(remplacer("noyau 0.4 ; specification 0.3", "specification 0.3 ; noyau 0.4")).
alteration(remplacer(" ; noyau", " ;  noyau")).
alteration(suffixe(" ")).
alteration(suffixe(" ; marque(x)")).
alteration(prefixe(" ")).
alteration(empreinte_seule).

alterer_chaine(remplacer(A, B), S0, S) :- once(sub_string(S0, Av, L, Ap, A)), string_length(A, L),
    sub_string(S0, 0, Av, _, P), sub_string(S0, _, Ap, 0, Q), atomics_to_string([P, B, Q], S).
alterer_chaine(suffixe(X), S0, S) :- string_concat(S0, X, S).
alterer_chaine(prefixe(X), S0, S) :- string_concat(X, S0, S).
alterer_chaine(empreinte_seule, S0, S) :- once(sub_string(S0, B, _, _, "empreinte(")), sub_string(S0, B, _, 0, S).

alterer_doc(A, D0, D) :- alterer_chaine(A, D0.versions.k, S), changer_version(k, S, D0, D).
alterer(A, premiere, [X0, Y], [X, Y]) :- alterer_doc(A, X0, X).
alterer(A, seconde, [X, Y0], [X, Y]) :- alterer_doc(A, Y0, Y).
alterer(A, toutes, L0, L) :- maplist(alterer_doc(A), L0, L).

cas_g5(G, I, Att) :-
    base_scellee(T1, T2, L1, L2),
    (   maybe(0.5) -> Att = 0, X1 = L1, X2 = L2, D = aucune, Noms = []
    ;   Att = 1, findall(A, alteration(A), As), random_member(A, As), random_member(P, [1, 2]),
        random_member(Q, [premiere, seconde, toutes]), D = A-P-Q,
        nom_passe(P, Np), nom_d_alteration(Q, Np, N0), Noms = [N0],
        ( P == 1 -> alterer(A, Q, L1, X1), X2 = L2 ; X1 = L1, alterer(A, Q, L2, X2) ) ),
    permuter_et_reporter(T1, P1, X1, Y1), permuter_et_reporter(T2, P2, X2, Y2),
    lancer_r6(Y1, termes(P1), Y2, termes(P2), res(Code, Err, Presente, _, _, _)),
    ( Att == 0 -> PA = true ; PA = false ),
    (   Code-Presente == Att-PA, ( Noms = [N] -> erreur_de_fusion(Err, E), subsumes_term(N, E) ; true )
    ->  true
    ;   echec_du_cas(G, I, g5(D, attendu(Att, Noms), observe(Code, Presente, Err))) ).

% l'ordre des termes est indifférent : permuter, re-sceller, et porter la nouvelle empreinte dans les lignes (altérées ou non)
permuter_et_reporter(T0, T, L0, L) :-
    sceller(T0, S0), empreinte_de(S0, H0),
    exclude(est_empreinte_k, S0, C0), random_permutation(C0, C), sceller(C, T), empreinte_de(T, H),
    maplist(reporter(H0, H), L0, L).
reporter(H0, H, D0, D) :-
    get_dict(versions, D0, V), get_dict(k, V, S0), atomic_list_concat(Parts, H0, S0), !,
    atomic_list_concat(Parts, H, A), atom_string(A, S), changer_version(k, S, D0, D).

% la référence de G4, sur des manifestes : les termes comparés comme ensembles ; les fichiers propres à une passe sont au plus
% un de chaque côté, autant des deux, et de rédaction
entrees_egales_ref(T1, T2) :-
    familles_comparees(Fs),
    findall(X, ( member(X, T1), functor(X, F, _), F \== fichier, memberchk(F, Fs) ), A0), sort(A0, A),
    findall(Y, ( member(Y, T2), functor(Y, F2, _), F2 \== fichier, memberchk(F2, Fs) ), B0), sort(B0, B),
    A == B,
    fichiers_de(T1, F1), fichiers_de(T2, F2s), ord_subtract(F1, F2s, P1), ord_subtract(F2s, F1, P2),
    length(P1, N), length(P2, N), N =< 1,
    forall(( member(fichier(_, R, _, _, _), P1) ; member(fichier(_, R, _, _, _), P2) ), R == redaction).
fichiers_de(T, Fs) :- findall(X, ( member(X, T), X = fichier(_, _, _, _, _) ), L), sort(L, Fs).

% une modification au hasard ; regle_pivot_dbnary est laissée à G1, les termes exigés ne sont ni retirés ni répétés
modification_r7(T0, T) :-
    random_between(1, 4, S),
    (   S =:= 1
    ->  findall(M, mutation_comparee(M), Ms0), exclude([F-_]>>(F == regle_pivot_dbnary), Ms0, Ms),
        random_member(M, Ms), ( appliquer(M, 2, T0, T) -> true ; T = T0 )
    ;   S =:= 2
    ->  findall(M, mutation_non_comparee(M), Ms), random_member(M, Ms), ( appliquer(M, 2, T0, T) -> true ; T = T0 )
    ;   S =:= 3
    ->  random_member(Op, [redaction_en_plus, retrait_index, retrait_licence, comptes_en_plus, index_repete]),
        operation_r7(Op, T0, T)
    ;   T = T0 ).
operation_r7(redaction_en_plus, T, [fichier('f:redaction:e.pl', redaction, 'e.pl', h_e, 1)|T]).
operation_r7(retrait_index, T0, T) :- ( select(index(_, _, _, _), T0, T) -> true ; T = T0 ).
operation_r7(retrait_licence, T0, T) :- ( select(licence(_, _, _, _, _), T0, T) -> true ; T = T0 ).
operation_r7(comptes_en_plus, T, [comptes(c_deux, 2)|T]).
operation_r7(index_repete, T, [X|T]) :- ( memberchk(index(A, B, C, D), T) -> X = index(A, B, C, D) ; X = comptes(c_trois, 3) ).

cas_g4(G, I, Att) :-
    base_r7(1, B1), base_r7(2, B2), random_between(0, 2, Nm), length(Ms, Nm),
    foldl([_, Ta, Tb]>>modification_r7(Ta, Tb), Ms, B2, M2), random_permutation(B1, T1), random_permutation(M2, T2),
    ( entrees_egales_ref(T1, T2) -> Att = accepte, CA = 0, PA = true ; Att = refus, CA = 1, PA = false ),
    lancer_r7(T1, T2, res(Code, Err, Presente, _, _, _)),
    (   Code-Presente == CA-PA, ( Att == refus -> contient(Err, "fusion_rangs : entrees_de_k_differentes(") ; true )
    ->  true
    ;   echec_du_cas(G, I, g4(k2(M2), attendu(Att), observe(Code, Presente, Err))) ).

% --- intégration : trois documents des sorties réelles, les manifestes réels (lecture seule) ----------------------------
% Les données sont hors du dépôt ; absentes, le groupe n'est pas exécuté (CI) et un avis explicite le dit au chargement.
donnees_rangs(D) :- ( getenv('OEDIPAMAAS_DONNEES_RANGS', D) -> true ; D = '/home/user/donnees/modes_2612/essai' ).
donnees_reelles_presentes :-
    donnees_rangs(D),
    forall(member(F, ['/k1/manifeste.pl', '/k2/manifeste.pl', '/commande1/s.jsonl', '/commande2/s.jsonl']),
           ( atom_concat(D, F, P), exists_file(P) )).

extraire(Source, N, Dest) :-
    setup_call_cleanup(open(Source, read, I, [encoding(utf8)]),
        setup_call_cleanup(open(Dest, write, O, [encoding(utf8)]),
            forall(between(1, N, _), ( read_line_to_string(I, L), L \== end_of_file, format(O, "~s~n", [L]) )),
            close(O)),
        close(I)).

% essai_reel(+PasseK1, +PasseK2, -Code, -Err, -SortiePresente, -RapportPresent, -Ids1, -IdsFusion)
essai_reel(A, B, Code, Err, Presente, Rapport, Ids1, Ids) :-
    avec_dossier(Dos, essai_reel_dans(Dos, A, B, Code, Err, Presente, Rapport, Ids1, Ids)).
essai_reel_dans(Dos, A, B, Code, Err, Presente, Rapport, Ids1, Ids) :-
    donnees_rangs(D),
    directory_file_path(Dos, 's1.jsonl', F1), directory_file_path(Dos, 's2.jsonl', F2),
    directory_file_path(Dos, 'f.jsonl', F), directory_file_path(Dos, 'r.json', R),
    atom_concat(D, '/commande1/s.jsonl', S1), atom_concat(D, '/commande2/s.jsonl', S2),
    extraire(S1, 3, F1), extraire(S2, 3, F2),
    atomic_list_concat([D, '/k', A], K1), atomic_list_concat([D, '/k', B], K2),
    lancer_outil(['--passe1', F1, '--k1', K1, '--passe2', F2, '--k2', K2, '--sortie', F, '--rapport', R], Code, Err),
    ( exists_file(F) -> Presente = true ; Presente = false ), ( exists_file(R) -> Rapport = true ; Rapport = false ),
    lire_jsonl(F1, L1), findall(I, ( member(X, L1), I = X.document ), Ids1),
    ( Presente == true -> lire_jsonl(F, Fs), findall(J, ( member(Y, Fs), J = Y.document ), Ids) ; Ids = [] ).

:- (   donnees_reelles_presentes -> true
   ;   donnees_rangs(D), format(user_error, "test_rangs_spec : rangs_revision_7_reel NON EXÉCUTÉ, données réelles absentes (~w)~n", [D]) ).

:- begin_tests(rangs_revision_7_reel, [condition(donnees_reelles_presentes)]).

test(trois_documents_reels_acceptes) :-
    essai_reel(1, 2, Code, Err, Presente, Rapport, Ids1, Ids),
    ( Code == 0 -> true ; format(user_error, "refus inattendu : ~w~n", [Err]) ),
    assertion(Code-Presente-Rapport == 0-true-true), assertion(length(Ids1, 3)), assertion(Ids == Ids1).

test(manifestes_reels_inverses_refuses) :-
    essai_reel(2, 1, Code, Err, Presente, Rapport, _, _),
    assertion(Code-Presente-Rapport == 1-false-false),
    erreur_attendue(manifeste_inattendu(passe_1, _, pivot_rang_2(visible_marque), attendu(cache)), Err).

:- end_tests(rangs_revision_7_reel).
