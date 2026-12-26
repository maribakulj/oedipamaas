/*  La ressource lexicale de la négation et de la modalité (docs/LEXIQUE_LECTURE.md 1.0, § 3, étape A).

    Les mots que le lecteur (socle/interpretation.pl) consulte pour nier, modaliser et lire une alternative : ce sont ceux que ses listes
    portaient, ni plus ni moins, dans le même ordre. Des faits seulement : aucune règle de lecture ici.

    Deux sortes de classes (§ 2) :
      - les classes fermées de la grammaire (déterminants, prépositions, conjonctions et adverbes de négation, conjonctions
        d'alternative) : classe_close(Langue, Classe, Justification) déclare la classe close pour la langue, mot_grammatical(Langue,
        Classe, Forme) en donne les formes. La justification `inventaire(ud, Langue)` est déclarée : la liste est celle du lecteur
        historique ; elle n'a pas été vérifiée forme par forme contre un corpus ou une documentation UD (classe révisable).
      - les classes ouvertes du lexique (adjectifs d'absence, mots de présence, adverbes et verbes de modalité) :
        entree_lexicale(Langue, Classe, Lemme, Valeur, Provenance). Valeur : possible, probable, traditionnel ou ancien pour la
        modalité, oui ailleurs. Provenance : declaration(lecteur_historique) tant qu'aucune ressource n'atteste l'entrée ; une entrée
        sous option a pour provenance la liste [declaration(lecteur_historique), condition(option_surete(Option))] : elle n'agit
        que si l'option est dans OEDIPAMAAS_SURETE (le lecteur l'applique).

    Toutes ces classes retirent un appui : une seule ressource leur suffit (docs/FIGURATION_ET_MENTION.md, § 1).

    Chaque entrée a sa langue ; une forme commune aux deux langues a deux entrées, adjacentes. Le lecteur consulte toutes les langues
    (étape A : sortie identique). L'ordre des faits est celui des anciennes listes : ne pas le changer.

    classe_close(?Langue, ?Classe, ?Justification)
    mot_grammatical(?Langue, ?Classe, ?Forme)             Classe : negation_det, negation_case, negation_cc, negation_adv,
                                                          alternative_cc
    entree_lexicale(?Langue, ?Classe, ?Lemme, ?Valeur, ?Provenance)
                                                          Classe : negation_adj, presence, modal_adv, modal_verbe  */
:- module(lecture_lexique, [ classe_close/3,
                             mot_grammatical/3,
                             entree_lexicale/5
                           ]).
:- encoding(utf8).

% --- Les classes fermées de la grammaire ------------------------------------------------------------------------------------

classe_close(fr, negation_det,   inventaire(ud, fr)).
classe_close(en, negation_det,   inventaire(ud, en)).
classe_close(fr, negation_case,  inventaire(ud, fr)).
classe_close(en, negation_case,  inventaire(ud, en)).
classe_close(fr, negation_cc,    inventaire(ud, fr)).
classe_close(en, negation_cc,    inventaire(ud, en)).
classe_close(fr, negation_adv,   inventaire(ud, fr)).
classe_close(en, negation_adv,   inventaire(ud, en)).
classe_close(fr, alternative_cc, inventaire(ud, fr)).
classe_close(en, alternative_cc, inventaire(ud, en)).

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

mot_grammatical(fr, alternative_cc, ou).
mot_grammatical(en, alternative_cc, or).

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
entree_lexicale(fr, presence, present, oui, declaration(lecteur_historique)).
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
