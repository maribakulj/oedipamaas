/*  Interprétation (cahier des charges, § 6.2) : des phrases analysées (CoNLL-U, socle/conllu.pl) aux assertions
    (docs/ASSERTIONS.md). Règles linguistiques générales, écrites à la main, pour le français et l'anglais, sur les
    étiquettes universelles (UD) ; aucune connaissance iconographique ici.

    interpreter(+Texte, +Langue, +Genre, +Phrases, -Faits)

    Couvert au J1 (le reste va dans incompris/2) :
    - référents : noms communs et noms propres ; un nom propre en plusieurs mots (flat, compound) est un seul nom ;
      un nom propre complément d'un autre par une particule, attesté par le lexique des noms joints de la base
      (« Joseph of Arimathaea » ; R-J), est joint à ce nom ; avec l'option noms_relationnels(true), une suite de mots qui
      forme un nom relationnel du lexique (« Noah's sons », « la femme de Dion » ; R-P3) nomme de plus le référent de la tête,
      si le possesseur est un nom propre complet (§§ 7.2 à 7.4, I-P6 : « the son of Filippo Lippi » n'est pas joint) ;
      un titre (« saint », « Saint ») rattaché à un nom propre en devient la tête (« Saint Jérôme » : entite saint,
      nom Jérôme) ;
    - propriétés : adjectifs épithètes (amod), participes sans complément (« agenouillé », « kneeling »), attributs
      (« le lion est couché », « the saint is old ») ;
    - événements et rôles : sujet → agent, objet → patient, sujet passif → patient, complément d'agent (« par »,
      « by » au passif) → agent, « avec »/« with » → instrument, compléments de lieu → lieu ; participe présent
      épithète (« un ange tenant une épée ») : le nom est l'agent ; participe passé : le patient ; relative (« qui
      tient ») : le pronom relatif est le nom qu'elle complète ;
    - relations : un nom complément d'un autre par une préposition (« un homme avec un chien ») ;
    - négation : « sans », « without », « no », « aucun », « ni … ni », « neither … nor », « absent », et la négation
      d'un verbe (« ne … pas », « not ») ; un verbe de présence nié (« n'est pas visible », « does not show ») nie ce
      qu'il présente ; l'objet d'un autre verbe nié est nié dans « pas de X », sinon non affirmé (D8) ;
    - modalité : « peut-être », « probablement », « may », « pouvoir », « sembler » ; « traditionnellement »,
      « dit » ; « autrefois », « formerly » ; elle s'étend aux compléments de l'événement ; l'antériorité marquée par
      la grammaire (participe composé, plus-que-parfait, subordonnée « after » / « après ») : `anterieur`, sur le verbe
      seul (modalise/5, R-ANT, docs/ASSERTIONS.md) ;
    - alternatives : « A ou B », « A or B » ;
    - portée : ce qui suit « d'après », « after » (une autre œuvre) ; les matériaux et techniques (l'œuvre).
*/
:- module(interpretation, [ interpreter/5,  % +Texte, +Langue, +Genre, +Phrases, -Faits
                            interpreter/6,  % +Texte, +Langue, +Genre, +FinTitre, +Phrases, -Faits
                            interpreter/7,  % +Texte, +Langue, +Genre, +FinTitre, +Phrases, -Faits, +Options : le chemin du noyau (D0-b, D-r)
                            interpreter/8,  % idem, et -MarqueursSansPortee : le nombre d'occurrences d'un marqueur de M qui n'ont ouvert aucune portée (amendement 3 du 19/12)
                            ancrage_du_genre/3  % +Genre, +Strict, -Ancrage : requis | par_construction (D0-b, Q-R2 (b))
                          ]).
:- encoding(utf8).
:- use_module(mondes, []).                 % l'ancrage, version 2
:- use_module(marqueurs_recit).            % la liste M du récit rapporté (D-r)
:- use_module(figuration, []).             % figuré ou seulement mentionné (option figuration(_), docs/FIGURATION_ET_MENTION.md)
:- use_module('../k/figuration_lexique', [classe_figuration/2]).   % la classe support_ou_representation (option oeuvre_sujet)
:- use_module('../k/lecture_lexique').      % les mots de la négation, de la modalité et de l'alternative
:- use_module(satisfaction, []).           % les liens lexicaux de K, pour les options de sûreté (X2)
:- use_module(connaissances_en, []).       % K (WordNet), lu seulement par les options de sûreté
:- use_module(connaissances_fr, []).       % K (WOLF)
:- use_module(noms_propres, [normaliser_nom/2, particule_de_nom_joint/1]).   % R-J : la clé v1 et les particules
:- use_module(discours, [retirer_le_discours/5]).   % l'option de sûreté discours (docs/DISCOURS_SUR_L_OEUVRE.md)
:- use_module(etiquettes, [etiqueter_les_appuis/6]).   % l'option de sûreté etiquettes (docs/ETIQUETTE_APPUI.md)
:- use_module(noms_relationnels, [tete_de_forme/3]).   % R-P3 : la tête d'un nom relationnel ; § 7.3 : les mots d'un nom propre
:- use_module(noms_joints, []).             % § 7.3 : le nom d'un individu d'Iconclass n'est pas un nom commun
:- use_module(ressources_designation, []).  % les classes fermées de la désignation relationnelle
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(assoc)).
:- use_module(library(ordsets)).          % ord_subtract/3 (option identites) : importé, jamais autochargé sous le délai d'un document
:- use_module(library(aggregate)).
:- use_module(library(error)).

% --- Les options de sûreté (expériences X1 à X3 de docs/EXPERIENCES_C7.md ; docs/mesures/SURETE_LECTEUR.md) --------
% OEDIPAMAAS_SURETE : une liste d'options séparées par des virgules ; sans elle, le lecteur est celui d'avant les
% expériences (aucune option). nombres (X1) ; portees, citations (X2, approche A) ; doute (X2, approche C : « dans le
% doute, non admissible ») ; certain (exploratoire, défini après la lecture de la validation : l'œuvre seulement par un
% lien certain dans K, D30).
% identites (I-a à I-e) et oeuvre_sujet (III, partitif nié) : docs/PORTEE_NEGATION_MODALITE.md 0.15 (sections « I » et « III » plus bas), sur le
% chemin du noyau seulement (option_de_portee/1).
% discours et recit_passe (docs/DISCOURS_SUR_L_OEUVRE.md ; discours.pl) : le chemin du noyau seulement, et l'ancrage acquis par construction ; elle ne fait que retirer.
% etiquettes (docs/ETIQUETTE_APPUI.md ; etiquettes.pl) : de même ; elle ne change aucune assertion.
option_surete(O) :- getenv('OEDIPAMAAS_SURETE', V), atomic_list_concat(Os, ',', V), memberchk(O, Os), !.

% --- Lexique grammatical (FR, EN) -----------------------------------------------------------------------------------

titre(saint). titre(sainte). titre(st). titre(ste). titre('st.'). titre(san). titre(santa). titre(santo).
titre(sankt).

% La négation, la modalité et l'alternative : les mots sont dans la ressource (k/lecture_lexique.pl ;
% docs/LEXIQUE_LECTURE.md, § 3). Ces prédicats n'en sont que les accès, toutes langues confondues.
negation_det(F) :- mot_de_classe(negation_det, F).
negation_case(F) :- mot_de_classe(negation_case, F).
negation_cc(F) :- mot_de_classe(negation_cc, F).
negation_adv(F) :- mot_de_classe(negation_adv, F).
negation_nominale(F) :- mot_de_classe(negation_nominale, F).
negation_adj(L) :- lemme_de_classe(negation_adj, L, oui).

presence(L) :- lemme_de_classe(presence, L, oui).
existence(L) :- lemme_de_classe(existence, L, oui).

modal_adv(L, M) :- lemme_de_classe(modal_adv, L, M).
modal_verbe(L, M) :- lemme_de_classe(modal_verbe, L, M).

alternative_cc(F) :- mot_de_classe(alternative_cc, F).

% les classes de la portée (docs/LEXIQUE_LECTURE.md 1.5) ; la copule, l'auxiliaire du temps et le partitif se comparent au lemme
copule(L) :- mot_de_classe(copule, L).
focalisation(L) :- mot_de_classe(focalisation, L).
correction(L) :- mot_de_classe(correction, L).
negation_composee(L) :- mot_de_classe(negation_composee, L).
adverbe_de_lieu(L) :- mot_de_classe(adverbe_de_lieu, L).
partitif(L) :- mot_de_classe(partitif, L).
auxiliaire_du_temps(L) :- mot_de_classe(auxiliaire_du_temps, L).

% les solutions dans l'ordre de la ressource, une seule fois chacune (une forme commune aux deux langues a deux
% entrées) ; une entrée sous condition n'agit que si la condition est tenue, et une condition inconnue est une erreur
mot_de_classe(Classe, Forme) :-
    findall(Forme, mot_grammatical(_, Classe, Forme), Formes0),
    list_to_set(Formes0, Formes),
    member(Forme, Formes).

lemme_de_classe(Classe, Lemme, Valeur) :-
    findall(Lemme-Valeur, entree_active(Classe, Lemme, Valeur), Entrees0),
    list_to_set(Entrees0, Entrees),
    member(Lemme-Valeur, Entrees).

entree_active(Classe, Lemme, Valeur) :-
    entree_lexicale(_, Classe, Lemme, Valeur, Provenance),
    (   is_list(Provenance) -> forall(member(condition(C), Provenance), condition_tenue(C)) ; true ).

condition_tenue(C) :-
    (   C = option_surete(O) -> option_surete(O) ; domain_error(condition_lexicale, C) ).

autre_oeuvre_case(après). autre_oeuvre_case(after).

materiau(huile). materiau(toile). materiau(panneau). materiau(papier). materiau(cuivre). materiau(encre).
materiau(craie). materiau(aquarelle). materiau(gouache). materiau(pastel). materiau(oil). materiau(canvas).
materiau(panel). materiau(paper). materiau(copper). materiau(ink). materiau(chalk). materiau(watercolour).
materiau(watercolor). materiau(tempera). materiau(détrempe). materiau(vélin). materiau(parchemin). materiau(carton).
materiau(percaline). materiau(chagrin). materiau(maroquin).

lieu_case(dans). lieu_case(sur). lieu_case(devant). lieu_case(derrière). lieu_case(sous). lieu_case(près).
lieu_case(in). lieu_case(on). lieu_case(before). lieu_case(behind). lieu_case(under). lieu_case(near).
lieu_case(at). lieu_case(beside).
instrument_case(avec). instrument_case(with).
agent_case(par). agent_case(by).

% --- Entrée ---------------------------------------------------------------------------------------------------------

interpreter(Texte, Langue, Genre, Phrases, Faits) :- interpreter(Texte, Langue, Genre, 0, Phrases, Faits).
% FinTitre : la fin du titre en tête du texte (0 sans titre) ; le titre n'est jamais ce qui annonce le sujet (D15)
interpreter(Texte, Langue, Genre, FinTitre, Phrases, Faits) :- interpreter(Texte, Langue, Genre, FinTitre, Phrases, Faits, []).

% Les OPTIONS (D0-b, D-r ; docs/CHANTIER_R.md, §§ 4.1 et 4.2) : une liste, passée seulement par le chemin du noyau (commande, oedipamaas.pl).
% Sans option (interpreter/5 et /6 : le chemin historique, les compilateurs, les outils), le lecteur est celui d'avant : l'ancrage requis
% suit OEDIPAMAAS_REFONTE (prototype de la refonte) et aucun marqueur de récit n'est lu. Les options :
%   ancrage(requis | par_construction) : l'ancrage dans l'image est requis (le texte doit rattacher une assertion à l'image pour qu'elle garde la
%       portée `represente`, ancrage v1) ou acquis par construction (une description visuelle). Avec cette option,
%       OEDIPAMAAS_REFONTE ne gouverne plus le lecteur (ni l'ancrage, ni les noms de cadre) : la politique est celle de ancrage_du_genre/3,
%       décidée par le genre et le mode strict, jamais par une variable d'environnement. Cet ancrage est la v1 (ancre_base/2, propagation,
%       requalifier_portee/4 : non_ancre sauf rattachement ; amendement du 19/12), RESTREINT par l'amendement 2 du 19/12 (section « L'ancrage RESTREINT » : ponts,
%       cadre de l'image, voir par le spectateur, aucun événement passé fini, aucun événement sans participant) ; la v2 de mondes.pl n'est qu'un réglage
%       de comparaison (option suivante). Sans option ancrage(requis), l'ancrage v1 est celui d'avant l'amendement 2.
%   variante_ancrage(v2) : avec ancrage(requis), la v2 (mondes.pl) à la place de la v1 (comparaison seulement ; la commande la déclare dans versions).
%   recit_rapporte(true) : les assertions dans la portée d'un marqueur de la liste M (marqueurs_recit.pl) prennent la portée `source`. Les portées sont calculées
%       AVANT l'ancrage (amendement 2 du 19/12) : un jeton en portée n'est jamais une ancre.
%   experience(passe_narratif) : EXPÉRIMENTALE, désactivée par défaut (étude E2, Q-R13 (b) ; section « Le passé narratif » plus bas, qui écrit la règle exacte). Avec
%       ancrage(par_construction), une proposition au passé fini non rattachée à l'image (ancrage RESTREINT) est `non_ancre`. Sans effet avec ancrage(requis) (déjà
%       requis). Exige l'option ancrage(_) (le chemin du noyau) ; toute autre valeur que passe_narratif est une erreur. Sans cette option, rien ne change.
%   noms_relationnels(true) : la jonction des noms relationnels (R-P3, section « R-P3 » plus bas). Sans elle, rien ne change : la compilation des libellés
%       (interpreter/5) lit comme avant.
%   designation_relationnelle(true) : les traits de la tête et du relatum que la désignation relationnelle lit (section « La désignation
%       relationnelle » plus bas) : des faits en plus, aucun retiré. Sans elle, rien ne change.
%   figuration(Regles) : DÉSACTIVÉE par défaut (docs/FIGURATION_ET_MENTION.md ; figuration.pl) : Regles ⊆ [f1,f2,f3,f4,f5]. Après les portées et l'ancrage,
%       le statut des entités est calculé et `portee` et `modalite` sont réécrites (une règle retire un appui, elle n'en crée pas). Sans cette option, rien ne
%       change. figuration_trace(T), avec elle seulement : T, variable, reçoit la trace du diagnostic (des figuration(Assertion, Regle, Avant, Apres), hors des
%       assertions).
%   etiquettes(E), titre_declare(Titres) : lues seulement sous l'option de sûreté etiquettes (docs/ETIQUETTE_APPUI.md ; etiquettes.pl). E, variable,
%       reçoit la liste des etiquette(Assertion, Valeur, Regles), hors des assertions ([] quand l'option n'agit pas) ; Titres : les titres déclarés
%       (liste de chaînes), jamais analysés, dont S4 compare les mots ([] sans l'option titre_declare/1).
interpreter(Texte, Langue, Genre, FinTitre, Phrases, Faits, Options) :- interpreter(Texte, Langue, Genre, FinTitre, Phrases, Faits, Options, _).

% MarqueursSansPortee : le nombre d'occurrences d'un marqueur de la liste M qui n'ont ouvert aucune portée (marqueur rattaché à un nom, parataxe, incise non
% fermée ; amendement 3 du 19/12) ; 0 sans l'option recit_rapporte(true) (la liste M n'est pas lue)
interpreter(Texte, Langue, Genre, FinTitre, Phrases, Faits, Options, MarqueursSansPortee) :-
    must_be(list, Options),
    experience_valide(Options),
    figuration_valide(Options),
    (   memberchk(etiquettes(Etiquettes), Options) -> must_be(var, Etiquettes) ; true ),
    b_setval(interpretation_langue, Langue),
    b_setval(interpretation_options, Options),
    b_setval(interpretation_texte, Texte),
    b_setval(interpretation_phrases, Phrases),   % § 7.5 : le lemme de l'analyseur, que jetons/2 réécrit pour certains mots
    jetons(Phrases, Ts),
    jonctions_du_lexique(Ts, Jonctions),     % R-J (noms joints par une particule), calculées une fois, avant les entités
    b_setval(interpretation_jonctions, Jonctions),
    entites(Ts, Ents),                       % liste de ent(E, Tete, ToksDuNom, TokTete, TokNom-ou-rien)
    preparer_la_portee(Ts, Ents),            % les options identites et oeuvre_sujet : rien sans elles
    findall(F, fait(Ts, Ents, F), Fs000a),
    noms_relationnels_du_texte(Ts, Ents, Fs000b),      % R-P3 : des noms en plus, aucun fait retiré
    traits_de_la_designation(Ts, Ents, Fs000a, Fs000c), % désignation relationnelle : des faits en plus, aucun retiré
    append([Fs000a, Fs000b, Fs000c], Fs000),
    sort(Fs000, Fs00),                       % les doublons exacts (même fait trouvé deux fois) s'effacent
    maplist(nom_du_texte(Texte), Fs00, Fs01),
    identifiants_uniques(Fs01, Fs0),
    qualifier(Ts, Ents, Fs0, Fs10),
    recits(Options, Ts, Ents, Rs, MarqueursSansPortee),    % les portées de M sont calculées AVANT l'ancrage (D-r, amendement 2 du 19/12)
    ancrer_le_texte(Genre, FinTitre, Ts, Ents, Rs, Fs10, Fs11, Restreint),
    recit_rapporte(Rs, Ts, Ents, Fs11, Fs12),
    figurer_si_demande(Options, Langue, Ts, Ents, Fs12, Fs13),            % figuré ou mentionné : après les portées et l'ancrage
    retirer_l_oeuvre_sujet(Fs13, Fs14),                                   % III (option oeuvre_sujet) : après l'ancrage
    etiqueter_si_demande(Options, Restreint, Ts, Ents, Fs14),             % l'option etiquettes : avant le retrait de discours
    retirer_ce_qui_est_dit_de_l_oeuvre(Restreint, Ts, Ents, Fs14, Fs1),   % l'option discours : en dernier, elle ne fait que retirer
    passages(Texte, Ts, Fs1, Ps),
    append([[texte(Texte), doc(Langue, Genre)], Ps, Fs1], Faits0),
    sort(Faits0, Faits1),
    ordonner(Faits1, Faits).

% L'ancrage du texte, et, sous l'option discours, recit_passe ou etiquettes quand il est acquis par construction, l'ancrage restreint
% (docs/DISCOURS_SUR_L_OEUVRE.md, § 2) devant lequel D1 à D3 cèdent : appliqué aux mêmes assertions et aux mêmes portées de récit, il n'est
% calculé qu'une fois par texte, l'expérience du passé narratif, si elle est aussi demandée, le partageant. Restreint : restreint(Fr), ou
% inactif quand aucune de ces options n'agit.
ancrer_le_texte(Genre, _, Ts, Ents, Rs, Fs0, Fs, restreint(Fr)) :-
    once(( option_de_portee(discours) ; option_de_portee(recit_passe) ; option_de_portee(etiquettes) )), \+ ancrage_requis(Genre), !,
    ancrer_restreint(Ts, Ents, Rs, Fs0, Fr),
    (   option_de_lecture(experience(passe_narratif)) -> maplist(pn_portee(Ts, Ents, Fs0, Fr), Fs0, Fs) ; Fs = Fs0 ).
ancrer_le_texte(Genre, FinTitre, Ts, Ents, Rs, Fs0, Fs, inactif) :-
    ancrer(Genre, FinTitre, Ts, Ents, Rs, Fs0, Fs).

% l'ancrage restreint calculé pour la seule option etiquettes ne retire rien
retirer_ce_qui_est_dit_de_l_oeuvre(restreint(Fr), Ts, Ents, Fs0, Fs) :-
    once(( option_de_portee(discours) ; option_de_portee(recit_passe) )), !,
    retirer_le_discours(Ts, Ents, Fr, Fs0, Fs).
retirer_ce_qui_est_dit_de_l_oeuvre(_, _, _, Fs, Fs).

% les étiquettes d'appui, hors des assertions ; sans effet sans l'option de sûreté ou quand l'ancrage est déjà requis
etiqueter_si_demande(Options, Restreint, Ts, Ents, Fs) :-
    (   memberchk(etiquettes(Etiquettes), Options)
    ->  (   Restreint = restreint(Fr), option_de_portee(etiquettes)
        ->  ( memberchk(titre_declare(Titres), Options) -> true ; Titres = [] ),
            etiqueter_les_appuis(Ts, Ents, Fr, Fs, Titres, Etiquettes)
        ;   Etiquettes = []
        )
    ;   true
    ).

% l'option figuration(_) et sa trace, contrôlées avant tout calcul
figuration_valide(Options) :-
    (   figuration:regles_figuration(Options, _) -> true
    ;   memberchk(figuration_trace(_), Options)
    ->  throw(error(existence_error(option, figuration), context(interpreter/8, 'figuration_trace(_) exige l\'option figuration(_)')))
    ;   true
    ),
    (   memberchk(figuration_trace(T), Options) -> must_be(var, T) ; true ).

figurer_si_demande(Options, Langue, Ts, Ents, Fs0, Fs) :-
    (   figuration:regles_figuration(Options, Regles)
    ->  figuration:figurer(Langue, Regles, Ts, Ents, Fs0, Fs, Trace),
        (   memberchk(figuration_trace(T), Options) -> T = Trace ; true )
    ;   Fs = Fs0
    ).

% deux faits distincts sous le même identifiant (deux prépositions sous un même nom, « à côté de » ; un adjectif
% épithète et attribut) : le second et les suivants reçoivent un suffixe (r_1_5, r_1_5_2…)
identifiants_uniques(Fs0, Fs) :- uniques(Fs0, [], Fs).
uniques([], _, []).
uniques([F0|Fs0], Vus0, [F|Fs]) :-
    (   F0 =.. [N, A|R], memberchk(N, [propriete, relation, evenement, nom])
    ->  (   selectchk(A-K0, Vus0, Vus1)
        ->  K is K0 + 1, atomic_list_concat([A, K], '_', A2), F =.. [N, A2|R], Vus = [A-K|Vus1]
        ;   F = F0, Vus = [A-1|Vus0]
        )
    ;   F = F0, Vus = Vus0
    ),
    uniques(Fs0, Vus, Fs).

nom_du_texte(Texte, nom(A, E, texte_de(Ns), P), nom(A, E, Nom, P)) :- !,
    bornes(passage_nom(Ns), D, F),
    (   D >= 0, L is F - D, sub_atom(Texte, D, L, _, Nom0) -> true
    ;   findall(Fo, member(t(_, _, Fo, _, _, _, _, _, _, _), Ns), Fos), atomic_list_concat(Fos, ' ', Nom0)
    ),
    sans_point_final(Nom0, Nom).
nom_du_texte(Texte, nom(A, E, relationnel(Ns), P), nom(A, E, Nom, P)) :- !,
    graphie_relationnelle(Texte, Ns, Nom).
nom_du_texte(_, F, F).

sans_point_final(N0, N) :- ( sub_atom(N0, B, 1, 0, '.'), B > 1 -> sub_atom(N0, 0, B, _, N) ; N = N0 ).

% jetons : t(S, I, Forme, Lemme, Cat, Traits, Tete, Rel, D, F), S le numéro de phrase
%
% Contrôle d'entrée : une analyse mal formée est refusée ici, au seul point par où passent toutes les analyses (interpreter/8), avant tout calcul.
% Deux défauts sont refusés, sous toute option, par une erreur au contexte clos (la ligne d'erreur ne dépend pas de l'exécution) :
%   - une analyse dont les têtes forment un cycle : la remontée des têtes revient sur un jeton déjà visité (une tête qui est le jeton lui-même, deux
%     jetons qui se désignent l'un l'autre…) : error(arbre_de_dependances_cyclique(S, I), context(interpretation:jetons/2, 'cycle de têtes')).
%     Sans ce contrôle, la remontée de l'ancrage v1 (portee_jeton/3) ou v2 (mondes.pl) pouvait boucler sans fin ou déborder la pile sur un cycle ;
%     beaucoup d'analyses cycliques terminaient pourtant (91 sur 150 aléatoires dans la revue de la PR 74), mais toutes sont désormais refusées ;
%     aucune analyse réelle observée n'en contient ;
%   - une phrase dont deux jetons ont le même identifiant : error(analyse_jetons_en_double(S, I), context(interpretation:jetons/2, 'identifiants en
%     double')). La tête d'un identifiant n'est plus définie (le contrôle des têtes et jeton/4 n'en retiendraient pas le même jeton) : un cycle pouvait
%     alors échapper au contrôle et la lecture boucler (contre-exemple « graveur » de la revue de la PR 74). Un CoNLL-U valide a des identifiants uniques.
% Ne sont PAS refusées : une analyse à plusieurs racines (plusieurs têtes 0 : une forêt) et une tête qui désigne un jeton absent de la phrase (la
% remontée s'arrête là ; ce n'est pas un cycle, et refuser changerait la sortie d'une analyse acyclique). Une analyse bien formée passe sans effet : les
% jetons et les faits sont ceux d'avant. Le coût du contrôle est linéaire (en n log n avec les assoc) en nombre de jetons de la phrase.
jetons(Phrases, Ts) :-
    forall(nth1(S, Phrases, phrase(Ms)), controler_tetes(S, Ms)),
    findall(t(S, I, Fo1, L, C, Tr, H, R, D, F),
            ( nth1(S, Phrases, phrase(Ms)), member(mot(I, Fo, L0, C, Tr, H, R, D, F), Ms),
              sans_point(Fo, C, Fo1), lemme(I, L0, Fo1, C, L) ),
            Ts).

% controler_tetes(+S, +Ms) : d'abord l'unicité des identifiants, puis l'acyclicité des têtes. Chaque jeton est marqué (Verifies) dès que sa remontée
% a abouti à une racine ou à une tête absente : une remontée s'arrête sur un jeton déjà marqué, donc chaque jeton est parcouru une seule fois
% (une chaîne de 2 000 jetons coûte le même ordre de travail qu'une étoile). Le premier cycle trouvé est celui que l'ancien contrôle trouvait (mêmes
% jetons de départ, dans l'ordre de la phrase) : S et I de l'erreur sont inchangés.
controler_tetes(S, Ms) :-
    foldl(tete_du_jeton(S), Ms, t, Tetes),
    foldl(verifier_jeton(S, Tetes), Ms, t, _).

tete_du_jeton(S, mot(I, _, _, _, _, H, _, _, _), A0, A) :-
    (   get_assoc(I, A0, _)
    ->  throw(error(analyse_jetons_en_double(S, I), context(interpretation:jetons/2, 'identifiants en double')))
    ;   put_assoc(I, A0, H, A)
    ).

verifier_jeton(S, Tetes, mot(I, _, _, _, _, _, _, _, _), V0, V) :-
    remonter_tetes(S, I, Tetes, V0, t, [], V).

% remonter_tetes(+S, +I, +Tetes, +Verifies0, +Chemin, +Parcourus, -Verifies) : le chemin en cours (assoc, pour tester l'appartenance) et la liste des
% jetons parcourus ; au bout (racine, tête absente, jeton déjà marqué), tous les jetons parcourus sont marqués
remonter_tetes(S, I, Tetes, V0, Chemin, Parcourus, V) :-
    (   get_assoc(I, V0, _)
    ->  marquer(Parcourus, V0, V)
    ;   get_assoc(I, Chemin, _)
    ->  throw(error(arbre_de_dependances_cyclique(S, I), context(interpretation:jetons/2, 'cycle de têtes')))
    ;   get_assoc(I, Tetes, H),
        put_assoc(I, Chemin, x, Chemin1),
        (   ( H == 0 ; \+ get_assoc(H, Tetes, _) )                % racine, ou tête hors de la phrase : la remontée s'arrête
        ->  marquer([I|Parcourus], V0, V)
        ;   remonter_tetes(S, H, Tetes, V0, Chemin1, [I|Parcourus], V)
        )
    ).

marquer(Is, V0, V) :- foldl(marquer_jeton, Is, V0, V).
marquer_jeton(I, A0, A) :- put_assoc(I, A0, x, A).

% le lemme en minuscules, sauf pour un nom propre (la forme écrite) ; un nom commun en tête de phrase et en capitale
% (« Portrait », « Allégorie » : la forme ordinaire d'un titre) prend sa forme en minuscules, l'analyseur le
% lemmatisant mal (« Portrait » → « Portre »)
lemme(_, _, Fo, 'PROPN', Fo) :- !.
lemme(1, _, Fo, 'NOUN', L) :- capitale(Fo), !, downcase_atom(Fo, L).
lemme(_, L0, _, _, L) :- downcase_atom(L0, L).

capitale(Fo) :- sub_atom(Fo, 0, 1, _, C), upcase_atom(C, C), downcase_atom(C, Cm), Cm \== C.

% un nom propre suivi de son point final pris dans le même jeton (« David. ») : le point est retiré
sans_point(Fo, 'PROPN', Fo1) :- atom_length(Fo, N), N > 2, sub_atom(Fo, B, 1, 0, '.'), \+ sub_atom(Fo, _, _, 1, '.'), !,
    sub_atom(Fo, 0, B, _, Fo1).
sans_point(Fo, _, Fo).

jeton(Ts, S, I, T) :- T = t(S, I, _, _, _, _, _, _, _, _), memberchk(T, Ts).
enfant(Ts, S, I, T) :- T = t(S, _, _, _, _, _, I, _, _, _), member(T, Ts).
enfant(Ts, S, I, Rel, T) :- T = t(S, _, _, _, _, _, I, Rel0, _, _), member(T, Ts), rel_de_base(Rel0, Rel).

rel_de_base(R0, R) :- ( sub_atom(R0, B, _, _, ':') -> sub_atom(R0, 0, B, _, R) ; R = R0 ).

trait(t(_, _, _, _, _, Tr, _, _, _, _), N, V) :- memberchk(N=V, Tr).

% --- Référents ------------------------------------------------------------------------------------------------------

nominal(t(_, _, _, _, C, _, _, _, _, _)) :- memberchk(C, ['NOUN', 'PROPN']).
propre(t(_, _, _, _, 'PROPN', _, _, _, _, _)).
est_titre(t(_, _, Fo, L, _, _, _, _, _, _)) :- ( downcase_atom(Fo, F), titre(F) -> true ; titre(L) ).

% un mot du nom : un nom propre, ou un mot en capitale (hors début de phrase) rattaché à un titre (« Saint Jérôme »,
% où l'analyseur fait parfois de « Jérôme » un adjectif)
% (pas une élision : « L’ », « S’ », « D’ », que l'analyseur range parfois en nom propre, ne sont pas des noms)
mot_du_nom(Ts, T) :- \+ est_titre(T), \+ elision(T), ( propre(T) -> true ; capitale_liee_a_un_titre(Ts, T) ).

elision(t(_, _, Fo, _, _, _, _, _, _, _)) :-
    atom_codes(Fo, Cs), include(code_alphabetique, Cs, Ls), length(Ls, N), N < 2.
code_alphabetique(C) :- code_type(C, alpha).

capitale_liee_a_un_titre(Ts, T) :-
    T = t(S, I, Fo, _, C, _, H, _, _, _), I > 1, memberchk(C, ['ADJ', 'NOUN', 'X']), capitale(Fo),
    (   jeton(Ts, S, H, P), est_titre(P) -> true ; enfant(Ts, S, I, P), est_titre(P) ).

% une grappe : un nom propre en plusieurs mots, avec ses titres (flat, compound ; un titre aussi par nmod, appos)
lien_de_grappe(R) :- memberchk(R, [flat, compound]).
% une grappe est d'un seul tenant : entre un membre et sa tête, il n'y a que des mots du nom, des titres ou des mots de
% liaison (« Saint John the Baptist », « Catherine de Sienne ») ; sinon « Saint Lucy, identified by …; Saint Agnes »
% ferait un seul nom de trois saintes
dans_grappe(Ts, T) :-                    % T dépend d'un autre membre de grappe
    (   dans_grappe_de_base(Ts, T) -> true
    ;   T = t(S, I, _, _, _, _, _, _, _, _), b_getval(interpretation_jonctions, Js), memberchk(S-I, Js)   % R-J
    ).

% la grappe sans le lexique : les liens de la grammaire et les titres
dans_grappe_de_base(Ts, T) :-
    ( mot_du_nom(Ts, T) ; est_titre(T) ),
    T = t(S, I, _, _, _, _, H, R, _, _), rel_de_base(R, RB),
    d_un_seul_tenant(Ts, S, I, H),
    jeton(Ts, S, H, P), ( mot_du_nom(Ts, P) ; est_titre(P) ),
    (   lien_de_grappe(RB) -> true
    ;   memberchk(RB, [nmod, appos, amod]), ( est_titre(T) ; est_titre(P) ) -> true
    ;   % « Catherine de Sienne », « Catherine of Siena », « Antoine de Padoue » : un nom propre complément d'un nom
        % propre par « de »/« of » fait partie du nom (sinon Catherine de Sienne devient Catherine d'Alexandrie)
        % — seulement pour un nom qui porte un titre de saint (« Crucifixion de Rubens », « Sacrifice d'Isaac » restent
        % deux référents)
        RB == nmod, propre(T), propre(P), titre_attache(Ts, P),
        enfant(Ts, S, I, case, C), C = t(_, _, _, LC, _, _, _, _, _, _), memberchk(LC, [de, of, 'd\''])
    ).

% --- R-J : noms joints par une particule, attestés par le lexique (lot 1 bis, D1c) -----------------------------------
%
% Un nom propre T, complément (nmod) d'un nom propre P par une particule (« Joseph of Arimathaea », « Joseph
% d'Arimathie »), que les règles ci-dessus ne joignent pas (pas de titre de saint sur P), est joint au nom de P si et
% seulement si la clé (normaliser_nom/2) de la forme de surface « nom de P, particule, [article,] nom de T » est dans le
% lexique des noms joints (noms_joints_index:nom_joint/1, construit avec la base depuis Iconclass : noms_joints.pl).
% La règle ne fait que joindre : aucun mot n'est ajouté au nom qui n'était déjà un mot du nom (P et T sont des noms
% propres ; la particule et l'article restent des mots de liaison).

% jonctions_du_lexique(+Ts, -Js) : les S-I des jetons T joints à leur tête par R-J. Les jetons candidats sont cherchés une
% fois, puis traités tête par tête, les têtes les moins profondes d'abord (la tête de la tête est alors déjà jugée) ;
% sans candidat, le lexique n'est pas consulté. Un seul niveau (docs/CAMPAGNE_B_D1C.md, § 7) : seuls les compléments
% directs de la tête sont examinés, et la plus longue clé qui commence à la tête l'emporte
jonctions_du_lexique(Ts, Js) :-
    findall((Prof-S-IP)-(P-T),
            ( member(T, Ts), candidat_a_joindre(Ts, P, T), P = t(S, IP, _, _, _, _, _, _, _, _), profondeur(Ts, P, Prof) ),
            Cands0),
    keysort(Cands0, Cands),                    % stable : les compléments d'une tête restent dans l'ordre du texte
    group_pairs_by_key(Cands, ParTete),
    foldl(joindre_a_la_tete(Ts), ParTete, [], Js).

% le nombre de têtes jusqu'à la racine (jetons/2 a refusé les cycles)
profondeur(Ts, t(S, _, _, _, _, _, H, _, _, _), N) :-
    (   jeton(Ts, S, H, P) -> profondeur(Ts, P, N0), N is N0 + 1 ; N = 0 ).

% P doit être la racine de sa grappe : ni membre par la grammaire, ni lui-même joint par R-J à sa tête. Parmi les formes
% « nom de P » suivi d'un, deux… compléments directs consécutifs (pris dans l'ordre du texte, d'un seul tenant), la plus
% longue qui est au lexique donne les compléments joints ; aucune : rien
joindre_a_la_tete(Ts, (_-S-IP)-PTs, Js0, Js) :-
    PTs = [P-_|_], pairs_values(PTs, Xs),
    (   ( dans_grappe_de_base(Ts, P) ; memberchk(S-IP, Js0) )
    ->  Js = Js0
    ;   noms_de_base(Ts, P, NsP),
        formes_attestees(Ts, Xs, NsP, [], Formes),
        (   last(Formes, Joints) -> append(Joints, Js0, Js) ; Js = Js0 )
    ).

% formes_attestees(+Ts, +Compléments, +NsP, +Joints, -Formes) : pour chaque complément d'un seul tenant avec ce qui
% précède, si la forme qui va jusqu'à lui est au lexique, les S-I des compléments qu'elle couvre (du plus court au plus
% long) ; la suite s'arrête au premier complément qui n'est pas d'un seul tenant
formes_attestees(_, [], _, _, []).
formes_attestees(Ts, [X|Xs], Ns0, Joints0, Formes) :-
    X = t(S, I, _, _, _, _, _, _, _, _),
    noms_de_base(Ts, X, NsX),
    (   d_un_seul_tenant_nomme(Ts, Ns0, NsX)
    ->  append(Ns0, NsX, Ns1), nom_ordonne(Ns1, Ns), Joints = [S-I|Joints0],
        (   forme_attestee(Ns) -> Formes = [Joints|Formes1] ; Formes = Formes1 ),
        formes_attestees(Ts, Xs, Ns, Joints, Formes1)
    ;   Formes = []
    ).

% un nom propre T complément (nmod) d'un nom propre P, après lui, avec une particule, et que la grammaire ne joint pas
candidat_a_joindre(Ts, P, T) :-
    T = t(S, I, _, _, _, _, H, R, _, _),
    rel_de_base(R, nmod), propre(T), mot_du_nom(Ts, T),
    H < I, jeton(Ts, S, H, P), propre(P), mot_du_nom(Ts, P),
    once(( enfant(Ts, S, I, case, C), C = t(_, _, _, LC, _, _, _, _, _, _), particule_de_nom_joint(LC) )),
    \+ dans_grappe_de_base(Ts, T).

% les mots du nom de la grappe de R, sans le lexique
noms_de_base(Ts, R, Ns) :-
    findall(X, sous_de_base(Ts, R, X), Ms0),
    nom_ordonne([R|Ms0], Ms),
    include(mot_du_nom(Ts), Ms, Ns).

% les membres de la grappe de R par la grammaire, de R vers ses dépendants
sous_de_base(Ts, t(S, I, _, _, _, _, _, _, _, _), X) :-
    enfant(Ts, S, I, C), dans_grappe_de_base(Ts, C),
    (   X = C ; sous_de_base(Ts, C, X) ).

% la suite est d'un seul tenant : entre le dernier mot de ce qui précède et le premier du nom du complément, la
% particule (complément de T) et au plus un article, rien d'autre (un titre compris)
d_un_seul_tenant_nomme(Ts, NsAvant, NsT) :-
    last(NsAvant, t(S, IDernier, _, _, _, _, _, _, _, _)),
    NsT = [t(S, IPremier, _, _, _, _, _, _, _, _)|_],
    IDernier < IPremier,
    Min is IDernier + 1, Max is IPremier - 1,
    findall(K, between(Min, Max, K), Ks),
    maplist(jeton(Ts, S), Ks, Entre),
    liaison_de_la_forme(Entre, NsT).

% la clé de la forme est celle du nom qui serait écrit (nom_du_texte/3 : la même graphie de surface)
forme_attestee(Ns) :-
    graphie_de_surface(Ns, Nom),
    normaliser_nom(Nom, Cle),
    nom_joint_atteste(Cle).

liaison_de_la_forme([C|Article], NsT) :-
    C = t(_, _, _, LC, _, _, H, R, _, _), rel_de_base(R, case), particule_de_nom_joint(LC),
    memberchk(t(_, H, _, _, _, _, _, _, _, _), NsT),
    (   Article == [] -> true ; Article = [D], article(D) ).

article(t(_, _, Fo, _, 'DET', _, _, R, _, _)) :-
    rel_de_base(R, det), downcase_atom(Fo, F),
    memberchk(F, [the, le, la, les, 'l\'', 'l’', a, an, un, une, der, den, die, het, del, della]).

% la graphie du texte, du premier au dernier mot du nom (sans point final, comme le nom écrit) ; sans positions
% (un analyseur sans TokenRange), il n'y a pas de graphie de surface : erreur, jamais une forme reconstituée
graphie_de_surface(Ns, Nom) :-
    bornes(passage_nom(Ns), D, F),
    (   D >= 0, F > D
    ->  b_getval(interpretation_texte, Texte), L is F - D, sub_atom(Texte, D, L, _, Nom0), sans_point_final(Nom0, Nom)
    ;   throw(error(existence_error(positions_des_jetons, Ns), context(interpretation:graphie_de_surface/2, 'jeton sans position : la graphie de surface est inconnue')))
    ).

% le lexique est un module de la base (charger_ressources, ou fourni par un test) : pas de repli, son absence arrête la lecture.
% Pour cette seule consultation, ’ vaut ' dans la forme du texte comme dans les clés du lexique (docs/CAMPAGNE_B_D1C.md,
% § 7) : la clé v1 n'est pas changée
nom_joint_atteste(Cle) :-
    (   predicate_property(noms_joints_index:nom_joint(_), defined) -> true
    ;   throw(error(existence_error(lexique_des_noms_joints, noms_joints_index),
                    context(interpretation:nom_joint_atteste/1, 'lexique des noms joints absent : charger la base (noms_joints_index.pl ; outils/base/reconstruire_chaine.pl)')))
    ),
    variante_d_apostrophe(Cle, Variante),
    noms_joints_index:nom_joint(Variante), !.

% les écritures de la clé, chaque apostrophe étant ' ou ’ (la clé sans apostrophe est la seule)
variante_d_apostrophe(Cle, Variante) :-
    atomic_list_concat(Parts0, '’', Cle), atomic_list_concat(Parts0, '\'', Droite),
    atomic_list_concat([P|Ps], '\'', Droite),
    foldl(avec_apostrophe, Ps, P, Variante).
avec_apostrophe(P, A0, A) :- ( Q = '\'' ; Q = '’' ), atomic_list_concat([A0, Q, P], A).

d_un_seul_tenant(Ts, S, I, H) :-
    Min is min(I, H) + 1, Max is max(I, H) - 1,
    forall(between(Min, Max, K),
           ( jeton(Ts, S, K, X),
             ( mot_du_nom(Ts, X) ; est_titre(X)
             ; X = t(_, _, _, _, C, _, _, R, _, _), memberchk(C, ['DET', 'ADP']), rel_de_base(R, RB), memberchk(RB, [det, case])
             ) )).

% un titre (« saint », « sainte ») rattaché directement au nom propre P, comme dépendant ou comme tête
titre_attache(Ts, P) :-
    P = t(S, IP, _, _, _, _, HP, _, _, _),
    (   enfant(Ts, S, IP, X), est_titre(X) -> true
    ;   HP > 0, jeton(Ts, S, HP, X), est_titre(X)
    ), !.

racine_de_grappe(Ts, T) :- ( mot_du_nom(Ts, T) ; est_titre(T) ), \+ dans_grappe(Ts, T).

membres(Ts, R, Ms) :-
    findall(X, ( member(X, Ts), sous(Ts, X, R) ), Ms0),
    nom_ordonne([R|Ms0], Ms).

sous(Ts, X, R) :-
    dans_grappe(Ts, X), X = t(S, _, _, _, _, _, H, _, _, _), R = t(S, I, _, _, _, _, _, _, _, _),
    (   H == I -> true ; jeton(Ts, S, H, P), sous(Ts, P, R) ).

entites(Ts, Ents) :-
    findall(E, entite_de(Ts, E), Ents).

% ent(E, Tete, MotsDuNom, JetonTete, Membres)
entite_de(Ts, ent(E, Tete, Noms, TT, Ms)) :-
    member(T, Ts), racine_de_grappe(Ts, T),
    membres(Ts, T, Ms),
    include(mot_du_nom(Ts), Ms, Noms),
    (   Noms == [], \+ nominal(T) -> fail ; true ),
    TT = T,
    (   include(est_titre, Ms, [Ti|_]) -> Ti = t(_, _, _, LT0, _, _, _, _, _, _), downcase_atom(LT0, Tete)
    ;   Noms \== [] -> Tete = nom_propre
    ;   T = t(_, _, _, Tete, _, _, _, _, _, _)
    ),
    T = t(S, I, _, _, _, _, _, _, _, _),
    atomic_list_concat([e, S, I], '_', E).
entite_de(Ts, ent(E, L, [], T, [T])) :-
    member(T, Ts), nominal(T), \+ mot_du_nom(Ts, T), \+ est_titre(T), \+ propriete_en_ing(T),
    \+ nom_de_cadre_ou_de_locution(Ts, T),
    T = t(_, _, Fo, _, _, _, _, _, _, _), downcase_atom(Fo, Fm), \+ negation_adj(Fm),
    T = t(S, I, _, L, _, _, _, _, _, _),
    atomic_list_concat([e, S, I], '_', E).

% un nom qui ne désigne pas un référent (REFONTE F1) : le cadre spatial lui-même (« au premier plan », « at lower
% right » : le plan, la droite ne sont pas représentés), ou un nom commun au singulier sans déterminant dans un groupe
% prépositionnel figé (« en pied », « en bas », « at rest », « in profile », « by hand »)
% (prototype de la refonte, actif avec OEDIPAMAAS_REFONTE=1 ; défaut connu : le partitif nié « pas d'épée » est pris
% pour une locution)
nom_de_cadre_ou_de_locution(Ts, T) :-
    refonte_active,
    T = t(S, I, _, L, 'NOUN', _, _, _, _, _),
    (   cadre_spatial(L) -> true
    ;   enfant(Ts, S, I, case, _), \+ enfant(Ts, S, I, det, _), \+ enfant(Ts, S, I, 'nmod:poss', _),
        \+ trait(T, 'Number', 'Plur'), \+ enfant(Ts, S, I, amod, _), \+ enfant(Ts, S, I, nmod, _)
    ), !.

% « a kneeling saint » : un nom composé en -ing devant un nom est une propriété (l'analyseur en fait un nom)
propriete_en_ing(t(_, _, Fo, _, 'NOUN', _, _, compound, _, _)) :- sub_atom(Fo, _, 3, 0, ing).

nom_ordonne(Toks, Tries) :-
    findall(I-T, ( member(T, Toks), T = t(_, I, _, _, _, _, _, _, _, _) ), P), keysort(P, P1), pairs_values(P1, Tries).

% l'entité d'un jeton (un membre de sa grappe, ou le nom lui-même)
entite_du_jeton(_, Ents, T, E) :-
    member(ent(E, _, _, _, Ms), Ents), memberchk(T, Ms), !.

% un pronom relatif (« qui », « who », « which ») : l'entité que la relative complète
referent(Ts, Ents, T, E) :-
    (   entite_du_jeton(Ts, Ents, T, E) -> true
    ;   T = t(S, _, _, _, 'PRON', _, H, _, _, _), trait(T, 'PronType', 'Rel'),
        jeton(Ts, S, H, V), V = t(_, _, _, _, _, _, HN, RV, _, _), rel_de_base(RV, acl),
        jeton(Ts, S, HN, N), entite_du_jeton(Ts, Ents, N, E)
    ).

% --- R-P3 : les noms relationnels (docs/CAMPAGNE_B_RP.md, § 7) ------------------------------------------------------
%
% Une suite de mots contigus d'une phrase dont la clé (la graphie de surface, apostrophe droite) est un nom relationnel du
% lexique (noms_joints_index:nom_relationnel/1 : « NOAH'S SONS », « SONS OF NOAH », « FEMME DE DION ») donne au référent du
% mot qui est la tête de la relation (« sons », « femme » : nom commun ou nom propre) ce nom de plus. La jonction se fait
% sur les mots, quelle que soit l'analyse en dépendances (le génitif « 's » ou « ' », les deux après un « s » ; « d' » lu
% en flat:name). Elle n'ôte
% rien : le possesseur reste un référent nommé (« Noah » reste Noé), les autres faits sont ceux d'avant. La désignation
% reste une hypothèse du noyau (D1c § 10). Seulement avec l'option noms_relationnels(true) (le chemin du noyau).
%
% Le lexique est celui de la base, que la commande exige (oedipamaas:exiger_noms_joints/1) ; un lexique fourni par un test,
% sans nom_relationnel/1, n'a pas de nom relationnel. Une suite qui est une clé mais sans position de jeton est une
% erreur, comme pour R-J (graphie_de_surface/2). Une tête que la lecture ne range pas parmi les référents ne reçoit rien.
% Un nom joint ne coupe pas un nom propre plus long du texte (§ 7.2, I-P6 : possesseur_complet/3).
% Le nom d'un groupe ne va ni à un membre ni à une partie (§ 7.5, I-P7 : une_partie_du_groupe/3).
noms_relationnels_du_texte(Ts, Ents, Fs) :-
    (   option_de_lecture(noms_relationnels(true)),
        predicate_property(noms_joints_index:nom_relationnel(_), defined)
    ->  findall(P-D-N, ( noms_joints_index:nom_relationnel(K), mots_extremes(K, P, D, N) ), Bords0),
        sort(Bords0, Bords),
        findall(F, nom_relationnel_du_texte(Ts, Ents, Bords, F), Fs0),
        sort(Fs0, Fs)
    ;   Fs = []
    ).

% le premier et le dernier mot d'une clé, et le nombre maximal de jetons de la suite (un mot peut en donner deux :
% « Noah 's », « du » = de le)
mots_extremes(K, Premier, Dernier, Max) :-
    atomic_list_concat(Ws, ' ', K), Ws = [Premier|_], last(Ws, Dernier), length(Ws, L), Max is 2 * L.

nom_relationnel_du_texte(Ts, Ents, Bords, nom(A, E, relationnel(Ns), passage_nom(Ns))) :-
    append(_, [T1|Suite], Ts),
    forme_de_jeton(T1, F1),
    member(Premier-Dernier-Max, Bords), sub_atom(Premier, 0, _, _, F1),   % « NOAH » commence « NOAH'S »
    suite_de_la_phrase(T1, Suite, Max, Ns),
    last(Ns, Tn), forme_de_jeton(Tn, Fn), sub_atom(Dernier, _, _, 0, Fn),  % « ORION » finit « D'ORION »
    b_getval(interpretation_texte, Texte),
    graphie_relationnelle(Texte, Ns, Nom), normaliser_nom(Nom, K),
    once(noms_joints_index:nom_relationnel(K)),
    once(tete_de_forme(K, Tete, Sens)),
    possesseur_complet(Ts, Ns, Sens),
    jeton_de_tete(Ns, Tete, Sens, H),
    once(entite_du_jeton(Ts, Ents, H, E)),
    \+ deja_nomme(Texte, Ents, E, K),
    \+ une_partie_du_groupe(Ts, K, H),
    atom_concat(n_, E, A).

% les suites Ns de la même phrase qui commencent à T1, de Max jetons au plus
suite_de_la_phrase(T1, Suite, Max, [T1|Ms]) :-
    T1 = t(S, _, _, _, _, _, _, _, _, _), Reste is Max - 1,
    prefixe_de_phrase(S, Suite, Reste, Ms).
prefixe_de_phrase(_, _, _, []).
prefixe_de_phrase(S, [T|Ts], N, [T|Ms]) :-
    N > 0, T = t(S, _, _, _, _, _, _, _, _, _), N1 is N - 1, prefixe_de_phrase(S, Ts, N1, Ms).

forme_de_jeton(t(_, _, Fo, _, _, _, _, _, _, _), F) :-
    normaliser_nom(Fo, F0), apostrophe_droite(F0, F), F \== ''.

apostrophe_droite(A0, A) :- atomic_list_concat(Ps, '’', A0), atomic_list_concat(Ps, '\'', A).

% la graphie du texte de la suite, avec l'apostrophe droite des clés du lexique et des listes (la clé v1 n'est pas changée)
graphie_relationnelle(_, Ns, Nom) :-
    graphie_de_surface(Ns, Nom0), apostrophe_droite(Nom0, Nom1),
    graphie_du_genitif(Nom1, Nom).

% le génitif d'un nom en « s » s'écrit « ' » ou « 's » (« Proetus' », « Proetus's ») : la graphie retenue est celle qui
% est une clé du lexique ; si aucune ne l'est, celle du texte
graphie_du_genitif(Nom, Nom) :- est_nom_relationnel(Nom), !.
graphie_du_genitif(Nom0, Nom) :-
    atomic_list_concat(Ws0, ' ', Nom0), append(A, [W0|B], Ws0), autre_genitif(W0, W),
    append(A, [W|B], Ws), atomic_list_concat(Ws, ' ', Nom), est_nom_relationnel(Nom), !.
graphie_du_genitif(Nom, Nom).

est_nom_relationnel(Nom) :- normaliser_nom(Nom, K), once(noms_joints_index:nom_relationnel(K)).

autre_genitif(W0, W) :-
    downcase_atom(W0, M),
    (   atom_concat(_, 's\'s', M) -> sub_atom(W0, 0, _, 1, W)
    ;   atom_concat(_, 's\'', M) -> atom_concat(W0, s, W)
    ).

% le jeton de la tête de la relation : le dernier qui a cette forme pour un génitif, le premier sinon
jeton_de_tete(Ns, Tete, Sens, H) :-
    findall(T, ( member(T, Ns), forme_de_jeton(T, Tete) ), Hs),
    (   Sens == genitif -> last(Hs, H) ; Hs = [H|_] ).

% § 7.2 (I-P6) : un nom propre du texte se lit en entier. La suite Ns n'est jointe que si le possesseur, tel qu'il est
% écrit dans la forme (les jetons Xs), est un nom complet. La fin du nom se juge par les mots (§§ 7.3 et 7.4), section
% « Où finit le nom » ci-dessous. La ponctuation est un jeton : un nom qu'elle sépare n'est pas contigu ; la phrase de l'analyseur
% borne le nom.
possesseur_complet(Ts, Ns, Sens) :-
    jetons_du_possesseur(Sens, Ns, Xs),
    \+ nom_poursuivi_apres(Ts, Ns, Sens, Xs),
    \+ nom_poursuivi_avant(Ts, Sens, Xs).

% Les jetons du possesseur, lus aux positions dans la graphie de la suite, quel que soit le découpage de l'analyseur
% (« Noah » « 's », ou « Noah's » d'un seul jeton avec le modèle français ; « d' » seul ou collé à « Orion ») :
% « R OF X », ce qui suit le dernier lien ; « X'S R », ce qui précède la marque du génitif, depuis la dernière virgule
% (« SWIFT, GULLIVER'S TRAVELS » : Gulliver). Une suite sans la marque de sa construction est une erreur.
jetons_du_possesseur(Sens, Ns, Xs) :-
    graphie_de_surface(Ns, Nom0), apostrophe_droite(Nom0, Nom1), downcase_atom(Nom1, Nom2),
    atom_chars(Nom2, Cs0), maplist(espace_unifie, Cs0, Cs), atom_chars(G, Cs),
    (   bornes_du_possesseur(Sens, G, A0, B0) -> true
    ;   throw(error(existence_error(marque_de_la_forme, Sens-G), context(interpretation:jetons_du_possesseur/3, _)))
    ),
    Ns = [t(_, _, _, _, _, _, _, _, D0, _)|_], A is D0 + A0, B is D0 + B0,
    include(chevauche(A, B), Ns, Xs),
    (   Xs \== [] -> true
    ;   throw(error(existence_error(jetons_du_possesseur, Sens-G), context(interpretation:jetons_du_possesseur/3, _)))
    ).
espace_unifie(C, E) :- ( char_type(C, space) -> E = ' ' ; E = C ).
chevauche(A, B, t(_, _, _, _, _, _, _, _, D, F)) :- F > A, D < B.
bornes_du_possesseur(genitif, G, A, B) :-
    findall(P, ( member(M, ['\'s ', '\' ']), sub_atom(G, P, _, _, M) ), Ps), max_list(Ps, B),
    findall(V, ( sub_atom(G, P0, 1, _, ','), P0 < B, V is P0 + 1 ), Vs), max_list([0|Vs], A).
bornes_du_possesseur(lien, G, A, B) :-
    findall(E, ( member(L, [' of ', ' de ', ' du ', ' des ', ' d\'']), sub_atom(G, P, N, _, L), E is P + N ), Es),
    max_list(Es, A), atom_length(G, B).

% --- Où finit le nom (§§ 7.3 et 7.4) --------------------------------------------------------------------------------
%
% Deux critères, selon le côté du mot voisin.
%   - Du côté de X (§ 7.4 : mot_du_cote_de_x/2) : après la suite « R OF X » (elle finit par X), ou avant X pour « X'S R ».
%     Un mot à majuscule initiale, de classe ouverte, hors titre, prolonge le nom ; hors tête de phrase, même s'il est un
%     nom commun de WordNet (« Orion Smith », « Maroc City ») ; en tête de phrase, la majuscule ne dit rien et le critère
%     du § 6 reste (« King Dion's wife », « Young Noah's sons »).
%   - De l'autre côté (§ 7.3 : mot_de_nom_propre/1, le critère du § 6) : après la suite « X'S R » (elle finit par R), le
%     mot suivant ne compte que s'il est aussi relié à X par flat ou compound (le « nom propre contigu » ne compte que du
%     côté de X : « Noah's sons Shem » est une apposition).
% Après « R OF X », le nom continue aussi par une particule de nom joint suivie d'un mot du côté de X, avec au plus un
% article entre eux, comme dans R-J (« de Champaigne »).
nom_poursuivi_apres(Ts, Ns, Sens, Xs) :-
    last(Ns, t(S, I, _, _, _, _, _, _, _, _)), J is I + 1, jeton(Ts, S, J, N),
    (   Sens == lien
    ->  ( mot_du_cote_de_x(Ts, N) -> true ; particule_puis_nom(Ts, N) )
    ;   mot_de_nom_propre(N), lie_au_nom(N, Xs)
    ).
nom_poursuivi_avant(Ts, genitif, Xs) :-
    Xs = [t(S, I, _, _, _, _, _, _, _, _)|_], J is I - 1, jeton(Ts, S, J, P),
    mot_du_cote_de_x(Ts, P).

% § 7.4 : le mot T, voisin de X, est employé comme nom propre. La marque du génitif n'est pas une partie du mot.
mot_du_cote_de_x(Ts, T) :-
    mot_sans_genitif(T, F),
    mot_a_majuscule(F),
    \+ est_titre(T),
    (   en_tete_de_phrase(Ts, T) -> mot_propre(F) ; true ).

% aucun mot (jeton qui porte une lettre ou un chiffre : un guillemet n'en est pas un) avant T dans sa phrase
en_tete_de_phrase(Ts, t(S, I, _, _, _, _, _, _, _, _)) :-
    \+ ( member(t(S, K, Fo, _, _, _, _, _, _, _), Ts), K < I, porte_un_mot(Fo) ).
porte_un_mot(Fo) :- atom_codes(Fo, Cs), member(C, Cs), code_type(C, alnum), !.

% un mot à majuscule initiale de classe ouverte : ni titre, ni mot d'une classe fermée. Le mot écrit sans majuscule n'est
% pas reconnu (limite déclarée du § 7.3 : « noah webster »).
mot_a_majuscule(F) :-
    noms_relationnels:alphabetique(F), capitale(F),
    \+ noms_relationnels:titre(F), \+ mot_clos(F).
% un mot de nom propre au sens du § 6, comme le possesseur d'une forme (noms_relationnels:relationnel/4) : le précédent,
% qui n'est pas un nom commun de WordNet (un nom d'individu d'Iconclass, « John », n'est pas un nom commun). Demande
% WordNet et la morphologie indexée (leur absence lève une erreur).
mot_de_nom_propre(T) :-
    mot_sans_genitif(T, F),
    mot_propre(F),
    \+ est_titre(T).
mot_propre(F) :-
    mot_a_majuscule(F),
    \+ noms_relationnels:nom_commun(F, noms_joints:cle_d_individu_du_code).
% un mot d'une classe fermée, ou une élision seule (« d' ») ; un mot à apostrophe intérieure (« O'Brien ») est lu entier :
% noms_relationnels:mot_ferme/1 n'en lirait que le début
mot_clos(F) :-
    (   sub_atom(F, B, 1, A, '\''), B > 0, A > 0
    ->  downcase_atom(F, W), ( sujets:ferme(en, W) ; sujets:ferme(fr, W) )
    ;   noms_relationnels:mot_ferme(F)
    ), !.
% la forme du jeton, apostrophe droite, sans la marque du génitif (« Smith's », que le modèle français ne sépare pas)
mot_sans_genitif(t(_, _, Fo, _, _, _, _, _, _, _), F) :-
    apostrophe_droite(Fo, F0),
    (   member(M, ['\'s', '\'S']), atom_concat(F1, M, F0), F1 \== '' -> F = F1 ; F = F0 ).

% C est une particule de nom joint suivie d'un mot à majuscule du côté de X (jamais en tête de phrase : § 7.4) ; « d' »
% peut être collé au nom (« d'Orléans »)
particule_puis_nom(Ts, C) :-
    C = t(S, I, Fo, _, _, _, _, _, _, _), apostrophe_droite(Fo, F0),
    (   downcase_atom(F0, F), particule_de_nom_joint(F)
    ->  J is I + 1, jeton(Ts, S, J, A),
        (   article(A) -> K is J + 1, jeton(Ts, S, K, N) ; N = A ),
        mot_du_cote_de_x(Ts, N)
    ;   sub_atom(F0, 0, 2, _, P), downcase_atom(P, E), particule_de_nom_joint(E), atom_concat(_, '\'', E),    % élidée
        sub_atom(F0, 2, _, 0, Nom), Nom \== '',
        mot_a_majuscule(Nom)
    ).

% W fait partie du même nom qu'un jeton de X : l'un dépend de l'autre par flat ou compound, ou les deux sont des parties
% flat d'un même nom (« Lucius Cassius Dion » : Cassius et Dion dépendent de Lucius)
lie_au_nom(W, Xs) :- member(X, Xs), meme_nom(W, X), !.
meme_nom(t(S, I1, _, _, _, _, H1, R1, _, _), t(S, I2, _, _, _, _, H2, R2, _, _)) :-
    rel_de_base(R1, B1), rel_de_base(R2, B2),
    (   H1 == I2, lien_de_grappe(B1) -> true
    ;   H2 == I1, lien_de_grappe(B2) -> true
    ;   H1 == H2, B1 == flat, B2 == flat
    ).

% --- Le nombre de la tête et le partitif (§ 7.5) ----------------------------------------------------------------------
%
% Un nom pluriel dénote un groupe : la forme qui ne vient que de notations au pluriel n'est pas jointe quand la tête du
% texte est prise dans un partitif (celui de P-5, tete_partitive/2 : il l'emporte sur un pluriel) ou est au singulier.
une_partie_du_groupe(Ts, K, H) :-
    nom_au_seul_pluriel(K),
    (   tete_partitive(Ts, H) -> true
    ;   nombre_dans_le_texte(Ts, H, singulier)
    ).

% La clé a le seul fait pluriel (le lexique : un fait par nombre attesté ; un nom au singulier ou indécidable parmi ses
% sources la soustrait à la règle). La commande refuse un lexique de base sans nombre_relationnel/2
% (oedipamaas:charger_noms_joints/1) ; un lexique posé en mémoire par un test, sans ce prédicat, n'atteste aucun nombre :
% aucune de ses clés n'est au pluriel.
nom_au_seul_pluriel(K) :-
    predicate_property(noms_joints_index:nombre_relationnel(_, _), defined),
    once(noms_joints_index:nombre_relationnel(K, pluriel)),
    \+ ( noms_joints_index:nombre_relationnel(K, N), N \== pluriel ).

% le nombre de la tête H, par le premier indice qui décide : 1 et 2, nombre_du_contexte/3 ; 3 et 4, pour une graphie qui
% distingue les nombres, nombre_de_la_forme/2. Sinon indécidable : échec
nombre_dans_le_texte(Ts, H, N) :-
    (   nombre_du_contexte(Ts, H, N0) -> N = N0
    ;   nombre_hors_apposition(Ts, H, N)
    ).
% les indices 1 et 2, que la jonction lit d'abord et que nombre_grammatical/2 oppose à la valeur qu'il expose : un
% déterminant qui porte un nombre ; sans lui et pour une graphie la même aux deux nombres, l'apposition, et elle seule
% (l'analyseur ne ferait que deviner : son trait Number ne décide pas)
nombre_du_contexte(Ts, H, N) :-
    (   nombre_du_determinant(Ts, H, N0) -> N = N0
    ;   graphie_invariable(H), nombre_par_l_apposition(Ts, H, N)
    ).
% les indices 1, 3 et 4, ceux aussi du nom commun auquel la tête est apposée : jamais l'apposition (la récursion est bornée)
nombre_hors_apposition(Ts, T, N) :-
    (   nombre_du_determinant(Ts, T, N0) -> N = N0
    ;   \+ graphie_invariable(T), nombre_de_la_forme(T, N)
    ).
% la forme écrite quand elle décide (indice 3), quel que soit le trait ; sinon le trait Number (indice 4). Le même code pour
% la jonction et pour nombre_grammatical/2, que la branche relationnelle lit aussi pour une graphie invariable (le trait)
nombre_de_la_forme(T, N) :-
    (   pluriel_par_la_forme(T) -> N0 = pluriel
    ;   trait(T, 'Number', V), nombre_du_trait(V, N0)
    ),
    N = N0.
% indice 3, en anglais seulement, la langue dont le noyau a la morphologie (rien en français ne la demande) : la forme
% écrite diffère, casse ignorée, d'un nom dont elle est le pluriel (« Daughters », « SONS », lus noms propres, sont leur
% propre lemme pour l'analyseur). C'est le prédicat qui donne le nombre de la notation (« princess », « glass » ne sont pas
% des pluriels). La morphologie est exigée chargée et indexée, WordNet avec elle : leur absence lève une erreur
pluriel_par_la_forme(t(_, _, Fo, _, _, _, _, _, _, _)) :-
    b_getval(interpretation_langue, en),
    noms_relationnels:nombre_de_la_tete(Fo, pluriel).
nombre_du_trait('Sing', singulier).
nombre_du_trait('Plur', pluriel).

% les déterminants de la tête qui portent un nombre, et le même (des déterminants en désaccord ne décident pas)
nombre_du_determinant(Ts, t(S, I, _, _, _, _, _, _, _, _), N) :-
    findall(N0, ( enfant(Ts, S, I, det, D), trait(D, 'Number', V), nombre_du_trait(V, N0) ), Ns0),
    sort(Ns0, [N]).

% « fils » : la forme écrite est le lemme que l'analyseur donne (le singulier), finit comme un invariable de la langue et
% ce lemme est un nom connu de WOLF (un synset nominal ; WOLF absent : erreur). « Martyrs » ou « Poèmes » lus noms propres
% ont leur forme pour lemme, qui n'est pas un nom connu. Le lemme de l'analyseur, et non celui du jeton : jetons/2 remplace
% celui d'un nom propre, ou d'un nom commun à majuscule en tête de phrase, par la forme écrite (« Filles » y deviendrait un
% invariable). La forme du jeton peut avoir perdu un point final (sans_point/3) : c'est elle qui est comparée
graphie_invariable(t(S, I, Fo, _, _, _, _, _, _, _)) :-
    b_getval(interpretation_langue, Langue),
    b_getval(interpretation_phrases, Phrases),
    nth1(S, Phrases, phrase(Ms)),
    memberchk(mot(I, _, Lemme, _, _, _, _, _, _), Ms),
    downcase_atom(Fo, F), downcase_atom(Lemme, F),
    ressources_designation:finale_invariable(Langue, Fin), atom_concat(_, Fin, F), !,
    once(synset_du_mot(Langue, F, _)).

% l'apposition de la tête à un nom propre (« Sem, fils de Noé ») : non coordonné, un singulier ; à des noms propres
% coordonnés (« Sem et Cham, fils de Noé »), un pluriel. Sans nom propre, à un nom commun de personne (« Un jeune homme,
% fils de Noé » ; le nom de personne de P-6, ni « détail » ni « Dessin »), dont le nombre se lit par les indices 1, 3 et 4 ;
% indécidable, aucune décision. Un nom propre coordonné à autre chose qu'un nom propre, ou un nom commun coordonné, ne
% décide pas
nombre_par_l_apposition(Ts, H, N) :-
    (   once(nom_appose(Ts, H, 'PROPN', P))
    ->  coordonnes_du_nom(Ts, H, P, Cs),
        (   Cs == [] -> N = singulier
        ;   member(C, Cs), propre(C) -> N = pluriel
        )
    ;   once(( nom_appose(Ts, H, 'NOUN', P), nom_de_personne(P) )),
        coordonnes_du_nom(Ts, H, P, []),
        nombre_hors_apposition(Ts, P, N)
    ).
% P, le nom de la catégorie Cat (PROPN ou NOUN) que la tête complète en apposition, ou qui la complète ; un deux-points
% entre les deux (« Dessin : fils de Noé ») : ce n'est pas une apposition
nom_appose(Ts, t(S, I, _, _, _, _, G, R, _, _), Cat, P) :-
    (   rel_de_base(R, appos), jeton(Ts, S, G, P)
    ;   enfant(Ts, S, I, appos, P)
    ),
    P = t(_, IP, _, _, Cat, _, _, _, _, _),
    \+ deux_points_entre(Ts, S, I, IP).
deux_points_entre(Ts, S, I, J) :-
    Debut is min(I, J), Fin is max(I, J),
    member(t(S, K, ':', _, _, _, _, _, _, _), Ts), K > Debut, K < Fin, !.
% les termes coordonnés à P, du même côté de la tête que lui (« Sem, fils de Noé, et sa femme » : Sem n'est pas
% coordonné avant son apposition)
coordonnes_du_nom(Ts, t(_, IH, _, _, _, _, _, _, _, _), P, Cs) :-
    P = t(S, IP, _, _, _, _, G, R, _, _),
    (   rel_de_base(R, conj), jeton(Ts, S, G, Premier) -> true ; Premier = P ),
    Premier = t(S, IPremier, _, _, _, _, _, _, _, _),
    findall(C,
            ( ( C = Premier ; enfant(Ts, S, IPremier, conj, C) ),
              C = t(_, IC, _, _, _, _, _, _, _, _), IC =\= IP,
              ( IC < IH, IP < IH -> true ; IC > IH, IP > IH ) ),
            Cs).

% le référent porte déjà ce nom (R-J, ou une grappe de la grammaire)
deja_nomme(Texte, Ents, E, K) :-
    member(ent(E, _, Ns, _, _), Ents), Ns \== [],
    nom_du_texte(Texte, nom(_, _, texte_de(Ns), _), nom(_, _, Nom, _)),
    normaliser_nom(Nom, K0), apostrophe_droite(K0, K), !.

% --- La désignation relationnelle : les traits de la tête et du relatum (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md) ------
%
% Des faits EN PLUS, seulement avec l'option designation_relationnelle(true) (le chemin du noyau), sur les entités que le lecteur
% met en relation par un complément de nom (relation/5). E1 est la tête (celle qui porte le complément), E2 le complément :
%     nombre_grammatical(E1, singulier|pluriel)   le nombre de la tête (P-5) : celui de sa forme écrite quand elle décide (en
%                                                 anglais), sinon le trait Number (§ 7.5 de R-P, indices 3 et 4) ; aucun des
%                                                 deux, ou une valeur que le déterminant ou l'apposition de la tête contredit
%                                                 (indices 1 et 2) : aucun fait (nombre inconnu)
%     determination(E1, defini|genitif)           un déterminant défini, ou un génitif possesseur (« Noah's sons »)
%     quantification(E1, numeral|partitif)        un numéral (nummod) sur la tête, ou la tête complément (of, de, d') d'un
%                                                 numéral, pronom, déterminant, adjectif ou adverbe (« two of », « some of »)
%     modifieur_non_subsectif(E1)                 adoptif, ancien, faux, « ex- »… (D-R6 ; ressources_designation)
%     coordonne(E2)                               le relatum est coordonné (« of Noah and Lot », « of Noah or Lot » ; P-7)
%     tete_personne(E)                            E, la tête ou l'un de ses coréférents, est un nom de personne (P-6 : « the
%                                                 wife of Noah's son » ; « study » n'en est pas) : en anglais, le premier sens
%                                                 nominal du lemme descend de person.n.01 par les seules hyperonymies
%                                                 (§ 11 ; en français, au moins un des synsets nominaux de premier rang, § 12)
%     nom_incomplet(A)                            le nom du relatum (A, son assertion de nom) ne se lit pas en entier :
%                                                 il continue (« Dion of Syracuse », « Filippe de Champaigne », « Orion
%                                                 Smith », « Rose Noah » ; §§ 7.2 à 7.4 de R-P, D-R7), un titre de
%                                                 personne excepté avant lui
% et, pour un nom propre écrit avec un titre de personne au sens de WordNet (D-R7 : « King Dion », « Prophet Noah ») :
%     nom_sans_titre(A, Nom)                      le nom sans le titre, que la seule branche relationnelle lit (A, l'assertion
%                                                 de nom) ; l'assertion nom/4 n'est pas changée.
traits_de_la_designation(Ts, Ents, Fs, Ts1) :-
    (   option_de_lecture(designation_relationnelle(true))
    ->  findall(F, trait_de_designation(Ts, Ents, Fs, F), F0), sort(F0, Ts1)
    ;   Ts1 = []
    ).

trait_de_designation(Ts, Ents, Fs, F) :-
    member(relation(_, E1, _, _, _), Fs),
    memberchk(ent(E1, _, _, T, _), Ents),
    trait_de_la_tete(Ts, T, E1, F).
trait_de_designation(Ts, Ents, Fs, coordonne(E2)) :-
    member(relation(_, _, _, E2, _), Fs),
    memberchk(ent(E2, _, _, T, _), Ents),
    once(coordonnee(Ts, T)).
trait_de_designation(Ts, Ents, Fs, nom_incomplet(A)) :-
    member(relation(_, _, _, E2, _), Fs),
    memberchk(ent(E2, _, Ns, _, _), Ents), Ns \== [],
    once(nom_prolonge(Ts, Ns)),
    atom_concat(n_, E2, A).
trait_de_designation(_, Ents, Fs, tete_personne(E)) :-
    member(relation(_, E1, _, _, _), Fs),
    coref_atteint(Fs, [E1], Es), member(E, Es),             % la tête gouvernante se lit aussi sur ses coréférents (§ 10)
    memberchk(ent(E, _, _, T, _), Ents),
    once(nom_de_personne(T)).
% au plus un nom_sans_titre par assertion de nom (§ 14 ; docs/ASSERTIONS.md) : une entité, sa première lecture
trait_de_designation(_, Ents, _, nom_sans_titre(A, Nom)) :-
    findall(E-Ns, ( member(ent(E, _, Ns, _, _), Ents), Ns = [_, _|_] ), Noms0), sort(1, @<, Noms0, Noms),
    member(E-Ns, Noms),
    once(( sans_titre_de_personne(Ns, Reste), Reste \== Ns,
           b_getval(interpretation_texte, Texte),
           nom_du_texte(Texte, nom(_, _, texte_de(Reste), passage_nom(Reste)), nom(_, _, Nom, _)) )),
    atom_concat(n_, E, A).

trait_de_la_tete(Ts, T, E, nombre_grammatical(E, N)) :-
    nombre_de_la_forme(T, N),
    % § 7.5 : la même lecture que la jonction ; une valeur que le déterminant ou l'apposition contredit n'est pas exposée
    \+ ( nombre_du_contexte(Ts, T, D), D \== N ).
trait_de_la_tete(Ts, T, E, determination(E, defini)) :-
    T = t(S, I, _, _, _, _, _, _, _, _),
    once(( enfant(Ts, S, I, det, D), trait(D, 'Definite', 'Def') )).
trait_de_la_tete(Ts, T, E, determination(E, genitif)) :-
    T = t(S, I, _, _, _, _, _, _, _, _),
    once(( enfant(Ts, S, I, D), D = t(_, ID, _, _, C, _, _, 'nmod:poss', _, _), memberchk(C, ['NOUN', 'PROPN']),
           enfant(Ts, S, ID, case, _) )).
trait_de_la_tete(Ts, T, E, quantification(E, numeral)) :-
    T = t(S, I, _, _, _, _, _, _, _, _),
    once(enfant(Ts, S, I, nummod, _)).
trait_de_la_tete(Ts, T, E, quantification(E, partitif)) :-
    tete_partitive(Ts, T).
trait_de_la_tete(Ts, T, E, modifieur_non_subsectif(E)) :-
    once(modifie_non_subsectif(Ts, T)).

% LE partitif (P-5 ; § 7.5 de R-P : le même pour la branche et pour la jonction) : la tête est complément (of, de, d')
% d'un numéral, pronom, déterminant, adjectif ou adverbe (« two of », « l'un des »)
tete_partitive(Ts, t(S, I, _, _, _, _, H, R, _, _)) :-
    rel_de_base(R, nmod),
    once(( enfant(Ts, S, I, case, C), C = t(_, _, _, LC, _, _, _, _, _, _), ressources_designation:marque_partitive(_, LC) )),
    once(( jeton(Ts, S, H, G), G = t(_, _, _, _, CG, _, _, _, _, _), memberchk(CG, ['NUM', 'PRON', 'DET', 'ADJ', 'ADV']) )).

modifie_non_subsectif(Ts, t(S, I, Fo, L, _, _, _, _, _, _)) :-
    b_getval(interpretation_langue, Langue),
    (   member(N, [Fo, L]), ressources_designation:mot_non_subsectif(nom, Langue, N)       % « ex-wife » (§ 14)
    ;   enfant(Ts, S, I, C), C = t(_, IC, FoC, LC, _, _, _, RC, _, _), rel_de_base(RC, RB),
        memberchk(RB, [amod, compound, advmod]),
        ( W = FoC ; W = LC ; forme_a_trait_d_union(Ts, S, IC, W) ),
        ressources_designation:mot_non_subsectif(propriete, Langue, W)
    ).
% « so-called », « soi-disant », « would-be » : des mots à trait d'union, que l'analyseur découpe parfois
forme_a_trait_d_union(Ts, S, I, W) :-
    I0 is I - 2, I1 is I - 1,
    jeton(Ts, S, I0, t(_, _, A, _, _, _, _, _, _, _)), jeton(Ts, S, I1, t(_, _, '-', _, _, _, _, _, _, _)),
    jeton(Ts, S, I, t(_, _, B, _, _, _, _, _, _, _)),
    atomic_list_concat([A, B], '-', W0), downcase_atom(W0, W).

coordonnee(Ts, T) :-
    T = t(S, I, _, _, _, _, _, R, _, _),
    (   rel_de_base(R, conj)
    ;   enfant(Ts, S, I, conj, _)
    ;   enfant(Ts, S, I, RB, t(_, IA, _, _, _, _, _, _, _, _)), memberchk(RB, [appos, flat]),
        enfant(Ts, S, IA, conj, _)
    ).

% le nom Ns du relatum se poursuit : après lui (mot à majuscule, ou particule de nom joint suivie d'un tel mot : le critère de
% la suite « R OF X »), ou avant lui (mot à majuscule qui n'est pas un titre de personne au sens de WordNet, D-R7)
nom_prolonge(Ts, Ns) :- nom_poursuivi_apres(Ts, Ns, lien, Ns).
nom_prolonge(Ts, [t(S, I, _, _, _, _, _, _, _, _)|_]) :-
    J is I - 1, jeton(Ts, S, J, P),
    mot_du_cote_de_x(Ts, P), \+ titre_de_personne(P).

% le nom sans les titres de personne qui le commencent (D-R7) : au moins un mot reste
sans_titre_de_personne([T|Ts], Reste) :-
    Ts \== [], titre_de_personne(T), !,
    sans_titre_de_personne(Ts, Reste).
sans_titre_de_personne(Ts, Ts).

% un titre de personne au sens de WordNet (P-4) : un sens nominal commun (lemme en minuscules) descend, par les seules
% hyperonymies, d'une racine de ressources_designation:racine_titre/1 ; ou la classe saint de R-P
titre_de_personne(t(_, _, Fo, _, _, _, _, _, _, _)) :-
    downcase_atom(Fo, W),
    (   noms_relationnels:titre(W) -> true
    ;   b_getval(interpretation_langue, Langue),
        synset_du_mot(Langue, W, S), sous_un_titre(S)
    ), !.
synset_du_mot(en, W, S) :-
    ( predicate_property(wordnet:s(_, _, _, _, _, _), defined) -> true ; throw(error(existence_error(ressource, wordnet), _)) ),
    wordnet:s(S, _, W, n, _, _).
% les seuls synsets NOMINAUX (§ 12) : WOLF associe aussi au mot des synsets verbaux et adjectivaux, et la hiérarchie des
% verbes de WordNet 3.0 a un cycle que la montée des hyperonymes ne finit pas (« porte », « maison »)
synset_du_mot(fr, W, S) :-
    ( predicate_property(ressources:wolf(_, _), defined) -> true ; throw(error(existence_error(ressource, wolf), _)) ),
    ressources:wolf(S, W), S // 100000000 =:= 1.
sous_un_titre(S) :- sous_une_racine(ressources_designation:racine_titre, S).

% un nom de personne : le PREMIER sens nominal du lemme descend de person.n.01 (§ 11). En anglais, le sens de rang 1 dans
% WordNet 3.0. En français (§ 12), le rang d'un synset nominal de WOLF est son rang WordNet pour son mot de tête anglais, le
% premier rang du mot français est le plus petit de ces rangs, et, en cas d'ex aequo, AU MOINS UN synset de ce rang suffit
% (« enfant », « roi », « modèle »). Un mot sans aucun sens nominal connu n'en est pas un.
nom_de_personne(t(_, _, _, L, _, _, _, _, _, _)) :-
    downcase_atom(L, W), b_getval(interpretation_langue, Langue),
    personne_par_le_sens(Langue, W).
personne_par_le_sens(en, W) :-
    premier_sens_anglais(W, S),
    sous_une_racine(ressources_designation:racine_personne, S).
personne_par_le_sens(fr, W) :-
    findall(R-S, ( synset_du_mot(fr, W, S), rang_du_synset(S, R) ), RSs),
    pairs_keys(RSs, Rs), min_list(Rs, Premier),
    member(Premier-S1, RSs),
    sous_une_racine(ressources_designation:racine_personne, S1), !.
% le rang du synset : celui de son mot de tête (le premier mot, W_num 1, de wn_s.pl) ; un synset de WOLF que WordNet ne
% connaît pas est une erreur de la ressource, pas un synset à ignorer
rang_du_synset(S, Rang) :-
    ( predicate_property(wordnet:s(_, _, _, _, _, _), defined) -> true ; throw(error(existence_error(ressource, wordnet), _)) ),
    (   wordnet:s(S, 1, _, n, R, _) -> Rang = R
    ;   throw(error(existence_error(mot_de_tete_wordnet, S), context(interpretation:rang_du_synset/2, _)))
    ).
% le rang de WordNet compte les sens d'un lemme sans la casse (« God » est le premier sens de « god ») : la forme en
% minuscules d'abord, sinon la forme à majuscule qui porte le rang 1
premier_sens_anglais(W, S) :-
    ( predicate_property(wordnet:s(_, _, _, _, _, _), defined) -> true ; throw(error(existence_error(ressource, wordnet), _)) ),
    (   wordnet:s(S, _, W, n, 1, _) -> true
    ;   wordnet:s(S, _, M, n, 1, _), M \== W, downcase_atom(M, W) -> true
    ).

% S est une racine, ou descend d'une racine par les seules hyperonymies (sans les instances, P-4)
sous_une_racine(Racine, S) :- call(Racine, S), !.
sous_une_racine(Racine, S) :-
    ( predicate_property(wordnet:hyp(_, _), defined) -> true ; throw(error(existence_error(ressource, wordnet), _)) ),
    wordnet:hyp(S, P), sous_une_racine(Racine, P), !.

% --- La portée : les options identites et oeuvre_sujet (docs/PORTEE_NEGATION_MODALITE.md 0.15, « Mise en œuvre de I et III ») ---------

% Sans les options, aucune des règles de cette section n'agit : la lecture est celle d'avant. Ce que les deux options demandent à tout
% le document est calculé une fois, avant les faits (preparer_la_portee/2), et gardé dans des variables globales que les prédicats ne
% lisent que si l'option est là.
preparer_la_portee(Ts, Ents) :-
    (   option_de_portee(identites) -> identites(Ts, Ents, Id), b_setval(interpretation_identites, Id) ; true ),
    (   option_de_portee(oeuvre_sujet) -> oeuvres_sujets(Ts, Ents, Os), b_setval(interpretation_oeuvres_sujets, Os) ; true ).

% Ces deux options ne valent que sur le chemin du noyau, qui passe au lecteur l'option ancrage(_). Ailleurs (chemin historique,
% compilateurs : interpreter/5 et /6), elles sont sans effet ; l'aide de la commande le dit.
option_de_portee(O) :- option_surete(O), b_getval(interpretation_options, Os), memberchk(ancrage(_), Os).

identites_lues(Id) :- option_de_portee(identites), b_getval(interpretation_identites, Id).

% --- I. L'identité (option identites) --------------------------------------------------------------------------------------------

% identites(+Ts, +Ents, -id(Attributs, DomaineNie, EntitesNiees, Predicats, Titres, EntitesDesMembresNies,
%                          EntitesDesConjointsNonAffirmes, EntitesDesGroupesDisjonctifs)) :
%   Attributs : attribut(Groupe, Nie, Corriges) pour chaque groupe de désignation attribut d'une copule ; Nie : I-b s'applique ;
%       Corriges : les conjoints introduits par un mot de la classe correction et sans négation propre (groupes niés seulement) ;
%   DomaineNie : les S-I des jetons des groupes niés, de leurs autres conjoints et de tout conjoint qui porte sa propre négation ;
%       EntitesNiees : leurs entités ;
%   Predicats : les S-I des jetons des groupes attributs (I-c) ; Titres : les S-I des titres des groupes attributs, de leurs conjoints
%       et de leurs membres niés (I-e) ;
%   EntitesDesMembresNies : les entités des membres qui portent leur propre négation, de tout groupe de désignation, attribut ou non
%       (0.15) : aucune coréférence ; leurs jetons sont dans DomaineNie ;
%   EntitesDesConjointsNonAffirmes : les entités des conjoints du groupe qui portent leur propre adverbe modal ou une autre marque non
%       affirmative (0.14) : aucune coréférence, modalité non_affirme ;
%   EntitesDesGroupesDisjonctifs : les entités des membres d'un groupe dont un conjoint est introduit par un mot de la classe
%       alternative_cc (0.15) : aucune coréférence.
identites(Ts, Ents, id(Attributs, Domaine, EntitesNiees, Predicats, Titres, EntitesMembres, EntitesNonAffirmees, EntitesDisjointes)) :-
    groupes_de_designation(Ts, Ents, Groupes),
    findall(attribut(G, Nie, Corriges),
            ( member(G, Groupes), groupe_attribut(Ts, Groupes, G),
              ( identite_niee(Ts, Ents, Groupes, G) -> Nie = true ; Nie = false ),
              ( Nie == true
              ->  findall(S-I, ( conjoint_du_groupe(Ts, Groupes, G, X), conjoint_corrige(Ts, Groupes, X), cle(X, S-I) ), Cs0),
                  sort(Cs0, Corriges)
              ;   Corriges = [] ) ),
            Attributs),
    findall(K, ( member(attribut(g(S, _, Is), true, _), Attributs), member(I, Is), K = S-I
               ; member(attribut(G, Nie, _), Attributs), conjoint_du_groupe(Ts, Groupes, G, X),
                 (   conjoint_nie(Ts, Groupes, X) -> true ; Nie == true, \+ conjoint_corrige(Ts, Groupes, X) ),
                 jetons_du_groupe_de(Groupes, X, Ks), member(K, Ks) ),
            D0),
    findall(G-Ks, ( member(G, Groupes), membre_nie(Ts, Groupes, Attributs, G, X), jetons_du_membre(Ts, Groupes, X, Ks) ), Nies),
    findall(K, ( member(_-Ks, Nies), member(K, Ks) ), M0),
    sort(M0, Membres),
    findall(K, ( member(G-Ks, Nies), memberchk(attribut(G, _, _), Attributs), member(K, Ks) ), MembresDesAttributs),
    append(D0, Membres, D00), sort(D00, D1),
    findall(E, ( member(S-I, Membres), jeton(Ts, S, I, X), entite_du_jeton(Ts, Ents, X, E) ), EM0), sort(EM0, EntitesMembres),
    findall(E, ( member(attribut(G, _, _), Attributs), conjoint_du_groupe(Ts, Groupes, G, X),
                 conjoint_non_affirme(Ts, Groupes, X), jetons_du_membre(Ts, Groupes, X, Ks), member(S-I, Ks),
                 jeton(Ts, S, I, Y), entite_du_jeton(Ts, Ents, Y, E) ), EN0),
    sort(EN0, EntitesNonAffirmees),
    findall(E, ( member(G, Groupes), groupe_disjonctif(Ts, Groupes, G), jeton_de_la_coordination(Ts, Groupes, G, S-I),
                 jeton(Ts, S, I, Y), entite_du_jeton(Ts, Ents, Y, E) ), ED0),
    sort(ED0, EntitesDisjointes),
    findall(K, ( member(attribut(_, true, Cs), Attributs), member(S-I, Cs), jeton(Ts, S, I, X),
                 jetons_du_groupe_de(Groupes, X, Ks), member(K, Ks) ), C0),
    sort(C0, C1),
    ord_subtract(D1, C1, Domaine),                                  % le conjoint corrigé est affirmé
    findall(E, ( member(S-I, Domaine), jeton(Ts, S, I, X), entite_du_jeton(Ts, Ents, X, E) ), E0), sort(E0, EntitesNiees),
    findall(S-I, ( member(attribut(g(S, _, Is), _, _), Attributs), member(I, Is) ), P0), sort(P0, Predicats),
    findall(S-I, ( (   member(attribut(G, _, _), Attributs), G = g(S, _, Is),
                       ( member(I, Is) ; conjoint_du_groupe(Ts, Groupes, G, C), jetons_du_groupe_de(Groupes, C, Ks), member(S-I, Ks) )
                   ;   member(S-I, MembresDesAttributs) ),
                   jeton(Ts, S, I, X), est_titre(X) ),
            T0),
    sort(T0, Titres).

cle(t(S, I, _, _, _, _, _, _, _, _), S-I).

% Le groupe de désignation : la grappe d'un nom propre (une entité qui a un nom), augmentée de tout titre ou nom commun qui la gouverne
% ou qu'elle gouverne par flat (flat:name), appos, obj ou xcomp, et, par compound ou amod, seulement si le nom propre est la tête.
% Un membre apposé qui porte sa propre négation (« saint Georges, never saint Michael ») n'est pas uni à sa tête (0.13).
% g(S, IP, Is) : la phrase, le jeton P (celui du groupe dont la tête est hors du groupe), les jetons du groupe.
groupes_de_designation(Ts, Ents, Groupes) :-
    findall(g(S, IP, Is),
            ( member(ent(_, _, Noms, _, Ms), Ents), Noms \== [],
              Ms = [t(S, _, _, _, _, _, _, _, _, _)|_],
              findall(I, member(t(S, I, _, _, _, _, _, _, _, _), Ms), Is0),
              findall(I, augmente_le_groupe(Ts, S, Is0, I), Is1),
              append(Is0, Is1, Is2), sort(Is2, Is),
              tete_du_groupe(Ts, S, Is, IP) ),
            G0),
    sort(G0, Groupes).

augmente_le_groupe(Ts, S, Membres, I) :-
    member(M, Membres),
    jeton(Ts, S, M, TM), TM = t(_, _, _, _, _, _, HM, RM, _, _),
    (   enfant(Ts, S, M, X), X = t(_, I, _, _, _, _, _, RX, _, _), rel_de_base(RX, RB), memberchk(RB, [flat, appos, obj, xcomp, compound, amod]),
        \+ apposition_niee(Ts, X)
    ;   HM > 0, rel_de_base(RM, RB), memberchk(RB, [flat, appos, obj, xcomp]), \+ apposition_niee(Ts, TM), I = HM, jeton(Ts, S, I, X)
    ),
    \+ memberchk(I, Membres), titre_ou_nom_commun(X).

titre_ou_nom_commun(T) :- ( est_titre(T) -> true ; T = t(_, _, _, _, 'NOUN', _, _, _, _, _) ).

tete_du_groupe(Ts, S, Is, IP) :-
    findall(I, ( member(I, Is), jeton(Ts, S, I, t(_, _, _, _, _, _, H, _, _, _)), \+ memberchk(H, Is) ), Tetes),
    (   Tetes = [IP] -> true
    ;   throw(error(domain_error(groupe_de_designation_connexe, S-Is), context(interpretation:tete_du_groupe/4, 'un seul jeton doit avoir sa tête hors du groupe')))
    ).

% Le groupe est l'unité prédicative (0.6) : le sujet, la copule et la négation peuvent porter sur n'importe lequel de ses jetons, pas
% seulement sur P (« n'est pas vraiment saint Georges » : Georges est la racine, et « saint », son amod, les porte). La construction
% entière se lit donc sur le groupe, les exclusions comprises.

% L'attribut : le groupe a un sujet (sujet_du_groupe/4 : nsubj ou nsubj:pass, au besoin partagé), et un jeton du groupe a un cop de la classe copule, ou, si P est un titre
% ou un nom commun, un aux, aux:pass ou aux:tense de la classe copule ; le groupe ne marque pas un lieu (marque_un_lieu/2).
groupe_attribut(Ts, Groupes, G) :-
    sujet_du_groupe(Ts, Groupes, G, _), !,
    copule_du_groupe(Ts, G, _), !,
    G = g(S, _, Is),
    findall(S-I, member(I, Is), Ks),
    \+ marque_un_lieu(Ts, Ks).

% Un lieu, et non une identité (0.9) : un des jetons (S-I) a un case, ou un advmod de la classe adverbe_de_lieu (que l'analyseur
% lit parfois à la place de la préposition). Un case intérieur au nom propre ne compte pas (0.10, 0.11).
marque_un_lieu(Ts, Ks) :-
    member(S-I, Ks), jeton(Ts, S, I, T),
    (   dependant(Ts, T, case, _), \+ interieur_au_nom(Ts, T) -> true
    ;   dependant(Ts, T, advmod, A), lemme_du_jeton(A, L), adverbe_de_lieu(L) ), !.

% un jeton de nom propre (PROPN) que la grappe du nom rattache par nmod à un autre jeton de nom propre de la grappe : son
% case (« de » dans « Antoine de Padoue ») fait partie du nom, et non du lien entre le groupe et la phrase (0.10). Un nom
% commun à une extrémité suffit à garder l'effet du case (« le saint derrière Georges » : 0.11)
interieur_au_nom(Ts, T) :-
    T = t(S, _, _, _, _, _, H, R, _, _), rel_de_base(R, nmod), propre(T),
    jeton(Ts, S, H, P), propre(P), dans_grappe(Ts, T).

jeton_du_groupe(Ts, g(S, _, Is), T) :- member(I, Is), jeton(Ts, S, I, T).

dependant(Ts, t(S, I, _, _, _, _, _, _, _, _), Rel, D) :- enfant(Ts, S, I, Rel, D).

% le sujet : les nsubj et nsubj:pass (relation de base) des jetons du groupe ; à défaut, pour un groupe en conj qui a sa propre copule,
% ceux du groupe auquel il est coordonné (« is not saint George and is not saint Michael », 0.13)
sujet_du_groupe(Ts, Groupes, G, Su) :-
    (   sujet_propre(Ts, G, _) -> sujet_propre(Ts, G, Su) ; sujet_partage(Ts, Groupes, G, Su) ).

sujet_propre(Ts, G, Su) :- jeton_du_groupe(Ts, G, T), dependant(Ts, T, nsubj, Su).

sujet_partage(Ts, Groupes, G, Su) :-
    groupe_partageur(Ts, Groupes, G, P),
    sujet_du_groupe(Ts, Groupes, P, Su).

% le groupe auquel un groupe en conj, qui a sa propre copule, est coordonné
groupe_partageur(Ts, Groupes, G, P) :-
    G = g(S, IP, _),
    jeton(Ts, S, IP, t(_, _, _, _, _, _, H, R, _, _)), rel_de_base(R, conj),
    copule_du_groupe(Ts, G, _),
    member(P, Groupes), P = g(S, _, Is), memberchk(H, Is).

copule_du_groupe(Ts, G, C) :-
    G = g(S, IP, _),
    jeton(Ts, S, IP, P),
    jeton_du_groupe(Ts, G, t(_, I, _, _, _, _, _, _, _, _)),
    enfant(Ts, S, I, C), C = t(_, _, _, L, _, _, _, R, _, _),
    (   rel_de_base(R, cop) -> true ; memberchk(R, [aux, 'aux:pass', 'aux:tense']), titre_ou_nom_commun(P) ),
    copule(L).

lemme_du_jeton(t(_, _, _, L, _, _, _, _, _, _), L).

% I-b : un jeton du groupe, ou sa copule, porte une négation qu'aucune particule de focalisation n'accompagne immédiatement ; ou le
% sujet a un déterminant négatif (0.12, « Aucun personnage n'est saint Georges »)
identite_niee(Ts, _, _, G) :- porteur_de_la_construction(Ts, G, Po), negation_retenue(Ts, Po), !.
identite_niee(Ts, Ents, Groupes, G) :- sujet_a_determinant_negatif(Ts, Ents, Groupes, G).

% le jeton porte une négation de I-b, qu'aucune particule de focalisation ne précède ni ne suit immédiatement
negation_retenue(Ts, T) :-
    T = t(S, _, _, _, _, _, _, _, _, _),
    marque_de_negation(Ts, T, Debut, Fin),
    sans_focalisation_adjacente(Ts, S, Debut, Fin), !.

sans_focalisation_adjacente(Ts, S, Debut, Fin) :-
    Avant is Debut - 1, Apres is Fin + 1,
    \+ ( member(K, [Avant, Apres]), jeton(Ts, S, K, F), lemme_du_jeton(F, LF), focalisation(LF) ).

% le sujet du groupe (le nsubj ; pour un relatif, aussi la tête de son référent) a lui-même un det de la classe negation_det
sujet_a_determinant_negatif(Ts, Ents, Groupes, G) :-
    sujet_du_groupe(Ts, Groupes, G, Su),
    (   X = Su ; referent(Ts, Ents, Su, E), memberchk(ent(E, _, _, X, _), Ents) ),
    dependant(Ts, X, det, D), lemme_du_jeton(D, L), negation_det(L), !.

% les porteurs possibles d'une marque : les jetons du groupe et la copule
porteur_de_la_construction(Ts, G, T) :- jeton_du_groupe(Ts, G, T).
porteur_de_la_construction(Ts, G, C) :- copule_du_groupe(Ts, G, C).

% la marque de négation d'un jeton : le mot N qui la porte, et les positions de son premier et de son dernier mot
marque_de_negation(Ts, T, N) :- marque_de_negation(Ts, T, N, _, _), !.
marque_de_negation(Ts, T, Debut, Fin) :- marque_de_negation(Ts, T, _, Debut, Fin).
marque_de_negation(Ts, t(S, I, _, _, _, _, _, _, _, _), N, Debut, Fin) :-
    enfant(Ts, S, I, N), N = t(_, IN, _, L, _, _, _, R, _, _), rel_de_base(R, RB),
    (   RB == advmod, negation_adv(L) -> Debut = IN, Fin = IN
    ;   RB == cc, negation_cc(L) -> Debut = IN, Fin = IN
    ;   RB == det, negation_det(L) -> Debut = IN, Fin = IN
    ;   RB == advmod, negation_composee(L), enfant(Ts, S, IN, D), D = t(_, ID, _, LD, _, _, _, _, _, _), negation_det(LD)
    ->  Debut is min(ID, IN), Fin is max(ID, IN)
    ).

% les conjoints : les conj de P ou d'un jeton du groupe, sauf une proposition coordonnée (0.12)
conjoint_du_groupe(Ts, Groupes, g(S, _, Is), X) :-
    member(I, Is), enfant(Ts, S, I, conj, X), X = t(_, IX, _, _, _, _, _, _, _, _), \+ memberchk(IX, Is),
    \+ proposition_coordonnee(Ts, Groupes, X).

% un conj qui a son propre nsubj ou nsubj:pass (relation de base), ou sa propre copule : il n'est pas du groupe, et il est lu comme un
% prédicat à part. Les marques se cherchent sur tout son groupe de désignation (0.6 : le groupe est l'unité prédicative) ; la copule est
% un cop, ou celle de l'attribut (copule_du_groupe/3 : « n'est pas saint Georges mais est saint Michel », où « est » est un aux:pass).
proposition_coordonnee(Ts, Groupes, X) :-
    jetons_du_groupe_de(Groupes, X, Ks), member(S-I, Ks),
    (   enfant(Ts, S, I, nsubj, _) -> true ; enfant(Ts, S, I, cop, _) ), !.
proposition_coordonnee(Ts, Groupes, X) :-
    X = t(S, I, _, _, _, _, _, _, _, _),
    (   member(G, Groupes), G = g(S, _, Is), memberchk(I, Is) -> true ; G = g(S, I, [I]) ),
    copule_du_groupe(Ts, G, _), !.

% le conjoint porte lui-même une négation de I-b : nié, même après un mot de correction (0.12)
conjoint_nie(Ts, Groupes, X) :-
    jetons_du_groupe_de(Groupes, X, Ks), member(S-I, Ks), jeton(Ts, S, I, T), negation_retenue(Ts, T), !.

conjoint_corrige(Ts, Groupes, X) :-
    X = t(S, I, _, _, _, _, _, _, _, _),
    enfant(Ts, S, I, cc, C), lemme_du_jeton(C, L), correction(L),
    \+ conjoint_nie(Ts, Groupes, X), \+ conjoint_non_affirme(Ts, Groupes, X), !.

% 0.14 (2) : un conjoint nominal du groupe qui porte lui-même un adverbe modal ou une autre marque non affirmative (« and perhaps Saint
% Michael ») n'est pas un groupe affirmé. Lu sur les marques propres de ses jetons seulement : identites/3 s'en sert, et modalite_jeton/3
% n'y est pas encore utilisable (il consulte le résultat d'identites/3).
conjoint_non_affirme(Ts, Groupes, X) :-
    ( groupal(Ts, Groupes, X) -> true ; titre_ou_nom_commun(X) ),
    jetons_du_groupe_de(Groupes, X, Ks), member(S-I, Ks), jeton(Ts, S, I, T),
    (   marque_de_dependance(Ts, T) -> true
    ;   dependant(Ts, T, advmod, A), lemme_du_jeton(A, L), modal_adv(L, _)
    ), !.

% Un membre du groupe qui porte sa propre négation. Pour un groupe attribut (0.13) : un conjoint qui porte une négation de I-b, ou une
% apposition niée d'un jeton du groupe ou d'un de ses conjoints (« saint Georges, pas saint Michel »). Pour tout groupe de désignation,
% attribut ou non (0.14 (3), 0.15) : un nom rattaché par acl, appos ou conj à un jeton du groupe ou d'un de ses conjoints, nié par son
% propre adverbe (« Le tableau représente saint Georges, pas saint Michel »).
membre_nie(Ts, Groupes, Attributs, G, X) :-
    memberchk(attribut(G, _, _), Attributs), membre_nie_d_un_attribut(Ts, Groupes, G, X).
membre_nie(Ts, Groupes, _, G, X) :-
    G = g(_, _, Is),
    jeton_ou_conjoint_du_groupe(Ts, Groupes, G, T),
    rattache(Ts, T, X), X = t(_, IX, _, _, _, _, _, _, _, _), \+ memberchk(IX, Is),
    nom_nie(Ts, Groupes, X).

membre_nie_d_un_attribut(Ts, Groupes, G, X) :-
    conjoint_du_groupe(Ts, Groupes, G, X), conjoint_nie(Ts, Groupes, X).
membre_nie_d_un_attribut(Ts, Groupes, G, X) :-
    jeton_ou_conjoint_du_groupe(Ts, Groupes, G, T),
    apposition_de(Ts, T, X), apposition_niee(Ts, X).

rattache(Ts, T, X) :- apposition_de(Ts, T, X).
rattache(Ts, t(S, I, _, _, _, _, _, _, _, _), X) :- ( enfant(Ts, S, I, acl, X) ; enfant(Ts, S, I, conj, X) ).

jeton_ou_conjoint_du_groupe(Ts, _, G, T) :- jeton_du_groupe(Ts, G, T).
jeton_ou_conjoint_du_groupe(Ts, Groupes, G, T) :-
    conjoint_du_groupe(Ts, Groupes, G, C), jetons_du_groupe_de(Groupes, C, Ks), member(S-I, Ks), jeton(Ts, S, I, T).

% un nom (ou un titre, quelle que soit la catégorie que l'analyseur lui donne) qui porte lui-même un advmod de la
% classe negation_adv sans particule de focalisation ; une proposition (son sujet ou sa copule : « qui n'est pas un moine ») n'est pas un
% membre du groupe, comme pour un conj (0.12)
nom_nie(Ts, Groupes, X) :-
    ( propre(X) -> true ; titre_ou_nom_commun(X) ),
    \+ proposition_coordonnee(Ts, Groupes, X),
    partie_de_la_designation(Ts, X, t(S, I, _, _, _, _, _, _, _, _)),
    enfant(Ts, S, I, advmod, N), N = t(_, IN, _, L, _, _, _, _, _, _), negation_adv(L),
    sans_focalisation_adjacente(Ts, S, IN, IN), !.

% 0.15 (4) : un conjoint du groupe est introduit par un mot de la classe alternative_cc (« saint Georges ou peut-être saint Michel ») :
% le groupe ne pose aucune identité ; ses membres sont les jetons du groupe et ceux de tous ses conjoints
groupe_disjonctif(Ts, Groupes, G) :-
    conjoint_du_groupe(Ts, Groupes, G, t(S, I, _, _, _, _, _, _, _, _)),
    enfant(Ts, S, I, cc, C), lemme_du_jeton(C, L), alternative_cc(L), !.

jeton_de_la_coordination(_, _, g(S, _, Is), S-I) :- member(I, Is).
jeton_de_la_coordination(Ts, Groupes, G, K) :-
    conjoint_du_groupe(Ts, Groupes, G, X), jetons_du_membre(Ts, Groupes, X, Ks), member(K, Ks).

apposition_de(Ts, t(S, I, _, _, _, _, _, _, _, _), X) :-
    enfant(Ts, S, I, appos, A),
    (   X = A ; apposition_de(Ts, A, X) ).

apposition_niee(Ts, T) :-
    T = t(_, _, _, _, _, _, _, R, _, _), rel_de_base(R, appos),
    partie_de_la_designation(Ts, T, P), negation_retenue(Ts, P), !.

% le jeton et les mots de sa propre désignation : ses dépendants flat, compound, amod, obj et xcomp, noms ou titres
partie_de_la_designation(_, T, T).
partie_de_la_designation(Ts, t(S, I, _, _, _, _, _, _, _, _), P) :-
    enfant(Ts, S, I, D), D = t(_, _, _, _, C, _, _, R, _, _), rel_de_base(R, RB),
    memberchk(RB, [flat, compound, amod, obj, xcomp]),
    ( C == 'PROPN' -> true ; titre_ou_nom_commun(D) ),
    partie_de_la_designation(Ts, D, P).

jetons_du_membre(Ts, Groupes, X, Ks) :-
    findall(K, ( partie_de_la_designation(Ts, X, P), jetons_du_groupe_de(Groupes, P, Ks0), member(K, Ks0) ), L),
    sort(L, Ks).

% les jetons (S-I) des groupes de désignation d'un jeton ; le jeton seul s'il n'est dans aucun groupe
jetons_du_groupe_de(Groupes, t(S, I, _, _, _, _, _, _, _, _), Ks) :-
    findall(S-J, ( member(g(S, _, Is), Groupes), memberchk(I, Is), member(J, Is) ), Ks0),
    (   Ks0 == [] -> Ks = [S-I] ; sort(Ks0, Ks) ).

% la règle existante de la copule est écartée : le prédicat est dans le domaine d'une identité niée, un jeton de son groupe (le
% prédicat seul s'il n'est dans aucun groupe) marque un lieu, ou plusieurs groupes affirmés sont coordonnés avec le sien
copule_ecartee(Ts, Ents, P) :-
    identites_lues(id(Attributs, Domaine, _, _, _, _, _, _)),
    cle(P, K),
    (   memberchk(K, Domaine) -> true
    ;   groupes_de_designation(Ts, Ents, Groupes),
        (   jetons_du_groupe_de(Groupes, P, Ks), marque_un_lieu(Ts, Ks) -> true
        ;   plusieurs_groupes_affirmes(Ts, Groupes, Attributs, Domaine, K) ) ).

% I-b : l'assertion est une entité, un nom ou une propriété d'une entité d'un groupe nié, de ses autres conjoints ou d'un conjoint nié
dans_une_identite_niee(Ents, Fs, A) :-
    identites_lues(id(_, _, Niees, _, _, _, _, _)),
    entite_de_l_assertion(Ents, Fs, A, E),
    memberchk(E, Niees).

% 0.14 (2) : l'assertion est une entité, un nom ou une propriété d'une entité d'un conjoint non affirmé
dans_un_conjoint_non_affirme(Ents, Fs, A) :-
    identites_lues(id(_, _, _, _, _, _, NonAffirmees, _)),
    entite_de_l_assertion(Ents, Fs, A, E),
    memberchk(E, NonAffirmees).

entite_de_l_assertion(Ents, Fs, A, E) :-
    (   memberchk(ent(A, _, _, _, _), Ents) -> E = A
    ;   memberchk(nom(A, E, _, _), Fs) -> true
    ;   memberchk(propriete(A, E, _, _), Fs)
    ).

% 0.13, 0.14 (2), 0.15 : un membre nié, un conjoint non affirmé ou un membre d'un groupe disjonctif ne reçoit aucune coréférence, ni
% de la règle de la copule, ni de I-a, ni de la règle de l'apposition
coref_d_un_membre_ecarte(E1, E2) :-
    identites_lues(id(_, _, _, _, _, Membres, NonAffirmees, Disjointes)),
    member(Es, [Membres, NonAffirmees, Disjointes]),
    ( memberchk(E1, Es) -> true ; memberchk(E2, Es) ), !.

% I-c
predicat_d_identite(t(S, I, _, _, _, _, _, _, _, _)) :-
    identites_lues(id(_, _, _, Predicats, _, _, _, _)), memberchk(S-I, Predicats).

% I-e : le titre d'un groupe attribut ne donne ni propriété, ni événement, ni rôle affirmé. Nié, il reste (0.8) : la polarité d'une
% assertion tirée d'un jeton T (hors nom) est celle de nie_jeton/4 sur ce jeton, qui ne lit ni les entités ni les faits.
titre_retire(Ts, T) :- titre_d_attribut(T), \+ nie_jeton(Ts, _, _, T).

titre_d_attribut(t(S, I, _, _, _, _, _, _, _, _)) :-
    identites_lues(id(_, _, _, _, Titres, _, _, _)), memberchk(S-I, Titres).

% I-a : l'attribut affirmé, coréférent du sujet ; I-b : le conjoint corrigé, coréférent du sujet. Un seul groupe.
coref_d_identite(Ts, Ents, E1, E2) :-
    identites_lues(id(Attributs, Domaine, _, _, _, _, _, _)),
    groupes_de_designation(Ts, Ents, Groupes),
    member(attribut(G, Nie, Corriges), Attributs), G = g(S, IP, Is),
    (   Nie == false
    ->  \+ memberchk(S-IP, Domaine),                                               % I-a, condition 6
        affirmative_simple(Ts, G),                                                  % conditions 1 et 2
        \+ autre_groupe_au_meme_predicat(Attributs, G),
        Cible = Is
    ;   Corriges = [S-IX], jeton(Ts, S, IX, X),                                     % le conjoint corrigé, s'il est seul
        once(( member(g(S, _, IsX), Groupes), memberchk(IX, IsX) )),                  % et s'il est un groupe de désignation
        \+ groupe_affirme_coordonne(Ts, Groupes, g(S, IX, IsX)),
        jetons_du_groupe_de(Groupes, X, Ks), findall(J, member(S-J, Ks), Cible),
        \+ marque_un_lieu(Ts, Ks)                                                  % 0.9 : le conjoint corrigé aussi
    ),
    \+ plusieurs_groupes_affirmes(Ts, Groupes, Attributs, Domaine, S-IP),          % la coréférence ne vise qu'un seul groupe
    \+ marques_heritees(Ts, Groupes, G),                                           % conditions 3 et 4, et 0.14 (1)
    \+ interrogative(Ts, S),                                                        % condition 5
    sujet_d_identite(Ts, Ents, Groupes, G, E1),
    findall(E-T, ( member(J, Cible), jeton(Ts, S, J, T), entite_du_jeton(Ts, Ents, T, E) ), ETs0),
    sort(1, @<, ETs0, ETs),
    \+ ( member(J, Cible), jeton(Ts, S, J, T), modalite_jeton(Ts, T, _) ),          % condition 4 : tout le groupe (0.7)
    \+ memberchk(E1-_, ETs),
    member(E2-_, ETs),
    \+ coref_d_un_membre_ecarte(E1, E2).

% les adverbes admis sur le groupe : « ne », une particule de focalisation, et un mot de négation que I-b n'a pas retenu (le groupe n'est
% pas nié : toute marque de négation y est accompagnée d'une particule de focalisation)
affirmative_simple(Ts, G) :-
    \+ ( jeton_du_groupe(Ts, G, T), dependant(Ts, T, advmod, A), lemme_du_jeton(A, L),
         \+ ( L == ne ; focalisation(L) ) , \+ marque_de_negation(Ts, T, A) ),
    \+ ( jeton_du_groupe(Ts, G, T), dependant(Ts, T, cc, C), lemme_du_jeton(C, LC), negation_cc(LC) ),
    \+ ( jeton_du_groupe(Ts, G, T), dependant(Ts, T, det, D), lemme_du_jeton(D, LD), negation_det(LD) ).

% ni le groupe ni sa copule n'ont d'auxiliaire modal (un aux qui n'est ni la copule, ni l'auxiliaire du temps composé), de mark, ni de
% mode conditionnel ou subjonctif
ni_modal_ni_dependant(Ts, G) :-
    \+ ( porteur_de_la_construction(Ts, G, Po), marque_de_dependance(Ts, Po) ).

% le jeton porte un auxiliaire modal, un mark, ou un mode conditionnel ou subjonctif
marque_de_dependance(Ts, T) :-
    T = t(S, I, _, _, _, _, _, _, _, _),
    (   mode_non_affirme(T)
    ;   enfant(Ts, S, I, mark, _)
    ;   enfant(Ts, S, I, aux, A), ( mode_non_affirme(A) -> true ; lemme_du_jeton(A, L), \+ copule(L), \+ auxiliaire_du_temps(L) )
    ), !.

% 0.14 (1) : les marques non affirmatives du groupe, et de ceux dont il partage le sujet : auxiliaire modal, mark, mode, ou une
% modalité autre qu'affirme déjà posée. Un prédicat coordonné au sujet partagé en hérite ; la négation, elle, ne s'hérite pas
% (« n'est pas saint Georges mais est saint Michel »).
marques_heritees(Ts, Groupes, G) :-
    chaine_de_partage(Ts, Groupes, G, P),
    (   \+ ni_modal_ni_dependant(Ts, P) -> true
    ;   jeton_du_groupe(Ts, P, T), modalite_jeton(Ts, T, _) ), !.

% le groupe, puis ceux dont il partage le sujet (groupe_partageur/4)
chaine_de_partage(_, _, G, G).
chaine_de_partage(Ts, Groupes, G, R) :-
    \+ sujet_propre(Ts, G, _), groupe_partageur(Ts, Groupes, G, P),
    chaine_de_partage(Ts, Groupes, P, R).

mode_non_affirme(T) :- trait(T, 'Mood', M), memberchk(M, ['Cnd', 'Sub']), !.

interrogative(Ts, S) :- member(t(S, _, '?', _, _, _, _, _, _, _), Ts), !.

% plusieurs groupes attributs partagent le même P : aucune coréférence
autre_groupe_au_meme_predicat(Attributs, G) :-
    G = g(S, IP, _),
    member(attribut(g(S, IP, Is2), _, _), Attributs), g(S, IP, Is2) \== G, !.

% plusieurs groupes affirmés coordonnés : le jeton est dans un groupe attribut, et la coordination de ce groupe (les prédicats qui
% partagent son sujet, avec leurs conjoints) en compte au moins deux ; aucune coréférence n'est alors émise, ni pour l'un ni pour l'autre
plusieurs_groupes_affirmes(Ts, Groupes, Attributs, Domaine, S-I) :-
    member(attribut(G, _, _), Attributs), G = g(S, _, Is), memberchk(I, Is), !,
    racine_de_coordination(Ts, Groupes, G, R),
    findall(K, ( member(A, Attributs), A = attribut(H, _, _), racine_de_coordination(Ts, Groupes, H, RH), RH == R,
                 groupe_affirme(Ts, Groupes, Domaine, A, K) ), Ks0),
    sort(Ks0, [_, _|_]).

% le groupe qui porte le sujet : le groupe lui-même, ou celui dont il le partage
racine_de_coordination(Ts, Groupes, G, R) :-
    (   \+ sujet_propre(Ts, G, _), groupe_partageur(Ts, Groupes, G, P)
    ->  racine_de_coordination(Ts, Groupes, P, R)
    ;   R = G ).

% les groupes affirmés d'un attribut : le sien, s'il n'est ni nié ni modal (marques héritées comprises), et ses conjoints nominaux
% affirmés (ni niés, ni non affirmés : 0.14) ; nié, ses seuls conjoints corrigés
groupe_affirme(Ts, Groupes, Domaine, attribut(G, false, _), K) :-
    G = g(S, IP, _),
    (   K = S-IP, \+ memberchk(K, Domaine), \+ marques_heritees(Ts, Groupes, G)
    ;   conjoint_du_groupe(Ts, Groupes, G, X), groupal(Ts, Groupes, X), \+ conjoint_nie(Ts, Groupes, X),
        \+ conjoint_non_affirme(Ts, Groupes, X), cle(X, K) ).
groupe_affirme(Ts, Groupes, _, attribut(_, true, Corriges), S-I) :-
    member(S-I, Corriges), jeton(Ts, S, I, X), groupal(Ts, Groupes, X).

% un conjoint groupal du groupe, affirmé : un conjoint nié ou non affirmé n'est pas un second groupe affirmé
groupe_affirme_coordonne(Ts, Groupes, G) :-
    conjoint_du_groupe(Ts, Groupes, G, X), groupal(Ts, Groupes, X), \+ conjoint_nie(Ts, Groupes, X),
    \+ conjoint_non_affirme(Ts, Groupes, X), !.

% un conjoint qui est un groupe de désignation, ou un titre ou un nom propre
groupal(_, Groupes, t(S, I, Fo, L, C, Tr, H, R, D, F)) :-
    (   C == 'PROPN' -> true
    ;   est_titre(t(S, I, Fo, L, C, Tr, H, R, D, F)) -> true
    ;   member(g(S, _, Is), Groupes), memberchk(I, Is)
    ), !.

% le sujet : l'entité du nsubj ou du nsubj:pass du groupe (le relatif par referent/4) ; ni pluriel, ni coordonné, et un seul ; affirmé ;
% sans déterminant négatif (0.12)
sujet_d_identite(Ts, Ents, Groupes, G, E) :-
    \+ sujet_a_determinant_negatif(Ts, Ents, Groupes, G),
    findall(E0-Su, ( sujet_du_groupe(Ts, Groupes, G, Su), referent(Ts, Ents, Su, E0) ), L),
    L = [E-Su|_], forall(member(E2-_, L), E2 == E),
    memberchk(ent(E, _, _, T, _), Ents),
    \+ ( member(X, [Su, T]), trait(X, 'Number', 'Plur') ),
    \+ ( member(t(SX, IX, _, _, _, _, _, _, _, _), [Su, T]), enfant(Ts, SX, IX, conj, _) ),
    \+ modalite_jeton(Ts, T, _).                                                    % condition 4 : le sujet

% --- III. L'œuvre sujet (option oeuvre_sujet) ------------------------------------------------------------------------------------

% oeuvres_sujets(+Ts, +Ents, -Os) : o(S, I, E, Partitif) pour chaque sujet actif d'un verbe de figuration qui a un objet (le nsubj et
% chacun de ses conj, 0.12), dont la tête
% a un sens de la classe support_ou_representation de K, n'est pas une personne nommée et n'a aucun sens de personne ; Partitif : le
% verbe est nié et a un obl:arg introduit par un mot de la classe partitif. III ne regarde pas le destinataire (0.7) : la classe de K et la garde de personne
% écartent les figures, et l'analyseur donne parfois obl:arg à « à droite ». sujet_d_une_figuration/2 garde sa condition.
oeuvres_sujets(Ts, Ents, Os) :-
    b_getval(interpretation_langue, La),
    verifier_k_des_sujets(La),
    findall(o(S, I, E, Partitif),
            ( member(Su, Ts), Su = t(S, _, _, _, _, _, H, R, _, _), H > 0, rel_de_base(R, nsubj), R \== 'nsubj:pass',
              jeton(Ts, S, H, V), V = t(_, _, _, LV, 'VERB', _, _, _, _, _), verbe_de_figuration(LV),
              ( partitif_nie(Ts, V) -> Partitif = true ; Partitif = false ),
              once(( objet_de_figuration(Ts, V) ; Partitif == true )),
              sujet_ou_conjoint(Ts, Su, T), T = t(S, I, _, L, 'NOUN', _, _, _, _, _),
              entite_du_jeton(Ts, Ents, T, E), memberchk(ent(E, _, [], _, _), Ents),
              sens_de_support(La, L), \+ sens_de_personne(La, L) ),
            Os0),
    sort(Os0, Os).

% le sujet et chacun de ses conjoints (« la gravure et le dessin représentent un lion »)
sujet_ou_conjoint(_, Su, Su).
sujet_ou_conjoint(Ts, t(S, I, _, _, _, _, _, _, _, _), T) :- enfant(Ts, S, I, conj, T).

objet_de_figuration(Ts, t(S, IV, _, _, _, _, _, _, _, _)) :-
    (   enfant(Ts, S, IV, obj, _) -> true ; enfant(Ts, S, IV, xcomp, X), nominal(X) ), !.

partitif_nie(Ts, V) :-
    verbe_nie(Ts, V), V = t(S, IV, _, _, _, _, _, _, _, _),
    enfant(Ts, S, IV, X), X = t(_, IX, _, _, _, _, _, 'obl:arg', _, _),
    enfant(Ts, S, IX, case, C), lemme_du_jeton(C, L), partitif(L), !.

% les connaissances doivent être là : une classe vide ferait une règle sans effet, en silence
verifier_k_des_sujets(La) :-
    (   once(wordnet:s(_, _, _, _, _, _)) -> true
    ;   throw(error(existence_error(connaissances, wordnet), option_surete(oeuvre_sujet)))
    ),
    (   La == fr, \+ once(ressources:wolf(_, _))
    ->  throw(error(existence_error(connaissances, wolf), option_surete(oeuvre_sujet)))
    ;   true
    ).

sens_nominal(en, L, S) :- wordnet:s(S, _, L, n, _, _).
sens_nominal(fr, L, S) :- ressources:wolf(S, L), S // 100000000 =:= 1.
sens_de_support(La, L) :- sens_nominal(La, L, S), classe_figuration(support_ou_representation, S), !.
sens_de_personne(La, L) :- sens_nominal(La, L, S), wordnet:lexfile(S, 'noun.person'), !.

% le partitif nié : le sujet d'un verbe nié que III couvre n'est pas nié (presence_niee/2)
sujet_d_un_partitif_corrige(t(S, I, _, _, _, _, _, _, _, _)) :-
    option_de_portee(oeuvre_sujet), b_getval(interpretation_oeuvres_sujets, Os), memberchk(o(S, I, _, true), Os).

% l'entité du sujet, son nom et ses propriétés non niées passent de `represente` à `non_ancre` ; rien d'autre
retirer_l_oeuvre_sujet(Fs0, Fs) :-
    (   option_de_portee(oeuvre_sujet)
    ->  b_getval(interpretation_oeuvres_sujets, Os),
        findall(A, ( member(o(_, _, E, _), Os),
                     ( A = E ; member(nom(A, E, _, _), Fs0) ; member(propriete(A, E, _, _), Fs0) ),
                     memberchk(polarite(A, pos), Fs0) ),
                As0),
        sort(As0, As),
        maplist(hors_de_l_image(As), Fs0, Fs)
    ;   Fs = Fs0
    ).
hors_de_l_image(As, portee(A, represente), portee(A, non_ancre)) :- memberchk(A, As), !.
hors_de_l_image(_, F, F).

% --- Faits ----------------------------------------------------------------------------------------------------------

fait(_, Ents, entite(E, Tete, passage_nom(Ms))) :- member(ent(E, Tete, _, _, Ms), Ents).
fait(_, Ents, nom(A, E, texte_de(Ns), passage_nom(Ns))) :-
    member(ent(E, _, Ns, _, _), Ents), Ns \== [],
    atom_concat(n_, E, A).
% propriétés : épithète, participe sans complément, attribut
fait(Ts, Ents, propriete(A, E, P, passage_de(T))) :-
    member(T, Ts), T = t(S, I, _, P, C, _, H, R, _, _),
    (   rel_de_base(R, amod), memberchk(C, ['ADJ', 'VERB'])
    ;   rel_de_base(R, acl), C == 'VERB', \+ a_complement(Ts, T), \+ relative(Ts, T)
    ;   participe_epithete(Ts, T)
    ),
    \+ negation_adj(P),
    \+ titre_retire(Ts, T),
    jeton(Ts, S, H, N), entite_du_jeton(Ts, Ents, N, E),
    atomic_list_concat([q, S, I], '_', A).
fait(Ts, Ents, propriete(A, E, P, passage_de(T))) :-
    member(T, Ts), propriete_en_ing(T), T = t(S, I, _, P, _, _, H, _, _, _), \+ titre_retire(Ts, T),
    jeton(Ts, S, H, N), entite_du_jeton(Ts, Ents, N, E),
    atomic_list_concat([q, S, I], '_', A).
fait(Ts, Ents, propriete(A, E, P, passage_de(T))) :-
    attribut(Ts, T, Sujet), T = t(S, I, _, P, _, _, _, _, _, _),
    \+ presence(P), \+ negation_adj(P), \+ titre_retire(Ts, T),
    entite_du_jeton(Ts, Ents, Sujet, E),
    atomic_list_concat([q, S, I], '_', A).
% événements
fait(Ts, _, evenement(V, P, passage_de(T))) :-
    evenement_jeton(Ts, T), T = t(S, I, _, P, _, _, _, _, _, _),
    atomic_list_concat([v, S, I], '_', V).
fait(Ts, Ents, role(V, Role, E)) :-
    evenement_jeton(Ts, T), T = t(S, I, _, _, _, _, _, _, _, _),
    atomic_list_concat([v, S, I], '_', V),
    role_de(Ts, Ents, T, Role, E).
% relations entre référents : un nom complément d'un autre par une préposition
fait(Ts, Ents, relation(A, E1, Rel, E2, passage_de(T2))) :-
    member(T2, Ts), nominal(T2), T2 = t(S, I2, _, _, _, _, H, R, _, _), rel_de_base(R, nmod),
    jeton(Ts, S, H, T1), nominal(T1),
    enfant(Ts, S, I2, case, C), C = t(_, _, _, Rel, _, _, _, _, _, _),
    \+ negation_case(Rel), \+ autre_oeuvre_case(Rel),
    entite_du_jeton(Ts, Ents, T1, E1), entite_du_jeton(Ts, Ents, T2, E2), E1 \== E2,
    atomic_list_concat([r, S, I2], '_', A).
% alternatives : « A ou B »
fait(Ts, Ents, alternative(G, Es)) :-
    member(T1, Ts), nominal(T1), T1 = t(S, I1, _, _, _, _, _, _, _, _),
    findall(T2, ( enfant(Ts, S, I1, conj, T2), nominal(T2), T2 = t(_, I2, _, _, _, _, _, _, _, _),
                  enfant(Ts, S, I2, cc, CC), CC = t(_, _, _, L, _, _, _, _, _, _), alternative_cc(L) ), T2s),
    T2s \== [],
    findall(E, ( member(X, [T1|T2s]), entite_du_jeton(Ts, Ents, X, E) ), Es0), sort(Es0, Es),
    Es = [_, _|_],
    atomic_list_concat([g, S, I1], '_', G).
% X3 (option modalites) : des événements en alternative (« s'il souffre ou s'il réfléchit », « whether he has fallen
% or is playing »)
fait(Ts, _, alternative(G, Vs)) :-
    option_surete(modalites),
    member(V1, Ts), V1 = t(S, I1, _, _, 'VERB', _, _, _, _, _), evenement_jeton(Ts, V1),
    findall(V, ( enfant(Ts, S, I1, conj, V2), V2 = t(_, I2, _, _, 'VERB', _, _, _, _, _), evenement_jeton(Ts, V2),
                 enfant(Ts, S, I2, cc, CC), CC = t(_, _, _, L, _, _, _, _, _, _), alternative_cc(L),
                 atomic_list_concat([v, S, I2], '_', V) ), Vs2),
    Vs2 \== [], atomic_list_concat([v, S, I1], '_', V0), sort([V0|Vs2], Vs),
    atomic_list_concat([g, S, I1], '_', G).
% « la figure est saint Pierre », « the saint is Jerome » : le sujet et le prédicat nominal désignent le même référent
fait(Ts, Ents, coref(E1, E2)) :-
    member(P, Ts), nominal(P), P = t(S, IP, _, _, _, _, _, _, _, _),
    enfant(Ts, S, IP, cop, _), enfant(Ts, S, IP, nsubj, Su),
    \+ copule_ecartee(Ts, Ents, P),
    entite_du_jeton(Ts, Ents, Su, E1), entite_du_jeton(Ts, Ents, P, E2), E1 \== E2,
    \+ coref_d_un_membre_ecarte(E1, E2).
% I-a et le conjoint corrigé de I-b (option identites ; section « L'identité » plus bas)
fait(Ts, Ents, coref(E1, E2)) :- coref_d_identite(Ts, Ents, E1, E2).
% l'apposition (« a short mantelet, a little cape », « Anna, Dido's sister ») : les deux noms désignent le même
% référent ; une coréférence établie (docs/PLAN_V1.md, C2.2)
fait(Ts, Ents, coref(E1, E2)) :-
    member(P, Ts), nominal(P), P = t(S, IP, _, _, _, _, _, _, _, _),
    enfant(Ts, S, IP, appos, A), nominal(A),
    entite_du_jeton(Ts, Ents, P, E1), entite_du_jeton(Ts, Ents, A, E2), E1 \== E2,
    \+ coref_d_un_membre_ecarte(E1, E2).
% X1 (docs/mesures/SURETE_LECTEUR.md) : un nombre dit (« two angels », « deux mains ») : un numéral cardinal
% (`nummod`) d'un nom ; seulement à partir de deux (« un » n'est pas un nombre dit : le guide du banc) ; un numéral
% qui ne se lit pas (« several », « quelques ») n'en donne aucun
fait(Ts, Ents, nombre(E, N)) :-
    option_surete(nombres),
    member(X, Ts), X = t(S, _, Fo, L, 'NUM', _, H, R, _, _), rel_de_base(R, nummod),
    jeton(Ts, S, H, Nn), nominal(Nn), entite_du_jeton(Ts, Ents, Nn, E),
    valeur_numerale(Fo, L, N), N >= 2.
% incompris : relations que l'analyseur n'a pas su nommer
fait(Ts, _, incompris(passage_de(T), analyse_incertaine)) :-
    member(T, Ts), T = t(_, _, _, _, _, _, _, R, _, _), memberchk(R, [dep, orphan, reparandum]).

% « une femme couronnée à côté d'un homme » : un participe passé épithète, sans objet ni complément d'agent, est une
% propriété du nom (le complément de lieu peut lui être rattaché par l'analyseur)
participe_epithete(Ts, T) :-
    T = t(S, I, _, _, 'VERB', _, _, R, _, _), rel_de_base(R, acl), trait(T, 'VerbForm', 'Part'),
    \+ trait(T, 'Tense', 'Pres'), \+ relative(Ts, T),
    \+ enfant(Ts, S, I, obj, _), \+ complement_d_agent(Ts, T, _).

a_complement(Ts, t(S, I, _, _, _, _, _, _, _, _)) :-
    enfant(Ts, S, I, R, _), memberchk(R, [obj, iobj, obl, nsubj, ccomp, xcomp]), !.

relative(Ts, t(S, I, _, _, _, _, _, R, _, _)) :-
    ( sub_atom(R, _, _, _, relcl) -> true ; enfant(Ts, S, I, nsubj, P), P = t(_, _, _, _, 'PRON', _, _, _, _, _) ), !.

% attribut : un adjectif ou un participe prédicat, avec un sujet et sans objet (« le lion est couché »)
attribut(Ts, T, Sujet) :-
    member(T, Ts), T = t(S, I, _, _, C, _, _, _, _, _), memberchk(C, ['ADJ', 'VERB']),
    \+ complement_d_agent(Ts, T, _),
    ( C == 'ADJ' ; enfant(Ts, S, I, cop, _) ; enfant(Ts, S, I, aux, _) ),
    \+ enfant(Ts, S, I, obj, _), \+ enfant(Ts, S, I, obl, _),
    \+ ( C == 'VERB', \+ trait(T, 'VerbForm', 'Part'), \+ trait(T, 'VerbForm', 'Ger') ),
    once(( enfant(Ts, S, I, nsubj, Sujet) )).

evenement_jeton(Ts, T) :-
    member(T, Ts), T = t(_, _, _, _, 'ADJ', _, _, _, _, _), complement_d_agent(Ts, T, _), \+ titre_retire(Ts, T).
evenement_jeton(Ts, T) :-
    member(T, Ts), T = t(_, _, _, L, 'VERB', _, _, R, _, _),
    \+ modal_verbe(L, _), \+ titre_retire(Ts, T),
    \+ ( rel_de_base(R, amod) ),
    \+ ( rel_de_base(R, acl), \+ a_complement(Ts, T), \+ relative(Ts, T) ),
    \+ participe_epithete(Ts, T),
    \+ attribut(Ts, T, _).

role_de(Ts, Ents, T, Role, E) :-
    T = t(S, I, _, _, _, _, H, R, _, _),
    (   enfant(Ts, S, I, R0, X), R0 \== case,
        X = t(_, IX, _, _, _, _, _, RX, _, _),
        role_syntaxique(Ts, T, RX, S, IX, Role),
        referent(Ts, Ents, X, E)
    ;   rel_de_base(R, acl), \+ relative(Ts, T),
        jeton(Ts, S, H, N), entite_du_jeton(Ts, Ents, N, E),
        (   ( trait(T, 'Tense', 'Past') ; trait(T, 'Voice', 'Pass') ) -> Role = patient ; Role = agent )
    ).

role_syntaxique(Ts, V, nsubj, _, _, Role) :- ( complement_d_agent(Ts, V, _) -> Role = patient ; Role = agent ).
role_syntaxique(_, _, 'nsubj:pass', _, _, patient).
role_syntaxique(_, _, obj, _, _, patient).
role_syntaxique(_, _, iobj, _, _, destinataire).
role_syntaxique(_, _, 'obl:agent', _, _, agent).
role_syntaxique(Ts, V, RX, S, IX, Role) :-
    rel_de_base(RX, obl), RX \== 'obl:agent',
    enfant(Ts, S, IX, case, C), C = t(_, _, _, L, _, _, _, _, _, _),
    (   agent_case(L), ( passif(Ts, V) ; complement_d_agent(Ts, V, _) ) -> Role = agent
    ;   instrument_case(L) -> Role = instrument
    ;   lieu_case(L) -> Role = lieu
    ), !.

% un complément d'agent : « obl:agent », ou « par »/« by » d'un prédicat passif ou adjectival (« is slain by »)
complement_d_agent(Ts, V, X) :-
    V = t(S, I, _, _, C, _, _, _, _, _),
    (   enfant(Ts, S, I, X), X = t(_, _, _, _, _, _, _, 'obl:agent', _, _)
    ;   enfant(Ts, S, I, obl, X), X = t(_, IX, _, _, _, _, _, _, _, _),
        enfant(Ts, S, IX, case, Ca), Ca = t(_, _, _, L, _, _, _, _, _, _), agent_case(L),
        ( C == 'ADJ' ; passif(Ts, V) ; enfant(Ts, S, I, cop, _) )
    ), !.

passif(Ts, V) :-
    V = t(S, I, _, _, _, _, _, _, _, _),
    ( trait(V, 'Voice', 'Pass') ; enfant(Ts, S, I, 'aux:pass', _) ; enfant(Ts, S, I, aux, A), A = t(_, _, _, _, _, _, _, 'aux:pass', _, _) ), !.

% --- Qualificatifs --------------------------------------------------------------------------------------------------

qualifier(Ts, Ents, Fs0, Fs) :-
    findall(A, ( member(F, Fs0), id_assertion(F, A) ), As0), sort(As0, As),
    findall(Q, ( member(A, As), qualificatif(Ts, Ents, Fs0, A, Q) ), Qs),
    append(Fs0, Qs, Fs).

id_assertion(entite(E, _, _), E).
id_assertion(evenement(V, _, _), V).
id_assertion(nom(A, _, _, _), A).
id_assertion(propriete(A, _, _, _), A).
id_assertion(relation(A, _, _, _, _), A).

qualificatif(Ts, Ents, Fs, A, polarite(A, Pol)) :- ( nie(Ts, Ents, Fs, A) -> Pol = neg ; Pol = pos ).
qualificatif(Ts, Ents, Fs, A, modalite(A, Mod)) :-
    (   dans_un_conjoint_non_affirme(Ents, Fs, A), \+ nie(Ts, Ents, Fs, A)   % 0.14 (2) : non_affirme, même sur l'adverbe modal
    ->  Mod = non_affirme
    ;   modalise(Ts, Ents, Fs, A, M) -> Mod = M
    ;   dans_une_identite_niee(Ents, Fs, A), \+ nie(Ts, Ents, Fs, A)     % I-b : la modalité seule ; ni polarité, ni assertion niée
    ->  Mod = non_affirme
    ;   Mod = affirme
    ).
qualificatif(Ts, Ents, Fs, A, portee(A, Por)) :- ( porte(Ts, Ents, Fs, A, P) -> Por = P ; Por = represente ).
qualificatif(Ts, Ents, Fs, A, enonciateur(A, En)) :-
    ( option_surete(citations), cite(Ts, Ents, Fs, A, Src) -> En = cite(Src) ; En = auteur ).

% X2, les sources citées : « according to Vasari, … », « selon Vasari, … » : ce qui dépend du verbe que la citation
% complète est énoncé par la source (le guide : `enonciateur`), sauf la source elle-même
cite(Ts, Ents, Fs, A, Src) :-
    jeton_de_assertion(Ts, Ents, Fs, A, T0),
    (   memberchk(nom(A, E, _, _), Fs) -> member(ent(E, _, _, T, _), Ents) ; T = T0 ),
    T = t(S, _, _, _, _, _, _, _, _, _),
    member(X, Ts), X = t(S, IX, _, _, _, _, HX, RX, _, _), nominal(X), rel_de_base(RX, obl),
    citation(Ts, X), HX > 0,
    dans_le_sous_arbre(Ts, T, HX), \+ dans_le_sous_arbre(Ts, T, IX),
    source_citee(Ts, Ents, X, Src), !.

% la préposition de citation : « selon », « according (to) » (les seules du guide : « according to Vasari »)
citation(Ts, t(S, I, _, _, _, _, _, _, _, _)) :-
    enfant(Ts, S, I, case, C), C = t(_, _, Fo, _, _, _, _, _, _, _), downcase_atom(Fo, F),
    memberchk(F, [selon, according]), !.

% la source : son nom propre s'il en a un, sinon le lemme de sa tête (« la légende », « the text »)
source_citee(_, Ents, X, Src) :-
    (   member(ent(_, _, Ns, _, Ms), Ents), memberchk(X, Ms), Ns \== []
    ->  findall(Fo, member(t(_, _, Fo, _, _, _, _, _, _, _), Ns), Fos), atomic_list_concat(Fos, ' ', Src)
    ;   X = t(_, _, _, Src, _, _, _, _, _, _)
    ).

% T est dans le sous-arbre du jeton I (de la même phrase), I compris
dans_le_sous_arbre(_, t(_, I, _, _, _, _, _, _, _, _), I) :- !.
dans_le_sous_arbre(Ts, t(S, _, _, _, _, _, H, _, _, _), I) :- H > 0, jeton(Ts, S, H, P), dans_le_sous_arbre(Ts, P, I).

jeton_de_assertion(_, Ents, Fs, A, T) :-
    (   member(ent(A, _, _, T, _), Ents) -> true
    ;   memberchk(evenement(A, _, passage_de(T)), Fs) -> true
    ;   memberchk(propriete(A, _, _, passage_de(T)), Fs) -> true
    ;   memberchk(relation(A, _, _, _, passage_de(T)), Fs) -> true
    ;   memberchk(nom(A, E, _, _), Fs), member(ent(E, _, _, T, _), Ents) -> true
    ).

% négation
nie(Ts, Ents, Fs, A) :-
    jeton_de_assertion(Ts, Ents, Fs, A, T0),
    (   memberchk(nom(A, E, _, _), Fs) -> member(ent(E, _, _, T, _), Ents) ; T = T0 ),
    nie_jeton(Ts, Ents, Fs, T), !.

nie_jeton(Ts, _, _, T) :-
    T = t(S, I, _, _, _, _, _, _, _, _),
    (   % X3 (option negations) : un groupe nominal nié par « not », « pas » (« only the bone is drawn, not the body »)
        option_surete(negations), nominal(T), enfant(Ts, S, I, advmod, N), N = t(_, _, _, LN, _, _, _, _, _, _),
        negation_nominale(LN)
    ;   enfant(Ts, S, I, det, D), D = t(_, _, _, L, _, _, _, _, _, _), negation_det(L)
    ;   enfant(Ts, S, I, case, C), C = t(_, _, _, L, _, _, _, _, _, _), negation_case(L)
    ;   enfant(Ts, S, I, cc, C), C = t(_, _, _, L, _, _, _, _, _, _), negation_cc(L)
    ;   enfant(Ts, S, I, J), J = t(_, _, Fo, _, _, _, _, RJ, _, _), rel_de_base(RJ, RBJ),
        memberchk(RBJ, [amod, acl, appos, xcomp]), downcase_atom(Fo, FJ), negation_adj(FJ)
    ;   T = t(_, _, _, _, _, _, H, _, _, _), H > 0, jeton(Ts, S, H, P), P = t(_, _, FoP, _, _, _, _, _, _, _),
        downcase_atom(FoP, FP), negation_adj(FP)
    ;   argument_d_un_evenement_nie(Ts, T)
    ;   verbe_nie(Ts, T)
    ;   presence_niee(Ts, T)
    ), !.

% l'objet d'un verbe nié n'est pas affirmé (« l'ange ne tient pas d'épée ») : il est nié (décision D8)
% l'objet d'un verbe nié n'est nié que par la construction qui nie son existence (décision D8) : « pas de X »,
% « pas d'épée » (déterminant ou préposition « de » sous la négation), « not … any X » ; sinon il n'est que non affirmé
% (« il ne regarde pas le livre » ne nie pas le livre) : voir argument_non_affirme/2
argument_d_un_evenement_nie(Ts, T) :-
    argument_d_un_verbe_nie(Ts, T),
    T = t(S, I, _, _, _, _, _, _, _, _),
    (   enfant(Ts, S, I, case, C), C = t(_, _, _, L, _, _, _, _, _, _), memberchk(L, [de, 'd\''])
    ;   enfant(Ts, S, I, det, D), D = t(_, _, Fo, L, _, _, _, _, _, _), downcase_atom(Fo, F),
        ( memberchk(L, [any, de]) ; memberchk(F, [de, 'd\'']) )
    ), !.

argument_d_un_verbe_nie(Ts, T) :-
    T = t(S, _, _, _, _, _, H, R, _, _), rel_de_base(R, RB),
    ( memberchk(RB, [obj, iobj, obl]) ; R == 'nsubj:pass' ),          % le sujet actif reste affirmé
    jeton(Ts, S, H, V), verbe_nie(Ts, V),
    \+ predicat_d_identite(V).                                        % I-c : la copule de l'identité n'est pas un verbe nié

argument_non_affirme(Ts, T) :- argument_d_un_verbe_nie(Ts, T), \+ argument_d_un_evenement_nie(Ts, T).

verbe_nie(Ts, T) :-
    T = t(S, I, _, _, 'VERB', _, _, _, _, _),
    enfant(Ts, S, I, advmod, N), N = t(_, _, _, L, _, _, _, _, _, _), negation_adv(L).

% un prédicat de présence nié nie ce qu'il présente : son sujet (intransitif, passif, adjectif) ou son objet
presence_niee(Ts, T) :-
    T = t(S, _, _, _, _, _, H, R, _, _),
    rel_de_base(R, RB), memberchk(RB, [nsubj, obj]),
    jeton(Ts, S, H, P), P = t(_, IP, _, LP, _, _, _, _, _, _), presence(LP),
    enfant(Ts, S, IP, advmod, N), N = t(_, _, _, L, _, _, _, _, _, _), negation_adv(L),
    (   RB == obj -> true ; \+ enfant(Ts, S, IP, obj, _), \+ sujet_d_un_partitif_corrige(T) ).

% modalité : sur l'événement, sur ses compléments (patient, thème, identité « comme », « as »), sur un nom
modalise(Ts, Ents, Fs, A, M) :-
    jeton_de_assertion(Ts, Ents, Fs, A, T0),
    (   memberchk(nom(A, E, _, _), Fs) -> member(ent(E, _, _, T, _), Ents) ; T = T0 ),
    modalite_jeton(Ts, T, M), !.
% R-ANT (décision de l'orchestrateur du 07/12, D1 (a), docs/ASSERTIONS.md) : l'événement dont le verbe porte une marque
% d'antériorité est `anterieur`, sauf si une autre modalité le qualifie déjà (E4 : la clause ci-dessus passe d'abord et
% ne laisse ici que l'événement `affirme`). La marque est lue sur le jeton de l'événement lui-même, et ici seulement :
% modalite_jeton/3 ne la connaît pas, donc aucun dépendant ne l'hérite (E3). Elle ne nie jamais (E2) : la polarité
% reste celle du texte.
modalise(Ts, _, Fs, A, anterieur) :-
    memberchk(evenement(A, _, passage_de(T)), Fs),
    evenement_anterieur(Ts, T), !.

% Le verbe T d'un événement est antérieur (D1 (a)) par une marque qui lui est propre, ou, s'il est un conjoint sans
% groupe verbal propre, par la marque de sa tête (R4). Hors des subordonnées « after » / « après », jamais sous un passif
% parfait (« has been V-ed », « a été V-é », « ayant été V-é », D1) ni pour « être » + participe (D5) :
%   - T est un participe passé actif sous « having » ou « had » (en), « ayant », « avoir » (infinitif passé), « avait »
%     ou « eut » (plus-que-parfait, passé antérieur) (fr), ou un participe présent sous « had been » / « having been »
%     (plus-que-parfait progressif, R3 : « been » n'y est pas un passif) ; le parfait présent (has/have, a/ont) n'est pas
%     marqué ;
%   - T est le verbe d'une subordonnée introduite par « after » / « après », passif parfait compris (précision 3), sauf
%     s'il est un présent fini (D6, R2) : lui-même (« After X draws … »), ou par un auxiliaire fini au présent autre que
%     « have » / « avoir » (« is dancing », « is drawn », « est retiré ») ; « has drawn » reste marqué.
evenement_anterieur(Ts, T) :- marque_propre(Ts, T), !.
evenement_anterieur(Ts, T) :- conjoint_sans_groupe_propre(Ts, T, H), evenement_anterieur(Ts, H), !.

marque_propre(Ts, T) :-
    T = t(S, I, _, _, 'VERB', _, _, _, _, _),
    (   \+ passif_parfait(Ts, T),
        (   trait(T, 'VerbForm', 'Part'), \+ trait(T, 'Tense', 'Pres'), \+ passif(Ts, T),
            enfant(Ts, S, I, aux, A), auxiliaire_d_anteriorite(A)
        ;   participe_progressif(T), \+ passif(Ts, T),
            enfant(Ts, S, I, aux, B), forme_de(B, been),
            enfant(Ts, S, I, aux, A), auxiliaire_d_anteriorite(A)
        )
    ;   enfant(Ts, S, I, mark, M), M = t(_, _, Fo, _, _, _, _, _, _, _), downcase_atom(Fo, F),
        memberchk(F, [after, 'après', 'apres']),
        \+ present_fini(Ts, T)
    ), !.

% R4 : un verbe conjoint (`conj`) qui n'a ni auxiliaire propre ni sujet propre, et de même forme verbale et de même temps
% que sa tête, partage le groupe verbal de celle-ci (« having danced and sung », « After X drew the nail and lowered the
% body ») ; un conjoint dont la forme finie diffère de celle de sa tête (« Salome, having danced, receives ») est lu pour
% lui-même. Ce n'est pas un héritage au sens d'E3 : advcl, obj, obl, xcomp et ccomp ne sont pas concernés.
conjoint_sans_groupe_propre(Ts, T, Hd) :-
    T = t(S, I, _, _, 'VERB', _, H, R, _, _), H > 0, rel_de_base(R, conj),
    \+ enfant(Ts, S, I, aux, _), \+ enfant(Ts, S, I, nsubj, _), \+ enfant(Ts, S, I, csubj, _),
    jeton(Ts, S, H, Hd), Hd = t(_, _, _, _, 'VERB', _, _, _, _, _),
    \+ ( member(N, ['VerbForm', 'Tense']), trait(T, N, V1), trait(Hd, N, V2), V1 \== V2 ).

% un présent fini (D6) : T lui-même, ou un auxiliaire fini au présent autre que « have » / « avoir » (« is dancing »)
present_fini(_, T) :- trait(T, 'VerbForm', 'Fin'), trait(T, 'Tense', 'Pres'), !.
present_fini(Ts, T) :-
    T = t(S, I, _, _, _, _, _, _, _, _), enfant(Ts, S, I, aux, A), A = t(_, _, _, L, _, _, _, _, _, _),
    \+ memberchk(L, [have, avoir]), trait(A, 'VerbForm', 'Fin'), trait(A, 'Tense', 'Pres'), !.

participe_progressif(T) :- trait(T, 'VerbForm', 'Ger'), !.
participe_progressif(T) :- trait(T, 'VerbForm', 'Part'), trait(T, 'Tense', 'Pres').

forme_de(t(_, _, Fo, _, _, _, _, _, _, _), F) :- downcase_atom(Fo, F).

% « having », « had » ; « ayant », « avoir » (infinitif passé), « avait », « avaient », « eut » : la forme de l'auxiliaire
% « avoir » / « have » qui marque l'antériorité (pas has/have/a/ont, ni les futurs et conditionnels)
auxiliaire_d_anteriorite(A) :-
    A = t(_, _, _, L, _, _, _, _, _, _), memberchk(L, [have, avoir]),
    (   trait(A, 'VerbForm', 'Ger') ; trait(A, 'VerbForm', 'Part') ; trait(A, 'VerbForm', 'Inf'), L == avoir
    ;   trait(A, 'VerbForm', 'Fin'), trait(A, 'Tense', 'Past')
    ;   trait(A, 'VerbForm', 'Fin'), L == avoir, trait(A, 'Tense', 'Imp')
    ), !.

% un passif parfait : un auxiliaire « have » / « avoir » sous un passif (« has been drawn », « a été retiré ») ; « been »
% sous un participe présent est un progressif (« had been dancing »), non un passif (R3)
passif_parfait(Ts, T) :-
    T = t(S, I, _, _, _, _, _, _, _, _),
    (   passif(Ts, T)
    ;   \+ participe_progressif(T),
        enfant(Ts, S, I, X), forme_de(X, F), memberchk(F, [been, 'été'])
    ),
    enfant(Ts, S, I, aux, A), A = t(_, _, _, L, _, _, _, _, _, _), memberchk(L, [have, avoir]), !.

modalite_jeton(Ts, T, non_affirme) :- argument_non_affirme(Ts, T), !.
% X3 (option modalites) : le contenu d'une question indirecte (« whether he has fallen or is playing », « s'il souffre
% ou s'il réfléchit ») et ce que dit une proposition complément d'un verbe nié (« what passes between them cannot be
% read ») ne sont pas affirmés (le guide : `non_affirme`, « le contenu d'une question »)
modalite_jeton(Ts, T, non_affirme) :- option_surete(modalites), dans_un_contenu_non_affirme(Ts, T), !.
% X3 : un être dont seule l'existence est modalisée (« où apparaissait peut-être la terre ») : le sujet d'un verbe de
% présence modalisé prend sa modalité
modalite_jeton(Ts, T, M) :-
    option_surete(modalites),
    T = t(S, _, _, _, _, _, H, R, _, _), H > 0, rel_de_base(R, nsubj),
    jeton(Ts, S, H, V), V = t(_, IV, _, LV, _, _, _, _, _, _), ( presence(LV) ; existence(LV) ),
    (   enfant(Ts, S, IV, advmod, X), X = t(_, _, _, L, _, _, _, _, _, _), modal_adv(L, M)
    ;   enfant(Ts, S, IV, aux, X), X = t(_, _, _, L, _, _, _, _, _, _), modal_verbe(L, M)
    ), !.
modalite_jeton(Ts, T, M) :-
    T = t(S, I, _, _, _, _, H, R, _, _),
    (   enfant(Ts, S, I, advmod, X), X = t(_, _, _, L, _, _, _, _, _, _), modal_adv(L, M)
    ;   enfant(Ts, S, I, aux, X), X = t(_, _, _, L, _, _, _, _, _, _), modal_verbe(L, M)
    ;   H > 0, jeton(Ts, S, H, P), P = t(_, _, _, LP, _, _, _, _, _, _), rel_de_base(R, RB),
        (   memberchk(RB, [xcomp, ccomp]), modal_verbe(LP, M)
        ;   memberchk(RB, [obj, xcomp, ccomp, obl, advcl]), modalite_jeton(Ts, P, M)
        ;   RB == nsubj, enfant(Ts, S, H, 'aux:pass', _), modalite_jeton(Ts, P, M)
        ;   memberchk(RB, ['nsubj:pass']), modalite_jeton(Ts, P, M)
        )
    ), !.

dans_un_contenu_non_affirme(Ts, T) :-
    T = t(S, I, _, _, _, _, _, _, _, _),
    member(V, Ts), V = t(S, IV, _, _, 'VERB', _, HV, RV, _, _),
    (   enfant(Ts, S, IV, mark, Mk), Mk = t(_, _, FoM, _, _, _, _, _, _, _), downcase_atom(FoM, FM),
        memberchk(FM, [whether, if, si, 's\'', 's’'])
    ;   rel_de_base(RV, RBV), memberchk(RBV, [ccomp, csubj, xcomp]), HV > 0, jeton(Ts, S, HV, P),
        verbe_nie_ou_impossible(Ts, P)
    ;   % la double négation (décision du 27/11) : l'événement dont le sujet est nié par « no », « aucun »
        enfant(Ts, S, IV, nsubj, Su), Su = t(_, ISu, _, _, _, _, _, _, _, _),
        enfant(Ts, S, ISu, det, D), D = t(_, _, _, LD, _, _, _, _, _, _), negation_det(LD), T == V
    ),
    dans_le_sous_arbre(Ts, T, IV), I \== HV, !.
% un verbe nié (« ne … pas », « not », « cannot »)
verbe_nie_ou_impossible(Ts, P) :- verbe_nie(Ts, P), !.
verbe_nie_ou_impossible(Ts, t(S, I, _, _, 'VERB', _, _, _, _, _)) :-
    enfant(Ts, S, I, aux, A), A = t(_, IA, _, _, _, _, _, _, _, _),
    ( enfant(Ts, S, IA, advmod, N) ; enfant(Ts, S, I, advmod, N) ), N = t(_, _, _, L, _, _, _, _, _, _), negation_adv(L), !.

% portée : ce qui dépend de « d'après », « after » est une autre œuvre ; un matériau, l'œuvre elle-même
porte(Ts, Ents, Fs, A, P) :-
    jeton_de_assertion(Ts, Ents, Fs, A, T0),
    (   memberchk(nom(A, E, _, _), Fs) -> member(ent(E, _, _, T, _), Ents)
    ;   memberchk(propriete(A, E, _, _), Fs) -> member(ent(E, _, _, T, _), Ents)
    ;   T = T0
    ),
    portee_jeton(Ts, T, P), !.
% X2 (option portees) : la portée dite par le discours sur l'œuvre ; pas pour une relation (« le centre de la
% composition » est une relation de l'image : sa portée n'est pas celle de son complément)
porte(Ts, Ents, Fs, A, P) :-
    option_surete(portees), \+ memberchk(relation(A, _, _, _, _), Fs),
    jeton_de_assertion(Ts, Ents, Fs, A, T0),
    (   memberchk(nom(A, E, _, _), Fs) -> member(ent(E, _, _, T, _), Ents)
    ;   memberchk(propriete(A, E, _, _), Fs) -> member(ent(E, _, _, T, _), Ents)
    ;   T = T0
    ),
    portee_du_discours(Ts, T, P), !.

% le support de l'œuvre (album, folio, recto, reliure, étiquette…) : une phrase dont la racine ou le sujet est un
% support parle de l'objet, pas de l'image ; un nom complément d'un support aussi (« le dos de l'album ») ; une
% technique introduite par « à »/« au » (« à la plume », « à la pierre noire », « au lavis ») (jugement J2)
support(album). support(carnet). support(folio). support(feuillet). support(recto). support(verso). support(reliure).
support(cartonnage). support(plat). support(gaine). support(étiquette). support(annotation). support(monture).
support(montage). support('passe-partout'). support(encadrement). support(filigrane). support(couverture).
support(page). support(planche). support(numéro). support(inventaire). support(cachet). support(marque).
technique(plume). technique(pierre). technique(sanguine). technique(lavis). technique(fusain). technique(mine).
technique(graphite). technique(crayon). technique(pinceau). technique(burin). technique(pointe). technique(rehaut).
technique(craie). technique(encre). technique(aquarelle). technique(gouache). technique(pastel). technique(huile).

phrase_de_support(Ts, S) :-
    member(R, Ts), R = t(S, _, _, LR, _, _, 0, _, _, _),
    (   support(LR) -> true
    ;   R = t(_, IR, _, _, _, _, _, _, _, _), enfant(Ts, S, IR, nsubj, X), X = t(_, _, _, LX, _, _, _, _, _, _), support(LX)
    ), !.

portee_jeton(Ts, T, oeuvre) :-
    T = t(S, I, _, L, _, _, H, _, _, _),
    (   phrase_de_support(Ts, S)
    ;   support(L)
    ;   technique(L), enfant(Ts, S, I, case, C), C = t(_, _, _, LC, _, _, _, _, _, _), memberchk(LC, ['à', au, aux, en])
    ;   H > 0, jeton(Ts, S, H, Par), Par = t(_, _, _, LP, _, _, _, _, _, _), support(LP)
    ), !.
portee_jeton(Ts, T, P) :-
    T = t(S, I, _, L, _, _, H, _, _, _),
    (   enfant(Ts, S, I, case, C), C = t(_, IC, _, LC, _, _, _, _, _, _),
        ( autre_oeuvre_case(LC) ; enfant(Ts, S, IC, fixed, Fx), Fx = t(_, _, _, LF, _, _, _, _, _, _), autre_oeuvre_case(LF) )
    ->  P = autre_oeuvre
    ;   materiau(L) -> P = oeuvre
    ;   H > 0, jeton(Ts, S, H, Par), nominal(Par), portee_jeton(Ts, Par, P), P == autre_oeuvre
    ).

% X2 (option portees) : la portée dite par le discours sur l'œuvre, d'après le guide du banc (docs/BANC_GRAPHES.md,
% « portee » et décisions du 27/11 : « le peintre a la portée histoire, ses actes sur l'image la portée oeuvre » ;
% H1 : un texte qui accompagne l'œuvre, `oeuvre` ; H2 : la notice, `non_ancre`) :
%   - l'auteur de l'œuvre, désigné (« le peintre », « the artist ») : `histoire` ;
%   - l'œuvre elle-même, désignée (« l'image », « this engraving », « la composition ») : `oeuvre` ; une création au
%     sens de K (WordNet : creation ; WOLF : création), hors de l'objet d'une action de figure (« il tient le livre ») ;
%   - le spectateur, la notice, le catalogue, l'historien : `non_ancre` ;
%   - un événement dont l'auteur ou l'œuvre est le sujet (« the painter places … », « the composition leads … ») :
%     `oeuvre` ; dont la notice est le sujet : `non_ancre`.
% « Désigné » : un déterminant défini, démonstratif ou possessif ; une mention indéfinie (« un peintre à son
% chevalet ») est une figure de la scène. Option doute (approche C) : les mêmes règles, et aussi les parties du plan de
% l'image (le premier plan, le fond : le cadre spatial) et la légende, `oeuvre`.
portee_du_discours(Ts, T, non_ancre) :- nominal(T), complement_d_un_style(Ts, T), !.
portee_du_discours(Ts, T, P) :- nominal(T), \+ propre(T), portee_nominale(Ts, T, P), !.
portee_du_discours(Ts, T, P) :-
    T = t(S, I, _, _, C, _, _, _, _, _), memberchk(C, ['VERB', 'ADJ']),
    (   enfant(Ts, S, I, nsubj, X) ; complement_d_agent(Ts, T, X) ),
    nominal(X), \+ propre(X), portee_nominale(Ts, X, P0),
    ( memberchk(P0, [histoire, oeuvre]) -> P = oeuvre ; P = P0 ), !.

portee_nominale(Ts, T, histoire) :- auteur_de_l_oeuvre(T), designe(Ts, T), !.
portee_nominale(Ts, T, oeuvre) :-
    ( option_surete(certain) -> l_oeuvre_certaine(T) ; l_oeuvre(T) ),
    designe(Ts, T), \+ objet_d_une_action_de_figure(Ts, T), !.
portee_nominale(Ts, T, oeuvre) :- sujet_d_une_figuration(Ts, T), !.
% le contenant de la scène (« Dans une gravure fantastique, … ») : une œuvre de façon certaine dans K (toutes ses
% lectures ; « dans un paysage », « on the ground » ne disent pas l'œuvre) ; avec l'option doute, possible suffit
portee_nominale(Ts, T, oeuvre) :-
    contenant_de_la_scene(Ts, T), ( option_surete(doute) -> l_oeuvre(T) ; l_oeuvre_certaine(T) ), !.
portee_nominale(_, t(_, _, _, L, _, _, _, _, _, _), non_ancre) :- discours_sur_l_oeuvre(L), !.
portee_nominale(Ts, T, oeuvre) :-
    option_surete(doute), T = t(_, _, _, L, _, _, _, _, _, _),
    ( cadre_spatial(L) ; texte_de_l_oeuvre(L), designe(Ts, T) ), !.

% le complément du nom d'un style (« à la manière de Poussin », nom propre compris) : non ancré comme lui
complement_d_un_style(Ts, t(S, _, _, _, _, _, H, R, _, _)) :-
    H > 0, rel_de_base(R, nmod), jeton(Ts, S, H, P), P = t(_, _, _, LP, _, _, _, _, _, _), style(LP), !.

% l'auteur : le praticien d'une technique de l'image (peindre, sculpter, photographier, graver, dessiner, illustrer,
% enluminer), ou un hyponyme dans K (« miniaturist » : painter) ; « artist » / « artiste » seulement comme mot (ses
% hyponymes dans K comprennent les musiciens, qui sont des figures)
auteur_de_l_oeuvre(t(_, _, _, L, _, _, _, _, _, _)) :-
    b_getval(interpretation_langue, La),
    (   memberchk(La-L, [en-artist, fr-artiste]) -> true
    ;   praticien(La, A), ( L == A -> true ; lien_lexical(La, L, A) )
    ), !.
praticien(en, A) :- member(A, [painter, sculptor, photographer, engraver, draftsman, draughtsman, illustrator, illuminator]).
praticien(fr, A) :- member(A, [peintre, sculpteur, photographe, graveur, dessinateur, illustrateur, enlumineur]).

% l'œuvre : une création, une représentation ou une œuvre d'art (art) dans K (WOLF n'a « tableau » que sous art) ;
% et les mots que le guide nomme pour l'objet matériel (la toile, le panneau, l'état, la technique, le cadre), pour la
% composition et pour le titre
l_oeuvre(t(_, _, _, L, _, _, _, _, _, _)) :-
    b_getval(interpretation_langue, La),
    (   mot_de_l_objet(La, L) -> true
    ;   ancre_de_l_oeuvre(La, A), lien_lexical(La, L, A)
    ), !.
l_oeuvre_certaine(t(_, _, _, L, _, _, _, _, _, _)) :-
    b_getval(interpretation_langue, La),
    (   mot_de_l_objet(La, L) -> true
    ;   ancre_de_l_oeuvre(La, A), lien_lexical_certain(La, L, A)
    ), !.
ancre_de_l_oeuvre(La, A) :- member(La-A, [en-creation, en-representation, en-art, fr-création, fr-représentation, fr-art]).
mot_de_l_objet(en, L) :- memberchk(L, [canvas, panel, sheet, state, technique, frame, composition, work, artwork, title]).
mot_de_l_objet(fr, L) :- memberchk(L, [toile, panneau, feuille, état, technique, cadre, composition, œuvre, titre]).

% ce qui parle de l'œuvre sans être figuré (guide : `non_ancre`, « biographie, style, jugement » ; H2 : la notice)
discours_sur_l_oeuvre(L) :- style(L), !.
discours_sur_l_oeuvre(L) :- memberchk(L, [viewer, spectator, beholder, catalogue, catalog, historian, scholar, critic,
    spectateur, notice, historien, critique]).
% le style (le guide : `non_ancre`)
style(L) :- memberchk(L, [manière, style, manner, façon]).
% le texte qui accompagne l'œuvre (H1) : approche C seulement (« legend », « légende » est aussi un récit)
texte_de_l_oeuvre(L) :- memberchk(L, [caption, legend, label, légende, cartel]).

designe(Ts, t(S, I, _, _, _, _, _, _, _, _)) :-
    (   enfant(Ts, S, I, det, D), D = t(_, _, Fo, L, _, Tr, _, _, _, _), downcase_atom(Fo, F),
        (   memberchk('Definite'='Def', Tr) ; memberchk('PronType'='Dem', Tr) ; memberchk('Poss'='Yes', Tr)
        ;   memberchk(F, [the, this, that, these, those, le, la, les, 'l\'', 'l’', ce, cet, cette, ces])
        ;   memberchk(L, [the, this, le, ce, son, sa, ses, his, her, its, their])
        )
    ;   enfant(Ts, S, I, 'nmod:poss', _)
    ), !.

% « Une affiche montre une jeune femme », « An anatomical plate shows a nude » : le sujet d'un verbe de figuration
% employé transitivement, sans destinataire (« elle lui montre le livre » est une action de figure), est l'image
sujet_d_une_figuration(Ts, t(S, _, _, _, _, _, H, R, _, _)) :-
    H > 0, rel_de_base(R, nsubj), R \== 'nsubj:pass',
    jeton(Ts, S, H, V), V = t(_, IV, _, LV, 'VERB', _, _, _, _, _), verbe_de_figuration(LV),
    enfant(Ts, S, IV, obj, _), \+ enfant(Ts, S, IV, iobj, _), \+ destinataire_oblique(Ts, S, IV), !.
verbe_de_figuration(L) :- memberchk(L, [représenter, montrer, dépeindre, illustrer, depict, represent, show, portray,
    illustrate]).
destinataire_oblique(Ts, S, IV) :-
    enfant(Ts, S, IV, obl, X), X = t(_, IX, _, _, _, _, _, _, _, _),
    enfant(Ts, S, IX, case, C), C = t(_, _, _, LC, _, _, _, _, _, _), memberchk(LC, ['à', to]), !.
% « Dans une gravure fantastique, … », « dessinée sur la feuille », « in this painting » : le contenant de la scène
contenant_de_la_scene(Ts, t(S, I, _, _, _, _, H, R, _, _)) :-
    H > 0, rel_de_base(R, obl), jeton(Ts, S, H, V), V = t(_, _, _, _, C, _, _, _, _, _), memberchk(C, ['VERB', 'ADJ']),
    enfant(Ts, S, I, case, Ca), Ca = t(_, _, _, LC, _, _, _, _, _, _), memberchk(LC, [dans, sur, in, on]), !.

objet_d_une_action_de_figure(Ts, t(S, _, _, _, _, _, H, R, _, _)) :-
    H > 0, rel_de_base(R, RB), memberchk(RB, [obj, obl, iobj]),
    jeton(Ts, S, H, V), V = t(_, _, _, LV, _, _, _, _, _, _), action_de_figure(LV), !.

% un lien de L vers A dans K (connaissances_en / connaissances_fr) ; possible suffit (la polysémie rend « image »,
% « picture » seulement possibles) : la règle rend non admissible, elle n'établit rien
lien_lexical(La, L, A) :-
    k_langue(La, K),
    (   once(K:sens(_, _, _)) -> true
    ;   throw(error(existence_error(connaissances, K), option_surete(portees)))
    ),
    once(satisfaction:lien_pos(K, n, L, A, _)).
lien_lexical_certain(La, L, A) :-
    k_langue(La, K),
    (   once(K:sens(_, _, _)) -> true
    ;   throw(error(existence_error(connaissances, K), option_surete(portees)))
    ),
    satisfaction:lien_pos_certain(K, n, L, A).
k_langue(en, connaissances_en). k_langue(fr, connaissances_fr).

% X1 : la valeur d'un numéral : en chiffres, ou un nombre cardinal en lettres (la classe grammaticale fermée des
% numéraux simples ; un composé « vingt-deux » n'est pas lu)
valeur_numerale(Fo, _, N) :- atom_number(Fo, N), integer(N), !.
valeur_numerale(Fo, L, N) :- downcase_atom(Fo, F), ( cardinal(F, N) -> true ; cardinal(L, N) ), !.
cardinal(one, 1). cardinal(two, 2). cardinal(three, 3). cardinal(four, 4). cardinal(five, 5). cardinal(six, 6).
cardinal(seven, 7). cardinal(eight, 8). cardinal(nine, 9). cardinal(ten, 10). cardinal(eleven, 11). cardinal(twelve, 12).
cardinal(thirteen, 13). cardinal(fourteen, 14). cardinal(fifteen, 15). cardinal(sixteen, 16). cardinal(seventeen, 17).
cardinal(eighteen, 18). cardinal(nineteen, 19). cardinal(twenty, 20). cardinal(thirty, 30). cardinal(forty, 40).
cardinal(fifty, 50). cardinal(hundred, 100). cardinal(thousand, 1000).
cardinal(un, 1). cardinal(une, 1). cardinal(deux, 2). cardinal(trois, 3). cardinal(quatre, 4). cardinal(cinq, 5).
cardinal(six, 6). cardinal(sept, 7). cardinal(huit, 8). cardinal(neuf, 9). cardinal(dix, 10). cardinal(onze, 11).
cardinal(douze, 12). cardinal(treize, 13). cardinal(quatorze, 14). cardinal(quinze, 15). cardinal(seize, 16).
cardinal(vingt, 20). cardinal(trente, 30). cardinal(quarante, 40). cardinal(cinquante, 50). cardinal(cent, 100).
cardinal(mille, 1000).

% --- Passages -------------------------------------------------------------------------------------------------------

% les termes passage_de(T) et passage_nom(Ns) deviennent des identifiants de passage, chacun avec ses positions
passages(_, _, Fs0, Ps) :-
    findall(X, ( member(F, Fs0), sous_terme_passage(F, X) ), Xs0), sort(Xs0, Xs),
    findall(passage(Id, D, Fin), ( member(X, Xs), id_passage(X, Id), bornes(X, D, Fin) ), Ps0),
    sort(Ps0, Ps).

sous_terme_passage(F, X) :- F =.. [_|Args], member(X, Args), compound(X), X =.. [N|_], memberchk(N, [passage_de, passage_nom]).

bornes(passage_de(t(_, _, _, _, _, _, _, _, D, F)), D, F).
bornes(passage_nom(Ns), D, F) :-
    findall(D0, member(t(_, _, _, _, _, _, _, _, D0, _), Ns), Ds), min_list(Ds, D),
    findall(F0, member(t(_, _, _, _, _, _, _, _, _, F0), Ns), Fs), max_list(Fs, F).

id_passage(passage_de(t(S, I, _, _, _, _, _, _, _, _)), Id) :- atomic_list_concat([p, S, I], '_', Id).
id_passage(passage_nom(Ns), Id) :-
    Ns = [t(S, I, _, _, _, _, _, _, _, _)|_], last(Ns, t(_, J, _, _, _, _, _, _, _, _)),
    atomic_list_concat([pn, S, I, J], '_', Id).

% remplace les termes passage_de/passage_nom par leurs identifiants
ordonner(Fs0, Fs) :-
    maplist(remplacer_passages, Fs0, Fs1),
    exclude(passage_sans_bornes, Fs1, Fs2),
    sort(Fs2, Fs).

remplacer_passages(F0, F) :-
    F0 =.. [N|Args0],
    maplist(arg_passage, Args0, Args),
    F =.. [N|Args].

arg_passage(X, Id) :- compound(X), X =.. [N|_], memberchk(N, [passage_de, passage_nom]), !, id_passage(X, Id).
arg_passage(X, X).

passage_sans_bornes(passage(_, D, F)) :- \+ ( integer(D), integer(F), D >= 0, D < F ).

% --- Ancrage dans l'image (docs/REFONTE.md, F1) ----------------------------------------------------------------------

% Rien n'est représenté sans ancrage. Une description visuelle (genre « description » : la sortie d'un descripteur
% d'images, qui décrit ce qu'il voit) est ancrée par construction. Dans un cartel, une notice, un texte savant, une
% entité n'a la portée « represente » que si le texte la rattache à l'image : complément d'un verbe de représentation,
% placée dans un cadre spatial de l'image, sujet d'une posture ou d'une action de figure, ou porteuse d'une propriété
% de posture ; l'ancrage se propage par les relations, les rôles d'un même événement, la coordination, les compléments
% du nom et la coréférence. Le reste a la portée « non_ancre » : il n'établit rien.

% L'ancrage requis, D0-b (Q-R2 (b)) : sur le chemin du noyau, il est décidé par le genre et le mode strict, plus par OEDIPAMAAS_REFONTE.
%   - description : jamais (ancrée par construction) ;
%   - cartel, notice, savant : toujours (le texte ne parle pas que de ce que l'image montre) ;
%   - inconnu : hors mode strict, lu comme une description (compatibilité, Q-R2 sous-question (i)) ; en mode strict, ancrage requis ;
% Le genre titre n'est jamais lu (F-37 ; genre_de_lecture/3 de la commande) : il n'est pas dans cette table, qui lève domain_error(genre, _)
% pour lui comme pour tout genre inconnu (jamais un repli).
ancrage_du_genre(Genre, Strict, Ancrage) :-
    must_be(boolean, Strict),
    (   Genre == description -> Ancrage = par_construction
    ;   memberchk(Genre, [cartel, notice, savant]) -> Ancrage = requis
    ;   Genre == inconnu -> ( Strict == true -> Ancrage = requis ; Ancrage = par_construction )
    ;   domain_error(genre, Genre)
    ).

% le prototype de la refonte (banc d'essai) : sans l'option ancrage(_) du chemin du noyau, OEDIPAMAAS_REFONTE=1
refonte_active :-
    \+ option_de_lecture(ancrage(_)),
    getenv('OEDIPAMAAS_REFONTE', '1').

option_de_lecture(O) :- b_getval(interpretation_options, Os), memberchk(O, Os).

ancrage_requis(Genre) :-
    (   option_de_lecture(ancrage(A)) -> A == requis
    ;   getenv('OEDIPAMAAS_REFONTE', '1'), \+ memberchk(Genre, [description])
    ).

% La variante d'ancrage. Sur le chemin du noyau (option ancrage(_)), l'ancrage est la VERSION 1 (ancre_base/2, propagation, requalifier_portee/4 :
% non_ancre sauf rattachement ; amendement du 19/12 de CHANTIER_R.md, § 4.1) : la v2 (mondes.pl) ne produit pas non_ancre pour une proposition au
% présent ou sans verbe, elle n'est qu'un réglage de COMPARAISON, demandé par l'option variante_ancrage(v2) (que la commande pose quand
% OEDIPAMAAS_ANCRAGE=v2 est dans l'environnement, et déclare dans versions.reglages). Sans option ancrage(_) (le chemin historique, les outils), rien ne
% change : la v2 est le défaut du prototype de la refonte, et OEDIPAMAAS_ANCRAGE=v1 demande la v1.
ancrage_v2 :-
    (   option_de_lecture(ancrage(_)) -> option_de_lecture(variante_ancrage(v2))
    ;   \+ getenv('OEDIPAMAAS_ANCRAGE', v1)
    ).

ancrer(Genre, _, Ts, Ents, Rs, Fs0, Fs) :-               % l'expérience du passé narratif (étude E2) : seulement si l'ancrage est par construction
    option_de_lecture(experience(passe_narratif)), \+ ancrage_requis(Genre), !,
    pn_ancrer(Ts, Ents, Rs, Fs0, Fs).
ancrer(Genre, _, _, _, _, Fs, Fs) :- \+ ancrage_requis(Genre), !.
ancrer(_, FinTitre, Ts, Ents, _, Fs0, Fs) :-            % version 2, les deux mondes (mondes.pl)
    ancrage_v2, !,
    mondes:mondes(FinTitre, Ts, Ents, Fs0, Fs).
ancrer(_, _, Ts, Ents, Rs, Fs0, Fs) :-                  % version 1, rattachement RESTREINT (amendement 2 du 19/12) : seulement avec l'option ancrage(requis)
    option_de_lecture(ancrage(requis)), !,
    ancrer_restreint(Ts, Ents, Rs, Fs0, Fs).
ancrer(_, _, Ts, Ents, _, Fs0, Fs) :-                   % version 1 d'avant l'amendement (le prototype de la refonte : OEDIPAMAAS_ANCRAGE=v1, sans option)
    findall(E, ( member(ent(E, _, _, T, _), Ents), ancre_base(Ts, T) ), B0), sort(B0, B),
    propager(Ts, Ents, Fs0, B, Anc),
    maplist(requalifier_portee(Fs0, Anc), Fs0, Fs).

requalifier_portee(Fs, Anc, portee(A, represente), portee(A, P)) :- !,
    (   entites_concernees(Fs, A, Es), Es \== [], \+ ( member(E, Es), memberchk(E, Anc) ) -> P = non_ancre
    ;   P = represente
    ).
requalifier_portee(_, _, F, F).

entites_concernees(Fs, A, Es) :-
    (   memberchk(entite(A, _, _), Fs) -> Es = [A]
    ;   memberchk(nom(A, E, _, _), Fs) -> Es = [E]
    ;   memberchk(propriete(A, E, _, _), Fs) -> Es = [E]
    ;   memberchk(relation(A, E1, _, E2, _), Fs) -> Es = [E1, E2]
    ;   memberchk(evenement(A, _, _), Fs) -> findall(E, member(role(A, _, E), Fs), Es)
    ;   Es = []
    ).

verbe_de_representation(L) :- memberchk(L, [représenter, figurer, montrer, peindre, dessiner, sculpter, graver, voir,
    apparaître, dépeindre, illustrer, présenter, depict, represent, show, portray, feature, see, appear, picture,
    paint, draw, render, illustrate, present, capture, carve, show]).
cadre_spatial(L) :- memberchk(L, [plan, 'premier-plan', 'arrière-plan', fond, centre, milieu, gauche, droite, coin,
    angle, foreground, background, left, right, center, centre, corner, middle, distance, side, top, bottom]).
verbe_d_inscription(L) :- memberchk(L, [signer, annoter, inscrire, dater, numéroter, marquer, sign, inscribe, date,
    annotate, number, mark, stamp, coller, monter, mount]).
action_de_figure(L) :- memberchk(L, [tenir, porter, regarder, lever, poser, agenouiller, asseoir, appuyer, marcher,
    courir, danser, jouer, lire, écrire, prier, combattre, tuer, embrasser, offrir, tendre, désigner, pointer, reposer,
    dormir, nourrir, allaiter, chevaucher, monter, couronner, bénir, frapper, contempler, écarter, tirer, saisir, entourer,
    hold, carry, wear, look, gaze, stand, sit, kneel, lie, lean, raise, point, read, write, pray, fight, kill, embrace,
    offer, play, dance, walk, ride, rest, sleep, nurse, crown, bless, strike, contemplate, draw, pull, grasp, surround,
    reach, turn, face, stare, watch, bend, rise, flank, accompany, present]).
posture(L) :- memberchk(L, [agenouillé, agenouiller, assis, asseoir, debout, couché, coucher, allongé, allonger, nu, vêtu,
    vêtir, drapé, draper, couronné, couronner, kneeling, kneel, seated, seat, standing, stand, lying, lie, reclining,
    recline, nude, naked, dressed, dress, clad, crowned, crown, wearing, wear]).

% les bases de l'ancrage, sur le jeton tête d'une entité
ancre_base(Ts, T) :-
    T = t(S, I, _, _, _, _, H, R, _, _), rel_de_base(R, RB),
    (   % complément ou sujet passif d'un verbe de représentation (« représente un diacre », « is shown »)
        H > 0, jeton(Ts, S, H, V), V = t(_, _, _, LV, _, _, _, _, _, _), verbe_de_representation(LV),
        memberchk(RB, [obj, obl, xcomp, nsubj, ccomp, iobj])
    ;   % un nom que complète un participe de représentation (« a devout woman, shown at lower right »)
        enfant(Ts, S, I, acl, P), P = t(_, _, _, LP, _, _, _, _, _, _), verbe_de_representation(LP)
    ;   % sujet ou objet d'une action ou d'une posture de figure (« a young girl draws back a curtain »)
        H > 0, jeton(Ts, S, H, V), V = t(_, IV, _, LV, CV, _, _, _, _, _), memberchk(CV, ['VERB', 'ADJ']),
        ( action_de_figure(LV) ; posture(LV) ), memberchk(RB, [nsubj, obj, 'nsubj:pass']),
        \+ verbe_d_inscription(LV), IV = IV
    ;   % porteur d'une propriété de posture (« un saint agenouillé », « a seated woman »)
        enfant(Ts, S, I, X), X = t(_, _, _, LX, _, _, _, RX, _, _), rel_de_base(RX, RBX),
        memberchk(RBX, [amod, acl]), posture(LX)
    ;   % placé dans l'image (« au premier plan », « in the lower-left corner »), hors des inscriptions
        cadre_de(Ts, T)
    ), !.

cadre_de(Ts, T) :-
    T = t(S, I, _, _, _, _, H, R, _, _),
    (   enfant(Ts, S, I, X), X = t(_, _, _, LX, _, _, _, RX, _, _), rel_de_base(RX, RBX), memberchk(RBX, [nmod, obl]),
        cadre_spatial(LX)
    ;   rel_de_base(R, RB), memberchk(RB, [nsubj, obj, 'nsubj:pass']), H > 0, jeton(Ts, S, H, V),
        V = t(_, IV, _, LV, _, _, _, _, _, _), \+ verbe_d_inscription(LV),
        enfant(Ts, S, IV, obl, X), X = t(_, _, _, LX, _, _, _, _, _, _), cadre_spatial(LX)
    ), !.

% propagation jusqu'au point fixe
propager(Ts, Ents, Fs, A0, A) :-
    findall(E2, ( member(E1, A0), voisin_ancre(Ts, Ents, Fs, E1, E2), \+ memberchk(E2, A0) ), N0), sort(N0, N),
    (   N == [] -> A = A0 ; append(A0, N, A1), sort(A1, A2), propager(Ts, Ents, Fs, A2, A) ).

voisin_ancre(_, _, Fs, E1, E2) :- member(relation(_, E1, _, E2, _), Fs).
voisin_ancre(_, _, Fs, E1, E2) :- member(relation(_, E2, _, E1, _), Fs).
voisin_ancre(_, _, Fs, E1, E2) :- member(role(V, _, E1), Fs), member(role(V, _, E2), Fs), E2 \== E1.
voisin_ancre(_, _, Fs, E1, E2) :- ( member(coref(E1, E2), Fs) ; member(coref(E2, E1), Fs) ).
voisin_ancre(Ts, Ents, _, E1, E2) :- voisin_par_coordination(Ts, Ents, E1, E2).

voisin_par_coordination(Ts, Ents, E1, E2) :-                % coordination et compléments du nom
    member(ent(E1, _, _, T1, _), Ents), T1 = t(S, I1, _, _, _, _, H1, R1, _, _),
    (   enfant(Ts, S, I1, RB, T2), memberchk(RB, [conj, nmod, appos])
    ;   rel_de_base(R1, RB1), memberchk(RB1, [conj, appos]), jeton(Ts, S, H1, T2)
    ),
    member(ent(E2, _, _, T2, _), Ents).


% --- L'ancrage RESTREINT (D0-b, amendement 2 du 19/12 ; docs/CHANTIER_R.md, § 4.1, point 1) --------------------------------------------------
%
% Sous l'option ancrage(requis) SEULEMENT (le chemin du noyau pour les genres cartel, notice, savant et inconnu strict), le rattachement à l'image
% est celui de la version 1 RESTREINT : ce qui rattache une assertion à l'image est ce que le texte dit comme tel, jamais ce qu'il raconte.
%   - ANCRES : (1) le complément d'un pont : un verbe de représentation ou de monstration (verbe_de_representation/1), un nom de représentation
%     (nom_de_pont/1 : « portrait de X », « image of X »), « visible » (« un lion est visible ») ; (2) une entité placée dans un cadre DE L'IMAGE
%     (ar_cadre_de/2) ; (3) « voir » / « see » ne sont un pont que si celui qui voit est le spectateur (ar_spectateur/1 : on, nous, we, one, the
%     viewer, un nom d'œuvre) ou si le verbe est au passif sans complément d'agent (« vue par David » ne rattache rien ; « seen at left » rattache).
%     Un verbe d'action, une posture, un cadre non pictural (« au milieu du désert ») n'ancrent rien. Le complément d'agent d'un pont (« représenté
%     par Rubens ») n'est pas ce qui est représenté : il n'est pas une ancre. Le sujet actif d'un pont n'est pas son complément : il n'est jamais une ancre
%     (amendement 3 : pas même pour un verbe d'apparition, « Le Christ apparaît à Marie-Madeleine » ; l'ancre d'« un lion figure au centre » est le cadre) ;
%     le sujet d'un passif l'est.
%   - AMENDEMENT 3 du 19/12 (seconde revue) : (a) un pont verbal n'ancre son complément que si celui qui représente est le spectateur, l'œuvre ou absent
%     (ar_pont_ouvert/2 : « Moïse montre les tables de la Loi » n'ancre rien) ; (b) un nom de pont dans une locution n'ancre rien (« à l'image de », « in view of » :
%     locution_de_pont/2) ; (c) « voir » / « see » au passif : jamais au passé fini (« fut vu à Rome ») ; (d) l'événement pont et son sujet œuvre sont non_ancre,
%     et rien ne se propage par ses rôles (ar_evenement_pont/4, ar_sujets_oeuvre/3) ; (e) aucune propagation par une apposition, par une coréférence née d'une
%     apposition, ni par les compléments du nom d'une apposition (ar_voisin_par_coordination/4, ar_par_apposition/3).
%   - AMENDEMENT 4 du 20/12 (réserve (c) de la revue finale) : le nom de pont lui-même (« portrait », « image »…), avec ou sans complément, et ce qui lui est coréférent
%     (« Roman silver denarius, portrait of Augustus ») sont `non_ancre` : ni ancres, ni voies de propagation ; la relation qui le relie à son complément l'est aussi ;
%     le complément (X de « portrait de X ») reste `represente` (ar_noms_de_pont/4).
%     Noms de Np ajoutés : study, étude, sketch, esquisse (pas « figure », ambigu), qui sont `non_ancre` sans ancrer leur complément (nom_dans_np/1, amendement 4 bis).
%     Un conjoint d'une entité de Np qui est lui-même complément du même pont (« On voit un portrait et un lion. ») garde l'ancrage que lui donne le pont, à condition que la
%     tête de la coordination ait été une graine avant l'amendement : pas un sujet œuvre, pas en portée de récit, à chaque maillon (ar_conjoint_de_nom_de_pont/6) ; Np bloque
%     la propagation qui partirait de lui. La fermeture par coréférence n'ajoute pas à Np une entité qui est elle-même une ancre de base (ar_fermeture_coref/5).
%     L'amendement 4 bis le veut strictement soustractif : sous ancrage requis, ce qu'il ancre est inclus dans ce qu'ancre le moteur sans l'amendement 4.
%   - CADRE de l'image : plan, premier plan, arrière-plan, gauche, droite (foreground, background, left, right) sont des noms de l'image ; coin, angle,
%     fond, centre, milieu, distance, côté, haut, bas (corner, center, middle, distance, side, top, bottom) sont ambigus (« au milieu du désert », « au
%     fond de la mer ») : ils placent dans l'image seulement SANS complément du nom (« au centre, un homme lit ») ou avec un complément qui est l'image
%     (une œuvre, un autre nom de cadre : « au centre du tableau »). Si le complément est autre, prudence : pas d'ancre.
%   - PROPAGATION : par les relations, la coordination, les compléments du nom et la coréférence, comme avant ; par les RÔLES d'un événement,
%     seulement si l'événement n'est pas un verbe fini au passé (Tense=Past, passé composé compris ; ar_passe_fini/2) : le passé raconte, il ne montre
%     pas. L'imparfait et le plus-que-parfait (Tense=Imp, Pqp du français) sont lus comme du passé.
%   - Un événement ou une assertion sans participant (entites_concernees/3 vide) est `non_ancre` ; un événement fini au passé l'est aussi, même si
%     un de ses participants est ancré.
%   - Les portées de M (D-r) sont calculées avant : un jeton dans une portée n'est jamais une ancre, et rien ne se propage par les rôles ni les
%     relations d'une assertion en portée.

ancrer_restreint(Ts, Ents, Rs, Fs0, Fs) :-
    ar_sujets_oeuvre(Ts, Ents, Ex0),
    ar_noms_de_pont(Ts, Ents, Fs0, Np),                  % amendements 4 et 4 bis du 20/12 : le nom de pont lui-même, et ce qui lui est coréférent
    append(Ex0, Np, Ex1), sort(Ex1, Ex),
    findall(E, ( member(ent(E, _, _, T, _), Ents), \+ jeton_en_portee(Rs, T), \+ memberchk(E, Ex),
                 ( ar_ancre_base(Ts, T) ; ar_conjoint_de_nom_de_pont(Ts, Ents, Rs, Ex0, Np, T) ) ), B0), sort(B0, B),
    ar_propager(Ts, Ents, Rs, Fs0, Ex, B, Anc),
    maplist(ar_requalifier_portee(Ts, Ents, Fs0, Ex, Np, Anc), Fs0, Fs).

ar_requalifier_portee(Ts, Ents, Fs, Ex, Np, Anc, portee(A, represente), portee(A, P)) :- !,
    (   \+ memberchk(A, Ex), \+ ar_evenement_pont(Ts, Ents, Fs, A),         % le sujet œuvre d'un pont et l'événement pont : jamais figurés (amendement 3)
        \+ ( memberchk(relation(A, E1, _, E2, _), Fs), ( memberchk(E1, Np) ; memberchk(E2, Np) ) ),   % la relation qui relie le nom de pont à son complément (amendement 4)
        entites_concernees(Fs, A, Es), Es \== [], member(E, Es), \+ memberchk(E, Np), memberchk(E, Anc),
        \+ ar_evenement_non_figure(Ts, Ents, Fs, A)
    ->  P = represente
    ;   P = non_ancre
    ).
ar_requalifier_portee(_, _, _, _, _, _, F, F).

% AMENDEMENT 4 du 20/12 (réserve (c) de la revue finale) : le nom de pont lui-même (nom_de_pont/1 : « portrait », « image »…) n'est pas figuré : « Portrait de X »
% donne X `represente`, le nom de pont `non_ancre`. Np : les entités dont la tête est un nom de pont (hors locution), avec leur complément ou sans (« Un portrait. »),
% et ce qui leur est coréférent (« Roman silver denarius, portrait of Augustus » : le denarius est le portrait). Elles ne sont ni des ancres ni des voies de propagation
% (Ex), et les relations qui les relient à leur complément sont `non_ancre` ; le complément ancré, lui, reste `represente`, avec ce qui s'y rattache.
ar_noms_de_pont(Ts, Ents, Fs, Np) :-
    findall(E, ( member(ent(E, _, _, t(S, I, _, L, 'NOUN', _, _, _, _, _), _), Ents), nom_dans_np(L), \+ ar_locution_de_pont(Ts, S, I, L) ), N0),
    sort(N0, N1),
    ar_fermeture_coref(Ts, Ents, Fs, N1, Np).

% AMENDEMENT 4 bis du 20/12 (revue ciblée de l'amendement 4) : l'amendement 4 est strictement soustractif. Sous ancrage requis, l'ensemble des entités ancrées
% avec lui est inclus dans celui d'avant lui. Trois précisions :
% (1) un conjoint d'une entité de Np n'est semé que si la tête de la coordination était une graine AVANT l'amendement : une ancre de base (ar_ancre_base/2), ni sujet œuvre
%     d'un pont (Ex0), ni en portée de récit ; la condition vaut à chaque maillon d'une chaîne de conjoints (« À gauche, l'image et le texte montrent un lion. » : « image »
%     est un sujet œuvre, « texte » reste `non_ancre`) ; avant l'amendement le conjoint n'était atteint que par la propagation, qui exclut Ex0 et les portées ;
% (2) la fermeture par coréférence n'ajoute pas à Np une entité qui est elle-même une ancre de base (« On voit un lion, image de la force. » : « lion » reste figuré) ;
% (3) study, étude, sketch, esquisse sont dans Np seulement (nom_dans_np/1) : ils deviennent `non_ancre`, mais leur complément n'est pas une ancre (nom_de_pont/1 ne les
%     contient pas) : « Study of a lion. » n'ancre rien.
ar_conjoint_de_nom_de_pont(Ts, Ents, Rs, Ex0, Np, t(S, _, _, _, _, _, H, R, _, _)) :-
    H > 0, rel_de_base(R, conj), jeton(Ts, S, H, Hd),
    member(ent(Eh, _, _, Hd, _), Ents), memberchk(Eh, Np),
    \+ memberchk(Eh, Ex0), \+ jeton_en_portee(Rs, Hd),                  % la tête était une graine avant l'amendement, à chaque maillon
    (   ar_ancre_base(Ts, Hd) -> true ; ar_conjoint_de_nom_de_pont(Ts, Ents, Rs, Ex0, Np, Hd) ), !.

% la fermeture par coréférence (apposition, copule) : sauf une entité qui est elle-même une ancre de base (amendement 4 bis)
ar_fermeture_coref(Ts, Ents, Fs, N0, N) :-
    findall(E2, ( member(E1, N0), ( member(coref(E1, E2), Fs) ; member(coref(E2, E1), Fs) ), \+ memberchk(E2, N0),
                  \+ ( member(ent(E2, _, _, T2, _), Ents), ar_ancre_base(Ts, T2) ) ), M0), sort(M0, M),
    (   M == [] -> N = N0 ; append(N0, M, N1), sort(N1, N2), ar_fermeture_coref(Ts, Ents, Fs, N2, N) ).

% l'événement pont : celui d'un verbe de représentation ou de monstration dont le pont est ouvert (le sujet est le spectateur, l'œuvre, ou absent) ; il montre
% ce qui est représenté, il ne l'est pas lui-même (amendement 3 du 19/12 : ni lui, ni son sujet œuvre ne sont figurés, et rien ne se propage par ses rôles)
ar_evenement_pont(Ts, Ents, Fs, A) :-
    memberchk(evenement(A, _, _), Fs),
    jeton_de_assertion(Ts, Ents, Fs, A, V), ar_verbe_de_pont(V), ar_pont_ouvert(Ts, V), !.

% les entités qui sont le sujet (actif) d'un pont ouvert et un nom d'œuvre : « The painting shows a lion » (« painting »)
ar_sujets_oeuvre(Ts, Ents, Ex) :-
    findall(E, ( member(ent(E, _, _, T, _), Ents), T = t(S, _, _, _, _, _, H, R, _, _), R == nsubj, H > 0,
                 jeton(Ts, S, H, V), ar_verbe_de_pont(V),
                 ar_spectateur(T), ar_pont_ouvert(Ts, V) ), Ex0),
    sort(Ex0, Ex).

% un événement fini au passé : il raconte, il ne montre pas
ar_evenement_non_figure(Ts, Ents, Fs, A) :-
    memberchk(evenement(A, _, _), Fs),
    jeton_de_assertion(Ts, Ents, Fs, A, V), ar_passe_fini(Ts, V), !.

% un verbe fini au passé : « tua », « killed », « priait » ; un participe passé avec un auxiliaire fini au passé (« fut couronné », « was killed »)
% ou au présent actif (« a tué », « has painted » : passé composé) ; le conjoint d'un verbe fini au passé (« fut couronné et sacré »)
% NB : le mode n'est pas lu. « aurait tué » (auxiliaire au conditionnel présent) est rangé avec le passé composé ; l'ancrage restreint exige l'ancrage, et ce rangement ne retire
% qu'un appui de plus : le côté sûr. (L'option experience(passe_narratif), elle, exclut le conditionnel et le subjonctif : pn_clause_passee/2.)
ar_passe_fini(Ts, V) :-
    V = t(S, I, _, _, _, _, H, R, _, _),
    (   ar_temps_passe_fini(V)
    ;   trait(V, 'VerbForm', 'Part'), trait(V, 'Tense', 'Past'),
        enfant(Ts, S, I, A), A = t(_, _, _, _, _, _, _, RA, _, _), rel_de_base(RA, aux), ar_temps_passe_fini(A)
    ;   trait(V, 'VerbForm', 'Part'), trait(V, 'Tense', 'Past'),
        enfant(Ts, S, I, A), A = t(_, _, _, _, _, _, _, RA, _, _), rel_de_base(RA, aux), RA \== 'aux:pass',
        trait(A, 'VerbForm', 'Fin'), trait(A, 'Tense', 'Pres')
    ;   H > 0, rel_de_base(R, conj), jeton(Ts, S, H, P), ar_passe_fini(Ts, P)
    ), !.

ar_temps_passe_fini(V) :- trait(V, 'VerbForm', 'Fin'), trait(V, 'Tense', Tn), memberchk(Tn, ['Past', 'Imp', 'Pqp']), !.

% les entités qui se propagent d'une ancre aux autres (le point fixe de propager/5, restreint)
ar_propager(Ts, Ents, Rs, Fs, Ex, A0, A) :-
    findall(E2, ( member(E1, A0), ar_voisin(Ts, Ents, Rs, Fs, E1, E2), \+ memberchk(E2, A0), \+ memberchk(E2, Ex),
                  \+ ( member(ent(E2, _, _, T2, _), Ents), jeton_en_portee(Rs, T2) ) ), N0), sort(N0, N),
    (   N == [] -> A = A0 ; append(A0, N, A1), sort(A1, A2), ar_propager(Ts, Ents, Rs, Fs, Ex, A2, A) ).

ar_voisin(Ts, Ents, Rs, Fs, E1, E2) :-                  % une relation, sauf celle d'une assertion en portée
    (   member(relation(A, E1, _, E2, _), Fs) ; member(relation(A, E2, _, E1, _), Fs) ),
    \+ ar_assertion_en_portee(Ts, Ents, Rs, Fs, A).
ar_voisin(Ts, Ents, Rs, Fs, E1, E2) :-                  % un événement figurable (ni en portée, ni fini au passé, ni un pont) dont E1 et E2 sont des participants
    member(role(V, _, E1), Fs), member(role(V, _, E2), Fs), E2 \== E1,
    \+ ar_assertion_en_portee(Ts, Ents, Rs, Fs, V), \+ ar_evenement_non_figure(Ts, Ents, Fs, V), \+ ar_evenement_pont(Ts, Ents, Fs, V).
ar_voisin(_, Ents, _, Fs, E1, E2) :-                    % une coréférence, sauf celle d'une apposition (« Portrait de Charles Quint, vainqueur des Turcs »)
    ( member(coref(E1, E2), Fs) ; member(coref(E2, E1), Fs) ), \+ ar_par_apposition(Ents, E1, E2).
ar_voisin(Ts, Ents, _, _, E1, E2) :- ar_voisin_par_coordination(Ts, Ents, E1, E2).

% la coordination et les compléments du nom ; JAMAIS une apposition, ni les compléments du nom d'une apposition (amendement 3 du 19/12)
ar_voisin_par_coordination(Ts, Ents, E1, E2) :-
    member(ent(E1, _, _, T1, _), Ents), T1 = t(S, I1, _, _, _, _, H1, R1, _, _),
    (   rel_de_base(R1, RB1), RB1 \== appos, enfant(Ts, S, I1, nmod, T2)
    ;   enfant(Ts, S, I1, conj, T2)
    ;   rel_de_base(R1, conj), H1 > 0, jeton(Ts, S, H1, T2)
    ),
    member(ent(E2, _, _, T2, _), Ents).

% deux entités dont l'une est l'apposition de l'autre (même phrase, rattachement direct appos)
ar_par_apposition(Ents, E1, E2) :-
    member(ent(E1, _, _, t(S, I1, _, _, _, _, H1, R1, _, _), _), Ents),
    member(ent(E2, _, _, t(S, I2, _, _, _, _, H2, R2, _, _), _), Ents),
    (   rel_de_base(R2, appos), H2 =:= I1
    ;   rel_de_base(R1, appos), H1 =:= I2
    ), !.

jeton_en_portee(Rs, t(S, I, _, _, _, _, _, _, _, _)) :- member(recit(S, Idx, _), Rs), memberchk(I, Idx), !.

ar_assertion_en_portee(Ts, Ents, Rs, Fs, A) :-
    Rs \== [], jeton_de_assertion(Ts, Ents, Fs, A, T), jeton_en_portee(Rs, T), !.

% --- les ancres de l'ancrage restreint, sur le jeton tête d'une entité
ar_ancre_base(Ts, T) :-
    T = t(S, I, _, _, _, _, H, R, _, _), rel_de_base(R, RB),
    (   % le complément d'un verbe de représentation ou de monstration
        H > 0, jeton(Ts, S, H, V), ar_verbe_de_pont(V),
        ar_complement_de_pont(Ts, T, R, RB, V)
    ;   % un nom que complète un participe PASSIF de représentation (« a devout woman, shown at lower right ») : la tête du participe est ce qui est représenté ;
        % un participe actif (« un homme montrant un livre ») fait de la tête son sujet : elle n'est pas une ancre
        enfant(Ts, S, I, acl, P), ar_verbe_de_pont(P),
        ar_passif(Ts, P), ar_pont_ouvert(Ts, P)
    ;   % le complément d'un nom de représentation (« portrait de X », « view of X »), sauf dans une locution (« à l'image de », « in view of »)
        H > 0, RB == nmod, jeton(Ts, S, H, N), N = t(_, IN, _, LN, 'NOUN', _, _, _, _, _), nom_de_pont(LN), \+ ar_locution_de_pont(Ts, S, IN, LN)
    ;   % le sujet de « visible » (« un lion est visible »)
        H > 0, RB == nsubj, jeton(Ts, S, H, A), A = t(_, _, _, LA, _, _, _, _, _, _), memberchk(LA, [visible, visibles])
    ;   ar_cadre_de(Ts, T)
    ), !.

nom_de_pont(L) :- memberchk(L, [portrait, représentation, image, vue, effigie, figuration, autoportrait, depiction, representation, view,
    picture, likeness, portrayal, illustration, 'self-portrait']).

% les noms de Np (amendements 4 et 4 bis) : les noms de pont, et study, étude, sketch, esquisse, qui sont `non_ancre` mais n'ancrent pas leur complément
nom_dans_np(L) :- nom_de_pont(L).
nom_dans_np(L) :- memberchk(L, [study, étude, sketch, esquisse]).

% une locution où le nom de pont ne représente rien (amendement 3 du 19/12) : « à l'image de », « en vue de », « à la figure de », « in view of »,
% « in the image of », « in the likeness of » : le nom est introduit par la préposition de la locution
ar_locution_de_pont(Ts, S, IN, LN) :-
    enfant(Ts, S, IN, case, C), C = t(_, _, Fo, _, _, _, _, _, _, _), downcase_atom(Fo, F),
    locution_de_pont(LN, F), !.
locution_de_pont(image, à). locution_de_pont(vue, en). locution_de_pont(figure, à). locution_de_pont(view, in).
locution_de_pont(image, in). locution_de_pont(likeness, in).

% le complément d'un pont verbal : son complément (obj, obl, xcomp, ccomp, iobj) ou, au passif, son sujet ; JAMAIS son sujet actif (un verbe d'apparition :
% « Le Christ apparaît à Marie-Madeleine » ; l'ancre d'« un lion figure au centre » est le cadre) ; et seulement si le pont est ouvert
ar_complement_de_pont(Ts, T, R, RB, V) :-
    \+ ar_est_agent(Ts, T),
    (   memberchk(RB, [obj, obl, xcomp, ccomp, iobj]) -> true
    ;   RB == nsubj, ( R == 'nsubj:pass' ; passif(Ts, V) ) -> true      % le sujet d'un passif est ce qui est représenté
    ),
    ar_pont_ouvert(Ts, V).

% un verbe de représentation ou de monstration ; l'analyseur donne parfois pour lemme le participe lui-même (« Vu de dos » : lemme « vu »)
ar_verbe_de_pont(V) :- V = t(_, _, _, L, _, _, _, _, _, _), ar_lemme_de_pont(L, LN), verbe_de_representation(LN), !.
ar_lemme_de_pont(L, LN) :- ( memberchk(L, [vu, vue, vus, vues]) -> LN = voir ; LN = L ).

% un pont verbal est ouvert quand celui qui représente ou montre est le spectateur, l'œuvre, ou absent (amendement 3 du 19/12) ; un sujet personne en fait une
% action du récit (« Moïse montre les tables de la Loi au peuple », « Rubens a représenté un lion ») ; « voir » / « see » au passif : jamais au passé fini
% (« Saint Pierre fut vu à Rome ») ; seulement un participe sans auxiliaire ou au présent (« vu de dos », « seen at left », « est vu »)
ar_pont_ouvert(Ts, V) :-
    V = t(_, _, _, L, _, _, _, _, _, _), ar_lemme_de_pont(L, LV),
    ar_sujet_admis(Ts, V),
    (   memberchk(LV, [voir, see]), ar_passif(Ts, V) -> \+ ar_passe_fini(Ts, V) ; true ).

% celui qui représente : au passif, l'agent (absent, ou le spectateur) ; à l'actif, le sujet, propre ou hérité (la tête d'un participe ou d'une relative, le sujet du
% verbe gouverneur d'un infinitif ou d'un conjoint) ; sans sujet nulle part : absent
ar_sujet_admis(Ts, V) :-
    (   ar_passif(Ts, V)
    ->  ( ar_complement_d_agent(Ts, V, Ag) -> ar_spectateur(Ag) ; true )
    ;   ar_sujet_de(Ts, V, Sj) -> ar_spectateur(Sj)
    ;   true
    ), !.

ar_sujet_de(Ts, V, Sj) :-
    V = t(S, I, _, _, _, _, H, R, _, _), rel_de_base(R, RB),
    (   enfant(Ts, S, I, nsubj, Sj0)
    ->  (   trait(Sj0, 'PronType', 'Rel'), H > 0 -> jeton(Ts, S, H, Sj) ; Sj = Sj0 )
    ;   enfant(Ts, S, I, csubj, Sj0) -> Sj = Sj0
    ;   H > 0, RB == acl -> jeton(Ts, S, H, Sj)
    ;   H > 0, memberchk(RB, [xcomp, advcl, conj]), jeton(Ts, S, H, Hd), ar_sujet_de(Ts, Hd, Sj)
    ).

% au passif : un auxiliaire ou un sujet passif, ou un participe passé sans auxiliaire (« vue par David », « seen at left »)
ar_passif(Ts, V) :-
    V = t(S, I, _, _, _, _, _, _, _, _),
    (   passif(Ts, V) -> true
    ;   enfant(Ts, S, I, X), X = t(_, _, _, _, _, _, _, 'nsubj:pass', _, _) -> true
    ;   trait(V, 'VerbForm', 'Part'), trait(V, 'Tense', 'Past'),
        \+ ( enfant(Ts, S, I, A), A = t(_, _, _, _, _, _, _, RA, _, _), rel_de_base(RA, aux) )
    ), !.

ar_complement_d_agent(Ts, V, X) :-
    V = t(S, I, _, _, _, _, _, _, _, _),
    (   enfant(Ts, S, I, X), X = t(_, _, _, _, _, _, _, 'obl:agent', _, _)
    ;   enfant(Ts, S, I, obl, X), ar_est_agent(Ts, X)
    ), !.

ar_est_agent(Ts, t(S, I, _, _, _, _, _, R, _, _)) :-
    (   R == 'obl:agent'
    ;   rel_de_base(R, obl), enfant(Ts, S, I, case, C), C = t(_, _, _, LC, _, _, _, _, _, _), agent_case(LC)
    ), !.

% le spectateur : « on », « nous », « we », « one », « the viewer » ; un nom d'œuvre (« le tableau »)
ar_spectateur(t(_, _, Fo, L, _, _, _, _, _, _)) :-
    downcase_atom(Fo, F),
    (   memberchk(F, [on, nous, we, one]) -> true
    ;   memberchk(L, [on, nous, we, one, viewer, spectator, beholder, spectateur]) -> true
    ;   nom_d_oeuvre_ferme(L) -> true
    ;   nom_d_oeuvre_ferme(F)
    ), !.

% un nom d'œuvre : une liste FERMÉE (aucune lecture de K : le lecteur ne dépend pas de la base pour l'ancrage), au singulier et au pluriel
nom_d_oeuvre_ferme(L) :- memberchk(L, [tableau, tableaux, peinture, peintures, gravure, gravures, estampe, estampes, dessin, dessins, sculpture,
    sculptures, statue, statues, relief, fresque, fresques, miniature, enluminure, illustration, illustrations, image, images, photographie,
    photographies, panneau, panneaux, toile, toiles, composition, compositions, œuvre, œuvres, retable, vitrail, tapisserie, bas-relief,
    painting, paintings, picture, pictures, engraving, engravings, print, prints, drawing, drawings, etching, etchings, photograph,
    photographs, panel, panels, canvas, fresco, frescoes, altarpiece, tapestry, work, works, artwork, artworks, portrait, portraits,
    manuscript, icon, icons]).

% --- le cadre de l'image
ar_cadre_de(Ts, T) :-
    T = t(S, I, _, _, _, _, H, R, _, _),
    (   enfant(Ts, S, I, X), X = t(_, IX, _, LX, _, _, _, RX, _, _), rel_de_base(RX, RBX), memberchk(RBX, [nmod, obl]),
        ar_cadre_pictural(Ts, S, IX, LX)
    ;   rel_de_base(R, RB), memberchk(RB, [nsubj, obj]), H > 0, jeton(Ts, S, H, V),
        V = t(_, IV, _, LV, _, _, _, _, _, _), \+ verbe_d_inscription(LV),
        enfant(Ts, S, IV, obl, X), X = t(_, IX, _, LX, _, _, _, _, _, _), ar_cadre_pictural(Ts, S, IX, LX)
    ), !.

% un nom de cadre dit l'image : toujours (plan, gauche, droite), ou sans complément du nom, ou avec un complément qui est l'image
ar_cadre_pictural(Ts, S, IX, LX) :-
    cadre_spatial(LX),
    (   cadre_de_l_image(LX) -> true
    ;   \+ ( enfant(Ts, S, IX, nmod, _) ) -> true
    ;   enfant(Ts, S, IX, nmod, C), C = t(_, _, Fo, LC, _, _, _, _, _, _), downcase_atom(Fo, FC),
        (   nom_d_oeuvre_ferme(LC) ; nom_d_oeuvre_ferme(FC) ; cadre_spatial(LC) ; memberchk(LC, [scène, scene, page, feuille, sheet]) )
    ), !.
cadre_de_l_image(L) :- memberchk(L, [plan, 'premier-plan', 'arrière-plan', gauche, droite, foreground, background, left, right]).


% --- Le passé narratif (étude E2, Q-R13 (b) ; EXPÉRIMENTAL, désactivé par défaut : option experience(passe_narratif)) ------------------------------------------
%
% RÈGLE EXACTE. Applicable seulement quand l'ancrage est par construction (genre description, ou inconnu hors mode strict) : avec ancrage(requis), l'option
% est sans effet (le texte est déjà soumis à l'ancrage restreint). Pour chaque assertion portee(A, represente), A est rendue `non_ancre` si et seulement si
%   (1) A est dans une PROPOSITION AU PASSÉ FINI (pn_assertion_au_passe/4), et
%   (2) A est `non_ancre` sous l'ancrage RESTREINT (ancrer_restreint/5, § 4.1 et § 4.5 de docs/CHANTIER_R.md) appliqué au même texte, aux mêmes portées de récit.
% Toute autre assertion garde la portée que lui donne l'ancrage par construction (`represente`) : les propositions qui ne sont pas au passé fini sont traitées
% comme avant. L'ancrage restreint n'est donc pas modifié : il est seulement consulté, assertion par assertion.
%
% PROPOSITION d'une assertion : on prend le jeton de l'assertion (jeton_de_assertion/5), puis le PRÉDICAT le plus proche en remontant les têtes, le jeton compris
% (pn_predicat/2 : un verbe ou un auxiliaire, ou un mot qui porte une copule `cop`). Une entité tête d'une relative (« saint Pierre » dans « On voit saint Pierre
% qui fut crucifié ») n'est pas un prédicat : sa proposition est celle de son gouverneur (« voit »), pas la relative ; l'événement « crucifier » est, lui, du passé.
% Un jeton sans prédicat parmi ses ancêtres (« Un lion. ») n'est dans aucune proposition.
%
% PASSÉ FINI d'un prédicat P (pn_clause_passee/2), d'après les traits UD (Tense, VerbForm) de la FORME FINIE de la proposition : P lui-même s'il est VerbForm=Fin,
% sinon ses auxiliaires ou copules (aux, aux:pass, cop) qui le sont :
%   - la forme finie a Tense=Past, Imp ou Pqp : passé simple, imparfait, plus-que-parfait (l'auxiliaire est à l'imparfait ou au passé simple), « fut crucifié »,
%     « dormait », « avait été » ; simple past (« killed »), past perfect (« had killed »), et par conséquent aussi le passif (« was killed ») et le progressif
%     passé (« was standing »), dont l'auxiliaire fini est au passé ;
%   - en FRANÇAIS seulement : le passé composé, un participe passé (Tense=Past, VerbForm=Part) avec un auxiliaire `aux` (aux, aux:tense) fini au présent (« a tué », « est tombé ») ;
%     le passif au présent (« est couronné » : aux:pass) n'en est pas un ; en anglais, le present perfect (« has painted ») n'est pas un temps visé : il garde le
%     traitement actuel (alors que ar_passe_fini/2, de l'ancrage restreint, le range avec le passé) ;
%   - EXCLUSION (revue de E2) : si une forme finie du prédicat (verbe, auxiliaire, copule) est au CONDITIONNEL ou au SUBJONCTIF (Mood=Cnd, Mood=Sub), la proposition n'est
%     pas au passé fini, quel que soit le temps : « Saint Pierre aurait tué un lion. » (aurait : Cnd, Pres), « eût tué » (Sub, Imp), « aurait été peint par Rubens » ; un
%     conditionnel ou un subjonctif ne raconte pas un fait passé. Un prédicat sans forme finie propre en hérite par son gouverneur, comme ci-dessous. Cette exclusion est propre à
%     l'option ; ar_passe_fini/2 (ancrage restreint, qui exige l'ancrage) ne la fait pas, et range « aurait tué » avec le passé composé : côté sûr (il retire un appui de plus) ;
%   - un prédicat sans forme finie propre (participe, infinitif) qui est xcomp ou conjoint (conj) d'un prédicat hérite du passé fini de son gouverneur
%     (« fut couronné et sacré », « voulait voir ») ; un participe en acl, advcl, appos, un adjectif, un infinitif seul : pas un passé fini ;
%   - un prédicat à forme finie propre en décide seul (un conjoint au présent dans une coordination au passé n'est pas au passé).
% Les traits sont ceux de l'analyse ; aucune forme n'est lue, aucun lexique.

% experience_valide(+Options) : TOUTES les occurrences de experience(_) sont validées (pas seulement la première) ; une valeur autre que passe_narratif est une
% domain_error(experience, V), une valeur non instanciée une instantiation_error, avec un contexte clos (aucune variable dans l'erreur levée) ; l'option exige ancrage(_).
experience_valide(Options) :-
    findall(E, ( member(O, Options), nonvar(O), O = experience(E) ), Es),
    maplist(experience_connue, Es),
    (   ( Es == [] ; memberchk(ancrage(_), Options) ) -> true
    ;   throw(error(existence_error(option, ancrage), context(interpreter/8, 'experience(passe_narratif) exige l\'option ancrage(_)')))
    ).

experience_connue(E) :-
    (   var(E) -> throw(error(instantiation_error, context(interpreter/8, 'experience(_) : la valeur doit être instanciée')))
    ;   E == passe_narratif -> true
    ;   throw(error(domain_error(experience, E), context(interpreter/8, 'experience(_) : passe_narratif est la seule expérience')))
    ).

pn_ancrer(Ts, Ents, Rs, Fs0, Fs) :-
    ancrer_restreint(Ts, Ents, Rs, Fs0, Fr),
    maplist(pn_portee(Ts, Ents, Fs0, Fr), Fs0, Fs).

pn_portee(Ts, Ents, Fs0, Fr, portee(A, represente), portee(A, P)) :- !,
    (   memberchk(portee(A, non_ancre), Fr), pn_assertion_au_passe(Ts, Ents, Fs0, A) -> P = non_ancre ; P = represente ).
pn_portee(_, _, _, _, F, F).

pn_assertion_au_passe(Ts, Ents, Fs, A) :-
    once(jeton_de_assertion(Ts, Ents, Fs, A, T)),
    pn_predicat_de(Ts, T, [], P),
    pn_clause_passee(Ts, P), !.

% le prédicat le plus proche en remontant, le jeton compris (le chemin des têtes est coupé s'il boucle)
pn_predicat_de(Ts, T, Vus, P) :-
    T = t(S, I, _, _, _, _, H, _, _, _),
    \+ memberchk(S-I, Vus),
    (   pn_predicat(Ts, T) -> P = T
    ;   H > 0, jeton(Ts, S, H, Hd), pn_predicat_de(Ts, Hd, [S-I|Vus], P)
    ).

pn_predicat(Ts, t(S, I, _, _, C, _, _, _, _, _)) :-
    (   memberchk(C, ['VERB', 'AUX']) -> true ; enfant(Ts, S, I, cop, _) ), !.

pn_clause_passee(Ts, P) :-
    P = t(S, I, _, _, _, _, H, R, _, _),
    pn_formes_finies(Ts, P, Fins),
    (   Fins \== []
    ->  \+ ( member(F, Fins), trait(F, 'Mood', M), memberchk(M, ['Cnd', 'Sub']) ),   % le conditionnel et le subjonctif ne racontent pas (« aurait tué », « eût tué »)
        (   member(F, Fins), trait(F, 'Tense', Tn), memberchk(Tn, ['Past', 'Imp', 'Pqp']), \+ pn_present_en_it(Ts, P, F), \+ pn_participe_de_titre(Ts, P, F) -> true
        ;   b_getval(interpretation_langue, fr),                              % le passé composé, en français seulement
            trait(P, 'VerbForm', 'Part'), trait(P, 'Tense', 'Past'),
            enfant(Ts, S, I, A), A = t(_, _, _, _, _, _, _, RA, _, _), rel_de_base(RA, aux), RA \== 'aux:pass', memberchk(A, Fins), trait(A, 'Tense', 'Pres'),
            \+ pn_etre_au_present(Ts, P, A)
        )
    ;   H > 0, rel_de_base(R, RB), memberchk(RB, [xcomp, conj]),
        jeton(Ts, S, H, Hd), pn_clause_passee(Ts, Hd)
    ), !.

% Trois corrections de grammaire qui valent sous l'option recit_passe seulement (docs/DISCOURS_SUR_L_OEUVRE.md, § 2, D1).
% (1) « être » + participe passé n'est un passé composé que pour un verbe qui se conjugue avec être (classe auxiliaire_etre du lexique) ou un
% pronominal ; sinon c'est un passif présent (« elle est accompagnée d'un enfant »)
pn_etre_au_present(Ts, P, t(_, IA, _, LA, _, _, _, _, _, _)) :-
    option_de_portee(recit_passe), copule(LA),
    P = t(S, I, _, LP, _, _, _, _, _, _),
    \+ mot_de_classe(auxiliaire_etre, LP),
    \+ ( ( enfant(Ts, S, I, X) ; enfant(Ts, S, IA, X) ), pn_reflechi(X) ).

pn_reflechi(X) :- trait(X, 'Reflex', 'Yes'), !.
pn_reflechi(t(_, _, Fo, _, _, _, _, _, _, _)) :- downcase_atom(Fo, F), memberchk(F, [se, 's\'', 's’']).

% (2) une forme en « -it » d'un infinitif en « -ir » ou « -ire », à la troisième personne du singulier et sans auxiliaire, est aussi un présent (« il bénit ») :
% le passé simple que l'analyseur lit (Tense=Past) n'est pas tenu pour passé ; l'imparfait (Tense=Imp) n'est pas concerné.
pn_present_en_it(Ts, P, P) :-
    option_de_portee(recit_passe), b_getval(interpretation_langue, fr),
    P = t(S, I, Fo, L, _, _, _, _, _, _),
    trait(P, 'Tense', 'Past'), trait(P, 'Person', '3'), trait(P, 'Number', 'Sing'),
    downcase_atom(Fo, F), sub_atom(F, _, 2, 0, it),
    ( sub_atom(L, _, 2, 0, ir) -> true ; sub_atom(L, _, 3, 0, ire) ),
    \+ ( enfant(Ts, S, I, A), A = t(_, _, _, _, _, _, _, RA, _, _), rel_de_base(RA, aux) ).

% (3) en anglais, un nom commun sans déterminant ne suffit pas à établir une phrase au passé : la forme en « -ed », la même au passé et au
% participe, est un participe de titre (« Nude seated on a bed », « Woman dressed in white »).
pn_participe_de_titre(Ts, P, P) :-
    option_de_portee(recit_passe), b_getval(interpretation_langue, en),
    P = t(S, I, Fo, _, _, _, _, _, _, _), downcase_atom(Fo, F), sub_atom(F, _, 2, 0, ed),
    enfant(Ts, S, I, nsubj, N), N = t(_, IN, FN, _, CN, _, _, _, _, _), trait(N, 'Number', Nb), memberchk(Nb, ['Sing', 'Plur']),
    (   CN == 'NOUN' -> true                                  % en tête de titre, l'analyseur lit un nom propre (« Nude », « Woman »)
    ;   CN == 'PROPN', IN =:= 1, downcase_atom(FN, FB), once(sens_nominal(en, FB, _)),
        \+ enfant(Ts, S, IN, flat, _), \+ enfant(Ts, S, IN, compound, _) ),
    \+ ( member(t(S, _, _, _, _, _, IN, RD, _, _), Ts), rel_de_base(RD, RB), memberchk(RB, [det, nummod]) ),
    \+ member(t(S, _, _, _, _, _, IN, 'nmod:poss', _, _), Ts),
    \+ ( enfant(Ts, S, I, A), A = t(_, _, _, _, _, _, _, RA, _, _), rel_de_base(RA, aux) ), !.

% les formes finies d'un prédicat : lui-même, s'il est VerbForm=Fin, et ses auxiliaires et copules qui le sont
pn_formes_finies(Ts, P, Fins) :-
    P = t(S, I, _, _, _, _, _, _, _, _),
    findall(F, ( ( F = P ; enfant(Ts, S, I, F), F = t(_, _, _, _, _, _, _, RF, _, _), rel_de_base(RF, RB), memberchk(RB, [aux, cop]) ),
                 trait(F, 'VerbForm', 'Fin') ), Fins0),
    sort(Fins0, Fins).

% --- Le récit rapporté (D-r, Q-R13 (a) ; docs/CHANTIER_R.md, § 4.2 ; la liste M : marqueurs_recit.pl) ----------------------------------
%
% Une description qui rapporte le récit (« selon la Genèse, Abraham sacrifie Isaac ») ne dit pas ce que l'image montre. Quand le chemin du
% noyau passe l'option recit_rapporte(true), chaque marqueur de M (quatre formes, voir marqueurs_recit.pl) ouvre une PORTÉE : les
% jetons de la proposition qu'il gouverne (la tête gouvernée et tout ce qui en dépend, ses compléments xcomp, ccomp, advcl, ses conjoints sans
% sujet propre ; un conjoint qui a son sujet, une parataxe, n'en font pas partie), et son propre syntagme (la source n'est pas une figure).
% Toute assertion dont le jeton est dans une portée prend portee(A, source) et enonciateur(A, cite(Src)), Src le nom de la source ou
% recit_non_nomme. Une assertion de portée `source` n'appuie rien (satisfaction:qualifie/5 exige `represente`, ou `oeuvre`).
%   - Un marqueur rattaché à un NOM n'ouvre aucune portée (« gravure d'après Rubens », § 4.2 point 2) ; sa tête gouvernée doit être un
%     prédicat de proposition (un verbe, ou un mot qui a un sujet, une copule ou un auxiliaire).
%   - Un référent dont la seule mention est dans la portée a la portée source (son assertion `entite`) ; un référent coréférent (coref) d'un
%     référent figuré (portée `represente`) hors de toute portée garde la sienne pour son assertion `entite` ; ses autres assertions dans la portée
%     (nom, propriété, relation, événement) sont dites de la source.
%   - REPLIS DÉCLARÉS (une analyse défaillante ne doit pas laisser passer le récit ; chacun ne peut que retirer des appuis) : un marqueur sans tête
%     gouvernante (la racine de l'analyse) a pour portée le reste de sa phrase ; un verbe de récit suivi de « que » / « that » sans ccomp dans
%     l'analyse a pour portée la fin de la phrase après « que » / « that ».
%   - saillance(E, principal) d'un référent de portée `source` est retirée : un sujet de l'image ne vient pas d'un récit.
%   - AMENDEMENT 2 du 19/12 : (a) les portées sont calculées avant l'ancrage (recits/4, puis ancrer/7) ; (b) un marqueur en INCISE (entre deux virgules) que
%     l'analyseur rattache à un argument (nsubj, obj, obl) d'un prédicat de proposition ouvre la portée de ce prédicat (gouverneur_incise/4), sauf si l'argument est
%     un nom d'œuvre (« Gravure, d'après Rubens, … » : autre_oeuvre, aucune portée de récit) ; (c) un marqueur en TÊTE de phrase qui gouverne la racine couvre aussi
%     les propositions coordonnées (conj) à la principale, même avec leur propre sujet (etendue/5, sous_arbre_portee/5 en mode avec_conjoints).
% Les phrases à récit non marqué (aucun marqueur de M) ne sont pas touchées : hors garantie déclarée (R1).

% recits(+Options, +Ts, +Ents, -Rs, -SansPortee) : les portées des marqueurs de M (recit(S, Indices, Source)), [] sans l'option ; calculées avant l'ancrage.
% SansPortee : le nombre d'occurrences de marqueur (distinctes) qui n'ont ouvert aucune portée (amendement 3 du 19/12)
recits(Options, Ts, Ents, Rs, SansPortee) :-
    (   memberchk(recit_rapporte(true), Options)
    ->  b_getval(interpretation_langue, La),
        findall(R, marqueur_de_recit(La, Ts, Ents, R), Rs0), sort(Rs0, Rs),
        marqueurs_sans_portee(La, Ts, Ents, SansPortee)
    ;   Rs = [], SansPortee = 0
    ).

% une OCCURRENCE de marqueur (occ(Genre, Phrase, Pivot, ...)) : le marqueur de M reconnu dans le texte, avant de savoir s'il ouvre une portée ;
% ouverture_de_marqueur/5 : la portée qu'elle ouvre (échoue si elle n'en ouvre aucune)
marqueur_de_recit(La, Ts, Ents, R) :- occurrence_de_marqueur(La, Ts, Occ), ouverture_de_marqueur(Occ, La, Ts, Ents, R).

marqueurs_sans_portee(La, Ts, Ents, N) :-
    findall(Occ, occurrence_de_marqueur(La, Ts, Occ), Os0), sort(Os0, Os),
    aggregate_all(count, ( member(Occ, Os), \+ ouverture_de_marqueur(Occ, La, Ts, Ents, _) ), N).

recit_rapporte(Rs, Ts, Ents, Fs0, Fs) :-
    (   Rs == [] -> Fs = Fs0 ; appliquer_recits(Rs, Ts, Ents, Fs0, Fs) ).

:- discontiguous occurrence_de_marqueur/3, ouverture_de_marqueur/5.   % chaque occurrence est suivie de son ouverture

% --- les occurrences de marqueur ------------------------------------------------------------------------------------------------------------------
% prep_source : « selon X », « d'après X », « according to X »
occurrence_de_marqueur(La, Ts, occ(prep, S, IX, Marq)) :-
    member(X, Ts), X = t(S, IX, _, _, CX, _, _, _, _, _), memberchk(CX, ['NOUN', 'PROPN']),
    enfant(Ts, S, IX, case, C), cas_de_citation(Ts, S, C),
    source_admise(La, Ts, X),
    groupe_nominal(Ts, S, IX, Marq).
ouverture_de_marqueur(occ(prep, S, IX, Marq), La, Ts, Ents, recit(S, Idx, Src)) :-
    jeton(Ts, S, IX, X),
    gouverneur_ou_incise(Ts, X, Marq, G),
    etendue(Ts, S, G, Marq, Idx),
    nom_de_la_source(Ts, Ents, La, X, Src).

% nom_de_recit_obl : « dans le récit (de X) », « in the (biblical) story (of X) »
occurrence_de_marqueur(La, Ts, occ(nom_de_recit, S, IN, Marq)) :-
    member(N, Ts), N = t(S, IN, _, LN, 'NOUN', _, _, _, _, _), nom_de_recit(La, LN),
    enfant(Ts, S, IN, case, C), C = t(_, _, _, LC, _, _, _, _, _, _), memberchk(LC, [dans, in]),
    \+ ( LN == histoire, enfant(Ts, S, IN, nmod, D), D = t(_, _, _, LD, _, _, _, _, _, _), histoire_de_discipline(LD) ),
    groupe_nominal(Ts, S, IN, Marq).
ouverture_de_marqueur(occ(nom_de_recit, S, IN, Marq), La, Ts, Ents, recit(S, Idx, Src)) :-
    jeton(Ts, S, IN, N),
    gouverneur_ou_incise(Ts, N, Marq, G),
    etendue(Ts, S, G, Marq, Idx),
    nom_de_la_source(Ts, Ents, La, N, Src).

% verbe_de_recit_que : « X raconte que », « la légende veut que », « the legend tells that »
occurrence_de_marqueur(La, Ts, occ(verbe_que, S, IV, ISj, Marq)) :-
    member(V, Ts), V = t(S, IV, _, LV, _, _, _, _, _, _),
    K is IV + 1, jeton(Ts, S, K, Kt), complementeur(Kt),
    sujet_du_verbe_de_recit(La, Ts, V, LV, Sj),
    (   Sj = t(_, ISj, _, _, _, _, _, _, _, _), enfant(Ts, S, IV, nsubj, Sj)
    ->  groupe_nominal(Ts, S, ISj, MSj)
    ;   Sj = t(_, ISj, _, _, _, _, _, _, _, _), MSj = [ISj]
    ),
    sort([IV, K|MSj], Marq).
ouverture_de_marqueur(occ(verbe_que, S, IV, ISj, Marq), La, Ts, Ents, recit(S, Idx, Src)) :-
    K is IV + 1,
    (   enfant(Ts, S, IV, ccomp, Cc)
    ->  Cc = t(_, ICc, _, _, _, _, _, _, _, _), sous_arbre_portee(Ts, S, ICc, Sa), union(Sa, Marq, Idx0), sort(Idx0, Idx)
    ;   findall(I, ( indice_de_phrase(Ts, S, I), I > K ), Apres), union(Apres, Marq, Idx0), sort(Idx0, Idx)
    ),
    jeton(Ts, S, ISj, Sj),
    nom_de_la_source(Ts, Ents, La, Sj, Src).

% le même verbe de récit sans « que » / « that » (« the legend tells Saint Martin cuts his cloak » : la spécification écrit « the legend tells (that) »),
% quand son sujet est un nom de récit placé juste avant lui (le sujet n'est pas lu dans l'arbre : l'analyseur étiquette parfois « tells » un nom) ;
% portée : la proposition complément (ccomp), ou à défaut le reste de la phrase après le verbe (REPLI DÉCLARÉ, comme avec « que »)
occurrence_de_marqueur(La, Ts, occ(verbe_sans_que, S, IV, J, Marq)) :-
    member(V, Ts), V = t(S, IV, _, LV, _, _, _, _, _, _), IV > 1,
    verbe_de_recit(La, LV),
    J is IV - 1, jeton(Ts, S, J, Sj), Sj = t(_, _, _, LSj, CSj, _, _, _, _, _), memberchk(CSj, ['NOUN', 'PROPN']), sujet_de_legende(La, LSj),
    K is IV + 1, jeton(Ts, S, K, Kt), Kt = t(_, _, _, _, CK, _, _, _, _, _), CK \== 'PUNCT', \+ complementeur(Kt),
    groupe_nominal(Ts, S, J, MSj),
    sort([IV|MSj], Marq).
ouverture_de_marqueur(occ(verbe_sans_que, S, IV, J, Marq), La, Ts, Ents, recit(S, Idx, Src)) :-
    (   enfant(Ts, S, IV, ccomp, Cc)
    ->  Cc = t(_, ICc, _, _, _, _, _, _, _, _), sous_arbre_portee(Ts, S, ICc, Sa), union(Sa, Marq, Idx0), sort(Idx0, Idx)
    ;   findall(I, ( indice_de_phrase(Ts, S, I), I > IV ), Apres), union(Apres, Marq, Idx0), sort(Idx0, Idx)
    ),
    jeton(Ts, S, J, Sj),
    nom_de_la_source(Ts, Ents, La, Sj, Src).

% comme_raconte : « as told in X », « comme le raconte X »
occurrence_de_marqueur(La, Ts, occ(comme_raconte, S, IA, IX, Marq)) :-
    member(A, Ts), A = t(S, IA, FoA, LA, _, _, _, _, _, _),
    downcase_atom(FoA, FA), once(( participe_de_recit(La, LA) ; participe_de_recit(La, FA) )),
    enfant(Ts, S, IA, mark, Mk), Mk = t(_, _, FoM, _, _, _, _, _, _, _), downcase_atom(FoM, FM), memberchk(FM, [as, comme]),
    enfant(Ts, S, IA, Rs, X), memberchk(Rs, [obl, nsubj, obj]), nominal(X), source_admise(La, Ts, X),
    X = t(_, IX, _, _, _, _, _, _, _, _),
    groupe_nominal(Ts, S, IX, MX),
    findall(I, ( enfant(Ts, S, IA, R2, T2), memberchk(R2, [mark, aux, cop, advmod]), T2 = t(_, I, _, _, _, _, _, _, _, _) ), Ms),
    sort([IA, IX|Ms], Marq0), union(Marq0, MX, Marq1), sort(Marq1, Marq).
ouverture_de_marqueur(occ(comme_raconte, S, IA, IX, Marq), La, Ts, Ents, recit(S, Idx, Src)) :-
    jeton(Ts, S, IA, A), jeton(Ts, S, IX, X),
    gouverneur(Ts, A, G),
    etendue(Ts, S, G, Marq, Idx),
    nom_de_la_source(Ts, Ents, La, X, Src).

sujet_du_verbe_de_recit(La, Ts, V, LV, Sj) :-
    V = t(S, IV, _, _, _, _, _, _, _, _),
    (   enfant(Ts, S, IV, nsubj, Sj0) -> Sj = Sj0
    ;   IV > 1, J is IV - 1, jeton(Ts, S, J, Sj0), Sj0 = t(_, _, _, _, CJ, _, _, _, _, _), CJ \== 'PUNCT' -> Sj = Sj0
    ),
    (   verbe_de_recit(La, LV) -> true
    ;   verbe_de_legende(La, LV), Sj = t(_, _, _, LSj, _, _, _, _, _, _), sujet_de_legende(La, LSj)
    ).

complementeur(t(_, _, Fo, _, _, _, _, _, _, _)) :- downcase_atom(Fo, F), memberchk(F, [que, that, 'qu\'', 'qu’']).

% comme_raconte : « as told in X », « comme le raconte X »
m_comme_raconte(La, Ts, Ents, recit(S, Idx, Src)) :-
    member(A, Ts), A = t(S, IA, FoA, LA, _, _, _, _, _, _),
    downcase_atom(FoA, FA), once(( participe_de_recit(La, LA) ; participe_de_recit(La, FA) )),
    enfant(Ts, S, IA, mark, Mk), Mk = t(_, _, FoM, _, _, _, _, _, _, _), downcase_atom(FoM, FM), memberchk(FM, [as, comme]),
    enfant(Ts, S, IA, Rs, X), memberchk(Rs, [obl, nsubj, obj]), nominal(X), source_admise(La, Ts, X),
    gouverneur(Ts, A, G),
    X = t(_, IX, _, _, _, _, _, _, _, _),
    groupe_nominal(Ts, S, IX, MX),
    findall(I, ( enfant(Ts, S, IA, R2, T2), memberchk(R2, [mark, aux, cop, advmod]), T2 = t(_, I, _, _, _, _, _, _, _, _) ), Ms),
    sort([IA, IX|Ms], Marq0), union(Marq0, MX, Marq1), sort(Marq1, Marq),
    etendue(Ts, S, G, Marq, Idx),
    nom_de_la_source(Ts, Ents, La, X, Src).

% « selon », « d'après » (« d' » + « après » en locution), « according to »
cas_de_citation(Ts, S, t(_, IC, Fo, _, _, _, _, _, _, _)) :-
    downcase_atom(Fo, F),
    (   memberchk(F, [selon, according]) -> true
    ;   enfant(Ts, S, IC, fixed, Fx), Fx = t(_, _, FoX, _, _, _, _, _, _, _), downcase_atom(FoX, FX), memberchk(FX, [après, apres]) -> true
    ;   memberchk(F, [après, apres]), IC > 1, J is IC - 1, jeton(Ts, S, J, P), P = t(_, _, FoP, _, _, _, _, _, _, _),
        downcase_atom(FoP, FP), memberchk(FP, ['d\'', 'd’'])
    ), !.

% une source : un nom propre, ou un nom commun de la liste (jamais « axe », « inscription »…)
source_admise(La, Ts0, X) :-
    (   propre(X) -> true
    ;   X = t(_, _, _, L, 'NOUN', _, _, _, _, _), source_commune(La, L) -> true
    ;   X = t(S, I, _, L, 'NOUN', _, _, _, _, _), source_a_complement(La, L),            % « le livre de Tobie », « the Book of Genesis »
        enfant(Ts0, S, I, R, T), memberchk(R, [nmod, flat, appos, compound]), propre(T)
    ), !.

% la tête gouvernée d'un marqueur : racine (analyse défaillante : repli déclaré), ou un prédicat de proposition auquel il est rattaché
% (obl, advcl, advmod) ; un marqueur rattaché à un nom échoue : aucune portée
gouverneur(Ts, t(S, _, _, _, _, _, H, R, _, _), G) :-
    rel_de_base(R, RB),
    (   H =:= 0 -> G = racine
    ;   memberchk(RB, [obl, advcl, advmod]), jeton(Ts, S, H, Hd), predicat_de_proposition(Ts, Hd) -> G = tete(H)
    ;   RB == obl, jeton(Ts, S, H, Hd), Hd = t(_, _, _, _, _, _, 0, _, _, _) -> G = tete(H)     % un oblique de la racine : la racine est le prédicat (analyse nominale)
    ).

% un marqueur en INCISE (entre virgules, entre parenthèses ou entre tirets : amendement 3 du 19/12) rattaché à un ARGUMENT d'un prédicat de proposition (nsubj, obj, obl : « Abraham, selon la Bible, lève son
% couteau », où l'analyse rattache « selon la Bible » à « Abraham ») ouvre la portée du prédicat (amendement 2 du 19/12, D-r), sauf si l'argument est
% un nom d'œuvre (« Gravure, d'après Rubens, … » : autre_oeuvre). Sans délimiteurs des deux côtés, ou rattaché à un autre nom, il n'ouvre aucune portée.
gouverneur_ou_incise(Ts, X, Marq, G) :-
    (   gouverneur(Ts, X, G0) -> G = G0
    ;   gouverneur_incise(Ts, X, Marq, G)
    ).

gouverneur_incise(Ts, t(S, _, _, _, _, _, H, R, _, _), Marq, tete(HA)) :-
    H > 0, rel_de_base(R, RB), memberchk(RB, [nmod, obl]),
    jeton(Ts, S, H, Arg), Arg = t(_, _, FoA, LA, _, _, HA, RA, _, _), rel_de_base(RA, RAB), memberchk(RAB, [nsubj, obj, obl]),
    HA > 0, jeton(Ts, S, HA, Pred), predicat_de_proposition(Ts, Pred),
    \+ ( nom_d_oeuvre_ferme(LA) ; downcase_atom(FoA, FA), nom_d_oeuvre_ferme(FA) ),
    min_list(Marq, Min), max_list(Marq, Max), Av is Min - 1, Ap is Max + 1,
    incise_fermee(Ts, S, Av, Ap).

% une incise : entre deux virgules, entre parenthèses ou entre tirets (amendement 3 du 19/12 : une incise entre parenthèses ou entre tirets vaut une
% incise entre virgules) ; le délimiteur ouvrant juste avant le marqueur et le fermant juste après
incise_fermee(Ts, S, Av, Ap) :-
    (   virgule(Ts, S, Av), virgule(Ts, S, Ap)
    ;   delimiteur(Ts, S, Av, '('), delimiteur(Ts, S, Ap, ')')
    ;   tiret(Ts, S, Av), tiret(Ts, S, Ap)
    ), !.

virgule(Ts, S, I) :- delimiteur(Ts, S, I, ',').
delimiteur(Ts, S, I, D) :- I > 0, jeton(Ts, S, I, t(_, _, D, _, _, _, _, _, _, _)).
tiret(Ts, S, I) :- member(D, ['–', '—', '‒', '―', '-']), delimiteur(Ts, S, I, D), !.

predicat_de_proposition(Ts, t(S, I, _, _, C, _, _, _, _, _)) :-
    (   memberchk(C, ['VERB', 'AUX']) -> true
    ;   enfant(Ts, S, I, R, _), memberchk(R, [nsubj, csubj, cop, aux])
    ), !.

% l'étendue d'un marqueur : son syntagme et sa portée (les indices de jetons de sa phrase, triés)
etendue(Ts, S, racine, Marq, Idx) :- findall(I, indice_de_phrase(Ts, S, I), Is), union(Is, Marq, Idx0), sort(Idx0, Idx).
% un marqueur en TÊTE de phrase qui gouverne la racine couvre aussi les propositions coordonnées à la principale, même avec leur propre sujet
% (amendement 2 du 19/12, D-r : « Selon la Genèse, Abraham sacrifie Isaac, et un ange arrête son bras. »)
etendue(Ts, S, tete(H), Marq, Idx) :-
    (   jeton(Ts, S, H, t(_, _, _, _, _, _, 0, _, _, _)), marqueur_en_tete(Ts, S, Marq)
    ->  sous_arbre_portee(Ts, S, H, avec_conjoints, Sa)
    ;   sous_arbre_portee(Ts, S, H, Sa)
    ),
    union(Sa, Marq, Idx0), sort(Idx0, Idx).

% aucun mot (hors ponctuation) avant le marqueur dans sa phrase
marqueur_en_tete(Ts, S, Marq) :-
    min_list(Marq, Min),
    \+ ( member(t(S, I, _, _, C, _, _, _, _, _), Ts), I < Min, C \== 'PUNCT' ).

% les indices des jetons de la phrase S (jeton/4 ne rend qu'une solution : il sert à retrouver un jeton connu)
indice_de_phrase(Ts, S, I) :- member(t(S, I, _, _, _, _, _, _, _, _), Ts).

% H et ses dépendants, sauf un conjoint qui a son sujet propre et une parataxe (avec leurs dépendants)
sous_arbre_portee(Ts, S, I, Is) :- sous_arbre_portee(Ts, S, I, sans_conjoint_a_sujet, Is).

% Mode : sans_conjoint_a_sujet (le défaut), ou avec_conjoints (les conjoints à sujet propre en font partie ; une parataxe, jamais)
sous_arbre_portee(Ts, S, I, Mode, [I|Is]) :-
    findall(Js, ( enfant(Ts, S, I, C), C = t(_, IC, _, _, _, _, _, R, _, _), rel_de_base(R, RB), \+ memberchk(RB, [parataxis]),
                  \+ ( Mode == sans_conjoint_a_sujet, RB == conj, ( enfant(Ts, S, IC, nsubj, _) ; enfant(Ts, S, IC, csubj, _) ) ),
                  sous_arbre_portee(Ts, S, IC, Mode, Js) ), Jss),
    append(Jss, Is).

% le syntagme nominal d'un marqueur : sa tête et ses déterminants, cas, épithètes, compléments du nom, noms composés
groupe_nominal(Ts, S, I, Is) :-
    findall(Js, ( enfant(Ts, S, I, C), C = t(_, IC, _, _, _, _, _, R, _, _), rel_de_base(R, RB),
                  memberchk(RB, [det, case, amod, flat, compound, fixed, nmod, nummod, appos]),
                  groupe_nominal(Ts, S, IC, Js) ), Jss),
    append(Jss, Is0), sort([I|Is0], Is).

% la source nommée : le nom propre de X (ou, sous un nom commun, celui de son complément nmod/flat/appos/compound) ; sinon recit_non_nomme
nom_de_la_source(Ts, Ents, La, X, Src) :-
    (   X = t(S, I, _, _, _, _, _, _, _, _),
        (   propre(X), T = X
        ;   enfant(Ts, S, I, R, T), memberchk(R, [nmod, flat, appos, compound]), propre(T)
        ;   \+ propre(X), X = t(_, _, Fo, L, _, _, _, _, _, _), capitale(Fo), \+ source_commune(La, L), \+ nom_de_recit(La, L), T = X
        )
    ->  nom_du_jeton(Ents, T, Src)
    ;   Src = recit_non_nomme
    ).

nom_du_jeton(Ents, T, Src) :-
    (   member(ent(_, _, Ns, _, Ms), Ents), memberchk(T, Ms), Ns \== []
    ->  findall(Fo, member(t(_, _, Fo, _, _, _, _, _, _, _), Ns), Fos), atomic_list_concat(Fos, ' ', Src)
    ;   T = t(_, _, Src, _, _, _, _, _, _, _)
    ).

% appliquer_recits(+Recits, +Ts, +Ents, +Fs0, -Fs) : les assertions dont le jeton est dans une portée prennent portee source et enonciateur cite(Src)
appliquer_recits(Rs, Ts, Ents, Fs0, Fs) :-
    findall(A-Src, ( member(F, Fs0), id_assertion(F, A), jeton_de_assertion(Ts, Ents, Fs0, A, t(S, I, _, _, _, _, _, _, _, _)),
                     once(( member(recit(S, Idx, Src), Rs), memberchk(I, Idx) )) ),
            Pris0),
    sort(Pris0, Pris1),
    findall(A-Src, ( member(A-Src, Pris1), \+ ( memberchk(entite(A, _, _), Fs0), referent_figure_hors_portee(Fs0, Pris1, A) ) ), Pris),
    maplist(recit_sur_assertion(Pris), Fs0, Fs1),
    exclude(saillance_d_une_source(Pris), Fs1, Fs).

% un référent coréférent d'un référent figuré (portée `represente`) dont la mention n'est dans aucune portée garde sa portée (§ 4.2, point 3)
referent_figure_hors_portee(Fs, Pris, E) :-
    coref_atteint(Fs, [E], Atteints),
    member(E2, Atteints), E2 \== E,
    \+ memberchk(E2-_, Pris), memberchk(entite(E2, _, _), Fs), memberchk(portee(E2, represente), Fs), !.

coref_atteint(Fs, Vus, Tous) :-
    findall(E2, ( member(E1, Vus), ( member(coref(E1, E2), Fs) ; member(coref(E2, E1), Fs) ), \+ memberchk(E2, Vus) ), Nouveaux0),
    sort(Nouveaux0, Nouveaux),
    (   Nouveaux == [] -> Tous = Vus ; append(Vus, Nouveaux, Vus1), coref_atteint(Fs, Vus1, Tous) ).

recit_sur_assertion(Pris, portee(A, _), portee(A, source)) :- memberchk(A-_, Pris), !.
recit_sur_assertion(Pris, enonciateur(A, _), enonciateur(A, cite(Src))) :- memberchk(A-Src, Pris), !.
recit_sur_assertion(_, F, F).

saillance_d_une_source(Pris, saillance(E, _)) :- memberchk(E-_, Pris).
