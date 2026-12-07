:- encoding(utf8).
/*  La NÉGATION NUE de NOYAU 0.4 (tranche 1) : un texte qui nie un type sans le rattacher à un individu du texte (« pas de
    lionne »), sans coréférence avec une autre entité. Les attendus sont tirés du contrat (docs/NOYAU.md § 1, § 1.1, § 2, § 4.3,
    § 4.4, § 6 ; docs/NOYAU_0_4.md § 2, § 3.3, corrections 7, 9, 10, 13) ; chaque cas cite son texte dans le champ « Pourquoi » de
    donnees_noyau04/cas_negation_nue_04.pl. Aucun attendu ne vient d'une sortie du code.

    Ce qui est vérifié :
      - chaque cas, sur le moteur optimisé (statut, hypothèses), le moteur de référence, l'identité des deux vues, le vérificateur
        sur chaque preuve rendue, la forme des hypothèses (groupe negation_nue_cas) ; l'oracle rejoue les mêmes cas
        (tests/test_oracle_negation_nue_04.py) ;
      - la portée d'une réfutation (N § 4.4 : « la portée est la substitution partielle ») et ses fondements ;
      - le banc de mutations et de preuves forgées du cas 5 (le vérificateur refuse une preuve qui emploie la négation nue
        au-delà de ce que permet le contrat) ;
      - le graphe altéré : une négation nue ajoutée au texte d'une preuve correcte, l'empreinte recalculée pour que ce soit le
        contrôle visé qui rejette ;
      - deux propriétés générées (graine fixe, rejouable) : (P1) un monde où tous les inventaires sont attestés exhaustifs, (P2) un
        monde sans aucun inventaire exhaustif.
        OEDIPAMAAS_GRAINE_NEGATION_NUE   la graine (entier ; défaut 20261207), affichée ;
        OEDIPAMAAS_CAS_NEGATION_NUE      le nombre de cas par propriété (défaut 150).
    Interfaces : celles de donnees_noyau04/t_harnais.pl.  */
:- use_module(donnees_noyau04/t_harnais).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).

% les cas et K de ce banc sont ajoutés aux données du harnais (un fichier de test = un processus)
:- prolog_load_context(directory, D), atom_concat(D, '/donnees_noyau04/cas_negation_nue_04.pl', F),
   t_harnais:load_files(F, [encoding(utf8), silent(true)]).

ids_nn(Ids) :- findall(Id, ( t_harnais:cas04(Id, 1, Tags, _, _, _, _, _, _, _, _), memberchk(negation_nue, Tags) ), Ids).
mutations_nn(Ms) :-
    findall(m(Id, Cas, Alt, Ctl), ( t_harnais:mutation04(Id, Cas, Alt, Ctl), sub_atom(Id, 0, _, _, nn_m) ), Ms).

pour_les_cas(Nom, Pred) :-
    ids_nn(Ids),
    findall(Id-Pb, ( member(Id, Ids), call(Pred, Id, Pbs), member(Pb, Pbs) ), Tous),
    signaler(Nom, Tous),
    Tous == [].

% le résultat d'un cas, par le moteur optimisé et par la référence
resultat_de(Id, K, G, Q, LQ, R) :- preparer(Id, K, G, Q, _, LQ, _), appeler_optimise(K, G, Q, LQ, R).

% =================================================================================================================
:- begin_tests(negation_nue_k).

% les K de ce banc respectent INV-K1, K2, K3, X1, X2, K4 : le banc ne dépend d'aucune implémentation
test(invariants_des_k) :-
    findall(Nom-Mode-Pb, ( member(Nom-Mode, [kn_felins-complet, kn_felins-attestees_seules, kn_conn-complet, kn_conn-attestees_seules,
                                              kn_poly-complet, kn_retenu-complet, kn_retenu-attestees_seules,
                                              kn_lp-complet, kn_lp_en-complet, kn_lp_en-attestees_seules, kn_lp_fr-complet]),
                           k_module(Nom, Mode, K), problemes_invariants_k(K, Pbs), member(Pb, Pbs) ), Tous),
    Tous == [].
test(le_banc_n_est_pas_vide) :-
    ids_nn(Ids), length(Ids, N), assertion(N >= 60),
    mutations_nn(Ms), length(Ms, M), assertion(M >= 15).
% les tags du banc couvrent les cinq cas de la demande : nue exigeant le type (a), plus général / plus spécifique (b), même type
% ailleurs (c), trois classes (d, e, p), genre (f)
test(les_groupes_sont_tous_presents) :-
    forall(member(T, [a, b, c, d, e, f, p, lecture, connaissance, retenu, lexique_partiel, inc4, sans_etat]),
           ( t_harnais:cas04(_, 1, Tags, _, _, _, _, _, _, _, _), memberchk(negation_nue, Tags), memberchk(T, Tags) -> true
           ; format(user_error, "groupe absent : ~w~n", [T]), fail )).
% attestees_seules (1.4) : le mot retenu et K:retenu/3 du K de ce banc
test(k_retenu_en_attestees_seules) :-
    k_module(kn_retenu, attestees_seules, K),
    assertion(K:retenu(fr, n, lion)), assertion(\+ K:sens(fr, n, lion, _)), assertion(\+ K:retenu(fr, n, felin)),
    k_module(kn_retenu, complet, Kc), assertion(\+ Kc:retenu(_, _, _)), assertion(Kc:sens(fr, n, lion, c_lion)).

:- end_tests(negation_nue_k).

% =================================================================================================================
:- begin_tests(negation_nue_cas).

test(moteur_optimise_statut_et_hypotheses) :- pour_les_cas(moteur_optimise, problemes_cas_optimise).
test(moteur_de_reference_statut_et_hypotheses) :- pour_les_cas(moteur_de_reference, problemes_cas_reference).
test(vues_identiques_des_deux_moteurs) :- pour_les_cas(vues, problemes_cas_vues).
test(preuves_acceptees_par_le_verificateur) :- pour_les_cas(verificateur, problemes_cas_verifie).
test(hypotheses_triees_sans_doublon_de_forme_hyp) :- pour_les_cas(forme_des_hypotheses, problemes_cas_tri).

% N § 4.4 : « une substitution fausse : écartée pour ces référents ; chaque élément est refutation(Sigma, substitution, Fondements) :
% la portée est la substitution partielle (jamais la notation, ni le document), les fondements sont l'énonciateur de chaque appui
% négatif (auteur, cite(Source)) »
test(refutation_d_une_negation_nue_a_pour_portee_la_substitution) :-
    resultat_de(nn_a1_pas_de_lionne_requete_lionne, _, _, _, _, resultat(ecartee, Els, complet)),
    assertion(Els == [refutation([v(x)-e1], substitution, [auteur])]).
test(fondement_d_une_negation_nue_citee) :-
    resultat_de(nn_a4_pas_de_lionne_selon_une_etude, _, _, _, _, resultat(ecartee, Els, complet)),
    assertion(Els == [refutation([v(x)-e1], substitution, [cite(etude)])]).
% N § 1.1 « pour tout référent σ(X) » : la négation nue d'un type réfute aussi l'entité positive d'un autre type qui n'est pas
% ce type (x = e1, le tigre, et x = e2, la lionne niée) : deux réfutations locales, une par référent, jamais une réfutation de σ vide
test(la_negation_nue_refute_chaque_referent_localement) :-
    resultat_de(nn_c5_un_tigre_pas_de_lionne_requete_lionne, K, G, Q, LQ, resultat(ecartee, Els, complet)),
    msort(Els, S), assertion(S == [refutation([v(x)-e1], substitution, [auteur]), refutation([v(x)-e2], substitution, [auteur])]),
    vue_optimisee(K, G, Q, LQ, vue(Cert, Contra, NonCert, Fausses)),
    assertion(Cert == []), assertion(Contra == []), assertion(NonCert == []),
    msort(Fausses, FS), assertion(FS == [[v(x)-e1], [v(x)-e2]]).
% N § 1.1 : une négation nue qui ne touche pas la requête ne réfute personne (pas de lionne, requête : un lion)
test(une_negation_nue_hors_requete_ne_refute_personne) :-
    resultat_de(nn_b1_pas_de_lionne_requete_lion_general, K, G, Q, LQ, resultat(inconnue, Els, complet)),
    assertion(\+ member(refutation(_, _, _), Els)),
    vue_optimisee(K, G, Q, LQ, vue(C, Co, N, F)), assertion([C, Co, N, F] == [[], [], [], []]).
% N § 4.4 : x = e1 (la lionne) est (1,1), x = e2 (la lionne niée) est (0,1) : une contradiction interne et une substitution fausse
test(une_lionne_pas_de_lionne_vue) :-
    resultat_de(nn_c1_une_lionne_pas_de_lionne, K, G, Q, LQ, resultat(contradictoire, Els, complet)),
    assertion(Els = [contradictoire([v(x)-e1], interne, _)]),
    vue_optimisee(K, G, Q, LQ, vue(Cert, Contra, NonCert, Fausses)),
    assertion(Cert == []), assertion(Contra == [[v(x)-e1]]), assertion(NonCert == []), assertion(Fausses == [[v(x)-e2]]).
% N § 4.3 : « un contradictoire est interne si un même énonciateur appuie les deux signes, documentaire sinon »
test(contradiction_documentaire_si_la_negation_est_citee) :-
    resultat_de(nn_c6_une_lionne_pas_de_lionne_selon_une_etude, _, _, _, _, resultat(contradictoire, Els, complet)),
    assertion(Els = [contradictoire([v(x)-e1], documentaire, _)]).
% N § 4.3 : « une lionne ne certifie pas un lion quand le texte dit aussi pas de lionne » : le moteur ne rend aucune preuve
test(une_lionne_pas_de_lionne_ne_certifie_pas_un_lion) :-
    resultat_de(nn_c2_une_lionne_pas_de_lionne_requete_lion, K, G, Q, LQ, resultat(non_certifiee, _, complet)),
    vue_optimisee(K, G, Q, LQ, vue(Cert, _, NonCert, _)), assertion(Cert == []), assertion(NonCert == [[v(x)-e1]]).
% N § 4.4 : une négation nue de genre n'a pas de variable : sa réfutation est celle de la substitution vide
test(refutation_d_un_genre_nu) :-
    resultat_de(nn_f1_pas_un_portrait_requete_genre, _, _, _, _, resultat(ecartee, Els, complet)),
    assertion(Els == [refutation([], substitution, [auteur])]).

% N § 1 : l'état neg(Q) exige « hors de toute alternative » ; « aucun état sinon (une hypothèse, un titre, une alternative, ...) :
% l'assertion n'appuie rien, dans un sens ni dans l'autre ». Une négation nue prise dans une alternative ne réfute rien (et
% l'entité positive de la même alternative n'appuie rien non plus) ; hors de l'alternative, elle réfute (écartée : la lionne positive,
% dans l'alternative, n'est pas présente).
test(negation_nue_dans_une_alternative_n_appuie_rien) :-
    k_module(kn_felins, complet, K), Q = requete(q, type(v(x), lioness)),
    graphe_de(en, [entite(e1, lioness, p_1), neg(e1), entite(e2, lioness, p_2), alternative(g1, [e1, e2])], G1),
    appeler_optimise(K, G1, Q, en, resultat(S1, _, complet)), assertion(S1 == inconnue),
    vue_de_reference(K, G1, Q, en, V1), assertion(V1 = vue([], [], [], [])),
    statut_de_reference(K, G1, Q, en, R1), assertion(R1 == inconnue),
    graphe_de(en, [entite(e1, lioness, p_1), neg(e1), entite(e2, lioness, p_2), entite(e3, tiger, p_3), alternative(g1, [e2, e3])], G2),
    appeler_optimise(K, G2, Q, en, resultat(S2, _, complet)), assertion(S2 == ecartee),
    statut_de_reference(K, G2, Q, en, R2), assertion(R2 == ecartee).

:- end_tests(negation_nue_cas).

% =================================================================================================================
:- begin_tests(negation_nue_mutations).

% N04 § 5 : « chaque preuve altérée est rejetée » (la raison attendue figure parmi les raisons du rejet)
test(toute_mutation_rejetee_avec_la_raison_attendue) :-
    mutations_nn(Ms),
    findall(Id-Pb, ( member(M, Ms), M = m(Id, _, _, _), problemes_mutation(M, Pbs), member(Pb, Pbs) ), Tous),
    signaler(mutations_negation_nue, Tous),
    Tous == [].
% la preuve non altérée des mêmes cas est acceptée (contre-épreuve : le banc ne rejette pas tout)
test(contre_epreuve_preuves_non_alterees) :-
    mutations_nn(Ms), findall(C, member(m(_, C, _, _), Ms), Cs0), sort(Cs0, Cs),
    findall(C-Pb, ( member(C, Cs), problemes_cas_verifie(C, Pbs), member(Pb, Pbs) ), Tous),
    signaler(contre_epreuve_negation_nue, Tous),
    Tous == [].


:- end_tests(negation_nue_mutations).

% Une preuve forgée est rejetée pour sa substance, non pour sa forme : l'identifiant de la requête, les versions, les langues, le
% régime et σ sont ceux du cas, et aucune de ces raisons n'accompagne celle attendue (le harnais donne à une preuve forgée sans preuve
% de base l'identifiant `forgee`, que le vérificateur relève : ce confondant est écarté ici).
raisons_de_forme([requete, versions, langues, regime, sigma, chemins, selection, preuve_mal_formee, terme_cyclique]).
sigma_forge(Js, S) :-
    findall(N, ( member(j(_, A, _), Js), sous_var(A, N) ), Ns0), sort(Ns0, Ns),
    findall(v(N)-E, ( member(N, Ns), ( N == x -> E = e1 ; N == y -> E = e2 ) ), S).
sous_var(T, N) :- T = v(N), !.
sous_var(T, N) :- compound(T), T =.. [_|As], member(A, As), sous_var(A, N).

:- begin_tests(negation_nue_preuves_forgees).

test(preuve_forgee_rejetee_pour_sa_substance,
     [forall(( t_harnais:mutation04(Id, Cas, forger_preuve(Js, Hs), Ctl), sub_atom(Id, 0, _, _, nn_m)))]) :-
    preparer(Cas, K, G, Q, LT, LQ, _), Q = requete(Qid, _),
    versions_de(K, G, LT, LQ, Vs), sigma_forge(Js, S), sort(Hs, Hs1),
    verifier_preuve(K, G, Q, LQ, preuve(Qid, Vs, figuration, S, Js, Hs1), V),
    (   V = rejete(Rs), memberchk(Ctl, Rs), raisons_de_forme(Fo), \+ ( member(R, Rs), memberchk(R, Fo) ) -> true
    ;   format(user_error, "~w : verdict ~q, raison attendue ~w (sans raison de forme)~n", [Id, V, Ctl]), fail ).

:- end_tests(negation_nue_preuves_forgees).

% =================================================================================================================
% Le graphe altéré : le texte d'une preuve correcte reçoit une négation nue de plus ; l'empreinte est recalculée pour que ce soit
% le contrôle visé qui rejette (N § 6, banc de mutations : « le type demandé nié »)
% =================================================================================================================

% altere(Base, Extra, Attendu) : Attendu = accepte | rejete(Controle)
altere(nn_b8_un_lion_pas_de_lionne, [entite(e3, lion, p_3), neg(e3)], rejete(pas_d_appui_negatif)).          % « pas de lion » : le type demandé nié
altere(nn_b8_un_lion_pas_de_lionne, [entite(e3, feline, p_3), neg(e3)], rejete(pas_d_appui_negatif)).        % « pas de félin » nie « lion » (N § 2)
altere(nn_b8_un_lion_pas_de_lionne, [entite(e3, animal, p_3), neg(e3)], rejete(pas_d_appui_negatif)).
altere(nn_b8_un_lion_pas_de_lionne, [entite(e3, lion, p_3), neg(e3), enon(e3, cite(etude))], rejete(pas_d_appui_negatif)).  % d'aucun énonciateur
altere(nn_b8_un_lion_pas_de_lionne, [entite(e3, lioness, p_3), neg(e3)], accepte).                           % plus spécifique : ne nie pas « lion »
altere(nn_b8_un_lion_pas_de_lionne, [entite(e3, tiger, p_3), neg(e3)], accepte).                             % un type disjoint
altere(nn_b8_un_lion_pas_de_lionne, [entite(e3, lion, p_3), neg(e3), mod(e3, titre)], accepte).              % N § 1 : un titre n'appuie rien
altere(nn_b8_un_lion_pas_de_lionne, [entite(e3, lion, p_3), neg(e3), mod(e3, possible)], accepte).
altere(nn_b8_un_lion_pas_de_lionne, [entite(e3, lion, p_3), neg(e3), por(e3, histoire)], accepte).            % un autre contexte
altere(nn_d0_un_puma_seul, [entite(e3, puma, p_3), neg(e3)], rejete(hypotheses)).                            % négation possible : negation_autre_sens manquante
altere(nn_d0_un_puma_seul, [entite(e3, feline, p_3), neg(e3)], rejete(hypotheses)).
altere(nn_d0_un_puma_seul, [entite(e3, lioness, p_3), neg(e3)], accepte).                                    % ne touche pas puma
altere(nn_e0_un_lion_seul_k_conn, [entite(e3, feline, p_3), neg(e3)], rejete(hypotheses)).                   % negation_non_etablie manquante
altere(nn_e0_un_lion_seul_k_conn, [entite(e3, tiger, p_3), neg(e3)], accepte).

:- begin_tests(negation_nue_graphe_altere).

test(une_negation_nue_ajoutee_au_texte, [forall(altere(Base, Extra, Att))]) :-
    cas_donnees(Base, c(_, _, _, LT, LQ, Faits, _, _)),
    preparer(Base, K, G, Q, _, _, _),
    appeler_optimise(K, G, Q, LQ, resultat(_, Els, _)), preuves_de(Els, [preuve(I, Vs0, Rg, S, Js, Hs)|_]),
    append(Faits, Extra, Faits2), graphe_de(LT, Faits2, G2),
    versions_de(K, G2, LT, LQ, Vs), Vs0 \== Vs,
    verifier_preuve(K, G2, Q, LQ, preuve(I, Vs, Rg, S, Js, Hs), V),
    (   Att == accepte -> ( V == accepte -> true ; format(user_error, "~q + ~q : verdict ~q, attendu accepte~n", [Base, Extra, V]), fail )
    ;   Att = rejete(Ctl), V = rejete(Rs), memberchk(Ctl, Rs) -> true
    ;   format(user_error, "~q + ~q : verdict ~q, attendu ~q~n", [Base, Extra, V, Att]), fail
    ).

:- end_tests(negation_nue_graphe_altere).

% =================================================================================================================
% Les propriétés générées
% =================================================================================================================
%
% Un monde de N mots w0..w(N-1) (anglais, un seul sens chacun c0..c(N-1), pas de polysémie) ; la hiérarchie : inclus(ci, cj) pour
% certains j < i (donc ci inclus dans cj, sans cycle) ; la relation « ci est inclus dans cj » est sa fermeture réflexive transitive.
% Un texte : m entités positives (de mots tirés), k négations nues (de mots tirés, chacune une entité niée sans autre assertion,
% aucune coréférence). Une requête : type(x, wQ).
%
% (P1) tous les inventaires sont attestés exhaustifs : toute négation est certaine (N04 § 3.3, 1re classe) ; le statut est, d'après
%      N § 1.1 (la négation nue réfute le type de tout référent), N § 4.3 (« prémisse niée ») et N § 4.4 (le tableau) :
%        etablie        s'il existe une entité positive r, wr inclus dans Q, sans que Q soit incluse dans un mot nié (aucun appui négatif) ni
%                       que wr le soit (la prémisse de l'appui, reformée avec son mot, n'est pas niée) ;
%        contradictoire sinon, s'il existe une entité positive r, wr inclus dans Q, et Q incluse dans un mot nié (appui négatif) ;
%        non_certifiee  sinon, s'il existe une entité positive r, wr inclus dans Q (sa prémisse est niée, l'atome n'a pas d'appui négatif) ;
%        ecartee        sinon, si Q est incluse dans un mot nié (l'entité niée est un référent, sans appui positif) ;
%        inconnue       sinon.
% (P2) aucun inventaire n'est exhaustif : aucune négation n'est certaine (N04 § 3.3 : « exhaustif(...) est certain » est exigé de T
%      et de W) et aucun mot n'a de lecture niée de façon certaine (INC-2) ; le statut est, d'après N04 § 3.2 (R1 sans exhaustivité :
%      sens_inventorie) et § 3.3 (une négation possible ne réfute ni ne contredit rien, G3) :
%        etablie_sous_hypotheses s'il existe une entité positive r, wr inclus dans Q ; inconnue sinon.

graine_nn(S) :- ( getenv('OEDIPAMAAS_GRAINE_NEGATION_NUE', A), atom_number(A, S0), integer(S0) -> S = S0 ; S = 20261207 ).
nombre_cas_nn(N) :- ( getenv('OEDIPAMAAS_CAS_NEGATION_NUE', A), atom_number(A, N0), integer(N0), N0 > 0 -> N = N0 ; N = 150 ).

% dans(+Aretes, +I, +J) : ci est inclus dans cj (fermeture réflexive transitive des arêtes I-J)
dans(As, I, J) :- dans_(As, I, J, [I]).
dans_(_, J, J, _).
dans_(As, I, J, Vus) :- member(I-K, As), \+ memberchk(K, Vus), dans_(As, K, J, [K|Vus]).

monde_aleatoire(N, As) :-
    random_between(4, 7, N), N1 is N - 1,
    findall(I-J, ( between(1, N1, I), between(0, N1, J), J < I, maybe(0.3) ), As0), sort(As0, As).

faits_du_monde(Exh, N, As, Faits) :-
    N1 is N - 1,
    findall(F, ( between(0, N1, I), mot(I, W), noeud(I, C),
                 ( F = att(sens(en, n, W, C)) ; Exh == oui, F = att(exhaustif(sens(en, n, W))) ) ), Fs1),
    findall(att(inclus(Ci, Cj)), ( member(I-J, As), noeud(I, Ci), noeud(J, Cj) ), Fs2),
    append(Fs1, Fs2, Faits).
mot(I, W) :- atom_concat(w, I, W).
noeud(I, C) :- atom_concat(c, I, C).

% un texte : M entités positives (mots tirés) et K négations nues (mots tirés), chacune une entité niée sans autre assertion
texte_aleatoire(N, Pos, Neg, Faits) :-
    N1 is N - 1, random_between(1, 3, M), random_between(1, 2, K),
    length(Pos, M), length(Neg, K),
    maplist(tirer(N1), Pos), maplist(tirer(N1), Neg),
    entites(Pos, 1, Fp, Next), entites_niees(Neg, Next, Fn),
    append(Fp, Fn, Faits).
tirer(N1, I) :- random_between(0, N1, I).
entites([], N, [], N).
entites([I|Is], N, [entite(E, W, P)|Fs], Next) :-
    mot(I, W), atom_concat(e, N, E), atom_concat(p_, N, P), N1 is N + 1, entites(Is, N1, Fs, Next).
entites_niees([], _, []).
entites_niees([I|Is], N, [entite(E, W, P), neg(E)|Fs]) :-
    mot(I, W), atom_concat(e, N, E), atom_concat(p_, N, P), N1 is N + 1, entites_niees(Is, N1, Fs).

neg_de(As, Neg, Q) :- member(T, Neg), dans(As, Q, T), !.
modele_p1(As, Pos, Neg, Q, S) :-
    findall(R, ( member(R, Pos), ( dans(As, R, Q) -> true ) ), PosQ),
    ( neg_de(As, Neg, Q) -> NegQ = oui ; NegQ = non ),
    (   NegQ == non, member(R, PosQ), \+ neg_de(As, Neg, R) -> S = etablie
    ;   PosQ \== [], NegQ == oui -> S = contradictoire
    ;   PosQ \== [] -> S = non_certifiee
    ;   NegQ == oui -> S = ecartee
    ;   S = inconnue
    ).
modele_p2(As, Pos, Q, S) :-
    (   member(R, Pos), dans(As, R, Q) -> S = etablie_sous_hypotheses ; S = inconnue ).

donnees_nn(Exh, Decalage, Ds) :-
    graine_nn(S0), S is S0 + Decalage, set_random(seed(S)), nombre_cas_nn(Nc),
    findall(d(As, Pos, Neg, Q, Faits, Fk), ( between(1, Nc, _), monde_aleatoire(N, As),
                                            texte_aleatoire(N, Pos, Neg, Faits), N1 is N - 1, random_between(0, N1, Q),
                                            faits_du_monde(Exh, N, As, Fk) ), Ds).

% pour chaque donnée : les deux moteurs, le statut du modèle, la même vue, la preuve acceptée
pb_propriete(Exh, Tag, I, d(As, Pos, Neg, Q, Faits, Fk), Pbs) :-
    atomic_list_concat([nnp, Tag, I], '_', Nom), mot(Q, WQ),
    (   Exh == oui -> modele_p1(As, Pos, Neg, Q, SA) ; modele_p2(As, Pos, Q, SA) ),
    findall(P, ( member(Mode, [complet, attestees_seules]),
                 atomic_list_concat([k04nn, Tag, I, Mode], '_', KM), reconstruire_k(KM, Nom, Mode, Fk),
                 graphe_de(en, Faits, G), Req = requete(q, type(v(x), WQ)),
                 appeler_optimise(KM, G, Req, en, resultat(S1, Els, Cpl)),
                 statut_de_reference(KM, G, Req, en, S2),
                 vue_optimisee(KM, G, Req, en, V1), vue_de_reference(KM, G, Req, en, V2),
                 preuves_de(Els, Ps),
                 (   S1 \== SA, P = statut_optimise(mode(Mode), attendu(SA), obtenu(S1), pos(Pos), neg(Neg), q(Q), aretes(As))
                 ;   S2 \== SA, P = statut_reference(mode(Mode), attendu(SA), obtenu(S2))
                 ;   Cpl \== complet, P = pas_complet(Cpl)
                 ;   V1 \== V2, P = vues_differentes
                 ;   member(Pr, Ps), verifier_preuve(KM, G, Req, en, Pr, Vd), Vd \== accepte, P = non_acceptee(Vd)
                 ) ), Pbs).

sur_les_donnees(Exh, Tag, Decalage) :-
    graine_nn(S), format(user_error, "negation nue ~w : graine ~w (OEDIPAMAAS_GRAINE_NEGATION_NUE), décalage ~w~n", [Tag, S, Decalage]),
    donnees_nn(Exh, Decalage, Ds),
    findall(I-Pb, ( nth1(I, Ds, D), avec_exceptions(pb_propriete(Exh, Tag, I, D, Pbs), Pbs), member(Pb, Pbs) ), Tous),
    signaler(Tag, Tous),
    Tous == [].

:- begin_tests(negation_nue_proprietes).

test(p1_inventaires_exhaustifs_attestes) :- sur_les_donnees(oui, p1, 0).
test(p1_seconde_graine) :- sur_les_donnees(oui, p1b, 7919).
test(p2_aucun_inventaire_exhaustif) :- sur_les_donnees(non, p2, 104729).
test(p2_seconde_graine) :- sur_les_donnees(non, p2b, 1299709).
% le générateur éprouve les statuts : chacun de ceux que le modèle prédit apparaît (le banc n'est pas vide de sens)
test(p1_distribution_des_statuts) :-
    donnees_nn(oui, 0, Ds),
    findall(S, ( member(d(As, Pos, Neg, Q, _, _), Ds), modele_p1(As, Pos, Neg, Q, S) ), Ss), msort(Ss, Sorted),
    forall(member(S, [etablie, contradictoire, non_certifiee, ecartee, inconnue]),
           ( memberchk(S, Sorted) -> true ; format(user_error, "statut jamais tiré : ~w~n", [S]), fail )).
test(p2_distribution_des_statuts) :-
    donnees_nn(non, 0, Ds),
    findall(S, ( member(d(As, Pos, _, Q, _, _), Ds), modele_p2(As, Pos, Q, S) ), Ss),
    forall(member(S, [etablie_sous_hypotheses, inconnue]),
           ( memberchk(S, Ss) -> true ; format(user_error, "statut jamais tiré : ~w~n", [S]), fail )).
% la graine variable est rejouable : la même graine donne les mêmes données
test(graine_rejouable) :-
    donnees_nn(oui, 5, A), donnees_nn(oui, 5, B), assertion(A == B).

:- end_tests(negation_nue_proprietes).
