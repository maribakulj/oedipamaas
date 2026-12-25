:- encoding(utf8).
/*  X7.7, préférences de sélection (docs/ETUDE_SELECTION_CONTEXTUELLE.md, § 2.6 et § 5.3) : pour un nom argument d'un verbe,
    préférer les sens compatibles avec le type que les cadres de VerbNet attendent à sa position (docs/CADRES_VERBAUX.md).
    Une restriction de sélection PRÉFÈRE, elle n'exclut jamais (PRINCIPES_INTERPRETATION.md, § 3.2 : une personnification, une
    allégorie violent les restrictions sans que la lecture soit mal formée). Ce module ne lit aucune ressource : les jetons de
    l'analyse, les cadres, les rôles et la hiérarchie des sens lui sont donnés par l'appelant.

    Jetons d'une phrase : mot(I, Forme, Lemme, Cat, Traits, Tete, Relation, Debut, Fin), comme le rend udpipe:analyser/3.

    fonctions_d_argument(+Mots, +I, -Arguments)
        Les couples verbe(J, Participe) - Fonction du jeton I, d'après la table de diathèse (PRINCIPES_INTERPRETATION.md,
        § 4.1) : Fonction dans {sujet, objet, objet2, pp(Prep), a1_ou_a2, a1_reduit}. Ensemble ordonné ; [] si I n'est
        l'argument d'aucun verbe. a1_ou_a2 (participe passé épithète) et a1_reduit (complément en « by » / « par » d'un passif
        réduit, § 4.2) se résolvent avec la transitivité des cadres (resoudre_fonction/3).
    sujets_pronoms(+Mots, +V, -Pronoms)
        Les couples Forme-Argument (a1 : actif ; a2 : passif) des pronoms personnels sujets du verbe V, propres ou partagés
        par coordination ; lu dans l'arbre, comme la diathèse (le lecteur du moteur ne donne aucun rôle au pronom).
    resoudre_fonction(+Fonction, +Transitivite, -Fonctions)
        Transitivite : transitifs | intransitifs | les_deux | aucun_cadre.
    restrictions_pour(+Fonction, +Cadres, +Roles, -Attendues)
        Cadres : la liste des liaisons (f(Fonction, role(Role, RestrictionsSyntaxiques)) et verbe), une par cadre ; Roles :
        Role-Restrictions de la classe. Attendues : les restrictions de sélection non vides des positions qui répondent à la
        fonction (ensemble ordonné).
    position_libre(+Fonction, +Cadres, +Roles)
        Vrai si un cadre a la position avec un rôle SANS restriction de sélection déclarée : la classe admet tout.
    attentes_des_classes(+Fonctions, +Classes, -Attente)
        Classes : [c(Cadres, Roles)]. Attente = libre (une classe ou un cadre laisse la position libre) ou restreinte(Rs)
        (union des restrictions ; [] : aucune classe n'a la position, rien n'est attendu).
    unir_attentes(+Attentes, -Attendues)
        L'union sur les positions et les verbes dont un nom est argument : si une attente est libre, Attendues = [].
    satisfait(+Restriction, :Type, -V)      V dans {vrai, inconnu, faux} (logique de Kleene) ; Type(Trait, V0) dit si le sens
        appartient au type (vrai, faux ou inconnu).
    cle_selection(+Attendues, :Type, -Cle)
        Cle = sel(0) compatible avec au moins une restriction attendue, sel(1) inconnu, sel(2) incompatible avec toutes ;
        sel(0) pour tous sans restriction attendue (abstention : clés égales).
    type_du_synset(+Fermeture, +Trait, -V)
        Fermeture : l'ensemble ordonné des synsets du sens et de ses hyperonymes (instances comprises).
    types_synsets(?Trait, ?Synsets)         la correspondance, écrite à la main et versionnée, des types de VerbNet vers
        WordNet 3.0 (voir plus bas, ligne à ligne) ; hierarchie_vn/2 : les arcs de la figure de VerbNet.  */
:- module(contexte_selection, [ fonctions_d_argument/3, sujets_pronoms/3, resoudre_fonction/3, restrictions_pour/4,
                                position_libre/3, attentes_des_classes/3, unir_attentes/2, satisfait/3, cle_selection/3,
                                type_du_synset/3, types_synsets/2, hierarchie_vn/2, version_types/1 ]).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(error)).
:- use_module(library(ordsets)).
:- use_module(library(yall)).

:- meta_predicate satisfait(+, 2, -), cle_selection(+, 2, -).

version_types('types_verbnet_wn30_2').

% ---------------------------------------------------------------------------------------------------------------------
% La table des types. Source des définitions : la figure officielle de VerbNet, « Selectional Restrictions associated with
% thematic roles » (https://verbs.colorado.edu/verbnet/images/selrestr.gif, SHA-256 7c9e108f…4dc7, lue le 25/12/2026).
% Principe : un type couvre les synsets qu'il désigne ET ceux de ses sous-types dans la figure (hierarchie_vn/2) ; la
% correspondance vient des définitions et de la hiérarchie de WordNet 3.0, non des cas d'un jeu.
%
%  human          une personne ; « people » est un groupe de personnes (WordNet le range sous group).
%  animal         un animal, ou un groupe d'animaux (troupeau, volée : animal_group).
%  body_part      partie du corps, et ses téguments (cheveux, barbe : body_covering, que WordNet range hors body_part).
%  animate        figure : human, animal ET body-part ; plus les êtres spirituels et imaginaires, que WordNet range sous
%                 cognition.
%  machine        machine.n.01 et, sous-type de la figure, vehicle.
%  vehicle        vehicle.n.01.
%  force          phénomène naturel (vent, pluie, foudre) et force.n.02.
%  int_control    figure : force, machine, animate. organization en est un nœud SÉPARÉ (VerbNet écrit d'ailleurs
%                 int_control | organization).
%  comestible     food.n.01 (substance, boissons comprises) et food.n.02 (aliment solide).
%  garment        clothing (vêtements, coiffes) et footwear.n.02 (chaussures, que WordNet range hors clothing).
%  solid          objet physique, solide (matière) et partie du corps (que WordNet range hors object).
%  substance      matter.n.03 : substance.n.01 ne couvre ni les aliments ni les matériaux de substance.n.07.
%  concrete       physical_entity, plus les synsets d'animate que WordNet range sous abstraction (figure : animate est
%                 sous concrete).
%  abstract       abstraction, plus le son comme vibration (figure : sound est sous abstract).
%  communication  communication.n.02.
%  sound          les sens de « sound » (propriété, sensation, vibration, évènement) et la communication auditive (voix,
%                 musique, cri).
%  location       figure : regionPP, place, OBJECT. D'où object.n.01 (qui contient location.n.01) et les lieux que WordNet
%                 range hors object : étendues d'eau, atmosphère, lieux imaginaires.
%  region         figure : regionPP, une propriété du syntagme prépositionnel (« the area near … »), pas d'un nom : voir
%                 type_de_syntagme/1.
%  organization   organization.n.01.
%  time           période, unité de temps, instant, heure, temps.
%  currency       monnaie, argent, unité monétaire, somme : « money » et « dollar » ne sont pas sous currency.n.01.
%  eventive       event.n.01.
%  biotic         (hors figure ; rôle « patient » de eat, drink) : être vivant ou ce qui en vient : organisme, aliment,
%                 partie de plante ou du corps.
%  refl, plural, elongated, nonrigid, pointy : sans correspondance dans WordNet (« inconnu »).
%
% Limite : VerbNet écrit aussi « animate ET organization » et « concrete ET organization » (quelques classes), qu'aucun
% synset de WordNet ne satisfait (organization est un nœud séparé) ; gardé tel quel, « et » = minimum, sans réinterprétation.
% ---------------------------------------------------------------------------------------------------------------------
types_synsets(human, ['wn30:00007846-n', 'wn30:07942152-n']).
types_synsets(animal, ['wn30:00015388-n', 'wn30:07993929-n']).
types_synsets(body_part, ['wn30:05220461-n', 'wn30:05237755-n']).
types_synsets(animate, ['wn30:00007846-n', 'wn30:07942152-n', 'wn30:00015388-n', 'wn30:07993929-n', 'wn30:09504135-n',
                        'wn30:09483738-n', 'wn30:05220461-n', 'wn30:05237755-n']).
types_synsets(machine, ['wn30:03699975-n', 'wn30:04524313-n']).
types_synsets(vehicle, ['wn30:04524313-n']).
types_synsets(force, ['wn30:11408559-n', 'wn30:11458624-n']).
types_synsets(int_control, ['wn30:00007846-n', 'wn30:07942152-n', 'wn30:00015388-n', 'wn30:07993929-n', 'wn30:09504135-n',
                            'wn30:09483738-n', 'wn30:05220461-n', 'wn30:05237755-n', 'wn30:03699975-n', 'wn30:04524313-n',
                            'wn30:11408559-n', 'wn30:11458624-n']).
types_synsets(comestible, ['wn30:00021265-n', 'wn30:07555863-n']).
types_synsets(garment, ['wn30:03051540-n', 'wn30:03380867-n']).
types_synsets(solid, ['wn30:00002684-n', 'wn30:15046900-n', 'wn30:05220461-n']).
types_synsets(substance, ['wn30:00020827-n']).
types_synsets(concrete, ['wn30:00001930-n', 'wn30:07942152-n', 'wn30:07993929-n', 'wn30:09504135-n', 'wn30:09483738-n']).
types_synsets(abstract, ['wn30:00002137-n', 'wn30:11480930-n']).
types_synsets(communication, ['wn30:00033020-n']).
types_synsets(sound, ['wn30:04981139-n', 'wn30:05718254-n', 'wn30:11480930-n', 'wn30:07371293-n', 'wn30:07109019-n']).
types_synsets(location, ['wn30:00002684-n', 'wn30:00027167-n', 'wn30:09225146-n', 'wn30:09210604-n', 'wn30:05625879-n']).
types_synsets(organization, ['wn30:08008335-n']).
types_synsets(time, ['wn30:15113229-n', 'wn30:15154774-n', 'wn30:15180528-n', 'wn30:15129927-n', 'wn30:00028270-n']).
types_synsets(currency, ['wn30:13385913-n', 'wn30:13384557-n', 'wn30:13250542-n', 'wn30:13604718-n', 'wn30:13331198-n']).
types_synsets(eventive, ['wn30:00029378-n']).
types_synsets(biotic, ['wn30:00004475-n', 'wn30:00021265-n', 'wn30:07555863-n', 'wn30:13086908-n', 'wn30:05220461-n',
                       'wn30:05237755-n']).

% un type qui dit la forme du syntagme et non la sorte du nom : aucun sens de nom n'en est un
type_de_syntagme(region).

type_sans_correspondance(refl).
type_sans_correspondance(plural).
type_sans_correspondance(elongated).
type_sans_correspondance(nonrigid).
type_sans_correspondance(pointy).

% les arcs enfant-parent de la figure de VerbNet, entre types qui ont une correspondance
hierarchie_vn(int_control, concrete).
hierarchie_vn(force, int_control).
hierarchie_vn(machine, int_control).
hierarchie_vn(vehicle, machine).
hierarchie_vn(animate, int_control).
hierarchie_vn(animate, concrete).
hierarchie_vn(human, animate).
hierarchie_vn(animal, animate).
hierarchie_vn(body_part, animate).
hierarchie_vn(comestible, concrete).
hierarchie_vn(garment, concrete).
hierarchie_vn(machine, concrete).
hierarchie_vn(solid, concrete).
hierarchie_vn(substance, concrete).
hierarchie_vn(sound, abstract).
hierarchie_vn(communication, abstract).

type_du_synset(Fermeture, Trait, V) :-
    must_be(list(atom), Fermeture),
    must_be(atom, Trait),
    (   types_synsets(Trait, Synsets)
    ->  ( member(S, Synsets), memberchk(S, Fermeture) -> V = vrai ; V = faux )
    ;   type_de_syntagme(Trait) -> V = faux
    ;   type_sans_correspondance(Trait) -> V = inconnu
    ;   domain_error(type_de_verbnet, Trait)
    ).

% =====================================================================================================================
% La diathèse : quel argument d'un verbe un nom réalise (UD)
% =====================================================================================================================

fonctions_d_argument(Mots, I, Arguments) :-
    must_be(list, Mots),
    must_be(positive_integer, I),
    (   member(mot(I, _, _, _, _, _, _, _, _), Mots) -> true ; existence_error(jeton, I) ),
    findall(A, argument_de(Mots, I, A), As0),
    sort(As0, Arguments).

% le jeton, ou la tête de sa coordination (un coordonné prend la fonction du premier)
argument_de(Mots, I, A) :-
    porteur(Mots, I, J),
    argument_direct(Mots, J, A).

porteur(Mots, I, J) :-
    (   member(mot(I, _, _, _, _, H, R, _, _), Mots), relation_base(R, conj), H > 0
    ->  porteur(Mots, H, J)
    ;   J = I
    ).

% 1. une relation d'argument vers un verbe
argument_direct(Mots, I, verbe(V, non)-F) :-
    member(mot(I, _, _, _, _, V, R, _, _), Mots),
    V > 0, verbe(Mots, V),
    \+ relation_base(R, conj),
    fonction(Mots, V, I, R, F).
% 2. le nom modifié par un participe (épithète, ou coordonné à un participe épithète) : passif réduit, participe en -ing
argument_direct(Mots, I, verbe(V, oui)-F) :-
    participe_modifie(Mots, V, I),
    fonction_du_participe(Mots, V, F).
% 3. l'antécédent d'une relative prend la fonction du pronom relatif
argument_direct(Mots, I, verbe(V, non)-F) :-
    member(mot(V, _, _, 'VERB', _, I, R, _, _), Mots),
    relative(R),
    member(mot(P, _, _, 'PRON', Traits, V, RP, _, _), Mots),
    memberchk('PronType'='Rel', Traits),
    fonction(Mots, V, P, RP, F).
% 4. le sujet partagé par des verbes coordonnés (le nom, ou l'antécédent du pronom relatif qui est ce sujet)
argument_direct(Mots, I, verbe(V, non)-F) :-
    member(mot(V, _, _, 'VERB', _, _, _, _, _), Mots),
    sujet_partage(Mots, V, S),
    antecedent_ou_lui(Mots, S, I),
    voix(Mots, V, Voix),
    fonction_du_sujet(Voix, F).
% 5. au passif coordonné, l'agent du premier verbe est aussi l'a1 du second s'il n'en a pas (§ 4.1)
argument_direct(Mots, I, verbe(V, non)-F) :-
    agent_partage(Mots, V, I, F).

verbe(Mots, V) :- member(mot(V, _, _, 'VERB', _, _, _, _, _), Mots), !.

relation_base(R, B) :- atomic_list_concat([B|_], ':', R).

relative(R) :- atom_concat(acl, Suite, R), sub_atom(Suite, _, _, _, relcl), !.

traits(Mots, I, Traits) :- member(mot(I, _, _, _, Traits, _, _, _, _), Mots), !.

% le verbe V a-t-il un fils de relation de base B ?
fils(Mots, V, B) :- member(mot(_, _, _, _, _, V, R, _, _), Mots), relation_base(R, B), !.

sujet_propre(Mots, V) :-
    member(mot(_, _, _, _, _, V, R, _, _), Mots),
    ( relation_base(R, nsubj) ; relation_base(R, csubj) ; R == expl ; R == 'expl:subj' ), !.

% V2 coordonné au verbe V1. Sans coupure : avec V2 libre (règle 5), toutes les coordinations de la phrase sont examinées,
% pas seulement la première
coordonne(Mots, V2, V1) :-
    member(mot(V2, _, _, 'VERB', _, V1, R, _, _), Mots), relation_base(R, conj), verbe(Mots, V1).

forme_participe(Mots, V, Forme) :-
    traits(Mots, V, Traits),
    (   memberchk('VerbForm'='Ger', Traits) -> Forme = en_ing
    ;   memberchk('VerbForm'='Part', Traits)
    ->  ( memberchk('Tense'='Pres', Traits) -> Forme = present ; Forme = passe )
    ).

% participe_modifie(+Mots, ?V, ?N) : le participe V modifie le nom N (acl, amod, appos, non relative ; ou coordonné à un tel
% participe, sans auxiliaire ni sujet propre). En -ing ou au présent, il n'a pas de sujet propre ; en -ing, pas de marqueur
% (« the act of holding »).
participe_modifie(Mots, V, N) :-
    member(mot(V, _, _, 'VERB', _, H, R, _, _), Mots),
    forme_participe(Mots, V, Forme),
    \+ ( Forme \== passe, sujet_propre(Mots, V) ),
    \+ ( Forme == en_ing, fils(Mots, V, mark) ),
    (   relation_base(R, B), memberchk(B, [acl, amod, appos]), \+ relative(R), H > 0
    ->  N = H
    ;   coordonne(Mots, V, V1), \+ fils(Mots, V, aux), \+ sujet_propre(Mots, V), participe_modifie(Mots, V1, N)
    ).

fonction_du_participe(Mots, V, F) :-
    forme_participe(Mots, V, Forme),
    ( Forme == passe -> F = a1_ou_a2 ; F = sujet ).

% passif réduit : participe passé qui modifie un nom, sans auxiliaire
passif_reduit(Mots, V) :-
    forme_participe(Mots, V, passe),
    traits(Mots, V, Traits), memberchk('Tense'='Past', Traits),
    \+ fils(Mots, V, aux),
    participe_modifie(Mots, V, _), !.

% la voix : passive si la morphologie ou « aux:pass » le disent, ou si un participe passé coordonné sans auxiliaire partage
% celui d'un premier verbe passif (« was stripped and beaten ») ; sinon active
voix(Mots, V, Voix) :-
    (   passif_marque(Mots, V) -> Voix = passive
    ;   forme_participe(Mots, V, passe), \+ fils(Mots, V, aux), coordonne(Mots, V, V1), voix(Mots, V1, passive)
    ->  Voix = passive
    ;   Voix = active
    ).

passif_marque(Mots, V) :-
    (   traits(Mots, V, Traits), memberchk('Voice'='Pass', Traits) -> true
    ;   member(mot(_, _, _, _, _, V, 'aux:pass', _, _), Mots) -> true
    ).

% le sujet grammatical de V : le sien, sinon celui du verbe auquel il est coordonné. Voix mixtes : rien (le § 4.1 partage
% l'argument a1, la syntaxe partage le sujet : les deux divergent, aucune fonction n'est ajoutée).
sujet_de(Mots, V, S) :-
    member(mot(S, _, _, _, _, V, R, _, _), Mots), relation_base(R, nsubj).
sujet_de(Mots, V, S) :-
    sujet_partage(Mots, V, S).

sujet_partage(Mots, V, S) :-
    coordonne(Mots, V, V1),
    \+ sujet_propre(Mots, V),
    \+ participe_modifie(Mots, V, _),
    voix(Mots, V, Voix),
    voix(Mots, V1, Voix),
    sujet_de(Mots, V1, S).

fonction_du_sujet(active, sujet).
fonction_du_sujet(passive, objet).

% un pronom relatif sujet désigne l'antécédent de sa relative
antecedent_ou_lui(Mots, S, I) :-
    (   member(mot(S, _, _, 'PRON', Traits, V, _, _, _), Mots), memberchk('PronType'='Rel', Traits),
        member(mot(V, _, _, _, _, N, R, _, _), Mots), relative(R), N > 0
    ->  I = N
    ;   I = S
    ).

% agent_partage(+Mots, ?V, ?I, -F) : I est l'agent du premier de la coordination, partagé avec V qui n'en a pas
agent_partage(Mots, V, I, F) :-
    coordonne(Mots, V, V1),
    \+ agent_de(Mots, V, _),
    (   passif_reduit(Mots, V1), passif_reduit(Mots, V) -> F = a1_reduit
    ;   voix(Mots, V, passive), voix(Mots, V1, passive), \+ sujet_propre(Mots, V) -> F = sujet
    ),
    agent_de(Mots, V1, I).

agent_de(Mots, V, I) :-
    member(mot(I, _, _, _, _, V, R, _, _), Mots),
    (   R == 'obl:agent' -> true
    ;   relation_base(R, obl), preposition(Mots, I, P), agentive(P)
    ).

% fonction(+Mots, +Verbe, +Jeton, +Relation, -Fonction) : la position de surface de VerbNet que la diathèse donne
fonction(Mots, V, I, R, F) :-
    (   R == 'obl:agent' -> F = sujet
    ;   R == 'nsubj:pass' -> F = objet
    ;   relation_base(R, nsubj) -> voix(Mots, V, Voix), fonction_du_sujet(Voix, F)
    ;   relation_base(R, obj) -> ( fils(Mots, V, iobj) -> F = objet2 ; F = objet )
    ;   relation_base(R, iobj) -> F = objet
    ;   relation_base(R, obl)
    ->  preposition(Mots, I, P),
        (   agentive(P), voix(Mots, V, passive) -> member(F, [sujet, pp(P)])
        ;   agentive(P), passif_reduit(Mots, V) -> member(F, [a1_reduit, pp(P)])
        ;   F = pp(P)
        )
    ).

agentive(by).
agentive(par).

% la préposition : le lemme du fils « case » et de ses fils « fixed » (« out of »), en minuscules ; sans « case », aucune
preposition(Mots, I, P) :-
    member(mot(C, _, L, _, _, I, R, _, _), Mots), relation_base(R, case), !,
    findall(LF, member(mot(_, _, LF, _, _, C, fixed, _, _), Mots), Fs),
    atomic_list_concat([L|Fs], ' ', P0),
    downcase_atom(P0, P).

% =====================================================================================================================
% Le pronom sujet (pour la mesure « rôles » : le lecteur du moteur ne lui donne aucun rôle)
% =====================================================================================================================

sujets_pronoms(Mots, V, Pronoms) :-
    must_be(list, Mots),
    must_be(positive_integer, V),
    (   member(mot(V, _, _, _, _, _, _, _, _), Mots) -> true ; existence_error(jeton, V) ),
    findall(Forme-Arg,
            ( member(mot(I, Forme, _, 'PRON', Traits, _, _, _, _), Mots),
              memberchk('PronType'='Prs', Traits),
              \+ memberchk('Poss'='Yes', Traits),
              porteur(Mots, I, J),
              sujet_de(Mots, V, J),
              voix(Mots, V, Voix),
              argument_du_sujet(Voix, Arg) ),
            Ps0),
    sort(Ps0, Pronoms).

argument_du_sujet(active, a1).
argument_du_sujet(passive, a2).

resoudre_fonction(a1_ou_a2, Transitivite, Fs) :- !,
    (   Transitivite == transitifs -> Fs = [objet]
    ;   Transitivite == intransitifs -> Fs = [sujet]
    ;   Transitivite == les_deux -> Fs = [objet, sujet]
    ;   Transitivite == aucun_cadre -> Fs = []
    ;   domain_error(transitivite, Transitivite)
    ).
% « by » après un participe passé réduit : l'agent n'existe que si le verbe a un cadre transitif (§ 4.2 : pas de passif sans)
resoudre_fonction(a1_reduit, Transitivite, Fs) :- !,
    (   memberchk(Transitivite, [transitifs, les_deux]) -> Fs = [sujet]
    ;   memberchk(Transitivite, [intransitifs, aucun_cadre]) -> Fs = []
    ;   domain_error(transitivite, Transitivite)
    ).
resoudre_fonction(F, _, [F]).

% =====================================================================================================================
% Les restrictions attendues à une position
% =====================================================================================================================

% une position dont la restriction syntaxique dit une proposition est écartée (ce n'est pas un nom qui l'occupe)
proposition(Syn) :-
    sous_terme(r(+, X), Syn),
    \+ memberchk(X, [plural, refl, genitive, definite]), !.

sous_terme(T, T).
sous_terme(S, T) :- compound(T), T =.. [_|As], member(A, As), sous_terme(S, A).

restrictions_pour(Fonction, Cadres, Roles, Attendues) :-
    must_be(list, Cadres), must_be(list, Roles),
    findall(R,
            ( member(Liaison, Cadres),
              member(f(Pos, role(Role, Syn)), Liaison),
              repond(Fonction, Pos),
              \+ proposition(Syn),
              member(Role-R, Roles),
              non_vide(R) ),
            Rs0),
    sort(Rs0, Attendues).

non_vide(et(L)) :- L \== [].
non_vide(ou(L)) :- L \== [].
non_vide(r(_, _)).

position_libre(Fonction, Cadres, Roles) :-
    must_be(list, Cadres), must_be(list, Roles),
    member(Liaison, Cadres),
    member(f(Pos, role(Role, Syn)), Liaison),
    repond(Fonction, Pos),
    \+ proposition(Syn),
    \+ ( member(Role-R, Roles), non_vide(R) ),
    !.

% l'union des types admis : une seule classe qui admet tout rend la position libre
attentes_des_classes(Fonctions, Classes, Attente) :-
    must_be(list, Fonctions), must_be(list, Classes),
    (   member(F, Fonctions), member(c(Cadres, Roles), Classes), position_libre(F, Cadres, Roles)
    ->  Attente = libre
    ;   findall(R, ( member(F, Fonctions), member(c(Cadres, Roles), Classes),
                     restrictions_pour(F, Cadres, Roles, Rs), member(R, Rs) ), R0),
        sort(R0, Union),
        Attente = restreinte(Union)
    ).

unir_attentes(Attentes, Attendues) :-
    must_be(list, Attentes),
    maplist(attente_bien_formee, Attentes),
    (   memberchk(libre, Attentes) -> Attendues = []
    ;   findall(R, ( member(restreinte(Rs), Attentes), member(R, Rs) ), R0),
        sort(R0, Attendues)
    ).

attente_bien_formee(A) :-
    (   nonvar(A), ( A == libre ; A = restreinte(L), is_list(L) ) -> true ; domain_error(attente, A) ).

repond(sujet, sujet).
repond(objet, objet).
repond(objet2, objet2).
repond(pp(P), pp(Spec)) :- prep_admise(Spec, P).

prep_admise(preps(Ps), P) :- !, ( memberchk(P, Ps) -> true ; memberchk(optionnelle(P), Ps) ).
prep_admise(classe(_), _) :- !.
prep_admise(quelconque, _) :- !.
prep_admise(Spec, _) :- domain_error(specification_de_preposition, Spec).

% =====================================================================================================================
% L'évaluation d'un sens
% =====================================================================================================================

satisfait(et(Rs), Type, V) :- !,
    maplist({Type}/[R, X]>>satisfait(R, Type, X), Rs, Xs),
    (   memberchk(faux, Xs) -> V = faux ; memberchk(inconnu, Xs) -> V = inconnu ; V = vrai ).
satisfait(ou(Rs), Type, V) :- !,
    maplist({Type}/[R, X]>>satisfait(R, Type, X), Rs, Xs),
    (   memberchk(vrai, Xs) -> V = vrai ; memberchk(inconnu, Xs) -> V = inconnu ; V = faux ).
satisfait(r(+, T), Type, V) :- !, call(Type, T, V), must_be(oneof([vrai, faux, inconnu]), V).
satisfait(r(-, T), Type, V) :- !, call(Type, T, V0), must_be(oneof([vrai, faux, inconnu]), V0), negation(V0, V).
satisfait(R, _, _) :- domain_error(restriction_de_selection, R).

negation(vrai, faux).
negation(faux, vrai).
negation(inconnu, inconnu).

cle_selection(Attendues, Type, sel(N)) :-
    must_be(list, Attendues),
    (   Attendues == [] -> N = 0
    ;   maplist({Type}/[R, X]>>satisfait(R, Type, X), Attendues, Xs),
        (   memberchk(vrai, Xs) -> N = 0 ; memberchk(inconnu, Xs) -> N = 1 ; N = 2 )
    ).
