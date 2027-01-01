/*  Tests d'implémentation des « mots français sans sens » : S3, le lemme d'un nom français au singulier (analyse_corrigee.pl).
    Aucune base : un petit WOLF écrit ici ; les analyses ont la forme de Stanza. Les comptes et le déterminisme sont vérifiés.  */
:- use_module('../../oedipamaas/socle/analyse_corrigee').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- encoding(utf8).

:- dynamic ressources:wolf/2.

% noms (1xxxxxxxx) : stratus, remords, cours, pouls, « bois » et « boi » ; « vu » n'est qu'un verbe, « vus » un nom
wolf_essai([100000001-stratus, 100000002-remords, 100000003-pouls, 100000004-bois, 100000005-boi,
            200000001-vu, 100000006-vus, 100000007-prix, 100000008-nez, 100000009-troupes, 300000001-gris]).

avec_wolf :- retractall(ressources:wolf(_, _)), wolf_essai(W), forall(member(S-M, W), assertz(ressources:wolf(S, M))).
sans_wolf :- retractall(ressources:wolf(_, _)).

un_mot(F, L, C, Tr, mot(1, F, L, C, Tr, 0, root, 0, 5)).

corrige(F, L, C, Tr, Mot) :-
    un_mot(F, L, C, Tr, M0),
    findall(P, corriger_analyse(fr, [phrase([M0])], P), [[phrase([Mot])]]).          % une seule solution

:- begin_tests(s3, [setup(avec_wolf), cleanup(sans_wolf)]).

test(corrige, [forall(member(F-L-Fm, ['Stratus'-stratu-stratus, remords-remord-remords, pouls-'Poul'-pouls, prix-pri-prix, nez-ne-nez,
                                      vus-vu-vus]))]) :-
    corrige(F, L, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], mot(1, F, Fm, 'NOUN', Tr, 0, root, 0, 5)),
    downcase_atom(L, Lm),
    assertion(Tr == ['LemmeOrigine'=Lm, 'Gender'='Masc', 'Number'='Sing']).

test(trace_dite_une_fois) :-
    corrige('Stratus', stratu, 'NOUN', ['Number'='Sing'], M),
    findall(R, reecritures([phrase([M])], all, R), Rs),
    assertion(Rs == [[lemme_corrige('Stratus', stratu, stratus)]]).

% les abstentions, une par condition ; le mot est rendu tel quel
test(inchange, [forall(member(F-L-C-Tr, [
        stratus-stratu-'NOUN'-['Number'='Plur'],          % pluriel
        stratus-stratu-'NOUN'-[],                         % pas de nombre
        stratus-stratu-'PROPN'-['Number'='Sing'],         % nom propre
        stratus-stratu-'ADJ'-['Number'='Sing'],           % pas un nom
        bois-boi-'NOUN'-['Number'='Sing'],                % le lemme est un nom de WOLF
        stratus-stratus-'NOUN'-['Number'='Sing'],         % lemme déjà entier
        stratus-strat-'NOUN'-['Number'='Sing'],           % deux lettres retirées
        stratus-stratx-'NOUN'-['Number'='Sing'],          % pas un préfixe
        stratum-stratu-'NOUN'-['Number'='Sing'],          % la forme ne finit pas par s, x, z
        flots-flot-'NOUN'-['Number'='Sing'],              % la forme n'est pas dans WOLF
        gris-gri-'NOUN'-['Number'='Sing']]))]) :-         % la forme n'est pas un NOM de WOLF
    un_mot(F, L, C, Tr, M0),
    corrige(F, L, C, Tr, M),
    assertion(M == M0).

test(l_anglais_n_est_pas_touche) :-
    un_mot(stratus, stratu, 'NOUN', ['Number'='Sing'], M0),
    corriger_analyse(en, [phrase([M0])], P),
    assertion(P == [phrase([M0])]).

test(plusieurs_phrases_et_mots) :-
    un_mot(stratus, stratu, 'NOUN', ['Number'='Sing'], A), un_mot(ciel, ciel, 'NOUN', ['Number'='Sing'], B),
    corriger_analyse(fr, [phrase([A, B]), phrase([B, A])], [phrase([A1, B1]), phrase([B2, A2])]),
    assertion(B1 == B), assertion(B2 == B), assertion(A1 == A2), assertion(A1 \== A).

test(sans_wolf_aucune_correction, [setup(sans_wolf), cleanup(avec_wolf)]) :-
    un_mot(stratus, stratu, 'NOUN', ['Number'='Sing'], M0),
    corrige(stratus, stratu, 'NOUN', ['Number'='Sing'], M),
    assertion(M == M0).

:- end_tests(s3).
