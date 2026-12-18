:- encoding(utf8).
/*  Chantier R, R4a, architecture A (mondes séparés, canal documentaire, désignation déterministe) : esquisse,
    non chargée par le moteur. Les faits d'exemple portent sur le cas de développement sacrifice-isaac-F2.
    Démonstration : LANG=C.UTF-8 swipl -q -g demo -t halt esquisse_A_mondes_documentaire.pl
*/
:- module(esquisse_A, [demo/0]).
:- discontiguous designation/6.

% --- 1. Le monde documentaire (D3, D6) : des déclarations, jamais des faits figurés ---------------------------------
% doc_declaration(Doc, Champ, Forme, Langue, Provenance)
doc_declaration(d1, titre, "Le Sacrifice d'Isaac", fr, prov(entree, champ(titre))).
doc_declaration(d1, sujet, "Le sacrifice d'Isaac (Gn 22, 1-19).", fr, prov(entree, champ(sujet))).

% --- 2. La table de désignation (compilée hors ligne, figée par empreinte) -------------------------------------------
% designation(FormeNormalisee, Langue, Episode, Source, Methode, Statut)
% Forme entière seulement : jamais un nom isolé (« Méduse » ne désigne pas le mythe dans « Le Radeau de la Méduse »).
designation("le sacrifice d'isaac", fr, ic('71C131'),
            source(iconclass, commit('0595358b'), libelle('71C131', fr)), lecture, attestee).
designation("the sacrifice of isaac", en, ic('71C131'),
            source(iconclass, commit('0595358b'), libelle('71C131', en)), lecture, attestee).
designation("binding of isaac", en, ic('71C131'),
            source(wikidata, q('Q5007906'), lastrevid(a_figer)), alignement_automatique(p1256_vers_ombrelle), proposee).

% Les épisodes et leurs parties : hiérarchie documentaire, jamais une subsomption (I11, F-25, LANGAGE_REFERENCE 1.10 :
% « partie » sans règle de transfert).
episode(ic('71C131'), reference('Gn 22')).
partie_de_recit(ic('71C1313'),   ic('71C131'), hierarchie_documentaire(iconclass)).
partie_de_recit(ic('71C13131'),  ic('71C131'), hierarchie_documentaire(iconclass)).
partie_de_recit(ic('71C131311'), ic('71C131'), hierarchie_documentaire(iconclass)).
partie_de_recit(ic('71C1314'),   ic('71C131'), hierarchie_documentaire(iconclass)).

% --- 3. La résolution D3 (déduction dans le monde documentaire) -----------------------------------------------------
% designe_recit(Doc, Episode, Fondement, StatutDoc). Plusieurs épisodes : tous gardés (disjonction, statut `ambigu`).
designe_recit(Doc, E, fondement(Champ, Forme, Src, Meth), Statut) :-
    doc_declaration(Doc, Champ, Forme, L, _),
    normalise(Forme, Fn),
    designation(Fn, L, E, Src, Meth, St),
    statut_doc(St, Meth, Statut).

statut_doc(attestee, lecture, designe).                       % convention attestée par la ressource
statut_doc(proposee, _,       designe_sous_hypothese(connaissance_non_attestee)).

% Normalisation déclarée (minuscules, article initial gardé, parenthèse de référence retirée, point final retiré).
normalise(Forme, Fn) :-
    string_lower(Forme, L0),
    ( sub_string(L0, B, _, _, " (") -> sub_string(L0, 0, B, _, L1) ; L1 = L0 ),
    ( string_concat(L2, ".", L1) -> true ; L2 = L1 ),
    Fn = L2.

% --- 4. Le canal des sujets (sortie_sujet) : jamais lu par le noyau ni par le canal de figure -----------------------
code_sujet(Doc, E, Statut, Fondements) :-
    setof(F-S, designe_recit(Doc, E, F, S), FS),
    pairs_keys_values(FS, Fondements, Ss),
    ( memberchk(designe, Ss) -> Statut = designe ; Ss = [Statut|_] ).

% --- 5. Le monde « lettre » (D1 sur le titre) et la clôture des mentions -------------------------------------------
% Un texte fini et donné : ses mentions sont closes par un postulat de référence déclaré (LANGAGE_REFERENCE 3.13, D5 ;
% guide P1). Le prédicat non_mentionne/2 n'a pas de règle vers le monde figuré (contre-modèle CM9).
postulat_reference(cloture_mentions_texte_fini,
    enonce("les mentions d'un texte fourni en entrée sont exactement ses jetons lus"),
    contre_exemple("« Le titre ne mentionne pas d'ange » ne donne jamais ¬ange dans le monde figuré")).

% --- 6. La comparaison figure/épisode par schéma anonyme ------------------------------------------------------------
% Le schéma anonyme d'une phase est sa requête compilée (chantier A) dont les atomes nom(_, Ks) sont remplacés par des
% variables typées `personne` : c'est une QUESTION posée au monde figuré, jamais une prémisse ajoutée. Il n'est jamais
% rendu comme code de figure (ce serait une requête affaiblie, classe N de la typologie).
anonymise(nom(V, _), type(V, personne)) :- !.
anonymise(T, U) :- compound(T), !, T =.. [F|As], maplist(anonymise, As, Bs), U =.. [F|Bs].
anonymise(T, T).

% comparaison(Doc, Episode, Phase, Resultat) ; Resultat = r(Belnap, Certification, Hypotheses, Preuve), rendu par
% l'appel du noyau sur le graphe figuré de Doc, inchangé (noyau_evaluer/3 est un bouchon ici).
comparaison(Doc, E, Phase, schema_anonyme(Q), R) :-
    code_sujet(Doc, E, _, _),
    partie_de_recit(Phase, E, _),
    requete_compilee(Phase, Q0),
    anonymise(Q0, Q),
    noyau_evaluer(Doc, Q, R).

requete_compilee(ic('71C13131'),
    et([nom(a, ['ABRAHAM']), evenement(e1, lever), role(e1, agent, a), type(m, main), relation(m, de, a),
        evenement(e2, retenir), role(e2, patient, m)])).
noyau_evaluer(_Doc, _Q, r(non_calcule, bouchon, [], aucune)).

demo :-
    forall(code_sujet(d1, E, S, F), format("sortie_sujet : ~w ~w~n  fondements ~w~n", [E, S, F])),
    forall(comparaison(d1, E, P, schema_anonyme(Q), R), format("sortie_cmp : ~w phase ~w~n  question ~w~n  ~w~n", [E, P, Q, R])).
