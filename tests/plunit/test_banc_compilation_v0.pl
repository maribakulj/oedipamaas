:- encoding(utf8).
/*  Tests de la vague 0 du banc de compilation : strates, partition, tirage de développement.

    Source des attendus : /home/user/donnees/etudes/compilation_A_1412/banc/SPEC_V0.md (§ 3 : table des strates ;
    § 4 : partition ; § 5 : tirage ; § 7 : isolation) et docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md (§ 6.3, raisons
    propres et raisons de voisinage). Écrits sans lire le code des modules ; les attendus ne viennent d'aucune sortie.
    Aucune donnée réelle : des libellés, des lectures et une hiérarchie jouets, posés en `assertz` puis retirés.

    Modules testés (chemin relatif depuis tests/plunit) :
        outils/banc_compilation/strates.pl, partition.pl, tirage_dev.pl.

    ---- Hypothèses d'interface, toutes isolées dans la section « ADAPTATION » ci-dessous ----
      A1. strates:strates_libelle(+N, +L, -Strates, -StrateTirage) rend des étiquettes de strate de la forme S<n>
          (atome ou chaîne, casse indifférente : « S12 », « s12 ») ; S0 pour le résiduel. `numero_strate/2` les lit.
      A2. Quotas : le terme quotas(20, 10, 30) (compilee, non compilee, F11). Forme supposée, à ajuster.
      A3. Echantillon : un terme quelconque qui contient les termes unite/6 tirés (liste de unite(...), de
          tire(unite(...), Quota), etc.). `echantillon_unites/2` en extrait l'ensemble sans supposer l'enveloppe.
          Les tests ne lisent jamais l'étiquette de quota (strate / F11) : ils comptent des unités distinctes.
      A4. La partition lit la hiérarchie dans strates:parent/2 et dans iconclass:enfant(Parent, Enfant, Rang) (le
          module iconclass n'est pas chargé : les faits sont posés dynamiquement). Le groupe de fratrie est une valeur
          opaque, sauf dans le test de formule exacte (section « partition_formule ») qui suppose que le groupe d'une
          fratrie est le parent (atome, ou terme à un argument qui le porte) : `groupe_atome/2`.
      A5. Test de formule exacte du tirage (« tirage_formule ») : le tri se fait sur sha256 de l'atome
          Graine-Notation-Langue (lecture de h(graine_tirage, notation-langue) du § 5, avec h du § 4).

    ---- Cas que la table du § 3 laisse ambigus, donc NON testés ----
      - « courtesan, hetaera » : la table le laisse à S1 sans WordNet, mais sans « and » ni UPOS qui le distingue.
      - S1/S2 : « and/or » est testé seulement en S2 (la tokenisation de « and/or » n'est pas fixée).
      - S3 : deux noms propres repérés par les seules majuscules (hors début de libellé) : « hors début » rend le
        premier terme invisible ; non testé. Non testé non plus : S3 sur un verbe coordonné.
      - S5 / S18 : « David beheads Goliath » est S18 (exemple de la table) mais le critère de S5 (VERB avec deux
        participants) s'y applique aussi ; on ne teste pas S5 sur ce libellé, ni son absence.
      - S6 : « with » entre deux noms qui ne sont pas des personnes (« house with a garden ») : la liste des noms de
        personne n'est pas fixée.
      - S8 : « nom sans déterminant » (« Christ and apostles ») : « sans déterminant » vise-t-il le nom d'action ou tout
        nom ? Non testé ; seuls les noms en -tion/-ion et en -ité sont testés, avec un nom propre coordonné.
      - S10 : tokenisation de « 3:1 » (un seul NUM ici) ; la présence de S16 sur « Genesis 3:1 » n'est pas testée.
      - S11 : « un segment réduit à sa tête après une coordination de syntagmes prépositionnels » : testé sur
        l'exemple de la table seulement.
      - S13 : noms à espaces ou à « & » (« 11H(JOHN & PAUL) ») ; les parenthèses en minuscules.
      - S14 : « contexte : » compte-t-il aussi en S14 ? non testé. S14 sur un « : » dans « context: kings » idem.
      - S16 : « one », « un » (hors de la liste « two … twelve ») ; « thirteen » ; un NUM de trois chiffres.
      - S19 : « 61B2(…) » : le suffixe porte-t-il un aspect ? Seul l'exemple 11H(JEROME)3 de la table est testé.
      - S20 : la casse de la comparaison du nom (« PETER » en notation, « Peter » dans le libellé) est un choix
        d'implémentation (§ 3, dernier alinéa) : testé avec « Peter », un échec ici serait à décider.
      - S21 : les parenthèses de la notation (11H(PETER)5) ne comptent pas ; non testé.
      - S0 : la table ne donne pas d'exemple. On teste un libellé réduit à un adjectif (« naked »), sans nom, sans
        verbe, sans coordination : aucune strate de S1 à S18 ne peut s'y appliquer ; un échec serait à décider.
      - Famille : le format de la valeur (entier, atome, terme) ; les divisions 72, 91, 99 et les notations « 7 » et « 9 »
        elles-mêmes ne sont pas testées (la spec ne dit pas où la division 7 générique commence).
    ------------------------------------------------------------------------------------------------------------ */

:- use_module('../../outils/banc_compilation/strates', []).
:- use_module('../../outils/banc_compilation/partition', []).
:- use_module('../../outils/banc_compilation/tirage_dev', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).
:- use_module(library(random)).
:- use_module(library(readutil)).
:- use_module(library(crypto)).
:- encoding(utf8).

:- dynamic strates:libelle_brut/3, strates:lecture/3, strates:parent/2, strates:mots_cles/3,
           iconclass:enfant/3.
:- multifile strates:libelle_brut/3, strates:lecture/3, strates:parent/2, strates:mots_cles/3.

:- discontiguous cas/4, cas/5.
:- dynamic dir_tests/1.
:- prolog_load_context(directory, D), assertz(dir_tests(D)).

/* ============================ ADAPTATION (hypothèses A1 à A5) ============================ */

% A1 : une étiquette de strate (atome, chaîne, ou entier) devient son numéro ; S0 -> 0. Toute autre forme lève une
% erreur (pas de repli silencieux).
numero_strate(S, N) :- integer(S), !, N = S.
numero_strate(S, N) :-
    ( atom(S) ; string(S) ), !,
    string_upper(S, U),
    ( string_concat("S", Chiffres, U), number_string(N, Chiffres), integer(N)
    -> true
    ;  throw(error(domain_error(etiquette_de_strate, S), _)) ).
numero_strate(S, _) :- throw(error(type_error(etiquette_de_strate, S), _)).

% A1 : l'étiquette que les tests posent dans les unités du tirage (le tirage la traite comme valeur opaque).
atome_strate(N, A) :- atom_concat('S', N, A).

% A2 : la forme des quotas (compilee, non compilee par cellule, F11 par langue).
quotas_spec(quotas(20, 10, 30)).

% A3 : les unités tirées, sans doublon, d'un échantillon d'enveloppe inconnue.
echantillon_unites(Ech, Unites) :-
    findall(U, ( sub_term(U, Ech), compound(U), U = unite(_, _, _, _, _, _) ), L0),
    sort(L0, Unites).

% A4 : le parent comme atome, pour la formule exacte.
groupe_atome(G, A) :- atomic(G), !, A = G.
groupe_atome(G, A) :- compound(G), G =.. [_, X], atomic(X), !, A = X.

/* ================================ outils communs ================================ */

graine_env(Defaut, Graine) :-
    (   getenv('BANC_V0_GRAINE', A), atom_number(A, G0), integer(G0) -> Graine = G0 ; Graine = Defaut ).

% h du § 4 : sha256 de l'atome « Graine-X », 8 premiers chiffres hexadécimaux lus comme un entier.
h_spec(Graine, X, H) :-
    format(atom(A), '~w-~w', [Graine, X]),
    crypto_data_hash(A, Hex, [algorithm(sha256)]),
    sub_atom(Hex, 0, 8, _, P8),
    atom_concat('0x', P8, Z),
    atom_number(Z, H).

/* ============================ lectures jouettes (strates) ============================ */
/*  t(Forme, UPOS, Tête, Dep) ; t(Forme, UPOS, Tête, Dep, Traits) ; l(Forme, Lemme, UPOS, Tête, Dep).
    Le lemme par défaut est la forme en minuscules, sauf PROPN (forme inchangée, comme dans libelles_lus.pl).
    Les décalages sont cherchés dans le texte lu. Comme dans libelles_lus.pl, le texte lu exclut les parenthèses
    facultatives : `cas/5` donne le libellé brut et le texte lu séparément.  */

jeton(t(F, U, H, D), F, Lem, U, H, D, []) :- lemme_defaut(F, U, Lem).
jeton(t(F, U, H, D, Tr), F, Lem, U, H, D, Tr) :- lemme_defaut(F, U, Lem).
jeton(l(F, Lem, U, H, D), F, Lem, U, H, D, []).

lemme_defaut(F, 'PROPN', F) :- !.
lemme_defaut(F, _, L) :- downcase_atom(F, L).

mots_de(Specs, Lu, Mots) :- mots_de(Specs, Lu, 1, 0, Mots).
mots_de([], _, _, _, []).
mots_de([S|Ss], Lu, I, Pos, [mot(I, F, Lem, U, Tr, H, D, B, E)|Ms]) :-
    jeton(S, F, Lem, U, H, D, Tr),
    atom_length(F, Len),
    once(( sub_atom(Lu, B, Len, _, F), B >= Pos )),
    E is B + Len,
    I1 is I + 1,
    mots_de(Ss, Lu, I1, E, Ms).

% cas(Id, Langue, Brut, Specs) : le texte lu est le libellé brut.
% cas(Id, Langue, Brut, Lu, Specs) : le texte lu diffère (parenthèse retirée).
cas_complet(Id, L, Brut, Lu, Specs) :- cas(Id, L, Brut, Lu, Specs).
cas_complet(Id, L, Brut, Brut, Specs) :- cas(Id, L, Brut, Specs).

notation_par_defaut('25F23').

poser(N, L, Brut, Lu, Specs, Parent) :-
    mots_de(Specs, Lu, Mots),
    assertz(strates:libelle_brut(N, L, Brut)),
    assertz(strates:lecture(N, L, Mots)),
    (   Parent == aucun -> true ; assertz(strates:parent(N, Parent)) ).
retirer(N, L) :-
    retractall(strates:libelle_brut(N, L, _)),
    retractall(strates:lecture(N, L, _)),
    retractall(strates:parent(N, _)),
    retractall(strates:mots_cles(N, L, _)).

% les strates d'un cas jouet, sous une notation et un parent donnés
strates_de(Id, N, Parent, Nums, Tirage) :-
    once(cas_complet(Id, L, Brut, Lu, Specs)),
    setup_call_cleanup(
        poser(N, L, Brut, Lu, Specs, Parent),
        (   once(strates:strates_libelle(N, L, S, T)),
            maplist(numero_strate, S, Nums),
            numero_strate(T, Tirage) ),
        retirer(N, L)).
strates_cas(Id, Nums, Tirage) :- notation_par_defaut(N), strates_de(Id, N, aucun, Nums, Tirage).

% affirme que les strates de Id contiennent toutes celles de Dans et aucune de Hors
strates_ok(Id, Dans, Hors) :-
    strates_cas(Id, Nums, _),
    forall(member(S, Dans), ( memberchk(S, Nums) -> true
                            ; throw(error(strate_absente(Id, S, Nums), _)) )),
    forall(member(S, Hors), ( \+ memberchk(S, Nums) -> true
                            ; throw(error(strate_en_trop(Id, S, Nums), _)) )).

% un libellé neutre (« lion ») sous une notation donnée : pour les strates qui ne portent que sur la notation
strates_notation(N, Parent, Nums, Tirage) :- strates_de(lion, N, Parent, Nums, Tirage).

/* ---------------------------- la table des cas jouets ---------------------------- */

cas(lion, en, lion, [t(lion, 'NOUN', 0, root)]).
cas(lion_fr, fr, lion, [t(lion, 'NOUN', 0, root)]).
cas(lion_ou_lionne_fr, fr, 'lion ou lionne',
    [t(lion, 'NOUN', 0, root), t(ou, 'CCONJ', 3, cc), t(lionne, 'NOUN', 1, conj)]).
cas(christian_religion, en, 'Christian religion', [t('Christian', 'ADJ', 2, amod), t(religion, 'NOUN', 0, root)]).
cas(naked, en, naked, [t(naked, 'ADJ', 0, root)]).

% S1
cas(hearth_stove, en, 'hearth and stove',
    [t(hearth, 'NOUN', 0, root), t(and, 'CCONJ', 3, cc), t(stove, 'NOUN', 1, conj)]).
cas(moines_nonnes, fr, 'moines et nonnes',
    [t(moines, 'NOUN', 0, root), t(et, 'CCONJ', 3, cc), t(nonnes, 'NOUN', 1, conj)]).
cas(monks_priests, en, 'monks, nuns and priests',
    [l(monks, monk, 'NOUN', 0, root), t(',', 'PUNCT', 3, punct), l(nuns, nun, 'NOUN', 1, conj),
     t(and, 'CCONJ', 5, cc), l(priests, priest, 'NOUN', 1, conj)]).
cas(monks_amp, en, 'monks & nuns',
    [l(monks, monk, 'NOUN', 0, root), t('&', 'CCONJ', 3, cc), l(nuns, nun, 'NOUN', 1, conj)]).
cas(sons_poss, en, 'his sons and daughters',
    [t(his, 'PRON', 2, 'nmod:poss', ['Poss'='Yes']), l(sons, son, 'NOUN', 0, root), t(and, 'CCONJ', 4, cc),
     l(daughters, daughter, 'NOUN', 2, conj)]).

% S2
cas(cat_or_dog, en, 'cat or dog', [t(cat, 'NOUN', 0, root), t(or, 'CCONJ', 3, cc), t(dog, 'NOUN', 1, conj)]).
cas(chat_ou_chien, fr, 'chat ou chien', [t(chat, 'NOUN', 0, root), t(ou, 'CCONJ', 3, cc), t(chien, 'NOUN', 1, conj)]).
cas(monks_andor, en, 'monks and/or nuns',
    [l(monks, monk, 'NOUN', 0, root), t(and, 'CCONJ', 5, cc), t('/', 'PUNCT', 5, punct), t(or, 'CCONJ', 5, cc),
     l(nuns, nun, 'NOUN', 1, conj)]).
cas(lion_or_paren, en, 'lion (or lioness)', lion, [t(lion, 'NOUN', 0, root)]).
cas(cat_alternatively, en, 'cat, alternatively dog',
    [t(cat, 'NOUN', 0, root), t(',', 'PUNCT', 4, punct), t(alternatively, 'ADV', 4, advmod), t(dog, 'NOUN', 1, conj)]).
cas(orchard, en, orchard, [t(orchard, 'NOUN', 0, root)]).
cas(four_or_six, en, 'four or six', [t(four, 'NUM', 0, root), t(or, 'CCONJ', 3, cc), t(six, 'NUM', 1, conj)]).

% S3
cas(scylla, en, 'Scylla and Charybdis',
    [t('Scylla', 'PROPN', 0, root), t(and, 'CCONJ', 3, cc), t('Charybdis', 'PROPN', 1, conj)]).
cas(scylla_fr, fr, 'Scylla et Charybdis',
    [t('Scylla', 'PROPN', 0, root), t(et, 'CCONJ', 3, cc), t('Charybdis', 'PROPN', 1, conj)]).

% S4
cas(christ_apostles_mount, en, 'Christ and his apostles on the Mount of Olives',
    [t('Christ', 'PROPN', 0, root), t(and, 'CCONJ', 4, cc), t(his, 'PRON', 4, 'nmod:poss', ['Poss'='Yes']),
     l(apostles, apostle, 'NOUN', 1, conj), t(on, 'ADP', 7, case), t(the, 'DET', 7, det),
     t('Mount', 'PROPN', 1, nmod), t(of, 'ADP', 9, case), t('Olives', 'PROPN', 7, nmod)]).
cas(monks_nuns_background, en, 'monks and nuns in the background',
    [l(monks, monk, 'NOUN', 0, root), t(and, 'CCONJ', 3, cc), l(nuns, nun, 'NOUN', 1, conj), t(in, 'ADP', 6, case),
     t(the, 'DET', 6, det), t(background, 'NOUN', 1, nmod)]).

% S5, S18
cas(dispute_barbara, en, 'dispute between St. Barbara and her father',
    [t(dispute, 'NOUN', 0, root), t(between, 'ADP', 4, case), t('St.', 'PROPN', 4, compound),
     t('Barbara', 'PROPN', 1, nmod), t(and, 'CCONJ', 7, cc), t(her, 'PRON', 7, 'nmod:poss', ['Poss'='Yes']),
     t(father, 'NOUN', 4, conj)]).
cas(dispute_barbe_fr, fr, 'dispute entre sainte Barbe et son père',
    [t(dispute, 'NOUN', 0, root), t(entre, 'ADP', 4, case), t(sainte, 'ADJ', 4, amod),
     t('Barbe', 'PROPN', 1, nmod), t(et, 'CCONJ', 7, cc), t(son, 'DET', 7, det, ['Poss'='Yes']),
     t(père, 'NOUN', 4, conj)]).
cas(david_goliath, en, 'David beheads Goliath',
    [t('David', 'PROPN', 2, nsubj), l(beheads, behead, 'VERB', 0, root), t('Goliath', 'PROPN', 2, obj)]).
cas(david_goliath_saul, en, 'David beheads Goliath and Saul',
    [t('David', 'PROPN', 2, nsubj), l(beheads, behead, 'VERB', 0, root), t('Goliath', 'PROPN', 2, obj),
     t(and, 'CCONJ', 5, cc), t('Saul', 'PROPN', 3, conj)]).

% S6
cas(woman_child, en, 'woman with a child',
    [t(woman, 'NOUN', 0, root), t(with, 'ADP', 4, case), t(a, 'DET', 4, det), t(child, 'NOUN', 1, nmod)]).
cas(femme_enfant, fr, 'femme avec un enfant',
    [t(femme, 'NOUN', 0, root), t(avec, 'ADP', 4, case), t(un, 'DET', 4, det), t(enfant, 'NOUN', 1, nmod)]).
cas(woman_holding, en, 'woman holding a child',
    [t(woman, 'NOUN', 0, root), t(holding, 'VERB', 1, acl, ['VerbForm'='Part']), t(a, 'DET', 4, det),
     t(child, 'NOUN', 2, obj)]).

% S7
cas(daughters_lot, en, 'daughters of Lot',
    [l(daughters, daughter, 'NOUN', 0, root), t(of, 'ADP', 3, case), t('Lot', 'PROPN', 1, nmod)]).
cas(mercury_children, en, 'Mercury and his children',
    [t('Mercury', 'PROPN', 0, root), t(and, 'CCONJ', 4, cc), t(his, 'PRON', 4, 'nmod:poss', ['Poss'='Yes']),
     l(children, child, 'NOUN', 1, conj)]).
cas(mercure_enfants_fr, fr, 'Mercure et ses enfants',
    [t('Mercure', 'PROPN', 0, root), t(et, 'CCONJ', 4, cc), t(ses, 'DET', 4, det, ['Poss'='Yes']),
     l(enfants, enfant, 'NOUN', 1, conj)]).
cas(abraham_poss, en, 'Abraham\'s sacrifice',
    [t('Abraham', 'PROPN', 3, 'nmod:poss'), t('\'s', 'PART', 1, case), t(sacrifice, 'NOUN', 0, root)]).
cas(bird_its_nest, en, 'bird and its nest',
    [t(bird, 'NOUN', 0, root), t(and, 'CCONJ', 4, cc), t(its, 'PRON', 4, 'nmod:poss', ['Poss'='Yes']),
     t(nest, 'NOUN', 1, conj)]).
cas(fils_noe_fr, fr, 'fils de Noé', [t(fils, 'NOUN', 0, root), t(de, 'ADP', 3, case), t('Noé', 'PROPN', 1, nmod)]).
cas(daughters_king, en, 'daughters of the king',
    [l(daughters, daughter, 'NOUN', 0, root), t(of, 'ADP', 4, case), t(the, 'DET', 4, det), t(king, 'NOUN', 1, nmod)]).

% S8
cas(christ_prayer, en, 'Christ and prayer',
    [t('Christ', 'PROPN', 0, root), t(and, 'CCONJ', 3, cc), t(prayer, 'NOUN', 1, conj)]).
cas(christ_redemption, en, 'Christ and redemption',
    [t('Christ', 'PROPN', 0, root), t(and, 'CCONJ', 3, cc), t(redemption, 'NOUN', 1, conj)]).

% S9
cas(christ_adult, en, 'Christ as adult',
    [t('Christ', 'PROPN', 0, root), t(as, 'ADP', 3, case), t(adult, 'NOUN', 1, nmod)]).
cas(christ_comme_adulte_fr, fr, 'Christ comme adulte',
    [t('Christ', 'PROPN', 0, root), t(comme, 'ADP', 3, case), t(adulte, 'NOUN', 1, nmod)]).
cas(marie_en_orante_fr, fr, 'Marie en orante',
    [t('Marie', 'PROPN', 0, root), t(en, 'ADP', 3, case), t(orante, 'NOUN', 1, nmod)]).
cas(birds_such_as, en, 'birds such as swans',
    [l(birds, bird, 'NOUN', 0, root), t(such, 'ADJ', 1, amod), t(as, 'ADP', 4, case), l(swans, swan, 'NOUN', 1, nmod)]).

% S10, S14
cas(genesis, en, 'Genesis 3:1', [t('Genesis', 'PROPN', 0, root), t('3:1', 'NUM', 1, nummod)]).
cas(genese_fr, fr, 'Genèse 3,1', [t('Genèse', 'PROPN', 0, root), t('3,1', 'NUM', 1, nummod)]).
cas(beasts_prey_lion, en, 'beasts of prey: lion',
    [l(beasts, beast, 'NOUN', 0, root), t(of, 'ADP', 3, case), t(prey, 'NOUN', 1, nmod), t(':', 'PUNCT', 1, punct),
     t(lion, 'NOUN', 1, appos)]).

% S11
cas(reunion_soldats_fr, fr, 'réunion de soldats et/ou d\'officiers',
    [t(réunion, 'NOUN', 0, root), t(de, 'ADP', 3, case), l(soldats, soldat, 'NOUN', 1, nmod), t(et, 'CCONJ', 8, cc),
     t('/', 'PUNCT', 8, punct), t(ou, 'CCONJ', 8, cc), t('d\'', 'ADP', 8, case), l(officiers, officier, 'NOUN', 3, conj)]).
cas(kings_respectively, en, 'kings and queens, respectively',
    [l(kings, king, 'NOUN', 0, root), t(and, 'CCONJ', 3, cc), l(queens, queen, 'NOUN', 1, conj),
     t(',', 'PUNCT', 5, punct), t(respectively, 'ADV', 1, advmod)]).
cas(lion_slash, en, 'lion / lioness',
    [t(lion, 'NOUN', 0, root), t('/', 'PUNCT', 3, punct), t(lioness, 'NOUN', 1, conj)]).

% S12
cas(landscapes, en, landscapes, [l(landscapes, landscape, 'NOUN', 0, root)]).
cas(portrait_man, en, 'portrait of a man',
    [t(portrait, 'NOUN', 0, root), t(of, 'ADP', 4, case), t(a, 'DET', 4, det), t(man, 'NOUN', 1, nmod)]).
cas(still_life, en, 'still life', [t(still, 'ADJ', 2, amod), t(life, 'NOUN', 0, root)]).
cas(nature_morte_fr, fr, 'nature morte', [t(nature, 'NOUN', 0, root), t(morte, 'ADJ', 1, amod)]).
cas(paysage_fr, fr, paysage, [t(paysage, 'NOUN', 0, root)]).
cas(view_town, en, 'view of a town',
    [t(view, 'NOUN', 0, root), t(of, 'ADP', 4, case), t(a, 'DET', 4, det), t(town, 'NOUN', 1, nmod)]).
cas(landscaper, en, landscaper, [t(landscaper, 'NOUN', 0, root)]).

% S15
cas(other_birds, en, 'other birds', [t(other, 'ADJ', 2, amod), l(birds, bird, 'NOUN', 0, root)]).
cas(autres_oiseaux_fr, fr, 'autres oiseaux', [t(autres, 'ADJ', 2, amod), l(oiseaux, oiseau, 'NOUN', 0, root)]).
cas(birds_except, en, 'birds except ducks',
    [l(birds, bird, 'NOUN', 0, root), t(except, 'ADP', 3, case), l(ducks, duck, 'NOUN', 1, nmod)]).
cas(bird_in_general, en, 'bird (in general)', bird, [t(bird, 'NOUN', 0, root)]).
cas(oiseau_en_general_fr, fr, 'oiseau (en général)', oiseau, [t(oiseau, 'NOUN', 0, root)]).
cas(mother_child, en, 'mother and child',
    [t(mother, 'NOUN', 0, root), t(and, 'CCONJ', 3, cc), t(child, 'NOUN', 1, conj)]).

% S16
cas(two_men, en, 'two men', [t(two, 'ADJ', 2, amod), l(men, man, 'NOUN', 0, root)]).
cas(twelve_apostles, en, 'twelve apostles', [t(twelve, 'NUM', 2, nummod), l(apostles, apostle, 'NOUN', 0, root)]).
cas(douze_apotres_fr, fr, 'douze apôtres', [t(douze, 'NUM', 2, nummod), l(apôtres, apôtre, 'NOUN', 0, root)]).
cas(two_lions, en, 'two lions', [t(two, 'NUM', 2, nummod), l(lions, lion, 'NOUN', 0, root)]).
cas(network, en, network, [t(network, 'NOUN', 0, root)]).

% S21
cas(bird_symbolic, en, 'bird (symbolic)', bird, [t(bird, 'NOUN', 0, root)]).

% S23
cas(tilde_lion, en, '~ lion', [t('~', 'SYM', 2, punct), t(lion, 'NOUN', 0, root)]).
cas(context_kings, en, 'context: kings',
    [t(context, 'NOUN', 0, root), t(':', 'PUNCT', 1, punct), l(kings, king, 'NOUN', 1, appos)]).
cas(contexte_rois_fr, fr, 'contexte : rois',
    [t(contexte, 'NOUN', 0, root), t(':', 'PUNCT', 1, punct), l(rois, roi, 'NOUN', 1, appos)]).

% S20 (libellés des enfants d'une notation à nom)
cas(martyrdom, en, martyrdom, [t(martyrdom, 'NOUN', 0, root)]).
cas(peter_prison, en, 'Peter in prison',
    [t('Peter', 'PROPN', 0, root), t(in, 'ADP', 3, case), t(prison, 'NOUN', 1, nmod)]).

% nouveaux cas du § 9
cas(lion_symbolic, en, 'lion (symbolic)', lion, [t(lion, 'NOUN', 0, root)]).
cas(david_goliath_tilde, en, '~ David beheads Goliath',
    [t('~', 'SYM', 3, punct), t('David', 'PROPN', 3, nsubj), l(beheads, behead, 'VERB', 0, root),
     t('Goliath', 'PROPN', 3, obj)]).
cas(beasts_prey_lion_symbolic, en, 'beasts of prey: lion (symbolic)', 'beasts of prey: lion',
    [l(beasts, beast, 'NOUN', 0, root), t(of, 'ADP', 3, case), t(prey, 'NOUN', 1, nmod), t(':', 'PUNCT', 1, punct),
     t(lion, 'NOUN', 1, appos)]).

% § 9 : ordre de tirage S1..S12, S19, S20, S13, S14..S18, S21, S22, S23
ordre_tirage([1,2,3,4,5,6,7,8,9,10,11,12,19,20,13,14,15,16,17,18,21,22,23]).

tous_les_cas(Ids) :- findall(Id, ( cas_complet(Id, _, _, _, _) ), L), sort(L, Ids).

/* =============================== 1. strates : table du § 3 =============================== */

:- begin_tests(strates_s1_s4).

% S1 énumération
test(s1_hearth_stove) :- strates_ok(hearth_stove, [1], []).
test(s1_fr) :- strates_ok(moines_nonnes, [1], []).
test(s1_virgules_trois_termes) :- strates_ok(monks_priests, [1], []).
test(s1_esperluette) :- strates_ok(monks_amp, [1], []).
test(s1_negatif_possessif) :- strates_ok(sons_poss, [], [1]).          % « ni possessif »
test(s1_negatif_tetes_propres) :- strates_ok(scylla, [], [1]).        % « têtes non PROPN »
test(s1_negatif_sans_coordination) :- strates_ok(lion, [], [1]).
test(s1_hearth_stove_pas_s2_s3) :- strates_ok(hearth_stove, [], [2, 3]).

% S2 variante
test(s2_or) :- strates_ok(cat_or_dog, [2], []).
test(s2_ou_fr) :- strates_ok(chat_ou_chien, [2], []).
test(s2_ou_fr_lion_lionne) :- strates_ok(lion_ou_lionne_fr, [2], []).
test(s2_andor) :- strates_ok(monks_andor, [2], []).
test(s2_parenthese_or) :- strates_ok(lion_or_paren, [2], []).
test(s2_alternatively) :- strates_ok(cat_alternatively, [2], []).
test(s2_negatif_and_seul) :- strates_ok(hearth_stove, [], [2]).
test(s2_negatif_mot_entier) :- strates_ok(orchard, [], [2]).           % « or » ne se cherche pas en sous-chaîne
test(s2_parenthese_or_pas_s21) :- strates_ok(lion_or_paren, [], [21]). % « (hors S2 et S15) »

% S3 coordination d'entités
test(s3_scylla) :- strates_ok(scylla, [3], []).
test(s3_fr) :- strates_ok(scylla_fr, [3], []).
test(s3_negatif_noms_communs) :- strates_ok(hearth_stove, [], [3]).
test(s3_negatif_un_seul_propre) :- strates_ok(daughters_lot, [], [3]).
test(s3_negatif_avec_verbe) :- strates_ok(david_goliath_saul, [], [3]).  % « sans verbe »

% S4 composition de scène
test(s4_apotres_mont_des_oliviers) :- strates_ok(christ_apostles_mount, [4], []).
test(s4_in_the_background) :- strates_ok(monks_nuns_background, [4], []).
test(s4_negatif_coordination_nue) :- strates_ok(hearth_stove, [], [4]).
test(s4_negatif_sans_coordination) :- strates_ok(woman_child, [], [4]).

:- end_tests(strates_s1_s4).

:- begin_tests(strates_s5_s9).

% S5 relation entre personnages
test(s5_between) :- strates_ok(dispute_barbara, [5], []).
test(s5_entre_fr) :- strates_ok(dispute_barbe_fr, [5], []).
test(s5_negatif_nom_seul) :- strates_ok(lion, [], [5]).
test(s5_negatif_coordination_nue) :- strates_ok(hearth_stove, [], [5]).

% S6 personnage-objet
test(s6_with) :- strates_ok(woman_child, [6], []).
test(s6_avec_fr) :- strates_ok(femme_enfant, [6], []).
test(s6_holding) :- strates_ok(woman_holding, [6], []).
test(s6_negatif_nom_seul) :- strates_ok(lion, [], [6]).
test(s6_negatif_coordination_nue) :- strates_ok(hearth_stove, [], [6]).

% S7 possession, parenté
test(s7_of_nom_propre) :- strates_ok(daughters_lot, [7], []).
test(s7_possessif_his) :- strates_ok(mercury_children, [7], []).
test(s7_possessif_fr) :- strates_ok(mercure_enfants_fr, [7], []).
test(s7_genitif_saxon) :- strates_ok(abraham_poss, [7], []).
test(s7_possessif_its) :- strates_ok(bird_its_nest, [7], []).
test(s7_de_nom_propre_fr) :- strates_ok(fils_noe_fr, [7], []).
test(s7_negatif_of_nom_commun) :- strates_ok(daughters_king, [], [7]).  % « of suivi d'un nom propre »
test(s7_negatif_nom_seul) :- strates_ok(lion, [], [7]).

% S8 personnage et notion
test(s8_priere) :- strates_ok(christ_prayer, [8], []).
test(s8_nom_en_tion) :- strates_ok(christ_redemption, [8], []).
test(s8_negatif_deux_noms_propres) :- strates_ok(scylla, [], [8]).
test(s8_negatif_sans_nom_propre) :- strates_ok(hearth_stove, [], [8]).

% S9 « X as Y »
test(s9_as) :- strates_ok(christ_adult, [9], []).
test(s9_comme_fr) :- strates_ok(christ_comme_adulte_fr, [9], []).
test(s9_en_fr) :- strates_ok(marie_en_orante_fr, [9], []).
test(s9_negatif_such_as) :- strates_ok(birds_such_as, [], [9]).         % locution figée
test(s9_negatif_nom_seul) :- strates_ok(lion, [], [9]).

:- end_tests(strates_s5_s9).

:- begin_tests(strates_s10_s16).

% S10 référence textuelle, S14 « : »
test(s10_genesis) :- strates_ok(genesis, [10], []).
test(s10_genese_virgule_fr) :- strates_ok(genese_fr, [10], []).
test(s10_negatif_deux_points_non_numerique) :- strates_ok(beasts_prey_lion, [], [10]).
test(s14_deux_points) :- strates_ok(beasts_prey_lion, [14], []).
test(s14_negatif_reference_numerique) :- strates_ok(genesis, [], [14]).  % « hors référence numérique (S10) »
test(s14_negatif_sans_deux_points) :- strates_ok(lion, [], [14]).

% S11 ellipse
test(s11_et_ou_fr) :- strates_ok(reunion_soldats_fr, [11], []).
test(s11_respectively) :- strates_ok(kings_respectively, [11], []).
test(s11_barre_oblique) :- strates_ok(lion_slash, [11], []).
test(s11_negatif_nom_seul) :- strates_ok(lion, [], [11]).
test(s11_negatif_coordination_nue) :- strates_ok(hearth_stove, [], [11]).

% S12 genre ou mode
test(s12_landscapes) :- strates_ok(landscapes, [12], []).
test(s12_portrait) :- strates_ok(portrait_man, [12], []).
test(s12_still_life) :- strates_ok(still_life, [12], []).
test(s12_nature_morte_fr) :- strates_ok(nature_morte_fr, [12], []).
test(s12_paysage_fr) :- strates_ok(paysage_fr, [12], []).
test(s12_view_of) :- strates_ok(view_town, [12], []).
test(s12_negatif_nom_seul) :- strates_ok(lion, [], [12]).
test(s12_negatif_mot_entier) :- strates_ok(landscaper, [], [12]).      % « landscape(s) » : mot entier

% S15 exclusion, « other »
test(s15_other) :- strates_ok(other_birds, [15], []).
test(s15_autres_fr) :- strates_ok(autres_oiseaux_fr, [15], []).
test(s15_except) :- strates_ok(birds_except, [15], []).
test(s15_in_general_parenthese) :- strates_ok(bird_in_general, [15], []).
test(s15_en_general_fr) :- strates_ok(oiseau_en_general_fr, [15], []).
test(s15_in_general_pas_s21) :- strates_ok(bird_in_general, [], [21]).  % « (hors S2 et S15) »
test(s15_negatif_nom_seul) :- strates_ok(lion, [], [15]).
test(s15_negatif_mot_entier) :- strates_ok(mother_child, [], [15]).     % « mother » ne contient pas le mot « other »

% S16 numéral
test(s16_four_or_six_et_s2) :- strates_ok(four_or_six, [16, 2], []).
test(s16_nombre_ecrit_etiquete_adj) :- strates_ok(two_men, [16], []).
test(s16_douze_fr) :- strates_ok(douze_apotres_fr, [16], []).
test(s16_twelve_borne_haute) :- strates_ok(twelve_apostles, [16], []).
test(s16_negatif_sans_nombre) :- strates_ok(lion, [], [16]).
test(s16_negatif_mot_entier) :- strates_ok(network, [], [16]).         % « two » dans « network »

:- end_tests(strates_s10_s16).

:- begin_tests(strates_s17_s23).

% S17 témoin classe simple
test(s17_lion) :- strates_ok(lion, [17], []).
test(s17_groupe_nominal_a_adjectif) :- strates_ok(christian_religion, [17], []).
test(s17_negatif_coordination) :- strates_ok(hearth_stove, [], [17]).
test(s17_negatif_numeral) :- strates_ok(two_lions, [16], [17]).         % « ni construction des strates S1 à S16 »
test(s17_negatif_other) :- strates_ok(other_birds, [], [17]).
test(s17_negatif_scene) :- strates_ok(david_goliath, [], [17]).
test(s17_pas_s18) :- strates_ok(lion, [], [18]).

% S18 témoin scène simple
test(s18_david_goliath) :- strates_ok(david_goliath, [18], []).
test(s18_negatif_coordination) :- strates_ok(david_goliath_saul, [], [18]).
test(s18_negatif_sans_verbe) :- strates_ok(christian_religion, [], [18]).

% S21 parenthèse
test(s21_parenthese_qualificative) :- strates_ok(bird_symbolic, [21], []).
test(s21_negatif_sans_parenthese) :- strates_ok(lion, [], [21]).
test(s21_negatif_exclusion_s15) :- strates_ok(oiseau_en_general_fr, [], [21]).

% S23 « ~ » de contexte
test(s23_tilde) :- strates_ok(tilde_lion, [23], []).
test(s23_context_en) :- strates_ok(context_kings, [23], []).
test(s23_contexte_fr) :- strates_ok(contexte_rois_fr, [23], []).
test(s23_negatif) :- strates_ok(lion, [], [23]).

:- end_tests(strates_s17_s23).

/* ============ 1 bis. strates portées par la notation (S13, S19, S20, S22) ============ */

:- begin_tests(strates_notation).

% S13 subdivision à nom
test(s13_nom_et_suffixe) :-
    strates_notation('11H(PETER)5', aucun, Nums, _), memberchk(13, Nums).
test(s13_negatif_sans_nom) :-
    strates_notation('11H5', aucun, Nums, _), \+ memberchk(13, Nums).
test(s13_negatif_nom_sans_suffixe) :-                                    % « suivie d'un suffixe »
    strates_notation('11H(PETER)', aucun, Nums, _), \+ memberchk(13, Nums).
test(s13_negatif_notation_ordinaire) :-
    strates_notation('25F23', aucun, Nums, _), \+ memberchk(13, Nums).
test(s13_lettres_doublees) :-
    strates_notation('11HH(PETER)3', aucun, Nums, _),
    forall(member(S, [13, 19, 22]), memberchk(S, Nums)).

% S19 aspect de gabarit de personne
test(s19_jerome) :-
    strates_notation('11H(JEROME)3', aucun, Nums, _), memberchk(19, Nums), memberchk(13, Nums).
test(s19_negatif_sans_suffixe) :-
    strates_notation('11H(PETER)', aucun, Nums, _), \+ memberchk(19, Nums).
test(s19_negatif_hors_gabarit_de_personne) :-
    strates_notation('25F23', aucun, Nums, _), \+ memberchk(19, Nums).

% S20 personne héritée
test(s20_nom_non_repete) :-
    strates_de(martyrdom, '11H(PETER)51', '11H(PETER)5', Nums, _), memberchk(20, Nums).
test(s20_negatif_nom_repete) :-
    strates_de(peter_prison, '11H(PETER)51', '11H(PETER)5', Nums, _), \+ memberchk(20, Nums).
test(s20_negatif_parent_sans_nom) :-
    strates_de(martyrdom, '11H51', '11H5', Nums, _), \+ memberchk(20, Nums).
test(s20_negatif_sans_parent) :-
    strates_de(martyrdom, '11H(PETER)51', aucun, Nums, _), \+ memberchk(20, Nums).

% S22 lettres doublées
test(s22_11HH) :- strates_notation('11HH', aucun, Nums, _), memberchk(22, Nums).
test(s22_25FF) :- strates_notation('25FF', aucun, Nums, _), memberchk(22, Nums).
test(s22_25FF3_suffixe) :- strates_notation('25FF3', aucun, Nums, _), memberchk(22, Nums).
test(s22_negatif_lettre_simple) :- strates_notation('11H', aucun, Nums, _), \+ memberchk(22, Nums).
test(s22_negatif_chiffres_doubles) :-                                    % seules les lettres comptent
    strates_notation('25F33', aucun, Nums, _), \+ memberchk(22, Nums).
test(s22_negatif_lettres_non_adjacentes) :-                              % PETER : E, T, E
    strates_notation('11H(PETER)5', aucun, Nums, _), \+ memberchk(22, Nums).

:- end_tests(strates_notation).

/* ============ 2. strate de tirage, ordre, S0, déterminisme, langue, erreurs ============ */

:- begin_tests(strates_tirage).

test(tirage_premiere_strate_four_or_six) :-
    strates_cas(four_or_six, Nums, T), memberchk(2, Nums), memberchk(16, Nums),
    min_list(Nums, Min), T == Min.
test(tirage_scylla_est_s3) :- strates_cas(scylla, _, T), T == 3.
test(tirage_daughters_lot_est_s7) :- strates_cas(daughters_lot, _, T), T == 7.
test(tirage_christ_adult_est_s9) :- strates_cas(christ_adult, _, T), T == 9.
test(tirage_other_birds_est_s15) :- strates_cas(other_birds, _, T), T == 15.
test(tirage_lion_est_s17) :- strates_cas(lion, Nums, T), T == 17, memberchk(17, Nums).
test(tirage_notation_et_libelle) :-                                    % § 9 : S17 exige l'absence de S22
    strates_notation('11HH', aucun, Nums, T),
    memberchk(22, Nums), \+ memberchk(17, Nums), T == 22.

% pour tous les cas jouets : liste triée par numéro, sans doublon, et strate de tirage = première (S0 si vide)
test(tirage_est_la_premiere_dans_l_ordre_du_par_9_pour_tous_les_cas) :-
    tous_les_cas(Ids),
    forall(member(Id, Ids),
           (   strates_cas(Id, Nums, T),
               (   Nums == [] -> T == 0
               ;   ordre_tirage(Ordre), once(( member(Premier, Ordre), memberchk(Premier, Nums) )), T == Premier ),
               (   msort(Nums, Tri), Tri == Nums -> true
               ;   throw(error(strates_non_ordonnees(Id, Nums), _)) ),
               (   sort(Nums, Sans), length(Sans, N1), length(Nums, N1) -> true
               ;   throw(error(strates_en_double(Id, Nums), _)) ) )).

test(s0_residuel) :-
    strates_cas(naked, Nums, T), Nums == [], T == 0.
test(s0_negatif_un_libelle_a_strate_n_est_pas_s0) :-
    strates_cas(lion, _, T), T \== 0.

% une langue ne lit que son propre libellé
test(langue_propre_en_lion) :-
    strates_de(lion, '25F23', aucun, Nums, _), memberchk(17, Nums), \+ memberchk(2, Nums).
test(langue_propre_fr_lion_ou_lionne) :-
    strates_cas(lion_ou_lionne_fr, Nums, _), memberchk(2, Nums), \+ memberchk(17, Nums).
test(deux_langues_d_une_notation_sont_independantes) :-
    N = '25F23',
    setup_call_cleanup(
        ( cas_complet(lion, en, B1, L1, S1), poser(N, en, B1, L1, S1, aucun),
          cas_complet(lion_ou_lionne_fr, fr, B2, L2, S2), poser(N, fr, B2, L2, S2, aucun) ),
        (   once(strates:strates_libelle(N, en, SE, _)), once(strates:strates_libelle(N, fr, SF, _)),
            maplist(numero_strate, SE, NE), maplist(numero_strate, SF, NF),
            memberchk(17, NE), \+ memberchk(2, NE),
            memberchk(2, NF), \+ memberchk(17, NF) ),
        ( retirer(N, en), retirer(N, fr) )).

% déterminisme : une seule solution, la même à chaque appel
test(strates_libelle_deterministe) :-
    notation_par_defaut(N), once(cas_complet(hearth_stove, L, B, Lu, Sp)),
    setup_call_cleanup(
        poser(N, L, B, Lu, Sp, aucun),
        (   findall(S-T, strates:strates_libelle(N, L, S, T), R1),
            findall(S-T, strates:strates_libelle(N, L, S, T), R2),
            length(R1, 1), R1 == R2 ),
        retirer(N, L)).

% pas de repli silencieux (§ 7) : une unité sans libellé ne reçoit pas un S0 par défaut
test(unite_sans_libelle_pas_de_succes_silencieux) :-
    \+ catch(strates:strates_libelle('99Z99', en, _, _), _, fail).

:- end_tests(strates_tirage).

/* ============ 3. famille iconographique (§ 3, « Strate de famille ») ============ */

:- begin_tests(famille).

famille_de(N, F) :- once(strates:famille(N, F)).

% même division : même famille
test(division_2_meme_famille) :- famille_de('25F23', A), famille_de('25G', B), A == B.
test(division_3_meme_famille) :- famille_de('31A', A), famille_de('34B11', B), A == B.
test(division_0_et_division_6) :- famille_de('01A', A), famille_de('61A', B), A \== B.
% divisions différentes : familles différentes
test(division_2_et_3_different) :- famille_de('25F23', A), famille_de('31A', B), A \== B.
test(division_4_et_5_different) :- famille_de('44B', A), famille_de('52A', B), A \== B.
% la section 11 à part
test(section_11_meme_famille) :- famille_de('11H', A), famille_de('11A1', B), A == B.
test(section_11_distincte_du_reste_de_la_division_1) :- famille_de('11H', A), famille_de('12A', B), A \== B.
test(section_11_a_nom_meme_famille) :-
    famille_de('11H(PETER)5', A), famille_de('11H', B), A == B.
test(division_1_hors_11_meme_famille) :- famille_de('12A', A), famille_de('13B', B), A == B.
% divisions 7 et 9 : sous-divisions à part
test(div7_71_meme_famille) :- famille_de('71A', A), famille_de('71B1', B), A == B.
test(div7_71_et_73_different) :- famille_de('71A', A), famille_de('73A', B), A \== B.
test(div7_71_distincte_du_reste_de_la_division) :- famille_de('71A', A), famille_de('72A', B), A \== B.
test(div7_73_distincte_du_reste_de_la_division) :- famille_de('73A', A), famille_de('72A', B), A \== B.
test(div9_92_meme_famille) :- famille_de('92A', A), famille_de('92B1', B), A == B.
test(div9_92_a_98_deux_a_deux_differentes) :-
    findall(F, ( member(N, ['92A', '93A', '94A', '95A', '96A', '97A', '98A']), famille_de(N, F) ), Fs),
    sort(Fs, Dist), length(Dist, 7).
test(div9_hors_92_a_98_distincte) :- famille_de('92A', A), famille_de('99A', B), A \== B.
test(div7_et_div9_distinctes) :- famille_de('71A', A), famille_de('92A', B), A \== B.

:- end_tests(famille).

/* ================================ 4. partition ================================ */

% hiérarchie jouet : R1 -> R1a, R1b, R1c ; R2 -> R2a ; R1a -> R1a1 ; R3 isolée
hierarchie_jouet(['R1'-'R1a', 'R1'-'R1b', 'R1'-'R1c', 'R2'-'R2a', 'R1a'-'R1a1']).

poser_hierarchie(Paires) :-
    forall(member(P-E, Paires),
           ( assertz(strates:parent(E, P)), assertz(iconclass:enfant(P, E, 0)) )).
retirer_hierarchie(Paires) :-
    forall(member(P-E, Paires),
           ( retractall(strates:parent(E, _)), retractall(iconclass:enfant(P, E, _)) )).
avec_hierarchie(Paires, Goal) :-
    setup_call_cleanup(poser_hierarchie(Paires), once(Goal), retirer_hierarchie(Paires)).

groupe_de(N, G) :-
    findall(G0, partition:groupe(N, G0), Gs),
    (   Gs = [G1] -> G = G1
    ;   throw(error(groupe_non_unique(N, Gs), _) ) ).

partition_de(Graine, G, P) :-
    findall(P0, partition:partition_groupe(Graine, G, P0), Ps),
    (   Ps = [P1] -> P = P1
    ;   throw(error(partition_non_unique(G, Ps), _)) ).

% 2500 fratries jouets : parent p0001.. -> deux enfants chacun
grande_hierarchie(NP, Paires) :-
    findall(P-E, ( between(1, NP, I), format(atom(P), 'p~d', [I]),
                   member(Suf, [a, b]), atom_concat(P, Suf, E) ), Paires).
groupes_de_la_grande(Paires, Groupes) :-
    findall(G, ( member(_-E, Paires), sub_atom(E, _, 1, 0, a), groupe_de(E, G) ), Groupes).

:- begin_tests(partition_groupe).

test(freres_meme_groupe) :-
    hierarchie_jouet(H),
    avec_hierarchie(H, ( groupe_de('R1a', A), groupe_de('R1b', B), groupe_de('R1c', C), A == B, B == C )).
test(enfants_de_parents_differents_groupes_differents) :-
    hierarchie_jouet(H),
    avec_hierarchie(H, ( groupe_de('R1a', A), groupe_de('R2a', B), A \== B )).
test(fils_unique_est_dans_le_groupe_de_sa_fratrie_pas_celui_de_la_racine) :-
    hierarchie_jouet(H),
    avec_hierarchie(H, ( groupe_de('R2a', A), groupe_de('R2', B), A \== B )).
test(sans_parent_groupe_propre_distinct_des_autres_racines) :-
    hierarchie_jouet(H),
    avec_hierarchie(H, ( groupe_de('R1', A), groupe_de('R2', B), groupe_de('R3', C),
                         A \== B, B \== C, A \== C )).
test(racine_distincte_du_groupe_de_ses_enfants) :-
    hierarchie_jouet(H),
    avec_hierarchie(H, ( groupe_de('R1', A), groupe_de('R1a', B), A \== B )).
test(petit_enfant_hors_du_groupe_de_son_parent) :-
    hierarchie_jouet(H),
    avec_hierarchie(H, ( groupe_de('R1a1', A), groupe_de('R1a', B), A \== B )).
test(groupe_deterministe) :-
    hierarchie_jouet(H),
    avec_hierarchie(H, ( groupe_de('R1b', A), groupe_de('R1b', B), A == B )).
test(notation_sans_aucun_fait_a_un_groupe) :-                            % bord : aucune hiérarchie posée
    groupe_de('Z99', G), nonvar(G).
test(les_deux_langues_d_une_notation_ont_le_meme_groupe) :-
    hierarchie_jouet(H),
    avec_hierarchie(H,
        setup_call_cleanup(
            ( assertz(strates:libelle_brut('R1b', en, lion)), assertz(strates:libelle_brut('R1b', fr, lion)) ),
            ( groupe_de('R1b', G1), groupe_de('R1b', G2), G1 == G2,
              groupe_de('R1a', G3), G1 == G3 ),
            retractall(strates:libelle_brut('R1b', _, _)))).

:- end_tests(partition_groupe).

:- begin_tests(partition_affectation).

test(valeurs_possibles) :-
    hierarchie_jouet(H),
    avec_hierarchie(H, ( groupe_de('R1a', G), partition_de(20261215, G, P),
                         memberchk(P, [developpement, scelle]) )).
test(deterministe_deux_appels) :-
    hierarchie_jouet(H),
    avec_hierarchie(H, ( groupe_de('R2a', G), partition_de(20261215, G, P1), partition_de(20261215, G, P2),
                         P1 == P2 )).
test(freres_meme_partition) :-
    hierarchie_jouet(H),
    avec_hierarchie(H, ( groupe_de('R1a', GA), groupe_de('R1b', GB), groupe_de('R1c', GC),
                         partition_de(20261215, GA, PA), partition_de(20261215, GB, PB),
                         partition_de(20261215, GC, PC), PA == PB, PB == PC )).
test(part_en_developpement_environ_25_pour_cent) :-
    grande_hierarchie(2500, H),
    avec_hierarchie(H, ( groupes_de_la_grande(H, Gs), length(Gs, NG), NG >= 2000,
                         aggregate_all(count, ( member(G, Gs), partition_de(20261215, G, developpement) ), ND),
                         Part is ND / NG,
                         (   Part >= 0.22, Part =< 0.28 -> true
                         ;   throw(error(part_hors_bornes(20261215, Part), _)) ) )).
test(les_deux_partitions_existent) :-
    grande_hierarchie(300, H),
    avec_hierarchie(H, ( groupes_de_la_grande(H, Gs),
                         aggregate_all(count, ( member(G, Gs), partition_de(20261215, G, developpement) ), ND),
                         aggregate_all(count, ( member(G, Gs), partition_de(20261215, G, scelle) ), NS),
                         ND > 0, NS > 0 )).
test(la_graine_change_la_partition_d_au_moins_un_groupe) :-
    grande_hierarchie(500, H),
    avec_hierarchie(H, ( groupes_de_la_grande(H, Gs),
                         aggregate_all(count, ( member(G, Gs), partition_de(20261215, G, P1),
                                                partition_de(20261216, G, P2), P1 \== P2 ), Diff),
                         Diff >= 1 )).
test(graine_variable_part_environ_25_pour_cent) :-                       % graine : BANC_V0_GRAINE, sinon 4242
    graine_env(4242, S0),
    set_random(seed(S0)),
    random_between(10000000, 99999999, Graine),
    format(user_error, '~N[banc_v0] graine d\'environnement ~w -> graine de partition ~w~n', [S0, Graine]),
    grande_hierarchie(2500, H),
    avec_hierarchie(H, ( groupes_de_la_grande(H, Gs), length(Gs, NG),
                         aggregate_all(count, ( member(G, Gs), partition_de(Graine, G, developpement) ), ND),
                         Part is ND / NG,
                         (   Part >= 0.20, Part =< 0.30 -> true
                         ;   throw(error(part_hors_bornes(Graine, Part), _)) ) )).

:- end_tests(partition_affectation).

% formule exacte du § 4 : développement ssi h(graine, parent) mod 100 < 25 (hypothèse A4 sur la forme du groupe)
:- begin_tests(partition_formule).

test(formule_sha256_8_chiffres_mod_100) :-
    grande_hierarchie(200, H),
    avec_hierarchie(H, ( groupes_de_la_grande(H, Gs),
                         forall(member(G, Gs),
                                (   groupe_atome(G, A), h_spec(20261215, A, Hh),
                                    (   Hh mod 100 < 25 -> Attendu = developpement ; Attendu = scelle ),
                                    partition_de(20261215, G, P),
                                    (   P == Attendu -> true
                                    ;   throw(error(ecart_formule(G, P, Attendu), _)) ) )) )).
test(formule_autre_graine) :-
    grande_hierarchie(100, H),
    avec_hierarchie(H, ( groupes_de_la_grande(H, Gs),
                         forall(member(G, Gs),
                                (   groupe_atome(G, A), h_spec(777, A, Hh),
                                    (   Hh mod 100 < 25 -> Attendu = developpement ; Attendu = scelle ),
                                    partition_de(777, G, P), P == Attendu )) )).

:- end_tests(partition_formule).

/* ============ 8. amendement du § 9 (ordre de tirage, témoins, S5, groupes, racine) ============ */

:- begin_tests(amendement_9).

% 1. ordre de tirage : S19 et S20 passent avant S13 ; S1 reste avant ; S14 avant S21
test(ordre_s13_et_s19_donne_s19) :-
    strates_de(lion, '11H(JEROME)3', aucun, Nums, T),
    memberchk(13, Nums), memberchk(19, Nums), T == 19.
test(ordre_s13_et_s20_donne_s20) :-                                      % notation non « personne » : pas de S19
    strates_de(martyrdom, '25F(LION)51', '25F(LION)5', Nums, T),
    memberchk(13, Nums), memberchk(20, Nums), \+ memberchk(19, Nums), T == 20.
test(ordre_s1_et_s19_donne_s1) :-
    strates_de(hearth_stove, '11H(JEROME)3', aucun, Nums, T),
    memberchk(1, Nums), memberchk(19, Nums), T == 1.
test(ordre_s14_et_s21_donne_s14) :-
    strates_cas(beasts_prey_lion_symbolic, Nums, T),
    memberchk(14, Nums), memberchk(21, Nums), T == 14.
test(ordre_negatif_la_liste_reste_croissante_s13_avant_s19_dans_la_liste) :-   % « la liste est inchangée »
    strates_de(lion, '11H(JEROME)3', aucun, Nums, _),
    msort(Nums, Nums), nth0(I13, Nums, 13), nth0(I19, Nums, 19), I13 < I19.
test(ordre_s19_jamais_remplace_par_s13_quand_les_deux) :-
    strates_de(lion, '11HH(PETER)3', aucun, Nums, T),
    memberchk(13, Nums), memberchk(19, Nums), T \== 13.

% 2. les témoins S17 et S18 sont vraiment simples
test(temoin_lion_symbolic_est_s21_pas_s17) :-
    strates_cas(lion_symbolic, Nums, T),
    memberchk(21, Nums), \+ memberchk(17, Nums), T == 21.
test(temoin_lettres_doublees_pas_s17) :-
    strates_notation('11HH', aucun, Nums, T),
    memberchk(22, Nums), \+ memberchk(17, Nums), T == 22.
test(temoin_scene_avec_tilde_pas_s18) :-
    strates_cas(david_goliath_tilde, Nums, _),
    memberchk(23, Nums), \+ memberchk(18, Nums).
test(temoin_negatif_lion_simple_reste_s17) :-
    strates_cas(lion, Nums, T), memberchk(17, Nums), T == 17.
test(temoin_negatif_scene_simple_reste_s18) :-
    strates_cas(david_goliath, Nums, T), memberchk(18, Nums), T == 18.

% 3. S5 : avec un verbe, au moins deux participants coordonnés
test(s5_david_goliath_pas_s5_et_tirage_s18) :-
    strates_cas(david_goliath, Nums, T),
    \+ memberchk(5, Nums), memberchk(18, Nums), T == 18.
test(s5_verbe_et_participants_coordonnes) :-
    strates_ok(david_goliath_saul, [5], []).

% 4. groupes : fratrie, plusieurs parents
test(deux_enfants_d_un_meme_parent_meme_groupe) :-
    avec_hierarchie(['Pa'-'Ea', 'Pa'-'Eb'], ( groupe_de('Ea', A), groupe_de('Eb', B), A == B )).
test(deux_parents_fusionnent_leurs_fratries) :-
    avec_hierarchie(['P1'-'X', 'P2'-'X', 'P1'-'A', 'P2'-'B'],
        ( groupe_de('A', GA), groupe_de('B', GB), groupe_de('X', GX), GA == GB, GB == GX )).
test(deux_parents_meme_partition) :-
    avec_hierarchie(['P1'-'X', 'P2'-'X', 'P1'-'A', 'P2'-'B'],
        ( groupe_de('A', GA), groupe_de('B', GB),
          partition_de(20261215, GA, PA), partition_de(20261215, GB, PB), PA == PB )).
test(fusion_transitive) :-                                                 % P1~P2 par X, P2~P3 par Y
    avec_hierarchie(['P1'-'X', 'P2'-'X', 'P2'-'Y', 'P3'-'Y', 'P1'-'A', 'P3'-'C'],
        ( groupe_de('A', GA), groupe_de('C', GC), GA == GC )).
test(negatif_fratrie_etrangere_reste_a_part) :-
    avec_hierarchie(['P1'-'X', 'P2'-'X', 'P1'-'A', 'P2'-'B', 'P9'-'Z'],
        ( groupe_de('A', GA), groupe_de('Z', GZ), GA \== GZ )).
test(groupe_identifie_par_le_plus_petit_parent) :-                         % hypothèse A4 : le groupe porte le parent
    avec_hierarchie(['Pb'-'X', 'Pa'-'X', 'Pb'-'A', 'Pa'-'B'],
        ( groupe_de('A', G), groupe_atome(G, At), At == 'Pa' )).
test(fusion_stable_au_changement_d_ordre_des_faits) :-
    avec_hierarchie(['P2'-'X', 'P1'-'X', 'P2'-'B', 'P1'-'A'],
        ( groupe_de('A', GA), groupe_de('B', GB), GA == GB )).

% 5. racine : groupe racine(N), même partition que le groupe des enfants de N
test(racine_a_pour_groupe_racine_n) :-
    hierarchie_jouet(H),
    avec_hierarchie(H, ( groupe_de('R1', G), G == racine('R1') )).
test(racine_meme_partition_que_ses_enfants) :-
    hierarchie_jouet(H),
    avec_hierarchie(H, ( groupe_de('R1a', GE), partition_de(20261215, GE, PE),
                         partition_de(20261215, racine('R1'), PR), PR == PE )).
test(racine_meme_partition_que_ses_enfants_sur_200_racines) :-
    grande_hierarchie(200, H),
    avec_hierarchie(H, forall(( member(P-E, H), sub_atom(E, _, 1, 0, a) ),
                              ( groupe_de(E, GE), partition_de(20261215, GE, PE),
                                partition_de(20261215, racine(P), PR),
                                (   PR == PE -> true ; throw(error(racine_ecart(P, PR, PE), _)) ) ))).
test(racine_partition_deterministe_et_valide) :-
    partition_de(20261215, racine('R7'), P1), partition_de(20261215, racine('R7'), P2),
    P1 == P2, memberchk(P1, [developpement, scelle]).
test(racine_negatif_depend_du_parent_pas_du_nom_de_la_racine_seule) :-      % deux racines : pas toujours la même
    grande_hierarchie(300, H),
    avec_hierarchie(H, ( findall(PR, ( member(P-_, H), partition_de(20261215, racine(P), PR) ), Ps),
                         sort(Ps, S), S == [developpement, scelle] )).

:- end_tests(amendement_9).

/* ================================ 5. raison propre primaire ================================ */

:- begin_tests(raison_propre).

rpp(Raisons, R) :-
    findall(R0, tirage_dev:raison_propre_primaire(Raisons, R0), Rs),
    (   Rs = [R1] -> R = R1 ; throw(error(rpp_non_deterministe(Raisons, Rs), _)) ).

test(ignore_divergence_des_langues_en_tete) :-
    rpp([divergence_des_langues, non_couvert(x)], R), R == non_couvert(x).
test(ignore_collision_de_soeurs_atome) :-
    rpp([collision_de_soeurs, reference_textuelle], R), R == reference_textuelle.
test(ignore_collision_de_soeurs_avec_argument) :-
    rpp([collision_de_soeurs('11H(PETER)6'), reference_textuelle], R), R == reference_textuelle.
test(rend_la_premiere_autre_raison) :-
    rpp([non_couvert(a), non_couvert(b)], R), R == non_couvert(a).
test(saute_plusieurs_raisons_de_voisinage) :-
    rpp([divergence_des_langues, collision_de_soeurs(n2), coordination_non_resolue([x, y]), non_couvert(z)], R),
    R == coordination_non_resolue([x, y]).
test(voisinage_apres_la_raison_propre) :-
    rpp([non_couvert(a), divergence_des_langues], R), R == non_couvert(a).
test(aucune_si_toutes_de_voisinage) :-
    rpp([divergence_des_langues], R), R == aucune.
test(aucune_si_deux_voisinages) :-
    rpp([collision_de_soeurs(n2), divergence_des_langues], R), R == aucune.
test(aucune_collision_atome_seule) :-
    rpp([collision_de_soeurs], R), R == aucune.
test(aucune_si_liste_vide) :-
    rpp([], R), R == aucune.
test(raison_propre_atome_simple) :-
    rpp([parenthese_non_lue], R), R == parenthese_non_lue.
test(negatif_ne_rend_jamais_une_raison_de_voisinage) :-
    rpp([divergence_des_langues, collision_de_soeurs(n2), non_couvert(x)], R),
    \+ R = divergence_des_langues, \+ R = collision_de_soeurs(_).

:- end_tests(raison_propre).

/* ================================ 6. tirage ================================ */

% lot(Tag, Strate, Langue, Statut, RaisonPrimaire, RaisonsVoisinage, K, Unites) : K unités aux notations uniques
lot(Tag, S, L, Statut, RP, RV, K, Unites) :-
    atome_strate(S, SA),
    findall(unite(N, L, SA, Statut, RP, RV),
            ( between(1, K, I), format(atom(N), '~w_~w_~w_~w_~w_~d', [Tag, S, L, Statut, RP, I]) ),
            Unites).
comp(Tag, S, L, K, Us) :- lot(Tag, S, L, compilee, aucune, [], K, Us).
npc(Tag, S, L, K, Us) :- lot(Tag, S, L, non_prise_en_charge, reference_textuelle, [], K, Us).
pool(Tag, S, L, K, Us) :- lot(Tag, S, L, partielle, aucune, [divergence_des_langues], K, Us).
part_propre(Tag, S, L, K, Us) :- lot(Tag, S, L, partielle, non_couvert(a), [], K, Us).

% Spec = comp(Tag, S, L, K), npc(...), pool(...), propre(...) : voir `lot_spec/2`
lot_spec(comp(T, S, L, K), Us) :- comp(T, S, L, K, Us).
lot_spec(npc(T, S, L, K), Us) :- npc(T, S, L, K, Us).
lot_spec(pool(T, S, L, K), Us) :- pool(T, S, L, K, Us).
lot_spec(propre(T, S, L, K), Us) :- part_propre(T, S, L, K, Us).
jeu(Specs, Unites) :-
    findall(Us, ( member(Spec, Specs), lot_spec(Spec, Us) ), Ls),
    append(Ls, Unites).

tirage(Unites, Graine, Tires) :-
    quotas_spec(Q),
    once(tirage_dev:tirer(Unites, Q, Graine, Ech)),
    echantillon_unites(Ech, Tires).

% comptages sur un ensemble de unités tirées (sans doublon)
n_comp(Tires, S, L, N) :-
    atome_strate(S, SA),
    aggregate_all(count, member(unite(_, L, SA, compilee, _, _), Tires), N).
n_noncomp(Tires, S, L, N) :-
    atome_strate(S, SA),
    aggregate_all(count, ( member(unite(_, L, SA, St, _, _), Tires), St \== compilee ), N).
n_langue(Tires, L, N) :-
    aggregate_all(count, member(unite(_, L, _, _, _, _), Tires), N).
n_pool(Tires, L, N) :-
    aggregate_all(count, member(unite(_, L, _, partielle, aucune, _), Tires), N).
n_raison(Tires, RP, N) :-
    aggregate_all(count, member(unite(_, _, _, _, RP, _), Tires), N).

sous_ensemble(Tires, Entree) :-
    forall(member(U, Tires), ( memberchk(U, Entree) -> true ; throw(error(unite_hors_entree(U), _)) )).

graine_tirage(20261216).

:- begin_tests(tirage_quotas).

test(vingt_compilee_sur_cinquante) :-
    jeu([comp(a, 5, en, 50)], U), graine_tirage(G), tirage(U, G, T),
    n_comp(T, 5, en, 20), length(T, 20).
test(dix_non_compilee_sur_cinquante) :-
    jeu([npc(a, 5, en, 50)], U), graine_tirage(G), tirage(U, G, T),
    n_noncomp(T, 5, en, 10), length(T, 10).
test(les_deux_quotas_ensemble) :-
    jeu([comp(a, 5, en, 50), npc(b, 5, en, 50)], U), graine_tirage(G), tirage(U, G, T),
    n_comp(T, 5, en, 20), n_noncomp(T, 5, en, 10), length(T, 30).
test(statuts_non_compilee_melanges) :-
    jeu([propre(a, 5, en, 15), npc(b, 5, en, 15),
         pool(x, 6, fr, 0)], U0),
    lot(c, 5, en, invalide, parenthese_non_lue, [], 15, Inv),
    append(U0, Inv, U), graine_tirage(G), tirage(U, G, T),
    n_noncomp(T, 5, en, 10), n_comp(T, 5, en, 0).

% moins d'unités que le quota : toutes
test(moins_que_le_quota_toutes_compilee) :-
    jeu([comp(a, 5, en, 7)], U), graine_tirage(G), tirage(U, G, T), sort(U, SU), T == SU.
test(moins_que_le_quota_toutes_non_compilee) :-
    jeu([npc(a, 5, en, 4)], U), graine_tirage(G), tirage(U, G, T), sort(U, SU), T == SU.
test(moins_que_le_quota_les_deux) :-
    jeu([comp(a, 5, en, 7), npc(b, 5, en, 4)], U), graine_tirage(G), tirage(U, G, T),
    sort(U, SU), T == SU, length(T, 11).
% bornes exactes
test(exactement_vingt_compilee_toutes) :-
    jeu([comp(a, 5, en, 20)], U), graine_tirage(G), tirage(U, G, T), sort(U, SU), T == SU.
test(vingt_et_une_compilee_vingt) :-
    jeu([comp(a, 5, en, 21)], U), graine_tirage(G), tirage(U, G, T), n_comp(T, 5, en, 20).
test(exactement_dix_non_compilee_toutes) :-
    jeu([npc(a, 5, en, 10)], U), graine_tirage(G), tirage(U, G, T), sort(U, SU), T == SU.
test(onze_non_compilee_dix) :-
    jeu([npc(a, 5, en, 11)], U), graine_tirage(G), tirage(U, G, T), n_noncomp(T, 5, en, 10).
test(entree_vide_echantillon_vide) :-
    graine_tirage(G), tirage([], G, T), T == [].

% une cellule = strate de tirage x langue : quotas indépendants
test(cellules_independantes) :-
    findall(Spec, ( member(S, [3, 4]), member(L, [en, fr]),
                    member(Spec, [comp(c, S, L, 30), npc(n, S, L, 15)]) ), Specs),
    jeu(Specs, U), graine_tirage(G), tirage(U, G, T),
    forall(( member(S, [3, 4]), member(L, [en, fr]) ),
           ( n_comp(T, S, L, 20), n_noncomp(T, S, L, 10) )),
    length(T, 120).
test(negatif_une_cellule_pleine_ne_remplit_pas_l_autre) :-
    jeu([comp(c, 3, en, 50), comp(d, 4, en, 3)], U), graine_tirage(G), tirage(U, G, T),
    n_comp(T, 3, en, 20), n_comp(T, 4, en, 3).

% prorata de la raison propre primaire parmi les non compilee d'une cellule
test(prorata_raison_dominante_au_moins_autant) :-
    jeu([propre(a, 5, en, 90), npc(b, 5, en, 10)], U), graine_tirage(G), tirage(U, G, T),
    n_noncomp(T, 5, en, 10),
    n_raison(T, non_couvert(a), NA), n_raison(T, reference_textuelle, NB), NA >= NB.
test(prorata_raisons_egales_a_peu_pres_moitie_chacune) :-
    jeu([propre(a, 5, en, 50), npc(b, 5, en, 50)], U), graine_tirage(G), tirage(U, G, T),
    n_noncomp(T, 5, en, 10),
    n_raison(T, non_couvert(a), NA), n_raison(T, reference_textuelle, NB),
    NA >= 4, NA =< 6, NB >= 4, NB =< 6.

:- end_tests(tirage_quotas).

:- begin_tests(tirage_f11).

% 100 partielles à voisinage seul dans une seule cellule : le quota de cellule en prend 10, F11 complète à 30
test(f11_trente_par_langue) :-
    jeu([pool(a, 5, en, 100)], U), graine_tirage(G), tirage(U, G, T),
    n_pool(T, en, 30), length(T, 30).
test(f11_par_langue_deux_langues) :-
    jeu([pool(a, 5, en, 100), pool(b, 5, fr, 100)], U), graine_tirage(G), tirage(U, G, T),
    n_pool(T, en, 30), n_pool(T, fr, 30), length(T, 60).
test(f11_une_seule_langue_fournie_pas_de_report) :-
    jeu([pool(a, 5, en, 100)], U), graine_tirage(G), tirage(U, G, T),
    n_langue(T, fr, 0), n_langue(T, en, 30).
% une unité déjà tirée par une cellule compte pour F11 : 2 cellules x 10 = 20 déjà dans le tirage, F11 en ajoute 10
test(f11_compte_les_unites_deja_tirees_par_les_cellules) :-
    jeu([pool(a, 5, en, 100), pool(b, 6, en, 100)], U), graine_tirage(G), tirage(U, G, T),
    n_pool(T, en, 30).
% 5 cellules x 10 = 50 >= 30 : F11 n'ajoute rien
test(f11_deja_satisfait_par_les_cellules) :-
    findall(pool(P, S, en, 100), ( member(S, [5, 6, 7, 8, 9]), format(atom(P), 'p~w', [S]) ), Specs),
    jeu(Specs, U), graine_tirage(G), tirage(U, G, T),
    n_pool(T, en, 50), length(T, 50).
% moins de 30 : toutes
test(f11_moins_de_trente_toutes) :-
    jeu([pool(a, 5, en, 12)], U), graine_tirage(G), tirage(U, G, T),
    sort(U, SU), T == SU.
test(f11_exactement_trente_toutes) :-
    jeu([pool(a, 5, en, 30)], U), graine_tirage(G), tirage(U, G, T),
    sort(U, SU), T == SU.
test(f11_trente_et_un_trente) :-
    jeu([pool(a, 5, en, 31)], U), graine_tirage(G), tirage(U, G, T),
    n_pool(T, en, 30).
% négatifs : seules les partielles à voisinage seul sont dans F11
test(f11_negatif_partielles_a_raison_propre_non_incluses) :-
    jeu([propre(a, 5, en, 100)], U), graine_tirage(G), tirage(U, G, T),
    length(T, 10).
test(f11_negatif_compilee_non_incluses) :-
    jeu([comp(a, 5, en, 100)], U), graine_tirage(G), tirage(U, G, T),
    length(T, 20).
test(f11_negatif_non_prise_en_charge_non_incluses) :-
    jeu([npc(a, 5, en, 100)], U), graine_tirage(G), tirage(U, G, T),
    length(T, 10).
test(f11_collision_de_soeurs_est_du_voisinage) :-
    lot(a, 5, en, partielle, aucune, [collision_de_soeurs(n2)], 100, U), graine_tirage(G), tirage(U, G, T),
    n_pool(T, en, 30).
% raison propre ET raison de voisinage : la ligne n'est pas « à voisinage seul »
test(f11_negatif_raison_propre_et_voisinage) :-
    lot(a, 5, en, partielle, non_couvert(a), [divergence_des_langues], 100, U), graine_tirage(G), tirage(U, G, T),
    length(T, 10).

:- end_tests(tirage_f11).

:- begin_tests(tirage_determinisme).

test(meme_graine_meme_echantillon) :-
    jeu([comp(a, 5, en, 100), npc(b, 5, en, 60), pool(c, 6, fr, 80)], U),
    quotas_spec(Q), graine_tirage(G),
    once(tirage_dev:tirer(U, Q, G, E1)), once(tirage_dev:tirer(U, Q, G, E2)), E1 == E2.
test(autre_graine_autre_echantillon) :-
    jeu([comp(a, 5, en, 100)], U), graine_tirage(G), G2 is G + 1,
    tirage(U, G, T1), tirage(U, G2, T2), T1 \== T2.
test(autre_graine_autre_echantillon_f11) :-
    jeu([pool(a, 5, en, 200)], U), graine_tirage(G), G2 is G + 1,
    tirage(U, G, T1), tirage(U, G2, T2), T1 \== T2.
test(ordre_de_l_entree_sans_effet) :-                                    % tri par h(graine, notation-langue)
    jeu([comp(a, 5, en, 100), npc(b, 5, en, 60), pool(c, 6, fr, 80)], U),
    graine_tirage(G), set_random(seed(31337)), random_permutation(U, UP),
    tirage(U, G, T1), tirage(UP, G, T2), T1 == T2.
test(aucune_unite_absente_de_l_entree) :-
    jeu([comp(a, 5, en, 100), npc(b, 5, en, 60), pool(c, 6, fr, 80)], U),
    graine_tirage(G), tirage(U, G, T), sous_ensemble(T, U).
test(aucun_doublon_dans_l_echantillon_extrait) :-
    jeu([pool(a, 5, en, 100)], U), graine_tirage(G), tirage(U, G, T), sort(T, T).

:- end_tests(tirage_determinisme).

% formule du § 5 : « tri par h(graine_tirage, notation-langue) dans chaque cellule, puis prise des k premiers »
% (hypothèse A5 sur l'atome haché : Graine-Notation-Langue)
:- begin_tests(tirage_formule).

test(les_vingt_premiers_par_hachage) :-
    jeu([comp(a, 5, en, 100)], U), graine_tirage(G), tirage(U, G, T),
    findall(H-Un, ( member(Un, U), Un = unite(N, L, _, _, _, _),
                    format(atom(X), '~w-~w', [N, L]), h_spec(G, X, H) ), Paires),
    msort(Paires, Tri), length(Pref, 20), append(Pref, _, Tri),
    pairs_values(Pref, Attendu), sort(Attendu, AttenduT),
    T == AttenduT.

:- end_tests(tirage_formule).

% propriétés générales sur des jeux aléatoires : graine BANC_V0_GRAINE (défaut 20260101), reproductible
jeu_aleatoire(Graine, Unites) :-
    set_random(seed(Graine)),
    findall(Specs,
            ( member(L, [en, fr]),
              between(1, 6, _), random_between(1, 23, S),
              random_between(0, 40, Kc), random_between(0, 25, Kn), random_between(0, 45, Kp),
              random_between(0, 20, Kq), random_between(1, 100000, Tg),
              format(atom(Tag), 'g~w', [Tg]),
              Specs = [comp(Tag, S, L, Kc), npc(Tag, S, L, Kn), pool(Tag, S, L, Kp), propre(Tag, S, L, Kq)] ),
            Ls0),
    append(Ls0, Specs1),
    % un même (Tag, S, L) répété donnerait des notations en double : on garde les premières occurrences
    list_to_set(Specs1, Specs2),
    jeu(Specs2, U0), sort(U0, Unites).

:- begin_tests(tirage_generique).

test(proprietes_generales_sur_jeux_aleatoires) :-
    graine_env(20260101, S0),
    format(user_error, '~N[banc_v0] graine du jeu aleatoire ~w~n', [S0]),
    forall(between(0, 4, I),
           (   Si is S0 + I, jeu_aleatoire(Si, U), graine_tirage(G),
               tirage(U, G, T),
               verif_generale(U, T, Si) )).

% invariants : sous-ensemble ; compilee = min(20, c) par cellule ; non compilee >= min(10, n) par cellule ;
% pool tiré >= min(30, |pool|) par langue ; non compilee tirées <= somme des min(10, n) + 30 par langue ; déterminisme
verif_generale(U, T, Si) :-
    sous_ensemble(T, U),
    forall(( member(L, [en, fr]), between(1, 23, S) ),
           (   atome_strate(S, SA),
               aggregate_all(count, member(unite(_, L, SA, compilee, _, _), U), C),
               aggregate_all(count, ( member(unite(_, L, SA, St, _, _), U), St \== compilee ), Nn),
               n_comp(T, S, L, TC), n_noncomp(T, S, L, TN),
               Cmin is min(20, C), Nmin is min(10, Nn),
               (   TC =:= Cmin -> true ; throw(error(quota_compilee(Si, S, L, TC, Cmin), _)) ),
               (   TN >= Nmin -> true ; throw(error(quota_non_compilee(Si, S, L, TN, Nmin), _)) ) )),
    forall(member(L, [en, fr]),
           (   aggregate_all(count, member(unite(_, L, _, partielle, aucune, _), U), P),
               n_pool(T, L, TP), Pmin is min(30, P),
               (   TP >= Pmin -> true ; throw(error(quota_f11(Si, L, TP, Pmin), _)) ),
               aggregate_all(sum(M), ( between(1, 23, S), atome_strate(S, SA),
                                       aggregate_all(count, ( member(unite(_, L, SA, St, _, _), U), St \== compilee ), Nn2),
                                       M is min(10, Nn2) ), SommeCellules),
               aggregate_all(count, ( member(unite(_, L, _, St, _, _), T), St \== compilee ), TNL),
               Borne is SommeCellules + 30,
               (   TNL =< Borne -> true ; throw(error(trop_de_non_compilee(Si, L, TNL, Borne), _)) ) )),
    tirage(U, 20261216, T2), T2 == T.

:- end_tests(tirage_generique).

/* ============================ 7. isolation de strates.pl (§ 3, § 7) ============================ */

chemin_strates(F) :-
    dir_tests(D),
    atomic_list_concat([D, '/../../outils/banc_compilation/strates.pl'], F0),
    absolute_file_name(F0, F).

mentionne(Texte, Mot) :-
    string_lower(Texte, Bas), string_lower(Mot, MotBas),
    once(sub_string(Bas, _, _, _, MotBas)).

interdits(["requetes_index", "definitions_index", "sujets_index", "requetes_iconclass"]).

:- begin_tests(isolation).

test(source_existe_et_est_lisible) :-
    once(chemin_strates(F)), exists_file(F),
    read_file_to_string(F, S, [encoding(utf8)]),
    string_length(S, L), L > 0,
    mentionne(S, "strates_libelle"), !.
test(ne_mentionne_aucun_module_interdit) :-
    chemin_strates(F), read_file_to_string(F, S, [encoding(utf8)]),
    interdits(Mots),
    forall(member(M, Mots),
           (   \+ mentionne(S, M) -> true
           ;   throw(error(module_interdit_mentionne(M), _)) )).
test(le_controle_detecte_une_mention) :-                                   % le détecteur de mention n'est pas vide
    forall(( interdits(Ms), member(M, Ms) ),
           ( format(string(T), ":- use_module(~w).", [M]), mentionne(T, M) )).
test(le_controle_ne_detecte_pas_a_tort) :-
    \+ mentionne(":- use_module(library(lists)).", "requetes_index").

:- end_tests(isolation).
