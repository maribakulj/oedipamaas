:- encoding(utf8).
/*  Chantier R, R4a, architecture C (base narrative externe, compilée hors ligne, provenance par source et variante) :
    esquisse, non chargée par le moteur. N est un module à part : le noyau ne le charge pas, K ne le contient pas
    (contre-modèle CM1). Seule la couche de comparaison le lit.
    Démonstration : LANG=C.UTF-8 swipl -q -g demo -t halt esquisse_C_base_narrative.pl
*/
:- module(esquisse_C, [demo/0]).
:- discontiguous dans_recit/4.

% --- 1. Les récits, les sources, les variantes ---------------------------------------------------------------------
% source(Id, Edition, Licence, Empreinte)
source(lsg1910,  edition('Louis Segond 1910', ebible), licence(domaine_public), sha256(a_figer)).
source(kjv,      edition('KJV, Cambridge Paragraph Bible', ebible), licence(l4_dp_hors_royaume_uni), sha256(a_figer)).
source(rodwell,  edition('Coran, trad. Rodwell', banc_recits), licence(a_verifier), sha256(a_figer)).
source(ic_0595,  edition('Iconclass', commit('0595358b')), licence(l1_cc0_ou_odbl), sha256(a_figer)).

% variante(Variante, Episode, Tradition, Sources)
variante(v_gn22,     ep_sacrifice_fils_abraham, tradition(genese_texte_massoretique_trad), [lsg1910, kjv]).
variante(v_cor37,    ep_sacrifice_fils_abraham, tradition(coran_37_texte),                 [rodwell]).

% --- 2. Les faits internes au récit (D4), en monde ouvert, avec leur provenance et leur qualification --------------
% dans_recit(Variante, Fait, Provenance, Qualification). Fait : pos(A) ou neg(A). Aucune inertie, aucune négation par
% l'échec (CM5). Une négation vient du texte (« ne porte pas la main ») ou d'une substitution dite (« à la place de »).
dans_recit(v_gn22, pos(evenement(ev_lier, lier, [agent-abraham, patient-isaac], ancrage(accompli))),
           prov(lsg1910, 'Gn 22,9'),  redigee(agent, proposee)).
dans_recit(v_gn22, pos(evenement(ev_immoler, immoler, [agent-abraham, patient-isaac], ancrage(projete))),
           prov(lsg1910, 'Gn 22,10'), redigee(agent, proposee)).
dans_recit(v_gn22, neg(accompli(ev_immoler)),
           prov(lsg1910, 'Gn 22,12-13'), redigee(agent, proposee)).
dans_recit(v_gn22, pos(interruption(ev_immoler, par(ange))),
           prov(lsg1910, 'Gn 22,11-12'), redigee(agent, proposee)).
dans_recit(v_gn22, pos(substitution(ev_holocauste, patient(isaac), patient(belier))),
           prov(lsg1910, 'Gn 22,13'), redigee(agent, proposee)).
% Le même fait lu dans un libellé de phase d'Iconclass : attesté par la ressource (variante C-ic, § 6.5).
dans_recit(v_gn22, pos(substitution(ev_holocauste, patient(isaac), patient(belier))),
           prov(ic_0595, libelle('71C1314', en, "a ram ... is sacrificed instead of Isaac")), attestee(lecture)).
% La variante coranique ne nomme pas le fils dans le passage (fait de mention : clos, texte fini, guide P1).
mentionne(rodwell, 'Coran XXXVII', nom_du_fils, non).

% L'événement que nomme la désignation conventionnelle (« Le Sacrifice d'Isaac ») : un fait de convention, distinct de
% son accomplissement.
evenement_nomme(ep_sacrifice_fils_abraham, designation("le sacrifice d'isaac"), ev_immoler, prov(ic_0595, libelle('71C131', fr))).

% Phases : liées aux notations Iconclass par une correspondance documentaire (pas une subsomption).
phase(ep_sacrifice_fils_abraham, ph_main_retenue, ordre(4), correspond(ic('71C13131')), prov(lsg1910, 'Gn 22,10-12')).

% --- 3. Valeur dans le récit, par variante, et agrégation sans fermeture des traditions -----------------------------
qualif_hyp(attestee(_), []).
qualif_hyp(redigee(_, proposee), [h(connaissance_non_attestee, redaction)]).

valeur_recit(V, A, Belnap, Hyps) :-
    findall(Q, dans_recit(V, pos(A), _, Q), Ps), findall(Q, dans_recit(V, neg(A), _, Q), Ns),
    ( Ps == [] -> P = 0 ; P = 1 ), ( Ns == [] -> N = 0 ; N = 1 ),
    valeur(P, N, Belnap),
    append(Ps, Ns, Qs), foldl([Q, H0, H]>>(qualif_hyp(Q, Hq), append(H0, Hq, H)), Qs, [], H1), sort(H1, Hyps).
valeur(1, 0, v). valeur(0, 1, f). valeur(1, 1, b). valeur(0, 0, n).

% selon_variantes(Episode, Atome, Resultat) : la valeur par variante, et jamais « vrai dans la tradition » : la liste
% des variantes inventoriées n'est pas exhaustive (h(inventaire_non_exhaustif, variantes(E))).
selon_variantes(E, A, r(ParVariante, h(inventaire_non_exhaustif, variantes(E)))) :-
    findall(V-B, ( variante(V, E, _, _), valeur_recit(V, A, B, _) ), ParVariante).

% --- 4. Comparaison récit/figure : l'accomplissement de l'événement nommé ---------------------------------------------
% Trois verdicts du côté de la figure, jamais tirés du récit :
%   accompli_etabli       : la figure appuie positivement l'événement accompli (Belnap V, certification à part) ;
%   accompli_refute       : appui négatif certifié (négation dite, incompatibilité attestée indexée par le moment,
%                           p. ex. « Isaac vivant » et mort/vivant ; liste D4 de LANGAGE_REFERENCE § 3.13) ;
%   accompli_non_etabli   : ni l'un ni l'autre (le cas de la main retenue : N, jamais F ; D3 du 29/11).
% La valeur figurée vient du noyau (bouchon ici), sur le schéma anonyme de l'événement accompli.
verdict_figure(v, accompli_etabli).
verdict_figure(f, accompli_refute).
verdict_figure(n, accompli_non_etabli).
verdict_figure(b, contradictoire_dans_la_figure).

comparer_accomplissement(Doc, E, V, cmp(Doc, E, V, figure(VF), recit(VR, Hyps), relation(Rel))) :-
    evenement_nomme(E, _, Ev, _),
    valeur_figure(Doc, accompli(Ev), Bf), verdict_figure(Bf, VF),
    valeur_recit(V, accompli(Ev), Br, Hyps), verdict_recit(Br, VR),
    relation(VF, VR, Rel).
verdict_recit(v, accompli). verdict_recit(f, non_accompli). verdict_recit(n, non_dit). verdict_recit(b, contradictoire).

relation(accompli_non_etabli, non_accompli, compatible_non_departage).
relation(accompli_refute,     non_accompli, concorde).
relation(accompli_etabli,     non_accompli, ecart_figure_recit).      % un fait à rapporter (F6), jamais à corriger
relation(accompli_etabli,     accompli,     concorde).
relation(accompli_non_etabli, accompli,     compatible_non_departage).
relation(accompli_refute,     accompli,     ecart_figure_recit).
relation(_,                   non_dit,      sans_objet).
relation(contradictoire_dans_la_figure, _,  figure_contradictoire).
relation(_,                   contradictoire, recit_contradictoire).

% Bouchon du noyau : description sacrifice-isaac-F2 (couteau levé, poignet saisi) ; rien n'appuie ni ne nie l'immolation
% accomplie.
valeur_figure(d1, accompli(ev_immoler), n).

demo :-
    selon_variantes(ep_sacrifice_fils_abraham, accompli(ev_immoler), R), format("récit : ~w~n", [R]),
    forall(comparer_accomplissement(d1, ep_sacrifice_fils_abraham, v_gn22, C), format("comparaison : ~w~n", [C])).
