/*  Revue sémantique C21 (lot 3) : contre-modèles exécutés de la réduction « avec »/« with » -> rôle instrument.

    Méthode de conventions_moteur_guide/ANALYSE.md, § 5.1 (contre_modeles/cm.pl), avec le lecteur RÉEL :
      - Q_s : le graphe que le lecteur (interpretation.pl) tire du libellé Iconclass réel (UDPipe 1, modèles 2.5),
        devenu requête par requetes_iconclass:graphe_requete/4 (« le graphe du lecteur devenu requête ») ;
      - G   : le graphe que le même lecteur écrit pour un texte qui décrit vraiment une scène où Φ est fausse ;
      - satisfaction du noyau (satisfaction.pl), K jouet k_c21 (celui des tests, connaissances_gen : tout mot est son
        propre concept ; la clé d'un nom normalisée comme dans le moteur), adapté en 0.4 par tests/plunit/adaptation_04
        pour fr et en. Aucun K Iconclass.
    Une référence par contre-modèle : le libellé lui-même lu comme un texte ; le statut du contre-modèle est le même.
    Un témoin par contre-modèle : le même texte sans « with »/« avec » devant X ; Q_s n'y est pas établie (le
    contre-modèle tient à la réduction, non à autre chose).
    Puis le comparateur du noyau entre Q_s et les trois formes de Φ que le guide v2.1 donne à un complément en
    « with » (§ 3.5 co_agent, § 3.6 relation de la figure, § 5.6 instrument).
    Code : extraction du commit 068e367 (base du lot 3 ; interpretation.pl y est inchangé dans le worktree du lot 3)
      git -C /home/user/oedipamaas-lot3-wt archive 068e367 oedipamaas tests/plunit | tar -x -C $SRC
    Lancement (depuis tests/plunit de l'extraction : l'adaptateur charge k/adaptateur_historique par un chemin relatif) :
      cd $SRC/tests/plunit && SRC=$SRC OEDIPAMAAS_UDPIPE=… OEDIPAMAAS_MODELES=… swipl -g main -t halt <ce fichier>
    k_c21.pl est lu dans le dossier de ce fichier. */
:- encoding(utf8).
:- prolog_load_context(directory, D), asserta(dossier_du_script(D)).

src(S) :- getenv('SRC', S), !.
src('/home/user/scratch/semantic-auditor_c21/src').

charger :-
    src(S),
    forall(member(M, ['oedipamaas/socle/udpipe', 'oedipamaas/socle/interpretation', 'oedipamaas/socle/assertions',
                      'oedipamaas/socle/requetes', 'oedipamaas/socle/requetes_iconclass', 'tests/plunit/adaptation_04']),
           ( atomic_list_concat([S, '/', M], P), use_module(P) )),
    atomic_list_concat([S, '/oedipamaas/socle/noms_propres'], Np), use_module(Np, []),
    dossier_du_script(D), atomic_list_concat([D, '/k_c21'], Kc), use_module(Kc, []).

lire(T, L, Fs) :-
    udpipe:analyser_lot([T], L, [Ph]),
    interpretation:interpreter(T, L, inconnu, 0, Ph, Fs).

qs(T, L, Q) :-
    lire(T, L, Fs), requetes_iconclass:graphe_requete(Fs, all, Cs, Rs),
    format("  libellé (~w) : « ~w »~n  Q_s = ~q~n  raisons du lecteur : ~q~n", [L, T, Cs, Rs]),
    Q = et(Cs).

g(T, L, Fs) :-
    lire(T, L, Fs), assertions:valider(Fs, Err),
    format("  texte (~w) : « ~w »~n  assertions valides : ~q~n", [L, T, Err]),
    forall(( member(A, Fs), functor(A, F, _), memberchk(F, [entite, evenement, role, relation, nom, propriete, polarite]),
             \+ ( A = polarite(_, pos) ) ),
           format("    ~q~n", [A])).

% K des tests en fr et en (les mêmes sens dans chaque langue) ; la langue de la requête est celle du document
k(K4) :- adaptation_04:k04(k_c21, [fr, en], K4).
sat(Q, Fs, St) :-
    k(K4), memberchk(doc(L, _), Fs),
    satisfaction:satisfaire(K4, Fs, requete(q, Q), [langue_requete(L)], resultat(St, Els, C)),
    format("  => statut de Q_s sur G : ~q (~q)~n", [St, C]),
    (   memberchk(St, [inconnue, incomplet]) -> format("     éléments : ~W~n", [Els, [max_depth(12), quoted(true)]])
    ;   St == etablie_sous_hypotheses, Els = [P|_] -> format("     première preuve : ~W~n", [P, [max_depth(9), quoted(true)]])
    ;   true ).

cm(Id, Titre, Lib-LL, Texte-LT, Temoin-LW, Phi) :-
    format("~n== ~w : ~w~n", [Id, Titre]),
    qs(Lib, LL, Q),
    format(" Référence (le libellé lu comme un texte) :~n"), g(Lib, LL, GR), sat(Q, GR, _),
    format(" Contre-modèle :~n"), g(Texte, LT, G), sat(Q, G, _),
    format("  Φ (lecture admissible, guide v2.1) : ~w~n", [Phi]),
    format(" Témoin (sans la préposition devant X) :~n"), g(Temoin, LW, GW), sat(Q, GW, _).

cmp(Nom, Q1, Q2) :-
    format("~n== ~w~n", [Nom]),
    forall(member(Q-N, [Q1-'Q_s', Q2-'Φ']), ( requetes:bien_formee(requete(x, Q), Es), format("  bonne forme ~w : ~q~n", [N, Es]) )),
    catch(( adaptation_04:comparer(k_c21, aucune, requete(a, Q1), requete(b, Q2), V), format("  verdict : ~q~n", [V]) ),
          E, format("  erreur : ~q~n", [E])).

main :-
    charger,
    cm('CM1', 'co_agent (guide § 3.5), en, 71H1441',
       "David speaks with Goliath"-en,
       "David speaks with Saul, with Goliath in the background."-en,
       "David speaks with Saul. Goliath is in the background."-en,
       'speak(e), agent(e, David), co_agent(e, Goliath) : Goliath est l\'interlocuteur. Dans la scène, David parle à Saül ; Goliath, au fond, ne participe pas : Φ fausse.'),
    cm('CM2', 'co_agent (guide § 3.5), fr, 71C112',
       "Abraham dialoguant avec Dieu"-fr,
       "Abraham dialoguant avec un ange, avec Dieu dans les nuées"-fr,
       "Abraham dialoguant avec un ange ; Dieu dans les nuées"-fr,
       'dialoguer(e), agent(e, Abraham), co_agent(e, Dieu). Dans la scène, l\'interlocuteur est l\'ange ; Dieu est dans les nuées : Φ fausse.'),
    cm('CM3', 'compagnon (guide § 3.6), fr, 71F452',
       "le prêtre Lévite part avec les Danites"-fr,
       "Le prêtre Lévite part sans eux, avec les Danites endormis dans la maison."-fr,
       "Le prêtre Lévite part sans eux ; les Danites sont endormis dans la maison."-fr,
       'partir(e), agent(e, prêtre), relation(prêtre, lex:avec, Danites) : les Danites l\'accompagnent. Dans la scène, le prêtre part seul, les Danites dorment dans la maison : Φ fausse.'),
    cm('CM4', 'compagnon (guide § 3.6), en, 94B162',
       "Theseus marches with an army against Creon"-en,
       "Theseus marches with an army against Creon watching him from the walls."-en,
       "Theseus marches with a guard. An army against Creon is watching him from the walls."-en,
       'march(e), agent(e, Theseus), relation(Theseus, lex:with, army), contre Créon : l\'armée accompagne Thésée. Dans la scène, l\'armée regarde depuis les murs : Φ fausse.'),
    cm('CM5', 'instrument (guide § 5.6), en, 96A3431 (proposition principale du libellé)',
       "Mithra stabs a bull with a dagger"-en,
       "Mithra stabs a bull with a sword, with a dagger in his belt."-en,
       "Mithra stabs a bull with a sword. A dagger is in his belt."-en,
       'stab(e), agent(e, Mithra), patient(e, bull), instrument(e, dagger). Dans la scène, Mithra frappe avec l\'épée ; le poignard reste à la ceinture : Φ fausse.'),
    cm('CM6', 'instrument (guide § 5.6), fr, 45B413',
       "saluer avec le drapeau"-fr,
       "saluer avec la main, avec le drapeau à terre"-fr,
       "saluer avec la main ; le drapeau est à terre"-fr,
       'saluer(e), instrument(e, drapeau) : on salue avec le drapeau (on l\'incline, on l\'agite). Dans la scène, on salue de la main, le drapeau est à terre : Φ fausse.'),
    % Le comparateur : Q_s (rôle instrument sur l'événement) contre les trois formes de Φ du guide
    Base = [evenement(v(e), speak), nom(v(d), ['DAVID']), nom(v(g), ['GOLIATH']), role(v(e), agent, v(d)), distincts(v(d), v(g))],
    append(Base, [role(v(e), instrument, v(g))], Qs),
    append(Base, [role(v(e), co_agent, v(g))], PhiCo),
    append(Base, [relation(v(d), with, v(g))], PhiRel),
    append(Base, [role(v(e), instrument, v(g))], PhiIns),
    append(Base, [role(v(e), agent, v(g))], PhiQref),
    cmp('Q_s instrument / Φ co_agent (§ 3.5)', et(Qs), et(PhiCo)),
    cmp('Q_s instrument / q_ref du guide pour § 3.5 (co_agent écrit agent, L5)', et(Qs), et(PhiQref)),
    cmp('Q_s instrument / Φ relation with de la figure (§ 3.6)', et(Qs), et(PhiRel)),
    cmp('Q_s instrument / Φ instrument (§ 5.6) : la même écriture', et(Qs), et(PhiIns)).
