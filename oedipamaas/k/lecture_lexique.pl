/*  La ressource lexicale de la négation et de la modalité (docs/LEXIQUE_LECTURE.md 1.2, § 3, étape A).

    Les mots que le lecteur (socle/interpretation.pl) consulte pour nier, modaliser et lire une alternative : ce sont ceux que ses listes
    portaient, ni plus ni moins, dans le même ordre. Des faits seulement : aucune règle de lecture ici.

    Deux sortes de classes (§ 2) :
      - les classes grammaticales (déterminants, prépositions, conjonctions et adverbes de négation, négation d'un groupe nominal,
        conjonctions d'alternative) : classe_grammaticale(Langue, Classe, Cloture), mot_grammatical(Langue, Classe, Forme) en donne
        les formes. Aucune de ces classes n'est déclarée close (Cloture = non_etablie) : les listes sont finies mais pas complètes
        (« non », « guère » manquent), et elles ne servent qu'à retirer un appui, ce qui ne demande aucune clôture. Une clôture
        vérifiée serait une étape ultérieure.
      - les classes ouvertes du lexique (adjectifs d'absence, mots de présence, verbes d'existence, adverbes et verbes de modalité) :
        entree_lexicale(Langue, Classe, Lemme, Valeur, Provenance). Valeur : possible, probable, traditionnel ou ancien pour la
        modalité, oui ailleurs. Provenance : declaration(lecteur_historique) tant qu'aucune ressource n'atteste l'entrée ; une entrée
        sous option a pour provenance la liste [declaration(lecteur_historique), condition(option_surete(Option))] : elle n'agit
        que si l'option est dans OEDIPAMAAS_SURETE (le lecteur l'applique).

    Toutes ces classes retirent un appui : une seule ressource leur suffit (docs/FIGURATION_ET_MENTION.md, § 1), sauf `copule`
    (ci-dessous).

    Les classes de la portée (docs/LEXIQUE_LECTURE.md 1.5 ; docs/PORTEE_NEGATION_MODALITE.md 0.12), lues seulement sous les options
    de sûreté `identites` et `oeuvre_sujet` : copule (comparée au lemme ; la seule classe du module qui sert à un AJOUT, la
    coréférence de I-a, bornée à la construction définie par la portée), focalisation, correction, negation_composee,
    adverbe_de_lieu, partitif (l'objet nié de III, sous `oeuvre_sujet`), auxiliaire_du_temps (un `aux` qui ne rend pas la
    construction modale ; comparé au lemme). Ce sont des classes
    grammaticales, non closes. Comme les autres classes grammaticales, elles n'ont pas de provenance par entrée : leur déclaration
    (classe_grammaticale/3) suffit ; voir la portée, docs/PORTEE_NEGATION_MODALITE.md.

    Chaque entrée a sa langue ; une forme commune aux deux langues a deux entrées, adjacentes. Le lecteur consulte toutes les langues
    (étape A : sortie identique). L'ordre des faits est celui des anciennes listes : ne pas le changer.

    classe_grammaticale(?Langue, ?Classe, ?Cloture)       Cloture : non_etablie
    mot_grammatical(?Langue, ?Classe, ?Forme)             Classe : negation_det, negation_case, negation_cc, negation_adv,
                                                          negation_nominale, alternative_cc, copule, focalisation, correction,
                                                          negation_composee, adverbe_de_lieu, partitif, auxiliaire_du_temps,
                                                          auxiliaire_etre
    entree_lexicale(?Langue, ?Classe, ?Lemme, ?Valeur, ?Provenance)
                                                          Classe : negation_adj, presence, existence, modal_adv, modal_verbe  */
:- module(lecture_lexique, [ classe_grammaticale/3,
                             mot_grammatical/3,
                             entree_lexicale/5
                           ]).
:- encoding(utf8).

% --- Les classes grammaticales ----------------------------------------------------------------------------------------------

classe_grammaticale(fr, negation_det,       non_etablie).
classe_grammaticale(en, negation_det,       non_etablie).
classe_grammaticale(fr, negation_case,      non_etablie).
classe_grammaticale(en, negation_case,      non_etablie).
classe_grammaticale(fr, negation_cc,        non_etablie).
classe_grammaticale(en, negation_cc,        non_etablie).
classe_grammaticale(fr, negation_adv,       non_etablie).
classe_grammaticale(en, negation_adv,       non_etablie).
classe_grammaticale(fr, negation_nominale,  non_etablie).
classe_grammaticale(en, negation_nominale,  non_etablie).
classe_grammaticale(fr, alternative_cc,     non_etablie).
classe_grammaticale(en, alternative_cc,     non_etablie).
classe_grammaticale(fr, copule,             non_etablie).
classe_grammaticale(en, copule,             non_etablie).
classe_grammaticale(fr, focalisation,       non_etablie).
classe_grammaticale(en, focalisation,       non_etablie).
classe_grammaticale(fr, correction,         non_etablie).
classe_grammaticale(en, correction,         non_etablie).
classe_grammaticale(en, negation_composee,  non_etablie).
classe_grammaticale(fr, adverbe_de_lieu,    non_etablie).
classe_grammaticale(en, adverbe_de_lieu,    non_etablie).
classe_grammaticale(fr, partitif,           non_etablie).
classe_grammaticale(fr, auxiliaire_du_temps, non_etablie).
classe_grammaticale(en, auxiliaire_du_temps, non_etablie).
classe_grammaticale(fr, auxiliaire_etre,    non_etablie).

mot_grammatical(en, negation_det, no).
mot_grammatical(en, negation_det, neither).
mot_grammatical(fr, negation_det, aucun).
mot_grammatical(fr, negation_det, aucune).
mot_grammatical(fr, negation_det, nul).
mot_grammatical(fr, negation_det, nulle).

mot_grammatical(fr, negation_case, sans).
mot_grammatical(en, negation_case, without).

mot_grammatical(fr, negation_cc, ni).
mot_grammatical(en, negation_cc, nor).
mot_grammatical(en, negation_cc, neither).

mot_grammatical(fr, negation_adv, pas).
mot_grammatical(en, negation_adv, not).
mot_grammatical(fr, negation_adv, jamais).
mot_grammatical(en, negation_adv, never).
mot_grammatical(fr, negation_adv, point).
mot_grammatical(fr, negation_adv, plus).
mot_grammatical(fr, negation_adv, nullement).

% la négation d'un groupe nominal (« not the body ») ; le lecteur ne la consulte que sous l'option negations
mot_grammatical(en, negation_nominale, not).
mot_grammatical(fr, negation_nominale, pas).

mot_grammatical(fr, alternative_cc, ou).
mot_grammatical(en, alternative_cc, or).

% --- Les classes de la portée (options de sûreté identites et oeuvre_sujet) -------------------------------------------------

% la copule, comparée au lemme : la seule classe qui sert à un ajout (la coréférence de I-a)
mot_grammatical(fr, copule, 'être').
mot_grammatical(en, copule, be).

% les particules de focalisation (« pas seulement », « not only »)
mot_grammatical(fr, focalisation, seulement).
mot_grammatical(fr, focalisation, uniquement).
mot_grammatical(en, focalisation, only).
mot_grammatical(en, focalisation, just).
mot_grammatical(en, focalisation, merely).

% la correction (« n'est pas X mais Y »)
mot_grammatical(fr, correction, mais).
mot_grammatical(en, correction, but).

% « no longer »
mot_grammatical(en, negation_composee, longer).

% les adverbes de lieu : ils n'écartent qu'une lecture d'identité
mot_grammatical(fr, adverbe_de_lieu, 'derrière').
mot_grammatical(fr, adverbe_de_lieu, devant).
mot_grammatical(fr, adverbe_de_lieu, 'près').
mot_grammatical(fr, adverbe_de_lieu, loin).
mot_grammatical(en, adverbe_de_lieu, behind).
mot_grammatical(en, adverbe_de_lieu, beside).
mot_grammatical(en, adverbe_de_lieu, near).
mot_grammatical(en, adverbe_de_lieu, far).

% le partitif de l'objet nié (« ne représente pas de lion »), comparé au lemme
mot_grammatical(fr, partitif, de).
mot_grammatical(fr, partitif, 'd\'').

% l'auxiliaire du temps composé, comparé au lemme
mot_grammatical(fr, auxiliaire_du_temps, avoir).
mot_grammatical(en, auxiliaire_du_temps, have).

% les verbes qui se conjuguent avec être, comparés au lemme : « être » + leur participe passé est un passé composé (l'option de sûreté
% recit_passe, docs/DISCOURS_SUR_L_OEUVRE.md, D1 ; hors de cette liste et des pronominaux, c'est un passif présent)
mot_grammatical(fr, auxiliaire_etre, aller).
mot_grammatical(fr, auxiliaire_etre, arriver).
mot_grammatical(fr, auxiliaire_etre, venir).
mot_grammatical(fr, auxiliaire_etre, revenir).
mot_grammatical(fr, auxiliaire_etre, devenir).
mot_grammatical(fr, auxiliaire_etre, redevenir).
mot_grammatical(fr, auxiliaire_etre, parvenir).
mot_grammatical(fr, auxiliaire_etre, survenir).
mot_grammatical(fr, auxiliaire_etre, intervenir).
mot_grammatical(fr, auxiliaire_etre, advenir).
mot_grammatical(fr, auxiliaire_etre, partir).
mot_grammatical(fr, auxiliaire_etre, repartir).
mot_grammatical(fr, auxiliaire_etre, entrer).
mot_grammatical(fr, auxiliaire_etre, rentrer).
mot_grammatical(fr, auxiliaire_etre, sortir).
mot_grammatical(fr, auxiliaire_etre, ressortir).
mot_grammatical(fr, auxiliaire_etre, monter).
mot_grammatical(fr, auxiliaire_etre, remonter).
mot_grammatical(fr, auxiliaire_etre, descendre).
mot_grammatical(fr, auxiliaire_etre, redescendre).
mot_grammatical(fr, auxiliaire_etre, tomber).
mot_grammatical(fr, auxiliaire_etre, retomber).
mot_grammatical(fr, auxiliaire_etre, 'naître').
mot_grammatical(fr, auxiliaire_etre, 'renaître').
mot_grammatical(fr, auxiliaire_etre, mourir).
mot_grammatical(fr, auxiliaire_etre, 'décéder').
mot_grammatical(fr, auxiliaire_etre, rester).
mot_grammatical(fr, auxiliaire_etre, retourner).
mot_grammatical(fr, auxiliaire_etre, passer).
mot_grammatical(fr, auxiliaire_etre, 'apparaître').
mot_grammatical(fr, auxiliaire_etre, 'échoir').
mot_grammatical(fr, auxiliaire_etre, 'éclore').

% --- Les adjectifs d'absence ------------------------------------------------------------------------------------------------

entree_lexicale(fr, negation_adj, absent, oui, declaration(lecteur_historique)).
entree_lexicale(en, negation_adj, absent, oui, declaration(lecteur_historique)).
entree_lexicale(fr, negation_adj, absente, oui, declaration(lecteur_historique)).
entree_lexicale(en, negation_adj, missing, oui, declaration(lecteur_historique)).
entree_lexicale(fr, negation_adj, invisible, oui, declaration(lecteur_historique)).
entree_lexicale(en, negation_adj, invisible, oui, declaration(lecteur_historique)).
% X3 (option negations) : les autres adjectifs d'absence (« le bras a disparu ») ; pas « gone » (« his lantern gone
% out » : éteinte)
entree_lexicale(fr, negation_adj, disparu, oui, [declaration(lecteur_historique), condition(option_surete(negations))]).
entree_lexicale(fr, negation_adj, disparue, oui, [declaration(lecteur_historique), condition(option_surete(negations))]).
entree_lexicale(fr, negation_adj, manquant, oui, [declaration(lecteur_historique), condition(option_surete(negations))]).
entree_lexicale(fr, negation_adj, manquante, oui, [declaration(lecteur_historique), condition(option_surete(negations))]).

% --- Les verbes et adjectifs de présence : nier la présence nie ce qui est présenté -----------------------------------------

entree_lexicale(fr, presence, visible, oui, declaration(lecteur_historique)).
entree_lexicale(en, presence, visible, oui, declaration(lecteur_historique)).
entree_lexicale(fr, presence, 'présent', oui, declaration(lecteur_historique)).
entree_lexicale(en, presence, present, oui, declaration(lecteur_historique)).
entree_lexicale(fr, presence, 'représenter', oui, declaration(lecteur_historique)).
entree_lexicale(en, presence, represent, oui, declaration(lecteur_historique)).
entree_lexicale(fr, presence, figurer, oui, declaration(lecteur_historique)).
entree_lexicale(fr, presence, montrer, oui, declaration(lecteur_historique)).
entree_lexicale(en, presence, show, oui, declaration(lecteur_historique)).
entree_lexicale(en, presence, depict, oui, declaration(lecteur_historique)).
entree_lexicale(fr, presence, 'apparaître', oui, declaration(lecteur_historique)).
entree_lexicale(en, presence, appear, oui, declaration(lecteur_historique)).
entree_lexicale(fr, presence, voir, oui, declaration(lecteur_historique)).
entree_lexicale(en, presence, see, oui, declaration(lecteur_historique)).
entree_lexicale(fr, presence, 'représenté', oui, declaration(lecteur_historique)).
entree_lexicale(en, presence, depicted, oui, declaration(lecteur_historique)).
entree_lexicale(en, presence, shown, oui, declaration(lecteur_historique)).

% --- Les verbes d'existence : lus à côté de la présence, sans en être (le reste du lecteur ne les compte pas comme présence) ---

entree_lexicale(fr, existence, exister, oui, declaration(lecteur_historique)).
entree_lexicale(en, existence, exist, oui, declaration(lecteur_historique)).

% --- Les adverbes de modalité -----------------------------------------------------------------------------------------------

entree_lexicale(fr, modal_adv, 'peut-être', possible, declaration(lecteur_historique)).
entree_lexicale(en, modal_adv, perhaps, possible, declaration(lecteur_historique)).
entree_lexicale(en, modal_adv, possibly, possible, declaration(lecteur_historique)).
entree_lexicale(en, modal_adv, maybe, possible, declaration(lecteur_historique)).
entree_lexicale(fr, modal_adv, possiblement, possible, declaration(lecteur_historique)).
entree_lexicale(fr, modal_adv, probablement, probable, declaration(lecteur_historique)).
entree_lexicale(en, modal_adv, probably, probable, declaration(lecteur_historique)).
entree_lexicale(en, modal_adv, likely, probable, declaration(lecteur_historique)).
entree_lexicale(fr, modal_adv, vraisemblablement, probable, declaration(lecteur_historique)).
entree_lexicale(fr, modal_adv, apparemment, probable, declaration(lecteur_historique)).
entree_lexicale(en, modal_adv, apparently, probable, declaration(lecteur_historique)).
entree_lexicale(fr, modal_adv, traditionnellement, traditionnel, declaration(lecteur_historique)).
entree_lexicale(en, modal_adv, traditionally, traditionnel, declaration(lecteur_historique)).
entree_lexicale(fr, modal_adv, autrefois, ancien, declaration(lecteur_historique)).
entree_lexicale(en, modal_adv, formerly, ancien, declaration(lecteur_historique)).
entree_lexicale(fr, modal_adv, anciennement, ancien, declaration(lecteur_historique)).
entree_lexicale(fr, modal_adv, jadis, ancien, declaration(lecteur_historique)).
entree_lexicale(en, modal_adv, previously, ancien, declaration(lecteur_historique)).

% --- Les verbes de modalité -------------------------------------------------------------------------------------------------

entree_lexicale(fr, modal_verbe, pouvoir, possible, declaration(lecteur_historique)).
entree_lexicale(en, modal_verbe, may, possible, declaration(lecteur_historique)).
entree_lexicale(en, modal_verbe, might, possible, declaration(lecteur_historique)).
entree_lexicale(en, modal_verbe, could, possible, declaration(lecteur_historique)).
entree_lexicale(en, modal_verbe, can, possible, declaration(lecteur_historique)).
entree_lexicale(fr, modal_verbe, sembler, probable, declaration(lecteur_historique)).
entree_lexicale(en, modal_verbe, seem, probable, declaration(lecteur_historique)).
entree_lexicale(fr, modal_verbe, 'paraître', probable, declaration(lecteur_historique)).
entree_lexicale(fr, modal_verbe, dire, traditionnel, declaration(lecteur_historique)).
entree_lexicale(en, modal_verbe, call, traditionnel, declaration(lecteur_historique)).
