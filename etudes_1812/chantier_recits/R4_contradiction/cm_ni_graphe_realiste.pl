:- encoding(utf8).
/*  Étude contradictoire R4b (semantic-auditor). Contre-modèles O-NI1 à O-NI4.

    Le contrôle statique de strates_non_interference.pl vérifie un graphe écrit à la main. Ici, le MÊME contrôle
    (même définition de non_interference/2, recopiée) est appliqué à un graphe de D qui suit le code de 16e54e6 :

    - oedipamaas.pl:1320-1324 (texte_et_titre/3) : le titre et la description sont CONCATÉNÉS (« Titre. Description »)
      et analysés en un seul texte ; oedipamaas.pl:1049-1061 (calcul_noyau_/7) : une seule lecture, une seule liste
      d'assertions Fs, une seule échéance par document ; dit_par_le_titre/3 ne requalifie (en `titre`) que les
      assertions dont le passage est ENTIÈREMENT dans le titre.
    - satisfaction.pl, en-tête : tables de K partagées d'un document à l'autre (session) ; état global (nb_setval).

    Preuves mesurées (R3_mesures/, déjà disponibles avant R4a ; lecture seule) :
    - graphes/M0/C2.jsonl, ligne « The Prodigal Son. In a candle-lit tavern, … » (fils-prodigue-taverne-F6.en) :
      relation r_1_10 = relation(e_1_3 [entité du titre, nom « Prodigal Son », modalité titre], in, e_1_10 [tavern]),
      qualifiée pos / AFFIRME / represente / auteur. C1 : 35 assertions affirme ; C2 : 36. Le graphe figuré (et son
      empreinte) dépend du titre.
    - mesures_complet/par_ligne.jsonl, mort-harold-F7.fr : 34F et 41A1 passent de conditionnel (C1) à incomplet (C2).
    - comparaison/RESULTATS.md, lecture rapide : passage contraint, 4 documents interrompus en M0/C1, 7 en C2 ;
      Δ rappel (i) C2 − C1 = −0,019 [−0,051 ; 0,000].
    Donc Π_fig(D_fig, D_titre, …) ≠ Π_fig(D_fig, ∅, …) dans l'état que D déclare garder (« route(titre, …) inerte :
    comportement actuel »).

    Lancer : LANG=C.UTF-8 swipl -q -g principal -t halt cm_ni_graphe_realiste.pl
*/
:- module(cm_ni_graphe_realiste, [principal/0]).

protege(fig). protege(sortie_fig).
amont_interdit(texte_titre). amont_interdit(texte_sujet). amont_interdit(source_textes). amont_interdit(lettre).
amont_interdit(doc). amont_interdit(tab). amont_interdit(recit). amont_interdit(cmp). amont_interdit(abd).
amont_interdit(indice_titre).

% --- D tel que le code le réalise (16e54e6), et non tel que l'esquisse l'abstrait ---------------------------------------
regle(d_reel, lecture_commune, analyse,      [texte_titre, texte_desc]).   % texte_et_titre/3 + UDPipe sur la chaîne jointe
regle(d_reel, assertions,      fig,          [analyse, k]).                % une seule liste Fs (titre requalifié dedans)
regle(d_reel, titre_requal,    indice_titre, [analyse]).                   % dit_par_le_titre/3
regle(d_reel, echeance,        echeance_doc, [analyse]).                   % le temps de lecture du titre consomme l'échéance
regle(d_reel, noyau,           sortie_fig,   [fig, k, echeance_doc, tables_session]).
regle(d_reel, k,               k,            [wordnet_wolf]).
% A réaliste : la comparaison appelle le noyau dans la même session (tables de K partagées, état global).
regle(a_reel, Id, T, C) :- regle(d_reel, Id, T, C).
regle(a_reel, a_tab,   tab,            [iconclass, wikidata_extrait]).
regle(a_reel, a_doc,   doc,            [texte_titre, texte_sujet, tab]).
regle(a_reel, a_cmp,   cmp,            [fig, doc, tab, k, tables_session]).
regle(a_reel, a_memo,  tables_session, [cmp]).                             % cmp(doc n) remplit les tables lues par fig(doc n+1)

% --- Options de § 8 qui contredisent NI sans que PROPOSITIONS.md le signale ---------------------------------------------
% Q-R5 (b) : un nom d'épisode dans une description devient une désignation, « prémisse du code d'ombrelle » ; elle « exige la
% table de A ».
regle(qr5b, Id, T, C) :- regle(d_abstrait, Id, T, C).
regle(qr5b, qr5b, fig, [texte_desc, k, tab]).
% Q-R5 (c) : deux lectures (compositionnelle / désignation) ; la seconde n'existe que si la table reconnaît la forme :
% l'ensemble des codes robustes dépend de T.
regle(qr5c, Id, T, C) :- regle(d_abstrait, Id, T, C).
regle(qr5c, qr5c, sortie_fig, [fig, k, tab]).
% Q-R10 (b) : la désignation ordonne la présentation des codes de figure.
regle(qr10b, Id, T, C) :- regle(d_abstrait, Id, T, C).
regle(qr10b, qr10b, sortie_fig, [fig, k, doc]).
% Le D de l'esquisse (pour comparaison).
regle(d_abstrait, d_lecture, fig,          [texte_desc, k]).
regle(d_abstrait, d_titre,   indice_titre, [texte_titre]).
regle(d_abstrait, d_noyau,   sortie_fig,   [fig, k]).

% --- Le contrôle (recopié de strates_non_interference.pl) --------------------------------------------------------------
arete(Arch, De, Vers) :- regle(Arch, _, Vers, Corps), member(De, Corps).
atteint(Arch, De, Vers) :- atteint_(Arch, De, Vers, [De]).
atteint_(Arch, De, Vers, _) :- arete(Arch, De, Vers).
atteint_(Arch, De, Vers, Vus) :- arete(Arch, De, Mid), \+ memberchk(Mid, Vus), atteint_(Arch, Mid, Vers, [Mid|Vus]).
non_interference(Arch, V) :- findall(S-P, ( amont_interdit(S), protege(P), atteint(Arch, S, P) ), V0), sort(V0, V).

principal :-
    forall(member(A-Lib, [d_abstrait-'D de l\'esquisse (graphe à la main)',
                          d_reel-'D tel que le code le réalise (titre et description lus ensemble)',
                          a_reel-'A avec la comparaison dans la même session',
                          qr5b-'option Q-R5 (b)', qr5c-'option Q-R5 (c)', qr10b-'option Q-R10 (b)']),
           ( non_interference(A, V), format("~w~n  ~w : ~w~n", [Lib, A, V]) )).
