% La garde mécanique sur les familles à branche, écrite d'après docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md § 16.2 (que le § 17.4
% maintient), sans lire l'implémentation. La règle :
%   - controler_entree/1 refuse toute entrée famille_justifiee(Sig, LQ) dont la chaîne Sig contient la sous-chaîne « relationnelle( » ;
%   - l'erreur est domain_error(famille_sans_branche, E), E l'entrée entière ;
%   - elle est levée après le contrôle de forme et avant celui de signature_valide/1 ;
%   - elle n'est jamais ignorée : la politique entière est refusée, et rien ne se certifie par elle ;
%   - une politique sans entrée à branche se comporte exactement comme avant.
% Sans base. Graine des générateurs : 2712, et une graine variable, reproductible par OEDIPAMAAS_GRAINE_GARDE.
% La même garde vaut pour les attestations de version (§ 16.2, dernière phrase ; PR 176 ; mineur M1 de la revue) :
% versions_libelle:controler_entree/1, groupes garde_versions_*.
% Le § 17.3 a tranché le choix (a) ; la garde reste (§ 17.4) et se lèvera quand les signatures porteront la distinction des entités :
% ce fichier se revoit alors.
:- encoding(utf8).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(crypto)).
:- use_module('../../oedipamaas/socle/signature_famille').
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module('../../oedipamaas/socle/versions_libelle', []).

% --- Aides ------------------------------------------------------------------------------------------------------------------------

% une clause de familles_justifiees/1 par liste ; toutes retirées à la sortie, succès, échec ou erreur
avec_clauses(Listes, Goal) :-
    setup_call_cleanup(maplist([L, R]>>assertz(codage:familles_justifiees(L), R), Listes, Refs),
                       once(Goal),
                       maplist(erase, Refs)).
avec_politique(Entrees, Goal) :- avec_clauses([Entrees], Goal).

issue(Goal, Issue) :- catch(( Goal -> Issue = vrai ; Issue = faux ), error(E, _), Issue = erreur(E)).

refus_de_branche(E, erreur(domain_error(famille_sans_branche, E2))) :- E2 =@= E.

% toutes les voies qui lisent la politique : chacune doit lever le refus de l'entrée E, quelle que soit la demande
voie(entrees,         codage:familles_de_la_politique(_)).
voie(appartenance,    codage:famille_justifiee("signature(classe,type(v1,w1))", en)).
voie(requete,         codage:famille_de_requete_justifiee(classe/1/[[type]], requete(n, type(v(x), lion)), en)).
voie(sortie_du_noyau, sortie_noyau:politique_du_noyau(_)).

toutes_les_voies_refusent(Listes, E) :-
    forall(voie(Nom, Goal),
           ( avec_clauses(Listes, issue(Goal, I)),
             assertion(( refus_de_branche(E, I) -> true
                       ; format(user_error, "~Nvoie ~w, politique ~q : ~q~n", [Nom, Listes, I]), fail )) )).

% signatures sans branche, reprises de test_signature_politique_impl.pl (signature_de_main/3 et membres écrits)
sig_valide(classe, type(v(x), lion), "signature(classe,type(v1,w1))").
sig_valide(scene, et([type(v(q), a), nom(v(p), [b, c]), relation(v(p), of, v(q))]),
           "signature(scene,et([nom(v1,w1),type(v2,w2),relation(v1,of,v2)]))").

% signature à branche canonique, reprise de test_signature_politique_impl.pl (test forme_ecrite)
sig_branche("signature(individu,ou([nom(v1,w1),relationnelle(v1,r(pluriel,w2,[w2],w1),v2,[type(v1,w2),ou([relation(v1,'\\'s',v2),relation(v1,of,v2)]),nom(v2,w3)])]))").
requete_branche(requete(n, ou([nom(v(p), ['SONS OF NOAH']),
                               relationnelle(v(p), r(pluriel, son, [son], ['SONS OF NOAH']), v(dr_x1),
                                             [type(v(p), son),
                                              ou([relation(v(p), '\'s', v(dr_x1)), relation(v(p), of, v(dr_x1))]),
                                              nom(v(dr_x1), ['NOAH'])])]))).

entree_branche(famille_justifiee(S, en)) :- sig_branche(S).
entrees_valides(Es) :- findall(E, ( sig_valide(_, F, S), member(L, [en, fr]), entree_de(F, S, L, E) ), Es).

% protocole 1.10 (spécification de l'identité, A.2) : une signature dont une sélection porte deux variables non identifiées ne
% s'approuve qu'avec un régime d'identité (arité 3). Calculé ici d'après la requête (ni événement, ni meme/2, ni distincts/2 dans ce
% fichier), sans le module du moteur : un « et » réunit les variables de ses atomes, un « ou » les garde séparées
entree_de(F, S, L, E) :-
    (   deux_variables(F) -> E = famille_justifiee(S, L, coreference_comprise) ; E = famille_justifiee(S, L) ).
deux_variables(ou(Fs)) :- !, member(F, Fs), deux_variables(F), !.
deux_variables(et(Fs)) :- !,
    ( memberchk(ou(_), Fs) -> domain_error(et_sans_ou, et(Fs)) ; true ),       % forme que cette aide ne sait pas lire : jamais en silence
    variables_de(Fs, [_, _|_]).
deux_variables(A) :- variables_de(A, [_, _|_]).
variables_de(T, Vs) :- findall(X, ( sub_term(V, T), nonvar(V), V = v(X) ), Xs), sort(Xs, Vs).

sha256_canonique(Terme, H) :-
    with_output_to(string(S), write_canonical(Terme)),
    crypto_data_hash(S, H0, [algorithm(sha256), encoding(utf8)]),
    string_concat("sha256:", H0, H).

% --- Le refus ---------------------------------------------------------------------------------------------------------------------

:- begin_tests(garde_refus).

% la prémisse : la signature reprise est bien canonique, à branche, et c'est celle de la requête ; seule la garde peut donc la refuser
test(premisse_la_signature_a_branche_est_canonique) :-
    sig_branche(S), requete_branche(Q), signature(individu, Q, S2),
    assertion(S2 == S), assertion(signature_valide(S)), assertion(sub_string(S, _, _, _, "relationnelle(")).

test(entree_a_branche_refusee_avec_l_entree_entiere,
     [ forall(member(L, [en, fr, essai, 'é', ''])), true ]) :-
    sig_branche(S), E = famille_justifiee(S, L),
    avec_politique([E], issue(codage:familles_de_la_politique(_), I)),
    assertion(refus_de_branche(E, I)).

test(toutes_les_voies_refusent_l_entree_seule) :-
    entree_branche(E), toutes_les_voies_refusent([[E]], E).

% la requête à branche elle-même, approuvée par sa propre signature : rien ne se certifie par elle
test(la_requete_a_branche_n_est_pas_justifiee_par_sa_signature) :-
    entree_branche(E), requete_branche(Q),
    avec_politique([E], issue(codage:famille_de_requete_justifiee(individu/1/[[type]], Q, en), I)),
    assertion(refus_de_branche(E, I)).

% limite : une chaîne qui contient la sous-chaîne sans être une signature canonique ; la garde passe avant signature_valide/1,
% l'erreur est donc celle de la garde, et non domain_error(signature_de_famille, _)
test(la_garde_passe_avant_signature_valide,
     [ forall(member(S, [ "relationnelle(", "n'importe quoi relationnelle( suite", "signature(classe,relationnelle(",
                          "signature(individu,relationnelle(v1))", "xrelationnelle(x", "é relationnelle(é",
                          "signature(classe,ou([nom(v1,w1),relationnelle(v1,r(pluriel,son,w3,w1),v2,[])]))" ])) ]) :-
    assertion(\+ signature_valide(S)),
    E = famille_justifiee(S, en),
    avec_politique([E], issue(codage:familles_de_la_politique(_), I)),
    assertion(refus_de_branche(E, I)).

% limite : la règle est textuelle (« la chaîne Sig contient la sous-chaîne »). Un mot de relation entre apostrophes qui la porte est
% refusé aussi, sans branche dans la requête : du côté prudent.
test(la_regle_est_celle_de_la_sous_chaine) :-
    signature(classe, requete(n, relation(v(x), 'relationnelle(', v(y))), S),
    assertion(sub_string(S, _, _, _, "relationnelle(")), assertion(signature_valide(S)),
    E = famille_justifiee(S, en),
    avec_politique([E], issue(codage:familles_de_la_politique(_), I)),
    assertion(refus_de_branche(E, I)).

:- end_tests(garde_refus).

% --- Négatifs : sans la sous-chaîne, le comportement d'avant ----------------------------------------------------------------------

:- begin_tests(garde_negatifs).

% « presque » la sous-chaîne, dans des chaînes qui ne sont pas des signatures : l'erreur reste celle de signature_valide/1
test(presque_la_sous_chaine_garde_l_erreur_de_signature,
     [ forall(member(S, [ "relationnelle", "relationnelle (", "Relationnelle(", "RELATIONNELLE(", "relationelle(",
                          "relationnel(", "relationnelle)", "relationnelle[", "signature(classe,relation(v1))" ])) ]) :-
    E = famille_justifiee(S, en),
    avec_politique([E], issue(codage:familles_de_la_politique(_), I)),
    assertion(I == erreur(domain_error(signature_de_famille, E))).

% le mot « relationnelle » seul dans une signature canonique (ici un mot de relation) : elle est approuvée comme avant
test(le_mot_sans_parenthese_est_approuve) :-
    Q = requete(n, relation(v(x), relationnelle, v(y))),
    signature(classe, Q, S), assertion(sub_string(S, _, _, _, "relationnelle")),
    E = famille_justifiee(S, en, coreference_comprise),                   % deux variables : un régime est exigé (1.10)
    avec_politique([E],
                   ( issue(codage:familles_de_la_politique(Es), I),
                     issue(codage:famille_de_requete_justifiee(classe/1/[[type]], Q, en), J) )),
    assertion(I == vrai), assertion(J == vrai), assertion(Es == [E]).

:- end_tests(garde_negatifs).

% --- La forme d'abord -------------------------------------------------------------------------------------------------------------

% des entrées mal formées qui portent la sous-chaîne
mal_formee(E) :- sig_branche(S), member(L, [_, f(x), "en", 1, []]), E = famille_justifiee(S, L).
mal_formee(famille_justifiee(A, en)) :- sig_branche(S), atom_string(A, S).
mal_formee(famille_justifiee(Cs, en)) :- sig_branche(S), string_codes(S, Cs).
mal_formee(famille_justifiee(T, en)) :- sig_branche(S), term_string(T, S).
mal_formee(famille_justifiee(S, en, x, y)) :- sig_branche(S).        % l'arité 3 est admise depuis le protocole 1.10 (test suivant)
mal_formee(famille_justifiee(S)) :- sig_branche(S).
mal_formee(famille(S, en)) :- sig_branche(S).
mal_formee(S) :- sig_branche(S).
mal_formee(scene/1/["relationnelle("]).

:- begin_tests(garde_apres_la_forme).

test(entree_mal_formee_garde_son_erreur, [forall(mal_formee(E))]) :-
    avec_politique([E], issue(codage:familles_de_la_politique(_), I)),
    assertion(( I = erreur(domain_error(famille_justifiee, E2)), E2 =@= E )).

% protocole 1.10 : l'arité 3 est une forme connue ; une signature à branche y est refusée par la garde, quel que soit le régime
test(arite_3_refusee_par_la_garde, [forall(member(R, [classes_distinctes, coreference_comprise, x]))]) :-
    sig_branche(S), E = famille_justifiee(S, en, R),
    toutes_les_voies_refusent([[E]], E).

% le contrôle de forme reste inchangé sans la sous-chaîne
test(entree_mal_formee_sans_branche_inchangee,
     [ forall(member(E, [ scene/1/[[type]], famille_justifiee("s", _), famille_justifiee(s, en), famille_justifiee("s", "en") ])) ]) :-
    avec_politique([E], issue(codage:familles_de_la_politique(_), I)),
    assertion(( I = erreur(domain_error(famille_justifiee, E2)), E2 =@= E )).

% limite : une entrée mal formée et une entrée à branche ensemble. La spécification ne fixe pas laquelle est signalée ; la
% politique est refusée par l'une des deux erreurs, jamais lue
test(mal_formee_et_a_branche_ensemble_refusees) :-
    entree_branche(B), M = famille_justifiee("s", "en"),
    forall(member(Es, [[B, M], [M, B]]),
           ( avec_politique(Es, issue(codage:familles_de_la_politique(_), I)),
             assertion(( refus_de_branche(B, I) ; I == erreur(domain_error(famille_justifiee, M)) )) )).

:- end_tests(garde_apres_la_forme).

% --- Toute la politique est refusée -----------------------------------------------------------------------------------------------

:- begin_tests(garde_politique_entiere).

% témoin positif : les mêmes entrées valides, sans l'entrée à branche, sont acceptées
test(les_entrees_valides_seules_sont_acceptees) :-
    entrees_valides(Vs), sort(Vs, Attendu),
    avec_politique(Vs, issue(codage:familles_de_la_politique(Es), I)),
    assertion(I == vrai), assertion(Es == Attendu).

test(mele_dans_une_clause, [forall(member(Place, [tete, milieu, queue]))]) :-
    entrees_valides([V1|Vr]), entree_branche(B),
    (   Place == tete -> Es = [B, V1|Vr] ; Place == milieu -> Es = [V1, B|Vr] ; append([V1|Vr], [B], Es) ),
    toutes_les_voies_refusent([Es], B).

% les entrées valides dans une clause, l'entrée à branche dans une autre : la politique est leur réunion
test(mele_entre_deux_clauses, [forall(member(Ordre, [avant, apres]))]) :-
    entrees_valides(Vs), entree_branche(B),
    (   Ordre == avant -> Listes = [[B], Vs] ; Listes = [Vs, [B]] ),
    toutes_les_voies_refusent(Listes, B).

% l'entrée à branche triée après toutes les autres (« zzz ») : elle n'est pas sautée pour autant
test(entree_a_branche_triee_en_dernier) :-
    entrees_valides(Vs), B = famille_justifiee("zzz relationnelle(", en, classes_distinctes),     % arité 3 : triée après les arités 2
    append(Vs, [B], Es), sort(Es, Triees), assertion(last(Triees, B)),
    toutes_les_voies_refusent([Es], B).

% la requête dont la signature est approuvée dans la même politique n'est pas justifiée : erreur, ni succès ni échec muet
test(aucune_certification_par_la_politique_refusee) :-
    sig_valide(Type, F, S), entree_de(F, S, en, V), entree_branche(B),
    avec_politique([V, B],
                   issue(codage:famille_de_requete_justifiee(Type/1/[[type]], requete(p, F), en), I)),
    assertion(refus_de_branche(B, I)).

% la clause fautive retirée, la politique sert de nouveau : le refus ne laisse pas d'état
test(apres_le_refus_la_politique_valide_sert) :-
    sig_valide(Type, F, S), entree_de(F, S, en, V), entree_branche(B),
    avec_politique([V, B], issue(codage:familles_de_la_politique(_), I)),
    avec_politique([V],
                   issue(codage:famille_de_requete_justifiee(Type/1/[[type]], requete(p, F), en), J)),
    assertion(refus_de_branche(B, I)), assertion(J == vrai).

:- end_tests(garde_politique_entiere).

% --- Une politique sans entrée à branche, comme avant -----------------------------------------------------------------------------

:- begin_tests(garde_sans_branche).

test(signature_connue_approuvee_dans_sa_langue_seulement, [forall(sig_valide(Type, F, S))]) :-
    entree_de(F, S, en, E),
    avec_politique([E],
                   ( assertion(codage:familles_de_la_politique([E])),
                     assertion(codage:famille_justifiee(S, en)),
                     assertion(\+ codage:famille_justifiee(S, fr)),
                     assertion(codage:famille_de_requete_justifiee(Type/1/[[type]], requete(p, F), en)),
                     assertion(\+ codage:famille_de_requete_justifiee(Type/1/[[type]], requete(p, F), fr)),
                     assertion(\+ codage:famille_de_requete_justifiee(reference, requete(p, F), en)) )).

% empreintes : la forme de write_canonical (spécification v0.2.1, reprise de test_signature_politique_impl.pl)
test(sortie_du_noyau_inchangee) :-
    S = "signature(classe,type(v1,w1))", E = famille_justifiee(S, en),
    avec_politique([E], sortie_noyau:politique_du_noyau(P)),
    get_dict(familles, P, [F]), get_dict(langue, F, L), get_dict(empreinte, F, HF), get_dict(empreinte, P, H),
    sha256_canonique((S, en), AttF), sha256_canonique([E], Att),
    assertion(L == "en"), assertion(HF == AttF), assertion(H == Att),
    get_dict(identifiant, P, Id), assertion(Id \== "aucune").

% la requête à branche sous une politique sans branche : non justifiée, sans erreur (la garde porte sur la politique)
test(requete_a_branche_sous_politique_sans_branche) :-
    requete_branche(Q), entrees_valides(Vs),
    avec_politique(Vs, issue(codage:famille_de_requete_justifiee(individu/1/[[type]], Q, en), I)),
    assertion(I == faux).

test(autres_erreurs_de_politique_inchangees) :-
    A = famille_justifiee("signature(classe,type(v1,lion))", en),
    avec_politique([A], issue(codage:familles_de_la_politique(_), I)),
    assertion(I == erreur(domain_error(signature_de_famille, A))).

:- end_tests(garde_sans_branche).

% --- La politique vide ------------------------------------------------------------------------------------------------------------

:- begin_tests(garde_politique_vide).

test(vide, [forall(member(Listes, [[], [[]], [[], []]]))]) :-
    requete_branche(QB), Q = requete(n, type(v(x), lion)),
    avec_clauses(Listes,
                 ( assertion(codage:familles_de_la_politique([])),
                   assertion(\+ codage:famille_justifiee("signature(classe,type(v1,w1))", en)),
                   assertion(\+ codage:famille_de_requete_justifiee(classe/1/[[type]], Q, en)),
                   assertion(\+ codage:famille_de_requete_justifiee(individu/1/[[type]], QB, en)),
                   % liste vide : échec sans contrôle de la langue
                   assertion(\+ codage:famille_de_requete_justifiee(classe/1/[[type]], Q, _)),
                   sortie_noyau:politique_du_noyau(P) )),
    empreinte_signature("[]", H0),
    get_dict(identifiant, P, I), get_dict(familles, P, Fs), get_dict(empreinte, P, H),
    assertion(I-Fs-H == "aucune"-[]-H0).

:- end_tests(garde_politique_vide).

% --- Générateurs ------------------------------------------------------------------------------------------------------------------

lemme(W) :- random_member(W, [son, daughter, wife, martyr, lion]).
cles(Ks) :- random_member(Ks, [['NOAH'], ['LOT'], ['NOAH\'S SONS', 'SONS OF NOAH'], ['ADAM', 'ADAMO']]).
marque(v(P), v(X), D) :-
    random_member(M, [of, '\'s', de]),
    (   maybe(0.5) -> D = relation(v(P), M, v(X)) ; D = ou([relation(v(P), of, v(X)), relation(v(P), '\'s', v(X))]) ).

branche(P, X, relationnelle(v(P), r(Nb, T, Ts, Ks), v(X), [type(v(P), T), D, nom(v(X), KsX)])) :-
    random_member(Nb, [singulier, pluriel]), lemme(T), cles(Ks), cles(KsX),
    random_between(1, 3, N), length(Ts, N), maplist(lemme, Ts),
    marque(v(P), v(X), D).

requete_a_branche(Q) :-
    branche(p, dr_x1, B1), B1 = relationnelle(_, r(_, _, _, Ks), _, _),
    ( maybe(0.3) -> branche(p, dr_x2, B2), Bs = [B1, B2] ; Bs = [B1] ),
    Ou = ou([nom(v(p), Ks)|Bs]),
    ( maybe(0.5) -> lemme(W), F = et([Ou, type(v(q), W)]) ; F = Ou ),
    Q = requete(n, F).

atome(type(v(X), W)) :- random_member(X, [a, b, c]), lemme(W).
atome(propriete(v(X), W)) :- random_member(X, [a, b, c]), lemme(W).
atome(nom(v(X), Ks)) :- random_member(X, [a, b, c]), cles(Ks).
atome(relation(v(X), M, v(Y))) :- random_member(X, [a, b, c]), random_member(Y, [a, b, c]), random_member(M, [of, '\'s', de]).
atome_alea(A) :- findall(C, clause(atome(C), _), Cs), random_member(A, Cs), atome(A), !.

requete_sans_branche(requete(n, F)) :-
    random_between(1, 4, N), length(As, N), maplist(atome_alea, As),
    (   As = [F] -> true ; maybe(0.5) -> F = et(As) ; F = ou(As) ).

langue(L) :- random_member(L, [en, fr, essai, 'é']).

entree_a_branche_alea(famille_justifiee(S, L)) :- requete_a_branche(Q), signature(individu, Q, S), langue(L).
entree_valide_alea(Q-E) :- requete_sans_branche(Q), signature(scene, Q, S), langue(L), Q = requete(_, F), entree_de(F, S, L, E).

% une chaîne quelconque autour de la sous-chaîne (la garde ne lit pas la signature, elle cherche la sous-chaîne)
chaine_piegee(S) :-
    bruit(A), bruit(B), atomics_to_string([A, "relationnelle(", B], S).
bruit(S) :-
    random_between(0, 12, N), length(Cs, N),
    maplist([C]>>random_member(C, ['a', 'r', '(', ')', '[', ']', ',', ' ', '\'', '"', 'é', 'v', '1', 'w', '%', '.']), Cs),
    atomic_list_concat(Cs, A), atom_string(A, S).

eclater([], []) :- !.
eclater(Es, [C|Cs]) :- length(Es, N), random_between(1, N, K), length(C, K), append(C, R, Es), eclater(R, Cs).

un_cas :-
    random_between(1, 3, NB), length(Bs, NB), maplist(entree_a_branche_alea, Bs),
    random_between(0, 4, NV), length(QVs, NV), maplist(entree_valide_alea, QVs),
    pairs_values(QVs, Vs),
    % prémisses : les entrées à branche portent la sous-chaîne et sont canoniques, les autres ne la portent pas
    forall(member(famille_justifiee(S, _), Bs),
           ( assertion(sub_string(S, _, _, _, "relationnelle(")), assertion(signature_valide(S)) )),
    forall(( member(V2, Vs), arg(1, V2, S2) ), assertion(\+ sub_string(S2, _, _, _, "relationnelle("))),
    % sans les entrées à branche : acceptée, triée, chaque requête justifiée dans sa langue
    sort(Vs, Triees),
    avec_politique(Vs,
                   ( issue(codage:familles_de_la_politique(Es), I0), assertion(I0-Es == vrai-Triees),
                     forall(( member(Q-V3, QVs), arg(2, V3, L) ),
                            assertion(codage:famille_de_requete_justifiee(scene/1/[[type]], Q, L))) )),
    % avec elles, mêlées au hasard en une ou plusieurs clauses : refusée par l'une d'elles, sur les deux voies générales
    append(Bs, Vs, Toutes0), random_permutation(Toutes0, Toutes), eclater(Toutes, Listes),
    forall(member(Goal, [codage:familles_de_la_politique(_), sortie_noyau:politique_du_noyau(_)]),
           ( avec_clauses(Listes, issue(Goal, I)),
             assertion(( member(B, Bs), refus_de_branche(B, I)
                       ; format(user_error, "~Npolitique ~q : ~q~n", [Listes, I]), fail )) )),
    % une chaîne quelconque qui porte la sous-chaîne
    chaine_piegee(P), langue(LP), EP = famille_justifiee(P, LP),
    avec_politique([EP], issue(codage:familles_de_la_politique(_), IP)),
    assertion(( refus_de_branche(EP, IP) -> true ; format(user_error, "~Nentrée ~q : ~q~n", [EP, IP]), fail )).

campagne(Graine, N) :- set_random(seed(Graine)), forall(between(1, N, _), un_cas).

% une variable posée mais illisible est une erreur, pas un repli silencieux
graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE_GARDE', A), A \== ''
    ->  ( atom_number(A, G), integer(G) -> true ; domain_error('OEDIPAMAAS_GRAINE_GARDE : un entier', A) )
    ;   get_time(T), G is truncate(T * 1000) mod 1000000 ),
    format(user_error, "~N% graine variable : OEDIPAMAAS_GRAINE_GARDE=~w~n", [G]).

:- begin_tests(garde_generateurs).

test(graine_fixee) :- campagne(2712, 100).
test(graine_variable) :- graine_variable(G), campagne(G, 100).

:- end_tests(garde_generateurs).

% --- Les attestations de version (§ 16.2, dernière phrase) ------------------------------------------------------------------------

attestation(S, L, version_attestee(S, L, notations(['Z1']), qualification(essai, '2027-01-01', reference))).

avec_attestations(Listes, Goal) :-
    setup_call_cleanup(maplist([L, R]>>assertz(versions_libelle:versions_attestees(L), R), Listes, Refs),
                       once(Goal),
                       maplist(erase, Refs)).

voie_versions(controle(E), versions_libelle:controler_entree(E)).
voie_versions(politique(E), avec_attestations([[E]], versions_libelle:politique_des_versions(_))).

refusee_par_la_garde(E) :-
    forall(voie_versions(Nom, Goal),
           ( arg(1, Nom, E), issue(Goal, I),
             assertion(( refus_de_branche(E, I) -> true ; format(user_error, "~Nvoie ~w : ~q~n", [Nom, I]), fail )) )).

:- begin_tests(garde_versions_refus).

test(attestation_a_signature_a_branche_refusee, [forall(member(L, [en, fr, essai]))]) :-
    sig_branche(S), attestation(S, L, E), refusee_par_la_garde(E).

% limite : la règle est textuelle, et la garde passe avant le contrôle de la signature
test(la_garde_passe_avant_signature_valide,
     [ forall(member(S, [ "relationnelle(", "signature(classe,relationnelle(", "x relationnelle( y" ])) ]) :-
    assertion(\+ signature_valide(S)), attestation(S, en, E), refusee_par_la_garde(E).

% toute la politique est refusée, entrées valides et exclusions comprises, dans une ou plusieurs clauses
test(politique_entiere_refusee, [forall(member(Place, [tete, queue, autre_clause]))]) :-
    findall(V, ( sig_valide(_, _, S0), attestation(S0, en, V) ), Vs),
    sig_branche(S), attestation(S, en, B),
    X = version_exclue('25F', en, source),
    (   Place == tete -> Listes = [[B, X|Vs]] ; Place == queue -> append([X|Vs], [B], L0), Listes = [L0]
    ;   Listes = [[X|Vs], [B]] ),
    avec_attestations(Listes, issue(versions_libelle:politique_des_versions(_), I)),
    assertion(refus_de_branche(B, I)).

:- end_tests(garde_versions_refus).

:- begin_tests(garde_versions_sans_branche).

test(signature_sans_branche_acceptee, [forall(( sig_valide(_, _, S), member(L, [en, fr]) ))]) :-
    attestation(S, L, E),
    assertion(versions_libelle:controler_entree(E)),
    avec_attestations([[E]], issue(versions_libelle:politique_des_versions(Es), I)),
    assertion(I == vrai), assertion(Es == [E]).

% le mot « relationnelle » sans la parenthèse n'est pas une branche
test(le_mot_sans_parenthese_est_accepte) :-
    signature(classe, requete(n, relation(v(x), relationnelle, v(y))), S),
    attestation(S, en, E), assertion(versions_libelle:controler_entree(E)).

% « presque » la sous-chaîne dans une chaîne qui n'est pas une signature : l'erreur reste celle de la signature
test(presque_la_sous_chaine,
     [ forall(member(S, [ "relationnelle", "relationnelle (", "Relationnelle(", "relationelle(" ])) ]) :-
    attestation(S, en, E), issue(versions_libelle:controler_entree(E), I),
    assertion(( I = erreur(domain_error(signature_de_famille, E2)), E2 =@= E )).

% limite : la garde vient après le contrôle de forme ; une entrée mal formée qui porte la sous-chaîne garde son erreur
test(entree_mal_formee, [forall(member(Q, [qualification(essai, '', reference), qualification(essai), aucune]))]) :-
    sig_branche(S), E = version_attestee(S, en, notations(['Z1']), Q),
    issue(versions_libelle:controler_entree(E), I),
    assertion(( I = erreur(domain_error(D, E2)), E2 =@= E, D \== famille_sans_branche )).

% limite : une exclusion de version n'est pas une attestation, elle n'a pas de signature
test(exclusion_inchangee) :-
    assertion(versions_libelle:controler_entree(version_exclue('25F', en, "relationnelle("))).

:- end_tests(garde_versions_sans_branche).

% --- Générateur : les attestations ------------------------------------------------------------------------------------------------

un_cas_de_version :-
    requete_a_branche(QB), signature(individu, QB, SB), langue(LB), attestation(SB, LB, B),
    requete_sans_branche(QV), signature(scene, QV, SV), langue(LV), attestation(SV, LV, V),
    assertion(sub_string(SB, _, _, _, "relationnelle(")), assertion(signature_valide(SB)),
    issue(versions_libelle:controler_entree(B), IB), assertion(refus_de_branche(B, IB)),
    issue(versions_libelle:controler_entree(V), IV), assertion(IV == vrai),
    chaine_piegee(P), attestation(P, LB, EP),
    issue(versions_libelle:controler_entree(EP), IP), assertion(refus_de_branche(EP, IP)).

campagne_versions(Graine, N) :- set_random(seed(Graine)), forall(between(1, N, _), un_cas_de_version).

:- begin_tests(garde_versions_generateurs).

test(graine_fixee) :- campagne_versions(2713, 60).
test(graine_variable) :- graine_variable(G), campagne_versions(G, 60).

:- end_tests(garde_versions_generateurs).
