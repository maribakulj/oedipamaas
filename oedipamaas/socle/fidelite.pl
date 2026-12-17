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
      C14     corriger_defauts/2     (sur l'ensemble, après C8 et C9) une ligne (notation, langue) dont le libellé est un défaut établi
                                     de la ressource (registre des défauts : defauts_ressource.pl de la base)
      C15 à C19  corriger_lot2/2     (sur l'ensemble, après C14) les pertes démontrées que C1 à C14 laissent passer : négation de modificateur,
                                     génitif lu comme identité, absolue lue comme apposition, repère temporel perdu, adversaire mal rattaché
      C20, C21   corriger_lot3/2     (sur l'ensemble, après le lot 2) la relation généralisée en rôle : une préposition de lieu_case/1 ou d'instrument_case/1 effacée par
                                     role(_, lieu|instrument, _) (relation_generalisee(Prep, Role) ; C21 derrière l'interrupteur interrupteur_detecteur(c21, _))
      C22, C23, L3-14  corriger_lot3_suite/2  (sur l'ensemble, après corriger_lot3/2) le génitif d'un nom d'action (C22 : base de C* calculée sur les ressources), la suffisante insatisfiable (C23),
                                     les paires communes (meme entre deux types sans nom) : identite_hors_domaine(X, Y) hors du domaine D, renforcement_non_inscrit(variantes_virgule) dans D (L3-14)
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

    C14 -- défaut de la ressource (docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 8). Le registre des défauts de la ressource
    Iconclass, tiré par outils/requetes/defauts_ressource.pl dans BASE/defauts_ressource.pl (module defauts_ressource), donne des
    lignes (notation, langue) dont le LIBELLÉ est un défaut établi (erreur_confirmee, erreur_de_langue, erreur_de_traduction ; ni les
    anomalies suspectées, ni les ambiguïtés, ni les divergences) : libellé d'une autre notation, libellé dans une autre langue, traduction
    fautive. Une compilation qui serait compilee pour une telle ligne est lue sur un texte qui ne décrit pas la notation : elle devient
    partielle, avec une raison defaut_de_ressource(Id) par entrée du registre. Les données de la ressource ne sont pas corrigées.
    Point d'application : APRÈS corriger_voisinage/2, ligne par ligne (corriger_defauts/2), jamais dans compiler/3 ni avant C8 et C9 : une
    ligne est changée si et seulement si elle porte un défaut ; aucune autre (ni la jumelle de l'autre langue, ni une sœur) ne change de
    statut, puisque la décision ne dépend que de la ligne et du registre, et que C8 et C9 ont déjà décidé sur l'état d'avant C14.

    ----------------------------------------------------------------------------------------------------------------------
    LOT 2 -- C15 à C19 (SPEC_LOT2_DETECTEURS.md ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 10). Cinq détecteurs, une raison chacun, qui retiennent
    des lignes dont la perte de sens est démontrée. Ils lisent Q_s (ses atomes) et la lecture du libellé (celle que lit le compilateur : requetes_iconclass:lecture_corrigee/3, partie 1 de libelles_lus:partie/7 corrigée par analyse_corrigee, P-8 : phrases, rang,
    forme, lemme, étiquette, tête, dépendance) ; ils n'emploient pas K ; ils ne changent ni Q_s ni Q_n ; ils s'appliquent après C14, à toute ligne qui a une
    suffisante (compilee ou partielle ; C-1 : une ligne déjà partielle reçoit aussi la raison ; P-7 : une non_prise_en_charge qui a une requête aussi, son statut ne change pas). Positions : celles de la lecture ; le lien entre une variable de
    Q_s et son mot est le NOM de la variable (e_P_I, v_P_I : phrase P, rang I), seule dépendance aux noms, déclarée et gardée par test (position_de_variable/3).
      C15 negation_de_modificateur(Mot)       « non » (ADV) ou « not » (PART) dont la tête a pour lemme Mot, lemme exigé positivement par un atome type(_, Mot) ou
                                              propriete(_, Mot) de Q_s : le langage n'a pas de négation, le sens est inversé.
      C16 genitif_lu_comme_identite(X, Y)     un meme(X, Y), X et Y pris dans l'ordre du libellé (P-3), X précédant Y dans la même phrase, sans ponctuation entre eux, le premier mot avant Y (déterminants autres
                                              que du et des, adjectifs, numéraux sautés) étant de, d', du, des ou of, sans relation ni role entre X et Y (dans un sens
                                              ou dans l'autre), et dont le mot de X (lemme ou forme) n'est pas dans la liste appositive fermée {ville, cité, île, mont,
                                              montagne, royaume, pays, terre, fleuve, rivière, nom, ordre, mois, city, island, mount, kingdom, land, river, name, order,
                                              month} : un complément en « de » lu comme une identité (« la mort du Pharaon »).
      C17 absolue_lue_comme_apposition(X, Y)  un meme(X, Y), X et Y pris dans l'ordre du libellé (P-10), où Y suit une virgule (déterminants sautés) et a un dépendant nominal, introduit par à, au, aux ou in, dont le
                                              lemme est dans {main, cou, tête, bras, épaule, pied, dos, hand, neck, head, arm, shoulder, foot, back} (« St Marc, une corde au cou »).
      C18 repere_temporel_perdu(Mot)          une préposition (ADP, SCONJ) du libellé, fr : après, avant, pendant, durant, lors, depuis, jusqu' (forme ou lemme jusque, P-5) ; en : after, during, while,
                                              since, until, sans forme ni lemme (casse et accents non comptés, P-1) parmi les relation(_, R, _) de Q_s ; en anglais « before » seulement si le libellé français de la même
                                              notation a « avant » ou « après » étiqueté ADP (le « before » spatial n'est pas retenu).
      C19 adversaire_mal_rattache(X, Y)       un relation(X, against|contre, Y) où X n'a ni type ni evenement, est l'objet d'un génitif relation(H, of|de|du|des|'s, X) ou
                                              d'un role(E, _, X) dont la tête H (ou E) précède X, sans relation ni role de H (ou E) à Y : l'adversaire se rattache au complément et non à la tête.
    Une exception ou un échec d'un détecteur donne detecteur_en_erreur(c15..c19, E) ou detecteur_en_echec(c15..c19) : la ligne est partielle, jamais un repli silencieux.

    Les unités déjà partielles, non prises en charge ou invalides ne changent pas (ni statut ni raisons) : l'index avant et après
    ne diffère que par des passages compilee -> partielle ou non_prise_en_charge, avec les raisons ajoutées (C8, C9 et C15 à C19 ajoutent aussi leur raison
    à une partielle, sans changer son statut).

    LOT 1 DE RÉCUPÉRATION CONSTRUCTIVE (chantier A ; SPEC_LOT1.md, D-R0-éq) : une garde dont le critère écrit montre qu'elle ne signale
    aucune perte est LEVÉE sur un sous-ensemble fermé. Q_s et Q_n ne changent sur aucune ligne ; seuls le statut et les raisons des lignes
    visées changent. Une ligne dont la garde est levée repasse par TOUS les détecteurs (C1 à C13, R1 à R5, puis C8, C9 et C14 sur l'ensemble) :
    elle ne devient compilee que si aucune raison ne reste. Elle porte alors la note recuperee(Regle) (analyse_corrigee:note/1 : une note ne
    change pas le statut). Seule L11s est retenue ; F1-a (renvoi biblique sans verset) n'est pas retenue (docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 9).
      L11s verbe_seul/3, lever_verbes_seuls/3   (sur l'ensemble, dans corriger_voisinage/2,3) la garde evenement_sans_participant(V)
           n'est pas émise quand le libellé tout entier est un seul verbe au gérondif (en) ou à l'infinitif (fr), que la suffisante est
           exactement evenement(v(V), Lemme) (B1 à B3, par ligne) et qu'aucune autre notation de même langue qui a une suffisante
           (compilee ou partielle) n'a la même (B4, sur l'ensemble : un verbe nu prend son sens du contexte de la notation).
           Note recuperee(l11_verbe_seul).
*/
:- module(fidelite, [ union_non_resolue/4, contexte_coupe/3, marques_non_representees/3, reference_textuelle/2,
                      possessifs_non_lies/4, groupe_lu_comme_union/4, mot_restrictif/2,
                      corriger_voisinage/2, corriger_voisinage/3, corriger_defauts/2, registre_des_defauts_charge/0,
                      verbe_seul/3, candidats_l11s/2, lever_verbes_seuls/3, sans_recuperation/2, params_de_l_empreinte/2,
                      charger_registre_de_la_base/1, charger_registre_fichier/1, registre_absent_declare/0,
                      canon_requete/2, signature_requete/2, divergence/2,
                      corriger_lot2/2, raisons_lot2/4, negation_de_modificateur/4, genitif_lu_comme_identite/4,
                      absolue_lue_comme_apposition/4, repere_temporel_perdu/4, adversaire_mal_rattache/4,
                      position_de_variable/3, atomes_sans_position/2,
                      corriger_lot3/2, raisons_lot3/4, relation_generalisee_lieu/4, relation_generalisee_instrument/4,
                      relation_generalisee_lieu_sur/3, relation_generalisee_instrument_sur/3,
                      detecteurs_lot3/1, interrupteur_detecteur/2, atomes_sans_preposition/2,
                      corriger_lot3_suite/2, raisons_lot3_suite/2, detecteurs_lot3_suite/1,
                      genitif_de_nom_d_action/4, cstar_tete/2, cstar_drapeaux/5, c22_ressources_accessibles/0,
                      suffisante_insatisfiable/4, decision_variantes_virgule/4, paires_communes/2,
                      dans_l_ordre_du_libelle/4, atomes_de_la_formule/2, jetons_avec_traits/2, lecture_avec_traits/3,
                      base_de_dependance/2, nombre_de_meme/3 ]).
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
:- use_module(interpretation, []).          % lieu_case/1, instrument_case/1 (lot 3 : C20, C21)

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
% Elle ne lève JAMAIS la garde L11s du lot 1 : B4 porte sur l'univers global, qu'une liste quelconque ne garantit pas (corriger_voisinage/3).
corriger_voisinage(Cs0, Cs) :- c8_c9(Cs0, Cs).

% corriger_voisinage(+Compilations0, +Univers, -Compilations) : la levée de la garde L11s (lever_verbes_seuls/3) AVANT C8 et C9, qui ne dépendent
% que de la suffisante (inchangée), puis C8 et C9. Univers : [] quand Compilations0 est elle-même l'univers de B4, c'est-à-dire TOUTES les lignes de
% l'index (compiler_tout.pl sans LIMITE : l'index en construction, avant la levée) ; la liste des lignes de l'index de la base chargé qui n'y
% figurent pas (compiler_avec_voisins/3, qui ne compile que les voisines) ; indisponible quand l'univers n'est pas garanti (index non chargé, ou
% partiel : LIMITE) : aucune levée, journalisée.
corriger_voisinage(Cs00, Univers, Cs) :-
    lever_verbes_seuls(Cs00, Univers, Cs0),
    c8_c9(Cs0, Cs).

c8_c9(Cs0, Cs) :-
    % § 6.2 : C8 et C9 sont monotones : toute compilation qui a une suffisante (compilee ou partielle) y prend part ; non_prise_en_charge
    % (aucune suffisante) et invalide n'y prennent pas part
    findall((N-L)-F, ( member(compilation(N, L, _, requete(_, F), _, St, _, _), Cs0), memberchk(St, [compilee, partielle]) ), Pleines0),
    sort(1, @=<, Pleines0, Pleines1), remove_dups_cle(Pleines1, Pleines),       % l'index a des lignes en double (même N, même langue) : C8 en garde la première
    % C9 (décision L3-23, D-1) : sur TOUTES les lignes d'une clé (N, L) ; une divergence entre une ligne en et une ligne fr de la notation suffit ; le résultat ne dépend pas de l'ordre
    group_pairs_by_key(Pleines1, GroupesC9), list_to_assoc(GroupesC9, Assoc),
    findall((N-L)-divergence_des_langues,
            ( member((N-en)-Fens, GroupesC9), get_assoc(N-fr, Assoc, Ffrs), member(Fen, Fens), member(Ffr, Ffrs), divergence(Fen, Ffr), member(L, [en, fr]) ), A9a),
    sort(A9a, A9),
    % C8 : par (parent, langue, clé canonique)
    findall(k(P, L, Cle)-N,
            ( member((N-L)-F, Pleines), once(arbre:parent(N, P)), canon_requete(F, Cle) ), Ks0),
    keysort(Ks0, Ks), group_pairs_by_key(Ks, Groupes),
    findall((N-L)-collision_de_soeurs(N2),
            ( member(k(_, L, _)-Ns, Groupes), Ns = [_, _|_], member(N, Ns), member(N2, Ns), N \== N2, non_synonymes(N, N2, L) ), A8),
    append(A9, A8, As0), keysort(As0, As), group_pairs_by_key(As, Ajouts),
    list_to_assoc(Ajouts, AjA),
    maplist(appliquer(AjA), Cs0, Cs).

% --- L11s (lot 1) : le verbe seul -----------------------------------------------------------------------------------------------

% verbe_seul(+N, +L, -Lemme) : B1 et B2 de SPEC_LOT1 § 1.2. (N, L) a exactement une partie lue, sans marque, d'une phrase et d'un seul mot, qui est
% la racine, un VERBE écrit avec une minuscule initiale, sans trait Voice, et : en, un participe présent en « ing » (VerbForm=Part,
% Tense=Pres) ; fr, un infinitif (VerbForm=Inf). Lemme est le lemme lu de ce mot.
verbe_seul(N, L, Lemme) :-
    findall(R, libelles_lus:partie(N, L, R, _, _, _, _), Rs0), sort(Rs0, [1]),
    libelles_lus:partie(N, L, 1, propre, _, [], [phrase([M])]),
    M = mot(1, F, Lemme, 'VERB', Traits, 0, root, _, _),
    sub_atom(F, 0, 1, _, C0), char_type(C0, lower),
    \+ memberchk('Voice'=_, Traits),
    (   L == en -> memberchk('VerbForm'='Part', Traits), memberchk('Tense'='Pres', Traits), sub_atom(F, _, 3, 0, ing)
    ;   L == fr -> memberchk('VerbForm'='Inf', Traits)
    ), !.

% lever_verbes_seuls(+Compilations0, +Autres, -Compilations) : la garde evenement_sans_participant(V) n'est pas émise pour une ligne partielle (N, L)
% qui la porte, dont la suffisante est exactement requete(N, evenement(v(V), Lemme)) (B3) pour le verbe seul de B1 et B2 (verbe_seul/3), et dont la
% suffisante n'est celle d'AUCUNE autre notation de la même langue qui a une suffisante, compilee ou partielle (B4, sur l'ensemble : Compilations0
% et Autres, la liste des lignes de l'univers qui n'y figurent pas ; Autres = indisponible : aucune levée, journalisée). La ligne est recompilée sans la garde (requetes_iconclass:compiler_sans_garde_l11s/3 : elle repasse par tous les détecteurs) ;
% sa requête, sa nécessaire, son type et sa famille ne changent pas, sinon erreur (aucun repli). Une ligne en collision garde exactement ses raisons.
% candidats_l11s(+Compilations, -Candidates) : [L-Lemme-N] triées : les lignes partielles qui portent la garde et vérifient B1 à B3 (B4 non décidée)
candidats_l11s(Cs0, Cands) :-
    findall(L-Lemme-N, ( member(compilation(N, L, _, requete(N, evenement(v(V), Lemme)), _, partielle, Rs, _), Cs0),
                         memberchk(evenement_sans_participant(V), Rs), verbe_seul(N, L, Lemme) ), Cands0),
    sort(Cands0, Cands).

lever_verbes_seuls(Cs0, Autres, Cs) :-
    must_be(list, Cs0),
    candidats_l11s(Cs0, Cands),
    (   Cands == [] -> Cs = Cs0
    ;   Autres == indisponible                                % pas d'univers : aucune levée sans B4 vérifié, et le cas est dit
    ->  length(Cands, NC),
        format(user_error, "lot 1, L11s : l'univers de B4 n'est pas garanti (index de la base non chargé, ou index partiel : LIMITE) : la garde evenement_sans_participant est conservée pour ~d ligne(s) ~q~n", [NC, Cands]),
        Cs = Cs0
    ;   must_be(list, Autres),
        append(Cs0, Autres, Pool),
        findall(L-Lemme-N2, ( member(compilation(N2, L, _, requete(_, evenement(v(_), Lemme)), _, St, _, _), Pool), memberchk(St, [compilee, partielle]) ), Ks0),
        sort(Ks0, Ks),
        findall((N-L)-C, ( member(L-Lemme-N, Cands), \+ ( member(L-Lemme-N2, Ks), N2 \== N ),
                           requetes_iconclass:compiler_sans_garde_l11s(N, L, C) ), Levees0),
        sort(1, @<, Levees0, Levees),
        (   Levees == [] -> Cs = Cs0
        ;   list_to_assoc(Levees, Assoc),
            maplist(remplacer_levee(Assoc), Cs0, Cs)
        )
    ).

remplacer_levee(Assoc, C0, C) :-
    C0 = compilation(N, L, T, S, Ne, _, _, Fa),
    (   get_assoc(N-L, Assoc, C1)
    ->  (   C1 = compilation(N, L, T, S, Ne, _, _, Fa) -> C = C1
        ;   throw(error(lot1_incoherence(N-L, avant(C0), apres(C1)), context(lever_verbes_seuls/3, 'la levée de L11s ne change ni la requête, ni la nécessaire, ni le type, ni la famille')))
        )
    ;   C = C0
    ).

% lot 1 (PRECISIONS_1612, A4) : la note recuperee(Regle) n'est portée que par une ligne qui est compilee à la fin (après C8, C9 et C14)
sans_recuperation(Rs0, Rs) :- exclude([R]>>( R = recuperee(_) ), Rs0, Rs).

% une seule ligne par clé (la première)
remove_dups_cle([], []).
remove_dups_cle([K-V|T], [K-V|R]) :- drop_cle(K, T, T1), remove_dups_cle(T1, R).
drop_cle(K, [K1-_|T], R) :- K1 == K, !, drop_cle(K, T, R).
drop_cle(_, T, T).

appliquer(AjA, compilation(N, L, T, S, Ne, St, Rs, Fa), C) :-
    memberchk(St, [compilee, partielle]),
    get_assoc(N-L, AjA, Rajoutes), !,
    sort(Rajoutes, Rs1), findall(R, ( member(R, Rs1), \+ memberchk(R, Rs) ), Rs2), append(Rs, Rs2, Rs3),
    sans_recuperation(Rs3, Rs4),                                  % lot 1 : une ligne qui reste partielle ne porte aucune note recuperee(_)
    C = compilation(N, L, T, S, Ne, partielle, Rs4, Fa).
appliquer(_, C, C).

% --- C14 : défaut de la ressource -------------------------------------------------------------------------------------------

:- dynamic registre_absent_declare/0.
:- dynamic chargement_surveille/0, message_de_chargement/2.
:- multifile user:message_hook/3.
:- dynamic user:message_hook/3.

% pendant la charge de BASE/defauts_ressource.pl, toute erreur ou tout avertissement est retenu (puis levé : charger_registre_fichier/1)
user:message_hook(Term, Kind, _) :-
    memberchk(Kind, [error, warning]), fidelite:chargement_surveille,
    assertz(fidelite:message_de_chargement(Kind, Term)), fail.

% charger_registre_fichier(+Fichier) : charge le registre de la base, et remplace tout état précédent (le registre déjà chargé, d'une autre
% base ou de cette base avant modification, est déchargé ; registre_absent_declare/0 est effacé). Aucune erreur ni aucun avertissement de la
% charge ne se tait : une exception error(registre_corrompu(Messages), _). Le nombre de clauses chargées doit égaler le bilan du fichier
% (bilan_registre/1) : defaut_ressource/4, et defaut_ecarte/4.
charger_registre_fichier(F) :-
    effacer_etat_du_registre,
    retractall(message_de_chargement(_, _)),
    setup_call_cleanup(assertz(chargement_surveille),
                       load_files(F, [silent(true), if(true)]),
                       retractall(chargement_surveille)),
    findall(K-T, retract(message_de_chargement(K, T)), Ms),
    (   Ms == [] -> true
    ;   throw(error(registre_corrompu(Ms), context(charger_registre_fichier/1, F))) ),
    (   current_predicate(defauts_ressource:bilan_registre/1), defauts_ressource:bilan_registre(bilan(_, NR, _, EcM)),
        current_predicate(defauts_ressource:defaut_ressource/4), current_predicate(defauts_ressource:defaut_ecarte/4)
    ->  aggregate_all(count, defauts_ressource:defaut_ressource(_, _, _, _), CR),
        aggregate_all(count, defauts_ressource:defaut_ecarte(_, _, _, _), CE),
        findall(N, member(_-N, EcM), Ns), sum_list(Ns, NE),
        (   CR =:= NR, CE =:= NE -> true
        ;   throw(error(registre_corrompu(clauses(defaut_ressource(CR, attendu(NR)), defaut_ecarte(CE, attendu(NE)))),
                        context(charger_registre_fichier/1, F))) )
    ;   throw(error(registre_corrompu(predicats_manquants), context(charger_registre_fichier/1, F)))
    ).

effacer_etat_du_registre :-
    retractall(registre_absent_declare),
    (   module_property(defauts_ressource, file(Old)) -> unload_file(Old) ; true ).

% charger_registre_de_la_base(+Base) : ce que fait toute commande qui compile avec voisins sur une base (compiler_avec_voisins/3) :
%   - BASE/defauts_ressource.pl existe : il est chargé (le registre de la base) ;
%   - sinon, BASE/requetes_index.code.empreinte déclare sans_registre dans ses paramètres : l'absence du registre est DÉCLARÉE
%     (registre_absent_declare/0), C14 n'est pas appliquée ;
%   - sinon : erreur explicite. Aucun repli : ce qui décide n'est pas ce qui se trouve chargé par hasard, mais la base.
% L'état précédent (un registre d'une autre base, une absence déclarée) est remplacé dans tous les cas, y compris l'erreur.
charger_registre_de_la_base(Base) :-
    must_be(atom, Base),
    directory_file_path(Base, 'defauts_ressource.pl', F),
    directory_file_path(Base, 'requetes_index.code.empreinte', E),
    effacer_etat_du_registre,
    (   exists_file(F) -> charger_registre_fichier(F)
    ;   exists_file(E), params_de_l_empreinte(E, Ps), memberchk(sans_registre, Ps) -> assertz(registre_absent_declare)
    ;   throw(error(existence_error(file, F),
                    context(charger_registre_de_la_base/1,
                            'ni defauts_ressource.pl dans la base, ni sans_registre dans les paramètres de requetes_index.code.empreinte : produire le registre (outils/requetes/defauts_ressource.pl) ou compiler l\'index avec --sans-registre')))
    ).

params_de_l_empreinte(E, Ps) :-
    setup_call_cleanup(open(E, read, S, [encoding(utf8)]), read_term(S, T, []), close(S)),
    (   T = code_produit(_, _, _, _, _, _, Ps0), is_list(Ps0) -> Ps = Ps0
    ;   throw(error(domain_error(code_produit, T), context(charger_registre_de_la_base/1, E))) ).

% registre_des_defauts_charge : le fichier BASE/defauts_ressource.pl (outils/requetes/defauts_ressource.pl) est chargé
registre_des_defauts_charge :-
    current_predicate(defauts_ressource:defaut_ressource/4),
    current_predicate(defauts_ressource:version_registre/2).

% corriger_defauts(+Compilations0, -Compilations) : C14 sur la liste de compilation/8, en deux temps, tous deux sur l'état d'avant C14 :
%   1. une compilation compilee dont la ligne (notation, langue) a un defaut_ressource devient partielle, raison defaut_de_ressource(Id)
%      par entrée (triées, après les raisons d'avant) ;
%   2. (S1, clés importées) une compilation compilee de type individu ou recit, NON désignée, dont la suffisante a un atome nom/2 avec une
%      clé IMPORTÉE du libellé d'une ligne désignée de la même notation (l'autre langue), devient partielle, raison
%      defaut_de_ressource_importe(Id). Voir « Clés importées » ci-dessous.
% Requête, type et famille ne changent pas ; toute autre compilation est rendue telle quelle. Sans le registre : erreur explicite (aucun
% repli) ; l'index « sans registre » se déclare par l'option sans_registre de compiler_tout.pl, qui n'appelle pas ce prédicat.
%
% Clés importées. definitions.pl (conditions/7, individu et récit) fait la liste des noms d'une notation avec, en plus des siens (nom de la
% notation, premier segment de son libellé, variantes, mots clés de sa langue), ceux de l'AUTRE langue (autre_langue/3 : libellé de la
% jumelle ; mots clés de l'autre langue). Le libellé défectueux d'une ligne désignée (95B(HELEN) fr : « Hypsipylé ») entre ainsi dans la
% suffisante de sa jumelle (95B(HELEN) en : nom(v(p), ['HELEN','HYPSIPYLE'])), qui est établie par une description d'Hypsipyle. La
% provenance est établie proprement : les clés PROPRES d'une ligne sont celles que conditions/7 tire de sa langue seule (cles_propres/3 :
% la même lecture, sans autre_langue/3 ni les mots clés de l'autre langue) ; une clé de la suffisante de la ligne désignée qui figure dans
% un atome nom de la jumelle et n'est pas propre à la jumelle est importée. La requête n'est pas modifiée, aucune clé n'est retirée.
% Hors périmètre : les noms hérités d'un ancêtre (heritage/4), les mots clés seuls (kw) d'une ligne non désignée, tout type autre
% qu'individu et récit (leur suffisante ne lit pas la langue jumelle).
corriger_defauts(Cs0, Cs) :-
    must_be(list, Cs0),
    (   registre_des_defauts_charge -> true
    ;   throw(error(existence_error(ressource, registre_des_defauts),
                    context(corriger_defauts/2, 'defauts_ressource.pl de la base n''est pas chargé : le produire (outils/requetes/defauts_ressource.pl) ou déclarer l''absence de registre (sans_registre)')))
    ),
    findall((N-L)-Id, defauts_ressource:defaut_ressource(N, L, Id, _), Ds0),
    keysort(Ds0, Ds1), group_pairs_by_key(Ds1, Groupes),
    list_to_assoc(Groupes, Assoc),
    % les clés nom de la suffisante de chaque ligne désignée, par (notation, langue)
    findall((N-L)-K, ( member(compilation(N, L, _, requete(_, F), _, _, _, _), Cs0), get_assoc(N-L, Assoc, _), cles_nom(F, K) ), Ks0),
    sort(Ks0, Ks1), group_pairs_by_key(Ks1, KsG), list_to_assoc(KsG, CleAssoc),
    maplist(appliquer_defauts(Assoc, CleAssoc), Cs0, Cs).

appliquer_defauts(Assoc, _, compilation(N, L, T, S, Ne, compilee, Rs, Fa), C) :-
    get_assoc(N-L, Assoc, Ids0), !,
    sort(Ids0, Ids), findall(defaut_de_ressource(Id), member(Id, Ids), Rn),
    append(Rs, Rn, Rs0), sans_recuperation(Rs0, Rs1),             % lot 1 : une ligne qui reste partielle ne porte aucune note recuperee(_)
    C = compilation(N, L, T, S, Ne, partielle, Rs1, Fa).
appliquer_defauts(Assoc, CleAssoc, compilation(N, L, T, S, Ne, compilee, Rs, Fa), C) :-
    memberchk(T, [individu, recit]), S = requete(_, F),
    \+ get_assoc(N-L, Assoc, _),
    findall(Id, ( member(L2, [en, fr]), L2 \== L, get_assoc(N-L2, Assoc, Ids2), member(Id, Ids2),
                  get_assoc(N-L2, CleAssoc, KsD), cle_importee(N, L, F, KsD) ), Ids0),
    Ids0 \== [], !,
    sort(Ids0, Ids), findall(defaut_de_ressource_importe(Id), member(Id, Ids), Rn),
    append(Rs, Rn, Rs0), sans_recuperation(Rs0, Rs1),
    C = compilation(N, L, T, S, Ne, partielle, Rs1, Fa).
appliquer_defauts(_, _, C, C).

% les clés des atomes nom/2 d'une formule
cles_nom(F, K) :- sub_term(nom(_, Ks), F), is_list(Ks), member(K, Ks).

% une clé nom de la suffisante F de (N, L) qui est dans KsD (la suffisante de la ligne désignée jumelle) et n'est pas propre à (N, L)
cle_importee(N, L, F, KsD) :-
    once(cles_propres(N, L, Propres)),
    cles_nom(F, K), memberchk(K, KsD), \+ memberchk(K, Propres), !.

% cles_propres(+N, +L, -Ks) : les noms que definitions:conditions/7 (individu, récit) tire de la langue L seule : nom de la notation, noms du
% premier segment du libellé, variantes, mots clés de la langue L. (Même lecture : le code de conditions/7 sans autre_langue/3.)
cles_propres(N, L, Ks) :-
    b_setval(definitions_langue, L),
    libelles_lus:partie(N, L, 1, _, _, Ms, Ph),
    definitions:mots(Ph, Ws), definitions:avant_deux_points(Ws, Ws0), definitions:premier_segment(Ws0, Ws1),
    definitions:nom_de_la_notation(N, Kn),
    definitions:noms(Ws1, Ks00), definitions:noms_de_la_personne(Kn, Ks00, Ks0),
    findall(K, ( member(variante(V), Ms), definitions:variante_propre(L, V), raisonnement:normaliser_nom(V, K) ), Vs),
    findall(K, ( iconclass:mot_cle(N, L, Mc), sub_atom(Mc, _, _, _, ' ('),
                 sub_atom(Mc, 0, 1, _, Ini), char_type(Ini, upper(_)),
                 raisonnement:tete_mot_cle(Mc, Nom), raisonnement:normaliser_nom(Nom, K),
                 definitions:nom_de_la_personne(Mc, K, Kn) ), Kc),
    append([Kn, Ks0, Vs, Kc], Ks1), sort(Ks1, Ks).

% --- Lot 2 : C15 à C19, les pertes démontrées que C1 à C14 laissent passer --------------------------------------------------------
%
% Chaque détecteur lit Q_s (ses atomes, où qu'ils soient dans la formule) et la lecture du libellé de la ligne (libelles_lus:partie/7, partie 1 :
% phrases, rang du mot, forme, lemme, étiquette, tête, dépendance) ; aucun n'emploie K. Il rend la liste (triée, sans doublon) de ses raisons.
%
% DÉPENDANCE AUX NOMS DE VARIABLES (déclarée ; gardée par test_lot2_detecteurs_impl.pl, groupe positions). Q_s ne dit pas à quel mot du libellé une
% variable répond : le seul lien est le NOM de la variable, e_P_I (une entité) ou v_P_I (un événement) = (phrase P, mot I de la lecture), que le
% compilateur pose (interpretation.pl ; necessaire_separee.pl lit déjà ces noms : prov_variable/4) ; position_de_variable/3 le lit. C16 et C17 (positions de X et de Y), C19 (« H précède X ») en dépendent ; une variable d'un autre nom (a1_e_1_2 : aspect,
% p : personne) n'a pas de position : la condition n'est pas établie, elle ne retient pas. C15 (par le lemme de la tête) et C18 (par la forme de la
% préposition et les noms des relations) n'en dépendent pas.

position_de_variable(V, P, I) :-
    atom(V), atomic_list_concat([K, A, B], '_', V), memberchk(K, [e, v]), chiffres(A), chiffres(B),
    atom_number(A, P), atom_number(B, I).

chiffres(A) :- atom_codes(A, [C|Cs]), forall(member(X, [C|Cs]), code_type(X, digit)).

% la lecture de la partie propre de la ligne : une liste de t(Phrase, Rang, Forme, Lemme, Etiquette, Tete, Dependance). Un libellé sans lecture, pour une ligne
% qui a une suffisante, est une erreur (R5), non un repli.
lecture_de_la_ligne(N, L, Ts) :-
    (   requetes_iconclass:lecture_corrigee(N, L, Ph) -> jetons_de_la_lecture(Ph, Ts)
    ;   throw(error(existence_error(lecture, N-L), context(fidelite:lecture_de_la_ligne/3, 'une ligne qui a une suffisante doit avoir sa lecture')))
    ).
jetons_de_la_lecture(Ph, Ts) :-
    findall(t(P, I, F, Le, Pos, H, D), ( nth1(P, Ph, phrase(Ms)), member(mot(I, F, Le, Pos, _, H, D, _, _), Ms) ), Ts).

atomes_de_la_formule(F, As) :- requetes:atomes(F, As0), findall(A, member(_-A, As0), As).

lot2_minuscule(F, W) :- downcase_atom(F, W).

% Chaque détecteur existe en deux formes : negation_de_modificateur/4 (N, L, F) lit la lecture de la ligne et rend ses raisons ; sa forme « _sur » (Ts, As) ne lit que
% la lecture déjà tirée (Ts) et les atomes (As) : c'est ce que les tests exercent sur des lectures écrites à la main.

% C15 negation_de_modificateur(Mot) : « non » (ADV) ou « not » (PART) dont la tête a pour lemme un lemme que Q_s exige positivement (type ou propriete).
negation_de_modificateur(N, L, F, Rs) :-
    atomes_de_la_formule(F, As),
    (   exiges_positivement(As, []) -> Rs = []
    ;   lecture_de_la_ligne(N, L, Ts), negation_de_modificateur_sur(Ts, As, Rs)
    ).
exiges_positivement(As, Exiges) :-
    findall(Le, ( member(A, As), ( A = type(_, Le) ; A = propriete(_, Le) ), atom(Le) ), Exiges0), sort(Exiges0, Exiges).
negation_de_modificateur_sur(Ts, As, Rs) :-
    exiges_positivement(As, Exiges),
    findall(negation_de_modificateur(Lt),
            ( member(t(P, _, Fo, _, Pos, H, _), Ts), H > 0, mot_de_negation(Fo, Pos),
              member(t(P, H, _, Lt, _, _, _), Ts), memberchk(Lt, Exiges) ), Rs0),
    sort(Rs0, Rs).
mot_de_negation(Fo, Pos) :- lot2_minuscule(Fo, W), ( Pos == 'ADV', W == non ; Pos == 'PART', W == not ), !.

% les paires (X, Y) des atomes meme(X, Y) de Q_s, X et Y des variables
paires_meme(As, Ps) :- findall(VX-VY, member(meme(v(VX), v(VY)), As), Ps0), sort(Ps0, Ps).

% relie(+As, +A, +B) : un atome relation(A, _, B) ou role(A, _, B)
relie(As, A, B) :- member(R, As), ( R = relation(v(A), _, v(B)) ; R = role(v(A), _, v(B)) ), !.

% C16 genitif_lu_comme_identite(X, Y) : un meme(X, Y) dont Y suit X, dans la même phrase, sans ponctuation entre eux, derrière « de », « d' », « du », « des » ou
% « of » (les déterminants autres que du et des, les adjectifs et les numéraux sautés), sans relation ni rôle entre X et Y, et dont X n'est pas un nom de la liste
% appositive fermée (« la ville de Rome »).
genitif_lu_comme_identite(N, L, F, Rs) :-
    atomes_de_la_formule(F, As), paires_meme(As, Ps),
    (   Ps == [] -> Rs = []
    ;   lecture_de_la_ligne(N, L, Ts), genitif_lu_comme_identite_sur(Ts, As, Rs)
    ).
genitif_lu_comme_identite_sur(Ts, As, Rs) :-
    paires_meme(As, Ps),
    findall(genitif_lu_comme_identite(VA, VB), ( member(VX-VY, Ps), dans_l_ordre_du_libelle(VX, VY, VA, VB), genitif_comme_identite(Ts, As, VA, VB) ), Rs0),
    sort(Rs0, Rs).

% P-3 et P-10 (spécification, § 7) : pour C16 et pour C17, X et Y sont pris dans l'ordre du libellé, quel que soit l'ordre des arguments de meme (l'identité est symétrique)
dans_l_ordre_du_libelle(VX, VY, VA, VB) :-
    (   position_de_variable(VX, P, I), position_de_variable(VY, P, J), J < I -> VA = VY, VB = VX ; VA = VX, VB = VY ).

genitif_comme_identite(Ts, As, VX, VY) :-
    position_de_variable(VX, P, I), position_de_variable(VY, P, J), I < J,
    sans_ponctuation_entre(Ts, P, I, J),
    J1 is J - 1, premier_mot_avant(Ts, P, I, J1, W), memberchk(W, [de, 'd\'', du, des, of, 'd’']),
    memberchk(t(P, I, Fx, Lx, _, _, _), Ts),
    \+ ( ( lot2_minuscule(Lx, Wx) ; lot2_minuscule(Fx, Wx) ),
         memberchk(Wx, [ville, cité, île, mont, montagne, royaume, pays, terre, fleuve, rivière, nom, ordre, mois, city, island, mount,
                        kingdom, land, river, name, order, month]) ),
    \+ relie(As, VX, VY), \+ relie(As, VY, VX).

% aucun mot strictement entre les rangs I et J n'est une ponctuation (et chacun existe)
sans_ponctuation_entre(Ts, P, I, J) :-
    forall(( between(1, J, K), K > I, K < J ), ( memberchk(t(P, K, _, _, Pos, _, _), Ts), Pos \== 'PUNCT' )).

% le premier mot au rang K ou avant, en sautant les déterminants autres que du et des, les adjectifs et les numéraux, sans remonter jusqu'au rang I
premier_mot_avant(Ts, P, I, K, W) :-
    K > I, memberchk(t(P, K, Fo, _, Pos, _, _), Ts), lot2_minuscule(Fo, Fl),
    (   mot_saute(Pos, Fl) -> K1 is K - 1, premier_mot_avant(Ts, P, I, K1, W) ; W = Fl ).
mot_saute('DET', Fl) :- \+ memberchk(Fl, [du, des]).
mot_saute('ADJ', _).
mot_saute('NUM', _).

% C17 absolue_lue_comme_apposition(X, Y) : un meme(X, Y) où Y suit une virgule (les déterminants sautés) et a un dépendant nominal introduit par à, au, aux ou in
% dont le lemme est une partie du corps de la liste fermée (« St Marc, une corde au cou »).
absolue_lue_comme_apposition(N, L, F, Rs) :-
    atomes_de_la_formule(F, As), paires_meme(As, Ps),
    (   Ps == [] -> Rs = []
    ;   lecture_de_la_ligne(N, L, Ts), absolue_lue_comme_apposition_sur(Ts, As, Rs)
    ).
absolue_lue_comme_apposition_sur(Ts, As, Rs) :-
    paires_meme(As, Ps),
    findall(absolue_lue_comme_apposition(VA, VB), ( member(VX-VY, Ps), dans_l_ordre_du_libelle(VX, VY, VA, VB), absolue_comme_apposition(Ts, VA, VB) ), Rs0),
    sort(Rs0, Rs).

absolue_comme_apposition(Ts, VX, VY) :-
    position_de_variable(VX, P, I), position_de_variable(VY, P, J), I < J,
    J1 is J - 1, virgule_avant(Ts, P, I, J1),
    member(t(P, K, _, Le, Pos, J, _), Ts), memberchk(Pos, ['NOUN', 'PROPN']),
    lot2_minuscule(Le, Wl),
    memberchk(Wl, [main, cou, tête, bras, épaule, pied, dos, hand, neck, head, arm, shoulder, foot, back]),
    member(t(P, _, Fc, _, _, K, case), Ts), lot2_minuscule(Fc, Wc), memberchk(Wc, [à, au, aux, in]), !.

virgule_avant(Ts, P, I, K) :-
    K > I, memberchk(t(P, K, Fo, _, Pos, _, _), Ts),
    (   Pos == 'DET' -> K1 is K - 1, virgule_avant(Ts, P, I, K1) ; Fo == ',' ).

% C18 repere_temporel_perdu(Mot) : une préposition (ADP ou SCONJ) temporelle du libellé qui n'a pas de forme parmi les noms des relations de Q_s ; en anglais,
% « before » seulement si le libellé français de la même notation a « avant » ou « après » étiqueté ADP.
repere_temporel_perdu(N, L, F, Rs) :-
    atomes_de_la_formule(F, As),
    lecture_de_la_ligne(N, L, Ts),
    (   L == en, avant_ou_apres_adp_en_francais(N) -> AvantFr = oui ; AvantFr = non ),
    repere_temporel_perdu_sur(L, AvantFr, Ts, As, Rs).
repere_temporel_perdu_sur(L, AvantFr, Ts, As, Rs) :-
    findall(W, ( member(relation(_, R, _), As), atomic(R), sans_casse_ni_accents(R, W) ), Rels0), sort(Rels0, Rels),
    findall(W-Noms, ( member(t(_, _, Fo, Le, Pos, _, _), Ts), memberchk(Pos, ['ADP', 'SCONJ']), lot2_minuscule(Fo, W),
                      findall(Nm, ( member(Nm0, [Fo, Le]), atomic(Nm0), sans_casse_ni_accents(Nm0, Nm) ), Noms0), sort(Noms0, Noms) ), Ws0), sort(Ws0, Ws),
    % P-1 (spécification, § 7) : la préposition est représentée si un atome relation(_, R, _) a pour R sa forme de surface OU son lemme (casse et accents non comptés)
    findall(repere_temporel_perdu(W),
            ( member(W-Noms, Ws), \+ ( member(Nm, Noms), memberchk(Nm, Rels) ),
              ( preposition_temporelle(L, W, Noms) ; L == en, W == before, AvantFr == oui ) ), Rs0),
    sort(Rs0, Rs).

% la forme en minuscules, sans accent (les lettres accentuées du français)
sans_casse_ni_accents(A, B) :-
    downcase_atom(A, A1), atom_chars(A1, Cs), maplist(sans_accent, Cs, Ds), atom_chars(B, Ds).
sans_accent(C, D) :-
    (   member(Ls-D0, [[à, â, ä]-a, [é, è, ê, ë]-e, [î, ï]-i, [ô, ö]-o, [ù, û, ü]-u, [ç]-c, [ÿ]-y]), memberchk(C, Ls) -> D = D0 ; D = C ).

% P-5 (spécification, § 7) : « jusqu' » désigne la préposition de lemme « jusque » ; il est lu par sa forme OU son lemme (jusqu', jusque)
preposition_temporelle(fr, W, Noms) :- ( memberchk(W, [après, avant, pendant, durant, lors, depuis]) ; memberchk('jusqu\'', Noms) ; memberchk(jusque, Noms) ), !.
preposition_temporelle(en, W, _) :- memberchk(W, [after, during, while, since, until]).

% le libellé français de la même notation (son absence avérée n'est pas une erreur : « before » n'est alors pas retenu)
avant_ou_apres_adp_en_francais(N) :-
    requetes_iconclass:lecture_corrigee(N, fr, Ph), jetons_de_la_lecture(Ph, Ts),
    member(t(_, _, Fo, _, 'ADP', _, _), Ts), lot2_minuscule(Fo, W), memberchk(W, [avant, après]), !.

% C19 adversaire_mal_rattache(X, Y) : relation(X, against|contre, Y), X sans type ni evenement, X complément d'un génitif (relation(H, of|de|du|des|'s, X)) ou d'un
% rôle (role(E, _, X)) dont la tête H (ou E) précède X dans le libellé, sans relation ni rôle de H (ou E) à Y.
adversaire_mal_rattache(N, L, F, Rs) :-
    atomes_de_la_formule(F, As),
    (   adversaires(As, []) -> Rs = []
    ;   lecture_de_la_ligne(N, L, Ts), adversaire_mal_rattache_sur(Ts, As, Rs)
    ).
adversaires(As, Ps) :-
    findall(VX-VY, ( member(relation(v(VX), R, v(VY)), As), atomic(R), lot2_minuscule(R, W), memberchk(W, [against, contre]) ), Ps0), sort(Ps0, Ps).
adversaire_mal_rattache_sur(Ts, As, Rs) :-
    adversaires(As, Ps),
    findall(adversaire_mal_rattache(VX, VY), ( member(VX-VY, Ps), adversaire_rattache_a_la_tete(Ts, As, VX, VY) ), Rs0),
    sort(Rs0, Rs).

% (L'alternative '\'s' de la spécification est conservée : en anglais le génitif saxon met la tête APRÈS son complément (« Pharaoh's army »), donc « H précède X » l'écarte toujours ;
% elle est sans effet sur les données (le test negatif_genitif_saxon… le montre) et gardée par fidélité à la spécification.)
adversaire_rattache_a_la_tete(Ts, As, VX, VY) :-
    \+ member(type(v(VX), _), As), \+ member(evenement(v(VX), _), As),
    (   member(relation(v(H), G, v(VX)), As), memberchk(G, [of, de, du, des, '\'s'])
    ;   member(role(v(H), _, v(VX)), As)
    ),
    position_de_variable(H, PH, IH), position_de_variable(VX, PX, IX), PH-IH @< PX-IX,
    memberchk(t(PH, IH, _, _, _, _, _), Ts), memberchk(t(PX, IX, _, _, _, _, _), Ts),      % les deux positions sont des mots de la lecture
    \+ relie(As, H, VY), !.

% raisons_lot2(+N, +L, +F, -Raisons) : les raisons de C15 à C19 pour la suffisante F de la ligne (N, L), dans l'ordre des détecteurs. Un détecteur qui échoue ou qui
% lève une exception ne se tait pas : detecteur_en_echec(Nom), detecteur_en_erreur(Nom, Exception), comme dans requetes_iconclass.pl.
raisons_lot2(N, L, F, Rs) :-
    findall(R, ( member(Nom-Pred, [c15-negation_de_modificateur, c16-genitif_lu_comme_identite, c17-absolue_lue_comme_apposition,
                                    c18-repere_temporel_perdu, c19-adversaire_mal_rattache]),
                 detecter_lot2(Nom, Pred, N, L, F, Rs1), member(R, Rs1) ), Rs).

detecter_lot2(Nom, Pred, N, L, F, Rs) :-
    (   catch(call(Pred, N, L, F, Rs0), E, ( Rs0 = [detecteur_en_erreur(Nom, E)] )) -> Rs = Rs0
    ;   Rs = [detecteur_en_echec(Nom)]
    ).

% corriger_lot2(+Compilations0, -Compilations) : C15 à C19 sur la liste de compilation/8, APRÈS C14, ligne par ligne (la décision ne dépend que de la ligne et de sa
% lecture : ni des sœurs ni de la jumelle, sauf « before » de C18, qui lit le libellé français de la même notation). Une ligne compilee ou partielle qui a une suffisante
% porte les raisons en plus des siennes (C-1 : tous les détecteurs passent) et devient partielle ; requête, nécessaire, type et famille ne changent pas.
% P-7 : une ligne non_prise_en_charge qui a une requête (construction négative ou modale) reçoit aussi les raisons, et son statut ne change pas (jamais
% non_prise_en_charge -> partielle). Une ligne sans suffisante (non_prise_en_charge sans requête, invalide) est rendue telle quelle.
corriger_lot2(Cs0, Cs) :-
    must_be(list, Cs0),
    maplist(ligne_a_raisons(raisons_lot2), Cs0, Cs).

% ligne_a_raisons(+Raisons, +Compilation0, -Compilation) : la règle commune aux lots 2 et 3 (call(Raisons, N, L, F, Rn) : les raisons de la suffisante F de la ligne)
ligne_a_raisons(Raisons, C0, C) :- ligne_a_raisons_c(raisons_de_la_suffisante(Raisons), C0, C).

raisons_de_la_suffisante(Raisons, compilation(N, L, _, requete(_, F), _, _, _, _), Rn) :- call(Raisons, N, L, F, Rn).

% ligne_a_raisons_c(+RaisonsC, +Compilation0, -Compilation) : la même règle, quand les raisons dépendent de la compilation entière (type, Q_n, raisons : L3-14 lit F-5 (a) et le type)
% (call(RaisonsC, Compilation0, Raisons))
ligne_a_raisons_c(RaisonsC, compilation(N, L, T, S, Ne, St, Rs, Fa), C) :-
    memberchk(St, [compilee, partielle, non_prise_en_charge]), S = requete(_, _), !,
    call(RaisonsC, compilation(N, L, T, S, Ne, St, Rs, Fa), Rn),
    findall(R, ( member(R, Rn), \+ memberchk(R, Rs) ), Rn1),
    (   Rn1 == [] -> C = compilation(N, L, T, S, Ne, St, Rs, Fa)
    ;   append(Rs, Rn1, Rs0),
        (   St == non_prise_en_charge -> C = compilation(N, L, T, S, Ne, St, Rs0, Fa)
        ;   sans_recuperation(Rs0, Rs1), C = compilation(N, L, T, S, Ne, partielle, Rs1, Fa)
        )
    ).
ligne_a_raisons_c(_, C, C).

% atomes_sans_position(+Compilations, -Comptes) : P-9 et la trace comptée. Les atomes meme et relation(_, against|contre, _) d'une ligne à suffisante (compilee, partielle,
% non_prise_en_charge) dont une variable n'a pas de position (variable d'aspect a1_, a2_, a3_… : le libellé d'un aspect n'est lu par aucun détecteur) ne sont pas couverts
% par C16, C17 et C19 : Comptes = [meme-Prefixe-N, ...] et [contre-Prefixe-N, ...] (Prefixe : le début du nom de la première variable sans position, jusqu'au premier « _ »).
atomes_sans_position(Cs, Comptes) :-
    findall(K-P, ( member(compilation(_, _, _, requete(_, F), _, St, _, _), Cs), memberchk(St, [compilee, partielle, non_prise_en_charge]),
                   atomes_de_la_formule(F, As), member(A, As), atome_a_couvrir(A, K, Vs), once(( member(V, Vs), \+ position_de_variable(V, _, _) )),
                   atomic_list_concat([P|_], '_', V) ), Ks0),
    msort(Ks0, Ks), clumped(Ks, Cl), findall(K-P-N, member((K-P)-N, Cl), Comptes).
atome_a_couvrir(meme(v(X), v(Y)), meme, [X, Y]).
atome_a_couvrir(relation(v(X), R, v(Y)), contre, [X, Y]) :- atomic(R), downcase_atom(R, W), memberchk(W, [against, contre]).

% --- Lot 3 : C20 et C21, la relation généralisée en rôle (SPEC_LOT3_DETECTEURS.md ; docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md, § 11) --------------------------------
%
% Le lecteur range quatorze prépositions sous le rôle lieu (interpretation.pl, lieu_case/1) et deux sous le rôle instrument (instrument_case/1) sans garder la préposition :
% « derrière Sichem » satisfait la Q_s de « devant Sichem », la réécriture n'est pas une traduction admise. Un détecteur ajoute une raison relation_generalisee(Prep, Role) ;
% une ligne qui la porte n'est pas compilee. Ils lisent Q_s et la lecture corrigée de la ligne (lecture_de_la_ligne/3), comme ceux du lot 2 ; ils n'emploient pas K ; ils ne
% changent ni Q_s ni Q_n. Même règle d'application que corriger_lot2/2 (ligne_a_raisons/3 : P-7, une partielle ou une non_prise_en_charge à requête reçoit aussi la raison).
%
%   C20 relation_generalisee(Prep, lieu)        pour chaque atome role(E, lieu, X) de Q_s dont la préposition source Prep n'est pas gardée comme relation(_, Prep, X)
%   C21 relation_generalisee(Prep, instrument)  la même définition pour role(E, instrument, X) et instrument_case/1
%
% La préposition source est le jeton « case » dont le lemme est dans lieu_case/1 (instrument_case/1), trouvé comme role_syntaxique/6 le trouve (interpretation.pl) : sur le mot de X
% (direct) ; sinon sur un ancêtre de X avant l'événement ; sinon sur un coordonné ; sinon, pour un pronom relatif (« sur laquelle »), sur le pronom, enfant de la relative dont X est la tête.
% Elle est « gardée » seulement par un relation(_, R, X) qui vise X lui-même, R étant sa forme ou son lemme (casse non comptée) : « in Ephesus » gardé ne garde pas « in the synagogue ».
% Si aucune préposition source n'est trouvée (variable d'aspect, a1_e_…, dont le libellé n'est pas lu ; construction non prévue), la raison bloquante preposition_introuvable(Role) est émise (une par
% rôle ; L3-19, D5) : c'est un échec du détecteur, non une absence de perte. L'atome est aussi compté à part (atomes_sans_preposition/2), jamais en silence.
%
% L'INTERRUPTEUR DE C21 est un fait, interrupteur_detecteur(c21, actif | inactif) : activé par défaut, une revue sémantique décide s'il le reste (la spécification subordonne l'activation de C21 à
% la confirmation que « avec », « with » réduits à instrument ne vérifient pas Q_s ⊑ Φ : lecture comitative). Inactif, C21 n'est ni évalué ni compté (detecteurs_lot3/1 le dit) ; compiler_tout.pl
% inscrit son état dans ses comptes. C22 (génitifs des noms d'action, F-32) s'ajoutera à detecteur_lot3/3 sans toucher à C20 ni C21.

:- dynamic interrupteur_detecteur/2.
interrupteur_detecteur(c21, actif).

% detecteur_lot3(?Nom, ?Predicat, ?Role) : les détecteurs du lot 3 dans l'ordre de leurs raisons (Role : le rôle réduit dont le détecteur nomme la perte)
detecteur_lot3(c20, relation_generalisee_lieu, lieu).
detecteur_lot3(c21, relation_generalisee_instrument, instrument).

% detecteurs_lot3(-Etats) : [c20-actif, c21-actif|inactif]. Un détecteur sans interrupteur est actif.
detecteurs_lot3(Etats) :- findall(Nom-Etat, ( detecteur_lot3(Nom, _, _), etat_du_detecteur(Nom, Etat) ), Etats).
etat_du_detecteur(Nom, Etat) :- ( interrupteur_detecteur(Nom, E) -> must_be(oneof([actif, inactif]), E), Etat = E ; Etat = actif ).

% la classe de prépositions d'un rôle (les faits du lecteur, non recopiés)
preposition_du_role(lieu, P) :- interpretation:lieu_case(P).
preposition_du_role(instrument, P) :- interpretation:instrument_case(P).

relation_generalisee_lieu(N, L, F, Rs) :- relation_generalisee(lieu, N, L, F, Rs).
relation_generalisee_instrument(N, L, F, Rs) :- relation_generalisee(instrument, N, L, F, Rs).
relation_generalisee_lieu_sur(Ts, As, Rs) :- relation_generalisee_sur(lieu, Ts, As, Rs).
relation_generalisee_instrument_sur(Ts, As, Rs) :- relation_generalisee_sur(instrument, Ts, As, Rs).

relation_generalisee(Role, N, L, F, Rs) :-
    atomes_de_la_formule(F, As),
    (   atomes_de_role(As, Role, []) -> Rs = []
    ;   lecture_de_la_ligne(N, L, Ts), relation_generalisee_sur(Role, Ts, As, Rs)
    ).

% les couples E-X des atomes role(E, Role, X) de Q_s (variables)
atomes_de_role(As, Role, Ps) :- findall(E-X, member(role(v(E), Role, v(X)), As), Ps0), sort(Ps0, Ps).

relation_generalisee_sur(Role, Ts, As, Rs) :-
    atomes_de_role(As, Role, Ps),
    findall(relation_generalisee(Prep, Role),
            ( member(E-X, Ps), preposition_source(Ts, Role, E, X, Prep, Forme), \+ preposition_gardee(As, Prep, Forme, X) ), Rs0),
    sort(Rs0, Rs1),
    % D5 (L3-19) : un atome de ce rôle dont la préposition source n'est pas trouvée est un échec du détecteur, non une absence de perte (le lecteur n'écrit lieu ou instrument que par
    % une préposition de lieu_case/1 ou d'instrument_case/1, donc effacée) : raison bloquante, une par rôle, après les raisons de perte
    (   member(E-X, Ps), \+ preposition_source(Ts, Role, E, X, _, _) -> append(Rs1, [preposition_introuvable(Role)], Rs)
    ;   Rs = Rs1
    ).

% la préposition (lemme, forme) est la relation d'un atome qui vise X lui-même
preposition_gardee(As, Prep, Forme, X) :-
    member(relation(_, R, v(X)), As), atomic(R), lot2_minuscule(R, Rm),
    ( lot2_minuscule(Prep, Rm) ; lot2_minuscule(Forme, Rm) ), !.

% preposition_source(+Ts, +Role, +E, +X, -Prep, -Forme) : la préposition qui a fait lire X comme complément de rôle Role de l'événement E (échoue si elle n'est pas trouvée : l'atome est alors
% « introuvable »). Même chemin que role_syntaxique/6 : le mot de X, un ancêtre de X avant l'événement, un coordonné de X, le pronom d'une relative dont X est la tête.
preposition_source(Ts, Role, E, X, Prep, Forme) :-
    position_de_variable(X, P, Ix),
    (   position_de_variable(E, P, Ie) -> true ; Ie = 0 ),                    % l'événement sans position (aspect) : aucune borne pour les ancêtres, pas de relative
    once(( case_de(Ts, Role, P, Ix, Prep, Forme)
         ; ancetre_de(Ts, P, Ix, Ie, Ia), Ia \== Ix, case_de(Ts, Role, P, Ia, Prep, Forme)
         ; coordonne_de(Ts, P, Ix, Ic), case_de(Ts, Role, P, Ic, Prep, Forme)
         ; pronom_relatif_de(Ts, Role, P, Ix, Ie, Prep, Forme) )).

% le jeton « case » du mot I dont le lemme est une préposition du rôle
case_de(Ts, Role, P, I, Prep, Forme) :-
    member(t(P, _, Forme, Prep, _, I, D), Ts), base_de_dependance(D, case), preposition_du_role(Role, Prep), !.

base_de_dependance(D, B) :- ( sub_atom(D, Av, _, _, ':') -> sub_atom(D, 0, Av, _, B) ; B = D ).

% I et ses ancêtres successifs (têtes), jusqu'à l'événement exclu ; dans l'ordre, du plus proche au plus lointain
ancetre_de(Ts, P, I, Ie, A) :- chaine_des_tetes(Ts, P, I, Ie, [I], Chaine), member(A, Chaine).
chaine_des_tetes(Ts, P, I, Ie, Vus, Chaine) :-
    (   member(t(P, I, _, _, _, H, _), Ts), H > 0, H \== Ie, \+ memberchk(H, Vus)
    ->  chaine_des_tetes(Ts, P, H, Ie, [H|Vus], Chaine)
    ;   reverse(Vus, Chaine)
    ).

% le coordonné de I : sa tête quand I est un conj, ou un mot dont I est la tête par conj
coordonne_de(Ts, P, I, Ic) :-
    (   member(t(P, I, _, _, _, H, D), Ts), base_de_dependance(D, conj), H > 0, Ic = H
    ;   member(t(P, Ic, _, _, _, I, D), Ts), base_de_dependance(D, conj)
    ).

% X est la tête d'une relative (l'événement E est son acl, rattaché à X ou à un ancêtre de X) : la préposition est le « case » du pronom relatif, enfant obl de E
pronom_relatif_de(Ts, Role, P, Ix, Ie, Prep, Forme) :-
    Ie > 0,
    member(t(P, Ie, _, _, _, He, De), Ts), base_de_dependance(De, acl),
    (   He == Ix ; chaine_des_tetes(Ts, P, Ix, Ie, [Ix], Chaine), memberchk(He, Chaine) ), !,
    member(t(P, Ir, _, _, 'PRON', Ie, Dr), Ts), base_de_dependance(Dr, obl),
    case_de(Ts, Role, P, Ir, Prep, Forme).

% raisons_lot3(+N, +L, +F, -Raisons) : les raisons des détecteurs actifs du lot 3 pour la suffisante F de la ligne (N, L), dans l'ordre des détecteurs. Un détecteur qui échoue ou lève une exception
% ne se tait pas : detecteur_en_echec(Nom), detecteur_en_erreur(Nom, Exception). Un détecteur inactif (interrupteur_detecteur/2) n'est pas appelé.
raisons_lot3(N, L, F, Rs) :-                                                   % (detecter_lot2/6 : l'enveloppe commune, malgré son nom)
    findall(R, ( detecteur_lot3(Nom, Pred, _), etat_du_detecteur(Nom, actif),
                 detecter_lot2(Nom, Pred, N, L, F, Rs1), member(R, Rs1) ), Rs).

% corriger_lot3(+Compilations0, -Compilations) : C20 et C21 sur la liste de compilation/8, APRÈS corriger_lot2/2, ligne par ligne, même règle (ligne_a_raisons/3) : Q_s, Q_n, type et famille ne changent pas,
% une compilee qui reçoit une raison devient partielle, une partielle ou une non_prise_en_charge à requête reçoit la raison sans changer de statut.
corriger_lot3(Cs0, Cs) :-
    must_be(list, Cs0),
    detecteurs_lot3(_),                                                        % l'état de chaque interrupteur est contrôlé avant toute ligne
    maplist(ligne_a_raisons(raisons_lot3), Cs0, Cs).

% atomes_sans_preposition(+Compilations, -Comptes) : la trace comptée des atomes role(_, Role, _) dont la préposition source n'est pas trouvée (aucune raison n'est émise pour eux), pour les détecteurs actifs,
% sur les lignes à suffisante (compilee, partielle, non_prise_en_charge) : Comptes = [Statut-Role-Cause-N, ...], Cause = introuvable, ou sans_lecture (la ligne n'a pas de lecture : le détecteur
% lève alors detecteur_en_erreur(_, _) et la ligne est partielle).
atomes_sans_preposition(Cs, Comptes) :-
    findall(St-Role-Cause, ( member(compilation(N, L, _, requete(_, F), _, St, _, _), Cs), memberchk(St, [compilee, partielle, non_prise_en_charge]),
                             detecteur_lot3(Nom, _, Role), etat_du_detecteur(Nom, actif),
                             atomes_de_la_formule(F, As), atomes_de_role(As, Role, Ps), Ps \== [],
                             atome_sans_preposition(N, L, Role, Ps, Cause) ), Ks0),
    msort(Ks0, Ks), clumped(Ks, Cl), findall(St-Role-Cause-N, member((St-Role-Cause)-N, Cl), Comptes).

% un élément par atome sans préposition source ; la lecture est tirée une fois par (ligne, rôle)
atome_sans_preposition(N, L, Role, Ps, Cause) :-
    (   catch(lecture_de_la_ligne(N, L, Ts), error(existence_error(lecture, _), _), fail)
    ->  member(E-X, Ps), \+ preposition_source(Ts, Role, E, X, _, _), Cause = introuvable
    ;   member(_-_, Ps), Cause = sans_lecture
    ).

% --- Lot 3 (suite) : C22, C23 et L3-14 (SPEC_LOT3_DETECTEURS.md § 7 ; SPEC_FUSION_M1.md § 3 ; DECISIONS_ORCHESTRATEUR_LOT3.md, L3-14) ------------------------------------------
%
% Trois détecteurs de plus, une raison chacun, appliqués APRÈS corriger_lot3/2 (corriger_lot3_suite/2 : même règle de ligne, ligne_a_raisons_c/3 : P-7, une compilee qui reçoit une raison devient
% partielle et perd la note recuperee(_), une partielle ou une non_prise_en_charge à requête reçoit la raison sans changer de statut). Ils ne changent ni Q_s ni Q_n ; ils n'emploient pas K.
% Choix : un prédicat à côté de corriger_lot3/2 (et non des clauses de detecteur_lot3/3) : detecteur_lot3/3 et detecteurs_lot3/1 nomment les seuls détecteurs de rôle (C20, C21) et leurs
% comptes (atomes_sans_preposition/2) ; la suite a sa propre liste, detecteur_lot3_suite/2.
%
%   C22 genitif_de_nom_d_action(N, X)           pour chaque atome relation(N, P, X) de Q_s avec P dans {de, du, des, d', of, 's} (L3-19, D6) dont la tête N a un type (lemme) qui satisfait C* (CRITERE_CSTAR.md)
%   C23 suffisante_insatisfiable(X, Y)          un distincts(A, B) de tête (conjoint atteint par des et seulement) avec A et B dans la même classe de meme de tête (clôture), ou deux nombre de tête
%                                               différents sur une classe ; {X, Y} = {A, B} dans l'ordre du libellé si les deux ont une position (SPEC_FUSION_M1.md § 3)
%   L3-14 identite_hors_domaine(X, Y)           une paire commune (meme entre deux variables qui portent un type et aucun nom) hors du domaine D (PREUVE_VARIANTES_VIRGULE.md § 3)
%         renforcement_non_inscrit(variantes_virgule)   la ligne a une paire commune dans D : la règle de renforcement n'est pas inscrite (L3-14)
%
% C22 : LA BASE EST CALCULÉE PAR LE MOTEUR, à partir des ressources de la base (WordNet 3.0 : lexfile/2, s/6, exc/3 ; WOLF : ressources:wolf/2 ; liens morphosémantiques :
% ressources:morphosem/5), et non lue dans cstar_base.pl, qui n'est que l'oracle différentiel (un lemme nouveau n'y figurerait pas). Les drapeaux d'un lemme (langue, lemme en minuscules) :
%   C1b   un sens du lemme est dans noun.act, noun.event ou noun.process (en : les sens WordNet du lemme, avec noun.exc ; fr : les sens WOLF du lemme)
%   C4ce  un MÊME sens est dans noun.act, noun.event, noun.process ou noun.communication et porte un lien morphosémantique `event` (morphosem(_, _, event, Sens, _))
%   gérondif (en)  lemme en -ing de plus de cinq lettres dont le radical (sans -ing, avec -e, ou sans la consonne doublée) est un verbe de WordNet
%   suffixe (fr)   lemme de plus de cinq lettres terminé par ation, ition, ution, sion, tion, ement, ment, age, ure, ance, ence, aison, ade ou « ée »
% C*(Langue, Lemme) = non exclu(Classe, Langue, Lemme) et ( ajoute(Langue, Lemme) ou C1b ou C4ce ou gérondif (en) ou suffixe (fr) ). Les listes fermées exclu_liste/3 et cstar_ajoute/3 sont celles de
% cstar.pl, telles quelles, avec leurs justifications. Si une ressource n'est pas accessible (module absent ou vide), c'est une erreur : jamais un repli (c22_ressources_accessibles/0).
% Une tête qui a plusieurs types (aucun cas dans l'index mesuré : la spécification est muette) satisfait C* si l'un de ses types le satisfait (chaque lemme avec ses exclusions).

detecteur_lot3_suite(c22, c22_raisons).
detecteur_lot3_suite(c23, c23_raisons).
detecteur_lot3_suite(l3_14, l3_14_raisons).

detecteurs_lot3_suite(Noms) :- findall(Nom, detecteur_lot3_suite(Nom, _), Noms).

% raisons_lot3_suite(+Compilation, -Raisons) : les raisons de C22, C23 et L3-14, dans l'ordre des détecteurs ; un détecteur qui échoue ou lève une exception ne se tait pas
raisons_lot3_suite(C, Rs) :-
    findall(R, ( detecteur_lot3_suite(Nom, Pred), detecter_suite(Nom, Pred, C, Rs1), member(R, Rs1) ), Rs).

detecter_suite(Nom, Pred, C, Rs) :-
    (   catch(call(Pred, C, Rs0), E, Rs0 = [detecteur_en_erreur(Nom, E)]) -> Rs = Rs0
    ;   Rs = [detecteur_en_echec(Nom)]
    ).

% corriger_lot3_suite(+Compilations0, -Compilations) : C22, C23 et L3-14 sur la liste de compilation/8, APRÈS corriger_lot3/2, ligne par ligne
corriger_lot3_suite(Cs0, Cs) :-
    must_be(list, Cs0),
    maplist(ligne_a_raisons_c(raisons_lot3_suite), Cs0, Cs).

c22_raisons(compilation(N, L, _, requete(_, F), _, _, _, _), Rs) :- genitif_de_nom_d_action(N, L, F, Rs).
c23_raisons(compilation(N, L, _, requete(_, F), _, _, _, _), Rs) :- suffisante_insatisfiable(N, L, F, Rs).
l3_14_raisons(C, Rs) :- decision_variantes_virgule(C, _, _, Rs).

% --- C22 -----------------------------------------------------------------------------------------------------------------------------------------------------------------

% genitif_de_nom_d_action(+N, +L, +F, -Raisons) : N et L (notation, langue) ; F la suffisante. Aucune lecture, aucun K.
genitif_de_nom_d_action(_N, L, F, Rs) :-
    atomes_de_la_formule(F, As),
    findall(genitif_de_nom_d_action(VN, VX),
            ( member(relation(v(VN), P, v(VX)), As), preposition_de_genitif(P), tete_d_un_nom_d_action(L, As, VN) ), Rs0),
    sort(Rs0, Rs).

% la préposition d'un génitif (L3-19, D6) : « de », « of », « 's » et les formes contractées ou élidées « du », « des », « d' » et leurs apostrophes typographiques « d’ » et « ’s » (U+2019, L3-23, D-2) (seule la forme de la préposition est élargie ; C* ne change pas)
preposition_de_genitif(P) :- memberchk(P, [de, of, '\'s', du, des, 'd\'', '’s', 'd’']).      % apostrophes droite et typographique (U+2019 ; décision L3-23, D-2)

tete_d_un_nom_d_action(L, As, VN) :- member(type(v(VN), T), As), atom(T), cstar_tete(L, T), !.

% cstar_tete(+Langue, +Lemme) : C* (fr | en). Le lemme est mis en minuscules ; une langue autre que fr ou en n'a aucune tête marquée.
cstar_tete(Lang, Lemme) :-
    memberchk(Lang, [fr, en]), downcase_atom(Lemme, L),
    \+ cstar_exclu(_, Lang, L),
    (   cstar_ajoute(Lang, L, _)
    ;   cstar_base(Lang, L)
    ), !.

cstar_base(Lang, L) :- cstar_drapeaux(Lang, L, 1, _, _).                       % C1b
cstar_base(Lang, L) :- cstar_drapeaux(Lang, L, _, 1, _).                       % C4ce
cstar_base(en, L)   :- cstar_drapeaux(en, L, _, _, 1).                         % gérondif nominalisé
cstar_base(fr, L)   :- cstar_suffixe_fr(L).                                    % suffixe nominal d'action

cstar_suffixe_fr(L) :-
    atom_length(L, N), N > 5,
    member(S, [ation, ition, ution, sion, tion, ement, ment, age, ure, ance, ence, aison, ade, 'ée']),
    sub_atom(L, _, _, 0, S), !.

% cstar_drapeaux(+Langue, +Lemme, -C1b, -C4ce, -Gerondif) : les drapeaux (0 ou 1) calculés sur les ressources ; mémorisés par lemme
:- dynamic cstar_drapeaux_memo/5, cstar_sens_en/2, cstar_sens_fr/2, cstar_verbe_en/1, cstar_exc_en/2, cstar_tables_pretes/0.

cstar_drapeaux(Lang, L, C1b, C4ce, Ger) :-
    (   cstar_drapeaux_memo(Lang, L, C1b0, C4ce0, Ger0) -> C1b = C1b0, C4ce = C4ce0, Ger = Ger0
    ;   cstar_tables,
        cstar_calcul(Lang, L, C1b0, C4ce0, Ger0),
        assertz(cstar_drapeaux_memo(Lang, L, C1b0, C4ce0, Ger0)),
        C1b = C1b0, C4ce = C4ce0, Ger = Ger0
    ).

cstar_calcul(en, L, C1b, C4ce, Ger) :-
    cle_wordnet(L, K), sens_en_du_lemme(K, Ss),
    drapeaux_des_sens(Ss, C1b, C4ce),
    (   gerondif_en(L) -> Ger = 1 ; Ger = 0 ).
cstar_calcul(fr, L, C1b, C4ce, 0) :-
    findall(S, cstar_sens_fr(L, S), Ss0), sort(Ss0, Ss),
    drapeaux_des_sens(Ss, C1b, C4ce).

% les sens du lemme (WordNet : index des noms, puis noun.exc si le lemme n'y est pas : le premier radical connu)
sens_en_du_lemme(K, Ss) :-
    (   cstar_sens_en(K, _) -> findall(S, cstar_sens_en(K, S), Ss0)
    ;   cstar_exc_en(K, B), cstar_sens_en(B, _) -> findall(S, cstar_sens_en(B, S), Ss0)
    ;   Ss0 = []
    ),
    sort(Ss0, Ss).

drapeaux_des_sens(Ss, C1b, C4ce) :-
    % N1 (revue Opus, L3-19) : chaque if-then-else a ses propres variables (S1, Lf1 ; S2, Lf2) ; partagées, S restait lié au premier sens qui qualifie C1b et C4ce n'examinait que ce sens
    (   member(S1, Ss), wordnet:lexfile(S1, Lf1), memberchk(Lf1, ['noun.act', 'noun.event', 'noun.process']) -> C1b = 1 ; C1b = 0 ),
    (   member(S2, Ss), wordnet:lexfile(S2, Lf2), memberchk(Lf2, ['noun.act', 'noun.event', 'noun.process', 'noun.communication']),
        ressources:morphosem(_, _, event, S2, _) -> C4ce = 1 ; C4ce = 0 ).

% le gérondif nominalisé : « -ing » (plus de cinq lettres) dont le radical, avec « e », ou sans la consonne doublée, est un verbe de WordNet
gerondif_en(L) :-
    atom_length(L, N), N > 5, sub_atom(L, _, _, 0, ing),
    R is N - 3, sub_atom(L, 0, R, _, Radical),
    (   Cand = Radical
    ;   atom_concat(Radical, e, Cand)
    ;   C4 is N - 4, C5 is N - 5, sub_atom(L, C4, 1, _, Ch), sub_atom(L, C5, 1, _, Ch), sub_atom(L, 0, C4, _, Cand)
    ),
    cstar_verbe_en(Cand), !.

% le lemme en minuscules, les espaces en « _ » (la clé de l'index de WordNet)
cle_wordnet(W, K) :- downcase_atom(W, W1), atomic_list_concat(Ps, ' ', W1), atomic_list_concat(Ps, '_', K).

cstar_tables :-
    (   cstar_tables_pretes -> true
    ;   c22_ressources_accessibles,
        forall(wordnet:s(S, _, W, n, _, _), ( cle_wordnet(W, K), assertz(cstar_sens_en(K, S)) )),
        forall(wordnet:s(_, _, W, v, _, _), ( cle_wordnet(W, K), ( cstar_verbe_en(K) -> true ; assertz(cstar_verbe_en(K)) ) )),
        forall(wordnet:exc(n, F, B), assertz(cstar_exc_en(F, B))),
        forall(( ressources:wolf(S, W), integer(S), S >= 100000000, S < 200000000 ), ( downcase_atom(W, K), assertz(cstar_sens_fr(K, S)) )),
        assertz(cstar_tables_pretes)
    ).

% c22_ressources_accessibles : les quatre ressources de C* sont chargées et non vides ; sinon une erreur (aucun repli)
c22_ressources_accessibles :-
    forall(member(M:P/A, [wordnet:s/6, wordnet:lexfile/2, wordnet:exc/3, ressources:wolf/2, ressources:morphosem/5]),
           (   catch(( functor(G, P, A), \+ \+ M:clause(G, _) ), _, fail) -> true
           ;   throw(error(existence_error(ressource, M:P/A),
                           context(fidelite:c22_ressources_accessibles/0, 'C22 calcule sa base à partir de WordNet (lexfile, s, exc), de WOLF et des liens morphosémantiques : la base doit être chargée (oedipamaas:charger_base/1)')))
           )).

% Les listes fermées de C* (cstar.pl, gelé avec CRITERE_CSTAR.md), telles quelles.
% exclu : une classe écarte des noms qui ne désignent pas un événement, un acte ni un processus mais qu'un sens secondaire (acte, événement, ou un lien verbal fortuit) fait entrer dans la base.
cstar_exclu(Classe, Lang, Lemme) :- exclu_liste(Classe, Lang, Liste), memberchk(Lemme, Liste).

% représentation : image, symbole, modèle, figure : la relation est « représente », jamais un rôle
exclu_liste(representation, en, [caricature, figure, image, mark, model, painting, personification, portrait,
                                 representation, sign, symbol, emblem, insignia, picture, likeness]).
exclu_liste(representation, fr, [caricature, figure, image, insigne, marque, 'modèle', personnification,
                                 'représentation', signe, symbole, peinture, portrait, 'emblème', effigie]).
% partie : partie d'un tout (méronyme), partie du corps, bout, côté
exclu_liste(partie, en, [part, piece, portion, section, fragment, half, remainder, side, tip, quarter, head, foot,
                         hand, lip, bosom, arm, leg, eye, ear, shoulder, limb]).
exclu_liste(partie, fr, [partie, 'pièce', portion, section, segment, 'moitié', reste, 'côté', bout, 'tête', main,
                         pied, 'lèvre', chevelure, bras, jambe, oeil, 'œil', oreille, 'épaule', bouche, centre,
                         'façade', quart]).
% groupe : collectif, série, paire
exclu_liste(groupe, en, [group, series, collection, couple, pair, set, army, fleet, people, family, offspring]).
exclu_liste(groupe, fr, [groupe, 'série', collection, couple, paire, ensemble, 'armée', flotte, peuple, famille,
                         'descendance', troupeau]).
% type et forme : taxon, manière, aspect
exclu_liste(type_forme, en, [type, kind, sort, form, shape, variant, manner, aspect, variety, species]).
exclu_liste(type_forme, fr, [type, sorte, forme, aspect, variante, version, 'manière', 'espèce', apparence]).
% texte et récit : le récit ou le livre est un thème ou un objet, non l'événement du libellé (guide v2.1, § 5.6) ; la classe noun.communication sans lien `event` est déjà écartée par la base
% (C1b ne contient pas noun.communication, C4ce exige un lien `event` sur le même sens) ; cette liste écarte les textes dont un sens porte fortuitement ce lien
exclu_liste(texte_recit, en, [story, history, legend, tale, riddle, parable, epistle, letter, book]).
exclu_liste(texte_recit, fr, [histoire, 'récit', 'légende', conte, 'énigme', parabole, 'épître', lettre, livre, cantique]).
% temps : point ou période du temps
exclu_liste(temps, en, [time, period, moment, age, month, day, hour, season]).
exclu_liste(temps, fr, [moment, 'période', saison, heure, 'journée', jour, mois, 'âge', temps, instant, 'époque']).
% concret : objet, animal, personne, lieu, matière ; les noms en -ure, -age, -ment, -aison qui sont des objets
exclu_liste(concret, en, [bird, bull, castle, field, ladder, rock, box, reel, rattle, wind, stream, doctor,
                          attendant, soul, house, court, thunderbolt, mould, device, ball, deposit, sex, metalwork]).
exclu_liste(concret, fr, [armure, ceinture, personnage, maison, 'vêtement', nourriture, 'château', 'cité', porte,
                          piscine, pierre, rocher, rouleau, roulette, tuyau, fontaine, mer, 'vallée', champ, chemin,
                          oiseau, taureau, sang, ossement, 'âme', atelier, docteur, courbe, cour, lieu, pays]).
% discipline : l'art, la musique, la politique, la langue (domaine, non événement)
exclu_liste(discipline, en, [art, music, politics, language]).
exclu_liste(discipline, fr, [musique, politique, langage]).

% cstar_ajoute(Langue, Lemme, Justification) : noms d'action au sens du guide (§ 5.6) que la base manque ; aucun n'est dans une liste d'exclusion
cstar_ajoute(en, prophecy,    'acte de prophétiser (exemple de F-32) ; WordNet 3.0 ne relie pas prophecy à prophesy, le lien event est porté par un autre sens').
cstar_ajoute(en, repentance,  'acte de se repentir ; sens non act dans WordNet').
cstar_ajoute(en, incensation, 'acte d\'encenser ; absent de WordNet').
cstar_ajoute(en, passion,     'la Passion du Christ, événement ; le sens d\'événement manque dans WordNet').
cstar_ajoute(en, banquet,     'événement (festin) ; sens act/event absent dans WordNet').
cstar_ajoute(en, cult,        'acte du culte (équivalent de « culte » en français, déjà marqué) ; sens act absent').
cstar_ajoute(fr, 'prophétie', 'acte de prophétiser (exemple de F-32) ; hors C4ce comme prophecy').
cstar_ajoute(fr, supplice,    'acte de supplicier ; hors WOLF').
cstar_ajoute(fr, 'préparatif','acte de préparer (pluriel usuel) ; hors WOLF, sans suffixe').
cstar_ajoute(fr, repentir,    'acte de se repentir ; sens non act dans WOLF').
cstar_ajoute(fr, festin,      'événement (repas de fête) ; sens event absent dans WOLF').
cstar_ajoute(fr, 'conquête',  'acte de conquérir ; sens non act dans WOLF').

% --- C23 -----------------------------------------------------------------------------------------------------------------------------------------------------------------

% suffisante_insatisfiable(+N, +L, +F, -Raisons) : les conjoints de tête de F sont les atomes atteints depuis la racine par des et seulement (jamais par un ou) ; ≡ est la clôture des
% meme de tête. Un distincts(A, B) de tête avec A ≡ B (y compris A = B), ou deux nombre de tête différents sur une même classe, rend la suffisante insatisfiable : aucune substitution ne la
% rend vraie (NOYAU § 4.2). Un ou ailleurs dans F n'empêche pas C23 sur les conjoints de tête. Aucune lecture, aucun K.
suffisante_insatisfiable(_N, _L, F, Rs) :-
    findall(H, conjoint_de_tete(F, H), Hs),
    findall(R, conflit_de_tete(Hs, R), Rs0),
    sort(Rs0, Rs).

conjoint_de_tete(F, _) :- var(F), !, fail.
conjoint_de_tete(et(As), A) :- !, member(B, As), conjoint_de_tete(B, A).
conjoint_de_tete(ou(_), _) :- !, fail.
conjoint_de_tete(A, A).

conflit_de_tete(Hs, suffisante_insatisfiable(X, Y)) :-
    member(distincts(v(A), v(B)), Hs), classe_de_meme(Hs, [A], C), memberchk(B, C),
    dans_l_ordre_du_libelle(A, B, X, Y).
conflit_de_tete(Hs, suffisante_insatisfiable(X, Y)) :-
    member(nombre(v(A), K1), Hs), classe_de_meme(Hs, [A], C), member(B, C), member(nombre(v(B), K2), Hs), K1 \== K2,
    dans_l_ordre_du_libelle(A, B, X, Y).

% la classe de C0 sous la clôture des meme de tête
classe_de_meme(Hs, C0, C) :-
    findall(W, ( member(U, C0), ( member(meme(v(U), v(W)), Hs) ; member(meme(v(W), v(U)), Hs) ), \+ memberchk(W, C0) ), Ws0),
    sort(Ws0, Ws),
    (   Ws == [] -> C = C0 ; append(C0, Ws, C1), classe_de_meme(Hs, C1, C) ).

% --- L3-14 : le domaine D de la règle `variantes_virgule` (F-34 ; PREUVE_VARIANTES_VIRGULE.md § 3) ------------------------------------------------------------------
%
% Une paire M1b est un meme(X, Y) de Q_s dont les deux variables portent chacune un type ; une paire COMMUNE n'a, en plus, aucun nom d'un côté ni de l'autre (une paire à nom propre relève de M1,
% de la fusion). X et Y sont pris dans l'ordre du libellé. La règle de renforcement n'est pas inscrite (L3-14) : une paire commune dans D donne renforcement_non_inscrit(variantes_virgule), une
% paire commune hors de D donne identite_hors_domaine(X, Y) ; les deux raisons rendent la ligne non compilee. La distinction ne sert qu'à NOMMER la raison. En cas de doute sur l'appartenance à
% D, la paire est hors de D (identite_hors_domaine : le côté prudent).
%
% D = d1 à d12 de la preuve, resserrées par les quatre défauts de précision de la revue Opus (revue_opus/REVUE.md) :
%   d1  X et Y ont une position, dans la même phrase, I < J              d2  X et Y figurent chacun dans un seul atome meme
%   d3  le mot J a pour tête I, relation appos (ou appos:…)               d4  le mot I+1 est « , » (PUNCT) et tout mot entre la virgule et J a J pour tête
%   d5  le mot I est la racine                                            d6  tout dépendant de I autre que J est un det ou une ponctuation, ou un adjectif épithète (non participe)
%   d7  tout dépendant direct de J est un det, nummod, compound, flat ou punct, ou un adjectif épithète non participe, ou un nmod nominal introduit par un génitif
%   d8  tout mot après J est dans le sous-arbre de J ou une ponctuation  d9  langue fr ou en
%   d10 la ligne ne porte aucune note limite_necessaire(_) ET sa Q_n est N0, celle de requetes_iconclass:necessaire/2 (CE-1 : N1 = N0 à l'identité)
%   d11 la requête est de type scene                                      d12 toute variable de Q_s a une position e_P_I ou v_P_I
%   CE-3 (resserrement de d6) : un dépendant de I autre que J n'a pour dépendants que des ponctuations sans dépendant
%   CE-4 (resserrement de d7) : un dépendant det, nummod, compound, flat ou punct de J, et un adjectif épithète, n'a pour dépendants que des ponctuations sans dépendant
% CE-2 (plusieurs paires dans la nécessaire Q_n^D) n'a pas d'objet ici : la règle ne pose aucune Q_n^D (elle n'est pas inscrite).

% decision_variantes_virgule(+Compilation, -Dans, -Hors, -Raisons) : Dans et Hors sont les paires communes (X-Y, dans l'ordre du libellé) dans D et hors de D
decision_variantes_virgule(compilation(N, L, T, requete(_, F), Ne, _, Rs0, _), Dans, Hors, Rs) :-
    atomes_de_la_formule(F, As),
    paires_communes(As, Pc),
    (   Pc == [] -> Dans = [], Hors = [], Rs = []
    ;   conditions_de_ligne(L, T, F, Ne, Rs0, ok)
    ->  findall(X-Y, ( member(X-Y, Pc), debut_de_d(As, X, Y) ), Candidates),
        (   Candidates == [] -> Dans = [], Hors = Pc
        ;   classer_les_paires(N, L, As, Pc, Dans, Hors)
        )
    ;   Dans = [], Hors = Pc
    ),
    findall(identite_hors_domaine(X, Y), member(X-Y, Hors), Ri0), sort(Ri0, Ri),
    (   Dans == [] -> Rn = [] ; Rn = [renforcement_non_inscrit(variantes_virgule)] ),
    append(Ri, Rn, Rs).

classer_les_paires(N, L, As, Pc, Dans, Hors) :-
    lecture_avec_traits(N, L, Ph), jetons_avec_traits(Ph, Ts),
    partition(paire_dans_d(Ts, As), Pc, Dans, Hors).

% les paires communes de Q_s (atomes à toute profondeur), dans l'ordre du libellé, sans doublon
paires_communes(As, Ps) :-
    findall(A-B, ( member(meme(v(X), v(Y)), As), member(type(v(X), _), As), member(type(v(Y), _), As),
                   \+ member(nom(v(X), _), As), \+ member(nom(v(Y), _), As), dans_l_ordre_du_libelle(X, Y, A, B) ), Ps0),
    sort(Ps0, Ps).

% d9 à d12 et la part de d10 qui regarde la ligne
conditions_de_ligne(L, T, F, Ne, Rs, Etat) :-
    (   memberchk(L, [fr, en]), T == scene, \+ memberchk(limite_necessaire(_), Rs),
        necessaire_de_la_suffisante(F, Ne),
        \+ ( sub_term(v(V), F), \+ position_de_variable(V, _, _) )
    ->  Etat = ok ; Etat = ko ).

% N0 : requetes_iconclass:necessaire/2 sur les conjoints de F ; Ne doit lui être égale (l'identité)
necessaire_de_la_suffisante(F, requete(_, FnE)) :-
    (   F = et(Cs) -> true ; Cs = [F] ),
    requetes_iconclass:necessaire(Cs, Fn0), Fn0 == FnE.

% d1 et d2 : les seules conditions qui évitent de lire le libellé
debut_de_d(As, X, Y) :-
    position_de_variable(X, P, I), position_de_variable(Y, P, J), I < J,
    nombre_de_meme(As, X, 1), nombre_de_meme(As, Y, 1).

nombre_de_meme(As, V, K) :- findall(x, ( member(meme(v(A), v(B)), As), ( A == V ; B == V ) ), Xs), length(Xs, K).

% d1 à d8 sur la lecture : jetons t(Phrase, Rang, Forme, Lemme, Etiquette, Tete, Dependance, Traits)
paire_dans_d(Ts, As, X-Y) :-
    debut_de_d(As, X, Y),
    position_de_variable(X, P, I), position_de_variable(Y, P, J),
    memberchk(t(P, J, _, _, _, I, DY, _), Ts), base_de_dependance(DY, appos),                                   % d3
    I1 is I + 1, I1 < J, memberchk(t(P, I1, ',', _, 'PUNCT', _, _, _), Ts),                                   % d4
    forall(( member(t(P, K, _, _, _, H, _, _), Ts), K > I1, K < J ), H == J),
    memberchk(t(P, I, _, _, _, 0, _, _), Ts),                                                                 % d5
    forall(( member(t(P, K, _, _, Pos, I, D, Tr), Ts), K \== J ), premier_terme_admis(Ts, P, K, Pos, D, Tr)),  % d6 (CE-3)
    forall(member(t(P, K, _, _, Pos, J, D, Tr), Ts), second_terme_admis(Ts, P, K, Pos, D, Tr)),              % d7 (CE-4)
    sous_arbre_de_j_ou_ponctuation(Ts, P, J).                                                                   % d8

premier_terme_admis(Ts, P, K, Pos, D, Tr) :-
    (   base_de_dependance(D, B), memberchk(B, [det, punct]) -> true
    ;   Pos == 'ADJ', base_de_dependance(D, amod), \+ participe(Tr)
    ),
    sans_dependant_que_ponctuation(Ts, P, K).

second_terme_admis(Ts, P, K, Pos, D, Tr) :-
    (   base_de_dependance(D, B), memberchk(B, [det, nummod, compound, flat, punct])
    ->  sans_dependant_que_ponctuation(Ts, P, K)
    ;   Pos == 'ADJ', base_de_dependance(D, amod)
    ->  \+ participe(Tr), sans_dependant_que_ponctuation(Ts, P, K)
    ;   memberchk(Pos, ['NOUN', 'PROPN']), base_de_dependance(D, nmod)
    ->  findall(W, ( member(t(P, _, F, _, 'ADP', K, Dc, _), Ts), base_de_dependance(Dc, case), lot2_minuscule(F, W) ), Cs),
        findall(W, ( member(t(P, _, F, _, 'DET', K, Dd, _), Ts), base_de_dependance(Dd, det), lot2_minuscule(F, W), memberchk(W, [du, des]) ), Gs),
        (   Cs \== [] -> forall(member(W, Cs), memberchk(W, [de, 'd\'', 'd’', du, des, of])) ; Gs \== [] )
    ).

participe(Tr) :- is_list(Tr), memberchk('VerbForm'='Part', Tr).

% tout dépendant de K est une ponctuation (relation punct, étiquette PUNCT) qui n'a elle-même aucun dépendant
sans_dependant_que_ponctuation(Ts, P, K) :-
    forall(member(t(P, U, _, _, Pos, K, D, _), Ts),
           ( Pos == 'PUNCT', base_de_dependance(D, punct), \+ member(t(P, _, _, _, _, U, _, _), Ts) )).

sous_arbre_de_j_ou_ponctuation(Ts, P, J) :-
    forall(( member(t(P, K, _, _, Pos, _, _, _), Ts), K > J ), ( Pos == 'PUNCT' ; descend_de(Ts, P, J, K) )).

% K est dans le sous-arbre de J (J compris) : sa chaîne de têtes passe par J
descend_de(Ts, P, J, K) :- descend_de(Ts, P, J, K, [K]).
descend_de(_, _, J, J, _) :- !.
descend_de(Ts, P, J, K, Vus) :-
    memberchk(t(P, K, _, _, _, H, _, _), Ts), H \== 0, \+ memberchk(H, Vus), descend_de(Ts, P, J, H, [H|Vus]).

% la lecture corrigée d'une ligne (P-8) sous la forme des phrases de la lecture ; une ligne sans lecture n'a aucune phrase (les conditions ne s'établissent pas : hors du domaine)
lecture_avec_traits(N, L, Ph) :- ( requetes_iconclass:lecture_corrigee(N, L, Ph0) -> Ph = Ph0 ; Ph = [] ).

% jetons_avec_traits(+Phrases, -Jetons) : t(Phrase, Rang, Forme, Lemme, Etiquette, Tete, Dependance, Traits)
jetons_avec_traits(Ph, Ts) :-
    findall(t(P, I, F, Le, Pos, H, D, Tr), ( nth1(P, Ph, phrase(Ms)), member(mot(I, F, Le, Pos, Tr, H, D, _, _), Ms) ), Ts).
