%   La configuration par défaut du calcul de typage_libelles.pl (docs/ETAPE2_SENS_LIBELLES.md, § 5.5, § 10). Lue par read_term,
%   jamais consultée ; chaque clé une fois, toutes obligatoires.
%
%   Le fondement des prémisses est un paramètre de la ressource : une décision ultérieure (Q-A, Q-B) change les certificats
%   sans recalculer les exclusions. Dans l'attente de la propriétaire, le choix le plus prudent : des hypothèses.
%   La clôture des inventaires nominaux anglais de WordNet est la proposition K1 (INTERPRETATIONS § 3.2), que K ne déclare pas
%   aujourd'hui (§ 5.5) ; elle est enregistrée comme hypothèse, et ne porte que sur les noms qui ont au moins un sens. Sa nature,
%   inventaire_non_atteste (rectificatif § 4.6), est distincte de celle du fondement des paires. Sans la ligne cloture/3, aucun
%   inventaire n'est clos et aucune exclusion n'est possible. Aucun inventaire français n'est clos (Q-C, étape 3).
%
%   P_pref, P_cls et P_trad ont chacun leur fondement (rectificatif § 4.7, Q-A) : hypothese par défaut, en attendant la décision de
%   la propriétaire. L'attestation des liens lexicaux (étape 3) n'est pas un terme de ce fichier : c'est l'option
%   --attestation=FICHIER de calculer_typage.pl ; sans elle, aucun lien français n'est attesté.

version_ressource(3).
borne_cas(64).
fondement(p_cls, hypothese(connaissance_non_attestee, adaptateur(p_cls), [])).
fondement(p_pref, hypothese(connaissance_non_attestee, adaptateur(p_pref), [])).
fondement(p_trad, hypothese(connaissance_non_attestee, adaptateur(p_trad), [])).
fondement(paires, hypothese(connaissance_non_attestee, table_sortes(_), [])).
cloture(en, n, hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])).
