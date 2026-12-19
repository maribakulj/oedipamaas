% C* : critere gele de « la tete d'un genitif est un nom d'action » (decision F-32, 16/12).
% Prolog, sans K Iconclass : le critere ne lit que des faits de lemmes (cstar_base.pl, produit une fois a partir de
% WordNet 3.0, WOLF et du fichier morphosemantique) et les listes fermees ci-dessous.
% Specification, justifications et comptes : CRITERE_CSTAR.md. Ne plus modifier apres le gel.

:- module(cstar, [cstar_tete/2, exclu/3, ajoute/3]).
:- use_module(cstar_base).
:- encoding(utf8).

% cstar_tete(+Langue, +Lemme) : vrai si la tete de lemme Lemme (langue fr ou en) est marquee par C*.
cstar_tete(Lang, Lemme) :-
    downcase_atom(Lemme, L),
    \+ exclu(_, Lang, L),
    (   ajoute(Lang, L, _)
    ;   base(Lang, L)
    ), !.

% Base : l'union recommandee sans NOMLEX ni DBnary.
base(Lang, L) :- base_lemme(Lang, L, 1, _, _).            % C1b : un sens act/event/process
base(Lang, L) :- base_lemme(Lang, L, _, 1, _).            % C4ce : un meme sens avec lien `event`
base(en, L)   :- base_lemme(en, L, _, _, 1).              % gerondif nominalise
base(fr, L)   :- suffixe_fr(L).                           % suffixe nominal d'action

suffixe_fr(L) :-
    atom_length(L, N), N > 5,
    member(S, [ation, ition, ution, sion, tion, ement, ment, age, ure, ance, ence, aison, ade, 'ée']),
    sub_atom(L, _, _, 0, S), !.

% ---------------------------------------------------------------------------------------------------------------
% Listes fermees d'exclusion : exclu(Classe, Langue, Lemme)
% Une classe ecarte des noms qui ne designent pas un evenement, un acte ni un processus mais qu'un sens secondaire
% (acte, evenement, ou un lien verbal fortuit) fait entrer dans la base.
% ---------------------------------------------------------------------------------------------------------------
exclu(Classe, Lang, Lemme) :- exclu_liste(Classe, Lang, Liste), memberchk(Lemme, Liste).

% representation : image, symbole, modele, figure : la relation est « represente », jamais un role
exclu_liste(representation, en, [caricature, figure, image, mark, model, painting, personification, portrait,
                                 representation, sign, symbol, emblem, insignia, picture, likeness]).
exclu_liste(representation, fr, [caricature, figure, image, insigne, marque, 'modèle', personnification,
                                 'représentation', signe, symbole, peinture, portrait, 'emblème', effigie]).
% partie : partie d'un tout (meronyme), partie du corps, bout, cote
exclu_liste(partie, en, [part, piece, portion, section, fragment, half, remainder, side, tip, quarter, head, foot,
                         hand, lip, bosom, arm, leg, eye, ear, shoulder, limb]).
exclu_liste(partie, fr, [partie, 'pièce', portion, section, segment, 'moitié', reste, 'côté', bout, 'tête', main,
                         pied, 'lèvre', chevelure, bras, jambe, oeil, 'œil', oreille, 'épaule', bouche, centre,
                         'façade', quart]).
% groupe : collectif, serie, paire
exclu_liste(groupe, en, [group, series, collection, couple, pair, set, army, fleet, people, family, offspring]).
exclu_liste(groupe, fr, [groupe, 'série', collection, couple, paire, ensemble, 'armée', flotte, peuple, famille,
                         'descendance', troupeau]).
% type et forme : taxon, maniere, aspect
exclu_liste(type_forme, en, [type, kind, sort, form, shape, variant, manner, aspect, variety, species]).
exclu_liste(type_forme, fr, [type, sorte, forme, aspect, variante, version, 'manière', 'espèce', apparence]).
% texte et recit : le recit ou le livre est un theme ou un objet, non l'evenement du libelle (guide v2.1, § 5.6) ;
% la classe noun.communication sans lien `event` est deja ecartee par la base (C1b ne contient pas noun.communication,
% C4ce exige un lien `event` sur le meme sens) ; cette liste ecarte les textes dont un sens porte fortuitement ce lien
exclu_liste(texte_recit, en, [story, history, legend, tale, riddle, parable, epistle, letter, book]).
exclu_liste(texte_recit, fr, [histoire, 'récit', 'légende', conte, 'énigme', parabole, 'épître', lettre, livre, cantique]).
% temps : point ou periode du temps
exclu_liste(temps, en, [time, period, moment, age, month, day, hour, season]).
exclu_liste(temps, fr, [moment, 'période', saison, heure, 'journée', jour, mois, 'âge', temps, instant, 'époque']).
% concret : objet, animal, personne, lieu, matiere ; les noms en -ure, -age, -ment, -aison qui sont des objets
exclu_liste(concret, en, [bird, bull, castle, field, ladder, rock, box, reel, rattle, wind, stream, doctor,
                          attendant, soul, house, court, thunderbolt, mould, device, ball, deposit, sex, metalwork]).
exclu_liste(concret, fr, [armure, ceinture, personnage, maison, 'vêtement', nourriture, 'château', 'cité', porte,
                          piscine, pierre, rocher, rouleau, roulette, tuyau, fontaine, mer, 'vallée', champ, chemin,
                          oiseau, taureau, sang, ossement, 'âme', atelier, docteur, courbe, cour, lieu, pays]).
% discipline : l'art, la musique, la politique, la langue (domaine, non evenement)
exclu_liste(discipline, en, [art, music, politics, language]).
exclu_liste(discipline, fr, [musique, politique, langage]).

% ---------------------------------------------------------------------------------------------------------------
% Liste fermee de lemmes ajoutes : ajoute(Langue, Lemme, Justification)
% Noms d'action au sens du guide (§ 5.6) que la base manque ; aucun n'est dans une liste d'exclusion.
% ---------------------------------------------------------------------------------------------------------------
ajoute(en, prophecy,    'acte de prophetiser (exemple de F-32) ; WordNet 3.0 ne relie pas prophecy a prophesy, le lien event est porte par un autre sens').
ajoute(en, repentance,  'acte de se repentir ; sens non act dans WordNet').
ajoute(en, incensation, 'acte d\'encenser ; absent de WordNet').
ajoute(en, passion,     'la Passion du Christ, evenement ; le sens d\'evenement manque dans WordNet').
ajoute(en, banquet,     'evenement (festin) ; sens act/event absent dans WordNet').
ajoute(en, cult,        'acte du culte (equivalent de « culte » en francais, deja marque) ; sens act absent').
ajoute(fr, 'prophétie', 'acte de prophetiser (exemple de F-32) ; hors C4ce comme prophecy').
ajoute(fr, supplice,    'acte de supplicier ; hors WOLF').
ajoute(fr, 'préparatif','acte de preparer (pluriel usuel) ; hors WOLF, sans suffixe').
ajoute(fr, repentir,    'acte de se repentir ; sens non act dans WOLF').
ajoute(fr, festin,      'evenement (repas de fete) ; sens event absent dans WOLF').
ajoute(fr, 'conquête',  'acte de conquerir ; sens non act dans WOLF').
