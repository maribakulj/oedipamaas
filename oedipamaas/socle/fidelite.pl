/*  Les corrections conservatrices de la compilation des libellés (chantier A ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md).

    Décision de la propriétaire du 14/12 : « signaler explicitement comme partielles les compilations dont une perte sémantique
    est démontrée ». Chaque correction RETIRE des conclusions (compilee -> partielle, ou non_prise_en_charge pour C7) et n'en
    ajoute aucune : aucune requête n'est modifiée, aucune notation qui reste compilee ne change. Une perte se démontre par un
    CRITÈRE ÉCRIT ET DÉTERMINISTE (ci-dessous) ; à défaut de reconnaître la construction, on s'abstient (partielle).

    Ce module porte les critères qui ne dépendent pas du graphe de la requête (requetes_iconclass.pl les appelle) :
      C1  union_non_resolue/4        une coordination n'est une union que si la fonction « énumération ou alternative » est reconnue
      C5  contexte_coupe/3           le contexte avant le dernier « : » n'est abandonné que si le terme défini est son hyponyme (K)
      C6  marques_non_representees/3 une exclusion ou un résiduel du libellé n'est pas représenté
      C7  reference_textuelle/2      une tête de libellé qui est un livre suivi de numéros n'est pas prise en charge
      C8, C9  corriger_voisinage/2   (sur l'ensemble des compilations) collision de sœurs, divergence des deux langues
      C10     possessifs_non_lies/4  un déterminant possessif que la suffisante ne lie pas
      C11     groupe_lu_comme_union/4 un groupe (numéral, « together »…) lu comme l'union de ses membres
    et, après la revue ciblée du 14/12 : R3 et R4 (C1 : ellipse, autre langue), R5 (aucun repli silencieux), C13 (C5 : modificateur
    de la tête du contexte). C2 (la couverture ; R1, R2, C12), C3 (le genre) et C4 (le gabarit) sont dans requetes_iconclass.pl, où
    se trouvent leurs données ; leurs énoncés sont donnés ci-dessous avec les autres.

    ----------------------------------------------------------------------------------------------------------------------
    C1 -- CRITÈRE DE RECONNAISSANCE D'UNE UNION (énumération taxonomique ou alternative)
    Une coordination de classes (au moins deux segments après « : », une fois la coordination elliptique complétée) est lue
    comme un « ou » SEULEMENT si les quatre conditions suivantes valent ; sinon raison coordination_non_resolue(Termes) :
      (a) aucun contre-indice lexical dans aucun segment : un possessif (trait Poss=Yes, ou his, her, son, sa, ses, leur…) ;
          « as », « comme », « tant » (en tant que) ; un verbe ou un auxiliaire (VERB, AUX) ; un numéral (NUM, ou un nombre
          dit en lettres) ; une préposition autre que of, de, du, des, d' (with, in, on, à…) ;
      (b) aucun nom propre (PROPN, ou mot à majuscule qui n'est pas le premier du libellé), SAUF si chaque segment n'est qu'un
          nom propre (« Isaiah, Jeremiah ») ; dans ce cas le critère (d1) est exigé, et lui seul (ni (d2) ni (d3)) ;
      (c) le libellé de l'autre langue, s'il existe, a le MÊME nombre de segments bruts (coupés aux seuls séparateurs « , »,
          « ; », and, or, et, ou, sans les heuristiques de jointure : l'étiqueteur se trompe parfois), sans contre-indice (a)
          (« flint and steel » : le français « briquet » n'a qu'un segment) ;
      (d) au moins un indice positif :
            (d1) co-hyponymie dans K : pour toute paire de segments, des sens de leurs têtes (WordNet en anglais, WOLF en
                 français) ont un hyperonyme (ou une classe, pour une instance) commun à DEUX niveaux au plus de chacun, et cet
                 hyperonyme est à quatre niveaux au moins sous la racine (il n'est pas « entity », « object », « person »…) ;
            (d2) mots-clés : chaque segment (ses mots pleins, lemmatisés ou tels quels) est un mot clé d'Iconclass de la
                 notation dans la langue ;
            (d3) l'autre langue existe (et vérifie (c)) : elle énumère aussi.
      (e) pas de paire lexicalisée : « tête1 and tête2 » (« et » en français) n'est pas un mot de K (« cup and saucer »).
    Une union qui ne vérifie pas ces conditions n'est ni reconnue énumération ni alternative : la fonction est ambiguë (coprésence
    « Scylla and Charybdis », composé « flint and steel », thème « Christ and prayer », possession « Mercury and his children »,
    portée de « or » « four or six wings ») et la requête, plus faible que la lecture la plus exigeante, n'est pas exploitable.
      (R3, ellipse) la coordination n'est PAS une union si un segment BRUT (coupé aux seuls séparateurs, avant toute jointure par
          « / » ou « et/ou » : § 6.3, 45B54 fr « réunion de soldats et/ou d'officiers ») commence par une préposition (« de villages » :
          le complément de « noms de villes et de villages » est partagé) ou si un complément introduit par of, de, du, des, d' figure dans
          certains segments mais pas dans tous (« tools and implements of pharmacist » : complément partagé élidé) ;
      (R4, autre langue) le critère (c) vaut aussi pour (e) : si le libellé de l'autre langue a un contre-indice (a) ou une paire
          lexicalisée (e) (« cup and saucer », « cat and mouse »), la coordination n'est pas une union dans cette langue.
      (R5) la lecture de l'autre langue ne se tait pas : seule l'absence avérée du libellé de l'autre langue vaut « absente » ; une
          erreur de lecture est une exception, que requetes_iconclass:compiler/3 rend en detecteur_en_erreur(c1, Exception)
          (compilation partielle).

    C5 -- CONTEXTE AVANT « : »
    Le libellé « contexte: terme, terme » n'abandonne le contexte que si TOUS les termes définis sont, dans K, des hyponymes (ou des
    instances) de la tête de l'un des segments du contexte (« beasts of prey: lion » : lion est sous beast of prey). Un terme sans
    sens dans K, ou sans lien de hyponymie, laisse le contexte exigé et non lu : raison contexte_coupe.
    C13 -- (C5 étendue) la tête du segment de contexte qui justifie l'abandon n'a AUCUN modificateur : ni adjectif (un nom propre
    n'est pas compté comme adjectif), ni adverbe (« together », « ensemble »), ni numéral (NUM ou nombre en lettres), ni complément
    prépositionnel (une préposition dans le segment). Sinon le contexte est exigé et non lu (« the Olympian gods together: Jupiter… »).

    C6 -- toute partie du libellé (partie principale ou de gabarit) qui porte la marque exclusion(_) ou residuel de
    libelles_iconclass:pretraiter/3 : raisons exclusion_non_representee, residuel_non_represente (le langage n'a pas de négation).

    C7 -- le libellé tout entier est un livre de la liste fermée ci-dessous suivi de numéros (éventuellement entre
    parenthèses ; « Exode (2ième part.) : … » n'en est pas un, il décrit) : « Judges 6-12 », « Revelation 1-3 », « Apocalypse 4-5 », « Juges (6-12) ». Raison reference_textuelle, statut non_prise_en_charge (jamais type(judge)).

    C8 -- collision de sœurs (§ 6.2 : monotone, quel que soit leur statut compilee ou partielle) : deux notations de même parent, de même
    langue, qui ont chacune une suffisante, dont les conditions suffisantes
    sont identiques à un renommage des variables et à l'ordre des conjoints/disjoints près, et dont les libellés ne sont pas
    synonymes (les mêmes mots, dans un autre ordre, sont synonymes) : au moins l'une a perdu sa différence (S2). Raison
    collision_de_soeurs(N2), une par sœur en collision. (L'identité syntaxique est une condition SUFFISANTE de l'équivalence que
    décide le comparateur du noyau ; elle en est un sous-ensemble : on ne signale jamais plus que lui.)

    C9 -- divergence des deux langues (§ 6.2 : monotone, quel que soit le statut compilee ou partielle de la jumelle ; la raison va à
    chaque côté) : la même notation, qui a une suffisante dans les deux langues, dont les conditions
    suffisantes diffèrent par : (i) une union d'un côté et une conjonction de l'autre (racine ou / racine et) ; (ii) une relation
    (relation, role, meme) présente d'un seul côté ; (iii) le nombre de variables. L'une au moins est infidèle : les deux sont
    à adjuger. Raison divergence_des_langues.

    C10 -- possessif non lié : le libellé (partie propre ou partie de gabarit) contient un déterminant possessif (trait Poss=Yes ;
    ou his, her, its, their, son, sa, ses, leur, leurs employés comme déterminants : relation de dépendance det, det:poss ou
    nmod:poss) et la suffisante n'a aucun atome relation ou role qui relie la variable du nom possédé à la variable de son POSSESSEUR
    (§ 6.1 et § 6.3). Le possesseur est l'agent ou le sujet de la proposition du possessif (le verbe le plus proche au-dessus du nom
    possédé : son sujet nsubj, nsubj:pass, csubj, ou l'argument agent de son événement) ; à défaut (aucun verbe, aucun sujet, sujet
    sans atome), la tête nominale de la racine du libellé (le mot racine s'il est un nom ou un nom propre, autre que le possédé) ; s'il
    ne se détermine pas, le possessif n'est pas lié. Un meme (apposition : « Eriphyle, his mother ») ne lie pas, ni un role vers l'événement
    (« tuer son père »), ni un lien à une tierce entité (« les idoles de son père » : le père n'est lié qu'aux idoles). La variable d'un nom
    est celle des atomes de la suffisante qui portent ce nom ; un nom sans atome n'a pas de variable : il n'est pas lié.
    Raison possessif_non_lie(Mot), une par possessif.

    C11 -- groupe lu comme une union (branches individu et récit) : la suffisante est une union de noms (un ou de nom, ou un nom à
    plusieurs clés) et le groupe est désigné : par la clé de subdivision de la notation, qui nomme le groupe par une coordination de
    noms (« & », AND, ET comme mots entiers : 11H(JOHN & PAUL), 11H(CRISPIN & CRISPINIAN) ; § 6.3) ; ou par un numéral du libellé (NUM, ou
    un nombre dit en lettres) ou par together, ensemble, all, tous, toutes. Le « nom de subdivision au pluriel » n'est PAS reconnu : il
    n'est pas déterminable avec les données (voir docs, § 7). Raison groupe_lu_comme_union. Un déclenchement sur des clés qui sont des alias d'un même individu (un nombre
    ordinal : « Henry II », « Sixtus II ») est conservateur : accepté et déclaré (§ 6.1).

    R1, R2, C12 (couverture, requetes_iconclass.pl) :
      R1  un titre cité en tête (« 'Feiertagschristus', Christ with… ») n'est du métalangage que s'il va d'un guillemet ouvrant au
          guillemet fermant suivant sans guillemet à l'intérieur, si une virgule le suit et si le premier mot après la virgule
          n'est ni ADP, ni VERB, ni AUX, ni SCONJ, ni CCONJ ; sinon ses mots doivent être couverts (raison non_couvert(Mot)) ;
      R2  un mot à trait d'union n'est couvert par ses parties que si un seul et même atome les couvre toutes ;
      C12 les mots restrictifs (en : only, both, alone, sole, solely, single, one, two ; fr : seul, seule, seuls, seules, seulement,
          uniquement, un, une, deux) ne sont pas de classe fermée au sens de C2 : ils doivent être couverts (en français, « un » et
          « une » seulement si l'étiqueteur les range en NUM : l'article n'est pas visé).

    Les unités déjà partielles, non prises en charge ou invalides ne changent pas (ni statut ni raisons) : l'index avant et après
    ne diffère que par des passages compilee -> partielle ou non_prise_en_charge, avec les raisons ajoutées.
*/
:- module(fidelite, [ union_non_resolue/4, contexte_coupe/3, marques_non_representees/3, reference_textuelle/2,
                      possessifs_non_lies/4, groupe_lu_comme_union/4, mot_restrictif/2,
                      corriger_voisinage/2, canon_requete/2, signature_requete/2, divergence/2 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(pcre)).
:- use_module(library(assoc)).
:- use_module(requetes, []).
:- use_module(definitions, []).
:- use_module(libelles_iconclass, []).
:- use_module(noms_propres, []).
:- use_module(compilation, []).
:- use_module(libelles_iconclass, []).
:- use_module(arbre, []).

% --- les mots -------------------------------------------------------------------------------------------------------------

% un mot plein : alphabétique, ni classe fermée, ni métalangage, ni titre (St., saint)
mot_plein(mot(_, F, _, _, _, _, _, _, _)) :-
    definitions:alphabetique(F), \+ definitions:mot_ferme(F), \+ definitions:metalangage(F), \+ definitions:titre(F).

nom_propre(M) :-
    mot_plein(M), M = mot(I, _, _, C, _, _, _, _, _),
    (   C == 'PROPN' ; I > 1, definitions:propre(M) ), !.

prep_admise(W) :- memberchk(W, [of, de, du, des, 'd\'', 'd’']).

% (a) un contre-indice lexical
contre_mot(M) :-
    M = mot(_, F, _, C, Fs, _, _, _, _), downcase_atom(F, W),
    (   memberchk('Poss'='Yes', Fs)
    ;   memberchk(W, [his, her, hers, its, their, theirs, whose, son, sa, ses, leur, leurs, mon, ma, mes, ton, ta, tes, notre,
                      nos, votre, vos])
    ;   memberchk(W, [as, comme, tant])
    ;   memberchk(C, ['VERB', 'AUX'])
    ;   libelles_iconclass:verbe(M)
    ;   C == 'NUM'
    ;   compilation:nombre_de(W, _)
    ;   C == 'ADP', \+ prep_admise(W)
    ), !.

% --- K ---------------------------------------------------------------------------------------------------------------------

sens_nom(en, W, S) :- wordnet:s(S, _, W, n, _, _).
sens_nom(fr, W, S) :- ressources:wolf(S, W), S // 100000000 =:= 1.

parent_wn(S, P) :- ( wordnet:hyp(S, P) ; wordnet:ins(S, P) ).

% le synset et ses ancêtres à deux niveaux au plus
ancetres2(S, As) :-
    findall(A, ( A = S ; parent_wn(S, P), ( A = P ; parent_wn(P, A) ) ), As0), sort(As0, As).

% la profondeur minimale sous la racine de WordNet (entity)
:- table profondeur_min(_, min).
profondeur_min(100001740, 0).
profondeur_min(S, D) :- parent_wn(S, P), profondeur_min(P, D0), D is D0 + 1.

% les formes sous lesquelles la tête d'un segment se cherche dans K (le lemme du composé, la forme en minuscules, la forme écrite)
formes_de_tete(L, S, Fs) :-
    definitions:tete_segment(L, S, T, _, _), definitions:lemme_de_tete(L, S, T, W),
    T = mot(_, F, _, _, _, _, _, _, _), downcase_atom(F, Fm),
    sort([W, Fm, F], Fs).

sens_des_formes(L, Fs, Ss) :- findall(S, ( member(F, Fs), sens_nom(L, F, S) ), Ss0), sort(Ss0, Ss).

% (d1) deux segments sont proches dans K
proches(Ss1, Ss2) :-
    member(S1, Ss1), ancetres2(S1, A1), member(S2, Ss2), ancetres2(S2, A2),
    member(H, A1), memberchk(H, A2), profondeur_min(H, D), D >= 4, !.

tetes_proches(L, Ss) :-
    maplist(sens_de_segment(L), Ss, Sns),
    \+ ( append(_, [X|R], Sns), member(Y, R), \+ proches(X, Y) ).
sens_de_segment(L, S, Sn) :- formes_de_tete(L, S, Fs), sens_des_formes(L, Fs, Sn), Sn \== [].

% (d2) chaque segment est un mot clé de la notation
mots_cles_separes(N, L, Ss) :-
    findall(K, ( iconclass:mot_cle(N, L, K0), downcase_atom(K0, K1), sans_s_facultatif(K1, K) ), Ks), Ks \== [],
    forall(member(S, Ss), ( variantes_du_segment(L, S, Vs), member(V, Vs), memberchk(V, Ks) )).
sans_s_facultatif(K1, K) :- ( atom_concat(K, '(s)', K1) -> true ; K = K1 ).
variantes_du_segment(L, S, Vs) :-
    findall(W, ( member(M, S), mot_plein(M), definitions:lemme(L, M, W) ), Ws),
    findall(F, ( member(M, S), mot_plein(M), M = mot(_, F0, _, _, _, _, _, _, _), downcase_atom(F0, F) ), Fs),
    Ws \== [],
    atomic_list_concat(Ws, ' ', V1), atomic_list_concat(Fs, ' ', V2), sort([V1, V2], Vs).

% (e) une paire lexicalisée (la langue est explicite : R4 l'applique aussi aux segments de l'autre langue, que la langue
% globale de la compilation ne lit pas)
paire_lexicalisee(L, Ss) :-
    findall(W, ( member(S, Ss), definitions:tete_segment(L, S, T, _, _), lemme_de_tete(L, S, T, W) ), Ws),
    member(A, Ws), member(B, Ws), A \== B,
    ( L == en -> Et = and ; Et = et ), atomic_list_concat([A, Et, B], ' ', P),
    sens_nom(L, P, _), !.

% --- l'autre langue ---------------------------------------------------------------------------------------------------------

% le lemme d'une tête dans la langue L (definitions:lemme_de_tete/4 lit la langue globale de la compilation)
lemme_de_tete(L, S, T, W) :-
    (   definitions:compose(L, S, T, W) -> true ; definitions:lemme(L, T, W) ).

autre(en, fr). autre(fr, en).

% les segments d'un libellé coupés aux seuls séparateurs (« , », « ; », and, or, et, ou), sans les heuristiques de jointure ni
% d'ellipse (l'étiqueteur se trompe parfois : « religieuses » étiqueté adjectif joint les deux segments) ; sans les exemples
segments_bruts(N, L, Ss) :-
    libelles_lus:partie(N, L, 1, _, _, _, Ph), definitions:mots(Ph, Ws0), definitions:defini(Ws0, Ws),
    definitions:segments(Ws, Ss0), exclude(definitions:segment_exemple, Ss0, Ss).

% R5 : seule l'ABSENCE avérée du libellé de l'autre langue vaut « absente » ; une erreur de lecture, ou une lecture qui échoue alors
% que le libellé existe, est une exception (requetes_iconclass:compiler/3 : detecteur_en_erreur(c1, E), compilation partielle)
segments_de_l_autre(N, L, Autre) :-
    autre(L, L2),
    (   \+ libelles_lus:partie(N, L2, 1, _, _, _, _) -> Autre = absente
    ;   segments_bruts(N, L2, Ss2) -> Autre = segments(Ss2)
    ;   throw(error(echec_de_lecture(segments_bruts(N, L2)), context(fidelite:segments_de_l_autre/3, 'le libellé existe mais sa lecture échoue')))
    ).

% --- C1 --------------------------------------------------------------------------------------------------------------------

% union_non_resolue(+N, +L, +Segments, -Termes) : la coordination de ces segments n'est pas reconnue (échec si elle l'est)
union_non_resolue(N, L, Ss, Termes) :-
    Ss = [_, _|_],
    maplist(terme_du_segment, Ss, Termes),
    \+ union_reconnue(N, L, Ss).

terme_du_segment(S, T) :-
    findall(W, ( member(mot(_, F, _, _, _, _, _, _, _), S), downcase_atom(F, W) ), Ws), atomic_list_concat(Ws, ' ', T).

union_reconnue(N, L, Ss) :-
    \+ ellipse(Ss),                                                                                % R3
    \+ preposition_en_tete_brute(N, L),                                                            % R3 (§ 6.3) : sur les segments bruts
    \+ ( member(S, Ss), member(M, S), contre_mot(M) ),                                              % (a)
    noms_propres(Ss, Noms),                                                                        % (b)
    segments_de_l_autre(N, L, Autre),                                                              % (c)
    (   Autre = absente -> true
    ;   Autre = segments(Ss2), segments_bruts(N, L, Ss1), length(Ss1, K), length(Ss2, K),
        \+ ( member(S2, Ss2), member(M2, S2), contre_mot(M2) ),
        autre(L, L2), \+ paire_lexicalisee(L2, Ss2)                                                % R4 : (e) dans l'autre langue
    ),
    \+ paire_lexicalisee(L, Ss),                                                                   % (e)
    (   Noms == oui -> tetes_proches(L, Ss)                                                         % (d1) seul
    ;   Autre = segments(_) -> true                                                                % (d3)
    ;   tetes_proches(L, Ss) -> true                                                                % (d1)
    ;   mots_cles_separes(N, L, Ss)                                                                % (d2)
    ), !.

% R3 (§ 6.3) : la préposition en tête d'un segment se cherche sur les segments BRUTS (coupés aux seuls séparateurs, avant toute jointure par
% joindre_sans_nom/2) : « réunion de soldats et/ou d'officiers » coupe en [réunion de soldats], [/], [d' officiers], et la jointure du
% segment sans nom « / » au suivant cache la préposition. Sans libellé de cette langue, il n'y a rien à chercher ; un libellé qui existe mais
% dont la lecture échoue est une exception (R5), non un repli.
preposition_en_tete_brute(N, L) :-
    libelles_lus:partie(N, L, 1, _, _, _, _),
    (   segments_bruts(N, L, Raw) -> true
    ;   throw(error(echec_de_lecture(segments_bruts(N, L)), context(fidelite:preposition_en_tete_brute/2, 'le libellé existe mais sa lecture échoue')))
    ),
    member([mot(_, _, _, 'ADP', _, _, _, _, _)|_], Raw), !.

% R3 : une ellipse. Un segment qui commence par une préposition (« de villages »), ou un complément introduit par of, de, du, des,
% d' dans certains segments mais pas dans tous (le complément partagé est élidé dans les autres)
ellipse(Ss) :-
    (   member([mot(_, _, _, 'ADP', _, _, _, _, _)|_], Ss)
    ;   member(S1, Ss), a_complement_de(S1), member(S2, Ss), \+ a_complement_de(S2)
    ), !.
a_complement_de(S) :- member(mot(_, F, _, _, _, _, _, _, _), S), downcase_atom(F, W), prep_admise(W), !.

% (b) non : aucun nom propre ; oui : tous les segments ne sont que des noms propres ; échec sinon
noms_propres(Ss, Noms) :-
    (   \+ ( member(S, Ss), member(M, S), nom_propre(M) ) -> Noms = non
    ;   forall(member(S, Ss), nom_seul(S)) -> Noms = oui
    ).
nom_seul(S) :- findall(M, ( member(M, S), mot_plein(M) ), Ms), Ms \== [], forall(member(M, Ms), nom_propre(M)).

% --- C5 --------------------------------------------------------------------------------------------------------------------

% contexte_coupe(+L, +MotsDuLibelle, +SegmentsDefinis) : le libellé a un contexte avant le dernier « : » et il n'est pas impliqué
contexte_coupe(L, Ws0, Ss) :-
    append(Av, [mot(_, ':', _, _, _, _, _, _, _)|D0], Ws0), \+ memberchk(mot(_, ':', _, _, _, _, _, _, _), D0), !,
    include(mot_plein, Av, Pleins), Pleins \== [],
    definitions:segments(Av, CSs),
    % C13 : seule une tête sans modificateur justifie l'abandon du contexte
    findall(Sens, ( member(CS, CSs), tete_sans_modificateur(L, CS),
                    formes_de_tete(L, CS, Fs), sens_des_formes(L, Fs, Sens), Sens \== [] ), Contextes),
    \+ (   Ss \== [],
           forall(member(S, Ss),
                  (   formes_de_tete(L, S, Fs), sens_des_formes(L, Fs, Sd), Sd \== [],
                      member(Sc, Contextes), member(A, Sc), member(B, Sd), compilation:sous_sens(B, A) ))).

% C13 : la tête du segment n'a aucun modificateur : adjectif (un nom propre n'en est pas un), adverbe, numéral (NUM ou nombre en lettres),
% complément prépositionnel (une préposition dans le segment)
tete_sans_modificateur(L, CS) :-
    definitions:tete_segment(L, CS, T, _, _),
    \+ ( member(M, CS), M \== T, modificateur(M) ).
modificateur(mot(_, _, _, C, _, _, _, _, _)) :- memberchk(C, ['ADJ', 'ADV', 'NUM', 'ADP']), !.
modificateur(mot(_, F, _, _, _, _, _, _, _)) :- downcase_atom(F, W), compilation:nombre_de(W, _), !.

% --- C6 --------------------------------------------------------------------------------------------------------------------

marques_non_representees(N, L, Rs) :-
    findall(R, ( libelles_lus:partie(N, L, _, _, _, Ms, _),
                 (   member(exclusion(_), Ms), R = exclusion_non_representee
                 ;   memberchk(residuel, Ms), R = residuel_non_represente ) ), Rs0),
    sort(Rs0, Rs).

% --- C7 --------------------------------------------------------------------------------------------------------------------

% la liste fermée des livres : la Bible (canon et deutérocanoniques), en anglais et en français
livres([ 'Genesis', 'Exodus', 'Leviticus', 'Numbers', 'Deuteronomy', 'Joshua', 'Judges', 'Ruth', 'Samuel', 'Kings', 'Chronicles',
         'Ezra', 'Nehemiah', 'Tobit', 'Judith', 'Esther', 'Maccabees', 'Job', 'Psalms', 'Psalm', 'Proverbs', 'Ecclesiastes',
         'Wisdom', 'Sirach', 'Ecclesiasticus', 'Isaiah', 'Jeremiah', 'Lamentations', 'Baruch', 'Ezekiel', 'Daniel', 'Hosea',
         'Joel', 'Amos', 'Obadiah', 'Jonah', 'Micah', 'Nahum', 'Habakkuk', 'Zephaniah', 'Haggai', 'Zechariah', 'Malachi',
         'Matthew', 'Mark', 'Luke', 'John', 'Acts', 'Romans', 'Corinthians', 'Galatians', 'Ephesians', 'Philippians',
         'Colossians', 'Thessalonians', 'Timothy', 'Titus', 'Philemon', 'Hebrews', 'James', 'Peter', 'Jude', 'Revelation',
         'Apocalypse',
         'Genèse', 'Exode', 'Lévitique', 'Nombres', 'Deutéronome', 'Josué', 'Juges', 'Rois', 'Chroniques', 'Esdras',
         'Néhémie', 'Tobie', 'Maccabées', 'Psaumes', 'Proverbes', 'Ecclésiaste', 'Sagesse', 'Siracide', 'Isaïe', 'Jérémie',
         'Ézéchiel', 'Osée', 'Joël', 'Abdias', 'Jonas', 'Michée', 'Habacuc', 'Sophonie', 'Aggée', 'Zacharie', 'Malachie',
         'Matthieu', 'Marc', 'Luc', 'Jean', 'Actes', 'Romains', 'Corinthiens', 'Galates', 'Éphésiens', 'Philippiens',
         'Colossiens', 'Thessaloniciens', 'Timothée', 'Tite', 'Philémon', 'Hébreux', 'Jacques', 'Pierre' ]).

% Le libellé lu (libelles_lus:partie/7) : « Judges 6-12 » en entier, ou « Juges » dont les numéros étaient entre parenthèses
% (« Juges (6-12) » : la parenthèse « 6-12 » est une marque facultatif(_) ou numero(_)). Un libellé qui continue
% (« Exode (2ième part.) : la marche d'Israël… ») décrit, il n'est pas une référence.
reference_textuelle(N, L) :-
    libelles_lus:partie(N, L, 1, _, Net, Ms, _),
    livres(Ls), atomic_list_concat(Ls, '|', Alt),
    atomic_list_concat(['^(?:[1-3] ?)?(?:', Alt, ')'], Tete),
    (   atomic_list_concat([Tete, '\\.? +[0-9]+(?:[-:,.][0-9]+)*$'], Re1), re_match(Re1, Net)
    ;   atomic_list_concat([Tete, '$'], Re2), re_match(Re2, Net),
        (   member(numero(_), Ms)
        ;   member(facultatif(C), Ms), re_match("^[0-9]+(?:[-:,.][0-9]+)*$", C) )
    ), !.

% --- C10 ------------------------------------------------------------------------------------------------------------------

% possessifs_non_lies(+N, +L, +Suffisante, -Mots) : les déterminants possessifs du libellé (partie propre et parties de gabarit) dont
% le nom possédé n'est lié par aucun atome relation ou role de la suffisante à la variable de son possesseur (§ 6.1, § 6.3 : voir
% lie_directement/3 et possesseurs/6 ; Mots : triés, sans doublon ; [] si aucun). La variable du nom possédé est celle des atomes type,
% evenement, nom de la suffisante qui portent ce nom (lemme, forme, singulier) ; sans atome, le nom n'a pas de variable : il n'est pas lié.
possessifs_non_lies(N, L, F, Ws) :-
    libelles_iconclass:morphologie_exigee,                                  % R5 (§ 6.3) : sans morphologie, l'exception du § 6.1
    requetes:atomes(F, As0), findall(A, member(_-A, As0), As),
    findall(W, ( partie_lue(N, L, Ph), member(phrase(Ms), Ph), member(M, Ms), possessif(M, W),
                 \+ nom_possede_lie(L, Ms, M, As) ), Ws0),
    sort(Ws0, Ws).

% les parties du libellé que la compilation lit : la partie propre et les parties de gabarit (aspects)
partie_lue(N, L, Ph) :-
    libelles_lus:partie(N, L, R, O, Net, _, Ph),
    (   R == 1 -> true ; O == gabarit, \+ definitions:lettres_doublees(Net) ).

% un déterminant possessif : le trait Poss=Yes ; ou l'un des mots de la liste, employé comme déterminant (his, her, its, their, son,
% sa, ses, leur, leurs : « her » objet, « son » nom ou « leur » pronom n'en sont pas)
possessif(mot(_, F, _, _, Fs, _, Dep, _, _), W) :-
    downcase_atom(F, W),
    (   memberchk('Poss'='Yes', Fs)
    ;   memberchk(W, [his, her, its, their, son, sa, ses, leur, leurs]), memberchk(Dep, [det, 'det:poss', 'nmod:poss'])
    ), !.

nom_possede_lie(L, Ms, M, As) :-
    arg(6, M, Hid), Hid > 0, member(Mh, Ms), arg(1, Mh, Hid),
    findall(E, ( formes_du_mot(L, Mh, Fs), member(A, As), porte_le_nom(A, Fs, E) ), Es0), sort(Es0, Es), Es \== [],
    possesseurs(L, Ms, Mh, As, Es, Ps),
    member(E, Es), member(P, Ps), E \== P, lie_directement(As, E, P), !.

formes_du_mot(L, Mh, Fs) :-
    Mh = mot(_, F, _, _, _, _, _, _, _), downcase_atom(F, Fm),
    findall(X, ( definitions:lemme(L, Mh, W), ( X = W ; singulier(L, W, X) ) ), Xs),
    sort([Fm|Xs], Fs).
singulier(en, W, S) :- ( atom_concat(R, ies, W), atom_concat(R, y, S) ; atom_concat(S, es, W) ; atom_concat(S, s, W) ).
singulier(fr, W, S) :- ( atom_concat(R, aux, W), atom_concat(R, al, S) ; atom_concat(S, s, W) ; atom_concat(S, x, W) ), S \== ''.

porte_le_nom(type(E, T), Fs, E) :- atom(T), mots_du_terme(T, Ws), member(F, Fs), memberchk(F, Ws), !.
porte_le_nom(evenement(E, T), Fs, E) :- atom(T), mots_du_terme(T, Ws), member(F, Fs), memberchk(F, Ws), !.
porte_le_nom(nom(E, Ks), Fs, E) :- member(K, Ks), mots_du_terme(K, Ws), member(F, Fs), noms_propres:normaliser_nom(F, Fu), memberchk(Fu, Ws), !.
mots_du_terme(X, Ms) :- split_string(X, " -'’", " -'’", Ps), exclude(==(""), Ps, Ps1), maplist(atom_string, Ms, Ps1).

% § 6.1 et § 6.3 : le possédé est LIÉ seulement si un atome relation ou role relie SA variable à celle de son POSSESSEUR. Un meme
% (apposition : « Eriphyle, his mother ») ne lie pas ; un role qui rattache le possédé à l'événement (« tuer son père » : role(e,
% patient, père)) non plus, ni une relation qui ne va pas au possesseur (« les idoles de son père » : le père n'est lié qu'aux idoles).
%
% Le possesseur (§ 6.3) est l'agent ou le sujet de la proposition du possessif : la proposition est celle du verbe le plus proche au-dessus
% du nom possédé dans l'arbre de dépendances ; son sujet est son mot nsubj, nsubj:pass ou csubj (autre que le nom possédé), son agent est
% l'argument role(E, agent, X) de l'événement que porte ce verbe. Si cela ne désigne aucune variable autre que celles du possédé (pas de
% verbe, pas de sujet, sujet pronominal sans atome), le possesseur est la tête nominale de la racine du libellé (le mot racine s'il est
% un nom ou un nom propre, autre que le possédé) ; sinon il n'est pas déterminé et le possessif n'est pas lié. Aucune fermeture par meme :
% la variable du possesseur est celle des atomes qui portent son nom (même règle que pour le possédé).
possesseurs(L, Ms, Mh, As, Es, Ps) :-
    (   verbe_de_la_proposition(Ms, Mh, V)
    ->  findall(P, ( sujet_de(Ms, V, Mh, S), formes_du_mot(L, S, Fs), member(A, As), porte_le_nom(A, Fs, P) ), Ps1),
        formes_du_mot(L, V, Fv),
        findall(X, ( member(A, As), A = evenement(_, _), porte_le_nom(A, Fv, E0),
                     member(role(E1, agent, X), As), E1 == E0 ), Ps2),
        append(Ps1, Ps2, Ps3)
    ;   Ps3 = []
    ),
    findall(P, ( member(P, Ps3), \+ memberchk_eq(P, Es) ), Ps4),
    (   Ps4 \== [] -> sort(Ps4, Ps)
    ;   racine_nominale(Ms, Mh, R)
    ->  findall(P, ( formes_du_mot(L, R, Fr), member(A, As), porte_le_nom(A, Fr, P), \+ memberchk_eq(P, Es) ), Ps5), sort(Ps5, Ps)
    ;   Ps = []
    ).

memberchk_eq(X, [Y|Ys]) :- ( X == Y -> true ; memberchk_eq(X, Ys) ).    % (échoue sur la liste vide)

% le verbe le plus proche au-dessus d'un mot (au plus 50 niveaux : les arbres sont acycliques, la borne protège d'une donnée mal formée)
verbe_de_la_proposition(Ms, M, V) :- verbe_au_dessus(Ms, M, V, 0).
verbe_au_dessus(Ms, M, V, D) :-
    D < 50, arg(6, M, H), H > 0, member(P, Ms), arg(1, P, H), !,
    (   arg(4, P, 'VERB') -> V = P ; D1 is D + 1, verbe_au_dessus(Ms, P, V, D1) ).

sujet_de(Ms, V, Mh, S) :-
    arg(1, V, Vid), member(S, Ms), S \== Mh, arg(6, S, Vid), arg(7, S, D), memberchk(D, [nsubj, 'nsubj:pass', csubj, 'csubj:pass']).

racine_nominale(Ms, Mh, R) :-
    member(R, Ms), R \== Mh, arg(7, R, root), arg(4, R, C), memberchk(C, ['NOUN', 'PROPN']), !.

lie_directement(As, E, P) :-
    member(A, As), ( A = relation(X, _, Y) ; A = role(X, _, Y) ),
    ( X == E, Y == P ; X == P, Y == E ), !.

% --- C11 -------------------------------------------------------------------------------------------------------------------

% groupe_lu_comme_union(+N, +L, +Type, +Suffisante) : branches individu et récit ; la suffisante est une union de noms (un ou de nom,
% ou un nom à plusieurs clés) et le groupe est désigné, soit (§ 6.3) par la clé de subdivision de la notation, qui nomme le groupe par
% une coordination de noms (« & », AND, ET comme mots entiers : 11H(JOHN & PAUL), 11H(CRISPIN & CRISPINIAN) ; ANDREW, AMAND ne sont
% pas des coordinations), soit par le libellé, qui le désigne par un numéral (NUM, ou un nombre dit en lettres) ou par together,
% ensemble, all, tous, toutes. (Le pluriel du nom de la subdivision n'est pas reconnu : voir l'en-tête.)
groupe_lu_comme_union(N, L, Type, F) :-
    memberchk(Type, [individu, recit]),
    union_de_noms(F),
    (   cle_de_subdivision_coordonnee(N) -> true
    ;   libelles_lus:partie(N, L, 1, _, _, _, Ph), member(phrase(Ms), Ph), member(M, Ms), designe_le_groupe(M)
    ), !.

% une clé de subdivision (entre parenthèses dans la notation) qui contient « & », AND ou ET comme mot entier
cle_de_subdivision_coordonnee(N) :-
    atomic_list_concat([_|Ps], '(', N), member(P, Ps),
    (   sub_atom(P, B, _, _, ')') -> sub_atom(P, 0, B, _, K) ; K = P ),
    atomic_list_concat(Ws, ' ', K), member(W, Ws), memberchk(W, ['&', 'AND', 'ET']), !.

union_de_noms(F) :-
    (   union_de_noms_(F) ; F = et(Fs), member(X, Fs), union_de_noms_(X) ), !.
union_de_noms_(nom(_, [_, _|_])).
union_de_noms_(ou(Fs)) :- Fs = [_, _|_], forall(member(X, Fs), X = nom(_, _)).

designe_le_groupe(mot(_, F, _, C, _, _, _, _, _)) :-
    downcase_atom(F, W),
    (   C == 'NUM' ; compilation:nombre_de(W, _) ; memberchk(W, [together, ensemble, all, tous, toutes]) ), !.

% --- C12 -------------------------------------------------------------------------------------------------------------------

% mot_restrictif(+L, +Mot) : les mots restrictifs que C2 ne tient plus pour de classe fermée (ils doivent être couverts). En français,
% « un » et « une » n'en sont que si l'étiqueteur les range en NUM (l'article, DET, n'est pas visé) ; en anglais « one » l'est toujours.
mot_restrictif(L, mot(_, F, _, C, _, _, _, _, _)) :-
    downcase_atom(F, W),
    (   L == en -> memberchk(W, [only, both, alone, sole, solely, single, one, two])
    ;   L == fr -> ( memberchk(W, [seul, seule, seuls, seules, seulement, uniquement, deux]) ; memberchk(W, [un, une]), C == 'NUM' )
    ), !.

% --- C8, C9 : sur l'ensemble des compilations -----------------------------------------------------------------------------

% canon_requete(+F, -Cle) : la formule à un renommage des variables et à l'ordre des conjoints/disjoints près
canon_requete(F, Cle) :-
    trier(F, T), renommer(T, [], _, Cle).
trier(F, T) :-
    (   ( F = et(Fs) ; F = ou(Fs) )
    ->  F =.. [Op|_], maplist(trier, Fs, Ts0), maplist([X, K-X]>>effacer(X, K), Ts0, Ps), msort(Ps, Ps1), pairs_values(Ps1, Ts),
        T =.. [Op, Ts]
    ;   T = F
    ).
effacer(T, E) :- ( T = v(_) -> E = v ; compound(T) -> T =.. [Fn|As], maplist(effacer, As, Es), E =.. [Fn|Es] ; E = T ).
% les variables numérotées dans l'ordre de leur première rencontre
renommer(T, M0, M, R) :-
    (   T = v(X) -> ( memberchk(X-I, M0) -> R = v(I), M = M0 ; length(M0, I), R = v(I), M = [X-I|M0] )
    ;   compound(T) -> T =.. [Fn|As], foldl([A, M1-Rs0, M2-Rs1]>>( renommer(A, M1, M2, Ra), append(Rs0, [Ra], Rs1) ), As, M0-[], M-Rs),
        R =.. [Fn|Rs]
    ;   R = T, M = M0
    ).

% la signature de structure d'une condition suffisante (C9)
signature_requete(F, sig(Genre, NV, Rel)) :-
    (   F = ou(_) -> Genre = ou ; F = et(_) -> Genre = et ; Genre = atome ),
    requetes:variables(F, Vs), length(Vs, NV),
    requetes:atomes(F, As),
    (   member(_-A, As), functor(A, P, _), memberchk(P, [relation, role, meme]) -> Rel = oui ; Rel = non ).

divergence(F1, F2) :-
    signature_requete(F1, sig(G1, V1, R1)), signature_requete(F2, sig(G2, V2, R2)),
    (   memberchk(G1-G2, [ou-et, et-ou]) ; R1 \== R2 ; V1 =\= V2 ), !.

% libellés synonymes : les mêmes mots (minuscules, sans ponctuation), dans un ordre quelconque
mots_du_libelle(N, L, Ws) :-
    iconclass:libelle(N, L, T), downcase_atom(T, T1),
    split_string(T1, " \t,;:.()'’\"-/~", " \t,;:.()'’\"-/~", Ps), exclude(==(""), Ps, Ps1), msort(Ps1, Ws).
non_synonymes(N1, N2, L) :-
    (   mots_du_libelle(N1, L, W1), mots_du_libelle(N2, L, W2) -> W1 \== W2 ; true ).

% corriger_voisinage(+Compilations0, -Compilations) : C8 et C9 sur la liste de compilation/8. Les deux se décident sur l'état
% de l'ensemble avant C8 et C9 (l'ordre des deux est sans effet) ; une compilee devient partielle, une partielle reçoit la raison en plus.
corriger_voisinage(Cs0, Cs) :-
    % § 6.2 : C8 et C9 sont monotones : toute compilation qui a une suffisante (compilee ou partielle) y prend part ; non_prise_en_charge
    % (aucune suffisante) et invalide n'y prennent pas part
    findall((N-L)-F, ( member(compilation(N, L, _, requete(_, F), _, St, _, _), Cs0), memberchk(St, [compilee, partielle]) ), Pleines0),
    sort(1, @=<, Pleines0, Pleines1), remove_dups_cle(Pleines1, Pleines),       % l'index a des lignes en double (même N, même langue)
    list_to_assoc(Pleines, Assoc),
    % C9
    findall((N-L)-divergence_des_langues,
            ( member((N-en)-Fen, Pleines), get_assoc(N-fr, Assoc, Ffr), divergence(Fen, Ffr), member(L, [en, fr]) ), A9),
    % C8 : par (parent, langue, clé canonique)
    findall(k(P, L, Cle)-N,
            ( member((N-L)-F, Pleines), once(arbre:parent(N, P)), canon_requete(F, Cle) ), Ks0),
    keysort(Ks0, Ks), group_pairs_by_key(Ks, Groupes),
    findall((N-L)-collision_de_soeurs(N2),
            ( member(k(_, L, _)-Ns, Groupes), Ns = [_, _|_], member(N, Ns), member(N2, Ns), N \== N2, non_synonymes(N, N2, L) ), A8),
    append(A9, A8, As0), keysort(As0, As), group_pairs_by_key(As, Ajouts),
    list_to_assoc(Ajouts, AjA),
    maplist(appliquer(AjA), Cs0, Cs).

% une seule ligne par clé (la première)
remove_dups_cle([], []).
remove_dups_cle([K-V|T], [K-V|R]) :- drop_cle(K, T, T1), remove_dups_cle(T1, R).
drop_cle(K, [K1-_|T], R) :- K1 == K, !, drop_cle(K, T, R).
drop_cle(_, T, T).

appliquer(AjA, compilation(N, L, T, S, Ne, St, Rs, Fa), C) :-
    memberchk(St, [compilee, partielle]),
    get_assoc(N-L, AjA, Rajoutes), !,
    sort(Rajoutes, Rs1), findall(R, ( member(R, Rs1), \+ memberchk(R, Rs) ), Rs2), append(Rs, Rs2, Rs3),
    C = compilation(N, L, T, S, Ne, partielle, Rs3, Fa).
appliquer(_, C, C).
