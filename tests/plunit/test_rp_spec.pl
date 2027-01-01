/*  TESTS DE SPECIFICATION de la regle R-P (le possesseur d'un nom relationnel ne nomme pas l'individu).

    SPECIFICATION (fait foi) : docs/CAMPAGNE_B_RP.md (copie de SPEC_RP.md), v1 (25/12) citee par « § 1 » a « § 4 », I-P1 a I-P4, et
    amendement v2 (25/12) cite par « § 6 ». Les attendus changes par le § 6 gardent l'ancien attendu en commentaire (« v1 : »).
    D2 (R-C, R-K, D-a, D-c, D-d) : docs/CAMPAGNE_B_LOT1.md (v4). Les valeurs attendues viennent de ces deux textes et de rien d'autre.
    MISE A JOUR v3.1 (§ 7 I-P1', § 7.1 « Tests de la v2 ») : « aucune cle ajoutee » devient « seules les formes de R-P3 sont ajoutees ».
    Les retraits, « aucune cle de X seul », « aucune liste videe », « Kn garde » et les fiches non relationnelles (identite stricte)
    sont inchanges. Les anciens attendus changes sont gardes en commentaire (« v2 : »). R-P3 dans ces fiches : les mots cles
    relationnels de la fiche (tableau du § 4, listes ecrites dans ligne/5) et l'alternant du genitif anglais (« X'S R » <-> « R OF X »,
    liste anglaise seulement, egal_rp3/5) ; un nom a virgule ne recoit pas d'alternant.
    Ecrits SANS lire l'implementation de R-P (branche claude/rp-travail) pour la v1 ; la mise a jour du § 6 a ete faite apres lecture
    de son interface (noms, appels a WOLF), sans tirer aucun attendu de ses sorties.

    ETAT « AVANT » : references/definitions_avant_rp.pl, copie figee de definitions.pl au commit 7148226b (main, avant R-P), module renomme ;
    elle ne s'adapte JAMAIS d'apres le moteur.

    SANS DONNEES : libelles (libelles_lus:partie/7), mots cles, notations, petit lexique WordNet et petit WOLF (ressources:wolf/2, § 6 :
    « meme synset WordNet/WOLF ») ecrits ici. Les analyses du tableau du § 4
    sont celles de libelles_lus.pl de la base de reference (base_ref_2412b), recopiees comme ENTREES (pas comme attendus).

    CHEMIN DU SOCLE : OEDIPAMAAS_RACINE (racine d'un arbre du depot) ; sinon ../../oedipamaas/socle (fichier dans tests/plunit).
    GRAINES : graine fixee 20261225 (200 cas) ; OEDIPAMAAS_GRAINE (entier) fixe la graine du test « graine variable » (sinon l'horloge), ecrite
    sur la sortie d'erreur. OEDIPAMAAS_CAS_RP : nombre de cas (defaut 200).
    Lancement (locale UTF-8) : cd tests/plunit && swipl -g run_tests -t halt test_rp_spec.pl

    GROUPES
      rp_avant        precondition : les fixtures reproduisent dans l'etat fige les listes « avant » du § 4.
      rp_tableau      chaque ligne du § 4 (conditions/7 en et fr, et definition/3 de bout en bout).
      rp_formes       « X'S R », « X' R », « R OF X », « R DE X », « R D'X » ; X de plusieurs mots ; X court ; R de plusieurs mots ; « SON » mot et non sous-chaine.
      rp_non_relationnel  § 2 et I-P2 : tete de R nom propre, cle d'un individu, pas de genitif, X nom commun : liste inchangee.
      rp_sources      retrait quelle que soit la source (libelle, mot cle, variante, autre langue) ; D-c (rang egal) ; D-a ; autre personne gardee.
      rp_protections  § 1, puce 2 : X n'est plus un mot de Kn pour la regle 2, noms_de_la_personne/3.
      rp_ambigu       lectures proposees pour des points que la specification ne tranche pas sans ambiguite (un echec = « a decider »).
      rp_types        type classe / attribut : inchange ; recit : applique.
      rp_amendement_v2  § 6 : meme relation (traduction), cle qui contient R, variante entre parentheses, D-d retire, WOLF absent.
      rp_metamorphique  I-P2 : meme fiche, Kn rendu non relationnel ou type change : liste identique a l'etat d'avant.
      rp_i_p1_prime   le comparateur des attendus v3 lui-meme (positif, negatif, limite) : il n'est pas vide.
      rp_generateur   200 cas tires, oracle : avant moins les cles du possesseur, plus l'alternant anglais (I-P1', I-P2). */
:- dynamic iconclass:mot_cle/3, iconclass:libelle/3, iconclass:n/1, iconclass:enfant/3, libelles_lus:partie/7.
:- dynamic wordnet:s/6, wordnet:lexfile/2, wordnet:hyp/2, wordnet:ins/2, wordnet:exc/3, wordnet:fr/3, ressources:wolf/2.
:- multifile user:file_search_path/2.
:- dynamic user:file_search_path/2.
:- encoding(utf8).

:- ( getenv('OEDIPAMAAS_RACINE', R0), R0 \== '' -> atom_concat(R0, '/oedipamaas/socle', S)
   ; prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S) ),
   assertz(user:file_search_path(socle, S)),
   format(user_error, "socle teste : ~w~n", [S]).

:- use_module(socle(definitions), []).
:- use_module(socle(raisonnement), []).
:- use_module(socle(sujets), []).
:- use_module(socle(morphologie), []).
:- use_module(socle(fidelite), []).
:- use_module(references/definitions_avant_rp, []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).

% ================================================================================================================================
% Lexique : des noms communs (en minuscules), dont JOHN et PETER (homonymes reels de WordNet, mais cles d'individus : § 1)
% ================================================================================================================================
noms_communs([son, wife, daughter, sister, mother, father, brother, widow, child, head, page, niece, queen, king, heaven, god,
              john, peter, tyrant, founder, order, friend, angel, apostle, bishop, saint, servant, nurse, story, second, cathedral, martyr, forty]).
installer_lexique :-
    forall(member(F, [s/6, lexfile/2, hyp/2, ins/2, exc/3, fr/3]), ( F = N/A, functor(H, N, A), retractall(wordnet:H) )),
    noms_communs(Ns),
    forall(nth1(I, Ns, W), ( S is 100000000 + I, assertz(wordnet:s(S, 1, W, n, 1, 5)), assertz(wordnet:lexfile(S, 'noun.person')) )),
    assertz(wordnet:s(100000900, 1, 'Orion', n, 1, 0)), assertz(wordnet:ins(100000900, 100000001)),
    assertz(wordnet:s(100000901, 1, 'Noah', n, 1, 0)), assertz(wordnet:ins(100000901, 100000001)),
    assertz(wordnet:exc(n, children, child)), assertz(wordnet:exc(n, wives, wife)),
    installer_wolf,
    morphologie:indexer.

% le petit WOLF (§ 6 : la traduction de R est « un meme synset WordNet/WOLF » : SON - FILS, WIFE - FEMME/EPOUSE...) : memes synsets
traduction(son, fils). traduction(wife, femme). traduction(wife, 'épouse'). traduction(daughter, fille). traduction(sister, soeur).
traduction(mother, 'mère'). traduction(father, 'père'). traduction(brother, 'frère'). traduction(widow, veuve). traduction(child, enfant).
traduction(head, 'tête'). traduction(page, page). traduction(niece, 'nièce'). traduction(queen, reine). traduction(friend, ami).
traduction(friend, amie).
installer_wolf :-
    retractall(ressources:wolf(_, _)), noms_communs(Ns),
    forall(( traduction(E, F), nth1(I, Ns, E) ), ( S is 100000000 + I, assertz(ressources:wolf(S, F)) )).

% des individus de la base (§ 1 : « la cle d'un individu de la base »)
installer_individus :-
    assertz(iconclass:n('11H(...)')),
    forall(member(L-T, [en-'male saints (with NAME)', fr-'saints (NOM)']), assertz(iconclass:libelle('11H(...)', L, T))),
    forall(nth1(I, ['JOHN'-'John', 'PETER'-'Peter'], K-Nom),
           ( format(atom(N), '11H(~w)', [K]), format(atom(Kw), '~w (St)', [Nom]),
             assertz(iconclass:n(N)), assertz(iconclass:enfant('11H(...)', N, I)),
             assertz(iconclass:libelle(N, en, Nom)), assertz(iconclass:libelle(N, fr, Nom)),
             assertz(iconclass:mot_cle(N, en, Kw)),
             phrase_de(Nom, Ph),
             assertz(libelles_lus:partie(N, en, 1, propre, Nom, [], Ph)) )).

% ================================================================================================================================
% Jetons fictifs (separes par des espaces)
% ================================================================================================================================
initiale_majuscule(W) :- sub_atom(W, 0, 1, _, C), char_type(C, upper(_)).
categorie(W, C) :-
    (   memberchk(W, [',', ';', ':', '.', '-', '\'']) -> C = 'PUNCT'
    ;   memberchk(W, ['\'s']) -> C = 'PART'
    ;   memberchk(W, [the, a, an, le, la, les, un, une, 'l\'', 'l’']) -> C = 'DET'
    ;   memberchk(W, [of, de, du, des, 'd\'', 'd’', von, van, da, di, with, avec, in, dans]) -> C = 'ADP'
    ;   memberchk(W, [and, et, or, ou]) -> C = 'CCONJ'
    ;   initiale_majuscule(W) -> C = 'PROPN'
    ;   C = 'NOUN'
    ).
% le lemme des pluriels francais des fixtures, comme le donne l'analyseur
pluriel(filles, fille). pluriel(enfants, enfant).
phrase_de(Texte, [phrase(Ms)]) :-
    atomic_list_concat(Ws0, ' ', Texte), exclude(==(''), Ws0, Ws),
    findall(M, ( nth1(I, Ws, W), categorie(W, C), ( C == 'PROPN' -> L = W ; downcase_atom(W, L0), ( pluriel(L0, L) -> true ; L = L0 ) ),
                 D is I * 10, Fi is D + 5, M = mot(I, W, L, C, [], 0, dep, D, Fi) ), Ms).

% etat(N, Labs, Kws) : Labs = lab(L, Texte, Marques) | reel(L, Texte, Marques, Phrases)
etat(N, Labs, Kws) :-
    installer_lexique,
    retractall(libelles_lus:partie(_, _, _, _, _, _, _)), retractall(iconclass:mot_cle(_, _, _)),
    retractall(iconclass:libelle(_, _, _)), retractall(iconclass:n(_)), retractall(iconclass:enfant(_, _, _)),
    ( catch(retractall(raisonnement:nom_notation(_, _)), _, true) -> true ; true ),
    ( catch(retractall(raisonnement:def(_, _, _)), _, true) -> true ; true ),
    installer_individus,
    assertz(iconclass:n(N)),
    forall(member(Lab, Labs), installer_label(N, Lab)),
    forall(member(kw(L, K), Kws), assertz(iconclass:mot_cle(N, L, K))),
    abolish_all_tables.
% le libelle brut (iconclass:libelle/3) accompagne la lecture : « fils de Filippe (Philippe) »
installer_label(N, lab(L, T, Ms)) :- phrase_de(T, Ph), assertz(libelles_lus:partie(N, L, 1, propre, T, Ms, Ph)),
    foldl([M, A0, A]>>( M = variante(V) -> format(atom(A), '~w (~s)', [A0, V]) ; A = A0 ), Ms, T, Brut),
    assertz(iconclass:libelle(N, L, Brut)).
installer_label(N, reel(L, T, Ms, Ph)) :- assertz(libelles_lus:partie(N, L, 1, propre, T, Ms, Ph)),
    ( brut(N, L, Brut) -> true ; Brut = T ), assertz(iconclass:libelle(N, L, Brut)).
% libelles bruts reels (iconclass.pl de la base de reference), entrees
brut('82A(FILIPPO\'S SON)', fr, 'fils de Filippe (Philippe)').
brut('98C(DION\'S WIFE)', en, '(story of) the wife of Dion, tyrant of Syracuse').
brut('98C(DION\'S WIFE)', fr, '(histoire de) la femme de Dion, tyran de Syracuse').
brut('98C(HASDRUBAL\'S WIFE)', en, '(story of) the wife of Hasdrubal').
brut('98C(HASDRUBAL\'S WIFE)', fr, '(histoire de) la femme d\'Hasdrubal').
brut('11I62(NOAH\'S SONS)', en, 'Noah\'s sons (not in biblical context)').
brut('11I62(NOAH\'S SONS)', fr, 'les fils de Noé (hors du contexte biblique)').
brut('95B(ORION\'S DAUGHTERS)', en, '(story of) the daughters of Orion').
brut('95B(ORION\'S DAUGHTERS)', fr, '(histoire de) Pasiphaé').

liste(Mod, Type, N, L, Ks) :-
    b_setval(definitions_langue, L), nb_setval(definitions_langue, L),
    libelles_lus:partie(N, L, 1, _, Net, Ms, Ph),
    (   Mod:conditions(Type, N, L, Net, Ph, Ms, Cs), memberchk(nom(r, Ks0), Cs) -> sort(Ks0, Ks) ; Ks = '$sans_liste' ).
apres(Type, N, L, Ks) :- liste(definitions, Type, N, L, Ks), !.
avant(Type, N, L, Ks) :- liste(definitions_avant_rp, Type, N, L, Ks), !.

meme(Ks, Attendu) :- is_list(Ks), sort(Ks, S1), sort(Attendu, S2), S1 == S2.
egal(Contexte, Obtenu, Attendu) :-
    (   meme(Obtenu, Attendu) -> true
    ;   format(user_error, "~w : obtenu ~q, attendu ~q~n", [Contexte, Obtenu, Attendu]), fail ).

% ---------------- I-P1' (§ 7) : « aucune cle n'est ajoutee sauf les formes de R-P3 ; aucune liste n'est videe ; Kn est garde » ----------------
% l'alternant anglais de Kn (§ 7, « Alternance du genitif anglais ») ; un nom a virgule n'en recoit pas (§ 7.1, « Etendue ») ; « R DE X »
% et « R D'X » sont francais : aucune alternance. Apres un X en S, « X' R » et « X'S R » sont deux ecritures du meme genitif.
alternants(Kn, []) :- sub_atom(Kn, _, _, _, ', '), !.
alternants(Kn, [A]) :- member(G, ['\'S ', '\' ']), sub_atom(Kn, B, _, A0, G), !,
    sub_atom(Kn, 0, B, _, X), sub_atom(Kn, _, A0, 0, R), atomic_list_concat([R, ' OF ', X], A).
alternants(Kn, As) :- sub_atom(Kn, B, 4, A0, ' OF '), !,
    sub_atom(Kn, 0, B, _, R), sub_atom(Kn, _, A0, 0, X), atomic_list_concat([X, '\'S ', R], A1),
    ( sub_atom(X, _, 1, 0, 'S') -> atomic_list_concat([X, '\' ', R], A2), As = [A1, A2] ; As = [A1] ).
alternants(_, []).
% egal_rp3(Contexte, N, Langue, Obtenu, Base) : Obtenu = Base, plus, en anglais, l'alternant de Kn (exige : « l'autre est ajoutee a la
% liste anglaise »), et rien d'autre ; rien de Base ne manque.
egal_rp3(Contexte, N, L, Obtenu, Base) :-
    nom_entre_parentheses(N, Kn), alternants(Kn, As),
    (   L == en, As \== []
    ->  (   is_list(Obtenu), sort(Obtenu, O), sort(Base, B), subtract(B, O, []), subtract(O, B, Aj), subtract(Aj, As, []),
            once(( member(A, As), memberchk(A, O) )) -> true
        ;   format(user_error, "~w : obtenu ~q, attendu ~q plus un de ~q (et rien d'autre)~n", [Contexte, Obtenu, Base, As]), fail )
    ;   egal(Contexte, Obtenu, Base) ).

% egal_ou_alternant : comme egal, l'alternant anglais de Kn admis sans etre exige (cles_propres/3, nom a titre)
% (v2 : egal strict) Le § 7 parle des « listes » et ne dit rien de cles_propres/3 : l'alternant anglais y est admis, pas exige.
egal_ou_alternant(Ctx, N, L, Obtenu, Base) :-
    nom_entre_parentheses(N, Kn), ( L == en -> alternants(Kn, As) ; As = [] ),
    (   is_list(Obtenu), sort(Obtenu, O), sort(Base, B), subtract(B, O, []), subtract(O, B, Aj), subtract(Aj, As, []) -> true
    ;   format(user_error, "~w : obtenu ~q, attendu ~q, admis en plus ~q~n", [Ctx, Obtenu, Base, As]), fail ).
% verifie(Type, N, En, Fr) : listes attendues dans l'etat teste
verifie(Type, N, En, Fr) :-
    forall(member(L-E, [en-En, fr-Fr]),
           (   libelles_lus:partie(N, L, 1, _, _, _, _)
           ->  apres(Type, N, L, Ks), egal_rp3(N-L, N, L, Ks, E)
           ;   true )).
verifie_avant(Type, N, En, Fr) :-
    forall(member(L-E, [en-En, fr-Fr]),
           (   libelles_lus:partie(N, L, 1, _, _, _, _)
           ->  avant(Type, N, L, Ks), egal(avant-N-L, Ks, E)
           ;   true )).
inchange(Type, N) :-
    forall(( member(L, [en, fr]), libelles_lus:partie(N, L, 1, _, _, _, _) ),
           ( avant(Type, N, L, A), apres(Type, N, L, B), egal(inchange-N-L, B, A) )).

cas(N, En, Fr, Vs, Kws) :-           % libelles en et fr, variantes francaises, mots cles
    findall(variante(S), ( member(V, Vs), atom_string(V, S) ), Ms),
    etat(N, [lab(en, En, []), lab(fr, Fr, Ms)], Kws).

% ================================================================================================================================
% Analyses reelles des libelles du § 4 (entrees)
% ================================================================================================================================
reelle('82A(FILIPPO\'S SON)', [
    reel(en, 'Filippo\'s son', [], [phrase([mot(1,'Filippo','Filippo','PROPN',['Number'='Sing'],3,'nmod:poss',0,7),mot(2,'\'s','\'s','PART',[],1,case,7,9),mot(3,son,son,'NOUN',['Number'='Sing'],0,root,10,13)])]),
    reel(fr, 'fils de Filippe', [variante("Philippe")], [phrase([mot(1,fils,fils,'NOUN',['Gender'='Masc','Number'='Sing'],0,root,0,4),mot(2,de,de,'ADP',[],3,case,5,7),mot(3,'Filippe','Filippe','PROPN',[],1,nmod,8,15)])])],
    [kw(en, 'Filippo\'s son'), kw(fr, 'fils de Filippe')], individu).
reelle('98C(DION\'S WIFE)', [
    reel(en, 'the wife of Dion, tyrant of Syracuse', [recit], [phrase([mot(1,the,the,'DET',['Definite'='Def','PronType'='Art'],2,det,0,3),mot(2,wife,wife,'NOUN',['Number'='Sing'],0,root,4,8),mot(3,of,of,'ADP',[],4,case,9,11),mot(4,'Dion','Dion','PROPN',['Number'='Sing'],2,nmod,12,16),mot(5,',',',','PUNCT',[],2,punct,16,17),mot(6,tyrant,tyrant,'NOUN',['Number'='Sing'],2,appos,18,24),mot(7,of,of,'ADP',[],8,case,25,27),mot(8,'Syracuse','Syracuse','PROPN',['Number'='Sing'],6,nmod,28,36)])]),
    reel(fr, 'la femme de Dion, tyran de Syracuse', [recit], [phrase([mot(1,la,le,'DET',['Definite'='Def','Gender'='Fem','Number'='Sing','PronType'='Art'],2,det,0,2),mot(2,femme,femme,'NOUN',['Gender'='Fem','Number'='Sing'],0,root,3,8),mot(3,de,de,'ADP',[],4,case,9,11),mot(4,'Dion','Dion','PROPN',[],2,nmod,12,16),mot(5,',',',','PUNCT',[],6,punct,16,17),mot(6,tyran,tyran,'NOUN',['Gender'='Masc','Number'='Sing'],2,appos,18,23),mot(7,de,de,'ADP',[],8,case,24,26),mot(8,'Syracuse','Syracuse','PROPN',[],6,nmod,27,35)])])],
    [kw(en, 'Dion\'s wife'), kw(fr, 'femme de Dion')], recit).
reelle('98C(HASDRUBAL\'S WIFE)', [
    reel(en, 'the wife of Hasdrubal', [recit], [phrase([mot(1,the,the,'DET',['Definite'='Def','PronType'='Art'],2,det,0,3),mot(2,wife,wife,'NOUN',['Number'='Sing'],0,root,4,8),mot(3,of,of,'ADP',[],4,case,9,11),mot(4,'Hasdrubal','Hasdrubal','PROPN',['Number'='Sing'],2,nmod,12,21)])]),
    reel(fr, 'la femme d\'Hasdrubal', [recit], [phrase([mot(1,la,le,'DET',['Definite'='Def','Gender'='Fem','Number'='Sing','PronType'='Art'],2,det,0,2),mot(2,femme,femme,'NOUN',['Gender'='Fem','Number'='Sing'],0,root,3,8),mot(3,'d\'',de,'ADP',[],4,case,9,11),mot(4,'Hasdrubal','Hasdrubal','PROPN',[],2,nmod,11,20)])])],
    [kw(en, 'Hasdrubal\'s wife'), kw(fr, 'femme d\'Hasdrubal')], recit).
reelle('11I62(NOAH\'S SONS)', [
    reel(en, 'Noah\'s sons', [exclusion("not in biblical context")], [phrase([mot(1,'Noah','Noah','PROPN',['Number'='Sing'],3,'nmod:poss',0,4),mot(2,'\'s','\'s','PART',[],1,case,4,6),mot(3,sons,son,'NOUN',['Number'='Plur'],0,root,7,11)])]),
    reel(fr, 'les fils de Noé', [exclusion("hors du contexte biblique")], [phrase([mot(1,les,le,'DET',['Definite'='Def','Gender'='Masc','Number'='Plur','PronType'='Art'],2,det,0,3),mot(2,fils,fils,'NOUN',['Gender'='Masc','Number'='Plur'],0,root,4,8),mot(3,de,de,'ADP',[],4,case,9,11),mot(4,'Noé','Noé','PROPN',[],2,nmod,12,15)])])],
    [kw(en, 'Noah\'s sons'), kw(fr, 'fils de Noé (les)')], individu).
reelle('95B(ORION\'S DAUGHTERS)', [
    reel(en, 'the daughters of Orion', [recit], [phrase([mot(1,the,the,'DET',['Definite'='Def','PronType'='Art'],2,det,0,3),mot(2,daughters,daughter,'NOUN',['Number'='Plur'],0,root,4,13),mot(3,of,of,'ADP',[],4,case,14,16),mot(4,'Orion','Orion','PROPN',['Number'='Sing'],2,nmod,17,22)])]),
    reel(fr, 'Pasiphaé', [recit], [phrase([mot(1,'Pasiphaé','Pasiphaer','VERB',['Gender'='Masc','Number'='Sing','Tense'='Past','VerbForm'='Part'],0,root,0,8)])])],
    [kw(en, 'Menippe'), kw(en, 'Metioche'), kw(en, 'Orion\'s daughters'), kw(fr, 'Pasiphaé')], recit).

etat_reel(N, Type) :- reelle(N, Labs, Kws, Type), etat(N, Labs, Kws).

% ligne du § 4 : notation, liste avant (en, fr), liste attendue (en, fr)
% v2 : FILIPPO'S SON : ['FILIPPO\'S SON'] deux fois ; DION, HASDRUBAL, NOAH : [Kn] deux fois ; ORION : [Kn, PASIPHAE] deux fois.
% v3.1 : memes retraits ; s'ajoutent les formes de R-P3 tirees des mots cles de la fiche (§ 7, § 7.1 : « fils de Noe » admis) et l'alternant.
ligne('82A(FILIPPO\'S SON)', ['FILIPPO', 'FILIPPO\'S SON'], ['FILIPPE', 'FILIPPO', 'FILIPPO\'S SON', 'PHILIPPE'],
      ['FILIPPO\'S SON', 'SON OF FILIPPO'], ['FILIPPO\'S SON', 'FILS DE FILIPPE']).
ligne('98C(DION\'S WIFE)', ['DION', 'DION\'S WIFE'], ['DION', 'DION\'S WIFE'],
      ['DION\'S WIFE', 'WIFE OF DION'], ['DION\'S WIFE', 'FEMME DE DION']).
ligne('98C(HASDRUBAL\'S WIFE)', ['HASDRUBAL', 'HASDRUBAL\'S WIFE'], ['HASDRUBAL', 'HASDRUBAL\'S WIFE'],
      ['HASDRUBAL\'S WIFE', 'WIFE OF HASDRUBAL'], ['HASDRUBAL\'S WIFE', 'FEMME D\'HASDRUBAL']).
ligne('11I62(NOAH\'S SONS)', ['NOAH', 'NOAH\'S SONS'], ['NOAH', 'NOAH\'S SONS'],
      ['NOAH\'S SONS', 'SONS OF NOAH'], ['NOAH\'S SONS', 'FILS DE NOE']).
ligne('95B(ORION\'S DAUGHTERS)', ['ORION', 'ORION\'S DAUGHTERS', 'PASIPHAE'], ['ORION', 'ORION\'S DAUGHTERS', 'PASIPHAE'],
      ['ORION\'S DAUGHTERS', 'DAUGHTERS OF ORION', 'PASIPHAE'], ['ORION\'S DAUGHTERS', 'PASIPHAE']).

john_of_god(N) :-
    N = '11H(JOHN OF GOD)',
    etat(N, [lab(en, 'John of God of Granada , the founder of the order', []), lab(fr, 'Jean de Dieu , de Grenade , fondateur', [])],
         [kw(en, 'John of God (St)'), kw(fr, 'Jean de Dieu (St)')]).

% ================================================================================================================================
% Le comparateur des attendus v3 : il accepte ce que I-P1' permet et refuse le reste (non vide)
:- begin_tests(rp_i_p1_prime).
kf('82A(FILIPPO\'S SON)').
test(positif) :- kf(N), egal_rp3(t, N, en, ['SON OF FILIPPO', 'FILIPPO\'S SON'], ['FILIPPO\'S SON']),
    egal_rp3(t, N, fr, ['FILIPPO\'S SON'], ['FILIPPO\'S SON']).
test(negatif, [forall(member(L-O, [en-['FILIPPO\'S SON', 'SON OF FILIPPO', 'FILIPPO'],      % cle de X seul
                                  en-['FILIPPO\'S SON'],                                    % alternant absent
                                  en-['SON OF FILIPPO'],                                    % Kn perdu
                                  en-[],                                                    % liste videe
                                  fr-['FILIPPO\'S SON', 'SON OF FILIPPO']])), fail]) :-       % alternant anglais en francais
    kf(N), egal_rp3(t, N, L, O, ['FILIPPO\'S SON']).
test(limite_virgule) :- alternants('MARTYRS OF SEBASTE, FORTY', []), alternants('SHAKESPEARE, THE MERCHANT OF VENICE', []).
test(limite_x_en_s) :- alternants('SISTER OF ORESTES', ['ORESTES\'S SISTER', 'ORESTES\' SISTER']),
    alternants('ORESTES\' SISTER', ['SISTER OF ORESTES']).
test(limite_francais) :- alternants('PAGE DE FILIPPO', []), alternants('PAGE D\'ALBERTO', []).
:- end_tests(rp_i_p1_prime).

% ================================================================================================================================
:- begin_tests(rp_avant).
test(tableau_avant, [forall(ligne(N, AEn, AFr, _, _))]) :- etat_reel(N, T), verifie_avant(T, N, AEn, AFr).
:- end_tests(rp_avant).

:- begin_tests(rp_tableau).
test(filippo) :- tableau('82A(FILIPPO\'S SON)').
test(dion) :- tableau('98C(DION\'S WIFE)').
test(hasdrubal) :- tableau('98C(HASDRUBAL\'S WIFE)').
test(noah) :- tableau('11I62(NOAH\'S SONS)').
test(orion_pasiphae_gardee) :- tableau('95B(ORION\'S DAUGHTERS)').
test(john_of_god_inchangee) :- john_of_god(N), inchange(individu, N), apres(individu, N, en, Ks), assertion(memberchk('JOHN OF GOD', Ks)).
% de bout en bout par definition/3 (le type vient de type_de_libelle : marque [recit])
test(definition_bout_en_bout, [forall(member(N, ['98C(DION\'S WIFE)', '98C(HASDRUBAL\'S WIFE)', '95B(ORION\'S DAUGHTERS)']))]) :-
    etat_reel(N, _), ligne(N, _, _, En, Fr),
    forall(member(L-E, [en-En, fr-Fr]), bout_en_bout(N, L, E)).
bout_en_bout(N, L, E) :-
    once(definitions:definition(N, L, def(Type, Exige, _, _, _))), assertion(Type == recit),
    once(( member(un_de(Alts), Exige), member([nom(Ks)], Alts) )), egal(definition-N-L, Ks, E).
tableau(N) :- etat_reel(N, T), ligne(N, _, _, En, Fr), verifie(T, N, En, Fr).
:- end_tests(rp_tableau).

% ================================================================================================================================
:- begin_tests(rp_formes).
% positif / forme X'S R
test(genitif_s) :- cas('98C(DION\'S WIFE)', 'the wife of Dion', 'la femme de Dion', [], []),
    verifie(individu, '98C(DION\'S WIFE)', ['DION\'S WIFE'], ['DION\'S WIFE']).
test(genitif_s_dans_le_libelle) :- cas('98C(DION\'S WIFE)', 'Dion \'s wife', 'la femme de Dion', [], []),
    verifie(individu, '98C(DION\'S WIFE)', ['DION\'S WIFE'], ['DION\'S WIFE']).
% forme X' R
test(genitif_apostrophe_seule) :- N = '95A(ORESTES\' SISTER)',
    cas(N, 'the sister of Orestes', 'la soeur d\' Oreste', [], []), verifie(individu, N, ['ORESTES\' SISTER'], ['ORESTES\' SISTER']).
test(genitif_apostrophe_dans_le_libelle) :- N = '95A(ORESTES\' SISTER)',
    cas(N, 'Orestes \' sister', 'la soeur d\' Oreste', [], [kw(en, 'Orestes (St)')]), verifie(individu, N, ['ORESTES\' SISTER'], ['ORESTES\' SISTER']).
test(r_of_x) :- N = '98C(WIFE OF DION)',
    cas(N, 'the wife of Dion', 'la femme de Dion', [], []), verifie(individu, N, ['WIFE OF DION'], ['WIFE OF DION']).
test(r_de_x) :- N = '98C(PAGE DE FILIPPO)',
    cas(N, 'the page of Filippo', 'le page de Filippe', [], []), verifie(individu, N, ['PAGE DE FILIPPO'], ['PAGE DE FILIPPO']).
test(r_d_x) :- N = '98C(PAGE D\'ALBERTO)',
    cas(N, 'the page of Alberto', 'le page d\' Alberto', [], [kw(en, 'Alberto (St)')]),
    verifie(individu, N, ['PAGE D\'ALBERTO'], ['PAGE D\'ALBERTO']).
test(x_de_plusieurs_mots_of) :- N = '11H(SISTER OF MARY MAGDALEN)',
    cas(N, 'the sister of Mary Magdalen', 'la soeur de Marie Madeleine', [], []),
    verifie(individu, N, ['SISTER OF MARY MAGDALEN'], ['SISTER OF MARY MAGDALEN']).
test(x_de_plusieurs_mots_genitif) :- N = '11H(MARY MAGDALEN\'S SISTER)',
    cas(N, 'the sister of Mary Magdalen', 'la soeur de Marie Madeleine', [], []),
    verifie(individu, N, ['MARY MAGDALEN\'S SISTER'], ['MARY MAGDALEN\'S SISTER']).
test(r_de_plusieurs_mots_genitif) :- N = '98C(DION\'S SECOND WIFE)',
    cas(N, 'the second wife of Dion', 'la seconde femme de Dion', [], []),
    verifie(individu, N, ['DION\'S SECOND WIFE'], ['DION\'S SECOND WIFE']).
test(r_de_plusieurs_mots_of) :- N = '98C(SECOND WIFE OF DION)',
    cas(N, 'the second wife of Dion', 'la seconde femme de Dion', [], []),
    verifie(individu, N, ['SECOND WIFE OF DION'], ['SECOND WIFE OF DION']).
test(tete_au_pluriel_irregulier) :- N = '98C(DION\'S CHILDREN)',
    cas(N, 'the children of Dion', 'les enfants de Dion', [], []), verifie(individu, N, ['DION\'S CHILDREN'], ['DION\'S CHILDREN']).
% limite : X de trois lettres, « est X » (D-a exigerait 4 lettres)
test(x_court) :- N = '71C(LOT\'S WIFE)',
    cas(N, 'the wife of Lot', 'la femme de Loth', [], [kw(en, 'Lot (St)')]), verifie(individu, N, ['LOT\'S WIFE'], ['LOT\'S WIFE']).
% limite negative : X court, l'autre graphie LOTH sans complement de rang egal et sans prefixe de 4 lettres : pas retiree
test(x_court_graphie_sans_rang_gardee) :- N = '71C(LOT\'S WIFE)',
    cas(N, 'the wife of Lot', 'Sodome', [], [kw(fr, 'Loth (St)')]),
    apres(individu, N, fr, Ks), assertion(memberchk('LOTH', Ks)), assertion(\+ memberchk('LOT', Ks)).
% limite : « contient R » se lit en mots : THOMSON contient les lettres SON et doit etre retire
test(mot_pas_sous_chaine) :- N = '82A(THOMSON\'S SON)',
    cas(N, 'the son of Thomson', 'le fils de Thomson', [], [kw(en, 'Thomson (St)')]),
    verifie(individu, N, ['THOMSON\'S SON'], ['THOMSON\'S SON']).
% I-P1 limite : seules des cles de X autour de Kn : il reste Kn, jamais une liste vide
test(jamais_vide) :- N = '82A(FILIPPO\'S SON)',
    cas(N, 'the son of Filippo', 'le fils de Filippo', ['Filippo'], [kw(en, 'Filippo (St)'), kw(fr, 'Filippo (St)')]),
    verifie(individu, N, ['FILIPPO\'S SON'], ['FILIPPO\'S SON']).
% AJOUTES APRES L'ANALYSE DES MUTANTS (attendus tires des §§ 1 et 4)
test(tete_est_le_dernier_mot_de_r_genitif) :- N = '98C(DION\'S HOLY WIFE)', cas(N, 'the wife of Dion', 'la femme de Dion', [], [kw(en, 'Dion (St)')]),
    verifie(individu, N, ['DION\'S HOLY WIFE'], ['DION\'S HOLY WIFE']).
test(tete_avant_le_lien_of) :- N = '98C(HOLY WIFE OF DION)', cas(N, 'the wife of Dion', 'la femme de Dion', [], [kw(en, 'Dion (St)')]),
    verifie(individu, N, ['HOLY WIFE OF DION'], ['HOLY WIFE OF DION']).
test(genitif_apostrophe_x_court_en_s) :- N = '98C(BES\' SON)', cas(N, 'the son of Bes', 'le fils de Bes', [], [kw(en, 'Bes (St)')]),
    verifie(individu, N, ['BES\' SON'], ['BES\' SON']).
test(x_de_plusieurs_mots_premier_mot_court) :- N = '98C(ANN BOLEYN\'S DAUGHTER)',
    cas(N, 'the daughter of Ann Boleyn', 'la fille d\' Ann Boleyn', [], [kw(en, 'Ann Boleyn (St)')]),
    verifie(individu, N, ['ANN BOLEYN\'S DAUGHTER'], ['ANN BOLEYN\'S DAUGHTER']).
% (sans complement dans le libelle : seul le retrait « est X » agit)
test(x_de_plusieurs_mots_sans_libelle) :- N = '98C(ANN BOLEYN\'S DAUGHTER)', cas(N, 'a youth', 'un jeune', [], [kw(en, 'Ann Boleyn (St)')]),
    verifie(individu, N, ['ANN BOLEYN\'S DAUGHTER'], ['ANN BOLEYN\'S DAUGHTER']).
test(x_au_moins_un_mot_de_nom_propre) :- N = '11H(SON OF SAINT)', cas(N, 'the friend of Andrea', 'une femme', [], [kw(en, 'Andrea (St)')]),
    inchange(individu, N).
:- end_tests(rp_formes).

% ================================================================================================================================
:- begin_tests(rp_non_relationnel).
% chaque cas : un libelle qui cite X en complement, un mot cle « X (St) » ; la liste doit etre celle d'avant
non_relationnel(tete_nom_propre,      '11H(FILIPPO\'S GIOVANNI)', 'the friend of Filippo', 'Filippo (St)').
non_relationnel(tete_inconnue,        '11H(FILIPPO\'S QZORB)',    'the friend of Filippo', 'Filippo (St)').
non_relationnel(tete_cle_d_individu,  '11H(FILIPPO\'S JOHN)',     'the friend of Filippo', 'Filippo (St)').
non_relationnel(tete_cle_d_individu_2, '11H(FILIPPO\'S PETER)',   'the friend of Filippo', 'Filippo (St)').
non_relationnel(sans_genitif,         '11H(FILIPPO SON)',         'the friend of Filippo', 'Filippo (St)').
non_relationnel(nom_simple,           '11H(FILIPPO NERI)',        'Filippo Neri',          'Filippo (St)').
non_relationnel(r_of_x_tete_propre,   '11H(JOHN OF FILIPPO)',     'the friend of Filippo', 'Filippo (St)').
non_relationnel(r_of_x_tete_propre_2, '11H(PETER OF ALCANTARA)',  'the friend of Alcantara', 'Alcantara (St)').
non_relationnel(x_nom_commun,         '11F(QUEEN OF HEAVEN)',     'the queen of Heaven',   'Heaven (St)').
non_relationnel(of_dans_libelle_seul, '11H(FILIPPO)',             'the son of Filippo',    'Filippo (St)').
test(inchange, [forall(non_relationnel(_, N, En, Kw))]) :-
    cas(N, En, 'le fils de Filippe', [], [kw(en, Kw)]), inchange(individu, N), inchange(recit, N).
% (precondition : ces cas ont bien, avant, une cle que R-P retirerait si Kn etait relationnel : le test n'est pas vide)
test(precondition_non_vide) :-
    cas('11H(FILIPPO\'S GIOVANNI)', 'the friend of Filippo', 'le fils de Filippe', [], [kw(en, 'Filippo (St)')]),
    avant(individu, '11H(FILIPPO\'S GIOVANNI)', en, Ks), assertion(memberchk('FILIPPO', Ks)).
test(john_of_god_variantes) :- john_of_god(N), inchange(individu, N), inchange(recit, N).
:- end_tests(rp_non_relationnel).

% ================================================================================================================================
:- begin_tests(rp_sources).
test(mot_cle) :- N = '98C(DION\'S WIFE)', cas(N, 'a woman', 'une femme', [], [kw(en, 'Dion (St)')]),
    verifie(individu, N, ['DION\'S WIFE'], ['DION\'S WIFE']).
test(variante) :- N = '98C(DION\'S WIFE)', cas(N, 'a woman', 'une femme', ['Dion'], []),
    verifie(individu, N, ['DION\'S WIFE'], ['DION\'S WIFE']).
test(libelle_nom_unique_sans_complement) :- N = '98C(DION\'S WIFE)', cas(N, 'Dion', 'Dion', [], []),
    verifie(individu, N, ['DION\'S WIFE'], ['DION\'S WIFE']).
% D-c, rang egal : JACQUES n'a aucun prefixe commun avec JAMES
test(dc_of_des_deux_cotes) :- N = '82A(JAMES\'S SON)', cas(N, 'the son of James', 'le fils de Jacques', [], []),
    verifie(individu, N, ['JAMES\'S SON'], ['JAMES\'S SON']).
test(dc_genitif_et_de) :- N = '82A(JAMES\'S SON)', cas(N, 'James \'s son', 'le fils de Jacques', [], []),
    verifie(individu, N, ['JAMES\'S SON'], ['JAMES\'S SON']).
test(dc_cle_apportee_par_mot_cle) :- N = '82A(JAMES\'S SON)',
    cas(N, 'James \'s son', 'le fils de Jacques', [], [kw(fr, 'Jacques (St)')]),
    verifie(individu, N, ['JAMES\'S SON'], ['JAMES\'S SON']).
% negatif : la meme graphie JACQUES sans complement de rang egal n'est pas « la traduction du complement » : gardee
test(sans_rang_gardee) :- N = '82A(JAMES\'S SON)', cas(N, 'the son of James', 'Jacques', [], []),
    apres(individu, N, fr, Ks), assertion(memberchk('JACQUES', Ks)), assertion(\+ memberchk('JAMES', Ks)).
% D-a : forme de X (prefixe), sans complement
test(da_forme) :- N = '98B(NERO\'S MOTHER)', cas(N, 'Neron', 'Neron', ['Neron'], []),
    verifie(individu, N, ['NERO\'S MOTHER'], ['NERO\'S MOTHER']).
% une autre personne n'est pas touchee : mot cle, variante
test(autre_personne_mot_cle) :- N = '98C(DION\'S WIFE)', cas(N, 'the wife of Dion', 'la femme de Dion', [], [kw(en, 'Menippe (St)')]),
    verifie(individu, N, ['DION\'S WIFE', 'MENIPPE'], ['DION\'S WIFE', 'MENIPPE']).
test(autre_personne_variante) :- N = '98C(DION\'S WIFE)', cas(N, 'the wife of Dion', 'une femme', ['Arete'], []),
    apres(individu, N, fr, Ks), egal(N-fr, Ks, ['DION\'S WIFE', 'ARETE']).
% AJOUTES APRES LECTURE DU CODE (attendus tires du § 1 : « une cle qui nomme une autre personne que X n'est pas touchee par R-P »)
test(complement_d_une_autre_personne_mot_cle) :- N = '98C(DION\'S WIFE)',
    cas(N, 'the friend of Andrea', 'une femme', [], [kw(en, 'Andrea (St)')]),
    avant(individu, N, en, A), egal(avant-N, A, ['ANDREA', 'DION\'S WIFE']),
    apres(individu, N, en, B), egal_rp3(N-en, N, en, B, ['ANDREA', 'DION\'S WIFE']).          % v2 : egal strict
test(complement_d_une_autre_personne_seule_en_fr) :- N = '98C(DION\'S WIFE)',
    cas(N, 'a woman', 'l\' amie d\' Andrea', [], [kw(fr, 'Andrea (St)')]),
    inchange_hors_dion(N).
% « toute cle qui contient SON / FILS » reste, meme si elle commence par une forme de X (§ 4, note de la ligne 82A)
test(cle_qui_contient_fils_commencant_par_x) :- N = '82A(FILIPPO\'S SON)',
    cas(N, 'Filippo \'s son', 'un jeune', ['Filippo Fils'], []),
    apres(individu, N, fr, Ks), egal(N-fr, Ks, ['FILIPPO\'S SON', 'FILIPPO FILS']).
% fidelite:cles_propres/3 (noms d'une seule langue) applique la meme regle (§ 1, « les deux langues »)
test(cles_propres_sans_possesseur) :- N = '98C(DION\'S WIFE)',
    cas(N, 'the wife of Dion', 'la femme de Dion', [], [kw(en, 'Dion (St)'), kw(fr, 'Dion (St)')]),
    forall(member(L, [en, fr]), ( once(fidelite:cles_propres(N, L, Ks)), egal_ou_alternant(cles_propres-N-L, N, L, Ks, ['DION\'S WIFE']) )).
% la tete de R est le nom d'une notation qui n'est pas un individu : elle reste un nom commun
test(tete_nom_d_une_classe) :- N = '98C(DION\'S HEAD)', cas(N, 'the head of Dion', 'la tête de Dion', [], []),
    assertz(iconclass:n('25F(HEAD)')), phrase_de(head, Ph), assertz(libelles_lus:partie('25F(HEAD)', en, 1, propre, head, [], Ph)),
    abolish_all_tables, verifie(individu, N, ['DION\'S HEAD'], ['DION\'S HEAD']).
inchange_hors_dion(N) :-
    forall(member(L, [en, fr]), ( avant(individu, N, L, A), apres(individu, N, L, B), subtract(A, ['DION'], E), egal_rp3(N-L, N, L, B, E) )),
    avant(individu, N, fr, Af), assertion(memberchk('ANDREA', Af)).
% § 6, « Variante entre parenthèses » : par la convention d'Iconclass, une variante entre parenthèses est la variante du mot qui la précède :
% « le fils d' Eve (Evandre) » → EVANDRE est lu comme variante de Eve (X), donc retiré (limite déclarée).
% v1 : egal(N-fr, Ks, ['EVE\'S SON', 'EVANDRE']).
test(autre_personne_prefixe_trop_court) :- N = '98C(EVE\'S SON)', cas(N, 'the son of Eve', 'le fils d\' Eve', ['Evandre'], []),
    apres(individu, N, fr, Ks), egal(N-fr, Ks, ['EVE\'S SON']).
% la limite de D-a (préfixe commun trop court) que le test précédent visait, par une source qui n'est pas une variante du complément (§ 1)
test(autre_personne_prefixe_trop_court_mot_cle) :- N = '98C(EVE\'S SON)',
    cas(N, 'the son of Eve', 'le fils d\' Eve', [], [kw(fr, 'Evandre (St)')]),
    verifie(individu, N, ['EVE\'S SON', 'EVANDRE'], ['EVE\'S SON', 'EVANDRE']).
% « toute cle qui contient SON / FILS » reste (§ 4)
test(cle_qui_contient_r) :- N = '82A(FILIPPO\'S SON)', cas(N, 'Filippo \'s son', 'le fils de Filippe', ['Jeune Fils de Filippe'], []),
    apres(individu, N, fr, Ks), egal(N-fr, Ks, ['FILIPPO\'S SON', 'JEUNE FILS DE FILIPPE']).
test(cle_qui_contient_r_commencant_par_x) :- N = '82A(FILIPPO\'S SON)',
    cas(N, 'Filippo \'s son', 'le fils de Filippe', ['Filippo\'s eldest son'], []),
    apres(individu, N, fr, Ks), egal(N-fr, Ks, ['FILIPPO\'S SON', 'FILIPPO\'S ELDEST SON']).
% § 3 I-P1 remplace par § 7 I-P1' : hors formes de R-P3 (ici le seul alternant de Kn, en anglais), aucune cle ajoutee
% v2 : assertion(subset(B, A)) dans les deux langues
test(retrait_pur) :- N = '82A(FILIPPO\'S SON)',
    cas(N, 'the friend Andrea with Filippo', 'le fils de Filippe', ['Andrea'], [kw(en, 'Filippo (St)')]),
    forall(member(L, [en, fr]), ( avant(individu, N, L, A), apres(individu, N, L, B),
                                  ( L == en -> As = ['SON OF FILIPPO'] ; As = [] ),
                                  subtract(B, A, Aj), assertion(subset(Aj, As)) )).
% D-a porte sur le premier mot (CAMPAGNE_B_LOT1 D-a, repris par le § 1)
test(da_sur_le_premier_mot) :- N = '98C(SON OF AENEAS SILVIUS)', cas(N, 'a youth', 'un jeune', [], [kw(en, 'Aenee Piccolomini (St)')]),
    avant(individu, N, en, A), assertion(memberchk('AENEE PICCOLOMINI', A)),
    verifie(individu, N, ['SON OF AENEAS SILVIUS'], ['SON OF AENEAS SILVIUS']).
% D-c, rang egal, dans le sens en -> fr (Kn en francais)
test(dc_rang_sens_en) :- N = '98C(PAGE DE GUILLAUME)',
    cas(N, 'the page of William', 'le page de Guillaume', [], [kw(en, 'William (St)')]),
    verifie(individu, N, ['PAGE DE GUILLAUME'], ['PAGE DE GUILLAUME']).
% D-c : deux complements de chaque cote ; le premier (X) a sa traduction au meme rang
test(dc_rang_parmi_deux_complements) :- N = '82A(JAMES\'S SON)',
    cas(N, 'the son of James in the house of Andrea', 'le fils de Jacques dans la maison d\' Andrea', [], [kw(fr, 'Jacques (St)')]),
    apres(individu, N, fr, Ks), egal(N-fr, Ks, ['JAMES\'S SON']).
% deux complements : celui du second rang n'est pas X
test(second_complement_pas_x) :- N = '98C(DION\'S WIFE)',
    cas(N, 'the wife of Dion in the house of Andrea', 'une femme', [], [kw(en, 'Andrea (St)')]),
    verifie(individu, N, ['ANDREA', 'DION\'S WIFE'], ['ANDREA', 'DION\'S WIFE']).
% variante qui ne suit pas le complement : ce n'est pas une ecriture de X
test(variante_loin_du_complement) :- N = '98C(DION\'S WIFE)', cas(N, 'the wife of Dion', 'la femme de Dion , reine', ['Arete'], []),
    apres(individu, N, fr, Ks), egal(N-fr, Ks, ['DION\'S WIFE', 'ARETE']).
:- end_tests(rp_sources).

% ================================================================================================================================
% § 1 puce 2 : « X [...] n'est pas un mot de Kn pour les protections de D2 (regle 2, ...) ni pour meme_personne/2 et noms_de_la_personne/3 »
:- begin_tests(rp_protections).
% regle 2 : le complement « of Andrea Filippo » n'etait protege que par FILIPPO, mot de Kn
test(regle_2_x_ne_protege_plus) :- N = '98C(SON OF FILIPPO)', cas(N, 'the friend of Andrea Filippo', 'un homme', [], []),
    avant(individu, N, en, A), assertion(memberchk('ANDREA FILIPPO', A)),
    apres(individu, N, en, B), egal_rp3(N-en, N, en, B, ['SON OF FILIPPO']).          % v2 : egal strict
% noms_de_la_personne : de deux noms du segment, celui qui ne partage que X avec Kn ne passe plus le filtre
test(noms_de_la_personne_x_ne_compte_plus) :- N = '98C(SON OF FILIPPO)', cas(N, 'Andrea Filippo with Giovanni', 'un homme', [], []),
    avant(individu, N, en, A), assertion(memberchk('ANDREA FILIPPO', A)),
    apres(individu, N, en, B), egal_rp3(N-en, N, en, B, ['SON OF FILIPPO']).          % v2 : egal strict
% negatif : un mot de R protege toujours (regle 2) : « of Andrea Sons » partage SONS avec Kn
% (deux complements : le retrait du possesseur par le libelle ne masque pas la regle 2)
test(regle_2_x_ne_protege_plus_deux_complements) :- N = '98C(SON OF FILIPPO)',
    cas(N, 'the friend of Andrea Filippo with the brother of Paolo', 'un homme', [], []),
    avant(individu, N, en, A), assertion(memberchk('ANDREA FILIPPO', A)),
    apres(individu, N, en, B), egal_rp3(N-en, N, en, B, ['SON OF FILIPPO']).          % v2 : egal strict
test(mot_de_r_protege_toujours) :- N = '98C(SONS OF FILIPPO)', cas(N, 'the friend of Andrea Sons', 'un homme', [], []),
    apres(individu, N, en, B), assertion(memberchk('ANDREA SONS', B)).
% negatif : Kn non relationnel : X reste un mot de Kn
test(non_relationnel_protege_toujours) :- N = '98C(ANDREA FILIPPO)', cas(N, 'the friend of Andrea Filippo', 'un homme', [], []),
    inchange(individu, N).
:- end_tests(rp_protections).

% ================================================================================================================================
% Lectures proposees (ambiguites de la specification) : un echec ici est « a decider », pas un defaut certain
:- begin_tests(rp_ambigu).
% § 6, « D-d et X : retiré » : R-K s'applique comme avant le lot. Avant le lot, « Filippo (St) » est une forme du nom de la notation
% (D-d) et n'est pas compté : « Andrea (St) » est seul, il reste ; R-P retire FILIPPO.
% v1 (lecture « D-d et X ») : egal(N-en, B, ['FILIPPO\'S SON']) (deux personnes comptées, ANDREA retiré).
test(dd_x_compte_comme_personne) :- N = '82A(FILIPPO\'S SON)',
    cas(N, 'a youth', 'un jeune', [], [kw(en, 'Filippo (St)'), kw(en, 'Andrea (St)')]),
    avant(individu, N, en, A), assertion(memberchk('ANDREA', A)),
    apres(individu, N, en, B), egal_rp3(N-en, N, en, B, ['FILIPPO\'S SON', 'ANDREA']).          % v2 : egal strict
% Variante entre parentheses APRES le complement : « fils de Filippe (Philippe) » nomme X (§ 4, PHILIPPE retire) ; « la femme de Dion (Arete) »
% peut nommer le referent lui-meme (§ 1 : une autre personne que X n'est pas touchee). La specification ne dit pas les distinguer.
% § 6, « Variante entre parentheses » : tranche : « la femme de Dion (Arete) » → ARETE est lue comme variante de Dion (limite declaree).
% v1 : egal(N-fr, Ks, ['DION\'S WIFE', 'ARETE']).
test(variante_apres_complement_nomme_le_referent) :- N = '98C(DION\'S WIFE)', cas(N, 'the wife of Dion', 'la femme de Dion', ['Arete'], []),
    apres(individu, N, fr, Ks), egal(N-fr, Ks, ['DION\'S WIFE']).
% Noms avec virgule (presents dans la base) : la relation se lit dans le segment qui la porte (lecture proposee)
test(virgule_apposition) :- N = '95B(AEDON, WIFE OF ZETHUS)', cas(N, 'a woman', 'une femme', [], [kw(en, 'Zethus (St)')]),
    verifie(individu, N, ['AEDON, WIFE OF ZETHUS'], ['AEDON, WIFE OF ZETHUS']).
test(virgule_nombre) :- N = '11H(MARTYRS OF SEBASTE, FORTY)', cas(N, 'a group', 'un groupe', [], [kw(en, 'Sebaste (St)')]),
    verifie(individu, N, ['MARTYRS OF SEBASTE, FORTY'], ['MARTYRS OF SEBASTE, FORTY']).
% un titre de saint dans X n'est pas un mot de nom propre : le possesseur est DION (lecture proposee)
% v2 : verifie(individu, N, [Kn], [Kn]). Le § 7.1 ne dit pas ou va le titre dans l'alternant : « ST. DION'S SISTER » admis, pas exige.
test(titre_dans_x) :- N = '11H(SISTER OF ST. DION)', cas(N, 'a woman', 'une femme', [], [kw(en, 'Dion (St)')]),
    apres(individu, N, en, En), egal_ou_alternant(N-en, N, en, En, ['SISTER OF ST. DION']),
    apres(individu, N, fr, Fr), egal(N-fr, Fr, ['SISTER OF ST. DION']).
:- end_tests(rp_ambigu).

% La condition « la liste garde une cle qui contient R » (§ 1) n'est pas atteignable par conditions/7 (Kn est toujours dans la liste) : elle est
% testee sur l'interface interne sans_possesseur(+N, +Kn, +Ks0, -Ks) de l'implementation (nom releve apres ecriture des autres tests).
:- begin_tests(rp_condition).
prep(N) :- N = '82A(FILIPPO\'S SON)', cas(N, 'Filippo \'s son', 'le fils de Filippe', [], []).
test(garde_une_cle_avec_r) :- prep(N),
    definitions:sans_possesseur(N, ['FILIPPO\'S SON'], ['FILIPPO', 'FILIPPO\'S SON'], Ks), egal(N, Ks, ['FILIPPO\'S SON']).
test(aucune_cle_avec_r_rien_retire) :- prep(N),
    definitions:sans_possesseur(N, ['FILIPPO\'S SON'], ['FILIPPE', 'FILIPPO', 'PASIPHAE'], Ks), egal(N, Ks, ['FILIPPE', 'FILIPPO', 'PASIPHAE']).
test(liste_reduite_a_x_jamais_videe) :- prep(N),
    definitions:sans_possesseur(N, ['FILIPPO\'S SON'], ['FILIPPO'], Ks), egal(N, Ks, ['FILIPPO']).
% limite : R en mot, pas en sous-chaine (PERSON ne « contient » pas SON)
test(sous_chaine_ne_suffit_pas) :- prep(N),
    definitions:sans_possesseur(N, ['FILIPPO\'S SON'], ['FILIPPO', 'PERSON'], Ks), egal(N, Ks, ['FILIPPO', 'PERSON']).
test(kn_vide) :- prep(N), definitions:sans_possesseur(N, [], ['FILIPPO'], Ks), egal(N, Ks, ['FILIPPO']).
:- end_tests(rp_condition).

% « contient R ou sa traduction » : la traduction (FILS) suffit-elle a remplir la condition ? Sans effet par conditions/7 (Kn toujours la).
:- begin_tests(rp_condition_traduction).
test(traduction_de_r_suffit) :- N = '82A(FILIPPO\'S SON)', cas(N, 'Filippo \'s son', 'le fils de Filippe', [], []),
    definitions:sans_possesseur(N, ['FILIPPO\'S SON'], ['FILIPPO', 'FILS DE FILIPPE'], Ks), egal(N, Ks, ['FILS DE FILIPPE']).
:- end_tests(rp_condition_traduction).

% ================================================================================================================================
% § 6 (amendement v2), chaque propriete : positif, negatif, limite
:- begin_tests(rp_amendement_v2).
% « meme relation seulement » : positif, l'autre traduction de WIFE (EPOUSE) ; JACQUES n'a aucun prefixe commun avec JAMES
test(traduction_epouse) :- N = '82A(JAMES\'S WIFE)', cas(N, 'the wife of James', 'l\' épouse de Jacques', [], [kw(fr, 'Jacques (St)')]),
    verifie(individu, N, ['JAMES\'S WIFE'], ['JAMES\'S WIFE']).
% negatif : le complement d'une autre relation (soeur) au meme rang n'est pas X : la cle apportee par le mot cle reste
test(autre_relation_meme_rang) :- N = '82A(JAMES\'S WIFE)', cas(N, 'the wife of James', 'la soeur de Jacques', [], [kw(fr, 'Jacques (St)')]),
    verifie(individu, N, ['JAMES\'S WIFE', 'JACQUES'], ['JAMES\'S WIFE', 'JACQUES']).
% limite : la meme relation au second rang du francais (le rang ne sert qu'entre complements de la meme relation). Les deux complements
% sont dans le premier segment (D2 : « et », « ou », la virgule ferment le segment lu : d'ou « avec »)
test(meme_relation_second_complement) :- N = '82A(JAMES\'S WIFE)',
    cas(N, 'the wife of James', 'la soeur de Paul avec la femme de Jacques', [], [kw(fr, 'Jacques (St)')]),
    verifie(individu, N, ['JAMES\'S WIFE'], ['JAMES\'S WIFE']).
% « cle qui contient R ou sa traduction » : positif (traduction accentuee), negatif (forme de X sans R)
test(cle_avec_traduction_gardee) :- N = '98C(DION\'S WIFE)', cas(N, 'Dion \'s wife', 'une femme', ['Dion épouse'], []),
    verifie(individu, N, ['DION\'S WIFE', 'DION EPOUSE'], ['DION\'S WIFE', 'DION EPOUSE']).
test(forme_de_x_sans_r_retiree) :- N = '98C(DION\'S WIFE)', cas(N, 'Dion \'s wife', 'une femme', ['Dion ancien'], []),
    verifie(individu, N, ['DION\'S WIFE'], ['DION\'S WIFE']).
% limite : la traduction elidee (« l'épouse ») est bien un mot de la cle
test(cle_avec_traduction_elidee_gardee) :- N = '98C(DION\'S WIFE)', cas(N, 'Dion \'s wife', 'une femme', ['Dion l\'épouse'], []),
    verifie(individu, N, ['DION\'S WIFE', 'DION L\'EPOUSE'], ['DION\'S WIFE', 'DION L\'EPOUSE']).
% § 1 « X [...] au moins un mot », § 6 « un article ou un titre n'entre pas dans X » : X reduit a un titre ou a un article : Kn n'est
% pas relationnel, le complement de la meme relation n'est pas un possesseur
test(x_reduit_au_titre, [forall(member(N, ['11H(SON OF SAINT)', '11H(SON OF THE)']))]) :-
    cas(N, 'the son of Andrea', 'une femme', [], [kw(en, 'Andrea (St)')]), inchange(individu, N).
% « variante entre parentheses » : limite, la variante du complement d'une AUTRE relation n'est pas une variante de X
test(variante_d_une_autre_relation) :- N = '82A(JAMES\'S WIFE)', cas(N, 'the wife of James', 'la soeur de Jacques', ['Iago'], []),
    verifie(individu, N, ['JAMES\'S WIFE'], ['JAMES\'S WIFE', 'IAGO']).        % (en : D2 n'importe pas une variante sans mot de Kn)
% « D-d et X retire » : R-K comme avant. Deux autres personnes (hors X) : retirees toutes deux, comme avant
test(rk_deux_autres_personnes) :- N = '82A(FILIPPO\'S SON)',
    cas(N, 'a youth', 'un jeune', [], [kw(en, 'Filippo (St)'), kw(en, 'Andrea (St)'), kw(en, 'Giovanni (St)')]),
    verifie(individu, N, ['FILIPPO\'S SON'], ['FILIPPO\'S SON']).
% limite « R OF X » (le cas qui contredisait I-P1) : avant le lot, FILIPPO est compte avec ANDREA, R-K retire les deux ; aucune cle ajoutee
% hors R-P3 (v3.1 : verifie/4 admet et exige l'alternant « FILIPPO'S SON », et lui seul ; ANDREA et FILIPPO restent absents)
test(rk_r_of_x_aucune_cle_ajoutee) :- N = '98C(SON OF FILIPPO)',
    cas(N, 'a youth', 'un jeune', [], [kw(en, 'Filippo (St)'), kw(en, 'Andrea (St)')]),
    verifie_avant(individu, N, ['SON OF FILIPPO'], ['SON OF FILIPPO']),
    verifie(individu, N, ['SON OF FILIPPO'], ['SON OF FILIPPO']).
% « meme synset WordNet/WOLF », sans repli silencieux : WOLF absent quand une traduction doit etre consultee : erreur
test(sans_wolf_erreur, [throws(error(existence_error(_, _), _))]) :- N = '82A(FILIPPO\'S SON)',
    cas(N, 'Filippo \'s son', 'le fils de Filippe', [], []), abolish(ressources:wolf/2), abolish_all_tables,
    apres(individu, N, fr, _).
:- end_tests(rp_amendement_v2).

% ================================================================================================================================
:- begin_tests(rp_types).
test(recit) :- N = '98C(DION\'S WIFE)', cas(N, 'the wife of Dion', 'la femme de Dion', [], []),
    verifie(recit, N, ['DION\'S WIFE'], ['DION\'S WIFE']).
test(classe_inchangee, [forall(member(Ms, [[], [type(planet)]]))]) :- N = '25F(DION\'S WIFE)',
    etat(N, [lab(en, 'the wife of Dion', Ms), lab(fr, 'la femme de Dion', Ms)], [kw(en, 'Dion (St)')]),
    forall(member(L, [en, fr]),
           ( libelles_lus:partie(N, L, 1, _, Net, M, Ph), b_setval(definitions_langue, L),
             findall(C, definitions_avant_rp:conditions(classe, N, L, Net, Ph, M, C), A),
             findall(C, definitions:conditions(classe, N, L, Net, Ph, M, C), B),
             assertion(A \== []), assertion(A =@= B) )).
test(attribut_inchange) :- N = '48C(DION\'S WIFE)',
    etat(N, [lab(en, 'attributes of the wife of Dion : crown', [])], []),
    libelles_lus:partie(N, en, 1, _, Net, M, Ph), b_setval(definitions_langue, en),
    findall(C, definitions_avant_rp:conditions(attribut, N, en, Net, Ph, M, C), A),
    findall(C, definitions:conditions(attribut, N, en, Net, Ph, M, C), B),
    assertion(A \== []), assertion(A =@= B).
% definition/3 : la meme fiche sans marque [recit], hors gabarit de personnes, est une classe : inchangee
test(definition_classe_inchangee) :- N = '25F(DION\'S WIFE)',
    etat(N, [lab(en, 'the wife of Dion', [])], [kw(en, 'Dion (St)')]),
    ( definitions_avant_rp:definition(N, en, A) -> true ; A = aucune ), A = def(Type, _, _, _, _), assertion(Type == classe),
    abolish_all_tables, ( definitions:definition(N, en, B) -> true ; B = aucune ), assertion(A =@= B).
:- end_tests(rp_types).

% ================================================================================================================================
% I-P2 metamorphique : une meme fiche, Kn transforme en non relationnel : la liste est exactement celle d'avant
:- begin_tests(rp_metamorphique).
fiche('the son of Filippo', 'le fils de Filippe', ['Filippo'], [kw(en, 'Filippo (St)')]).
fiche('Filippo \'s son', 'le fils de Filippe', ['Philippe'], []).
fiche('the friend of Andrea Filippo', 'le fils de Filippe', [], [kw(fr, 'Filippe (St)')]).
fiche('Andrea Filippo with Giovanni', 'Filippo', ['Andrea'], [kw(en, 'Filippo (St)'), kw(en, 'Andrea (St)')]).
relationnel('82A(FILIPPO\'S SON)').
relationnel('82A(SON OF FILIPPO)').
transforme(tete_propre,   '82A(FILIPPO\'S SON)', '82A(FILIPPO\'S GIOVANNI)').
transforme(tete_individu, '82A(FILIPPO\'S SON)', '82A(FILIPPO\'S JOHN)').
transforme(sans_genitif,  '82A(FILIPPO\'S SON)', '82A(FILIPPO SON)').
transforme(tete_propre_of, '82A(SON OF FILIPPO)', '82A(JOHN OF FILIPPO)').
transforme(sans_of,        '82A(SON OF FILIPPO)', '82A(SON FILIPPO)').
test(kn_non_relationnel, [forall(( transforme(_, _, N2), fiche(En, Fr, Vs, Kws) ))]) :-
    cas(N2, En, Fr, Vs, Kws), inchange(individu, N2), inchange(recit, N2).
% et la meme fiche avec un Kn relationnel change bien quelque chose (le test precedent n'est pas vide) et retire (v3.1 : et n'ajoute
% que l'alternant ; non_vide compte les RETRAITS, car l'ajout de l'alternant rendrait « A \== B » vrai sans aucun retrait)
test(kn_relationnel_retrait_pur, [forall(( relationnel(N), fiche(En, Fr, Vs, Kws) ))]) :-
    cas(N, En, Fr, Vs, Kws),
    forall(member(L, [en, fr]),
           ( avant(individu, N, L, A), apres(individu, N, L, B),
             nom_entre_parentheses(N, Kn), assertion(memberchk(Kn, B)),
             % v2 : assertion(subset(B, A)). I-P1' : ajouts = le seul alternant de Kn, en anglais, et il y est
             ( L == en -> alternants(Kn, As) ; As = [] ),
             subtract(B, A, Aj), assertion(subset(Aj, As)),
             ( As == [] -> true ; assertion(( member(X, As), memberchk(X, B) )) ) )).
test(non_vide) :- findall(x, ( relationnel(N), fiche(En, Fr, Vs, Kws), cas(N, En, Fr, Vs, Kws),
                               member(L, [en, fr]), avant(individu, N, L, A), apres(individu, N, L, B),
                               subtract(A, B, Retirees), Retirees \== [] ), Xs),
    length(Xs, Nb), assertion(Nb >= 8).
:- end_tests(rp_metamorphique).
% le nom entre parentheses, tel quel (les Kn d'ici sont deja en capitales sans accent)
nom_entre_parentheses(N, K) :- sub_atom(N, B, 1, _, '('), !, B1 is B + 1, sub_atom(N, B1, _, 1, K).

% ================================================================================================================================
% Generateur : fiches fictives relationnelles ou non. Oracle (d'apres la spec) :
%   apres = (avant \ Possesseur) + alternant anglais de Kn (liste en)   si Kn relationnel et type individu/recit ;   apres = avant   sinon.
%   (v2 : apres = avant \ Possesseur. Les mots cles tires sont « martyr » et « X (St) » : aucun n'est une forme de R-P3.)
% Possesseur = { cle de X ; cle de X_fr si forme D-a de X, ou egale a X, ou complement « de X_fr » de rang egal }.
% Le tirage evite les points ambigus : jamais « X (St) » avec un autre mot cle de saint (D-d), pas de variante de X_fr traduite (PHILIPPE).
% ================================================================================================================================
%        X en            X fr               X_fr forme D-a de X ou egale
pool_x('Filippo',       'Filippe',          oui).
pool_x('Nero',          'Neron',            oui).
pool_x('Dion',          'Dion',             oui).
pool_x('Orion',         'Orion',            oui).
pool_x('Orestes',       'Oreste',           oui).
pool_x('James',         'Jacques',          non).
pool_x('Stephen',       'Etienne',          non).
pool_x('William',       'Guillaume',        non).
pool_x('Lot',           'Loth',             non).
pool_x('Mary Magdalen', 'Marie Madeleine',  non).
%        R (Kn)          R en (libelle)   R fr
pool_r('SON',          'son',           'le fils').
pool_r('SONS',         'sons',          'les fils').
pool_r('WIFE',         'wife',          'la femme').
pool_r('DAUGHTERS',    'daughters',     'les filles').
pool_r('SISTER',       'sister',        'la soeur').
pool_r('MOTHER',       'mother',        'la mère').
pool_r('BROTHER',      'brother',       'le frère').
pool_r('HEAD',         'head',          'la tête').
pool_r('CHILDREN',     'children',      'les enfants').
pool_r('WIDOW',        'widow',         'la veuve').
pool_r('SECOND WIFE',  'second wife',   'la seconde femme').
pool_y('Andrea'). pool_y('Menippe'). pool_y('Arete'). pool_y('Cassandra').
% une autre ecriture de la traduction, en variante apres le complement (§ 4 : « fils de Filippe (Philippe) »)
pool_alt('Filippe', 'Philippe'). pool_alt('Jacques', 'Iago'). pool_alt('Etienne', 'Estienne'). pool_alt('Guillaume', 'Gulielmus').

cle(Nom, K) :- atom_codes(Nom, Cs0), maplist(sans_acc, Cs0, Cs), atom_codes(A, Cs), upcase_atom(A, K).
sans_acc(0'é, 0'e) :- !. sans_acc(0'è, 0'e) :- !. sans_acc(C, C).
pile(P) :- random(F), F < P.

tirer(C) :-
    findall(X-Xf-D, pool_x(X, Xf, D), Xs), random_member(X-Xf-DA, Xs),
    findall(R-Re-Rf, pool_r(R, Re, Rf), Rs), random_member(R-Re-Rf, Rs),
    pool_y_liste(Ys), random_member(Y, Ys),
    cle(X, KX), cle(Xf, KXf),
    random_member(Forme, [genitif, genitif, of, de, d, propre_tete, sans_genitif, individu_tete, commun_x, simple]),
    nom_kn(Forme, KX, R, Y, Kn0, Rel0),
    ( Kn0 == impossible -> tirer(C)
    ; random_member(Style, [genitif, of]), label_en(Style, X, Re, En0), queue_en(En0, En),
      random_member(FrChoix, [complement, complement, complement, autre]),
      label_fr(FrChoix, Rf, Xf, Y, Fr),
      % apres un complement, la variante ecrit X (sinon : ambigu, voir rp_ambigu) ; sinon X, Y ou X_fr
      ( FrChoix == complement -> ( pool_alt(Xf, Alt) -> Vars = [X, Xf, Alt] ; Vars = [X, Xf] ) ; Vars = [X, Y, Xf], Alt = aucune ),
      ( pile(0.4) -> random_member(V, Vars), Vs = [V] ; Vs = [] ),
      tirer_mot_cle(X, Xf, Y, Kws),
      random_member(Type, [individu, individu, recit]),
      format(atom(N), '82A(~w)', [Kn0]),
      possesseur(KX, KXf, DA, FrChoix, Poss0),
      ( nonvar(Alt), memberchk(Alt, Vs) -> cle(Alt, KA), Poss = [KA|Poss0] ; Poss = Poss0 ),
      C = c{n: N, kn: Kn0, rel: Rel0, en: En, fr: Fr, vs: Vs, kws: Kws, type: Type, poss: Poss, forme: Forme} ).
pool_y_liste(Ys) :- findall(Y, pool_y(Y), Ys).
nom_kn(genitif, X, R, _, Kn, oui) :- !, ( sub_atom(X, _, 1, 0, 'S'), pile(0.5) -> atomic_list_concat([X, '\' ', R], Kn) ; atomic_list_concat([X, '\'S ', R], Kn) ).
nom_kn(of, X, R, _, Kn, oui) :- !, atomic_list_concat([R, ' OF ', X], Kn).
nom_kn(de, X, R, _, Kn, oui) :- !, atomic_list_concat([R, ' DE ', X], Kn).
nom_kn(d, X, R, _, Kn, Rel) :- !, ( sub_atom(X, 0, 1, _, V), memberchk(V, ['A', 'E', 'I', 'O', 'U']) -> atomic_list_concat([R, ' D\'', X], Kn), Rel = oui ; Kn = impossible, Rel = non ).
nom_kn(propre_tete, X, _, Y, Kn, non) :- !, cle(Y, KY), atomic_list_concat([X, '\'S ', KY], Kn).
nom_kn(sans_genitif, X, R, _, Kn, non) :- !, atomic_list_concat([X, ' ', R], Kn).
nom_kn(individu_tete, X, _, _, Kn, non) :- !, random_member(P, ['JOHN', 'PETER']), atomic_list_concat([X, '\'S ', P], Kn).
nom_kn(commun_x, _, _, _, 'QUEEN OF HEAVEN', non) :- !.
nom_kn(simple, X, _, _, X, non).
label_en(genitif, X, R, En) :- atomic_list_concat([X, ' \'s ', R], En).
label_en(of, X, R, En) :- atomic_list_concat(['the ', R, ' of ', X], En).
queue_en(En0, En) :- ( pile(0.3) -> atom_concat(En0, ' , tyrant of Syracuse', En) ; En = En0 ).
label_fr(complement, R, Xf, _, Fr) :- atomic_list_concat([R, ' de ', Xf], Fr).
label_fr(autre, _, _, Y, Y).
% au plus un mot cle de saint ; un mot cle sans role (ignore) parfois
tirer_mot_cle(X, Xf, Y, Kws) :-
    random_member(Qui, [aucun, aucun, x, xf, y]), random_member(L, [en, fr]),
    (   Qui == aucun -> K0 = []
    ;   ( Qui == x -> Nom = X ; Qui == xf -> Nom = Xf ; Nom = Y ), format(atom(M), '~w (St)', [Nom]), K0 = [kw(L, M)] ),
    ( pile(0.3) -> Kws = [kw(en, martyr)|K0] ; Kws = K0 ).
possesseur(KX, KXf, DA, FrChoix, Poss) :-
    ( ( DA == oui ; KXf == KX ; FrChoix == complement ) -> Poss = [KX, KXf] ; Poss = [KX] ).

verifie_cas(C, Change) :-
    N = C.n,
    findall(variante(S), ( member(V, C.vs), atom_string(V, S) ), Ms),
    etat(N, [lab(en, C.en, []), lab(fr, C.fr, Ms)], C.kws),
    T = C.type,
    findall(x, ( member(L, [en, fr]),
                 avant(T, N, L, A), apres(T, N, L, B),
                 ( C.rel == oui -> subtract(A, C.poss, E0) ; E0 = A ),
                 sort(E0, E),
                 ( conforme(C, L, B, E), memberchk(C.kn, B) -> true
                 ; format(user_error, "cas ~q~n  ~w : avant ~q~n  obtenu ~q~n  attendu ~q~n", [C, L, A, B, E]), throw(echec) ),
                 subtract(A, B, Retirees), Retirees \== [] ), Xs),
    length(Xs, Change).

% v2 : B == E et subset(B, A)
conforme(C, L, B, E) :-
    (   C.rel == oui, L == en, alternants(C.kn, As), As \== []
    ->  subtract(E, B, []), subtract(B, E, Aj), subtract(Aj, As, []), once(( member(A, As), memberchk(A, B) ))
    ;   B == E ).

jouer(Graine, Nb) :-
    set_random(seed(Graine)),
    jouer_(Nb, 0, Echecs, 0, Rel, 0, Changes),
    format(user_error, "graine ~w : ~w cas, ~w relationnels, ~w avec retrait observe, ~w echecs~n", [Graine, Nb, Rel, Changes, Echecs]),
    assertion(Echecs == 0),
    assertion(Rel >= Nb // 4),
    assertion(Changes >= Nb // 5).
jouer_(0, E, E, R, R, H, H) :- !.
jouer_(N, E0, E, R0, R, H0, H) :-
    once(tirer(C)),
    (   catch(verifie_cas(C, K), echec, fail) -> E1 = E0 ; E1 is E0 + 1, K = 0 ),
    ( C.rel == oui -> R1 is R0 + 1 ; R1 = R0 ),
    ( K > 0 -> H1 is H0 + 1 ; H1 = H0 ),
    N1 is N - 1,
    jouer_(N1, E1, E, R1, R, H1, H).
nombre_de_cas(N) :- ( getenv('OEDIPAMAAS_CAS_RP', A), atom_number(A, N) -> true ; N = 200 ).

:- begin_tests(rp_generateur).
test(graine_fixee) :- nombre_de_cas(N), jouer(20261225, N).
test(graine_variable) :-
    ( getenv('OEDIPAMAAS_GRAINE', A), atom_number(A, G) -> true ; get_time(T), G is truncate(T) mod 1000000000 ),
    format(user_error, "OEDIPAMAAS_GRAINE=~w~n", [G]), nombre_de_cas(N), jouer(G, N).
:- end_tests(rp_generateur).
