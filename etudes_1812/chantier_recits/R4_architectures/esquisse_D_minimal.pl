:- encoding(utf8).
/*  Chantier R, R4a, architecture D (minimale) : esquisse de SPÉCIFICATION, non chargée par le moteur.
    Aucune connaissance narrative. Trois corrections : la portée et la modalité par champ (E1, E2), l'aspect projeté
    (R-PROJ, sur le modèle de R-ANT), la compilation des libellés de récit (D2 ≠ D3, F-28.Q2).
    Les valeurs marquées « DÉCISION » attendent la propriétaire (PROPOSITIONS.md § 8).
    Vérification de syntaxe : swipl -q -g "consult('esquisse_D_minimal.pl')" -t halt
*/
:- module(esquisse_D_minimal, [route/4, rproj_declencheur/3, compile_recit/3]).

% --- 1. Routage par champ : route(+Champ, +Genre, -Modalite, -Portee) ---------------------------------------------
% Invariant D-R1 : aucun champ autre que la description ne produit une assertion (affirme, represente).
route(description, _Genre,  par_lecture, par_lecture).     % comportement actuel du lecteur (portée par phrase)
route(titre,       _Genre,  titre,       represente).       % comportement actuel (oedipamaas.pl:1364-1375) : inerte
route(texte,       titre,   titre,       represente).       % DÉCISION E1, option (a) : déclaration de titre
% route(texte,     titre,   par_lecture, par_lecture).      % E1 option (b) : genre documentaire sans effet (état actuel)
% route(texte,     titre,   refus,       refus).            % E1 option (c) : refusé par le protocole du noyau
route(sujet,       _Genre,  titre,       non_ancre).        % DÉCISION E2 : nouveau champ « sujet » (protocole 1.4)
route(texte,       G,       par_lecture, par_lecture) :- G \== titre.

% --- 2. R-PROJ : l'événement projeté, tenté, ordonné ou visé n'est pas affirmé au moment figuré -------------------
% Même forme que R-ANT (ASSERTIONS.md) : la règle ne crée aucun appui ; elle retire les appuis positifs et négatifs de
% l'événement visé. Valeur remplaçable plus tard, sans perte, par ancrage(V, projete) (LANGAGE_REFERENCE § 3.13, D3).
% rproj_declencheur(+Langue, +Tete, +RelationUD) : le verbe dépendant (xcomp, advcl de but) devient modalite(V, projete).
rproj_declencheur(fr, 'apprêter', xcomp).     % « s'apprête à sacrifier » (S05)
rproj_declencheur(fr, tenter,     xcomp).
rproj_declencheur(fr, essayer,    xcomp).
rproj_declencheur(fr, ordonner,   xcomp).     % « ordonne de sacrifier » (S13) : contexte ouvert par l'ordre
rproj_declencheur(fr, pour,       advcl).     % « prend le couteau pour tuer » (S08) : but
rproj_declencheur(en, try,        xcomp).     % S10
rproj_declencheur(en, about,      xcomp).     % « is about to » (S06)
rproj_declencheur(en, to,         advcl).     % « raises his knife to kill » (S07)
% Invariants (tests écrits d'après la spécification, avant l'implémentation) :
%  P1 aucune assertion positive ou négative n'est ajoutée ; P2 sur un texte sans négation, aucun statut ne devient
%  ecartee ; P3 le verbe recteur (lever, prendre) garde ses appuis ; P4 « prend le couteau et tue » (accompli) n'est pas
%  touché ; P5 symétrie du côté des libellés : « picks up the knife to kill » est compilé avec la même marque, donc
%  construction_modale(projete) et non_prise_en_charge (E7 option B), jusqu'à ce qu'ancrage/2 existe dans les requêtes.

% --- 3. Compilation des libellés de récit (spécification pour le chantier A) ---------------------------------------
% compile_recit(+TypeLibelle, +Requete0, -Requete) : un libellé de type `recit` n'est jamais compilé en nom(v(p), Ks) ;
% une disjonction dont un membre est un nom hérité seul (personne_heritee_non_liee) est retirée de la suffisante
% (F-28.Q2 : « la présence héritée d'un personnage ne vaut jamais automatiquement participation »).
compile_recit(recit, _Q0, non_prise_en_charge(designation_de_recit)).
compile_recit(scene, ou(Ds), Q) :-
    exclude(nom_herite_seul, Ds, Ds1),
    ( Ds1 == [] -> Q = non_prise_en_charge(nom_herite_seul) ; Ds1 = [D] -> Q = D ; Q = ou(Ds1) ).
compile_recit(T, Q, Q) :- T \== recit, Q \= ou(_).

nom_herite_seul(nom(_, _)).

% --- 4. Tests E3 (D15/I2 sur le chemin du noyau), écrits avant l'implémentation ------------------------------------
% t_e3_1 : {titre: T} et {texte: T, genre: titre} rendent les mêmes codes (option (a)) : aucun.
% t_e3_2 : métamorphique I2 par la modalité : déplacer une phrase de la description vers le titre fait passer chacune
%          de ses assertions de `affirme` à `titre` (substitut du test « établi -> candidat », sans objet aujourd'hui).
% t_e3_3 : {sujet: S} seul ne rend aucun code de figure (T2 = 0).
% t_e3_4 : {texte: « Scène de bataille sur une broderie narrative médiévale. », genre: notice} : « broderie » en portée
%          oeuvre (D16) ; aucune certification positive d'un fait figuré (escalade E-a de la typologie).
