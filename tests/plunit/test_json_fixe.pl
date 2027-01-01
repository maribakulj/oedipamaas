/*  L'écriture JSON à mise en forme fixée (socle/json_fixe.pl) et le contrôle d'option (socle/option_fermee.pl) : indépendants de la
    version de SWI-Prolog. Les textes attendus sont ceux qu'écrit json_write_dict/3 de SWI-Prolog 11.0.3, la version des références.  */
:- use_module(library(plunit)).
:- use_module('../../oedipamaas/socle/json_fixe').
:- use_module('../../oedipamaas/socle/option_fermee').

ecrit(D, Largeur, S) :- with_output_to(string(S), json_fixe_ecrire(current_output, D, [width(Largeur)])).

cas(0, _{}, "{}").
cas(0, [], "[]").
cas(0, _{a: [], b: _{}, c: [1, [2, _{d: "é\"\n"}]], d: null, e: true, f: false, g: 1.5, h: abc},
    "{\"a\": [],\"b\": {},\"c\": [1,  [2,  {\"d\":\"é\\\"\\n\"} ] ],\"d\":null,\"e\":true,\"f\":false,\"g\":1.5,\"h\":\"abc\"}").
cas(80, _{pertes: []}, "{\"pertes\": []}").
cas(80, _{comptes: _{fr: _{parties: 746, reemployees: 0, textes_analyses: 746}}, produit: "libelles_lus.pl",
          liste: ["un texte assez long pour forcer la mise en colonne", "un second texte assez long aussi"]},
    "{\n  \"comptes\": {\"fr\": {\"parties\":746,\"reemployees\":0,\"textes_analyses\":746}},\n  \"liste\": [\n    \"un texte assez long pour forcer la mise en colonne\",\n    \"un second texte assez long aussi\"\n  ],\n  \"produit\":\"libelles_lus.pl\"\n}").

:- begin_tests(json_fixe).

test(mise_en_forme, [forall(cas(L, D, Attendu)), true(S == Attendu)]) :- ecrit(D, L, S).
test(cas_presents, [true(N == 5)]) :- aggregate_all(count, cas(_, _, _), N).
test(espace_apres_du_texte, [true(S == "x  {}")]) :-
    with_output_to(string(S), ( write('x '), json_fixe_ecrire(current_output, _{}, [width(0)]) )).
test(option_inconnue, [throws(error(domain_error(option_de_json_fixe, step(4)), _))]) :- ecrit_avec([step(4)]).
test(terme_non_json, [throws(error(type_error(json_term, f(x)), _))]) :- ecrit(_{a: f(x)}, 0, _).
test(valeur_non_instanciee, [throws(error(instantiation_error, _))]) :- ecrit([_], 0, _).

ecrit_avec(Options) :- with_output_to(string(_), json_fixe_ecrire(current_output, _{}, Options)).

:- end_tests(json_fixe).

:- begin_tests(option_fermee).

test(admise, [true]) :- parmi([a, b], b).
test(refusee, [throws(error(type_error(oneof([a, b]), c), _))]) :- parmi([a, b], c).
test(non_instanciee, [throws(error(instantiation_error, _))]) :- parmi([a, b], _).

:- end_tests(option_fermee).
