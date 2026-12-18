:- encoding(utf8).
/*  Étude contradictoire R4b (semantic-auditor). Contre-modèles O-C1 à O-C3 sur l'esquisse de C.

    O-C1 (table de relation non fonctionnelle) : relation/3 de l'esquisse rend DEUX relations pour certains couples ;
    la sortie de comparaison n'est pas déterminée (X8 « identité à l'octet » dépend alors de l'ordre des clauses).
    O-C2 (G1/G2 et accomplissement présumé) : verdict_figure/2 envoie la valeur de Belnap V du noyau sur
    `accompli_etabli` sans hypothèse ni certification ; or (a) le noyau n'a pas d'atome d'aspect (AUDIT R1A § 5 :
    « il ne distingue pas l'accompli du tenté, du projeté ou de l'interrompu ») : V veut dire « événement affirmé au
    moment figuré », pas « accompli » ; (b) une valeur V obtenue sous hypothèses de sens (lecture_sens, WOLF) perd ses
    hypothèses dans l'enregistrement `figure(accompli_etabli)`. Exemple : « un vieillard est en train d'égorger un
    garçon » (en cours) donne V, donc `accompli_etabli` et un `ecart_figure_recit` avec Gn 22.
    O-C3 (nature des faits C-ic) : un libellé de phase d'Iconclass est une convention ICONOGRAPHIQUE, pas un fait du
    récit. 71C13131 (txt_en_5_6_7_8.txt:1310) : « God or the hand of God restrains Abraham's hand » ; Gn 22,11-12
    (LSG 1910, fraLSG_usfm) : « l'ange de l'Éternel l'appela des cieux […] N'avance pas ta main sur l'enfant ».
    Le texte ne dit aucune contention physique. C-ic qualifierait `attestee(lecture)` un fait que le texte ne porte pas.

    Lancer : LANG=C.UTF-8 swipl -q -g principal -t halt cm_C.pl
*/
:- module(cm_C, [principal/0]).
:- use_module('/home/user/donnees/etudes/chantier_recits/R4_architectures/esquisse_C_base_narrative.pl').

couples(VF, VR) :-
    member(VF, [accompli_etabli, accompli_refute, accompli_non_etabli, contradictoire_dans_la_figure]),
    member(VR, [accompli, non_accompli, non_dit, contradictoire]).

o_c1 :-
    format("O-C1  couples (figure, récit) pour lesquels relation/3 n'est pas fonctionnelle :~n"),
    forall(( couples(VF, VR), findall(R, esquisse_C:relation(VF, VR, R), Rs), length(Rs, N), N =\= 1 ),
           format("  (~w, ~w) -> ~w~n", [VF, VR, Rs])).

% O-C2 : la valeur figurée vient du noyau avec ses hypothèses ; l'esquisse ne garde que la lettre de Belnap.
o_c2 :-
    ValeurNoyau = r(v, certification(positive(false)),
                    [hyp(lecture_sens, egorger), hyp(connaissance_non_attestee, wolf)], aspect(non_represente)),
    ValeurNoyau = r(B, _, Hyps, _),
    esquisse_C:verdict_figure(B, VF),
    esquisse_C:valeur_recit(v_gn22, accompli(ev_immoler), Br, HypsR),
    esquisse_C:verdict_recit(Br, VR),
    esquisse_C:relation(VF, VR, Rel),
    format("O-C2  « un vieillard est en train d'égorger un garçon » : noyau ~w avec ~w~n", [B, Hyps]),
    format("      enregistrement de C : figure(~w), recit(~w, ~w), relation(~w) ; hypothèses de la figure : perdues~n",
           [VF, VR, HypsR, Rel]),
    format("      (en cours ≠ accompli : GUIDE R2 ; le noyau n'a pas d'aspect : AUDIT R1A § 5)~n").

o_c3 :-
    IconclassFait = dans_recit(v_gn22, pos(retenir(dieu_ou_main_de_dieu, main(abraham))),
                               prov(ic_0595, libelle('71C13131', en)), attestee(lecture)),
    TexteFait = mentionne(lsg1910, 'Gn 22,11-12', contention_physique, non),
    format("O-C3  C-ic : ~w~n      texte  : ~w~n", [IconclassFait, TexteFait]),
    format("      « Dans la Genèse, la main de Dieu retient le bras d'Abraham » : C-ic V attesté ; le texte : non dit.~n").

principal :- o_c1, o_c2, o_c3.
