:- encoding(utf8).
/*  La règle `pivot_sens_a_sens_0_2_2` : mono et convergence sur l'inventaire nominal COMPLET du fichier WordNet déclaré, non sur
    l'extrait. Source des attentes : docs/PIVOT_SENS_A_SENS.md, précision 0.2.2 (§ 2, fin), avec §§ 2, 3 (et 0.2.1), 3 bis (0.3 :
    I8 à I10 ; 0.3.2 : jugements), 4 (les trois valeurs de la règle) et 5 (I2, I3, I4, I7) ; docs/SPECIFICATION_K.md (§ 6.3, codes
    de sortie). Aucune attente n'est tirée d'une implémentation de 0.2.2. Données : toutes synthétiques et inventées.
    Jeux, écriture des ressources et construction repris de test_pivot_sens_a_sens.pl et test_pivot_rang2.pl.

    Boîte noire : la commande construire.pl (seul endroit où « le fichier WordNet » et « l'extrait » diffèrent : transformer/3
    ne reçoit que les entrées de l'extrait, et la spécification ne dit pas comment il recevrait le reste). Trois extractions :
      arbre    : wordnet_extraction=graines, wordnet_graines (sous-arbre ; mécanisme de la verticale), périmètre restreint ;
      fichier  : graines_fichier et wordnet_extraction=selection (perimetre_graines.pl ; mécanisme de production), restreint ;
      tout     : wordnet_extraction=tout, K non restreint.
    Sous `arbre` et `fichier`, les synsets `dans` portent chacun un lemme-graine propre ; les synsets `hors` n'en ont pas.
    Les entrées françaises sont lues parce que leur forme est aussi une forme WOLF d'un synset de l'extrait (« lest »), et non
    une graine française : sinon l'extraction par graines mettrait dans K tous les synsets visés par leurs traductions, et aucun
    lemme traduit ne serait tronqué.

    Lectures, tranchées par la précision 0.2.2 corrigée (puce « La sortie ») ou confirmées par l'orchestrateur :
      - les méthodes des relations ne changent pas de nom (pivot_sens_a_sens_0_2 au rang 1, pivot_forme_seule_0_2 au rang 2) :
        seule la valeur de regle_pivot_dbnary change ;
      - « la règle 0.2 » de 0.3 et 0.3.2 comprend 0.2.2 (visible_marque admis, jugement sur un couple de rang 2 : code 2) ;
      - « l'inventaire nominal » ne compte aucun synset de data.verb.

    I8 bis, sens par sens (précision 0.2.2, « Ce qui change, exactement », corrigé une seconde fois le 26/12) :
      - (E, C) quitte le rang 1 : pour chaque sens S qui le déterminait sous 0.2.1, ou bien C n'est plus déterminé pour S
        (justification réfutée), ou bien l'inventaire complet apporte pour S une autre détermination, nécessairement hors de K,
        qui crée une divergence ;
      - (E, C) entre au rang 1 : sous 0.2.1, divergence(D) avec C dans D, et TOUTES les déterminations de D privé de C sont
        réfutées sur l'inventaire complet.
    Ces deux phrases sont l'unité p022_i8bis_strict ; le jeu `bornes` en porte les cas positifs, négatifs et limites. La
    rédaction précédente (« toutes ses justifications 0.2.1 réfutées ») était fausse et son test est remplacé. p022_i8bis
    garde I3 (justifications retrouvées) et la divergence levée.

    Sortie (puce « La sortie » ; docs/USAGES_SORTIE.md, § 3 bis) : unité p022_sortie (sortie_noyau.pl) et p022_fusion
    (outils/sortie/fusion_rangs.pl, sur des manifestes et des lignes jouets, puis sur les manifestes de K construits).

    Unités : p022_temoins ne dépend pas de la règle 0.2.2 (doit réussir avant son implémentation) ; les autres en dépendent,
    sauf les tests dits « prémisse » ou « témoin » et quelques refus, déjà vrais avant.

    Générateur : graine fixée 2512, et graine variable OEDIPAMAAS_GRAINE (entier ; 7 par défaut).  */
% sans import dans `user` : la sortie tient pour hérité, donc étranger à K, un manifeste/1 ou un rang_relation/2 visible de `user`
:- use_module('../../oedipamaas/k/connaissances_k', []).
:- use_module('../../oedipamaas/k/lire_k').
:- use_module('../../oedipamaas/k/flux').
:- use_module('../../oedipamaas/k/transformer').
:- use_module('../../oedipamaas/k/accord').
:- use_module('../../oedipamaas/k/cles').
:- use_module('../../oedipamaas/k/format_k', [empreinte_terme/2]).
:- use_module('../../oedipamaas/socle/protocole', [valider_sortie/2]).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module(library(json)).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(pairs)).
:- use_module(library(ordsets)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module(library(sha)).

:- dynamic ici_/1, a_nettoyer/1, k_cache/2, zip_commun/1.
:- prolog_load_context(directory, D), assertz(ici_(D)).
:- at_halt(forall(retract(a_nettoyer(D)), catch(delete_directory_and_contents(D), _, true))).

methode_01(alignement_automatique(pivot_traduction_anglaise_0_1)).
methode_r2(alignement_automatique(pivot_forme_seule_0_2)).
% les méthodes ne changent pas de nom sous 0.2.2
methode_r1(V, alignement_automatique(pivot_sens_a_sens_0_2)) :- memberchk(V, [c02, vm02, c022, vm022]).

options(defaut, []).
options(v01, [config(regle_pivot_dbnary, pivot_traduction_anglaise_0_1)]).
options(c02, [config(regle_pivot_dbnary, pivot_sens_a_sens_0_2)]).
options(vm02, [config(regle_pivot_dbnary, pivot_sens_a_sens_0_2), config(pivot_rang_2, visible_marque)]).
options(c022, [config(regle_pivot_dbnary, pivot_sens_a_sens_0_2_2)]).
options(vm022, [config(regle_pivot_dbnary, pivot_sens_a_sens_0_2_2), config(pivot_rang_2, visible_marque)]).
options(valeur(V), [config(regle_pivot_dbnary, V)]).
options(deux_valeurs, [config(regle_pivot_dbnary, pivot_sens_a_sens_0_2),
                       config(regle_pivot_dbnary, pivot_sens_a_sens_0_2_2)]).

restreint(arbre).
restreint(fichier).

% =================================================================================================================================
% Les jeux : jeu(Noms : N-Lemmes-dans|hors, Verbes : N-Lemmes, Entrees : ent(Mot, 1, Sens, [Forme-NumeroDeSens (0 : sans sens)]))
% =================================================================================================================================

% les bornes d'I8 bis, chaque entrée visant un cas (jeu `bornes`, et repris tel quel dans les jeux aléatoires) :
%   padj : mono(wo) reste vrai, deux autres traductions désignent des synsets hors de K (cas « adjudant ») ;
%   pvh  : la détermination apparue hors de K est une convergence, pas un mono ;
%   pxi  : trois déterminations, les deux autres réfutées : le couple entre au rang 1 ;
%   pom  : D = deux synsets ; l'autre a deux justifications, une seule réfutée : la divergence reste ;
%   pds  : deux sens déterminaient C, un seul le perd : le couple reste au rang 1 ;
%   pdp  : deux sens le perdent, l'un par réfutation, l'autre par divergence apparue : le couple quitte le rang 1 ;
%   pne  : un lemme hors de K polysémique n'apporte aucune détermination : le couple reste au rang 1.
noms_bornes([ 95000061-[pvm]-dans, 95000062-[pva, pvb]-hors, 95000063-[pva]-hors, 95000064-[pvb]-hors,
              95000071-[xa]-dans, 95000072-[xb]-dans, 95000073-[xb]-hors, 95000074-[xc]-dans, 95000075-[xc]-hors,
              95000081-[ya]-dans, 95000082-[yb, yc]-dans, 95000083-[yb]-hors,
              95000091-[za, zc]-dans, 95000092-[za]-hors,
              95000101-[qa, qb]-dans, 95000102-[qa]-hors, 95000103-[qg]-hors,
              95000111-[wo]-dans, 95000112-[wb]-hors, 95000113-[wc]-hors,
              95000121-[ra]-dans, 95000122-[rb]-hors, 95000123-[rb]-hors ]).
entrees_bornes([ ent(padj, 1, [1], [wo-1, wb-1, wc-1]),
                 ent(pvh, 1, [1], [pvm-1, pva-1, pvb-1]),
                 ent(pxi, 1, [1], [xa-1, xb-1, xc-1]),
                 ent(pom, 1, [1], [ya-1, yb-1, yc-1]),
                 ent(pds, 1, [1, 2], [za-1, zc-2]),
                 ent(pdp, 1, [1, 2], [qa-1, qb-2, qg-2]),
                 ent(pne, 1, [1], [ra-1, rb-1]) ]).
% le synset de lest (toujours dans l'extrait, porte les formes WOLF), l'entrée `amorce` (seule graine française) et le verbe de lest
lest_nom(99000000-[lestfil]-dans).
lest_verbe(96000000-[lestverbe]).
entree_amorce(ent(amorce, 1, [1], [lestfil-1])).

jeu_de(principal, jeu(Noms, Verbes, Entrees)) :-
    lest_nom(L), lest_verbe(LV), entree_amorce(A),
    Noms = [ L,
             92000101-[wugly]-dans, 92000102-[wugly]-hors,                                        % mono perdu
             92000103-[solo, trois]-dans, 92000104-[trois]-hors,                                  % mono gardé
             92000111-[cnva, cnvb]-dans, 92000112-[cnva]-dans, 92000113-[cnvb]-dans,
             92000114-[cnva, cnvb]-hors,                                                          % convergence perdue
             92000121-[kpa, kpb]-dans, 92000122-[kpa]-dans, 92000123-[kpb]-dans,
             92000124-[kpa]-hors, 92000125-[kpb]-hors,                                            % convergence gardée
             92000131-[hca]-dans, 92000132-[hca]-dans, 92000133-[hcb]-dans, 92000134-[hcb]-dans,
             92000135-[hca, hcb]-hors,                                                            % déterminé hors de K
             92000141-[mon]-dans, 92000142-[ghost]-hors,                                          % divergence par un lemme absent de K
             92000151-[mva]-dans, 92000152-[mva, mvb]-hors,                                       % déterminé déplacé hors de K
             92000161-[var_mot]-dans, 92000162-['Var_Mot']-hors,                                  % même clé, deux graphies
             92000171-[ja, jb]-dans, 92000172-[ja]-hors, 92000173-[jb]-dans ],                    % justification changée
    Verbes = [ LV, 96000001-[solo, cnva] ],                                                       % L4
    Entrees = [ A,
                ent(alpha, 1, [1], [wugly-1]),
                ent(beta, 1, [1], [solo-1]),
                ent(gamma, 1, [1], [cnva-1, cnvb-1]),
                ent(delta, 1, [1], [kpa-1, kpb-1]),
                ent(epsilon, 1, [1], [hca-1, hcb-1]),
                ent(zeta, 1, [1], [mon-1, ghost-1]),
                ent(eta, 1, [1], [mva-1, mvb-1]),
                ent(theta, 1, [1], ['var mot'-1]),
                ent(iota, 1, [1, 2], [solo-1, trois-2]),                                          % le sens 2 cesse de déterminer
                ent(kappa, 1, [1], [ja-1, jb-1]) ].

% la divergence levée : `uni` et `tri` n'ont qu'un synset ; `bi` n'en a qu'un dans l'extrait et deux dans WordNet.
%   lambda : uni + bi  : divergence sur l'extrait, levée sur le complet (mono(bi) réfuté) ;
%   mu     : uni + tri : divergence qui reste (rien de réfuté) ;
%   nu     : uni + tri + bi : trois déterminations, une seule réfutée : la divergence reste.
jeu_de(levee, jeu(Noms, [LV], [A, ent(lambda, 1, [1], [uni-1, bi-1]), ent(mu, 1, [1], [uni-1, tri-1]),
                              ent(nu, 1, [1], [uni-1, tri-1, bi-1])])) :-
    lest_nom(L), lest_verbe(LV), entree_amorce(A),
    Noms = [ L, 92000201-[uni]-dans, 92000202-[bi]-dans, 92000203-[bi]-hors, 92000204-[tri]-dans ].

% les bornes d'I8 bis (cas décrits à noms_bornes/1)
jeu_de(bornes, jeu(Noms, [LV], [A|Es])) :-
    lest_nom(L), lest_verbe(LV), entree_amorce(A), noms_bornes(Ns), entrees_bornes(Es), Noms = [L|Ns].

% jeu pseudo-aléatoire : des cas plantés (présents quelle que soit la graine) et des synsets, lemmes et entrées au hasard
jeu_de(alea(Graine), jeu(Noms, Verbes, Entrees)) :-
    set_random(seed(Graine)),
    lest_nom(L), lest_verbe(LV), entree_amorce(A),
    findall(N-Etat, ( between(1, 24, I), N is 94000000 + I, ( maybe(0.6) -> Etat = dans ; Etat = hors ) ), Base),
    findall(W-Ns, ( between(1, 24, I), format(atom(W), 'w~d', [I]), synsets_au_hasard(24, Ns) ), Vocab),
    findall(N-Ls-Etat, ( member(N-Etat, Base), findall(W, ( member(W-Is, Vocab), member(I, Is), N =:= 94000000 + I ), Ls0),
                         sort(Ls0, Ls), Ls \== [] ), Hasard),
    Plantes = [ 95000001-[ml]-dans, 95000002-[ml]-hors,
                95000011-[cla, clb]-dans, 95000012-[cla]-dans, 95000013-[clb]-dans, 95000014-[cla, clb]-hors,
                95000021-[cka, ckb]-dans, 95000022-[cka]-dans, 95000023-[ckb]-dans, 95000024-[cka]-hors, 95000025-[ckb]-hors,
                95000031-[dm]-dans, 95000032-[dg]-hors,
                95000041-[lu]-dans, 95000042-[lb]-dans, 95000043-[lb]-hors,
                95000051-[mk]-dans ],
    noms_bornes(Bornes), entrees_bornes(EBornes),
    append([[L], Plantes, Bornes, Hasard], Noms),
    findall(N-[W], ( between(1, 3, I), N is 96000000 + I, random_between(1, 24, J), format(atom(W), 'w~d', [J]) ), Vs),
    Verbes = [LV|Vs],
    pairs_keys(Vocab, Mots0),
    append(Mots0, [ml, cla, clb, cka, ckb, dm, dg, lu, lb, inconnu, wo, wb, pva, xa, xb, yb, za, qg, rb], Mots),
    findall(E, ( between(1, 30, I), entree_au_hasard(Mots, I, E) ), Es),
    append(EBornes, Es, EsTout),
    Entrees = [ A,
                ent(pml, 1, [1], [ml-1]), ent(pcl, 1, [1], [cla-1, clb-1]), ent(pck, 1, [1], [cka-1, ckb-1]),
                ent(pdg, 1, [1], [dm-1, dg-1]), ent(plv, 1, [1], [lu-1, lb-1]), ent(pss, 1, [1], [lu-0]),
                ent(pmk, 1, [1], [mk-1])
              | EsTout ].
synsets_au_hasard(Max, Ns) :-
    (   maybe(0.45) -> K = 1 ; random_between(2, 3, K) ),
    findall(N, ( between(1, K, _), random_between(1, Max, N) ), Ns0), sort(Ns0, Ns).
entree_au_hasard(Mots, I, ent(M, 1, Sens, Trs)) :-
    format(atom(M), 'mot~d', [I]),
    random_between(0, 3, NS), findall(S, between(1, NS, S), Sens),
    random_between(0, 4, NT),
    findall(F-S, ( between(1, NT, _), random_member(F, Mots),
                   ( ( Sens == [] ; maybe(0.25) ) -> S = 0 ; random_member(S, Sens) ) ), Trs).

graine_fixe(2512).
graine_variable(G) :-
    (   getenv('OEDIPAMAAS_GRAINE', A), A \== ''
    ->  ( atom_number(A, G), integer(G) -> true ; domain_error('OEDIPAMAAS_GRAINE : un entier', A) )
    ;   G = 7
    ).
graines([F, V]) :- graine_fixe(F), graine_variable(V).

% =================================================================================================================================
% Modèle de référence, écrit d'après le § 2 et la précision 0.2.2 (indépendant du code testé)
% =================================================================================================================================

cle_wn(Lemme, K) :- atomic_list_concat(Ps, '_', Lemme), atomic_list_concat(Ps, ' ', L2), cle_recherche(L2, K).

% inventaire nominal : Portee = extrait (les synsets `dans`) | complet (tous les synsets nominaux du fichier)
inventaire(jeu(Noms, _, _), Portee, Inv) :-
    findall(K-N, ( member(N-Ls-Etat, Noms), dans_la_portee(Portee, Etat), member(Lm, Ls), cle_wn(Lm, K) ), Ps0),
    sort(Ps0, Ps), group_pairs_by_key(Ps, Gs), list_to_assoc(Gs, Inv).
dans_la_portee(complet, _).
dans_la_portee(extrait, dans).

determines(Ks, Inv, D) :-
    findall(C, ( member(W, Ks), get_assoc(W, Inv, [C]) ), M),
    findall(C, ( member(A, Ks), member(B, Ks), A @< B, get_assoc(A, Inv, CA), get_assoc(B, Inv, CB),
                 ord_intersection(CA, CB, [C]) ), V),
    append(M, V, D0), sort(D0, D).

% les couples Mot-N de la règle 0.1 : sur les synsets de K (Ext = arbre | fichier : `dans` ; tout : tous)
portee_de_k(tout, complet).
portee_de_k(Ext, extrait) :- restreint(Ext).

couples01(Jeu, Ext, Couples) :-
    Jeu = jeu(_, _, Es), portee_de_k(Ext, P), inventaire(Jeu, P, Inv),
    findall(M-N, ( member(ent(M, _, _, Trs), Es), member(F-_, Trs), cle_recherche(F, K), get_assoc(K, Inv, Ns), member(N, Ns) ),
            L0),
    sort(L0, Couples).

ks(Trs, S, Ks) :- findall(K, ( member(F-S, Trs), cle_recherche(F, K) ), Ks0), sort(Ks0, Ks).

% rang 1 : les couples de la 0.1 qu'un sens de l'entrée détermine sur l'inventaire de Portee
rang1_ref(Jeu, Ext, Portee, R1) :-
    Jeu = jeu(_, _, Es), inventaire(Jeu, Portee, Inv), couples01(Jeu, Ext, C01),
    findall(M-N, ( member(M-N, C01), memberchk(ent(M, _, Sens, Trs), Es), once(( member(S, Sens), ks(Trs, S, Ks),
                                                                               determines(Ks, Inv, [N]) )) ), R1).

% les couples dont la détermination vient d'une divergence levée : un sens qui détermine N sur le complet et diverge sur l'extrait
divergences_levees(Jeu, Ext, L) :-
    Jeu = jeu(_, _, Es), inventaire(Jeu, complet, Plein), inventaire(Jeu, extrait, Part), couples01(Jeu, Ext, C01),
    findall(M-N, ( member(M-N, C01), memberchk(ent(M, _, Sens, Trs), Es), member(S, Sens), ks(Trs, S, Ks),
                   determines(Ks, Plein, [N]), determines(Ks, Part, [_, _|_]) ), L0),
    sort(L0, L).

% Via attendue d'un couple de rang 1 (0.2.1, justifications sur l'inventaire complet) : les traductions du couple attachées à un
% sens qui le détermine, et determination(Sens, J) par sens, J étant ce que rend accord:determination/3 sur le complet
via_ref(Jeu, M-N, Trs_att, Dets) :-
    Jeu = jeu(_, _, Es), inventaire(Jeu, complet, Plein), inventaire(Jeu, extrait, _),
    memberchk(ent(M, K, Sens, Trs), Es),
    findall(S-J, ( member(S, Sens), ks(Trs, S, Ks), accord:determination(Ks, Plein, determine(N, J)) ), SJs),
    findall(determination(Iri, J), ( member(S-J, SJs), ws_iri(S, M, K, Iri) ), Dets0), sort(Dets0, Dets),
    findall(Iri, ( nth1(I, Trs, F-S), memberchk(S-_, SJs), cle_recherche(F, Cle), get_assoc(Cle, Plein, Ns), memberchk(N, Ns),
                   tr_iri(I, M, K, Iri) ), T0),
    sort(T0, Trs_att).

ws_iri(S, M, K, Iri) :- format(atom(Iri), 'http://kaiko.getalp.org/dbnary/fra/__ws_~d_~w__nom__~d', [S, M, K]).
tr_iri(I, M, K, Iri) :- format(atom(Iri), 'http://kaiko.getalp.org/dbnary/fra/__tr_eng_~d_~w__nom__~d', [I, M, K]).
entree_iri(M, K, Iri) :- format(atom(Iri), 'http://kaiko.getalp.org/dbnary/fra/~w__nom__~d', [M, K]).

concept_n(N, C) :- format(atom(C), 'wn30:~|~`0t~d~8+-n', [N]).
numero(C, N) :- atom_concat('wn30:', Reste, C), sub_atom(Reste, 0, 8, _, A), atom_number(A, N).
mot_de(Iri, M) :-
    atom_concat('http://kaiko.getalp.org/dbnary/fra/', R, Iri), atomic_list_concat([M, nom, _], '__', R).

% =================================================================================================================================
% Lecture d'un K construit
% =================================================================================================================================

% les alignements DBnary : a(Mot-N, Methode, Statut, Via)
alignements(Ts, As) :-
    findall(a(Mot-N, M, S, Via), ( member(alignement(_, dbnary_fr, _, E, _, _, C, M, S, Via), Ts), mot_de(E, Mot), numero(C, N) ),
            L0),
    msort(L0, As).
couples_k(Ts, L) :- alignements(Ts, As), findall(C, member(a(C, _, _, _), As), L0), msort(L0, L).
rang1_k(V, Ts, L) :- alignements(Ts, As), findall(C, ( member(a(C, M, _, _), As), methode_r1(V, M) ), L0), sort(L0, L).
rang2_k(Ts, L) :- methode_r2(M), alignements(Ts, As), findall(C, member(a(C, M, _, _), As), L0), sort(L0, L).

relations(Ts, L) :-
    findall(r(Mot-N, M, Id), ( member(relation(Id, lexicalisation, [e(dbnary_fr, _, E), C], M, _, _), Ts),
                               mot_de(E, Mot), numero(C, N) ), L0),
    msort(L0, L).
couples_relations(Ts, L) :- relations(Ts, Rs), findall(C, member(r(C, _, _), Rs), L0), msort(L0, L).
couples_marques(Ts, L) :-
    relations(Ts, Rs), findall(C, ( member(rang_relation(Id, 2), Ts), memberchk(r(C, _, Id), Rs) ), L0), msort(L0, L).

% =================================================================================================================================
% Écriture des ressources et construction (reprises de test_pivot_rang2.pl)
% =================================================================================================================================

nouveau_dossier(D) :- tmp_file(k_p022, D), make_directory_path(D), assertz(a_nettoyer(D)).
chemin(D, N, P) :- atomic_list_concat([D, '/', N], P).
ecrire(Chemin, Texte) :-
    file_directory_name(Chemin, Dir), make_directory_path(Dir),
    setup_call_cleanup(open(Chemin, write, S, [encoding(utf8)]), write(S, Texte), close(S)).
ecrire_bz2(Chemin, Texte) :-
    file_name_extension(Brut, bz2, Chemin), ecrire(Brut, Texte),
    process_create(path(bzip2), ['-f', '-q', Brut], [process(P)]), process_wait(P, exit(0)).

% sous une extraction restreinte, un synset `dans` reçoit un lemme-graine propre ; le synset de lest a déjà le sien
graine_de(N, G) :- ( N =:= 99000000 -> G = lestfil ; format(atom(G), 'g~d', [N]) ).
lemmes_ecrits(Ext, N-Ls-Etat, Ms) :-
    (   restreint(Ext), Etat == dans, graine_de(N, G), \+ memberchk(G, Ls) -> append(Ls, [G], Ms) ; Ms = Ls ).

entete("  1 Echantillon synthetique : licence inventee\n").
mots_ligne(Ls, Nb, Mots) :-
    length(Ls, Nb), findall(X, ( member(Lm, Ls), format(string(X), "~w 0", [Lm]) ), Xs), atomics_to_string(Xs, " ", Mots).
data_noun(Ext, Noms, Texte) :-
    findall(L, ( member(S, Noms), S = N-_-_, lemmes_ecrits(Ext, S, Ls), mots_ligne(Ls, Nb, Mots),
                 format(string(L), "~d 03 n ~|~`0t~16r~2+ ~s 000 | un nom~n", [N, Nb, Mots]) ), Lignes),
    entete(H), atomics_to_string([H|Lignes], Texte).
data_verb(Verbes, Texte) :-
    findall(L, ( member(N-Ls, Verbes), mots_ligne(Ls, Nb, Mots),
                 format(string(L), "~d 29 v ~|~`0t~16r~2+ ~s 000 00 | un verbe~n", [N, Nb, Mots]) ), Lignes),
    entete(H), atomics_to_string([H|Lignes], Texte).

prefixes("@prefix dbnary: <http://kaiko.getalp.org/dbnary#> .
@prefix dbn-fra: <http://kaiko.getalp.org/dbnary/fra/> .
@prefix lexinfo: <http://www.lexinfo.net/ontology/2.0/lexinfo#> .
@prefix lexvo: <http://lexvo.org/id/iso639-3/> .
@prefix ontolex: <http://www.w3.org/ns/lemon/ontolex#> .
@prefix rdfs: <http://www.w3.org/2000/01/rdf-schema#> .
@prefix lime: <http://www.w3.org/ns/lemon/lime#> .
@prefix dcterms: <http://purl.org/dc/terms/> .
").
entree_ttl(ent(M, K, Sens, _), T) :-
    findall(R, ( member(N, Sens), format(string(R), "dbn-fra:__ws_~d_~w__nom__~d", [N, M, K]) ), Refs),
    findall(D, ( member(R, Refs), format(string(D), "~s a ontolex:LexicalSense .~n", [R]) ), Ds),
    atomics_to_string(Ds, Decl),
    ( Refs == [] -> Lien = "" ; atomics_to_string(Refs, ", ", Liste), format(string(Lien), " ;~n    ontolex:sense ~s", [Liste]) ),
    format(string(T), "dbn-fra:~w__nom__~d a ontolex:LexicalEntry, ontolex:Word ;
    rdfs:label \"~w\"@fr ;
    lexinfo:partOfSpeech lexinfo:noun~s .
~s", [M, K, M, Lien, Decl]).
tr_ttl(M, K, I, F, T) :-
    format(string(T), "dbn-fra:__tr_eng_~d_~w__nom__~d a dbnary:Translation ;
    dbnary:isTranslationOf dbn-fra:~w__nom__~d ;
    dbnary:targetLanguage lexvo:eng ;
    dbnary:writtenForm \"~w\"@en .
", [I, M, K, M, K, F]).
lien_ttl(M, K, I, N, T) :-
    ( N =:= 0 -> T = ""
    ; format(string(T), "dbn-fra:__tr_eng_~d_~w__nom__~d dbnary:isTranslationOf dbn-fra:__ws_~d_~w__nom__~d .
", [I, M, K, N, M, K]) ).
dbnary_textes(Entrees, Onto, Enh, Lime) :-
    prefixes(P),
    findall(T, ( member(E, Entrees), entree_ttl(E, T) ), Es),
    findall(T, ( member(ent(M, K, _, Trs), Entrees), nth1(I, Trs, F-_), tr_ttl(M, K, I, F, T) ), Ts),
    findall(T, ( member(ent(M, K, _, Trs), Entrees), nth1(I, Trs, _-N), lien_ttl(M, K, I, N, T) ), Ls),
    append([[P], Es, Ts], O0), atomics_to_string(O0, Onto),
    atomics_to_string([P|Ls], Enh),
    atomics_to_string([P, "<http://kaiko.getalp.org/dbnary/fra/fra_dbnary_lexicon> a lime:Lexicon ;
    dbnary:wiktionaryDumpVersion \"20261101\" ;
    dcterms:created \"2026-11-01\" .
"], Lime).

aat_h("<http://vocab.getty.edu/aat/90000101> <http://vocab.getty.edu/ontology#broaderPreferred> <http://vocab.getty.edu/aat/90000100> .
").
aat_s("<http://vocab.getty.edu/aat/90000100> <http://www.w3.org/1999/02/22-rdf-syntax-ns#type> <http://vocab.getty.edu/ontology#Concept> .
<http://vocab.getty.edu/aat/90000101> <http://www.w3.org/1999/02/22-rdf-syntax-ns#type> <http://vocab.getty.edu/ontology#Concept> .
").
aat_t("<http://vocab.getty.edu/aat/90000100> <http://www.w3.org/2008/05/skos-xl#prefLabel> <http://vocab.getty.edu/aat/term/9100000001> .
<http://vocab.getty.edu/aat/term/9100000001> <http://www.w3.org/2008/05/skos-xl#literalForm> \"lest thesaurus\"@en .
<http://vocab.getty.edu/aat/90000101> <http://www.w3.org/2008/05/skos-xl#prefLabel> <http://vocab.getty.edu/aat/term/9100000002> .
<http://vocab.getty.edu/aat/term/9100000002> <http://www.w3.org/2008/05/skos-xl#literalForm> \"lest fils\"@en .
").
zip_aat(Zip) :- zip_commun(Zip), !.
zip_aat(Zip) :-
    nouveau_dossier(D),
    chemin(D, 'AATOut_HierarchicalRels.nt', FH), aat_h(TH), ecrire(FH, TH),
    chemin(D, 'AATOut_1Subjects.nt', FS), aat_s(TS), ecrire(FS, TS),
    chemin(D, 'AATOut_2Terms.nt', FT), aat_t(TT), ecrire(FT, TT),
    chemin(D, 'explicit.zip', Zip),
    process_create(path(zip), ['-q', '-X', '-j', Zip, FH, FS, FT], [process(Pz)]), process_wait(Pz, exit(0)),
    assertz(zip_commun(Zip)).

% les termes de configuration propres à l'extraction
config_extraction(tout, _, _, [config(perimetre_restreint, false), config(wordnet_extraction, tout)]).
config_extraction(arbre, _, Noms,
                  [config(perimetre_restreint, true), config(wordnet_extraction, graines), config(wordnet_graines, Gs)]) :-
    findall(G, ( member(N-_-dans, Noms), graine_de(N, G) ), Gs).
config_extraction(fichier, D, Noms, Cfg) :-
    findall(graine(en, n, G), ( member(N-_-dans, Noms), graine_de(N, G) ), Gn),
    lest_verbe(_-[V]), append(Gn, [graine(en, v, V), graine(fr, n, amorce)], Graines),
    chemin(D, 'graines/graines.pl', FG),
    findall(L, ( member(T, Graines), format(string(L), "~q.~n", [T]) ), Ls), atomics_to_string(Ls, TG), ecrire(FG, TG),
    empreinte_fichier(FG, HG), chemin(D, graines, RG),
    Cfg = [ config(perimetre_restreint, true), config(wordnet_extraction, selection), config(graines_fichier, FG),
            ressource(graines_essai, '0.1', 'propre au projet', redaction, 'essai', '2026-12-07'),
            licence(graines_essai, 'propre au projet', non, non, permise),
            config(chemins_ressource, r(graines_essai, RG)), config(empreinte_declaree, d(FG, HG)) ].

ecrire_config(D, Ext, jeu(Noms, Verbes, Entrees), Options, Jugements, Config) :-
    chemin(D, 'wn/dict/data.noun', N), data_noun(Ext, Noms, TN), ecrire(N, TN),
    chemin(D, 'wn/dict/data.verb', V), data_verb(Verbes, TVb), ecrire(V, TVb),
    dbnary_textes(Entrees, TO, TE, TL),
    chemin(D, 'dbnary/fr_dbnary_ontolex.ttl.bz2', DO), ecrire_bz2(DO, TO),
    chemin(D, 'dbnary/fr_dbnary_enhancement.ttl.bz2', DE), ecrire_bz2(DE, TE),
    chemin(D, 'dbnary/fr_dbnary_lime.ttl.bz2', DL), ecrire_bz2(DL, TL),
    chemin(D, 'jugements.pl', J), ecrire(J, Jugements),
    lest_nom(Lest-_-_),
    findall(L, ( member(ent(M, _, _, _), Entrees), format(string(L), "~d-n\tfra:lemma\t~w~n", [Lest, M]) ), LW0),
    sort(LW0, LW),
    atomics_to_string(["# wolf\tfra\thttps://example.invalid/synthetique\tCeCILL-C\n"|LW], TW),
    chemin(D, 'omw/wn-data-fra.tab', W), ecrire(W, TW),
    zip_aat(ZipCommun),
    chemin(D, 'aat/explicit.zip', Zip), file_directory_name(Zip, ZD), make_directory_path(ZD), copy_file(ZipCommun, Zip),
    maplist([F, H]>>empreinte_fichier(F, H), [N, V, W, DO, DE, DL, Zip], [HN, HV, HW, HDO, HDE, HDL, HZ]),
    chemin(D, wn, RWn), chemin(D, omw, ROmw), chemin(D, dbnary, RDb), chemin(D, aat, RAat),
    config_extraction(Ext, D, Noms, CfgExt),
    Cfg0 = [
        config(nom_de_la_configuration, 'pivot 022 synthetique'),
        config(pivot, wordnet30),
        config(familles_editoriales, [wordnet]),
        config(jugements, 'jugements.pl'),
        config(redaction_fichier, 'config.pl'),
        historique(aucun, 'K d essai : aucun jugement'),
        k_nomme(k_p022_essai, [wordnet30, wolf, dbnary_fr, aat, redaction], [attestee], [], iconographie_fr, complet),
        regle_statut(statut_effectif_0_1, '0.1', 'regle du statut effectif de l essai'),
        regle_passage('regle:hyperonymie_vers_inclusion_0_1', '0.1', 'l hyperonymie nominale de l essai vaut inclusion',
                      'justification de l essai', hyperonymie, inclusion, [instance_n_est_pas_une_inclusion]),
        ressource(wordnet30, '3.0', 'licence WordNet de l essai', wordnet, 'https://example.invalid/wordnet', '2026-11-23'),
        ressource(wolf, 'essai 1.0 (fra)', 'CeCILL-C', wolf, 'https://example.invalid/wolf', '2026-11-24'),
        licence(wolf, 'CeCILL-C', oui, oui, partage_identique),
        config(chemins_ressource, r(wolf, ROmw)), config(empreinte_declaree, d(W, HW)),
        config(wolf_fichier, W), config(wolf_version, 'essai 1.0 (fra)'),
        ressource(aat, 'essai, Last-Modified 17/10/2026', 'ODC-By 1.0', thesaurus, 'https://example.invalid/aat', '2026-11-28'),
        licence(aat, 'ODC-By 1.0', oui, non, avec_attribution),
        config(chemins_ressource, r(aat, RAat)), config(empreinte_declaree, d(Zip, HZ)),
        config(aat_zip, Zip), config(aat_version, 'essai, Last-Modified 17/10/2026'), config(aat_extraction, tout),
        config(aat_membre_hierarchie, 'AATOut_HierarchicalRels.nt'), config(aat_membre_sujets, 'AATOut_1Subjects.nt'),
        config(aat_membre_termes, 'AATOut_2Terms.nt'),
        ressource(dbnary_fr, 'extraction essai du dump 20261101', 'CC BY-SA 4.0', dbnary, 'https://example.invalid/dbnary', '2026-11-28'),
        ressource(redaction, '0.1', 'propre au projet', redaction, 'ecrit a la main', '2026-12-06'),
        licence(wordnet30, 'licence WordNet de l essai', oui, non, avec_attribution),
        licence(dbnary_fr, 'CC BY-SA 4.0', oui, oui, partage_identique),
        licence(redaction, 'propre au projet', non, non, permise),
        config(chemins_ressource, r(wordnet30, RWn)), config(chemins_ressource, r(dbnary_fr, RDb)),
        config(empreinte_declaree, d(N, HN)), config(empreinte_declaree, d(V, HV)),
        config(empreinte_declaree, d(DO, HDO)), config(empreinte_declaree, d(DE, HDE)), config(empreinte_declaree, d(DL, HDL)),
        config(wordnet_fichier, N), config(wordnet_version, '3.0'), config(wordnet_autres_fichiers, [f(v, V)]),
        config(dbnary_dossier, RDb), config(dbnary_version, 'extraction essai du dump 20261101'),
        config(dbnary_telechargement, '2026-11-28'), config(dbnary_ontolex, 'fr_dbnary_ontolex.ttl.bz2'),
        config(dbnary_enhancement, 'fr_dbnary_enhancement.ttl.bz2'), config(dbnary_lime, 'fr_dbnary_lime.ttl.bz2'),
        config(dbnary_entrees, cles)
    ],
    append([Cfg0, CfgExt, Options], Cfg),
    chemin(D, 'config.pl', Config),
    setup_call_cleanup(open(Config, write, S, [encoding(utf8)]), forall(member(T, Cfg), format(S, "~q.~n", [T])), close(S)).

construire_dans(Config, Sortie, Code, Err) :-
    ici_(Ici), atomic_list_concat([Ici, '/../../oedipamaas/k/construire.pl'], Construire),
    process_create(path(swipl), [Construire, '--config', Config, '--sortie', Sortie],
                   [environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(P)]),
    read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
    process_wait(P, exit(Code)).

% k(Code, Err, Dossier, Sortie, TermesK, Manifeste)
construit(Jeu, Ext, V, K) :- construit(Jeu, Ext, V, "% aucun jugement\n", K).
construit(Jeu, Ext, V, Jug, K) :-
    Cle = c(Jeu, Ext, V, Jug),
    (   k_cache(Cle, K0) -> K = K0
    ;   once(jeu_de(Jeu, J)), options(V, Os),
        nouveau_dossier(D), ecrire_config(D, Ext, J, Os, Jug, Config), chemin(D, sortie, S),
        construire_dans(Config, S, Code, Err),
        chemin(S, 'k.pl', KPl), chemin(S, 'manifeste.pl', MPl),
        (   memberchk(Code, [0, 1]), exists_file(KPl)
        ->  lire_termes(KPl, k, Ts), lire_termes(MPl, manifeste, Man)
        ;   Ts = [], Man = []
        ),
        K = k(Code, Err, D, S, Ts, Man),
        assertz(k_cache(Cle, K))
    ).
exiger_code_0(0, _) :- !.
exiger_code_0(Code, Err) :- format(user_error, "construction de K : code ~w~n~s~n", [Code, Err]), fail.
termes_k(Jeu, Ext, V, Ts) :- construit(Jeu, Ext, V, k(Code, Err, _, _, Ts, _)), exiger_code_0(Code, Err), !.
manifeste_k(Jeu, Ext, V, M) :- construit(Jeu, Ext, V, k(Code, Err, _, _, _, M)), exiger_code_0(Code, Err), !.
sortie_k(Jeu, Ext, V, S) :- construit(Jeu, Ext, V, k(Code, Err, _, S, _, _)), exiger_code_0(Code, Err), !.

% =================================================================================================================================
% Comparaison « au nom de règle près » : les méthodes ne changent pas de nom, donc k.pl est le même terme pour terme ; seul
% l'empreinte du fichier de configuration est écartée (la règle n'est nommée qu'au manifeste, comparé à part)
% =================================================================================================================================

hors_config(Ts, L) :- exclude([T]>>(subsumes_term(fichier(_, redaction, 'config.pl', _, _), T)), Ts, L).
normaliser(Ts0, L) :- hors_config(Ts0, Ts), msort(Ts, L).
mentionne(T, A) :- ( T == A -> true ; compound(T), T =.. [_|Args], member(X, Args), mentionne(X, A) ), !.

violations_k(Jeu, Ext, V, L) :-
    sortie_k(Jeu, Ext, V, S), chemin(S, 'violations.pl', P),
    setup_call_cleanup(open(P, read, F, [encoding(utf8)]), lire_tout(F, Vs), close(F)),
    msort(Vs, L).
lire_tout(F, L) :- read_term(F, T, []), ( T == end_of_file -> L = [] ; L = [T|R], lire_tout(F, R) ).

% les termes du pivot d'un K, et leur empreinte (I4)
terme_pivot(alignement(_, dbnary_fr, _, _, _, _, _, _, _, _)).
terme_pivot(relation(_, lexicalisation, [e(dbnary_fr, _, _), _], _, _, _)).
terme_pivot(vote(_, _, _, _, _, _)).
terme_pivot(rang_relation(_, _)).
terme_pivot(qualification(_, _, _, _, _)).
terme_pivot(ouvert_k(_, _, _, _, _, _)).
empreinte_pivot(Ts, H) :-
    include([T]>>(\+ \+ terme_pivot(T)), Ts, L0), msort(L0, L),
    with_output_to(string(S), ( member(T, L), write_canonical(T), nl, fail ; true )),
    sha_hash(S, B, [algorithm(sha256), encoding(utf8)]), hex_bytes(H, B).

% =================================================================================================================================
% Les attentes écrites à la main sur le jeu principal
% =================================================================================================================================

att_couples([ alpha-92000101, amorce-99000000, beta-92000103, delta-92000121, delta-92000122, delta-92000123,
              epsilon-92000131, epsilon-92000132, epsilon-92000133, epsilon-92000134, eta-92000151,
              gamma-92000111, gamma-92000112, gamma-92000113, iota-92000103, kappa-92000171, kappa-92000173,
              theta-92000161, zeta-92000141 ]).
att_rang1(c02, [ alpha-92000101, amorce-99000000, beta-92000103, delta-92000121, eta-92000151, gamma-92000111,
                 iota-92000103, kappa-92000171, theta-92000161, zeta-92000141 ]).
att_rang1(c022, [ amorce-99000000, beta-92000103, delta-92000121, iota-92000103, kappa-92000171 ]).
att_rang2(V, R2) :- att_couples(C), att_rang1(V, R1), ord_subtract(C, R1, R2).
att_couples_levee([ amorce-99000000, lambda-92000201, lambda-92000202, mu-92000201, mu-92000204,
                    nu-92000201, nu-92000202, nu-92000204 ]).
att_rang2_levee([ lambda-92000202, mu-92000201, mu-92000204, nu-92000201, nu-92000202, nu-92000204 ]).

att_bornes(couples, [ amorce-99000000, padj-95000111, pdp-95000101, pds-95000091, pne-95000121, pom-95000081, pom-95000082,
                      pvh-95000061, pxi-95000071, pxi-95000072, pxi-95000074 ]).
att_bornes(c02, [ amorce-99000000, padj-95000111, pdp-95000101, pds-95000091, pne-95000121, pvh-95000061 ]).
att_bornes(c022, [ amorce-99000000, pds-95000091, pne-95000121, pxi-95000071 ]).

hors_de_k([92000102, 92000104, 92000114, 92000124, 92000125, 92000135, 92000142, 92000152, 92000162, 92000172]).

% =================================================================================================================================
% Jugements (forme reprise de test_pivot_rang2.pl)
% =================================================================================================================================

jugement_alpha(Texte, Iri, C) :-
    entree_iri(alpha, 1, Iri), concept_n(92000101, C),
    format(string(Texte), "~q.~n", [jugement(jug_alpha, lexicalisation(dbnary_fr, Iri, C), attestee, personne(relectrice_a),
                                             relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29',
                                             'justification de l essai', [])]).

% =================================================================================================================================
:- begin_tests(p022_temoins).

% prémisse : les listes écrites à la main et le modèle de référence s'accordent (sinon les attentes seraient fausses)
test(premisse_le_modele_donne_les_listes_ecrites_a_la_main, [true(X == Y)]) :-
    once(jeu_de(principal, J)), couples01(J, arbre, C), rang1_ref(J, arbre, extrait, A), rang1_ref(J, arbre, complet, B),
    att_couples(C0), att_rang1(c02, A0), att_rang1(c022, B0), X = [C, A, B], Y = [C0, A0, B0].
% prémisse : aucune divergence levée sur le jeu principal (aucun couple n'y entre au rang 1)
test(premisse_le_jeu_principal_n_a_aucune_divergence_levee, [true(L == [])]) :-
    once(jeu_de(principal, J)), divergences_levees(J, arbre, L).
% les deux mouvements, avec accord:determination/3 lui-même (celle que la spécification désigne)
test(premisse_une_divergence_disparait_sur_l_inventaire_complet, [true(A-B == divergence([x, y])-determine(x, mono(uni)))]) :-
    list_to_assoc([uni-[x], bi-[y]], Extrait), list_to_assoc([uni-[x], bi-[y, z]], Complet),
    accord:determination([uni, bi], Extrait, A), accord:determination([uni, bi], Complet, B).
% un lemme absent de K fait apparaître une divergence : mono(mon) reste vrai sur le complet, le couple quitte pourtant le rang 1
test(premisse_une_divergence_apparait_sans_refuter_la_justification,
     [true(A-B-R == determine(x, mono(mon))-divergence([x, y])-intacte)]) :-
    list_to_assoc([mon-[x]], Extrait), list_to_assoc([mon-[x], ghost-[y]], Complet),
    accord:determination([ghost, mon], Extrait, A), accord:determination([ghost, mon], Complet, B),
    ( refutee(Complet, x, mono(mon)) -> R = refutee ; R = intacte ).
test(premisse_le_modele_du_jeu_de_la_divergence_levee, [true(C-A-B == C0-[amorce-99000000]-[amorce-99000000, lambda-92000201])]) :-
    once(jeu_de(levee, J)), couples01(J, arbre, C), rang1_ref(J, arbre, extrait, A), rang1_ref(J, arbre, complet, B),
    att_couples_levee(C0).
test(premisse_le_modele_du_jeu_des_bornes, [true(X == Y)]) :-
    once(jeu_de(bornes, J)), couples01(J, arbre, C), rang1_ref(J, arbre, extrait, A), rang1_ref(J, arbre, complet, B),
    att_bornes(couples, C0), att_bornes(c02, A0), att_bornes(c022, B0), X = [C, A, B], Y = [C0, A0, B0].
% prémisse : dans le cas « adjudant », la justification du couple n'est pas réfutée, et le sens diverge sur le complet
test(premisse_adjudant_justification_intacte_et_divergence, [true(R-D == intacte-divergence([95000111, 95000112, 95000113]))]) :-
    once(jeu_de(bornes, J)), inventaire(J, complet, P),
    ( refutee(P, 95000111, mono(wo)) -> R = refutee ; R = intacte ),
    accord:determination([wb, wc, wo], P, D).
test(premisse_le_generateur_exerce_les_cas, [true(Manques == [])]) :-
    graines(Gs),
    findall(G-X, ( member(G, Gs), once(jeu_de(alea(G), J)), manque_au_generateur(J, X) ), Manques).

% l'extraction est bien restreinte : les synsets `hors` ne sont pas dans K, et 0.2 y met au rang 1 ce que 0.2.2 doit en retirer
test(la_0_2_sur_l_extrait, [forall(restreint(Ext)), true(C-R1 == C0-A0)]) :-
    termes_k(principal, Ext, c02, Ts), couples_k(Ts, C), rang1_k(c02, Ts, R1), att_couples(C0), att_rang1(c02, A0).
test(les_synsets_hors_de_l_extrait_ne_sont_pas_dans_k, [forall(restreint(Ext)), true(Presents == [])]) :-
    termes_k(principal, Ext, c02, Ts), hors_de_k(H),
    findall(N, ( member(N, H), concept_n(N, C), member(concept(C, _, _, _, _), Ts) ), Presents).

test(la_0_1_est_inchangee, [forall(restreint(Ext)), true(C-Ms-Ss == C0-[M]-[proposee])]) :-
    termes_k(principal, Ext, v01, Ts), alignements(Ts, As), couples_k(Ts, C), att_couples(C0), methode_01(M),
    findall(X, member(a(_, X, _, _), As), Ms0), sort(Ms0, Ms),
    findall(X, member(a(_, _, X, _), As), Ss0), sort(Ss0, Ss).
test(le_defaut_est_la_0_1, [forall(restreint(Ext)), true(A == B)]) :-
    termes_k(principal, Ext, defaut, T1), termes_k(principal, Ext, v01, T2), hors_config(T1, A), hors_config(T2, B), A \== [].
% I4 : empreintes des termes du pivot, calculées sur le commit 0ced9fac (avant l'implémentation de 0.2.2). La 0.2 (0.2.1) reste
% une valeur distincte de la règle (§ 4) : son résultat sur l'extrait ne change pas non plus.
test(gel_des_termes_du_pivot_d_avant_la_modification, [forall(gel(Ext, V, H)), true(Lu == H)]) :-
    termes_k(principal, Ext, V, Ts), empreinte_pivot(Ts, Lu).

test(une_valeur_inconnue_est_une_erreur_de_transformer, [forall(valeur_inconnue(V)), true(I == erreur)]) :-
    catch(( transformer:regle_pivot_config([config(regle_pivot_dbnary, V)], _) -> I = accepte ; I = echec ),
          error(_, _), I = erreur).
% code 2, et rien d'écrit
test(une_valeur_inconnue_refuse_la_construction, [forall(member(V, [pivot_sens_a_sens_0_2_1, pivot_sens_a_sens_0_2_3])),
                                                   true(C-Ecrit == 2-[])]) :-
    construit(principal, arbre, valeur(V), k(C, _, _, S, _, _)),
    findall(F, ( member(F, ['k.pl', 'manifeste.pl']), chemin(S, F, P), exists_file(P) ), Ecrit).
test(la_regle_declaree_deux_fois_est_une_erreur, [true(C == 2)]) :-
    construit(principal, arbre, deux_valeurs, k(C, _, _, _, _, _)).

:- end_tests(p022_temoins).

valeur_inconnue(pivot_sens_a_sens_0_2_1).          % 0.2.1 est le nom d'une précision, pas d'une valeur (§ 4)
valeur_inconnue(pivot_sens_a_sens_0_2_3).
valeur_inconnue(pivot_sens_a_sens_022).
valeur_inconnue('pivot_sens_a_sens_0_2_2 ').
valeur_inconnue('PIVOT_SENS_A_SENS_0_2_2').
valeur_inconnue(pivot_forme_seule_0_2).
valeur_inconnue("pivot_sens_a_sens_0_2_2").

gel(arbre, defaut, 'fcd75d8698a433450e9d1305c6ba9f0493a3162ce6d66e5975ecd103bcbb4c77').
gel(arbre, v01, 'fcd75d8698a433450e9d1305c6ba9f0493a3162ce6d66e5975ecd103bcbb4c77').
gel(arbre, c02, 'ed5156e6e6ee78515907d75f114e86fc36ba81048bde889e222d4a46f30b9b6f').
gel(fichier, c02, '1a41026a4ff310da73d421a598ab56a6a1474e2d072da3a0206179b99cbc2927').

% ce qu'un jeu aléatoire doit exercer : des couples perdus, des couples gardés, une divergence levée, un K à rang 2
manque_au_generateur(J, perdus) :-
    rang1_ref(J, arbre, extrait, A), rang1_ref(J, arbre, complet, B), ord_subtract(A, B, P), length(P, N), N < 2.
manque_au_generateur(J, gardes) :-
    rang1_ref(J, arbre, extrait, A), rang1_ref(J, arbre, complet, B), ord_intersection(A, B, I), length(I, N), N < 3.
manque_au_generateur(J, divergence_levee) :- divergences_levees(J, arbre, []).
manque_au_generateur(J, hors_de_k) :- J = jeu(Noms, _, _), \+ member(_-_-hors, Noms).
manque_au_generateur(J, Cas) :-
    member(Cas, [quitte_refutee, quitte_divergence_apparue, entre_contre_deux_determinations]), \+ exerce(J, Cas).
% les cas d'I8 bis présents dans un jeu, d'après le modèle seul
exerce(J, Cas) :-
    inventaire(J, extrait, E), inventaire(J, complet, P), rang1_ref(J, arbre, extrait, A), rang1_ref(J, arbre, complet, B),
    ord_subtract(A, B, Q), ord_subtract(B, A, N0),
    (   member(M-N, Q), sens_de(J, M, _, Ks), accord:determination(Ks, E, determine(N, _)),
        accord:determination(Ks, P, R), concepts_de(R, D),
        ( memberchk(N, D) -> Cas = quitte_divergence_apparue ; Cas = quitte_refutee )
    ;   member(M-N, N0), sens_de(J, M, _, Ks), accord:determination(Ks, P, determine(N, _)),
        accord:determination(Ks, E, divergence([_, _, _|_])), Cas = entre_contre_deux_determinations
    ).

% =================================================================================================================================
:- begin_tests(p022_regle).

test(la_valeur_est_acceptee_par_la_configuration, [true(R == pivot_sens_a_sens_0_2_2)]) :-
    transformer:regle_pivot_config([config(regle_pivot_dbnary, pivot_sens_a_sens_0_2_2)], R).
test(la_construction_reussit, [forall(( member(Ext, [arbre, fichier, tout]), member(V, [c022, vm022]) )), true(C == 0)]) :-
    construit(principal, Ext, V, k(C, Err, _, _, _, _)), ( C == 0 -> true ; format(user_error, "~s~n", [Err]) ).

% --- (1) mono perdu : alpha, `wugly` a un synset dans l'extrait et deux dans WordNet ------------------------------------------
test(mono_perdu_au_rang_2_en_cache, [forall(restreint(Ext)), true(L == [a(alpha-92000101, M2, rang_inferieur, [Tr])])]) :-
    methode_r2(M2), tr_iri(1, alpha, 1, Tr),
    termes_k(principal, Ext, c022, Ts), alignements(Ts, As), include([a(alpha-_, _, _, _)]>>true, As, L).
test(mono_perdu_sans_relation_ni_vote_en_cache, [forall(restreint(Ext)), true(R-Vo == []-[])]) :-
    termes_k(principal, Ext, c022, Ts), relations(Ts, Rs), include([r(alpha-_, _, _)]>>true, Rs, R),
    entree_iri(alpha, 1, Iri), concept_n(92000101, C),
    findall(x, ( member(vote(_, _, C, Es, _, _), Ts), member(e(dbnary_fr, _, Iri), Es) ), Vo).
test(mono_perdu_marque_au_rang_2_en_visible_marque, [forall(restreint(Ext)), true(Ms == [M2-proposee]-oui)]) :-
    methode_r2(M2), termes_k(principal, Ext, vm022, Ts), alignements(Ts, As),
    findall(M-S, member(a(alpha-92000101, M, S, _), As), L),
    couples_marques(Ts, Cm), ( memberchk(alpha-92000101, Cm) -> Marque = oui ; Marque = non ), Ms = L-Marque.
% négatif : un lemme à un seul synset dans WordNet reste au rang 1, et un synset VERBAL de même lemme ne compte pas (L4)
test(mono_garde_malgre_un_verbe_de_meme_lemme, [forall(restreint(Ext)), true(L == [J])]) :-
    tr_iri(1, beta, 1, Tr), ws_iri(1, beta, 1, S), J = [Tr, determination(S, mono(solo))],
    termes_k(principal, Ext, c022, Ts), alignements(Ts, As),
    findall(Via, ( member(a(beta-92000103, M, proposee, Via), As), methode_r1(c022, M) ), L).
% cas limite : la clé est celle du § 2 (casse, soulignement) : deux graphies, dont une hors de l'extrait, rendent le mot polysémique
test(graphie_hors_de_l_extrait_rend_le_lemme_polysemique, [forall(restreint(Ext)), true(R1-R2 == non-oui)]) :-
    termes_k(principal, Ext, c022, Ts), rang1_k(c022, Ts, A), rang2_k(Ts, B),
    ( memberchk(theta-92000161, A) -> R1 = oui ; R1 = non ), ( memberchk(theta-92000161, B) -> R2 = oui ; R2 = non ).

% --- (2) convergence -----------------------------------------------------------------------------------------------------------
test(convergence_singleton_sur_l_extrait_non_singleton_sur_wordnet_est_perdue, [forall(restreint(Ext)), true(L == L0)]) :-
    methode_r2(M2),
    L0 = [(gamma-92000111)-M2, (gamma-92000112)-M2, (gamma-92000113)-M2],
    termes_k(principal, Ext, c022, Ts), alignements(Ts, As), findall((gamma-N)-M, member(a(gamma-N, M, _, _), As), L).
test(convergence_restee_singleton_est_gardee, [forall(restreint(Ext)), true(Js == [convergence(kpa, kpb)])]) :-
    termes_k(principal, Ext, c022, Ts), alignements(Ts, As),
    findall(J, ( member(a(delta-92000121, M, _, Via), As), methode_r1(c022, M), member(determination(_, J), Via) ), Js).

% --- (3) synset déterminé hors de K ------------------------------------------------------------------------------------------
test(un_synset_determine_hors_de_k_ne_donne_aucun_couple, [forall(( restreint(Ext), member(V, [c022, vm022]) )),
                                                           true(L == [epsilon-92000131, epsilon-92000132,
                                                                      epsilon-92000133, epsilon-92000134])]) :-
    termes_k(principal, Ext, V, Ts), couples_k(Ts, C), include([epsilon-_]>>true, C, L),
    rang1_k(V, Ts, R1), \+ memberchk(epsilon-_, R1).
test(aucun_synset_hors_de_l_extrait_n_entre_dans_k, [forall(restreint(Ext)), true(Presents == [])]) :-
    termes_k(principal, Ext, vm022, Ts), hors_de_k(H),
    findall(N, ( member(N, H), concept_n(N, C), once(( member(T, Ts), concerne(T, C) )) ), Presents).
% la composition de K (concepts, entrées) est celle de la 0.2 : seule la détermination change
test(memes_concepts_et_entrees_que_la_0_2, [forall(restreint(Ext)), true(A == B)]) :-
    termes_k(principal, Ext, c02, T1), termes_k(principal, Ext, c022, T2), composition(T1, A), composition(T2, B), A \== [].
% un lemme absent de K compte : `ghost` n'a qu'un synset, hors de K ; il diverge avec `mon`
test(divergence_par_un_lemme_absent_de_k, [forall(restreint(Ext)), true(L == [a(zeta-92000141, M2, rang_inferieur)])]) :-
    methode_r2(M2), termes_k(principal, Ext, c022, Ts), alignements(Ts, As),
    findall(a(zeta-N, M, S), member(a(zeta-N, M, S, _), As), L).
% la détermination est déplacée hors de K : le couple de l'extrait passe au rang 2, aucun couple vers le synset absent
test(determination_deplacee_hors_de_k, [forall(restreint(Ext)), true(L == [a(eta-92000151, M2, rang_inferieur)])]) :-
    methode_r2(M2), termes_k(principal, Ext, c022, Ts), alignements(Ts, As),
    findall(a(eta-N, M, S), member(a(eta-N, M, S, _), As), L).

% --- rien n'est effacé ; partition (I2) ---------------------------------------------------------------------------------------
test(rang_1_et_rang_2_exacts, [forall(( restreint(Ext), member(V, [c022, vm022]) )), true(R1-R2 == A-B)]) :-
    termes_k(principal, Ext, V, Ts), rang1_k(V, Ts, R1), rang2_k(Ts, R2), att_rang1(c022, A), att_rang2(c022, B).
test(partition_de_la_0_1_sans_doublon, [forall(( restreint(Ext), member(V, [c022, vm022]) )), true(C == C0)]) :-
    termes_k(principal, Ext, V, Ts), couples_k(Ts, C), att_couples(C0),
    rang1_k(V, Ts, R1), rang2_k(Ts, R2), ord_disjoint(R1, R2), ord_union(R1, R2, C0).
test(les_methodes_ne_changent_pas_de_nom, [forall(( restreint(Ext), member(V, [c022, vm022]) )), true(Ms-N == Att-[])]) :-
    termes_k(principal, Ext, V, Ts), alignements(Ts, As), findall(M, member(a(_, M, _, _), As), Ms0), sort(Ms0, Ms),
    methode_r1(V, M1), methode_r2(M2), sort([M1, M2], Att),
    findall(T, ( member(T, Ts), mentionne(T, pivot_sens_a_sens_0_2_2) ), N).
test(les_relations_en_cache_sont_celles_du_rang_1, [forall(restreint(Ext)), true(L == A)]) :-
    termes_k(principal, Ext, c022, Ts), couples_relations(Ts, L), att_rang1(c022, A).
% I8 et I10 sous 0.2.2
test(visible_marque_relations_de_la_0_1_et_marques_du_rang_2, [forall(restreint(Ext)), true(L-M == C-R2)]) :-
    termes_k(principal, Ext, vm022, Ts), couples_relations(Ts, L), couples_marques(Ts, M), att_couples(C), att_rang2(c022, R2).
test(cache_ne_marque_rien, [forall(restreint(Ext)), true(M == [])]) :-
    termes_k(principal, Ext, c022, Ts), findall(x, member(rang_relation(_, _), Ts), M).

% --- Via et justifications (0.2.1 ; « celles que determination/3 retrouve sur l'inventaire complet ») ---------------------
test(un_sens_qui_ne_determine_plus_quitte_via, [forall(restreint(Ext)), true(Via == [T1, determination(S, mono(solo))])]) :-
    tr_iri(1, iota, 1, T1), ws_iri(1, iota, 1, S),
    termes_k(principal, Ext, c022, Ts), alignements(Ts, As), memberchk(a(iota-92000103, _, _, Via), As).
test(la_justification_est_celle_de_l_inventaire_complet,
     [forall(restreint(Ext)), true(Via == [T1, T2, determination(S, convergence(ja, jb))])]) :-
    tr_iri(1, kappa, 1, T1), tr_iri(2, kappa, 1, T2), ws_iri(1, kappa, 1, S),
    termes_k(principal, Ext, c022, Ts), alignements(Ts, As), memberchk(a(kappa-92000171, _, _, Via), As).

% --- le noyau : le sens retiré du rang 1 reste visible en visible_marque, avec sa marque ----------------------------------
test(le_noyau_en_cache_n_a_plus_le_sens_retire, [true(A-B == 2-1)]) :- sens_alpha(c02, A, _), sens_alpha(c022, B, _).
test(le_noyau_en_visible_marque_le_garde_et_le_marque, [true(N-M == 2-1)]) :- sens_alpha(vm022, N, M).

% --- jugements (0.3.2, L3) ----------------------------------------------------------------------------------------------------
test(un_jugement_sur_le_couple_est_accepte_en_0_2, [true(C == 0)]) :-
    jugement_alpha(J, _, _), construit(principal, arbre, c02, J, k(C, _, _, _, _, _)).
test(le_meme_jugement_sur_le_couple_devenu_de_rang_2_est_une_erreur,
     [forall(member(V, [c022, vm022])), true(Code-Ecrit-Tus == 2-[]-[])]) :-
    jugement_alpha(J, Iri, C), construit(principal, arbre, V, J, k(Code, Err, _, S, _, _)),
    findall(F, ( member(F, ['k.pl', 'manifeste.pl', 'violations.pl']), chemin(S, F, P), exists_file(P) ), Ecrit),
    findall(X, ( member(X, [jug_alpha, Iri, C]), \+ sub_string(Err, _, _, _, X) ), Tus).

% --- (7) le manifeste -----------------------------------------------------------------------------------------------------------
test(le_manifeste_nomme_la_regle_0_2_2, [forall(( member(Ext, [arbre, fichier, tout]), member(V, [c022, vm022]) )),
                                          true(L == [pivot_sens_a_sens_0_2_2])]) :-
    manifeste_k(principal, Ext, V, M), findall(R, member(regle_pivot_dbnary(R), M), L).
test(le_manifeste_de_la_0_2_ne_la_nomme_pas, [forall(member(Ext, [arbre, fichier, tout])), true(L == [pivot_sens_a_sens_0_2])]) :-
    manifeste_k(principal, Ext, c02, M), findall(R, member(regle_pivot_dbnary(R), M), L), \+ mentionne_terme(M, pivot_sens_a_sens_0_2_2).
% l'empreinte est celle du fichier COMPLET (les octets de data.noun, synsets hors de l'extrait compris)
test(le_manifeste_porte_l_empreinte_du_fichier_wordnet_complet, [forall(restreint(Ext)), true(L == [H])]) :-
    construit(principal, Ext, c022, k(0, _, D, _, _, M)), !,
    chemin(D, 'wn/dict/data.noun', N), empreinte_fichier(N, H),
    read_file_to_string(N, Texte, []), once(sub_string(Texte, _, _, _, "92000102")),
    findall(X, member(fichier(_, wordnet30, 'data.noun', X, _), M), L).

% --- (5) K non restreint : même K au nom de règle près ------------------------------------------------------------------------
test(k_non_restreint_meme_k, [forall(member(V2-V22, [c02-c022, vm02-vm022])), true(E == ecart([], []))]) :-
    termes_k(principal, tout, V2, T1), termes_k(principal, tout, V22, T2), normaliser(T1, A), normaliser(T2, B), A \== [],
    ecart(A, B, E).
test(k_non_restreint_memes_violations, [forall(member(V2-V22, [c02-c022, vm02-vm022])), true(A == B)]) :-
    violations_k(principal, tout, V2, A), violations_k(principal, tout, V22, B).
% négatif : sur l'extrait, ce n'est PAS le même K
test(k_restreint_k_different, [forall(restreint(Ext))]) :-
    termes_k(principal, Ext, c02, T1), termes_k(principal, Ext, c022, T2), normaliser(T1, A), normaliser(T2, B), A \== B.

% --- I7 --------------------------------------------------------------------------------------------------------------------------
test(deux_constructions_donnent_le_meme_k, [true(A == B)]) :-
    once(jeu_de(principal, J)), options(vm022, Os),
    findall(L, ( between(1, 2, _), nouveau_dossier(D), ecrire_config(D, arbre, J, Os, "% aucun jugement\n", Cfg),
                 chemin(D, sortie, S), construire_dans(Cfg, S, 0, _), chemin(S, 'k.pl', K), lire_termes(K, k, Ts),
                 hors_config(Ts, L) ), [A, B]).

:- end_tests(p022_regle).

concerne(T, C) :- ( T = concept(C, _, _, _, _) ; T = entree(wordnet30, _, _, _, _, A), memberchk(concept-C, A)
                  ; T = alignement(_, _, _, _, _, _, C, _, _, _) ; T = relation(_, _, Ps, _, _, _), memberchk(C, Ps)
                  ; T = vote(_, _, C, _, _, _) ).
composition(Ts, L) :-
    findall(T, ( member(T, Ts), ( functor(T, concept, 5) ; functor(T, entree, 6) ) ), L0), msort(L0, L).
ecart(A, B, ecart(Manque, Trop)) :- subtract(A, B, Manque), subtract(B, A, Trop).
mentionne_terme(Ts, A) :- member(T, Ts), mentionne(T, A), !.

% les sens de concept (nœuds entiers) du mot `alpha` chargés par le noyau, et le nombre de ceux dont le fondement ne cite que des
% relations marquées de rang 2 : WOLF en donne toujours un (le synset de lest), le pivot l'autre
sens_alpha(V, N, Marques) :-
    sortie_k(principal, arbre, V, S), connaissances_k:charger(S),
    findall(C, connaissances_k:sens(fr, n, alpha, C), Cs0), include(integer, Cs0, Cs1), sort(Cs1, Cs), length(Cs, N),
    findall(C, ( member(C, Cs), rang_2_au_noyau(C) ), M), length(M, Marques).
rang_2_au_noyau(C) :-
    connaissances_k:fondement(sens(fr, n, alpha, C), F), arg_prov(F, prov_k(Items, _)),
    findall(R, member(rel(R), Items), Rs), Rs \== [],
    forall(member(R, Rs), catch(connaissances_k:rang_relation(R, 2), error(existence_error(_, _), _), fail)).
arg_prov(attestee(P), P).
arg_prov(postulat(_, P), P).
arg_prov(hypothese(_, P, _), P).

% =================================================================================================================================
% I8 bis corrigé (précision 0.2.2, « Ce qui change, exactement »), vérifié sens par sens
% =================================================================================================================================

% toutes les justifications (et pas seulement la première) d'un concept C pour l'ensemble de clés Ks sur l'inventaire Inv
justification(Ks, Inv, C, mono(W)) :- member(W, Ks), get_assoc(W, Inv, [C]).
justification(Ks, Inv, C, convergence(A, B)) :-
    member(A, Ks), member(B, Ks), A @< B, get_assoc(A, Inv, CA), get_assoc(B, Inv, CB), ord_intersection(CA, CB, [C]).
% réfutée sur le complet : le terme mono(W) ou convergence(A, B) n'y désigne plus C
refutee(Complet, C, mono(W)) :- \+ get_assoc(W, Complet, [C]).
refutee(Complet, C, convergence(A, B)) :-
    \+ ( get_assoc(A, Complet, CA), get_assoc(B, Complet, CB), ord_intersection(CA, CB, [C]) ).

% un sens de l'entrée M : son IRI ws_ et les clés de ses traductions attachées
sens_de(jeu(_, _, Es), M, Iri, Ks) :- memberchk(ent(M, K, Sens, Trs), Es), member(S, Sens), ws_iri(S, M, K, Iri), ks(Trs, S, Ks).
synset_hors_de_k(jeu(Noms, _, _), N) :- memberchk(N-_-hors, Noms).

% les couples qui quittent le rang 1, et ceux qui y entrent, lus des DEUX K construits (0.2.1 et 0.2.2)
quittent_et_entrent(Jeu, Ext, Q, E) :-
    termes_k(Jeu, Ext, c02, T1), termes_k(Jeu, Ext, c022, T2), rang1_k(c02, T1, A), rang1_k(c022, T2, B),
    ord_subtract(A, B, Q), ord_subtract(B, A, E).

inventaires(Jeu, J, Extrait, Complet) :- once(jeu_de(Jeu, J)), inventaire(J, extrait, Extrait), inventaire(J, complet, Complet).

concepts_de(determine(C, _), [C]).
concepts_de(divergence(D), D).
concepts_de(indetermine, []).

% un synset hors de K : absent de l'extrait, et pas concept du K 0.2.2 construit
hors_du_k(J, Ts, N) :- synset_hors_de_k(J, N), concept_n(N, C), \+ member(concept(C, _, _, _, _), Ts).

% ce que l'inventaire complet fait du sens de clés Ks, qui déterminait le synset N sur l'extrait
verdict(J, Ts, Extrait, Complet, N, Ks, V) :-
    accord:determination(Ks, Complet, R), concepts_de(R, D),
    (   \+ memberchk(N, D), forall(justification(Ks, Extrait, N, Just), refutee(Complet, N, Just))
    ->  V = refutee
    ;   R = divergence(_), select(N, D, Autres), forall(member(A, Autres), hors_du_k(J, Ts, A))
    ->  V = divergence_hors_de_k
    ;   V = inexplique(R)
    ).

% v(Couple, Sens, Verdict) : pour chaque couple qui quitte le rang 1, chaque sens qui le déterminait sous 0.2.1
verdicts_quitte(Jeu, Ext, L) :-
    quittent_et_entrent(Jeu, Ext, Q, _), Q \== [],
    inventaires(Jeu, J, Extrait, Complet), termes_k(Jeu, Ext, c022, Ts),
    findall(v(M-N, Iri, V),
            ( member(M-N, Q),
              findall(I-Ks, ( sens_de(J, M, I, Ks), accord:determination(Ks, Extrait, determine(N, _)) ), Sens),
              ( Sens == [] -> Iri = aucun, V = inexplique(aucun_sens_determinant)
              ; member(Iri-K, Sens), verdict(J, Ts, Extrait, Complet, N, K, V) )
            ),
            L).

% D contient N, et chaque justification (sur l'extrait) de chaque autre synset de D est réfutée sur le complet
toutes_les_autres_refutees(Ks, Extrait, Complet, N, divergence(D)) :-
    select(N, D, Autres), !,
    forall(( member(C2, Autres), justification(Ks, Extrait, C2, Just) ), refutee(Complet, C2, Just)).

cas_quitte(principal, Ext) :- restreint(Ext).
cas_quitte(bornes, Ext) :- restreint(Ext).
cas_quitte(alea(G), Ext) :- cas_alea(G, Ext).
cas_entre(levee, Ext) :- restreint(Ext).
cas_entre(bornes, Ext) :- restreint(Ext).
cas_entre(alea(G), Ext) :- cas_alea(G, Ext).
cas_tous(principal, Ext) :- restreint(Ext).
cas_tous(levee, Ext) :- restreint(Ext).
cas_tous(bornes, Ext) :- restreint(Ext).
cas_tous(alea(G), Ext) :- cas_alea(G, Ext).

verdicts_du_mot(Mot, Ext, Vs) :- verdicts_quitte(bornes, Ext, L), findall(V, member(v(Mot-_, _, V), L), Vs).

% Les deux phrases de la précision 0.2.2, telles qu'écrites
:- begin_tests(p022_i8bis_strict).

test(quitte_le_rang_1_chaque_sens_perd_c_ou_recoit_une_determination_hors_de_k,
     [forall(cas_quitte(Jeu, Ext)), true(Inexpliques == [])]) :-
    verdicts_quitte(Jeu, Ext, L), include([v(_, _, inexplique(_))]>>true, L, Inexpliques).

test(entre_au_rang_1_toutes_les_autres_determinations_sont_refutees,
     [forall(cas_entre(Jeu, Ext)), true(Ecarts == [])]) :-
    quittent_et_entrent(Jeu, Ext, _, E), E \== [],
    inventaires(Jeu, J, Extrait, Complet), termes_k(Jeu, Ext, c022, Ts), alignements(Ts, As),
    findall(x(M-N, Iri, R),
            ( member(M-N, E), memberchk(a(M-N, _, _, Via), As),
              findall(I, member(determination(I, _), Via), Iris),
              ( Iris == [] -> Iri = aucun_sens_dans_via, R = aucun
              ; member(Iri, Iris), sens_de(J, M, Iri, Ks), accord:determination(Ks, Extrait, R),
                \+ toutes_les_autres_refutees(Ks, Extrait, Complet, N, R)
              ) ),
            Ecarts).

% --- bornes : « quitte » ------------------------------------------------------------------------------------------------------
test(bornes_mouvements_exacts, [forall(restreint(Ext)),
                                true(Q-E == [padj-95000111, pdp-95000101, pvh-95000061]-[pxi-95000071])]) :-
    quittent_et_entrent(bornes, Ext, Q, E).
% positif : mono(wo) reste vrai, deux déterminations hors de K créent la divergence
test(adjudant_divergence_hors_de_k_sans_refutation, [forall(restreint(Ext)), true(Vs == [divergence_hors_de_k])]) :-
    verdicts_du_mot(padj, Ext, Vs).
% limite : la détermination apparue est une convergence
test(convergence_apparue_hors_de_k, [forall(restreint(Ext)), true(Vs == [divergence_hors_de_k])]) :-
    verdicts_du_mot(pvh, Ext, Vs).
% limite : « pour chaque sens » : deux sens, deux raisons différentes
test(deux_sens_deux_raisons, [forall(restreint(Ext)), true(Vs == [refutee, divergence_hors_de_k])]) :-
    verdicts_du_mot(pdp, Ext, Vs).
% négatif : un sens reste qui détermine C, ou le lemme hors de K n'apporte aucune détermination : le couple ne quitte pas
test(un_sens_restant_garde_le_couple_au_rang_1, [forall(restreint(Ext)), true(Via == [T, determination(S, mono(zc))])]) :-
    tr_iri(2, pds, 1, T), ws_iri(2, pds, 1, S),
    termes_k(bornes, Ext, c022, Ts), alignements(Ts, As), methode_r1(c022, M), memberchk(a(pds-95000091, M, _, Via), As).
test(lemme_hors_de_k_sans_determination_le_couple_reste, [forall(restreint(Ext)), true(M == M1)]) :-
    methode_r1(c022, M1), termes_k(bornes, Ext, c022, Ts), alignements(Ts, As), memberchk(a(pne-95000121, M, _, _), As).

% --- bornes : « entre » -------------------------------------------------------------------------------------------------------
% positif : les deux autres déterminations sont réfutées
test(entre_contre_deux_determinations_toutes_refutees, [forall(restreint(Ext)), true(Via == [T, determination(S, mono(xa))])]) :-
    tr_iri(1, pxi, 1, T), ws_iri(1, pxi, 1, S),
    termes_k(bornes, Ext, c022, Ts), alignements(Ts, As), methode_r1(c022, M), memberchk(a(pxi-95000071, M, _, Via), As).
% limite : l'autre synset garde une de ses deux justifications : il reste déterminé, pas d'entrée
test(une_justification_restante_de_l_autre_synset_bloque_l_entree, [forall(restreint(Ext)), true(L == [])]) :-
    termes_k(bornes, Ext, c022, Ts), rang1_k(c022, Ts, R1), include([pom-_]>>true, R1, L).
test(bornes_rang_1_et_rang_2_exacts, [forall(( restreint(Ext), member(V, [c022, vm022]) )), true(R1-R2 == A-B)]) :-
    att_bornes(couples, C), att_bornes(c022, A), ord_subtract(C, A, B),
    termes_k(bornes, Ext, V, Ts), rang1_k(V, Ts, R1), rang2_k(Ts, R2).
test(bornes_rang_1_sous_la_0_2, [forall(restreint(Ext)), true(R1 == A)]) :-
    att_bornes(c02, A), termes_k(bornes, Ext, c02, Ts), rang1_k(c02, Ts, R1).

:- end_tests(p022_i8bis_strict).

:- begin_tests(p022_i8bis).

% toute justification d'un couple de rang 1 est retrouvée par accord:determination/3 sur le complet (I3)
test(justification_retrouvee_sur_l_inventaire_complet, [forall(cas_tous(Jeu, Ext)), true(Perdues == [])]) :-
    inventaires(Jeu, J, _, Complet), termes_k(Jeu, Ext, c022, Ts), alignements(Ts, As), methode_r1(c022, Meth),
    once(member(a(_, Meth, _, _), As)),
    findall(x(M-N, Iri, Just),
            ( member(a(M-N, Meth, _, Via), As),
              ( \+ memberchk(determination(_, _), Via) -> Iri = aucun, Just = aucune
              ; member(determination(Iri, Just), Via),
                \+ ( sens_de(J, M, Iri, Ks), accord:determination(Ks, Complet, determine(N, Just)) )
              ) ),
            Perdues).

% --- le cas ciblé : la divergence levée ------------------------------------------------------------------------------------
test(divergence_levee_le_couple_entre_au_rang_1, [forall(restreint(Ext)), true(Q-E == []-[lambda-92000201])]) :-
    quittent_et_entrent(levee, Ext, Q, E).
test(divergence_levee_rang_1_exact, [forall(( restreint(Ext), member(V, [c022, vm022]) )),
                                     true(R1-R2 == [amorce-99000000, lambda-92000201]-Att2)]) :-
    att_rang2_levee(Att2), termes_k(levee, Ext, V, Ts), rang1_k(V, Ts, R1), rang2_k(Ts, R2).
test(divergence_levee_via_et_justification, [forall(restreint(Ext)), true(S-Via == proposee-[Tr, determination(W, mono(uni))])]) :-
    tr_iri(1, lambda, 1, Tr), ws_iri(1, lambda, 1, W),
    termes_k(levee, Ext, c022, Ts), alignements(Ts, As), memberchk(a(lambda-92000201, _, S, Via), As).
test(divergence_levee_marques_et_relations, [forall(restreint(Ext)), true(M-L-C == Att2-Couples-[amorce-99000000, lambda-92000201])]) :-
    att_rang2_levee(Att2), att_couples_levee(Couples),
    termes_k(levee, Ext, vm022, Tm), couples_marques(Tm, M), couples_relations(Tm, L),
    termes_k(levee, Ext, c022, Tc), couples_relations(Tc, C).
% négatif et limite : rien de réfuté (mu), ou une seule détermination réfutée sur trois (nu) : pas de rang 1
test(divergence_qui_reste_au_rang_2, [forall(( restreint(Ext), member(Mot, [mu, nu]) )), true(L == [])]) :-
    termes_k(levee, Ext, c022, Ts), rang1_k(c022, Ts, R1), include({Mot}/[X-_]>>(X == Mot), R1, L).

:- end_tests(p022_i8bis).

% =================================================================================================================================
% (4) entrées aléatoires
% =================================================================================================================================
cas_alea(G, arbre) :- graines(Gs), member(G, Gs).
cas_alea(G, fichier) :- graine_fixe(G).

:- begin_tests(p022_alea).

% aucun rang 1 nouveau hors des divergences levées
test(i8_bis_hors_des_divergences_levees, [forall(cas_alea(G, Ext)), true(Inexpliques == [])]) :-
    termes_k(alea(G), Ext, c02, T1), termes_k(alea(G), Ext, c022, T2), rang1_k(c02, T1, A), rang1_k(c022, T2, B), B \== [],
    once(jeu_de(alea(G), J)), divergences_levees(J, Ext, L), ord_subtract(B, A, N), ord_subtract(N, L, Inexpliques).
% la définition : rang 1, rang 2 et couples exacts, dans les deux modes
test(rangs_exacts_d_apres_le_modele, [forall(( cas_alea(G, Ext), member(V, [c022, vm022]) )), true(Ecarts == [])]) :-
    once(jeu_de(alea(G), J)), couples01(J, Ext, C), rang1_ref(J, Ext, complet, R1), ord_subtract(C, R1, R2),
    termes_k(alea(G), Ext, V, Ts), couples_k(Ts, KC), rang1_k(V, Ts, K1), rang2_k(Ts, K2),
    findall(Nom-E, ( member(Nom-A-B, [couples-C-KC, rang_1-R1-K1, rang_2-R2-K2]), A \== B, ecart(A, B, E) ), Ecarts).
test(via_et_justifications_d_apres_le_modele, [forall(cas_alea(G, Ext)), true(Ecarts == [])]) :-
    once(jeu_de(alea(G), J)), termes_k(alea(G), Ext, c022, Ts), alignements(Ts, As), rang1_k(c022, Ts, K1), K1 \== [],
    findall(x(C, Att, Lu),
            ( member(a(C, M, _, Via), As), methode_r1(c022, M),
              via_ref(J, C, T, D), append(T, D, Att0), msort(Att0, Att), msort(Via, Lu), Att \== Lu ),
            Ecarts).
test(visible_marque_marques_du_rang_2_et_relations_de_la_0_1, [forall(cas_alea(G, Ext)), true(M-L == R2-C)]) :-
    once(jeu_de(alea(G), J)), couples01(J, Ext, C), rang1_ref(J, Ext, complet, R1), ord_subtract(C, R1, R2),
    termes_k(alea(G), Ext, vm022, Ts), couples_marques(Ts, M), couples_relations(Ts, L).
% 0.2.2 sur l'extrait = 0.2 sur le K non restreint, restreinte aux couples de l'extrait (l'inventaire est le même)
test(egale_a_la_0_2_du_k_non_restreint_sur_les_couples_de_l_extrait, [forall(cas_alea(G, Ext)), true(A == B)]) :-
    termes_k(alea(G), Ext, c022, T1), rang1_k(c022, T1, A), couples_k(T1, C), sort(C, Cs),
    termes_k(alea(G), tout, c02, T2), rang1_k(c02, T2, P), ord_intersection(P, Cs, B).
% (5) sur les jeux aléatoires
test(k_non_restreint_meme_k, [forall(( graines(Gs), member(G, Gs), member(V2-V22, [c02-c022, vm02-vm022]) )),
                              true(E == ecart([], []))]) :-
    termes_k(alea(G), tout, V2, T1), termes_k(alea(G), tout, V22, T2), normaliser(T1, A), normaliser(T2, B), ecart(A, B, E).

:- end_tests(p022_alea).

% =================================================================================================================================
% La sortie (précision 0.2.2, puce « La sortie ») : sortie_noyau.pl reconnaît pivot_sens_a_sens_0_2_2 exactement comme 0.2
% (docs/USAGES_SORTIE.md, § 3 bis : valeurs de versions.second_rang ; § 3, règle 5 : rang d'une preuve)
% =================================================================================================================================

% un module de K jouet : un manifeste, et des rang_relation/2
k_jouet(Nom, Manifeste, Rangs) :-
    dynamic(Nom:manifeste/1), dynamic(Nom:rang_relation/2),
    retractall(Nom:manifeste(_)), retractall(Nom:rang_relation(_, _)),
    assertz(Nom:manifeste(Manifeste)), forall(member(R, Rangs), assertz(Nom:rang_relation(R, 2))).
preuve_citant(Items, preuve(p0, [], r, [v(x)-e], [], [hyp(connaissance_non_attestee,
                                                          connaissance(inclus(a, b), prov_k(Items, []), conditions(fr, p)))])).

forme_022([regle_pivot_dbnary(pivot_sens_a_sens_0_2_2), pivot_rang_2(cache)], "non_calcule").
forme_022([regle_pivot_dbnary(pivot_sens_a_sens_0_2_2), pivot_rang_2(visible_marque)], "passage_unique").
forme_022([regle_pivot_dbnary(pivot_sens_a_sens_0_2_2)], "non_calcule").                    % limite : sans terme pivot_rang_2

% sans second rang (§ 3 bis, ligne "sans_objet") : la règle 0.1, que le constructeur écrit avec pivot_rang_2(cache), et un
% manifeste sans terme regle_pivot_dbnary
forme_sans_second_rang([regle_pivot_dbnary(pivot_traduction_anglaise_0_1), pivot_rang_2(cache)]).
forme_sans_second_rang([regle_pivot_dbnary(pivot_traduction_anglaise_0_1)]).              % limite : sans terme pivot_rang_2
forme_sans_second_rang([pivot_rang_2(cache)]).
forme_sans_second_rang([]).                                                                % limite : manifeste vide

forme_fautive([regle_pivot_dbnary(pivot_sens_a_sens_0_2_3), pivot_rang_2(cache)]).
forme_fautive([regle_pivot_dbnary(pivot_sens_a_sens_0_2_2), regle_pivot_dbnary(pivot_sens_a_sens_0_2_2), pivot_rang_2(cache)]).
forme_fautive([regle_pivot_dbnary(pivot_sens_a_sens_0_2_2), pivot_rang_2(autre)]).

:- begin_tests(p022_sortie).

test(second_rang_d_un_k_0_2_2, [forall(forme_022(M, Att)), true(V == Att)]) :-
    k_jouet(k_p022_second, M, []), sortie_noyau:second_rang(k_p022_second, V).
test(second_rang_d_un_k_sans_second_rang, [forall(forme_sans_second_rang(M)), true(V == "sans_objet")]) :-
    k_jouet(k_p022_sans_rang_2, M, []), sortie_noyau:second_rang(k_p022_sans_rang_2, V).
% négatif : aucun repli sur une valeur inconnue ou répétée (déjà vrai avant l'implémentation)
test(second_rang_forme_fautive_est_une_erreur, [forall(forme_fautive(M)), true(R == erreur)]) :-
    k_jouet(k_p022_fautif, M, []),
    catch(( sortie_noyau:second_rang(k_p022_fautif, V) -> R = V ; R = echec ), error(domain_error(_, _), _), R = erreur).
% témoin : le rang d'une preuve ne lit que les marques, sous un K de règle 0.2.2 comme sous 0.2
test(rang_d_une_preuve_sous_un_k_0_2_2,
     [forall(member(Items-Att, [[rel(r2)]-2, [rel(r2), rel(r1)]-1, [rel(r1)]-1, []-1])), true(P-R == "publies"-Att)]) :-
    forme_022(M, "passage_unique"), !, k_jouet(k_p022_rangs, M, [r2]), sortie_noyau:k_rangs(k_p022_rangs, P),
    preuve_citant(Items, Pr), sortie_noyau:rang_d_une_preuve(k_p022_rangs, Pr, R).

% sur les K construits (demande la règle implémentée) : le chargeur les accepte et la sortie les lit
test(second_rang_des_k_construits, [forall(member(V-Att, [c022-"non_calcule", vm022-"passage_unique"])), true(S == Att)]) :-
    sortie_k(principal, arbre, V, D), connaissances_k:charger(D), sortie_noyau:second_rang(connaissances_k, S).
test(rang_des_preuves_sur_le_k_construit_marque, [true(Rs == [1, 2])]) :-
    sortie_k(principal, arbre, vm022, D), connaissances_k:charger(D),
    findall(R, ( connaissances_k:sens(fr, n, alpha, C), integer(C), connaissances_k:fondement(sens(fr, n, alpha, C), F),
                 arg_prov(F, prov_k(Items, _)), preuve_citant(Items, Pr),
                 sortie_noyau:rang_d_une_preuve(connaissances_k, Pr, R) ), Rs0),
    msort(Rs0, Rs1), sort(0, @=<, Rs1, Rs).

:- end_tests(p022_sortie).

% =================================================================================================================================
% La fusion : « la fusion exige la même règle dans les deux passes ». Lignes et manifestes jouets repris de test_rangs_modes.pl
% =================================================================================================================================

version_jouet(H, S) :-
    format(string(S), "k_essai ; noyau 0.4 ; specification 0.3 ; mode(attestees_seules) ; perimetre(p) ; usage(normal) ; empreinte(~w)",
           [H]).
rang_2_de_la_passe(1, cache, "non_calcule").
rang_2_de_la_passe(2, visible_marque, "passage_unique").
manifeste_jouet(P, Regle, T, H) :-
    rang_2_de_la_passe(P, R2, _),
    Corps = [ version_specification('0.3'), mode(attestees_seules), usage(normal),
              k_nomme(k_essai, [], [], [], p, attestees_seules),
              regle_pivot_dbnary(Regle), pivot_rang_2(R2), comptes(essai, P) ],
    empreinte_terme(Corps, H), append(Corps, [empreinte_k(H)], T).

code_jouet(N, Rang,
    _{ notation: N,
       satisfaction: _{statut: "conditionnel", preuves: [Preuve], necessaire: true, necessaire_etat: "calculee"},
       compilation: _{statut: "compilee", raisons: []},
       qualification: _{k: "k-04", famille_justifiee: false, connaissances_non_attestees: ["inclus(a,b)"],
                        connaissances_contestees: [], postulats: []},
       exploitabilite: _{exploitable: false, raison: "raison d'essai"},
       hypotheses: [H], complet: true, complet_diagnostic: true,
       raisons_non_etablissement: [_{code: "hypothese_requise", disponible: true, detail: _{hypotheses: ["h"]}},
                                   _{code: "modalite", disponible: false, detail: "non fournie"},
                                   _{code: "alternative", disponible: false, detail: "non fournie"},
                                   _{code: "portee", disponible: false, detail: "non fournie"},
                                   _{code: "ambigu", disponible: false, detail: "non fournie"}],
       usage: _{classe: "exploratoire", appui_lexical: "mot_egal_type", raison: "règle du § 3", nature: "presentation",
                rang: Rang} }) :-
    H = _{nature: "connaissance_non_attestee", contenu: "connaissance(inclus(a,b))", fait: "inclus(a,b)",
          provenance: "prov_k([rel(r2a)],[])", conditions: "conditions(fr,p)"},
    Preuve = _{ referents: _{x: "e_1"}, belnap: "V", derivation: _{positive: true, negative: false},
                certification: _{positive: false, negative: false}, verificateur: "accepte", hypotheses: [H],
                terme: "chose_decrite(e_1)", appui_lexical: "mot_egal_type", rang: Rang }.

% ligne(+Passe, +VersionDeK, -Ligne) : passe 1 : le code 1A ; passe 2 : 1A et le code 3C de rang 2
ligne_jouet(P, K, D) :-
    rang_2_de_la_passe(P, _, Second),
    code_jouet("1A", 1, A), code_jouet("3C", 2, C), ( P == 1 -> Codes = [A] ; Codes = [A, C] ),
    atom_codes(Z, "0000000000000000000000000000000000000000000000000000000000000000"), atom_concat('sha256:', Z, E0),
    atom_string(E0, E),
    V = _{ moteur: "1.1.0", noyau: "0.4", regles: "sha256:ab", base: "iconclass x", k: K, k_rangs: "publies",
           second_rang: Second, analyseur: "udpipe 1.4",
           reglages: _{refonte: false, genre_par_defaut: "inconnu", surete: [], budget: 300000, delai_ms: 30000, garde_ms: 65000,
                       delai_doux: "noyau"},
           k_mode: _{mode: "attestees_seules", options: [], usage: "normal"}, langues: _{texte: "fr", requete: "fr"},
           marqueurs_recit: _{version: 1, empreinte: E} },
    D = _{ protocole: "1.8", document: "d1", raisonneur: "noyau-0.4",
           qualification: "noyau 0.4, non qualifié pour la production ; aucune famille justifiée",
           versions: V, complet: true, codes: Codes, ecartes: [], diagnostic: null,
           couts_ms: _{lecture: 1, compilation: 1, indexation: 1, raisonnement: 1, verification: 1},
           interruption: null, erreur: null, complet_diagnostic: true, interruption_diagnostique: null,
           lecture: _{genre: "description", ancrage: "par_construction", strict: false, marqueurs_sans_portee: 0} }.

ecrire_jsonl(F, Ds) :-
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]),
                       forall(member(D, Ds), ( json_write_dict(O, D, [width(0)]), nl(O) )), close(O)).

% passes(+Passes, -Resultat) : Passes = [P1] ou [P1, P2], chacune passe(DossierDeK, VersionDeK) ; -ok(Ligne) | refus(Code, Err, Presente)
lancer_fusion(Dos, [passe(K1, V1)|Reste], Res) :-
    chemin(Dos, 's1.jsonl', F1), chemin(Dos, 's2.jsonl', F2), chemin(Dos, 'f.jsonl', F), chemin(Dos, 'r.json', R),
    ligne_jouet(1, V1, L1), ecrire_jsonl(F1, [L1]),
    (   Reste = [passe(K2, V2)] -> ligne_jouet(2, V2, L2), ecrire_jsonl(F2, [L2]), A2 = ['--passe2', F2, '--k2', K2] ; A2 = [] ),
    append([['--passe1', F1, '--k1', K1], A2, ['--sortie', F, '--rapport', R]], Args),
    ici_(Ici), atomic_list_concat([Ici, '/../../outils/sortie/fusion_rangs.pl'], Outil),
    process_create(path(swipl), [Outil|Args], [stdin(null), stdout(null), stderr(pipe(S)), process(Pid),
                                                environment(['LANG'='C.UTF-8'])]),
    call_cleanup(( set_stream(S, encoding(utf8)), read_string(S, _, Err) ), close(S)),
    process_wait(Pid, exit(Code)),
    (   Code == 0
    ->  read_file_to_string(F, T, [encoding(utf8)]), split_string(T, "\n", "", [Ligne|_]),
        atom_json_dict(Ligne, D, []), Res = ok(D)
    ;   ( exists_file(F) -> Presente = true ; Presente = false ), Res = refus(Code, Err, Presente) ).

% les K jouets des deux passes
passe_jouet(Dos, P, Regle, passe(K, V)) :-
    format(atom(N), 'k~d', [P]), chemin(Dos, N, K), make_directory(K), manifeste_jouet(P, Regle, T, H), version_jouet(H, V),
    chemin(K, 'manifeste.pl', F),
    setup_call_cleanup(open(F, write, O, [encoding(utf8)]), forall(member(X, T), format(O, "~q.~n", [X])), close(O)).
fusion_jouet(Regles, Res) :-
    nouveau_dossier(Dos), findall(P, nth1(P, Regles, _), Ps), maplist(passe_jouet(Dos), Ps, Regles, Passes),
    lancer_fusion(Dos, Passes, Res).
% les K construits
passe_construite(V, passe(D, Version)) :-
    sortie_k(principal, arbre, V, D), connaissances_k:charger(D), connaissances_k:version(V0),
    format(string(Version), "~w", [V0]).
fusion_construite(V1, V2, Res) :-
    nouveau_dossier(Dos), maplist(passe_construite, [V1, V2], Passes), lancer_fusion(Dos, Passes, Res).

resume_fusion(ok(D), ok(Second, Rangs)) :-
    !, valider_sortie(D, []), get_dict(versions, D, V), get_dict(second_rang, V, Second),
    findall(N-R, ( member(C, D.codes), get_dict(notation, C, N), get_dict(usage, C, U), get_dict(rang, U, R) ), Rangs).
resume_fusion(R, R).
% refus : code 1, aucune sortie, une erreur nommée qui porte sur la règle du pivot
refus_sur_la_regle(refus(1, Err, false)) :-
    sub_string(Err, _, _, _, "fusion_rangs : "),
    once(( sub_string(Err, _, _, _, "regle_pivot_dbnary") ; sub_string(Err, _, _, _, "pivot_sens_a_sens") )).

deux_rangs(ok("calcule", ["1A"-1, "3C"-2])).

:- begin_tests(p022_fusion).

% témoin (déjà vrai avant l'implémentation) : la mécanique accepte deux passes 0.2
test(temoin_deux_passes_0_2, [true(S == Att)]) :-
    deux_rangs(Att), fusion_jouet([pivot_sens_a_sens_0_2, pivot_sens_a_sens_0_2], R), resume_fusion(R, S).
test(deux_passes_0_2_2_acceptees, [true(S == Att)]) :-
    deux_rangs(Att), fusion_jouet([pivot_sens_a_sens_0_2_2, pivot_sens_a_sens_0_2_2], R), resume_fusion(R, S).
% limite : la passe 1 seule
test(passe_1_seule_0_2_2_acceptee, [true(S == ok("non_calcule", ["1A"-1]))]) :-
    fusion_jouet([pivot_sens_a_sens_0_2_2], R), resume_fusion(R, S).
% négatif : deux règles différentes, dans les deux ordres ; une autre règle, même identique dans les deux passes
test(regles_refusees, [forall(member(Regles, [ [pivot_sens_a_sens_0_2, pivot_sens_a_sens_0_2_2],
                                               [pivot_sens_a_sens_0_2_2, pivot_sens_a_sens_0_2],
                                               [pivot_sens_a_sens_0_2_2, pivot_traduction_anglaise_0_1],
                                               [pivot_traduction_anglaise_0_1, pivot_traduction_anglaise_0_1],
                                               [pivot_sens_a_sens_0_2_3, pivot_sens_a_sens_0_2_3] ]))]) :-
    fusion_jouet(Regles, R), ( refus_sur_la_regle(R) -> true ; format(user_error, "~w : ~q~n", [Regles, R]), fail ).

% sur les manifestes des K construits
test(temoin_k_construits_0_2, [true(S == Att)]) :- deux_rangs(Att), fusion_construite(c02, vm02, R), resume_fusion(R, S).
test(k_construits_0_2_2_acceptes, [true(S == Att)]) :- deux_rangs(Att), fusion_construite(c022, vm022, R), resume_fusion(R, S).
test(k_construits_de_regles_differentes_refuses, [forall(member(V1-V2, [c02-vm022, c022-vm02]))]) :-
    fusion_construite(V1, V2, R), ( refus_sur_la_regle(R) -> true ; format(user_error, "~q~n", [R]), fail ).

:- end_tests(p022_fusion).
