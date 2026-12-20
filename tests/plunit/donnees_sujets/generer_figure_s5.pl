/*  Génère figure_s5.jsonl : quatre sorties de figure 1.5, écrites à la main d'après docs/INTEGRATION_NOYAU.md (§ 3, « Protocole 1.5 »),
    dont seules les notations importent à S5 (tests/plunit/test_sujets_acceptation.pl) ; chaque ligne est validée par
    protocole:valider_sortie/2 avant l'écriture (un document invalide est signalé sur la sortie d'erreur).
    Usage : swipl generer_figure_s5.pl   (depuis ce dossier ; ne se lance pas dans la CI). Les codes sont des conditionnels du
    gabarit de test_protocole.pl dont seule la notation change ; docA sert les quatre relations, docB l'ambigu et le non résolu,
    docC une figure sans sujets, docE une figure sans code.  */
:- encoding(utf8).
:- use_module(library(json)).
:- prolog_load_context(directory, D), asserta(ici(D)).
:- ici(D), directory_file_path(D, '../../../oedipamaas/socle/protocole', P), use_module(P).
:- ici(D), directory_file_path(D, '../test_protocole.pl', P), consult(P).
:- use_module(library(apply)).

code_avec(N, C) :-
    code_conditionnel_1_1(C0),
    U = _{classe: "exploratoire", appui_lexical: "mot_egal_type", raison: "règle 3 : statut conditionnel, au moins une preuve acceptée", nature: "presentation"},
    S0 = C0.satisfaction, nth0(0, S0.preuves, P0), P1 = P0.put(appui_lexical, "mot_egal_type"),
    S1 = S0.put(preuves, [P1]),
    C1 = C0.put(_{notation: N, usage: U, satisfaction: S1}),
    code_en_1_3(C1, C).

doc15(Id, Notations, Doc) :-
    doc_conforme_1_1(D00), maplist(code_avec, Notations, Cs),
    D0 = D00.put(_{complet_diagnostic: true, interruption_diagnostique: null}),
    get_dict(versions, D0, V0),
    V = V0.put(marqueurs_recit, _{version: 1, empreinte: "sha256:0000000000000000000000000000000000000000000000000000000000000000"}),
    Doc = D0.put(_{protocole: "1.5", document: Id, codes: Cs, versions: V,
                   lecture: _{genre: "description", ancrage: "par_construction", strict: false, marqueurs_sans_portee: 0}}).

main :-
    doc15("docA", ["71C131","71C13","71C1313","71C127","25F23(LION)","71C131(+1)","71C1","11H(JEROME OF PRAGUE)","11H(JEROME)121"], A),
    doc15("docB", ["94C11","73A52"], B),
    doc15("docC", ["71B42"], Cc),
    doc15("docE", [], E),
    forall(member(D, [A,B,Cc,E]), ( valider_sortie(D, Es), ( Es == [] -> true ; format(user_error, "INVALIDE ~w ~p~n", [D.document, Es]) ) )),
    ici(D0), directory_file_path(D0, 'figure_s5.jsonl', Out), open(Out, write, S, [encoding(utf8)]),
    forall(member(D, [A,B,Cc,E]), ( json_write_dict(S, D, [width(0)]), nl(S) )),
    close(S).
:- initialization((main, halt)).
