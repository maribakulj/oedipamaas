/*  Tests du développeur de l'expérience du passé narratif (étude E2, Q-R13 (b) ; option experience(passe_narratif) du lecteur, --experience passe_narratif de
    la commande ; règle exacte en tête de la section « Le passé narratif » de oedipamaas/socle/interpretation.pl). L'option est EXPÉRIMENTALE et désactivée par défaut.

    Groupes sans analyseur : des analyses en dépendances relevées une fois (sorties d'UDPipe 2.5, françaises et anglaises) passent par interpretation:interpreter/7.
    Groupe de bout en bout : la commande, sur la base de la CI (OEDIPAMAAS_CI_BASE), avec UDPipe (OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES) ; sinon SAUTÉ,
    avec un message sur la sortie d'erreur (OEDIPAMAAS_CI_CHAINE=1 : un prérequis absent est un échec).

    Ces tests sont ceux du développeur : ils vérifient que la règle écrite est celle qui est codée. Ils ne mesurent ni le rappel ni les codes parasites (étude E2).  */
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(process)).
:- use_module(library(json)).
:- encoding(utf8).

:- set_test_options([output(always)]).
:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

% --- l'analyse (relevée), lue sous des options données -------------------------------------------------------------------------
phrase_de(Texte, Ws, phrase(Ms)) :- mots(Ws, Texte, 1, 0, Ms).
mots([], _, _, _, []).
mots([w(Fo, Le, C, Tr, H, R)|Ws], Texte, I, P0, [mot(I, Fo, Le, C, Tr, H, R, D, F)|Ms]) :-
    sub_atom(Texte, D, L, _, Fo), D >= P0, !, F is D + L, I1 is I + 1, mots(Ws, Texte, I1, F, Ms).

lire(Langue, Options, Texte, Ws, Fs) :-
    phrase_de(Texte, Ws, P),
    unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'),
    once(interpretation:interpreter(Texte, Langue, description, 0, [P], Fs, Options)).

sans(Langue, Texte, Ws, Fs) :- lire(Langue, [ancrage(par_construction), recit_rapporte(true)], Texte, Ws, Fs).
avec(Langue, Texte, Ws, Fs) :- lire(Langue, [ancrage(par_construction), recit_rapporte(true), experience(passe_narratif)], Texte, Ws, Fs).

% la portée de l'assertion `entite` de lemme L (la première) ; de l'événement de lemme L ; du nom N
portee_de_l_entite(Fs, L, P) :- memberchk(entite(E, L, _), Fs), memberchk(portee(E, P), Fs).
portee_de_l_evenement(Fs, L, P) :- memberchk(evenement(V, L, _), Fs), memberchk(portee(V, P), Fs).
portee_du_nom(Fs, N, P) :- memberchk(nom(A, _, N, _), Fs), memberchk(portee(A, P), Fs).
aucun_represente(Fs) :- \+ memberchk(portee(_, represente), Fs).

% les analyses relevées (UDPipe, modèles UD 2.5 français et anglais) ; « Au premier plan » y est « À le premier plan » (le mot multiple de l'analyse est éclaté : la
% forme du jeton doit se retrouver dans le texte)
% « Saint Pierre fut crucifié à Rome. »
ws_pierre_crucifie(Ws) :- Ws = [w('Saint',saint,'NOUN',['Gender'='Masc','Number'='Sing'],2,nmod),
    w('Pierre','Pierre','PROPN',[],4,'nsubj:pass'),
    w(fut,être,'AUX',['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Past','VerbForm'='Fin'],4,'aux:pass'),
    w(crucifié,crucifier,'VERB',['Gender'='Masc','Number'='Sing','Tense'='Past','VerbForm'='Part'],0,root),
    w(à,à,'ADP',[],6,case),
    w('Rome','Rome','PROPN',[],4,'obl:arg'),
    w('.','.','PUNCT',[],4,punct)].

% « On voit saint Pierre qui fut crucifié. »
ws_on_voit_pierre_relative(Ws) :- Ws = [w('On',on,'PRON',['Gender'='Masc','Number'='Sing','Person'='3'],2,nsubj),
    w(voit,voir,'VERB',['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'],0,root),
    w(saint,saint,'NOUN',['Gender'='Masc','Number'='Sing'],2,obj),
    w('Pierre','Pierre','PROPN',[],3,appos),
    w(qui,qui,'PRON',['PronType'='Rel'],7,'nsubj:pass'),
    w(fut,être,'AUX',['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Past','VerbForm'='Fin'],7,'aux:pass'),
    w(crucifié,crucifier,'VERB',['Gender'='Masc','Number'='Sing','Tense'='Past','VerbForm'='Part'],3,'acl:relcl'),
    w('.','.','PUNCT',[],2,punct)].

% « Un lion dort. »
ws_lion_dort(Ws) :- Ws = [w('Un',un,'DET',['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'],2,det),
    w(lion,lion,'NOUN',['Gender'='Masc','Number'='Sing'],0,root),
    w(dort,dort,'ADJ',['Gender'='Masc','Number'='Sing'],2,amod),
    w('.','.','PUNCT',[],2,punct)].

% « Un lion dormait près d'un arbre. »
ws_lion_dormait(Ws) :- Ws = [w('Un',un,'DET',['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'],2,det),
    w(lion,lion,'NOUN',['Gender'='Masc','Number'='Sing'],3,nsubj),
    w(dormait,dormir,'VERB',['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Imp','VerbForm'='Fin'],0,root),
    w(près,près,'ADV',[],3,obj),
    w('d\'',de,'ADP',[],7,case),
    w(un,un,'DET',['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'],7,det),
    w(arbre,arbre,'NOUN',['Gender'='Masc','Number'='Sing'],4,'obl:arg'),
    w('.','.','PUNCT',[],3,punct)].

% « Au premier plan, un lion dormait. »
ws_premier_plan_dormait(Ws) :- Ws = [w('À',à,'ADP',[],4,case),
    w(le,le,'DET',['Definite'='Def','Gender'='Masc','Number'='Sing','PronType'='Art'],4,det),
    w(premier,premier,'ADJ',['Gender'='Masc','Number'='Sing'],4,amod),
    w(plan,plan,'NOUN',['Gender'='Masc','Number'='Sing'],8,'obl:mod'),
    w(',',',','PUNCT',[],4,punct),
    w(un,un,'DET',['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'],7,det),
    w(lion,lion,'NOUN',['Gender'='Masc','Number'='Sing'],8,nsubj),
    w(dormait,dormir,'VERB',['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Imp','VerbForm'='Fin'],0,root),
    w('.','.','PUNCT',[],8,punct)].

% « Un homme a tué un lion. »
ws_passe_compose(Ws) :- Ws = [w('Un',un,'DET',['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'],2,det),
    w(homme,homme,'NOUN',['Gender'='Masc','Number'='Sing'],4,nsubj),
    w(a,avoir,'AUX',['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'],4,'aux:tense'),
    w(tué,tuer,'VERB',['Gender'='Masc','Number'='Sing','Tense'='Past','VerbForm'='Part'],0,root),
    w(un,un,'DET',['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'],6,det),
    w(lion,lion,'NOUN',['Gender'='Masc','Number'='Sing'],4,obj),
    w('.','.','PUNCT',[],4,punct)].

% « Charlemagne fut couronné et sacré empereur à Rome. »
ws_charlemagne_conj(Ws) :- Ws = [w('Charlemagne','Charlemagne','PROPN',[],3,'nsubj:pass'),
    w(fut,être,'AUX',['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Past','VerbForm'='Fin'],3,'aux:pass'),
    w(couronné,couronner,'VERB',['Gender'='Masc','Number'='Sing','Tense'='Past','VerbForm'='Part'],0,root),
    w(et,et,'CCONJ',[],6,cc),
    w(sacré,sacrer,'ADP',[],6,case),
    w(empereur,empereur,'NOUN',['Gender'='Masc','Number'='Sing'],3,conj),
    w(à,à,'ADP',[],8,case),
    w('Rome','Rome','PROPN',[],6,nmod),
    w('.','.','PUNCT',[],3,punct)].

% « Un homme est couronné par un ange. »
ws_passif_present(Ws) :- Ws = [w('Un',un,'DET',['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'],2,det),
    w(homme,homme,'NOUN',['Gender'='Masc','Number'='Sing'],4,'nsubj:pass'),
    w(est,être,'AUX',['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'],4,'aux:pass'),
    w(couronné,couronner,'VERB',['Gender'='Masc','Number'='Sing','Tense'='Past','VerbForm'='Part'],0,root),
    w(par,par,'ADP',[],7,case),
    w(un,un,'DET',['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'],7,det),
    w(ange,ange,'NOUN',['Gender'='Masc','Number'='Sing'],4,'obl:agent'),
    w('.','.','PUNCT',[],4,punct)].

% « Saint Pierre était un apôtre. »
ws_pierre_apotre(Ws) :- Ws = [w('Saint',saint,'NOUN',['Gender'='Masc','Number'='Sing'],2,nmod),
    w('Pierre','Pierre','PROPN',[],5,nsubj),
    w(était,être,'AUX',['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Imp','VerbForm'='Fin'],5,cop),
    w(un,un,'DET',['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'],5,det),
    w(apôtre,apôtre,'NOUN',['Gender'='Masc','Number'='Sing'],0,root),
    w('.','.','PUNCT',[],5,punct)].

% « Saint Peter was crucified in Rome. »
ws_peter_crucified(Ws) :- Ws = [w('Saint','Saint','PROPN',['Number'='Sing'],4,'nsubj:pass'),
    w('Peter','Peter','PROPN',['Number'='Sing'],1,flat),
    w(was,be,'AUX',['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Past','VerbForm'='Fin'],4,'aux:pass'),
    w(crucified,crucify,'VERB',['Tense'='Past','VerbForm'='Part','Voice'='Pass'],0,root),
    w(in,in,'ADP',[],6,case),
    w('Rome','Rome','PROPN',['Number'='Sing'],4,obl),
    w('.','.','PUNCT',[],4,punct)].

% « David had killed Goliath. »
ws_david_pqp(Ws) :- Ws = [w('David','David','PROPN',['Number'='Sing'],3,nsubj),
    w(had,have,'AUX',['Mood'='Ind','Tense'='Past','VerbForm'='Fin'],3,aux),
    w(killed,kill,'VERB',['Tense'='Past','VerbForm'='Part'],0,root),
    w('Goliath','Goliath','PROPN',['Number'='Sing'],3,obj),
    w('.','.','PUNCT',[],3,punct)].

% « A lion has slept under a tree. »
ws_lion_present_perfect(Ws) :- Ws = [w('A',a,'DET',['Definite'='Ind','PronType'='Art'],2,det),
    w(lion,lion,'NOUN',['Number'='Sing'],4,nsubj),
    w(has,have,'AUX',['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'],4,aux),
    w(slept,sleep,'VERB',['Tense'='Past','VerbForm'='Part'],0,root),
    w(under,under,'ADP',[],7,case),
    w(a,a,'DET',['Definite'='Ind','PronType'='Art'],7,det),
    w(tree,tree,'NOUN',['Number'='Sing'],4,obl),
    w('.','.','PUNCT',[],4,punct)].

% « Saint George, who killed the dragon, stands on the right. »
ws_george_relative(Ws) :- Ws = [w('Saint','Saint','PROPN',['Number'='Sing'],9,nsubj),
    w('George','George','PROPN',['Number'='Sing'],1,flat),
    w(',',',','PUNCT',[],1,punct),
    w(who,who,'PRON',['PronType'='Rel'],5,nsubj),
    w(killed,kill,'VERB',['Mood'='Ind','Tense'='Past','VerbForm'='Fin'],1,'acl:relcl'),
    w(the,the,'DET',['Definite'='Def','PronType'='Art'],7,det),
    w(dragon,dragon,'NOUN',['Number'='Sing'],5,obj),
    w(',',',','PUNCT',[],5,punct),
    w(stands,stand,'VERB',['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'],0,root),
    w(on,on,'ADP',[],12,case),
    w(the,the,'DET',['Definite'='Def','PronType'='Art'],12,det),
    w(right,right,'NOUN',['Number'='Sing'],9,obl),
    w('.','.','PUNCT',[],9,punct)].


% --- le conditionnel et le subjonctif (revue de E2, décision C1) : relevés d'UDPipe 2.5 -------------------------------------------------------
% « Saint Pierre aurait tué un lion. » (aurait : Mood=Cnd, Tense=Pres)
ws_pierre_aurait_tue(Ws) :- Ws = [w('Saint',saint,'NOUN',['Gender'='Masc','Number'='Sing'],2,nmod),
    w('Pierre','Pierre','PROPN',[],4,nsubj),
    w(aurait,avoir,'AUX',['Mood'='Cnd','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'],4,'aux:tense'),
    w(tué,tuer,'VERB',['Gender'='Masc','Number'='Sing','Tense'='Past','VerbForm'='Part'],0,root),
    w(un,un,'DET',['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'],6,det),
    w(lion,lion,'NOUN',['Gender'='Masc','Number'='Sing'],4,obj),
    w('.','.','PUNCT',[],4,punct)].

% « Saint Pierre eût tué un lion. » (eût : Mood=Sub, Tense=Imp)
ws_pierre_eut_tue(Ws) :- Ws = [w('Saint',saint,'NOUN',['Gender'='Masc','Number'='Sing'],2,nmod),
    w('Pierre','Pierre','PROPN',[],4,nsubj),
    w(eût,avoir,'AUX',['Mood'='Sub','Number'='Sing','Person'='3','Tense'='Imp','VerbForm'='Fin'],4,'aux:tense'),
    w(tué,tuer,'VERB',['Gender'='Masc','Number'='Sing','Tense'='Past','VerbForm'='Part'],0,root),
    w(un,un,'DET',['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'],6,det),
    w(lion,lion,'NOUN',['Gender'='Masc','Number'='Sing'],4,obj),
    w('.','.','PUNCT',[],4,punct)].

% « Un lion aurait été peint par Rubens. » (le passif au conditionnel passé)
ws_lion_aurait_ete_peint(Ws) :- Ws = [w('Un',un,'DET',['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'],2,det),
    w(lion,lion,'NOUN',['Gender'='Fem','Number'='Sing'],5,'nsubj:pass'),
    w(aurait,avoir,'AUX',['Mood'='Cnd','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'],5,'aux:tense'),
    w(été,être,'AUX',['Gender'='Masc','Number'='Sing','Tense'='Past','VerbForm'='Part'],5,'aux:pass'),
    w(peint,peindre,'VERB',['Gender'='Masc','Number'='Sing','Tense'='Past','VerbForm'='Part'],0,root),
    w(par,par,'ADP',[],7,case),
    w('Rubens','Rubens','PROPN',[],5,'obl:agent'),
    w('.','.','PUNCT',[],5,punct)].

% « Saint Pierre serait tombé près d'un arbre. » (conditionnel passé d'un verbe d'état)
ws_pierre_serait_tombe(Ws) :- Ws = [w('Saint',saint,'NOUN',['Gender'='Masc','Number'='Sing'],2,nmod),
    w('Pierre','Pierre','PROPN',[],4,nsubj),
    w(serait,être,'AUX',['Mood'='Cnd','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'],4,'aux:tense'),
    w(tombé,tomber,'VERB',['Gender'='Masc','Number'='Sing','Tense'='Past','VerbForm'='Part'],0,root),
    w(près,près,'ADV',[],4,obj),
    w('d\'',de,'ADP',[],8,case),
    w(un,un,'DET',['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'],8,det),
    w(arbre,arbre,'NOUN',['Gender'='Masc','Number'='Sing'],5,'obl:arg'),
    w('.','.','PUNCT',[],4,punct)].

% « Saint Peter would have killed a lion. » (would : VerbForm=Fin, sans Tense ni Mood)
ws_peter_would_have_killed(Ws) :- Ws = [w('Saint','Saint','PROPN',['Number'='Sing'],5,nsubj),
    w('Peter','Peter','PROPN',['Number'='Sing'],1,flat),
    w(would,would,'AUX',['VerbForm'='Fin'],5,aux),
    w(have,have,'AUX',['VerbForm'='Inf'],5,aux),
    w(killed,kill,'VERB',['Tense'='Past','VerbForm'='Part'],0,root),
    w(a,a,'DET',['Definite'='Ind','PronType'='Art'],7,det),
    w(lion,lion,'NOUN',['Number'='Sing'],5,obj),
    w('.','.','PUNCT',[],5,punct)].


% --- les cas du contrat ---------------------------------------------------------------------------------------------------------
:- begin_tests(e2_contrat).

test(saint_pierre_fut_crucifie_a_rome_non_ancre_avec_l_option) :-
    T = 'Saint Pierre fut crucifié à Rome.', ws_pierre_crucifie(Ws),
    sans(fr, T, Ws, F0), \+ aucun_represente(F0),             % par défaut : tout est figuré
    avec(fr, T, Ws, F1), aucun_represente(F1),
    portee_du_nom(F1, 'Pierre', non_ancre), portee_du_nom(F1, 'Rome', non_ancre),
    portee_de_l_evenement(F1, crucifier, non_ancre).
test(on_voit_saint_pierre_qui_fut_crucifie_saint_pierre_represente) :-
    T = 'On voit saint Pierre qui fut crucifié.', ws_on_voit_pierre_relative(Ws),
    avec(fr, T, Ws, F),
    portee_du_nom(F, 'Pierre', represente), portee_de_l_entite(F, saint, represente),
    portee_de_l_evenement(F, voir, represente).
test(un_lion_dort_inchange) :-
    T = 'Un lion dort.', ws_lion_dort(Ws), sans(fr, T, Ws, F0), avec(fr, T, Ws, F1), F0 == F1,
    portee_de_l_entite(F1, lion, represente).
test(simple_past_anglais) :-
    T = 'Saint Peter was crucified in Rome.', ws_peter_crucified(Ws),
    sans(en, T, Ws, F0), \+ aucun_represente(F0),
    avec(en, T, Ws, F1), aucun_represente(F1).
test(simple_past_actif_anglais) :-                           % « David killed Goliath with a stone. » (analyse des tests D0-b)
    Ws = [w('David', 'David', 'PROPN', ['Number'='Sing'], 2, nsubj),
          w(killed, kill, 'VERB', ['Mood'='Ind', 'Tense'='Past', 'VerbForm'='Fin'], 0, root),
          w('Goliath', 'Goliath', 'PROPN', ['Number'='Sing'], 2, obj), w(with, with, 'ADP', [], 6, case),
          w(a, a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 6, det), w(stone, stone, 'NOUN', ['Number'='Sing'], 2, obl),
          w('.', '.', 'PUNCT', [], 2, punct)],
    T = 'David killed Goliath with a stone.',
    sans(en, T, Ws, F0), \+ aucun_represente(F0), avec(en, T, Ws, F1), aucun_represente(F1).
test(past_perfect_anglais) :-
    T = 'David had killed Goliath.', ws_david_pqp(Ws),
    sans(en, T, Ws, F0), \+ aucun_represente(F0), avec(en, T, Ws, F1), aucun_represente(F1).

:- end_tests(e2_contrat).

% --- les temps visés et les temps qui ne le sont pas -------------------------------------------------------------------------------
:- begin_tests(e2_temps).

test(passe_compose_francais) :-
    T = 'Un homme a tué un lion.', ws_passe_compose(Ws),
    sans(fr, T, Ws, F0), \+ aucun_represente(F0), avec(fr, T, Ws, F1), aucun_represente(F1).
test(imparfait_francais) :-
    T = 'Un lion dormait près d\'un arbre.', ws_lion_dormait(Ws),
    sans(fr, T, Ws, F0), portee_de_l_entite(F0, lion, represente),
    avec(fr, T, Ws, F1), portee_de_l_entite(F1, lion, non_ancre), portee_de_l_entite(F1, arbre, non_ancre).
test(copule_a_l_imparfait) :-                                % « Saint Pierre était un apôtre. » : la forme finie est la copule
    T = 'Saint Pierre était un apôtre.', ws_pierre_apotre(Ws),
    avec(fr, T, Ws, F1), aucun_represente(F1).
test(passif_au_present_n_est_pas_un_passe) :-
    T = 'Un homme est couronné par un ange.', ws_passif_present(Ws),
    sans(fr, T, Ws, F0), avec(fr, T, Ws, F1), F0 == F1.
test(present_perfect_anglais_n_est_pas_vise) :-
    T = 'A lion has slept under a tree.', ws_lion_present_perfect(Ws),
    sans(en, T, Ws, F0), avec(en, T, Ws, F1), F0 == F1.
test(le_conjoint_sans_forme_propre_herite_du_passe) :-       % « fut couronné et sacré » : un seul prédicat fini, au passé
    T = 'Charlemagne fut couronné et sacré empereur à Rome.', ws_charlemagne_conj(Ws),
    avec(fr, T, Ws, F1), aucun_represente(F1).
test(la_relative_au_passe_n_entraine_pas_son_antecedent) :-  % l'antécédent est dans la proposition de son gouverneur, au présent
    T = 'Saint George, who killed the dragon, stands on the right.', ws_george_relative(Ws),
    avec(en, T, Ws, F),
    portee_de_l_entite(F, saint, represente), portee_du_nom(F, 'George', represente),
    portee_de_l_entite(F, dragon, non_ancre), portee_de_l_evenement(F, kill, non_ancre),
    portee_de_l_evenement(F, stand, represente).
test(ce_que_le_texte_rattache_a_l_image_reste_figure) :-     % l'ancrage restreint : le cadre de l'image rattache le sujet, même au passé
    T = 'À le premier plan, un lion dormait.', ws_premier_plan_dormait(Ws),
    avec(fr, T, Ws, F), portee_de_l_entite(F, lion, represente).

% le conditionnel et le subjonctif ne sont pas du passé narratif (décision C1 de la revue) : le traitement actuel est conservé, à l'identique
test(conditionnel_passe_francais_n_est_pas_un_passe) :-       % « Saint Pierre aurait tué un lion. » : aurait = Cnd, Pres ; tué = participe passé
    T = 'Saint Pierre aurait tué un lion.', ws_pierre_aurait_tue(Ws),
    sans(fr, T, Ws, F0), avec(fr, T, Ws, F1), F0 == F1,
    portee_de_l_entite(F1, lion, represente), portee_de_l_evenement(F1, tuer, represente).
test(subjonctif_imparfait_n_est_pas_un_passe) :-               % « Saint Pierre eût tué un lion. » : eût = Sub, Imp (un temps du passé, mais un mode irréel)
    T = 'Saint Pierre eût tué un lion.', ws_pierre_eut_tue(Ws),
    sans(fr, T, Ws, F0), avec(fr, T, Ws, F1), F0 == F1,
    portee_de_l_evenement(F1, tuer, represente).
test(passif_au_conditionnel_n_est_pas_un_passe) :-             % « Un lion aurait été peint par Rubens. » : l'auxiliaire aux:pass est un participe ; la forme finie est au Cnd
    T = 'Un lion aurait été peint par Rubens.', ws_lion_aurait_ete_peint(Ws),
    sans(fr, T, Ws, F0), avec(fr, T, Ws, F1), F0 == F1,
    portee_de_l_entite(F1, lion, represente).
test(conditionnel_d_un_verbe_d_etat_n_est_pas_un_passe) :-
    T = 'Saint Pierre serait tombé près d\'un arbre.', ws_pierre_serait_tombe(Ws),
    sans(fr, T, Ws, F0), avec(fr, T, Ws, F1), F0 == F1.
test(would_have_killed_n_est_pas_un_passe) :-                  % anglais : « would » est fini sans temps ; aucun temps du passé fini
    T = 'Saint Peter would have killed a lion.', ws_peter_would_have_killed(Ws),
    sans(en, T, Ws, F0), avec(en, T, Ws, F1), F0 == F1.
test(le_passe_compose_a_l_indicatif_reste_un_passe) :-         % la garde du mode ne touche pas l'indicatif : « a tué » reste non_ancre
    T = 'Un homme a tué un lion.', ws_passe_compose(Ws),
    avec(fr, T, Ws, F1), aucun_represente(F1).

:- end_tests(e2_temps).

% --- les invariants -------------------------------------------------------------------------------------------------------------------
:- begin_tests(e2_invariants).

% toutes les analyses : l'option ne change que des portées, et seulement represente -> non_ancre ; le reste des faits est identique
analyses(Ls) :- findall(L-T-Ws, ( member(K, [pierre_crucifie, on_voit_pierre_relative, lion_dort, peter_crucified, david_pqp, lion_present_perfect,
                                              passe_compose, passif_present, premier_plan_dormait, pierre_apotre, george_relative, lion_dormait,
                                              charlemagne_conj, pierre_aurait_tue, pierre_eut_tue, lion_aurait_ete_peint, pierre_serait_tombe,
                                              peter_would_have_killed]),
                                   atom_concat(ws_, K, N), G =.. [N, Ws], call(G), analyse_texte(K, L, T) ), Ls).
analyse_texte(pierre_crucifie, fr, 'Saint Pierre fut crucifié à Rome.').
analyse_texte(on_voit_pierre_relative, fr, 'On voit saint Pierre qui fut crucifié.').
analyse_texte(lion_dort, fr, 'Un lion dort.').
analyse_texte(peter_crucified, en, 'Saint Peter was crucified in Rome.').
analyse_texte(david_pqp, en, 'David had killed Goliath.').
analyse_texte(lion_present_perfect, en, 'A lion has slept under a tree.').
analyse_texte(passe_compose, fr, 'Un homme a tué un lion.').
analyse_texte(passif_present, fr, 'Un homme est couronné par un ange.').
analyse_texte(premier_plan_dormait, fr, 'À le premier plan, un lion dormait.').
analyse_texte(pierre_apotre, fr, 'Saint Pierre était un apôtre.').
analyse_texte(george_relative, en, 'Saint George, who killed the dragon, stands on the right.').
analyse_texte(lion_dormait, fr, 'Un lion dormait près d\'un arbre.').
analyse_texte(charlemagne_conj, fr, 'Charlemagne fut couronné et sacré empereur à Rome.').
analyse_texte(pierre_aurait_tue, fr, 'Saint Pierre aurait tué un lion.').
analyse_texte(pierre_eut_tue, fr, 'Saint Pierre eût tué un lion.').
analyse_texte(lion_aurait_ete_peint, fr, 'Un lion aurait été peint par Rubens.').
analyse_texte(pierre_serait_tombe, fr, 'Saint Pierre serait tombé près d\'un arbre.').
analyse_texte(peter_would_have_killed, en, 'Saint Peter would have killed a lion.').

test(l_option_ne_change_que_des_portees_et_les_retire_seulement, [true(N > 0)]) :-
    analyses(Ls), length(Ls, N0), N0 == 18,
    findall(x, ( member(L-T-Ws, Ls), sans(L, T, Ws, F0), avec(L, T, Ws, F1),
                 exclude([F]>>(F = portee(_, _)), F0, S0), exclude([F]>>(F = portee(_, _)), F1, S1), S0 == S1,
                 findall(A-P, member(portee(A, P), F0), Ps0), findall(A-P, member(portee(A, P), F1), Ps1),
                 pairs_keys(Ps0, K), pairs_keys(Ps1, K),
                 forall(( member(A-P1, Ps1), memberchk(A-P0, Ps0) ), ( P1 == P0 ; P0 == represente, P1 == non_ancre )) ), Xs),
    length(Xs, N).
test(l_option_est_deterministe) :-
    analyses(Ls), forall(member(L-T-Ws, Ls), ( avec(L, T, Ws, F1), avec(L, T, Ws, F2), F1 == F2 )).
test(avec_ancrage_requis_l_option_est_sans_effet) :-          % déjà requis : aucune différence
    analyses(Ls),
    forall(member(L-T-Ws, Ls),
           ( lire(L, [ancrage(requis), recit_rapporte(true)], T, Ws, F0),
             lire(L, [ancrage(requis), recit_rapporte(true), experience(passe_narratif)], T, Ws, F1), F0 == F1 )).
test(une_experience_inconnue_est_refusee, [throws(error(domain_error(experience, passe_futur), _))]) :-
    ws_lion_dort(Ws), lire(fr, [ancrage(par_construction), experience(passe_futur)], 'Un lion dort.', Ws, _).
test(le_contexte_de_l_erreur_d_experience_est_clos) :-         % R4 : aucune variable dans l'erreur levée
    ws_lion_dort(Ws),
    catch(lire(fr, [ancrage(par_construction), experience(passe_futur)], 'Un lion dort.', Ws, _), Err, true),
    Err = error(domain_error(experience, passe_futur), Ctx), ground(Ctx), ground(Err).
test(toutes_les_occurrences_d_experience_sont_validees, [throws(error(domain_error(experience, passe_futur), _))]) :-
    ws_lion_dort(Ws), lire(fr, [ancrage(par_construction), experience(passe_narratif), experience(passe_futur)], 'Un lion dort.', Ws, _).
test(une_occurrence_invalide_en_tete_est_refusee, [throws(error(domain_error(experience, passe_futur), _))]) :-
    ws_lion_dort(Ws), lire(fr, [ancrage(par_construction), experience(passe_futur), experience(passe_narratif)], 'Un lion dort.', Ws, _).
test(une_experience_non_instanciee_est_refusee_sans_variable_dans_l_erreur) :-
    ws_lion_dort(Ws),
    catch(lire(fr, [ancrage(par_construction), experience(_)], 'Un lion dort.', Ws, _), Err, true),
    Err = error(instantiation_error, Ctx), ground(Ctx).
test(deux_occurrences_valides_sont_acceptees) :-
    T = 'Saint Pierre fut crucifié à Rome.', ws_pierre_crucifie(Ws),
    lire(fr, [ancrage(par_construction), recit_rapporte(true), experience(passe_narratif), experience(passe_narratif)], T, Ws, F1),
    avec(fr, T, Ws, F2), F1 == F2.
test(sans_option_ancrage_l_experience_est_refusee, [throws(error(existence_error(option, ancrage), _))]) :-
    ws_lion_dort(Ws), lire(fr, [experience(passe_narratif)], 'Un lion dort.', Ws, _).

:- end_tests(e2_invariants).

% --- de bout en bout ------------------------------------------------------------------------------------------------------------------

prerequis_manquants(Ms) :-
    findall(V, ( member(V, ['OEDIPAMAAS_CI_BASE', 'OEDIPAMAAS_UDPIPE', 'OEDIPAMAAS_MODELES']), \+ getenv(V, _) ), Ms).
groupe_voulu(Groupe) :-
    prerequis_manquants(Ms),
    (   Ms == [] -> true
    ;   getenv('OEDIPAMAAS_CI_CHAINE', '1') -> throw(error(existence_error(prerequis, Ms), _))
    ;   format(user_error, "test_e2_passe_narratif (~w) : SAUTÉ (~w ; OEDIPAMAAS_CI_CHAINE=1 absente)~n", [Groupe, Ms]), fail
    ).

% la commande : les lignes de la sortie standard et le statut
commande(Args, Lignes, Statut) :-
    dossier_des_tests(D), directory_file_path(D, '../../oedipamaas/socle/commande.pl', C0), absolute_file_name(C0, C),
    getenv('OEDIPAMAAS_CI_BASE', Base),
    process_create(path(swipl), [C, '--base', Base|Args], [stdout(pipe(Out)), stderr(null), process(Pid), environment(['LC_ALL'='C.UTF-8'])]),
    set_stream(Out, encoding(utf8)),
    read_string(Out, _, S), close(Out), process_wait(Pid, Statut),
    split_string(S, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    maplist([L, J]>>( open_string(L, St), json_read_dict(St, J) ), Ls, Lignes).
commande(Args, Lignes) :- commande(Args, Lignes, _).

:- begin_tests(e2_commande, [condition(groupe_voulu(e2_commande))]).

test(par_defaut_aucune_trace_de_l_experience) :-
    commande(['--texte', 'Saint Pierre fut crucifié à Rome.', '--genre', description, '--langue', fr], [L]),
    L.erreur == null, \+ get_dict(experience, L.lecture, _), \+ get_dict(experience, L.versions.reglages, _),
    protocole:valider_sortie(L, []).
test(avec_l_option_la_ligne_la_dit_et_le_passe_est_non_ancre) :-
    Args = ['--texte', 'Saint Pierre fut crucifié à Rome.', '--genre', description, '--langue', fr],
    commande(Args, [L0]), append(Args, ['--experience', passe_narratif], Args1), commande(Args1, [L1]),
    L1.erreur == null, L1.lecture.experience.nom == "passe_narratif", L1.lecture.experience.appliquee == true,
    L1.versions.reglages.experience == "passe_narratif",
    L1.lecture.ancrage == "par_construction",
    protocole:valider_sortie(L1, []),
    length(L0.codes, N0), length(L1.codes, N1), N1 < N0.
test(un_genre_qui_requiert_l_ancrage_ignore_l_experience_avec_mention) :-
    forall(member(G, [notice, cartel, savant]),
           (   Args = ['--texte', 'Saint Pierre fut crucifié à Rome.', '--genre', G, '--langue', fr],
               commande(Args, [L0]), append(Args, ['--experience', passe_narratif], Args1), commande(Args1, [L1]),
               L1.lecture.experience.nom == "passe_narratif", L1.lecture.experience.appliquee == false,
               L1.codes == L0.codes, protocole:valider_sortie(L1, [])
           )).
test(le_present_et_le_non_verbal_sont_inchanges_a_l_octet) :-
    forall(member(T, ['Un lion dort.', 'On voit saint Pierre qui fut crucifié.']),
           (   Args = ['--texte', T, '--genre', description, '--langue', fr],
               commande(Args, [L0]), append(Args, ['--experience', passe_narratif], Args1), commande(Args1, [L1]),
               L1.codes == L0.codes
           )).
test(l_anglais_au_simple_past) :-
    Args = ['--texte', 'Saint Peter was crucified in Rome.', '--genre', description, '--langue', en],
    commande(Args, [L0]), append(Args, ['--experience', passe_narratif], Args1), commande(Args1, [L1]),
    length(L0.codes, N0), length(L1.codes, N1), N1 < N0, L1.lecture.experience.appliquee == true.
test(inconnu_strict_ignore_l_experience_avec_mention) :-       % R2 : inconnu hors mode strict est lu comme une description (appliquee) ; strict, l'ancrage est requis (ignoree)
    Args = ['--texte', 'Saint Pierre fut crucifié à Rome.', '--genre', inconnu, '--langue', fr, '--strict'],
    commande(Args, [L0]), append(Args, ['--experience', passe_narratif], Args1), commande(Args1, [L1]),
    L1.lecture.ancrage == "requis", L1.lecture.strict == true,
    L1.lecture.experience.nom == "passe_narratif", L1.lecture.experience.appliquee == false,
    L1.codes == L0.codes, protocole:valider_sortie(L1, []).
test(inconnu_non_strict_applique_l_experience) :-
    Args = ['--texte', 'Saint Pierre fut crucifié à Rome.', '--genre', inconnu, '--langue', fr],
    commande(Args, [L0]), append(Args, ['--experience', passe_narratif], Args1), commande(Args1, [L1]),
    L1.lecture.ancrage == "par_construction", L1.lecture.experience.appliquee == true,
    length(L0.codes, N0), length(L1.codes, N1), N1 < N0, protocole:valider_sortie(L1, []).
test(le_validateur_rejette_un_lecture_experience_mal_forme) :-   % R2 : le contrôle est celui du validateur (protocole 1.5), sur une ligne réelle
    Args = ['--texte', 'Saint Pierre fut crucifié à Rome.', '--genre', description, '--langue', fr, '--experience', passe_narratif],
    commande(Args, [L]), protocole:valider_sortie(L, []),
    Lec = L.lecture,
    forall(member(Mal, [ _{nom: "autre", appliquee: true},                    % un nom inconnu
                         _{nom: "passe_narratif", appliquee: "oui"},          % appliquee non booléen
                         _{nom: "passe_narratif"},                            % appliquee manquant
                         _{appliquee: true},                                  % nom manquant
                         _{nom: "passe_narratif", appliquee: true, en_trop: 1},
                         null, "passe_narratif", 1 ]),
           (   L1 = L.put(lecture, Lec.put(experience, Mal)),
               protocole:valider_sortie(L1, Es), Es \== []
           )),
    L2 = L.put(versions, L.versions.put(reglages, L.versions.reglages.put(experience, "autre"))),   % le réglage déclaré, mal formé
    protocole:valider_sortie(L2, Es2), Es2 \== [].
test(usage_une_experience_inconnue_et_la_baseline_sont_refusees) :-
    commande(['--texte', 'x', '--experience', passe_futur], _, S1), S1 == exit(2),
    commande(['--texte', 'x', '--experience', passe_narratif, '--raisonneur', 'historique-t1t2'], _, S2), S2 == exit(2).

% B2 (revue de la PR 74) : le validateur refuse appliquee vrai avec l'ancrage requis, et lecture.experience sans versions.reglages.experience (ou l'inverse)
test(le_validateur_refuse_l_experience_appliquee_sous_ancrage_requis) :-
    Args = ['--texte', 'Saint Pierre fut crucifié à Rome.', '--genre', cartel, '--langue', fr, '--experience', passe_narratif],
    commande(Args, [L]), protocole:valider_sortie(L, []),
    L.lecture.ancrage == "requis", L.lecture.experience.appliquee == false,
    L1 = L.put(lecture, L.lecture.put(experience, L.lecture.experience.put(appliquee, true))),
    protocole:valider_sortie(L1, Es), Es \== [].
test(le_validateur_exige_lecture_experience_et_reglage_ensemble) :-
    Args = ['--texte', 'Saint Pierre fut crucifié à Rome.', '--genre', description, '--langue', fr, '--experience', passe_narratif],
    commande(Args, [L]), protocole:valider_sortie(L, []),
    del_dict(experience, L.lecture, _, Lec0), L1 = L.put(lecture, Lec0),                         % lecture.experience absent, le réglage présent
    protocole:valider_sortie(L1, Es1), Es1 \== [],
    del_dict(experience, L.versions.reglages, _, Rg0), L2 = L.put(versions, L.versions.put(reglages, Rg0)),   % le réglage absent, lecture.experience présent
    protocole:valider_sortie(L2, Es2), Es2 \== [],
    L3 = L1.put(versions, L.versions.put(reglages, Rg0)),                                       % ni l'un ni l'autre : la sortie par défaut
    protocole:valider_sortie(L3, []).
test(le_validateur_accepte_une_ligne_sans_lecture_avec_le_reglage) :-    % un document sans description (un titre seul) n'a pas de lecture : le réglage seul est admis
    tmp_file(e2, Base), atom_concat(Base, '_entree.jsonl', E), atom_concat(Base, '_sortie.jsonl', S),
    setup_call_cleanup(( open(E, write, O, [encoding(utf8)]),
                         format(O, "{\"id\":\"t1\",\"langue\":\"fr\",\"titre\":\"La Tour de Babel\"}~n", []), close(O) ),
                       ( commande(['--entree', E, '--sortie', S, '--experience', passe_narratif], _),
                         setup_call_cleanup(open(S, read, In, [encoding(utf8)]), json_read_dict(In, L), close(In)),
                         assertion(\+ get_dict(lecture, L, _)), assertion(L.versions.reglages.experience == "passe_narratif"),
                         protocole:valider_sortie(L, Es), assertion(Es == []) ),
                       ( catch(delete_file(E), _, true), catch(delete_file(S), _, true), atom_concat(S, '.manifeste.json', M), catch(delete_file(M), _, true) )).

:- end_tests(e2_commande).

% --- B2 du validateur : appliquee vaut vrai si et seulement si l'ancrage est par construction ---------------------------------------------
% Spécification : docs/INTEGRATION_NOYAU.md, « Sémantique d'appliquee » (true : lecture.ancrage = "par_construction" ; false : le genre requiert déjà l'ancrage, soit
% cartel, notice, savant, inconnu en mode strict). Constat 4 de la revue de la PR 75 : appliquee faux avec par_construction (genres description et inconnu non strict)
% était accepté. Chaque cas part d'une ligne réelle de la commande, valide, et la modifie d'un seul champ.
:- begin_tests(e2_validateur_b2, [condition(groupe_voulu(e2_validateur_b2))]).

ligne_reelle(Genre, Strict, L) :-
    Args0 = ['--texte', 'Saint Pierre fut crucifié à Rome.', '--genre', Genre, '--langue', fr, '--experience', passe_narratif],
    (   Strict == true -> append(Args0, ['--strict'], Args) ; Args = Args0 ),
    commande(Args, [L]), L.erreur == null, protocole:valider_sortie(L, []).
avec_appliquee(L, V, L1) :- L1 = L.put(lecture, L.lecture.put(experience, L.lecture.experience.put(appliquee, V))).

% la ligne réelle est acceptée telle quelle ; la même ligne avec appliquee inversé est refusée (un seul champ change)
accepte_et_refuse_l_inverse(Genre, Strict, Ancrage, Appliquee) :-
    ligne_reelle(Genre, Strict, L),
    L.lecture.ancrage == Ancrage, L.lecture.experience.appliquee == Appliquee,
    protocole:valider_sortie(L, []),
    ( Appliquee == true -> Inverse = false ; Inverse = true ),
    avec_appliquee(L, Inverse, L1),
    protocole:valider_sortie(L1, Es), Es \== [].

test(description_par_construction_appliquee_vrai_accepte_faux_refuse) :-
    accepte_et_refuse_l_inverse(description, false, "par_construction", true).
test(inconnu_non_strict_par_construction_appliquee_vrai_accepte_faux_refuse) :-
    accepte_et_refuse_l_inverse(inconnu, false, "par_construction", true).
test(cartel_requis_appliquee_faux_accepte_vrai_refuse) :-
    accepte_et_refuse_l_inverse(cartel, false, "requis", false).
test(notice_requis_appliquee_faux_accepte_vrai_refuse) :-
    accepte_et_refuse_l_inverse(notice, false, "requis", false).
test(savant_requis_appliquee_faux_accepte_vrai_refuse) :-
    accepte_et_refuse_l_inverse(savant, false, "requis", false).
test(inconnu_strict_requis_appliquee_faux_accepte_vrai_refuse) :-
    accepte_et_refuse_l_inverse(inconnu, true, "requis", false).
test(le_refus_de_appliquee_faux_n_ecarte_pas_le_reste_de_la_ligne) :-   % cas limite : seul le champ appliquee est en cause (appliquee vrai remis, la ligne redevient valide)
    ligne_reelle(description, false, L),
    avec_appliquee(L, false, L1), protocole:valider_sortie(L1, Es1), Es1 \== [],
    avec_appliquee(L1, true, L2), protocole:valider_sortie(L2, []).

:- end_tests(e2_validateur_b2).

% La même matrice sans analyseur ni base (ligne construite à la main, contrôle de lecture c_lecture/4 du validateur) : elle tourne partout, y compris hors CI.
:- begin_tests(e2_validateur_b2_sans_analyseur).

ligne_main(Reglage, Lec, D) :-
    Rg0 = _{refonte: false},
    (   Reglage == oui -> Rg = Rg0.put(experience, "passe_narratif") ; Rg = Rg0 ),
    D = _{erreur: null, raisonneur: "noyau", versions: _{reglages: Rg}, lecture: Lec}.
lecture_main(Genre, Ancrage, Strict, Appliquee, L) :-
    L0 = _{genre: Genre, ancrage: Ancrage, strict: Strict, marqueurs_sans_portee: 0},
    L = L0.put(experience, _{nom: "passe_narratif", appliquee: Appliquee}).
verdict(Genre, Ancrage, Strict, Appliquee, Es) :-
    lecture_main(Genre, Ancrage, Strict, Appliquee, L), ligne_main(oui, L, D),
    findall(M, protocole:c_lecture(D, lecture, L, erreur(_, M)), Es).

test(appliquee_vrai_par_construction_est_accepte) :-
    forall(member(G-S, ["description"-false, "inconnu"-false]), verdict(G, "par_construction", S, true, [])).
test(appliquee_faux_requis_est_accepte) :-
    forall(member(G-S, ["cartel"-false, "notice"-false, "savant"-false, "inconnu"-true]), verdict(G, "requis", S, false, [])).
test(appliquee_faux_par_construction_est_refuse) :-
    forall(member(G-S, ["description"-false, "inconnu"-false]),
           ( verdict(G, "par_construction", S, false, Es), Es \== [] )).
test(appliquee_vrai_requis_est_refuse) :-
    forall(member(G-S, ["cartel"-false, "notice"-false, "savant"-false, "inconnu"-true]),
           ( verdict(G, "requis", S, true, Es), Es \== [] )).
test(l_ecart_n_est_pas_un_effet_du_reglage) :-          % cas limite : sans le réglage, l'accepté devient refusé, mais pour une autre raison (les deux ensemble)
    lecture_main("description", "par_construction", false, true, L), ligne_main(non, L, D),
    findall(M, protocole:c_lecture(D, lecture, L, erreur(_, M)), Es), Es \== [].

:- end_tests(e2_validateur_b2_sans_analyseur).
