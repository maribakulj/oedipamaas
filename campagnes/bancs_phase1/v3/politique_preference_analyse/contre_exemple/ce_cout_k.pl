:- encoding(utf8).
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
