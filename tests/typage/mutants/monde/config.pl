%   Monde d'essai : la configuration, au format de oedipamaas/typage/config_defaut.pl.
version_ressource(2).
borne_cas(64).
fondement(p_cls, hypothese(connaissance_non_attestee, adaptateur(p_cls), [])).
fondement(p_pref, hypothese(connaissance_non_attestee, adaptateur(p_pref), [])).
fondement(p_trad, hypothese(connaissance_non_attestee, adaptateur(p_trad), [])).
fondement(paires, hypothese(connaissance_non_attestee, table_sortes(_), [])).
cloture(en, n, hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])).
