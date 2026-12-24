:- encoding(utf8).
/*  Une petite base synthétique pour les tests de l'adaptateur et de la ressource de l'étape 2 (docs/ETAPE2_SENS_LIBELLES.md,
    § 4, § 4.6, § 6.2) : des notations, des analyses de libellés, un WordNet et un WOLF écrits à la main, dans les modules que
    l'adaptateur suppose chargés (iconclass, libelles_lus, definitions_index, wordnet, ressources). Aucune donnée réelle : seules
    les sortes de la table réelle sont reprises, avec leurs identifiants. Ce fichier n'est pas un fichier de tests.

    Les familles (X = 9x) : X un ancêtre, XA l'en-tête, « XA(...) » le gabarit, « XA(CLE) » la clé :
      91  ancêtre neutre, en-tête « birds », clé CRANE, avec les libellés français
      92  un ancêtre porte « changing » (verbe qui a un sens verb.change, pas le premier) : suspension
      93  un ancêtre porte « sitting » (aucun sens verb.change) : témoin de la 92
      94  en-tête « birds and trees » : coordination, abstention
      95  en-tête « birds or trees » : têtes disjonctives
      96  en-tête « birds or blorps » : une tête sans sens (inventaire ouvert)
      97  en-tête « figures » (animal, plante), sœurs LION (animal seul) et LAUREL (plante, artefact)
      961 comme la 97, avec LAUREL seul ; 962 comme la 97, avec ZORG (sans sens) au lieu de LION
      98  en-tête « figures », sœurs LION (animal seul) et ROSE (plante seule) : contradiction si les sortes excluaient

    Options d'installer_base/1, pour les cas du rectificatif § 4.7 (toutes additives, sans effet par défaut) :
      sens_en(Synset, Mot, Lexfile, Sorte), wolf_fr(Synset, Mot), verbe(Synset, Mot, Lexfile, Rang)   des sens de plus
      seules(Familles)                    les seules familles installées
      famille_gen(F, MotEntete, Cles)     une famille de plus : en-tête d'un mot, clés Cle-Mot
      francais(F)                         les libellés français de la famille F (comme ceux de la 91 : « oiseaux : grue »)
      cle_fr(F, Cle, Mot)                 le mot français d'une clé, à la place de « grue »
      entete_fr(F, Mot)                   le mot français de l'en-tête de la famille F, à la place de « oiseaux »
      ancetre_fr(F, Jetons)               un libellé français de l'ancêtre de la famille F
      libelle_enfant(N, Langue, Texte, Jetons)   le libellé de la clé N, à la place de « <en-tête> : clé » (recopie non stricte)
      partie_sup(N, Langue, Rang, Texte, Jetons) une partie de plus (« ~ ») au libellé de la clé N
      parentheses(N, Langue, Contenu)     une parenthèse « (Contenu) » au libellé de la clé N, marque facultatif
      libelle_exact(N, Langue, Libelle, Parties)   le libellé de N et ses parties, à la place de ceux construits (pour un en-tête à
                                          parties ou à parenthèses, recopié par sa clé) ; Parties = [p(Rang, Origine, Net,
                                          Jetons, Marques)]
      libelle_second(N, Langue, Libelle, Parties)   un AUTRE libellé de N dans la même langue (25G3(ORANGE-TREE) en a deux), en plus
                                          du premier : un fait libelle/3 de plus et ses parties, rangées à partir de 1 comme dans
                                          libelles_lus
      adj(Synset, Mot)                    un sens d'adjectif de plus */
:- module(aide_typage_base,
          [ installer_base/1,        % +Options : sans_francais, permute(Graine), renomme(Ancien-Nouveau), sans_famille(F), sans_cle(F-CLE)
            lire_config_defaut/1, config_sans_cloture/1, calculer/2, calculer/3 ]).
:- use_module(library(lists)).
% la morphologie indexe WordNet à son chargement : les prédicats doivent exister avant
:- dynamic wordnet:s/6, wordnet:exc/3.
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(option)).
:- use_module(library(readutil)).
:- use_module('aide_typage').
:- use_module('../../oedipamaas/k/sortes', []).
:- use_module('../../oedipamaas/typage/adaptateur_iconclass', []).
:- use_module('../../oedipamaas/socle/morphologie', []).

:- prolog_load_context(directory, D), assertz(ici(D)).
ici_config(F) :- ici(D), atomic_list_concat([D, '/../../oedipamaas/typage/config_defaut.pl'], F).

% ---- les synsets synthétiques : s(Synset, Mot, Lexfile, SorteParente)
sens_en(110000001, bird, 'noun.animal', animal).
sens_en(110000010, crane, 'noun.animal', animal).
sens_en(110000011, crane, 'noun.plant', plante).
sens_en(110000012, crane, 'noun.artifact', artefact).
sens_en(110000013, crane, 'noun.food', nourriture).
sens_en(110000014, crane, 'noun.person', personne).
sens_en(110000020, tree, 'noun.plant', plante).
sens_en(110000030, figure, 'noun.animal', animal).
sens_en(110000031, figure, 'noun.plant', plante).
sens_en(110000040, lion, 'noun.animal', animal).
sens_en(110000050, laurel, 'noun.plant', plante).
sens_en(110000051, laurel, 'noun.artifact', artefact).
sens_en(110000060, rose, 'noun.plant', plante).
sens_en(110000070, god, 'noun.person', personne).
sens_en(110000080, nature, 'noun.object', objet_naturel).
sens_en(110000099, derrick, 'noun.artifact', artefact).
verbe(200000001, change, 'verb.stative', 1).
verbe(200000002, change, 'verb.change', 2).
verbe(200000003, sit, 'verb.contact', 1).

wolf_fr(110000001, oiseau).
wolf_fr(110000010, grue).
wolf_fr(110000099, grue).
wolf_fr(110000020, arbre).

un_sens_en(Opts, S, W, L, Sorte) :- ( sens_en(S, W, L, Sorte) ; member(sens_en(S, W, L, Sorte), Opts) ).
un_wolf(Opts, S, W) :- ( wolf_fr(S, W) ; member(wolf_fr(S, W), Opts) ).
un_verbe(Opts, S, W, L, Num) :- ( verbe(S, W, L, Num) ; member(verbe(S, W, L, Num), Opts) ).

% ---- les libellés : forme(Notation, Langue, Jetons) ; un jeton est w(Forme, Lemme, Categorie, Relation)
libelle_essai('9', en, [w(nature, nature, 'NOUN', root)]).
famille(F) :- member(F, ['91','92','93','94','95','96','97','961','962','98']).

ancetre_en('92', [w(gods, god, 'NOUN', nsubj), w(changing, change, 'VERB', root)]) :- !.
ancetre_en('93', [w(gods, god, 'NOUN', nsubj), w(sitting, sit, 'VERB', root)]) :- !.
ancetre_en(_, [w(nature, nature, 'NOUN', root)]).

entete_en('94', [w(birds, bird, 'NOUN', root), w(and, and, 'CCONJ', cc), w(trees, tree, 'NOUN', conj)], [[bird], [tree]]) :- !.
entete_en('95', [w(birds, bird, 'NOUN', root), w(or, or, 'CCONJ', cc), w(trees, tree, 'NOUN', conj)], [[bird], [tree]]) :- !.
entete_en('96', [w(birds, bird, 'NOUN', root), w(or, or, 'CCONJ', cc), w(blorps, blorp, 'NOUN', conj)], [[bird], [blorp]]) :- !.
entete_en(F, [w(figures, figure, 'NOUN', root)], [[figure]]) :- memberchk(F, ['97', '961', '962', '98']), !.
entete_en(_, [w(birds, bird, 'NOUN', root)], [[bird]]).

cles('97', ['LION'-lion, 'LAUREL'-laurel]) :- !.
cles('961', ['LAUREL'-laurel]) :- !.
cles('962', ['ZORG'-zorg, 'LAUREL'-laurel]) :- !.
cles('98', ['LION'-lion, 'ROSE'-rose]) :- !.
cles(_, ['CRANE'-crane]).

entete_fr('91', [w(oiseaux, oiseau, 'NOUN', root)], [[oiseau]]).
cle_fr('91', 'CRANE', grue).

% ---- la construction des faits

installer_base(Opts) :- once(installer_base_(Opts)).
installer_base_(Opts) :-
    vider,
    abolish_all_tables,
    charger_wordnet(Opts),
    findall(F, ( ( famille(F) ; member(famille_gen(F, _, _), Opts) ),
                 \+ memberchk(sans_famille(F), Opts),
                 ( memberchk(seules(Seules), Opts) -> memberchk(F, Seules) ; true ) ), Fs0),
    ( memberchk(permute(G), Opts) -> set_random(seed(G)), random_permutation(Fs0, Fs) ; Fs = Fs0 ),
    findall(Fait, fait_iconclass(Fs, Opts, Fait), Faits00),
    exclude(remplace(Opts), Faits00, Faits01),
    findall(Fait, ( fait_exact(Opts, Fait) ; fait_second(Opts, Fait) ), Exacts),
    append(Faits01, Exacts, Faits0),
    ( memberchk(permute(_), Opts) -> random_permutation(Faits0, Faits) ; Faits = Faits0 ),
    maplist([M:T]>>assertz(M:T), Faits),
    % l'index de la morphologie, reconstruit sur ce WordNet (comme oedipamaas:charger_morphologie)
    retractall(morphologie:forme_connue(_, _)), retractall(morphologie:forme_synset(_, _, _)),
    morphologie:indexer.

vider :-
    forall(member(M:N/A, [ wordnet:s/6, wordnet:hyp/2, wordnet:ins/2, wordnet:lexfile/2, wordnet:exc/3, wordnet:der/4, wordnet:per/4,
                           wordnet:mm/2, wordnet:ms/2, wordnet:mp/2, wordnet:sim/2, ressources:wolf/2, ressources:morphosem/5,
                           iconclass:n/1, iconclass:enfant/3, iconclass:libelle/3, iconclass:famille_cle/2, iconclass:suffixe_cle/3,
                           iconclass:mot_cle/3, iconclass:renvoi/2, iconclass:equivalent/2, iconclass:libelle_hors_arbre/3,
                           iconclass:libelle_cle/4, iconclass:mot_cle_cle/4, iconclass:renvoi_mot/4,
                           libelles_lus:partie/7, libelles_lus:type/2, libelles_lus:aspect/3,
                           definitions_index:definition/3, definitions_index:statut/4, definitions_index:sens/5 ]),
           ( dynamic(M:N/A), functor(T, N, A), retractall(M:T) )).

table_termes(Ts) :-
    k_sortes:fichier_table_wordnet(F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire(S, Ts), close(S)).
lire(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|R], lire(S, R) ).

sorte_id(Ts, N, C) :- member(sorte(N, C), Ts).

% les quinze sortes, un concept commun par paire rejetée (INV-S1 et le chargement de la table réelle l'exigent), puis les sens
charger_wordnet(Opts) :-
    table_termes(Ts),
    findall(wordnet:F, fait_wordnet(Opts, Ts, F), L0),
    ( memberchk(permute(G), Opts) -> set_random(seed(G)), random_permutation(L0, L) ; L = L0 ),
    maplist([M:T]>>assertz(M:T), L),
    findall(ressources:wolf(S, W), un_wolf(Opts, S, W), R0),
    ( memberchk(permute(_), Opts) -> random_permutation(R0, R) ; R = R0 ),
    maplist([M:T]>>assertz(M:T), R).

fait_wordnet(_, Ts, s(C, 1, W, n, 1, 0)) :- sorte_id(Ts, N, C), atom_concat(sorte_, N, W).
fait_wordnet(_, Ts, lexfile(C, L)) :- sorte_id(Ts, N, C), ( member(lexfile_sorte(L, N), Ts) -> true ; L = 'noun.object' ).
fait_wordnet(_, Ts, F) :-
    findall(A-B, member(paire_rejetee(A, B, _), Ts), Rej),
    nth1(J, Rej, A-B), X is 190000000 + J, sorte_id(Ts, A, CA), sorte_id(Ts, B, CB),
    atom_number(N, J), atom_concat(commun_, N, W),
    member(F, [s(X, 1, W, n, 1, 0), hyp(X, CA), hyp(X, CB), lexfile(X, 'noun.Tops')]).
fait_wordnet(Opts, Ts, F) :-
    un_sens_en(Opts, S, W, L, Sorte), sorte_id(Ts, Sorte, C),
    findall(S0, ( un_sens_en(Opts, S0, W, _, _), S0 =< S ), Ss), length(Ss, Num),
    member(F, [s(S, 1, W, n, Num, 0), hyp(S, C), lexfile(S, L)]).
fait_wordnet(Opts, _, F) :-
    member(adj(S, W), Opts), member(F, [s(S, 1, W, a, 1, 0), lexfile(S, 'adj.all')]).
fait_wordnet(Opts, _, F) :-
    un_verbe(Opts, S, W, L, Num), member(F, [s(S, 1, W, v, Num, 0), lexfile(S, L)]).

remplace(Opts, iconclass:libelle(N, L, _)) :- memberchk(libelle_exact(N, L, _, _), Opts).
remplace(Opts, libelles_lus:partie(N, L, _, _, _, _, _)) :- memberchk(libelle_exact(N, L, _, _), Opts).
fait_exact(Opts, iconclass:libelle(N, L, T)) :- member(libelle_exact(N, L, T, _), Opts).
fait_exact(Opts, libelles_lus:partie(N, L, R, O, Net, Ms, Ph)) :-
    member(libelle_exact(N, L, _, Parties), Opts), member(p(R, O, Net, Jetons, Ms), Parties),
    partie_de(N, L, Net, Jetons, libelles_lus:partie(_, _, _, _, _, _, Ph)).

fait_second(Opts, iconclass:libelle(N, L, T)) :- member(libelle_second(N, L, T, _), Opts).
fait_second(Opts, libelles_lus:partie(N, L, R, O, Net, Ms, Ph)) :-
    member(libelle_second(N, L, _, Parties), Opts), member(p(R, O, Net, Jetons, Ms), Parties),
    partie_de(N, L, Net, Jetons, libelles_lus:partie(_, _, _, _, _, _, Ph)).

% les faits d'une famille ; renomme(Ancien-Nouveau) remplace le préfixe des notations de la famille
notation(Opts, F, Suffixe, N) :-
    ( memberchk(renomme(F-G), Opts) -> true ; G = F ),
    atom_concat(G, Suffixe, N).

fait_iconclass(Fs, _, iconclass:n('9')) :- Fs \== [].
fait_iconclass(Fs, _, iconclass:libelle('9', en, nature)) :- Fs \== [].
fait_iconclass(Fs, _, libelles_lus:type('9', classe)) :- Fs \== [].
fait_iconclass(Fs, _, F) :- Fs \== [], partie_de('9', en, nature, [w(nature, nature, 'NOUN', root)], F).
% en français, le lemme d'un libellé n'est gardé que s'il est attesté comme forme dans les libellés français : un libellé qui
% porte la forme « oiseau »
fait_iconclass(Fs, Opts, F) :-
    Fs \== [], \+ memberchk(sans_francais, Opts),
    ( F = iconclass:libelle('9', fr, oiseau) ; partie_de('9', fr, oiseau, [w(oiseau, oiseau, 'NOUN', root)], F) ).
fait_iconclass(Fs, Opts, Fait) :-
    member(F, Fs),
    fait_famille(F, Opts, Fait).

fait_famille(F, Opts, Fait) :-
    notation(Opts, F, '', Anc), notation(Opts, F, 'A', P), notation(Opts, F, 'A(...)', G),
    ancetre_en(F, TA), texte(TA, LA),
    ( memberchk(famille_gen(F, ME, Cles), Opts)
    ->  TE = [w(ME, ME, 'NOUN', root)], Tetes = [[ME]]
    ;   entete_en(F, TE, Tetes), cles(F, Cles) ),
    texte(TE, LE),
    format(atom(LG), "~w (with NAME)", [LE]),
    (   member(Fait, [ iconclass:n(Anc), iconclass:enfant('9', Anc, 0), iconclass:libelle(Anc, en, LA), libelles_lus:type(Anc, scene),
                       iconclass:n(P), iconclass:enfant(Anc, P, 0), iconclass:libelle(P, en, LE), libelles_lus:type(P, classe),
                       iconclass:n(G), iconclass:enfant(P, G, 0), iconclass:libelle(G, en, LG), libelles_lus:type(G, classe) ])
    ;   partie_de(Anc, en, LA, TA, Fait)
    ;   partie_de(P, en, LE, TE, Fait)
    ;   partie_de(G, en, LE, TE, Fait0), Fait0 = libelles_lus:partie(G, en, 1, propre, LE, _, Ph),
        Fait = libelles_lus:partie(G, en, 1, propre, LE, [gabarit], Ph)
    ;   definition_de(P, en, Tetes, Fait)
    ;   nth1(Rang, Cles, Cle-Mot), \+ memberchk(sans_cle(F-Cle), Opts), suffixe_cle_de(Cle, Suf), notation(Opts, F, Suf, N),
        atomic_list_concat([LE, ': ', Mot], LN0),
        append(TE, [w(':', ':', 'PUNCT', punct), w(Mot, Mot, 'NOUN', appos)], TN0),
        libelle_de_cle(Opts, N, en, LN0, TN0, LN, Net, TN, Marques),
        (   member(Fait, [ iconclass:n(N), iconclass:enfant(G, N, Rang), iconclass:libelle(N, en, LN), libelles_lus:type(N, classe) ])
        ;   partie_propre(N, en, Net, TN, Marques, Fait)
        ;   parties_sup(Opts, N, en, Fait)
        ;   definition_de(N, en, [[Mot]], Fait) )
    ;   \+ memberchk(sans_francais, Opts), francais(F, Opts, Fait)
    ;   \+ memberchk(sans_francais, Opts), memberchk(ancetre_fr(F, TAF), Opts), texte(TAF, LAF),
        ( Fait = iconclass:libelle(Anc, fr, LAF) ; partie_de(Anc, fr, LAF, TAF, Fait) ) ).

% le libellé d'une clé : remplacé (libelle_enfant), augmenté de parties (« ~ ») ou d'une parenthèse ; LN : le libellé entier,
% Net : la partie propre sans parenthèse
libelle_de_cle(Opts, N, L, LN0, TN0, LN, Net, TN, Marques) :-
    ( memberchk(libelle_enfant(N, L, Net, TN), Opts) -> true ; Net = LN0, TN = TN0 ),
    ( memberchk(parentheses(N, L, Contenu), Opts)
    ->  format(atom(Avec), "~w (~w)", [Net, Contenu]), atom_string(Contenu, CS), Marques = [facultatif(CS)]
    ;   Avec = Net, Marques = [] ),
    findall(T, member(partie_sup(N, L, _, T, _), Opts), Sups),
    atomic_list_concat([Avec|Sups], ' ~ ', LN).

partie_propre(N, L, Net, Jetons, Marques, libelles_lus:partie(N, L, 1, propre, Net, Marques, Ph)) :-
    partie_de(N, L, Net, Jetons, libelles_lus:partie(_, _, _, _, _, _, Ph)).

parties_sup(Opts, N, L, libelles_lus:partie(N, L, R, gabarit, T, [], Ph)) :-
    member(partie_sup(N, L, R, T, Jetons), Opts),
    partie_de(N, L, T, Jetons, libelles_lus:partie(_, _, _, _, _, _, Ph)).

suffixe_cle_de(Cle, Suf) :- atomic_list_concat(['A(', Cle, ')'], Suf).

entete_fr_de(Opts, F, TE, Tetes) :-
    ( memberchk(entete_fr(F, M), Opts) -> TE = [w(M, M, 'NOUN', root)], Tetes = [[M]]
    ; entete_fr(F, TE, Tetes) -> true
    ; memberchk(francais(F), Opts), entete_fr('91', TE, Tetes) ).

cle_fr_de(Opts, F, Cle, Mot) :-
    ( memberchk(cle_fr(F, Cle, Mot), Opts) -> true
    ; cle_fr(F, Cle, Mot) -> true
    ; memberchk(francais(F), Opts), cle_fr('91', Cle, Mot) ).

francais(F, Opts, Fait) :-
    entete_fr_de(Opts, F, TE, Tetes), texte(TE, LE),
    notation(Opts, F, 'A', P),
    (   member(Fait, [ iconclass:libelle(P, fr, LE) ])
    ;   partie_de(P, fr, LE, TE, Fait)
    ;   definition_de(P, fr, Tetes, Fait)
    ;   cle_fr_de(Opts, F, Cle, Mot), suffixe_cle_de(Cle, Suf), notation(Opts, F, Suf, N),
        atomic_list_concat([LE, ' : ', Mot], LN0),
        append(TE, [w(':', ':', 'PUNCT', punct), w(Mot, Mot, 'NOUN', appos)], TN0),
        libelle_de_cle(Opts, N, fr, LN0, TN0, LN, Net, TN, Marques),
        (   Fait = iconclass:libelle(N, fr, LN)
        ;   partie_propre(N, fr, Net, TN, Marques, Fait)
        ;   parties_sup(Opts, N, fr, Fait)
        ;   definition_de(N, fr, [[Mot]], Fait) ) ).

definition_de(N, L, Tetes, definitions_index:definition(N, L, def(classe, [un_de(Alt)], [], [], []))) :-
    maplist([T, A]>>maplist([M, mot(M)]>>true, T, A), Tetes, Alt).

% le libellé : les formes jointes par une espace, la ponctuation collée au mot précédent en anglais
texte(Jetons, T) :- maplist([w(F, _, _, _), F]>>true, Jetons, Fs), atomic_list_concat(Fs, ' ', T).

partie_de(N, L, Texte, Jetons, libelles_lus:partie(N, L, 1, propre, Texte, [], [phrase(Mots)])) :-
    once(nth1(Racine, Jetons, w(_, _, _, root))),
    mots(Jetons, 1, 0, Racine, Mots).
% les traits de l'analyseur (nombre, forme verbale), dont le lemme de l'atome dépend
traits(F, Le, 'NOUN', ['Number'=N]) :- !, ( F == Le -> N = 'Sing' ; N = 'Plur' ).
traits(_, _, 'VERB', ['VerbForm'='Ger']) :- !.
traits(_, _, _, []).

mots([], _, _, _, []).
mots([w(F, Le, C, Rel)|R], I, Debut, Racine, [mot(I, F, Le, C, Traits, Tete, Rel, Debut, Fin)|M]) :-
    traits(F, Le, C, Traits),
    atom_length(F, Lg), Fin is Debut + Lg,
    ( Rel == root -> Tete = 0 ; Tete = Racine ),
    I1 is I + 1, D1 is Fin + 1,
    mots(R, I1, D1, Racine, M).

% ---- le calcul

lire_config_defaut(C) :- once(( ici_config(F), typage_adaptateur_iconclass:lire_config(F, C) )).

% la configuration par défaut sans sa clôture d'inventaire
config_sans_cloture(C) :- once(config_sans_cloture_(C)).
config_sans_cloture_(C) :-
    ici_config(F), dossier_temporaire(D), directory_file_path(D, 'config.pl', G),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire(S, Ts), close(S)),
    exclude([cloture(_, _, _)]>>true, Ts, Ts2),
    ecrire_fichier(G, Ts2),
    typage_adaptateur_iconclass:lire_config(G, C).

calculer(C, R) :- calculer(C, R, _).
calculer(C, R, Stats) :- once(calculer_(C, R, Stats)).
calculer_(C, R, Stats) :-
    k_sortes:charger_table_wordnet([fondement_paire(C.paires)]),
    typage_adaptateur_iconclass:calculer_typage(C, [iconclass-h1, wordnet-h2, k-h3, sortes-h4, definitions_index-h5, code-h6], R, Stats).
