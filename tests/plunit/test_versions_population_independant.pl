/*  TESTS INDÉPENDANTS de la « Population figée d'une attestation de version » (1/1/2027, v1 et section v1.1), écrits d'après
    SPEC_POPULATION.md (/home/user/donnees/versions_ver26_3112/) sans lire l'implémentation ; les attendus ne viennent jamais du
    code testé. Interface : versions_libelle (decision_des_versions/5, politique_des_versions/1), protocole (entree_de_version/2,
    identite_de_politique/6, valider_sortie/2), sortie_noyau:politique_du_noyau/1. Aucune base : notations et langues aa, bb fictives.

    GROUPES (préfixe vp_) :  vp_forme P1 ;  vp_decision P2 ;  vp_plafond P3 ;  vp_generatif P2 à P4 (graine) ;  vp_sortie P5 ;
    vp_garde_branche : docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md § 16.2.
    GRAINE : OEDIPAMAAS_GRAINE_VERSIONS_POPULATION (défaut 20270101), écrite sur la sortie d'erreur.

    CHOIX DE LECTURE (la spec ne tranche pas) :
      - « faits de blancs » (P1) comprend l'espace insécable (U+00A0).
      - P5 : une chaîne faite de blancs seuls dans `notations` n'est pas exigée refusée (« élément non chaîne ou vide »).  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(json)).
:- encoding(utf8).

:- dynamic iconclass:libelle/3.
:- dynamic defauts_ressource:defaut_ressource/4, defauts_ressource:defaut_ecarte/4.
:- dynamic requetes_index:requete_compilee/8.

:- use_module('../../oedipamaas/socle/versions_libelle').
:- use_module('../../oedipamaas/socle/signature_famille', [signature/3]).
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).

% ---- Le monde d'essai : w(Notations, Defauts, Entrees) ; n(N, Forme, EtatAA, EtatBB), Etat : compilee | partielle | sans | absent ;
% Defauts : N-L. La requête est toujours en aa.

vider :-
    retractall(iconclass:libelle(_, _, _)),
    retractall(defauts_ressource:defaut_ressource(_, _, _, _)),
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    retractall(versions_libelle:versions_attestees(_)).

requete(N, type, requete(N, type(v(x), arbre))).
requete(N, autre, requete(N, et([type(v(x), arbre), propriete(v(x), vert)]))).
sig(Forme, S) :- requete('Z', Forme, Q), signature(classe, Q, S).

att(Forme, L, Ns, Id, version_attestee(S, L, notations(Ns), qualification(Id, '2027-01-01', 'docs/essai.md'))) :- sig(Forme, S).
att(Ns, Id, E) :- att(type, aa, Ns, Id, E).

installer(w(Nots, Defs, Entrees)) :-
    vider,
    forall(member(L, [aa, bb]), assertz(iconclass:libelle('TEMOIN', L, temoin))),
    forall(member(Not, Nots), installer_notation(Not)),
    forall(member(N-L, Defs), assertz(defauts_ressource:defaut_ressource(N, L, 'RES-1', erreur_confirmee))),
    ( Entrees == [] -> true ; assertz(versions_libelle:versions_attestees(Entrees)) ).
installer_notation(n(N, Forme, A, B)) :-
    requete(N, Forme, Q),
    forall(( member(L-E, [aa-A, bb-B]), E \== absent ),
           (   assertz(iconclass:libelle(N, L, texte)),
               ( E == sans -> true ; assertz(requetes_index:requete_compilee(N, L, classe, Q, aucune, E, [], classe/1/[[type]])) )
           )).

% une et une seule décision ; un échec ou une seconde solution est un défaut
decision(N, Forme, D) :-
    requete(N, Forme, Q),
    findall(X, decision_des_versions(N, aa, classe, Q, X), Ds),
    ( Ds = [D] -> true ; throw(decision_non_unique(N, Ds)) ).
decision(N, D) :- decision(N, type, D).

% deux notations de même forme : présentes aussi en bb (qui bloque sans attestation), ou seules
deux_langues(N, n(N, type, compilee, compilee)).
seule(N, n(N, type, compilee, absent)).
bloquee(versions_non_etablies([bb-formalisee])).

% ---- P1 : la forme unique

q(qualification(id, '2027-01-01', 'docs/essai.md')).

% ordre standard des atomes : B (66) avant a (97), z (122) avant É (201)
mauvais_ns(Nom, Ns) :- member(Nom-Ns, [
    vide-[], non_trie-['Z2', 'Z1'], non_trie_ordre_standard_casse-[a, 'B'], non_trie_ordre_standard_accent-['É', z],
    doublon-['Z1', 'Z1'], doublon_plus_loin-['Z1', 'Z2', 'Z2'], element_chaine-["Z1"], element_chaine_apres_atome-['Z1', "Z2"],
    element_nombre-[12], element_compose-[f(x)], element_variable-[_], element_variable_apres_atome-['Z1', _],
    element_liste_vide-[[]], atome_vide-[''], atome_vide_parmi_d_autres-['', 'Z1'], atome_espace-[' '], atome_blancs-['\t\n '],
    atome_blanc_insecable-['\xa0\'], atome_blanc_parmi_d_autres-[' ', 'Z1'], variable-_, liste_partielle-['Z1'|_],
    liste_impropre-['Z1'|'Z2'], atome_au_lieu_de_liste-'Z1', chaine_au_lieu_de_liste-"Z1" ]).

mauvaise(Nom, version_attestee(S, aa, notations(Ns), Q)) :- mauvais_ns(Nom, Ns), sig(type, S), q(Q).
mauvaise(ancienne_forme_a_trois_arguments, version_attestee(S, aa, Q)) :- sig(type, S), q(Q).
mauvaise(ancienne_forme_a_exclusions, version_attestee(S, aa, [], Q)) :- sig(type, S), q(Q).
mauvaise(liste_sans_notations, version_attestee(S, aa, ['Z1'], Q)) :- sig(type, S), q(Q).
mauvaise(autre_foncteur, version_attestee(S, aa, population(['Z1']), Q)) :- sig(type, S), q(Q).
mauvaise(notations_deux_arguments, version_attestee(S, aa, notations(['Z1'], []), Q)) :- sig(type, S), q(Q).
mauvaise(ordre_des_arguments, version_attestee(S, aa, Q, notations(['Z1']))) :- sig(type, S), q(Q).
mauvaise(qualification_absente, version_attestee(S, aa, notations(['Z1']))) :- sig(type, S).
mauvaise(qualification_mal_formee, version_attestee(S, aa, notations(['Z1']), mesure)) :- sig(type, S).
mauvaise(langue_chaine, version_attestee(S, "aa", notations(['Z1']), Q)) :- sig(type, S), q(Q).
mauvaise(cinq_arguments, version_attestee(S, aa, notations(['Z1']), Q, extra)) :- sig(type, S), q(Q).

% refus(:But, +Entree) : But lève domain_error(entree_de_la_politique_des_versions, E), E variante de l'entrée fautive
:- meta_predicate refus(0, +, +).
refus(But, Nom, Entree) :-
    catch(( But -> R = admise ; R = echec ), error(F, _), R = leve(F)),
    assertion(( R = leve(domain_error(entree_de_la_politique_des_versions, E)), E =@= Entree -> true
              ; format(user_error, "~N~w : ~q~n", [Nom, R]), fail )).

bonne(['Z1']).
bonne(['11F(MARY)', '25F23(LION)', 'B', 'a', 'Éa', 'é(+1)']).
bonne(['A', 'A(+1)', 'A1', 'AA']).
bonne(['[]', 'a b']).                              % l'atome '[]' n'est pas [] ; un blanc intérieur ne vide pas un atome
bonne(Ns) :- numlist(1, 300, Is), findall(A, ( member(I, Is), atom_concat('N', I, A) ), As), sort(As, Ns).

:- begin_tests(vp_forme, [cleanup(vider)]).
test(forme_bonne_admise_et_rendue_telle_quelle, [forall(bonne(Ns))]) :-
    att(Ns, id, E), installer(w([], [], [E])),
    politique_des_versions(Es), assertion(Es == [E]).
test(politique_vide_et_exclusion_inchangees) :-
    installer(w([], [], [])), politique_des_versions(E0), assertion(E0 == []),
    installer(w([], [], [version_exclue('Z1', aa, src)])),
    politique_des_versions(E1), assertion(E1 == [version_exclue('Z1', aa, src)]).
% v1.1 : tri dans l'ordre standard des termes, l'arité met les exclusions avant les attestations, quel que soit l'ordre écrit
test(entrees_triees_exclusions_avant_les_attestations) :-
    att(['Z1'], id, A), X = version_exclue('Z2', aa, src), installer(w([], [], [A, X])),
    politique_des_versions(Es), assertion(Es == [X, A]).
test(forme_mauvaise_refusee_par_la_politique, [forall(mauvaise(Nom, E))]) :-
    installer(w([], [], [E])),
    refus(politique_des_versions(_), Nom, E).
% à côté d'une entrée valide qui couvre : la décision lève aussi, jamais d'entrée ignorée ni réparée
test(forme_mauvaise_jamais_ignoree_par_la_decision, [forall(mauvaise(Nom, E))]) :-
    att(['Z1'], 'Q-ok', Ok), deux_langues('Z1', N),
    installer(w([N], [], [Ok, E])),
    refus(decision('Z1', _), Nom, E).
test(forme_mauvaise_dans_une_seconde_clause_ou_une_autre_langue) :-
    att(['Z1'], 'Q-ok', Ok), att(type, bb, ['Z2', 'Z1'], 'Q-bb', E), deux_langues('Z1', N),
    installer(w([N], [], [Ok])), assertz(versions_libelle:versions_attestees([E])),
    refus(decision('Z1', _), autre_clause, E).
test(forme_mauvaise_refusee_par_la_sortie, [forall(member(Nom, [ancienne_forme_a_trois_arguments, vide, non_trie, doublon]))]) :-
    once(mauvaise(Nom, E)), installer(w([], [], [E])),
    refus(sortie_noyau:politique_du_noyau(_), Nom, E).

:- end_tests(vp_forme).

% ---- P2 : la décision

% deux attestations écrites dans l'ordre dit, en une liste ou en deux clauses
ecrire(ab, Ns, A, B) :- installer(w(Ns, [], [A, B])).
ecrire(ba, Ns, A, B) :- installer(w(Ns, [], [B, A])).
ecrire(clauses_ab, Ns, A, B) :- installer(w(Ns, [], [A])), assertz(versions_libelle:versions_attestees([B])).
ecrire(clauses_ba, Ns, A, B) :- installer(w(Ns, [], [B])), assertz(versions_libelle:versions_attestees([A])).

:- begin_tests(vp_decision, [cleanup(vider)]).
test(dans_la_liste_attestee) :-
    att(['Z1'], 'Q-1', A), deux_langues('Z1', N), installer(w([N], [], [A])),
    decision('Z1', D), assertion(D == versions_etablies(attestee('Q-1'))).
test(hors_liste_comme_sans_attestation) :-
    att(['Z1'], 'Q-1', A), deux_langues('Z2', N),
    installer(w([N], [], [])), decision('Z2', Sans),
    installer(w([N], [], [A])), decision('Z2', Avec),
    assertion(bloquee(Sans)), assertion(Avec == Sans).
test(hors_liste_et_seule_reste_seule) :-
    att(['Z1'], 'Q-1', A), seule('Z2', N), installer(w([N], [], [A])),
    decision('Z2', D), assertion(D == versions_etablies(seule)).
test(dans_la_liste_et_seule_est_attestee) :-
    att(['Z2'], 'Q-1', A), seule('Z2', N), installer(w([N], [], [A])),
    decision('Z2', D), assertion(D == versions_etablies(attestee('Q-1'))).
% limite : l'appartenance est l'égalité des atomes, ni préfixe, ni casse, ni qualificatif
test(notation_voisine_non_couverte, [forall(member(Autre, ['Z1(+1)', 'Z', 'Z11', 'z1']))]) :-
    att(['Z1'], 'Q-1', A), deux_langues(Autre, N), installer(w([N], [], [A])),
    decision(Autre, D), assertion(bloquee(D)).
test(notations_non_ascii_parentheses_majuscules, [forall(member(X, ['11F(MARY)', '25F23(LION)', 'B', 'a', 'Éa', 'é(+1)']))]) :-
    once(( bonne(Ns), memberchk('11F(MARY)', Ns) )), att(Ns, 'Q-1', A), deux_langues(X, N), installer(w([N], [], [A])),
    decision(X, D), assertion(D == versions_etablies(attestee('Q-1'))).
test(lq_non_formalisee_jamais_etablie_meme_listee, [forall(member(St, [partielle, sans]))]) :-
    att(['Z1'], 'Q-1', A), installer(w([n('Z1', type, St, absent)], [], [A])),
    decision('Z1', D), assertion(D = versions_non_etablies([aa-non_formalisee(_)])).
test(attestation_d_une_autre_langue_ne_couvre_pas) :-
    att(type, bb, ['Z1'], 'Q-bb', A), deux_langues('Z1', N), installer(w([N], [], [A])),
    decision('Z1', D), assertion(bloquee(D)).
test(deux_attestations_chacune_sa_population, [forall(member(Ordre, [liste, clauses]))]) :-
    att(['Z1'], 'Q-un', A1), att(['Z2'], 'Q-deux', A2),
    maplist(deux_langues, ['Z1', 'Z2', 'Z3'], Ns),
    ( Ordre == liste -> installer(w(Ns, [], [A1, A2])) ; installer(w(Ns, [], [A1])), assertz(versions_libelle:versions_attestees([A2])) ),
    decision('Z1', D1), decision('Z2', D2), decision('Z3', D3),
    assertion(D1 == versions_etablies(attestee('Q-un'))), assertion(D2 == versions_etablies(attestee('Q-deux'))),
    assertion(bloquee(D3)).
% la plus petite qualification est celle d'une attestation qui ne contient pas N : elle est sautée
test(la_plus_petite_qualification_sans_n_est_sautee) :-
    att(['A0'], 'Q-a', A1), att(['Z1'], 'Q-b', A2), deux_langues('Z1', N), installer(w([N], [], [A1, A2])),
    decision('Z1', D), assertion(D == versions_etablies(attestee('Q-b'))).
% v1.1, l'exemple de l'escalade : avec ['A0','Z1'] (trie avant ['Z1']) comme avec ['Z1','Z2'] (trie après), c'est Q-a
test(exemple_q_a_q_b_la_qualification_departage,
     [forall(( member(Ns, [['A0', 'Z1'], ['Z1', 'Z2']]), member(Ordre, [ab, ba, clauses_ab, clauses_ba]) ))]) :-
    att(['Z1'], 'Q-b', A), att(Ns, 'Q-a', B), deux_langues('Z1', N), ecrire(Ordre, [N], A, B),
    decision('Z1', D), assertion(D == versions_etablies(attestee('Q-a'))).
% limite : l'ordre standard des termes, pas un ordre numérique ni alphabétique sans casse
test(ordre_standard_des_qualifications,
     [forall(( member(Premier-Second, ['Q-10'-'Q-9', 'Z'-a]), member(Ordre, [ab, ba, clauses_ab, clauses_ba]) ))]) :-
    att(['Z1'], Premier, A), att(['Z1'], Second, B), deux_langues('Z1', N), ecrire(Ordre, [N], A, B),
    decision('Z1', D), assertion(D == versions_etablies(attestee(Premier))).

:- end_tests(vp_decision).

% ---- P3 : la liste est un plafond

:- begin_tests(vp_plafond, [cleanup(vider)]).
test(signature_autre_que_celle_de_l_entree_non_couverte) :-
    att(['Z1', 'Z2'], 'Q-1', A),
    installer(w([n('Z1', autre, compilee, compilee), n('Z2', autre, compilee, absent)], [], [A])),
    decision('Z1', autre, D1), decision('Z2', autre, D2),
    assertion(bloquee(D1)), assertion(D2 == versions_etablies(seule)).
test(notations_absentes_de_l_edition_ou_non_compilees_sans_erreur) :-
    att(['0FANTOME', 'Z1', 'Z2', 'Z3'], 'Q-1', A),
    installer(w([n('Z1', type, compilee, compilee), n('Z2', type, sans, compilee), n('Z3', type, partielle, absent)], [], [A])),
    politique_des_versions(Es), assertion(Es == [A]),
    decision('0FANTOME', D0), decision('Z1', D1), decision('Z2', D2), decision('Z3', D3),
    assertion(D0 == versions_non_etablies([aa-absente])),
    assertion(D1 == versions_etablies(attestee('Q-1'))),
    assertion(D2 = versions_non_etablies(_)), assertion(D3 = versions_non_etablies([aa-non_formalisee(partielle)])).
test(exclusion_et_defaut_priment, [forall(( member(Bb, [compilee, absent]), member(Defs-Excl, [['Z1'-aa]-[], []-[version_exclue('Z1', aa, src)]]) ))]) :-
    att(['Z1'], 'Q-1', A), installer(w([n('Z1', type, compilee, Bb)], Defs, [A|Excl])),
    decision('Z1', D), assertion(D = versions_non_etablies(_)), D = versions_non_etablies(Ls),
    assertion(memberchk(aa-contredite(_), Ls)).
% limite : l'exclusion ou le défaut d'une AUTRE version ne retire pas la couverture
test(exclusion_ou_defaut_de_l_autre_version_couverture_gardee, [forall(member(Defs-Excl, [['Z1'-bb]-[], []-[version_exclue('Z1', bb, src)]]))]) :-
    att(['Z1'], 'Q-1', A), deux_langues('Z1', N), installer(w([N], Defs, [A|Excl])),
    decision('Z1', D), assertion(D == versions_etablies(attestee('Q-1'))).
% la notation ajoutée à la base après la mesure : même forme, même signature, elle ne profite pas de l'attestation
test(notation_ajoutee_apres_coup_ne_profite_pas, [forall(member(Etat-Att, [compilee-bloquee, absent-seule]))]) :-
    att(['Z1'], 'Q-1', A), deux_langues('Z1', N1),
    installer(w([N1], [], [A])), decision('Z1', D1), assertion(D1 == versions_etablies(attestee('Q-1'))),
    installer(w([N1, n('Z9', type, compilee, Etat)], [], [A])),
    decision('Z1', D1b), decision('Z9', D9), assertion(D1b == D1),
    ( Att == seule -> assertion(D9 == versions_etablies(seule)) ; assertion(bloquee(D9)) ).
% P3 puis P2 : la liste est un plafond ; une notation listée et ajoutée ensuite est couverte
test(notation_listee_puis_ajoutee_est_couverte) :-
    att(['Z1', 'Z9'], 'Q-1', A), deux_langues('Z9', N9),
    installer(w([], [], [A])), decision('Z9', D0), assertion(D0 == versions_non_etablies([aa-absente])),
    installer(w([N9], [], [A])), decision('Z9', D1), assertion(D1 == versions_etablies(attestee('Q-1'))).

:- end_tests(vp_plafond).

% ---- P2 à P4 : génératif. L'oracle est écrit d'après la spécification (et SPEC_VERSIONS § 1.1 à 1.3 pour les états).

graine(G) :- ( getenv('OEDIPAMAAS_GRAINE_VERSIONS_POPULATION', T), atom_number(T, G0), integer(G0) -> G = G0 ; G = 20270101 ).
semer(Nom) :-
    graine(G), format(user_error, "vp_generatif, ~w : graine ~d (OEDIPAMAAS_GRAINE_VERSIONS_POPULATION)~n", [Nom, G]),
    set_random(seed(G)).

pool(['11F(MARY)', '25F23(LION)', 'B(+1)', 'Z1', a2, 'é3']).
fantomes(['0FANTOME', 'Ω9']).

sous_liste(Xs, Ys) :- include([_]>>( random(R), R < 0.45 ), Xs, Ys0), sort(Ys0, Ys).

monde(w(Nots, Defs, Es)) :-
    pool(P), maplist(notation_gen, P, Nots),
    findall(N-L, ( member(N, P), member(L, [aa, bb]), random(R), R < 0.07 ), Defs),
    findall(version_exclue(N, L, src_g), ( member(N, P), member(L, [aa, bb]), random(R), R < 0.05 ), Xs),
    random_between(0, 3, K), length(Is, K), maplist([I]>>random_between(1, 1000000, I), Is),
    maplist(attestation_gen, Is, As0),
    append(As0, Xs, Es0), random_permutation(Es0, Es).
notation_gen(N, n(N, Forme, A, B)) :-
    random_member(Forme, [type, type, type, type, autre]),
    random_member(A, [compilee, compilee, compilee, compilee, compilee, partielle, sans, absent]),
    random_member(B, [compilee, partielle, sans, absent, absent]).
attestation_gen(I, E) :-
    random_member(Forme, [type, type, type, autre]), random_member(L, [aa, aa, aa, aa, bb]),
    pool(P), fantomes(F), append(P, F, Tout), sous_liste(Tout, Ns0), ( Ns0 == [] -> Ns = ['Z1'] ; Ns = Ns0 ),
    atom_concat('Q-', I, Id), att(Forme, L, Ns, Id, E).

etat(w(Nots, Defs, Es), N, L, E) :-
    (   memberchk(n(N, _, A, B), Nots) -> ( L == aa -> V = A ; V = B ) ; V = absent ),
    (   V == absent -> E = absente
    ;   ( memberchk(N-L, Defs) ; memberchk(version_exclue(N, L, _), Es) ) -> E = contredite
    ;   V == compilee -> E = formalisee
    ;   E = non_formalisee
    ).
forme(w(Nots, _, _), N, F) :- ( memberchk(n(N, F0, _, _), Nots) -> F = F0 ; F = type ).
% les qualifications des attestations qui couvrent N, dans l'ordre d'écriture
couvrantes(w(Nots, Defs, Es), N, Qs) :-
    forme(w(Nots, Defs, Es), N, F), sig(F, S),
    findall(Q, ( member(version_attestee(S0, aa, notations(Ns), Q), Es), S0 == S, memberchk(N, Ns) ), Qs).

% l'attendu : attestee(Id) (la première qualification, dans l'ordre standard, parmi celles qui couvrent), seule, ou non(L-Etat)
attendu(M, N, Att) :-
    etat(M, N, aa, A), etat(M, N, bb, B), couvrantes(M, N, Qs0), msort(Qs0, Qs),
    (   A == formalisee, Qs = [qualification(Id, _, _)|_] -> Att = attestee(Id)
    ;   A == formalisee, B == absente -> Att = seule
    ;   ( A == formalisee -> Q1 = [] ; Q1 = [aa-A] ), ( B == absente -> Q2 = [] ; Q2 = [bb-B] ),
        append(Q1, Q2, Bs), Att = non(Bs)
    ).
observe(versions_etablies(Motif), Motif) :- !.
observe(versions_non_etablies(Bs0), non(Bs)) :-
    maplist([L-E0, L-E]>>( functor(E0, E, _) ), Bs0, Bs1), msort(Bs1, Bs).

% les décisions sur des notations, le monde installé
decisions(M, Ns, Os) :- installer(M), maplist(observee(M), Ns, Os).
observee(M, N, N-O) :- forme(M, N, F), decision(N, F, D), observe(D, O).

etabli(seule).
etabli(attestee(_)).
jamais_cree(Avant, Apres, N) :- memberchk(N-O0, Avant), memberchk(N-O1, Apres), ( etabli(O1) -> etabli(O0) ; true ).

% operation(+Nom, +Monde0, -Monde) ; échoue quand elle ne s'applique pas
operation(ajout_notation, w(Nots, Defs, Es), w([New|Nots], Defs, Es)) :- notation_gen('M-neuve(+1)', New).
operation(ajout_exclusion, w(Nots, Defs, Es0), w(Nots, Defs, Es)) :-
    pool(P), random_member(N, P), random_member(L, [aa, aa, bb]), random_permutation([version_exclue(N, L, src_m)|Es0], Es).
operation(retrait_d_une_notation, w(Nots, Defs, Es0), w(Nots, Defs, Es)) :-
    findall(A, ( member(A, Es0), A = version_attestee(_, _, _, _) ), As), As \== [], random_member(A, As),
    A = version_attestee(S, L, notations(Ns0), Q), random_member(N, Ns0), selectchk(A, Es0, R), subtract(Ns0, [N], Ns),
    ( Ns == [] -> Es1 = R ; Es1 = [version_attestee(S, L, notations(Ns), Q)|R] ), random_permutation(Es1, Es).

% autres_elements(+N, +Entree0, -Entree) : les autres éléments de Ns changent au hasard, l'appartenance de N est gardée
autres_elements(N, version_attestee(S, L, notations(Ns0), Q), version_attestee(S, L, notations(Ns), Q)) :- !,
    pool(P), fantomes(F), append(P, F, Tout), subtract(Tout, [N], Autres), sous_liste(Autres, Xs),
    ( memberchk(N, Ns0) -> sort([N|Xs], Ns) ; Xs == [] -> Ns = ['0FANTOME'], N \== '0FANTOME' ; Ns = Xs ).
autres_elements(_, E, E).

:- begin_tests(vp_generatif, [cleanup(vider)]).
test(decision_conforme_a_l_oracle) :-
    semer(oracle), pool(P), fantomes(F), append(P, F, Ns),
    findall(M-N-Att-O,
            ( between(1, 400, _), monde(M), decisions(M, Ns, Os), member(N-O, Os), attendu(M, N, Att), O \== Att ),
            Ecarts),
    length(Ecarts, K), ( Ecarts = [E|_] -> format(user_error, "~d écarts ; le premier : ~q~n", [K, E]) ; true ),
    assertion(K == 0).
% témoin de non-vacuité du générateur (oracle seul) : chaque issue est représentée
test(le_generateur_couvre_les_trois_issues) :-
    semer(oracle), pool(P),
    findall(C, ( between(1, 400, _), monde(M), member(N, P), attendu(M, N, A), functor(A, C, _) ), Cs),
    forall(member(C, [attestee, seule, non]),
           ( aggregate_all(count, member(C, Cs), K), assertion(K >= 100) )),
    semer(oracle),
    aggregate_all(count, ( between(1, 400, _), monde(M), member(N, P), attendu(M, N, attestee(_)), couvrantes(M, N, [Q1|Qs]),
                           msort([Q1|Qs], [Min|_]), Min \== Q1 ), Departages),
    assertion(Departages >= 20).
test(monotonie_jamais_un_etabli_cree, [forall(member(Op, [ajout_notation, ajout_exclusion, retrait_d_une_notation]))]) :-
    semer(Op), pool(P),
    Pertes = c(0),
    forall(( between(1, 300, _), monde(M0), operation(Op, M0, M1) ),
           (   decisions(M0, P, O0), decisions(M1, P, O1),
               forall(member(N, P), assertion(( jamais_cree(O0, O1, N) -> true
                                              ; format(user_error, "~N~w sur ~w : ~q -> ~q~n", [Op, N, M0, M1]), fail ))),
               forall(( member(N-X, O0), etabli(X), memberchk(N-non(_), O1) ), ( arg(1, Pertes, C0), C is C0 + 1, nb_setarg(1, Pertes, C) )),
               % la notation neuve n'est dans aucune liste : jamais attestée
               ( Op == ajout_notation -> decisions(M1, ['M-neuve(+1)'], [_-Neuve]), assertion(Neuve \= attestee(_)) ; true )
           )),
    arg(1, Pertes, K), ( Op == ajout_notation -> true ; assertion(K > 0) ).
test(la_decision_ne_depend_pas_des_autres_elements_de_la_liste) :-
    semer(independance), pool(P),
    forall(( between(1, 120, _), monde(M0), member(N, P) ),
           ( M0 = w(Nots, Defs, Es0), maplist(autres_elements(N), Es0, Es1), msort(Es1, Es2), M1 = w(Nots, Defs, Es2),
             decisions(M0, [N], [_-O0]), decisions(M1, [N], [_-O1]),
             assertion(( O1 == O0 -> true ; format(user_error, "~N~w : ~q donne ~q ; ~q donne ~q~n", [N, M0, O0, M1, O1]), fail ))
           )).

:- end_tests(vp_generatif).

% ---- P5 : la sortie, l'empreinte, le validateur

ns_essai(['11F(MARY)', '25F23(LION)', 'B', a, 'Éa', 'é(+1)']).

json_relu(D0, D) :-
    with_output_to(string(S), json_write_dict(current_output, D0, [width(0)])), atom_json_dict(S, D, []),
    term_variables(D, Vs), maplist(=(json), Vs).
politique(Entrees, P) :- installer(w([], [], Entrees)), sortie_noyau:politique_du_noyau(P0), json_relu(P0, P).
politique_de(Ns, P) :- att(Ns, q1, A), politique([A], P).

empreinte_et_id(Ns, H-I) :- politique_de(Ns, P), get_dict(empreinte, P, H), get_dict(identifiant, P, I).

% une ligne d'erreur du noyau (les autres champs absents) qui porte ses versions : « politique obligatoire, ligne en erreur comprise »
document(P, _{protocole: "1.10", document: "d1", raisonneur: "noyau-0.4",
              erreur: _{code: "ligne_illisible", champ: null, message: "essai"},
              versions: _{moteur: "m", noyau: "n", regles: "r", base: "b", k: "k", analyseur: "a",
                          reglages: _{refonte: false, genre_par_defaut: "inconnu", surete: [], budget: 300000, delai_ms: 30000,
                                      garde_ms: 65000, delai_doux: "noyau"},
                          k_mode: null, langues: null, marqueurs_recit: _{version: 1, empreinte: H}, k_rangs: null,
                          second_rang: "non_calcule", politique: P}}) :-
    length(Zs, 64), maplist(=(0'0), Zs), format(string(H), "sha256:~s", [Zs]).

erreurs(P, Es) :- document(P, D), protocole:valider_sortie(D, Es).
accepte(P) :- erreurs(P, Es), assertion(( Es == [] -> true ; format(user_error, "~Nrefusé à tort : ~q~n", [Es]), fail )).
refuse(P) :- erreurs(P, Es), assertion(Es \== []).

% l'attestation JSON remplacée, sans recalcul (modifiee) ou avec l'empreinte recalculée sur le terme qui lui correspond (recalculee) :
% alors seul un contrôle de forme peut refuser
attestation_emise(P, A) :- get_dict(versions_attestees, P, [A]).
modifiee(P0, A, P) :- put_dict(versions_attestees, P0, [A], P).
recalculee(P0, A, P) :-
    terme(A, T), protocole:identite_de_politique([], [], [T], Id, H, _),
    modifiee(P0, A, P1), put_dict(_{identifiant: Id, empreinte: H}, P1, P).
terme(A, version_attestee(S, L, N, qualification(I, Da, R))) :-
    get_dict(notations, A, Ns), !, N = notations(Ns), A.signature = S, A.langue = L, Q = A.qualification, Q.id = I, Q.date = Da, Q.reference = R.
terme(A, version_attestee(S, L, qualification(I, Da, R))) :-
    A.signature = S, A.langue = L, Q = A.qualification, Q.id = I, Q.date = Da, Q.reference = R.

mauvaise_liste(Nom, Ns) :- member(Nom-Ns, [
    vide-[], non_triee-["Z2", "Z1"], non_triee_ordre_standard-["a", "B"], doublon-["Z1", "Z1"], element_nombre-[12],
    element_nul-[null], element_objet-[json{notation: "Z1"}], element_liste-[["Z1"]], element_vide-[""],
    element_vide_parmi_d_autres-["", "Z1"] ]).

:- begin_tests(vp_sortie, [cleanup(vider)]).
test(numero_de_protocole_inchange) :- protocole:version_protocole(V), assertion(V == "1.11").
test(champs_emis_de_l_attestation) :-
    ns_essai(Ns), politique_de(Ns, P), attestation_emise(P, A),
    dict_pairs(A, _, Ps), pairs_keys(Ps, Ks0), msort(Ks0, Ks),
    assertion(Ks == [langue, notations, qualification, signature]),
    maplist(atom_string, Ns, Attendues), assertion(A.notations == Attendues),
    sort(A.notations, Triees), assertion(Triees == A.notations).
test(forme_normalisee_memes_foncteurs_chaines) :-
    ns_essai(Ns), att(Ns, q1, E), E = version_attestee(S, _, _, _), maplist(atom_string, Ns, Ss),
    protocole:entree_de_version(E, N),
    assertion(N == version_attestee(S, "aa", notations(Ss), qualification("q1", "2027-01-01", "docs/essai.md"))).
test(normalisation_refuse_l_ancienne_forme, [error(domain_error(entree_de_la_politique_des_versions, _))]) :-
    once(mauvaise(ancienne_forme_a_trois_arguments, E)), protocole:entree_de_version(E, _).
test(empreinte_et_identifiant_couvrent_la_liste) :-
    maplist(empreinte_et_id, [['Z1'], ['Z2'], ['Z1', 'Z2'], ['Z1', 'z2'], ['Z1', 'Z2(+1)'], ['é1'], ['É1']], Paires),
    pairs_keys_values(Paires, Hs, Is),
    sort(Hs, Hu), length(Hu, NH), assertion(NH == 7), sort(Is, Iu), length(Iu, NI), assertion(NI == 7).
test(meme_politique_meme_empreinte_quel_que_soit_l_ordre_des_entrees) :-
    att(['Z1'], q1, A), att(['Z2'], q2, B),
    politique([A, B], P1), politique([B, A], P2),
    assertion(P1.empreinte == P2.empreinte), assertion(P1.identifiant == P2.identifiant).
test(sortie_triee_exclusions_avant_les_attestations) :-
    att(['Z1'], q1, A), politique([A, version_exclue('Z2', aa, src)], P),
    assertion(( get_dict(versions_attestees, P, [X, Y]), get_dict(notation, X, "Z2"), get_dict(notations, Y, ["Z1"]) )),
    accepte(P).
% limite : politique vide, identifiant « aucune » et empreinte de la liste vide (sha256 de « [] »), comme avant
test(politique_vide_inchangee) :-
    politique([], P),
    assertion(P.versions_attestees == []), assertion(P.identifiant == "aucune"),
    assertion(P.empreinte == "sha256:4f53cda18c2baa0c0354bb5f9a3ecbe5ed12ab4d8e11ba873c2f11161202b945"),
    accepte(P).
test(document_emis_accepte) :-
    ns_essai(Ns), politique_de(Ns, P), accepte(P),
    att(Ns, q1, A), politique([A, version_exclue('Z1', aa, src)], P2), accepte(P2).
% témoin du recalcul : une autre liste valide, empreinte recalculée, est acceptée ; sans recalcul, refusée
test(liste_modifiee_recalculee_acceptee_sans_recalcul_refusee,
     [forall(member(Ns, [["Z1", "Z9"], ["11F(MARY)"], ["Z2"], ["B", "a", "é(+1)"]]))]) :-
    politique_de(['Z1'], P0), attestation_emise(P0, A0), put_dict(notations, A0, Ns, A),
    recalculee(P0, A, P1), accepte(P1),
    modifiee(P0, A, P2), refuse(P2).
test(liste_mal_formee_refusee_meme_avec_empreinte_recalculee, [forall(mauvaise_liste(_Nom, Ns))]) :-
    politique_de(['Z1'], P0), accepte(P0), attestation_emise(P0, A0), put_dict(notations, A0, Ns, A),
    recalculee(P0, A, P), refuse(P).
test(notations_pas_une_liste_refusee, [forall(member(V, ["Z1", null, _{}, 12]))]) :-
    politique_de(['Z1'], P0), accepte(P0), attestation_emise(P0, A0), put_dict(notations, A0, V, A),
    modifiee(P0, A, P), refuse(P).
test(champ_absent_refuse_meme_avec_empreinte_recalculee) :-
    politique_de(['Z1'], P0), accepte(P0), attestation_emise(P0, A0), del_dict(notations, A0, _, A),
    recalculee(P0, A, P), refuse(P).

:- end_tests(vp_sortie).

% ---- La garde des familles à branche sur les attestations (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md § 16.2, dernière phrase)

% signature à branche obtenue par signature/3, requête reprise de test_garde_famille_a_branche.pl
sig_branche(S) :-
    signature(individu, requete(n, ou([nom(v(p), ['SONS OF NOAH']),
        relationnelle(v(p), r(pluriel, son, [son], ['SONS OF NOAH']), v(dr_x1),
                      [type(v(p), son), ou([relation(v(p), '\'s', v(dr_x1)), relation(v(p), of, v(dr_x1))]),
                       nom(v(dr_x1), ['NOAH'])])])), S).

a_branche(S, L, Ns, version_attestee(S, L, notations(Ns), Q)) :- q(Q).

refus_branche(But, E) :-
    catch(( But -> R = admise ; R = echec ), error(F, _), R = leve(F)),
    assertion(( R = leve(domain_error(famille_sans_branche, E2)), E2 =@= E -> true
              ; format(user_error, "~N~q : ~q~n", [E, R]), fail )).

:- begin_tests(vp_garde_branche, [cleanup(vider)]).
test(signature_a_branche_refusee_quelle_que_soit_la_langue, [forall(member(L, [aa, bb, en, 'é']))]) :-
    sig_branche(S), assertion(sub_string(S, _, _, _, "relationnelle(")), assertion(signature_famille:signature_valide(S)),
    a_branche(S, L, ['Z1'], E), installer(w([], [], [E])),
    refus_branche(politique_des_versions(_), E).
% N couvert par une attestation saine, seule, absente de la population fautive : la politique entière est refusée quand même
test(politique_entiere_refusee_malgre_une_attestation_saine,
     [forall(( member(L-Ns, [aa-['Z1'], aa-['Z9'], bb-['Z1']]), member(Ordre, [ab, ba, clauses_ab, clauses_ba]) ))]) :-
    att(['Z1'], 'Q-ok', Ok), sig_branche(S), a_branche(S, L, Ns, E), deux_langues('Z1', N),
    installer(w([N], [], [Ok])), decision('Z1', D), assertion(D == versions_etablies(attestee('Q-ok'))),
    ecrire(Ordre, [N], Ok, E),
    refus_branche(decision('Z1', _), E), refus_branche(politique_des_versions(_), E),
    refus_branche(sortie_noyau:politique_du_noyau(_), E).
% la forme d'abord : population ou qualification mauvaise et signature à branche
test(forme_avant_la_garde, [forall(mauvais_ns(Nom, Ns))]) :-
    sig_branche(S), a_branche(S, aa, Ns, E), installer(w([], [], [E])),
    refus(politique_des_versions(_), Nom, E).
test(qualification_ou_langue_mauvaise_avant_la_garde) :-
    sig_branche(S), q(Q),
    forall(member(E, [version_attestee(S, aa, notations(['Z1']), mesure), version_attestee(S, "aa", notations(['Z1']), Q)]),
           ( installer(w([], [], [E])), refus(politique_des_versions(_), forme, E) )).
% limite : à branche et non canonique, la garde passe avant signature_valide
test(garde_avant_signature_valide, [forall(member(S, ["relationnelle(", "signature(classe,relationnelle(", "é relationnelle( é"]))]) :-
    assertion(\+ signature_famille:signature_valide(S)), a_branche(S, aa, ['Z1'], E), installer(w([], [], [E])),
    refus_branche(politique_des_versions(_), E).
test(exclusion_non_concernee) :-
    sig_branche(S), X = version_exclue('relationnelle(', aa, S), att(['Z1'], 'Q-ok', Ok), deux_langues('Z1', N),
    installer(w([N], [], [Ok, X])), politique_des_versions(Es), assertion(Es == [X, Ok]),
    decision('Z1', D), assertion(D == versions_etablies(attestee('Q-ok'))).
% sans branche, le mot « relationnelle » compris : comme avant
test(signature_sans_branche_admise) :-
    signature(classe, requete(n, relation(v(x), relationnelle, v(y))), S),
    assertion(sub_string(S, _, _, _, "relationnelle")), a_branche(S, aa, ['Z1'], E), att(['Z1'], 'Q-ok', Ok),
    installer(w([], [], [E, Ok])), politique_des_versions(Es), msort([E, Ok], Attendu), assertion(Es == Attendu).
% génératif : population, langue et chaîne autour de « relationnelle( » au hasard, graine reproductible
test(toute_attestation_bien_formee_a_branche_refusee) :-
    semer(garde_branche), pool(P), sig_branche(S0),
    forall(between(1, 200, _),
           ( sous_liste(P, Ns0), ( Ns0 == [] -> Ns = ['Z1'] ; Ns = Ns0 ), random_member(L, [aa, bb, en]),
             random_member(A, ["", "x", "é ", "signature(classe,"]), random_member(B, ["", ")", " suite", "v1,w1)"]),
             atomics_to_string([A, "relationnelle(", B], S1), random_member(S, [S0, S1]),
             a_branche(S, L, Ns, E), att(Ns, 'Q-ok', Ok), installer(w([], [], [Ok, E])),
             refus_branche(politique_des_versions(_), E) )).
:- end_tests(vp_garde_branche).
