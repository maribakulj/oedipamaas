:- encoding(utf8).
/*  Tests de spécification de oedipamaas/k/cadres_verbaux.pl, écrits d'après docs/CADRES_VERBAUX.md (§ 2) et la documentation de
    WordNet 3.0 (phrases-types de verb.Framestext) et de VerbNet 3.3 (vn_schema-3.xsd), non d'après la sortie du code.
    Aucun fichier de données n'est lu : les phrases-types citées sont recopiées de la documentation.  */
:- use_module('../../oedipamaas/k/cadres_verbaux').
:- use_module(library(plunit)).

:- begin_tests(schema_wordnet).

test(intransitif) :- schema_du_cadre('Somebody ----s', S, C), S == somebody, C == [].
test(transitif_chose) :- schema_du_cadre('Somebody ----s something', S, C), S == somebody, C == [objet(something)].
test(sujet_chose) :- schema_du_cadre('Something ----s somebody', S, C), S == something, C == [objet(somebody)].
test(ditransitif) :- schema_du_cadre('Somebody ----s somebody something', _, C), C == [objet(somebody), objet(something)].
test(datif) :- schema_du_cadre('Somebody ----s something to somebody', _, C), C == [objet(something), pp(to, somebody)].
test(impersonnel_progressif) :- schema_du_cadre('It is ----ing', S, C), S == it, C == [aspect(progressif)].
test(progressif_pp) :- schema_du_cadre('Something is ----ing PP', S, C), S == something, C == [aspect(progressif), pp(quelconque)].
test(attribut) :- schema_du_cadre('Something ----s something Adjective/Noun', _, C), C == [objet(something), attribut([adjectif, nom])].
test(partie_du_corps) :- schema_du_cadre('Somebody''s (body part) ----s', S, C), S == partie_du_corps(somebody), C == [].
test(infinitive_to) :- schema_du_cadre('Somebody ----s somebody to INFINITIVE', _, C), C == [objet(somebody), infinitive(to)].
test(infinitive_nue) :- schema_du_cadre('Somebody ----s somebody INFINITIVE', _, C), C == [objet(somebody), infinitive(nue)].
test(completive) :- schema_du_cadre('It ----s that CLAUSE', S, C), S == it, C == [completive(that)].
test(whether) :- schema_du_cadre('Somebody ----s whether INFINITIVE', _, C), C == [infinitive(whether)].
test(into_ving) :- schema_du_cadre('Somebody ----s somebody into V-ing something', _, C), C == [objet(somebody), pp(into, gerondif(objet(something)))].
test(gerondif) :- schema_du_cadre('Somebody ----s VERB-ing', _, C), C == [gerondif].
% un mot inconnu de la grammaire : erreur, jamais une lecture partielle
test(inconnu, [throws(error(domain_error(cadre_wordnet_lisible, _), _))]) :- schema_du_cadre('Somebody ----s maybe', _, _).

:- end_tests(schema_wordnet).

:- begin_tests(liaison_verbnet).

test(transitif) :-
    liaison_du_cadre([element('NP', [value='Agent'], []), element('VERB', [], []), element('NP', [value='Theme'], [])], L),
    L == [f(sujet, role('Agent', et([]))), verbe, f(objet, role('Theme', et([])))].
test(ditransitif_et_pp) :-
    liaison_du_cadre([element('NP', [value='Agent'], []), element('VERB', [], []), element('NP', [value='Recipient'], []),
                      element('NP', [value='Theme'], []), element('PREP', [value=for], []), element('NP', [value='Beneficiary'], [])], L),
    L == [f(sujet, role('Agent', et([]))), verbe, f(objet, role('Recipient', et([]))), f(objet2, role('Theme', et([]))),
          f(pp(preps([for])), role('Beneficiary', et([])))].
% intransitif à thème : la donnée des inaccusatifs (PRINCIPES_INTERPRETATION § 4.1)
test(intransitif_theme) :-
    liaison_du_cadre([element('NP', [value='Theme'], []), element('VERB', [], [])], L), L == [f(sujet, role('Theme', et([]))), verbe].
% restrictions syntaxiques d'un NP : une proposition, non un objet nominal
test(np_proposition) :-
    liaison_du_cadre([element('NP', [value='Experiencer'], []), element('VERB', [], []),
                      element('NP', [value='Stimulus'], [element('SYNRESTRS', [], [element('SYNRESTR', ['Value'=(+), type=that_comp], [])])])], L),
    L = [_, verbe, f(objet, role('Stimulus', et([r(+, that_comp)])))].

test(prep_liste) :-
    liaison_du_cadre([element('NP', [value='Agent'], []), element('VERB', [], []), element('PREP', [value='about | of'], []),
                      element('NP', [value='Topic'], [])], L),
    L == [f(sujet, role('Agent', et([]))), verbe, f(pp(preps([about, of])), role('Topic', et([])))].
test(prep_espaces_optionnelle_composee) :-
    liaison_du_cadre([element('PREP', [value='?to towards out_of'], []), element('NP', [value='Goal'], [])], L),
    L == [f(pp(preps([optionnelle(to), towards, 'out of'])), role('Goal', et([])))].
test(prep_classe) :-
    liaison_du_cadre([element('PREP', [], [element('SELRESTRS', [], [element('SELRESTR', ['Value'='+', type=loc], [])])]),
                      element('NP', [value='Location'], [])], L),
    L == [f(pp(classe(et([r(+, loc)]))), role('Location', et([])))].
test(prep_quelconque) :-
    liaison_du_cadre([element('PREP', [], []), element('NP', [value='Location'], [])], L), L == [f(pp(quelconque), role('Location', et([])))].
test(apres_lex) :-
    liaison_du_cadre([element('NP', [value='Theme'], []), element('VERB', [], []), element('LEX', [value=be], []),
                      element('NP', [value='Attribute'], [])], L),
    L == [f(sujet, role('Theme', et([]))), verbe, f(apres_lex(be), role('Attribute', et([])))].
:- end_tests(liaison_verbnet).

:- begin_tests(restrictions_et_cles).

test(conjonction) :-
    restrictions(element('SELRESTRS', [], [element('SELRESTR', ['Value'=(+), type=animate], [])]), R), R == et([r(+, animate)]).
test(disjonction) :-
    restrictions(element('SELRESTRS', [logic=or], [element('SELRESTR', ['Value'=(+), type=animate], []),
                                                  element('SELRESTR', ['Value'=(+), type=organization], [])]), R),
    R == ou([r(+, animate), r(+, organization)]).
test(vide) :- restrictions(element('SELRESTRS', [], []), R), R == et([]).
test(cles) :- cles_wn("admire%2:37:00 ?favor%2:41:01", C), C == [cle('admire%2:37:00::', certaine), cle('favor%2:41:01::', incertaine)].
test(aucune_cle) :- cles_wn("", C), C == [].

test(cle_lemme_souligne) :- cle_lemme('Engage_in', K), K == 'engage in'.
test(cle_lemme_espaces) :- cle_lemme("engage  in ", K), K == 'engage in'.
test(cle_lemme_identique_des_deux_cotes) :- cle_lemme(engage_in, A), cle_lemme('engage in', B), A == B.
:- end_tests(restrictions_et_cles).
