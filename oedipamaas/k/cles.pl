:- encoding(utf8).
/*  Les clés de K (docs/SPECIFICATION_K.md, § 4), version 0.1 du calcul.

    cle_recherche : NFC, puis pliage de casse complet (Unicode CaseFolding, statuts C et F), puis NFC ; toute suite de
    caractères White_Space (dont U+00A0) réduite à une seule espace U+0020 ; aucun retrait de diacritique ; pas de NFKC.
    cle_vote : la cle_recherche.

    Le pliage complet n'est pas la mise en minuscules simple : « İ » (U+0130) se plie en « i » suivi de U+0307.
    La forme d'origine n'est jamais remplacée : ces clés ne servent qu'à trouver et à compter.

    LES VARIANTES D'ORTHOGRAPHE FRANÇAISES (variantes_fr/2) ne changent PAS la clé stockée : aucun K n'est à reconstruire.
    Comme « _ » et « - » sont déjà lus comme des espaces, la RECHERCHE d'un mot français qui n'a aucun sens essaie aussi ses
    variantes, sous l'option OEDIPAMAAS_VARIANTES_FR=1, DÉSACTIVÉE par défaut (variantes_fr_actives/0 ; le repli est dans
    connaissances_k:cles_de_recherche/4).  */
:- module(k_cles, [ cle_recherche/2, cle_vote/2, cle_de_l_entree/2, cles_du_lemme/2, forme_suspecte/2, blanc/1, version_cles/1,
                    variantes_fr/2, variantes_fr_actives/0, oublier_option_variantes_fr/0 ]).
:- use_module(library(unicode)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module('../socle/option_fermee').

:- dynamic option_variantes_fr_lue/1.

version_cles('cle_recherche 0.1 : NFC, pliage de casse complet, NFC, espaces blancs réduits à U+0020').

cle_recherche(Forme, Cle) :-
    must_be(atom, Forme),
    unicode_nfc(Forme, N1),
    unicode_map(N1, F, [casefold, compose, stable]),
    atom_codes(F, Cs0),
    unicode_nfc_codes(Cs0, Cs1),
    reduire_blancs(Cs1, Cs),
    atom_codes(Cle, Cs).

unicode_nfc_codes(Cs, Ds) :- atom_codes(A, Cs), unicode_nfc(A, B), atom_codes(B, Ds).

cle_vote(Forme, Cle) :- cle_recherche(Forme, Cle).

%!  cle_de_l_entree(+Entree, -Cle)
%   La clé de recherche d'une entrée, calculée à partir de sa forme d'origine, et d'elle seule. Le lemme d'une entrée WordNet
%   (attribut `lex_id`) sépare ses mots par un trait de soulignement, que WOLF, DBnary et l'AAT écrivent « espace » : la clé le lit
%   comme une espace (règle du pivot, transformer.pl), pour que « Panthera_leo » et « Panthera leo » soient une même clé.
%   Le chargeur du noyau recalcule les clés par ce prédicat (SPECIFICATION_K.md, § 6.3).
cle_de_l_entree(entree(_, _, _, F, _, A), Cle) :-
    (   memberchk(lex_id-_, A)
    ->  atomic_list_concat(Mots, '_', F), atomic_list_concat(Mots, ' ', F2), cle_recherche(F2, Cle)
    ;   cle_recherche(F, Cle)
    ).

%!  cles_du_lemme(+Lemme, -Cles)
%   Les clés sous lesquelles un lemme (une graine) se cherche : sa clé de recherche, et celles où ses `_` puis ses `-` sont lus comme des
%   espaces ; une liste ordonnée sans doublon. C'est la règle de connaissances_k:cles_du_mot/2 (le noyau cherche un mot sous ces clés), sans
%   mémoïsation : un test compare les deux.
cles_du_lemme(W, Cles) :-
    cle_recherche(W, K1),
    atomic_list_concat(Ps, '_', W), atomic_list_concat(Ps, ' ', W2),
    atomic_list_concat(Qs, '-', W), atomic_list_concat(Qs, ' ', W3),
    findall(K, ( member(X, [W2, W3]), X \== W, cle_recherche(X, K) ), Ks),
    sort([K1|Ks], Cles).

%!  variantes_fr_actives
%   L'option OEDIPAMAAS_VARIANTES_FR, lue UNE FOIS par processus : « 1 » l'active ; absente ou vide, elle est désactivée ;
%   toute autre valeur est une erreur (type_error(oneof(['1']), Valeur)).
variantes_fr_actives :-
    (   option_variantes_fr_lue(E) -> true
    ;   (   getenv('OEDIPAMAAS_VARIANTES_FR', V), V \== ''
        ->  parmi(['1'], V), E = active
        ;   E = inactive
        ),
        assertz(option_variantes_fr_lue(E))
    ),
    E == active.

% pour les tests qui changent l'environnement en cours de processus : l'option sera relue
oublier_option_variantes_fr :- retractall(option_variantes_fr_lue(_)).

%!  variantes_fr(+Cle, -Variantes)
%   Les variantes d'orthographe françaises d'une clé de recherche : liste triée, sans doublon, sans la clé. Deux règles, jamais
%   combinées entre elles :
%     V1, la ligature : toutes les suites « oe » écrites « œ », ou toutes les « œ » écrites « oe » ; de même « ae » et « æ » ;
%     V2, les rectifications de 1990 : UN « é » écrit « è », ou un « è » écrit « é », devant une consonne ou un groupe (bl br ch
%         cl cr dr fl fr gl gn gr pl pr qu gu tr vr th ph) suivi d'un « e » muet, c'est-à-dire un « e » en fin de mot, devant un
%         « s » final, devant une consonne simple et une voyelle, ou devant « ss » et une voyelle.
%   Aucun autre accent, aucun retrait de diacritique, jamais « ê ».
variantes_fr(Cle, Variantes) :-
    must_be(atom, Cle),
    findall(V, variante_fr(Cle, V), Vs0),
    sort(Vs0, Vs1),
    exclude(==(Cle), Vs1, Variantes).

variante_fr(Cle, V) :-
    member(De-Vers, [oe-'œ', 'œ'-oe, ae-'æ', 'æ'-ae]),
    sub_atom(Cle, _, _, _, De),
    atomic_list_concat(Parties, De, Cle), atomic_list_concat(Parties, Vers, V).
variante_fr(Cle, V) :-
    atom_codes(Cle, Cs),
    append(Avant, [C|Apres], Cs),
    accent_echange(C, D),
    devant_e_muet(Apres),
    append(Avant, [D|Apres], Vs),
    atom_codes(V, Vs).

accent_echange(0'é, 0'è).
accent_echange(0'è, 0'é).

% la suite de la clé après le « é » ou le « è » : consonne ou groupe, puis « e » muet
devant_e_muet(Cs) :-
    consonne_ou_groupe(Cs, [0'e|Suite]),
    e_muet_suivi_de(Suite), !.

consonne_ou_groupe([C|R], R) :- consonne(C).
consonne_ou_groupe([A, B|R], R) :- groupe(A, B).
groupe(A, B) :-
    member(G, [bl, br, ch, cl, cr, dr, fl, fr, gl, gn, gr, pl, pr, qu, gu, tr, vr, th, ph]),
    atom_codes(G, [A, B]).

e_muet_suivi_de(S) :- fin_de_mot(S).
e_muet_suivi_de([0's|S]) :- fin_de_mot(S).
e_muet_suivi_de([C, V|_]) :- consonne(C), voyelle(V).
e_muet_suivi_de([0's, 0's, V|_]) :- voyelle(V).

fin_de_mot([]).
fin_de_mot([C|_]) :- \+ code_type(C, alpha).

consonne(C) :- memberchk(C, `bcçdfghjklmnpqrstvwxz`).
voyelle(V) :- memberchk(V, `aàâäeéèêëiîïoôöuùûüyÿœæ`).

reduire_blancs([], []).
reduire_blancs([C|T], [0' |R]) :- blanc(C), !, sauter_blancs(T, T1), reduire_blancs(T1, R).
reduire_blancs([C|T], [C|R]) :- reduire_blancs(T, R).
sauter_blancs([C|T], R) :- blanc(C), !, sauter_blancs(T, R).
sauter_blancs(T, T).

% la propriété Unicode White_Space
blanc(C) :- between(0x9, 0xD, C), !.
blanc(0x20). blanc(0x85). blanc(0xA0). blanc(0x1680).
blanc(C) :- between(0x2000, 0x200A, C), !.
blanc(0x2028). blanc(0x2029). blanc(0x202F). blanc(0x205F). blanc(0x3000).

%!  forme_suspecte(+Forme, -Raison)  (INV-N3) un caractère de contrôle C0 ou C1 dans la forme d'origine.
%   Sont des caractères de contrôle : U+0000 à U+001F (C0, dont CR, LF et tabulation : la fin de ligne du format est
%   retirée par le lecteur avant, § 6.3), U+007F (DEL, rangé avec C0 : le contrôle ASCII) et U+0080 à U+009F (C1). La forme
%   est gardée telle quelle, avec l'attribut `forme_suspecte` ; elle n'est jamais corrigée.
forme_suspecte(Forme, Raison) :-
    atom_codes(Forme, Cs),
    findall(C, ( member(C, Cs), controle(C) ), L0), sort(L0, L),
    L \== [],
    Raison = controle(L).
controle(C) :- C < 0x20.
controle(C) :- between(0x7F, 0x9F, C).
