:- encoding(utf8).
/*  Campagne A, lot A2 : l'export JSON des instances (SPEC_CAMPAGNE_A.md, § 4.3). Le format est décrit dans
    tests/plunit/donnees_campagne_a/FORMAT_EXPORT.md.

        ksa_export_instance(+Instance, -Json)      Json : un objet JSON (obj/1, voir json_ecrire/2)
        ksa_ecrire_instances(+Fichier, +Instances) un objet par ligne (JSONL), clés dans un ordre fixe, caractères non ASCII échappés
                                                   (\uXXXX) : le fichier est identique d'une machine à l'autre
        ksa_lire_instances(+Fichier, -Objets)      relit le fichier (library(json))
        ksa_instance_de_json(+Objet, -Instance)    reconstruit l'instance à partir de l'objet relu (aller-retour)
        ksa_aller_retour(+Instance, -Problemes)    écrit, relit, reconstruit, et compare : [] si l'instance est retrouvée à l'identique
                                                   (marques, graphe, requête, langues, mode, options) ET si la vue relue est celle que
                                                   ksa_k:ksa_vue/4 recalcule

    Aucun repli silencieux : un élément de graphe, un opérateur de requête, un fait ou une provenance que l'export ne sait pas
    écrire lève une erreur nommée (existence_error / domain_error), il n'est jamais omis.  */
:- module(ksa_export, [ ksa_export_instance/2, ksa_ecrire_instances/2, ksa_lire_instances/2, ksa_instance_de_json/2,
                        ksa_aller_retour/2, json_ecrire/2, ksa_format_export/1, ksa_sha256_fichier/2 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(json)).
:- use_module(library(sha)).
:- use_module(library(readutil)).
:- use_module(ksa_k).

ksa_format_export('KSA-export-1').

% =====================================================================================================================
% Le JSON : écriture (compacte, ordre des clés fixé par le programme)
%   obj([Cle-Valeur, …]) | [V, …] | String | Entier | true | false | null
% =====================================================================================================================

json_ecrire(S, V) :- ecrire_valeur(S, V).

ecrire_valeur(S, obj(Ps)) :- !, write(S, '{'), ecrire_paires(S, Ps), write(S, '}').
ecrire_valeur(S, L) :- is_list(L), !, write(S, '['), ecrire_liste(S, L), write(S, ']').
ecrire_valeur(S, V) :- string(V), !, ecrire_chaine(S, V).
ecrire_valeur(S, V) :- integer(V), !, write(S, V).
ecrire_valeur(S, V) :- memberchk(V, [true, false, null]), !, write(S, V).
ecrire_valeur(_, V) :- domain_error(valeur_json, V).
ecrire_paires(_, []).
ecrire_paires(S, [K-V|T]) :-
    atom_string(K, KS), ecrire_chaine(S, KS), write(S, ':'), ecrire_valeur(S, V),
    ( T == [] -> true ; write(S, ','), ecrire_paires(S, T) ).
ecrire_liste(_, []).
ecrire_liste(S, [V|T]) :- ecrire_valeur(S, V), ( T == [] -> true ; write(S, ','), ecrire_liste(S, T) ).
ecrire_chaine(S, Str) :-
    string_codes(Str, Cs), write(S, '"'), forall(member(C, Cs), ecrire_code(S, C)), write(S, '"').
ecrire_code(S, 0'") :- !, write(S, '\\"').
ecrire_code(S, 0'\\) :- !, write(S, '\\\\').
ecrire_code(S, 10) :- !, write(S, '\\n').
ecrire_code(S, 13) :- !, write(S, '\\r').
ecrire_code(S, 9) :- !, write(S, '\\t').
ecrire_code(S, C) :- C >= 32, C < 127, !, char_code(Ch, C), put_char(S, Ch).
ecrire_code(S, C) :- C > 0xFFFF, !,
    C1 is C - 0x10000, Hi is 0xD800 + (C1 >> 10), Lo is 0xDC00 + (C1 /\ 0x3FF),
    format(S, "\\u~|~`0t~16r~4+\\u~|~`0t~16r~4+", [Hi, Lo]).
ecrire_code(S, C) :- format(S, "\\u~|~`0t~16r~4+", [C]).

% =====================================================================================================================
% Les atomes, les faits, les fondements
% =====================================================================================================================

s(A, S) :- ( atomic(A) -> atom_string(A, S) ; domain_error(atomique, A) ).
args_json(As, Js) :- maplist(s, As, Js).

fait_json(designe(L, C, I), obj([type-"designe", args-Js])) :- !, args_json([L, C, I], Js).
fait_json(alias(A, B), obj([type-"alias", args-Js])) :- !, args_json([A, B], Js).
fait_json(distincts(A, B, S), obj([type-"distincts", args-Js])) :- !, args_json([A, B, S], Js).
fait_json(exhaustif(designe(L, C)), obj([type-"exhaustif", args-Js])) :- !, args_json([L, C], Js).
fait_json(sens(L, Cat, Mot, N), obj([type-"sens", args-Js])) :- !, args_json([L, Cat, Mot, N], Js).
fait_json(exhaustif(sens(L, Cat, Mot)), obj([type-"exhaustif_sens", args-Js])) :- !, args_json([L, Cat, Mot], Js).
fait_json(sous(A, B), obj([type-"sous", args-Js])) :- !, args_json([A, B], Js).
fait_json(inclus(A, B), obj([type-"inclus", args-Js])) :- !, args_json([A, B], Js).
fait_json(F, _) :- domain_error(fait_de_k_exportable, F).

fait_de_json(Obj, F) :-
    get_dict(type, Obj, T), get_dict(args, Obj, As0), maplist([S, A]>>atom_string(A, S), As0, As),
    (   T == "designe", As = [L, C, I] -> F = designe(L, C, I)
    ;   T == "alias", As = [A, B] -> F = alias(A, B)
    ;   T == "distincts", As = [A, B, S] -> F = distincts(A, B, S)
    ;   T == "exhaustif", As = [L, C] -> F = exhaustif(designe(L, C))
    ;   T == "sens", As = [L, Cat, Mot, N] -> F = sens(L, Cat, Mot, N)
    ;   T == "exhaustif_sens", As = [L, Cat, Mot] -> F = exhaustif(sens(L, Cat, Mot))
    ;   T == "sous", As = [A, B] -> F = sous(A, B)
    ;   T == "inclus", As = [A, B] -> F = inclus(A, B)
    ;   domain_error(type_de_fait_exportable, T) ).

% les faits de la vue d'O2 (les quatre types d'individus) ; les autres vont dans la vue lexicale
fait_d_individus(designe(_, _, _)). fait_d_individus(alias(_, _)). fait_d_individus(distincts(_, _, _)). fait_d_individus(exhaustif(designe(_, _))).

% une provenance (ksa_prov/2 : prov(Source, relecteur(R), Ref) ; ksa_prov_conteste/2 : prov(Source, relecteur(R), Ref, [j(Ref, N), …]))
prov_json(prov(Src, relecteur(R), Ref), obj([source-S, relecteur-RS, ref-RefS])) :- !, s(Src, S), s(R, RS), s(Ref, RefS).
prov_json(prov(Src, relecteur(R), Ref, Js), obj([source-S, relecteur-RS, ref-RefS, jugements-JJs])) :- !,
    s(Src, S), s(R, RS), s(Ref, RefS),
    maplist([j(Rj, N), obj([ref-Rjs, n-N])]>>( s(Rj, Rjs), integer(N) ), Js, JJs).
prov_json(P, _) :- domain_error(provenance_exportable, P).

prov_de_json(O, P) :-
    get_dict(source, O, S), get_dict(relecteur, O, R), get_dict(ref, O, Ref),
    atom_string(Sa, S), atom_string(Ra, R), atom_string(Refa, Ref),
    (   get_dict(jugements, O, Js0)
    ->  maplist([Jo, j(Rj, N)]>>( get_dict(ref, Jo, Rs), atom_string(Rj, Rs), get_dict(n, Jo, N) ), Js0, Js),
        P = prov(Sa, relecteur(Ra), Refa, Js)
    ;   P = prov(Sa, relecteur(Ra), Refa) ).

fondement_json(attestee(P), obj([genre-"attestee", prov-PJ])) :- !, prov_json(P, PJ).
fondement_json(postulat(I, P), obj([genre-"postulat", id-IS, prov-PJ])) :- !, s(I, IS), prov_json(P, PJ).
fondement_json(hypothese(Nat, P, conditions(L, Per)), obj([genre-"hypothese", nature-NS, prov-PJ, conditions-obj([langue-LS, perimetre-PerS])])) :- !,
    s(Nat, NS), prov_json(P, PJ), s(L, LS), s(Per, PerS).
fondement_json(Fo, _) :- domain_error(fondement_exportable, Fo).

% une marque -> objet (fait, marque, ref, id éventuel, fondement dérivé)
marque_json(Opts, M0, J) :-
    ksa_marque_normale(M0, M), marque_json_(Opts, M, J).
marque_json_(Opts, M, obj(Ps)) :-
    M \= sans_fondement(_), M \= multi_fondement(_, _), M \= conflit_declare(_, _, _), !,
    ksa_marque_fait(M, F), fait_json(F, FJ), ksa_fondement_de_marque(Opts, M, Fo), fondement_json(Fo, FoJ),
    functor(M, Nom, _), s(Nom, NomS),
    (   M = post(Id, _, Ref) -> s(Id, IdS), s(Ref, RefS), Ps = [marque-NomS, fait-FJ, ref-RefS, id-IdS, fondement-FoJ]
    ;   arg(2, M, Ref), s(Ref, RefS), Ps = [marque-NomS, fait-FJ, ref-RefS, fondement-FoJ] ).
marque_json_(_, sans_fondement(F), obj([marque-"sans_fondement", fait-FJ, fondement-null])) :- !, fait_json(F, FJ).
marque_json_(Opts, multi_fondement(F, Ms), obj([marque-"multi_fondement", fait-FJ, marques-MJs, fondements-FoJs])) :- !,
    fait_json(F, FJ),
    maplist(marque_json(Opts), Ms, MJs),
    maplist(fondement_de_marque_json(Opts), Ms, FoJs).
marque_json_(_, conflit_declare(U, V, T), obj([marque-"conflit_declare", u-US, v-VS, type-TS])) :- !, s(U, US), s(V, VS), s(T, TS).
fondement_de_marque_json(Opts, M0, Fo) :-
    ksa_marque_normale(M0, M1), ksa_fondement_de_marque(Opts, M1, Fo0), fondement_json(Fo0, Fo).

fondement_de_json(O, Fo) :-
    get_dict(genre, O, G),
    (   G == "attestee" -> get_dict(prov, O, P), prov_de_json(P, Pv), Fo = attestee(Pv)
    ;   G == "postulat" -> get_dict(prov, O, P), prov_de_json(P, Pv), ga(O, id, Id), Fo = postulat(Id, Pv)
    ;   G == "hypothese" -> get_dict(prov, O, P), prov_de_json(P, Pv), ga(O, nature, N), get_dict(conditions, O, C),
        ga(C, langue, L), ga(C, perimetre, Per), Fo = hypothese(N, Pv, conditions(L, Per))
    ;   domain_error(genre_de_fondement, G) ).

% la vue relue : [v(Fait, Fondement)] (individus, puis lexique)
vue_de_json(O, Vue) :-
    append(O.vue, O.vue_lexicale, Elts),
    maplist([E, v(F, Fo)]>>( fait_de_json(E, F), get_dict(fondement, E, FoJ), ( FoJ == null -> Fo = aucun ; fondement_de_json(FoJ, Fo) ) ), Elts, Vue).

% une marque décodée
marque_de_json(O, M) :-
    get_dict(marque, O, N),
    (   memberchk(N, ["att", "prop", "cont", "post"])
    ->  get_dict(fait, O, FO), fait_de_json(FO, F), get_dict(ref, O, RS), atom_string(Ref, RS),
        (   N == "att" -> M = att(F, Ref)
        ;   N == "prop" -> M = prop(F, Ref)
        ;   N == "cont" -> M = cont(F, Ref)
        ;   get_dict(id, O, IS), atom_string(Id, IS), M = post(Id, F, Ref) )
    ;   N == "sans_fondement" -> get_dict(fait, O, FO), fait_de_json(FO, F), M = sans_fondement(F)
    ;   N == "multi_fondement" -> get_dict(fait, O, FO), fait_de_json(FO, F), get_dict(marques, O, Ms0),
        maplist(marque_de_json, Ms0, Ms), M = multi_fondement(F, Ms)
    ;   N == "conflit_declare" -> get_dict(u, O, U0), get_dict(v, O, V0), get_dict(type, O, T0),
        atom_string(U, U0), atom_string(V, V0), atom_string(T, T0), M = conflit_declare(U, V, T)
    ;   domain_error(marque_exportable, N) ).

% la vue : un élément par fondement (ksa_k:ksa_vue/4), séparée en individus et en lexique
vue_json(Opts, Mode, Marques, Individus, Lexique) :-
    ksa_k:ksa_vue(Mode, Marques, Opts, Vue),
    findall(J, ( member(v(F, Fo), Vue), fait_d_individus(F), vue_elt(F, Fo, J) ), Individus),
    findall(J, ( member(v(F, Fo), Vue), \+ fait_d_individus(F), vue_elt(F, Fo, J) ), Lexique).
vue_elt(F, aucun, obj([type-T, args-As, fondement-null])) :- !, fait_json(F, obj([type-T, args-As])).
vue_elt(F, Fo, obj([type-T, args-As, fondement-FoJ])) :- fait_json(F, obj([type-T, args-As])), fondement_json(Fo, FoJ).

% =====================================================================================================================
% Le graphe, la requête, les clés
% =====================================================================================================================

graphe_json(G, Js) :-
    findall(N-E, member(enon(N, E), G), Enons), findall(N-M, member(mod(N, M), G), Mods),
    maplist(element_json(Enons, Mods), G, Js).
element_json(_, _, entite(Id, Type, P), obj([t-"entite", id-IdS, type-TS, porteur-PS])) :- !, s(Id, IdS), s(Type, TS), s(P, PS).
element_json(Enons, Mods, nom(Id, E, Nom, P),
             obj([t-"nom", id-IdS, entite-ES, nom-NS, porteur-PS, enonciateur-En, conteste-Ct])) :- !,
    s(Id, IdS), s(E, ES), s(Nom, NS), s(P, PS),
    (   memberchk(Id-Q, Enons) -> s(Q, En) ; En = null ),
    (   memberchk(Id-M, Mods), M \== affirme -> Ct = true ; Ct = false ).
element_json(_, _, neg(A), obj([t-"neg", cible-S])) :- !, s(A, S).
element_json(_, _, distinct(A, B), obj([t-"distinct", a-AS, b-BS])) :- !, s(A, AS), s(B, BS).
element_json(_, _, mod(A, M), obj([t-"mod", cible-AS, valeur-MS])) :- !, s(A, AS), s(M, MS).
element_json(_, _, por(A, P), obj([t-"por", cible-AS, valeur-PS])) :- !, s(A, AS), s(P, PS).
element_json(_, _, enon(A, Q), obj([t-"enon", cible-AS, valeur-QS])) :- !, s(A, AS), s(Q, QS).
element_json(_, _, X, _) :- domain_error(element_de_graphe_exportable, X).

element_de_json(O, X) :-
    get_dict(t, O, T), at(O, X0, T),
    X = X0.
at(O, entite(Id, Type, P), "entite") :- !, ga(O, id, Id), ga(O, type, Type), ga(O, porteur, P).
at(O, nom(Id, E, Nom, P), "nom") :- !, ga(O, id, Id), ga(O, entite, E), ga(O, nom, Nom), ga(O, porteur, P).
at(O, neg(A), "neg") :- !, ga(O, cible, A).
at(O, distinct(A, B), "distinct") :- !, ga(O, a, A), ga(O, b, B).
at(O, mod(A, M), "mod") :- !, ga(O, cible, A), ga(O, valeur, M).
at(O, por(A, P), "por") :- !, ga(O, cible, A), ga(O, valeur, P).
at(O, enon(A, Q), "enon") :- !, ga(O, cible, A), ga(O, valeur, Q).
at(_, _, T) :- domain_error(type_d_element_de_graphe, T).
ga(O, K, A) :- get_dict(K, O, S), atom_string(A, S).

variable_json(v(X), S) :- !, s(X, S).
variable_json(V, _) :- domain_error(variable_de_requete, V).

formule_json(nom(V, Ks), obj([op-"nom", x-XS, cles-Cs])) :- !, variable_json(V, XS), args_json(Ks, Cs).
formule_json(type(V, T), obj([op-"type", x-XS, type-TS])) :- !, variable_json(V, XS), s(T, TS).
formule_json(distincts(V, W), obj([op-"distincts", x-XS, y-YS])) :- !, variable_json(V, XS), variable_json(W, YS).
formule_json(meme(V, W), obj([op-"meme", x-XS, y-YS])) :- !, variable_json(V, XS), variable_json(W, YS).
formule_json(et(Fs), obj([op-"et", args-Js])) :- !, maplist(formule_json, Fs, Js).
formule_json(ou(Fs), obj([op-"ou", args-Js])) :- !, maplist(formule_json, Fs, Js).
formule_json(F, _) :- domain_error(formule_de_requete_exportable, F).

formule_de_json(O, F) :-
    get_dict(op, O, Op),
    (   Op == "nom" -> ga(O, x, X), get_dict(cles, O, Cs0), maplist([S, A]>>atom_string(A, S), Cs0, Cs), F = nom(v(X), Cs)
    ;   Op == "type" -> ga(O, x, X), ga(O, type, T), F = type(v(X), T)
    ;   Op == "distincts" -> ga(O, x, X), ga(O, y, Y), F = distincts(v(X), v(Y))
    ;   Op == "meme" -> ga(O, x, X), ga(O, y, Y), F = meme(v(X), v(Y))
    ;   Op == "et" -> get_dict(args, O, As), maplist(formule_de_json, As, Fs), F = et(Fs)
    ;   Op == "ou" -> get_dict(args, O, As), maplist(formule_de_json, As, Fs), F = ou(Fs)
    ;   domain_error(operateur_de_requete, Op) ).

% cle_de_nom de chaque forme de nom du graphe et de la requête, calculée par le K (ksa_k:ksa_cle_de_nom/2 = cle_noyau:cle_de_nom/2)
cles_json(G, requete(_, F), obj(Ps)) :-
    findall(N, member(nom(_, _, N, _), G), Ns1),
    findall(K, ( sous_nom(F, Ks), member(K, Ks) ), Ns2),
    append(Ns1, Ns2, Ns0), sort(Ns0, Ns),
    findall(NS-CS, ( member(N, Ns), ksa_k:ksa_cle_de_nom(N, C), s(N, NS), s(C, CS) ), Ps0),
    sort(1, @<, Ps0, Ps1), Ps = Ps1.
sous_nom(nom(_, Ks), Ks) :- !.
sous_nom(et(Fs), Ks) :- !, member(F, Fs), sous_nom(F, Ks).
sous_nom(ou(Fs), Ks) :- !, member(F, Fs), sous_nom(F, Ks).

% =====================================================================================================================
% L'instance
% =====================================================================================================================

ksa_export_instance(I, Json) :-
    ksa_format_export(Fmt), atom_string(Fmt, FmtS),
    get_dict(marques, I, Marques), get_dict(mode, I, Mode), get_dict(graphe, I, Graphe), get_dict(requete, I, Requete),
    options_de_prov(I, Opts),
    maplist(marque_json(Opts), Marques, Faits),
    vue_json(Opts, Mode, Marques, Vue, VueLex),
    graphe_json(Graphe, GJ),
    Requete = requete(QId, F), formule_json(F, FJ),
    cles_json(Graphe, Requete, Cles),
    findall(U-V-T, member(conflit_declare(U, V, T), Marques), Ds),
    maplist([U-V-T, obj([u-US, v-VS, type-TS])]>>( s(U, US), s(V, VS), s(T, TS) ), Ds, DsJ),
    get_dict(source, I, Source), source_json(Source, SJ),
    get_dict(k, I, K), get_dict(graphe_nom, I, GN), get_dict(requete_nom, I, RN),
    nullable(K, KJ), nullable(GN, GNJ), nullable(RN, RNJ),
    get_dict(inc, I, Inc), ( Inc == none -> IncJ = null ; s(Inc, IncJ) ),
    get_dict(id, I, Id), get_dict(cas, I, Cas), get_dict(famille, I, Fam), get_dict(lt, I, LT), get_dict(lq, I, LQ),
    get_dict(politique, I, Pol),
    s(Id, IdS), s(Cas, CasS), s(Fam, FamS), s(Mode, ModeS), s(LT, LTS), s(LQ, LQS), s(Pol, PolS), s(QId, QIdS),
    get_dict(erreur_prevue, I, EPv), ( EPv == true -> EP = true ; EP = false ),
    get_dict(meta, I, Meta), meta_json(Meta, MJ),
    ( Fam == f8i -> JeuS = "KSA-4" ; JeuS = "KSA-3" ),
    Json = obj([format-FmtS, jeu-JeuS, instance-IdS, id-CasS, source-SJ, famille-FamS, k-KJ, graphe_nom-GNJ, requete_nom-RNJ,
                mode-ModeS, 'LT'-LTS, 'LQ'-LQS, politique-PolS, inc-IncJ, erreur_prevue-EP,
                faits-Faits, vue-Vue, vue_lexicale-VueLex, cles-Cles, graphe-GJ, requete_id-QIdS, requete-FJ,
                conflits_declares-DsJ, meta-MJ]).

% les cas de ksa_cas.pl : la provenance est celle du fichier (ksa_prov/2, ksa_prov_conteste/2) ; les cas générés : celle de ksa_k.pl
options_de_prov(I, Opts) :-
    get_dict(source, I, Src),
    (   Src == ksa1 -> Opts = [prov(ksa_cas:ksa_prov), prov_conteste(ksa_cas:ksa_prov_conteste)]
    ;   Opts = [] ).

nullable(null, null) :- !.
nullable(A, S) :- s(A, S).
source_json(ksa1, obj([genre-"ksa1"])) :- !.
source_json(genere(G, I), obj([genre-"genere", graine-G, indice-I])) :- !.
source_json(S, _) :- domain_error(source_d_instance, S).

% la méta : liste de termes variante(V), conflits_declares(_) (déjà exporté à part), … : écrite en texte canonique (~k) pour être relue telle quelle
meta_json(Meta, Texte) :-
    findall(T, ( member(M, Meta), M \= conflits_declares(_), format(string(T), "~k", [M]) ), Texte).

ksa_ecrire_instances(Fichier, Insts) :-
    setup_call_cleanup(open(Fichier, write, S, [encoding(utf8)]),
                       forall(member(I, Insts), ( ksa_export_instance(I, J), json_ecrire(S, J), nl(S) )),
                       close(S)).

ksa_lire_instances(Fichier, Objets) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_lignes(S, Objets), close(S)).
lire_lignes(S, Os) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> Os = []
    ;   L == "" -> lire_lignes(S, Os)
    ;   open_string(L, Si), json_read_dict(Si, O), close(Si), Os = [O|T], lire_lignes(S, T) ).

ksa_sha256_fichier(Fichier, Hex) :-
    setup_call_cleanup(open(Fichier, read, S, [type(binary)]), ( read_stream_to_codes(S, Cs), sha_hash(Cs, H, [algorithm(sha256)]) ), close(S)),
    hash_atom(H, Hex).

% l'instance reconstruite d'un objet relu
ksa_instance_de_json(O, I) :-
    maplist(marque_de_json, O.faits, Marques),
    maplist(element_de_json, O.graphe, Graphe),
    formule_de_json(O.requete, F), atom_string(QId, O.requete_id), Requete = requete(QId, F),
    get_dict(source, O, SO), get_dict(genre, SO, G),
    (   G == "ksa1" -> Source = ksa1
    ;   G == "genere" -> get_dict(graine, SO, Gr), get_dict(indice, SO, Ix), Source = genere(Gr, Ix)
    ;   domain_error(source_d_instance, G) ),
    atom_string(Id, O.instance), atom_string(Cas, O.id), atom_string(Fam, O.famille), atom_string(Mode, O.mode),
    get_dict('LT', O, LT0), get_dict('LQ', O, LQ0), atom_string(LT, LT0), atom_string(LQ, LQ0), atom_string(Pol, O.politique),
    de_nullable(O.k, K), de_nullable(O.graphe_nom, GN), de_nullable(O.requete_nom, RN),
    (   O.inc == null -> Inc = none ; atom_string(Inc, O.inc) ),
    ( O.erreur_prevue == true -> EP = true ; EP = false ),
    maplist([T, M]>>term_string(M, T), O.meta, Meta0),
    findall(U-V-T2, member(conflit_declare(U, V, T2), Marques), Ds),
    I = inst{ id: Id, cas: Cas, source: Source, famille: Fam, k: K, graphe_nom: GN, requete_nom: RN, mode: Mode, lt: LT, lq: LQ,
              marques: Marques, graphe: Graphe, requete: Requete, politique: Pol, inc: Inc, erreur_prevue: EP,
              meta: [conflits_declares(Ds)|Meta0] }.
de_nullable(null, null) :- !.
de_nullable(S, A) :- atom_string(A, S).

% ksa_aller_retour(+Instance, -Problemes)
ksa_aller_retour(I, Problemes) :-
    tmp_file(ksa_ar, Tmp),
    setup_call_cleanup(true, aller_retour_(I, Tmp, Problemes), ( exists_file(Tmp) -> delete_file(Tmp) ; true )).
aller_retour_(I, Tmp, Problemes) :-
    ksa_ecrire_instances(Tmp, [I]),
    ksa_lire_instances(Tmp, [O]),
    ksa_instance_de_json(O, I2),
    ksa_export_instance(I2, J2), ksa_export_instance(I, J1),
    with_output_to(string(T1), json_ecrire(current_output, J1)), with_output_to(string(T2), json_ecrire(current_output, J2)),
    findall(P, ( member(C, [marques, graphe, requete, mode, lt, lq, politique, inc, id, cas, source, famille, erreur_prevue]),
                 get_dict(C, I, V1), get_dict(C, I2, V2), V1 \== V2, P = champ_different(C, V1, V2) ), P1),
    ( T1 == T2 -> P2 = [] ; P2 = [reecriture_differente] ),
    % la vue relue (individus + lexique, avec ses fondements décodés) est celle que ksa_k recalcule d'après les marques d'origine
    get_dict(marques, I, Marques), get_dict(mode, I, Mode),
    vue_de_json(O, VueRelue), options_de_prov(I, Opts), ksa_k:ksa_vue(Mode, Marques, Opts, Vue),
    msort(VueRelue, A), msort(Vue, B),
    ( A == B -> P3 = [] ; P3 = [vue_differente] ),
    % chaque fondement écrit avec une marque est celui que ksa_k lui donne
    findall(marque_fondement_different(M), ( member(M, Marques), marque_et_fondement(Opts, M, Bad), Bad == oui ), P4),
    append([P1, P2, P3, P4], Problemes).
marque_et_fondement(_, conflit_declare(_, _, _), non) :- !.
marque_et_fondement(Opts, M0, Bad) :-
    ksa_marque_normale(M0, M),
    (   ( M = sans_fondement(_) ; M = multi_fondement(_, _) ) -> Bad = non
    ;   ksa_fondement_de_marque(Opts, M, Fo),
        marque_json(Opts, M, obj(Ps)), memberchk(fondement-FoJ, Ps),
        with_output_to(string(T), json_ecrire(current_output, FoJ)), open_string(T, Si), json_read_dict(Si, D), close(Si),
        fondement_de_json(D, Fo2), ( Fo2 == Fo -> Bad = non ; Bad = oui ) ).
