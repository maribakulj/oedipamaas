/*  L'écriture d'une entrée de journal des témoins (temoin_autochargement_delai.pl, injection_garde_lot.pl), inclus par eux et par
    test_autochargement_chaine_ci.pl (pas un test). Prédicats système seulement : les témoins n'importent aucune bibliothèque dans `user`.

    Une entrée est écrite alors qu'un délai (call_with_time_limit) peut être actif. `format/3` écrit directement dans le flux terme
    par terme : une échéance au milieu laissait un début de ligne, vidé à la fermeture et collé à l'entrée suivante. La ligne est donc
    construite en chaîne, puis écrite d'un seul appel : elle est entière ou absente. Si l'exception tombe avant cette écriture,
    l'entrée est écrite à nouveau puis l'exception est relancée : aucun événement ne se perd (une échéance juste après l'écriture
    donne la même entrée deux fois). Pas de sig_atomic/1 : il perd l'alarme du délai. La variable JOURNAL nomme le fichier.  */
:- encoding(utf8).

noter(E) :-
    getenv('JOURNAL', J),
    catch(journal_ajouter(J, E), Ex, (journal_ajouter(J, E), throw(Ex))).

journal_ajouter(J, E) :-
    format(string(Ligne), "~q.~n", [E]),
    setup_call_cleanup(open(J, append, S, [encoding(utf8)]), write(S, Ligne), close(S)).
