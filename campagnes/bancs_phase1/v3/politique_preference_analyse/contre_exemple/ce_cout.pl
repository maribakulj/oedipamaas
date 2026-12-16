/* Contre-exemple minimal : le départage à coût égal (par candidat) change le nombre d'hypothèses de la preuve retenue.
   swipl ce_cout.pl   (lit seulement le noyau du worktree ; n'écrit rien dans le dépôt) */
:- encoding(utf8).
:- initialization(main, main).
:- use_module('/home/user/oedipamaas-pref-wt/oedipamaas/socle/satisfaction').
:- use_module('/home/user/oedipamaas-pref-wt/oedipamaas/socle/verificateur').

% kA : sous(s1, t2) incertain ; kB : le même K, les identifiants s1 et s2 échangés
k(kA, [sens(fr,n,w,s1)-a, sens(fr,n,w,s2)-a, sens(fr,n,w,s3)-a,
       sous(s1,t1)-a, sous(s2,t1)-a, sous(s2,t2)-a, sous(s1,t2)-h]).
k(kB, [sens(fr,n,w,s1)-a, sens(fr,n,w,s2)-a, sens(fr,n,w,s3)-a,
       sous(s2,t1)-a, sous(s1,t1)-a, sous(s1,t2)-a, sous(s2,t2)-h]).

construire(M) :-
    k(M, Fs),
    forall(member(N/A, [sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1,
                        cle_de_nom/2, alias/2, distincts_documentes/3]), dynamic(M:N/A)),
    assertz(M:version(M)), assertz(M:perimetre(p)), assertz(M:concept(t1)), assertz(M:concept(t2)),
    forall(member(F-C, Fs), ( assertz(M:F), ( C == a -> Fo = attestee(essai) ; Fo = hypothese(connaissance_non_attestee, essai, conditions(toutes, p)) ),
                              assertz(M:fondement(F, Fo)) )).

graphe([texte("x"), doc(fr, inconnu), entite(e1, w, p_1), polarite(e1, pos), modalite(e1, affirme), portee(e1, represente),
        enonciateur(e1, auteur), passage(p_1, 0, 1)]).

main :-
    graphe(G), Q = requete(q, et([type(v(x), t1), type(v(x), t2)])),
    forall(member(M, [kA, kB]),
           (   construire(M),
               satisfaction:satisfaire(M, G, Q, [langue_requete(fr)], resultat(St, [P], _)),
               P = preuve(_, _, _, _, Js, Hs), length(Hs, NH),
               verificateur:verifier(M, G, Q, fr, P, V),
               format("~w : ~w, ~d hypothèses, verdict ~w~n  appuis ~q~n  hyps ~q~n", [M, St, NH, V, Js, Hs]) )),
    % la preuve alternative dans kA : sens témoin s2 pour les deux atomes (chaque candidat a le même coût L que celui du noyau
    % pour le premier atome ; moins cher pour le second)
    satisfaction:satisfaire(kA, G, Q, [langue_requete(fr)], resultat(_, [preuve(Id, Vs, Rg, S, _, _)], _)),
    Js2 = [j([1], type(v(x), t1), appui(e1, e1, p_1, chemin(w, [s2, t1]))), j([2], type(v(x), t2), appui(e1, e1, p_1, chemin(w, [s2, t2])))],
    Hs2 = [hyp(lecture_sens, sens_suppose(e1, w, t1)), hyp(lecture_sens, sens_suppose(e1, w, t2))],
    verificateur:verifier(kA, G, Q, fr, preuve(Id, Vs, Rg, S, Js2, Hs2), V2),
    format("kA, preuve alternative (s2) : 2 hypothèses, verdict ~w~n", [V2]).
