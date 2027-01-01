# Exemple d'environnement pour les tests plunit qui demandent une base intégrale et des données d'acceptation figées.
# À charger (". outils/ci/env_base_integrale.sh") après restauration des archives : docs/TESTS_BASE_INTEGRALE.md.
# Il ne pose ni OEDIPAMAAS_BASE (la base intégrale contrôlée, à poser AVANT de charger ce fichier), ni OEDIPAMAAS_UDPIPE, ni
# OEDIPAMAAS_MODELES, ni OEDIPAMAAS_EXIGER_DONNEES (=1 : le contrôle échoue sur tout saut que ces données doivent lever).
: "${OEDIPAMAAS_DONNEES_TESTS:=/home/user/donnees/tests_base_integrale}"
export OEDIPAMAAS_DONNEES_TESTS
_d="$OEDIPAMAAS_DONNEES_TESTS"

# C24 (test_c24_parenthese_gabarit_spec) : l'index d'avant C24 et la liste figée reconstruite
export OEDIPAMAAS_C24_INDEX_AVANT="$_d/tri_3112/idx/base_c24/requetes_index.pl"
export OEDIPAMAAS_C24_CANDIDATS="$_d/tri_3112/idx/C24_reconstruite.tsv"
# Lot 3 (test_lot3_detecteurs_spec) : index d'avant et d'après le lot, et la mesure de l'étude
export OEDIPAMAAS_INDEX_AVANT_LOT3="$_d/tri_3112/idx/base_227b0e48/requetes_index.pl"
export OEDIPAMAAS_INDEX_APRES_LOT3="$_d/tri_3112/idx/base_d883734b/requetes_index.pl"
export OEDIPAMAAS_MESURE_LOT3="$_d/lot3_mesure"
# Héritage des noms (test_heritage_noms) : base d'avant E-H (UDPipe), avec les listes de noms de R-P ; index Stanza sans E-H (invariant 73A237)
export OEDIPAMAAS_HERITAGE_BASE="$_d/base_rp_avant_eh"
export OEDIPAMAAS_HERITAGE_AVANT_STANZA="$_d/tri_3112/idx/base_sansEH/requetes_index.pl"
# D0-b A1 et D-r R3 (test_d0b_genres, test_d_r_recit) : la base des références 1.4 (19/12)
export OEDIPAMAAS_BASE_REF_1912="$_d/base_ref_d0b"
# Portée par les codes et mesure des étapes : le K de production, passe 1 (k_production_2612)
export OEDIPAMAAS_K_PRODUCTION="$_d/k_production_p1/passe1"
export OEDIPAMAAS_K="$_d/k_production_p1/passe1"
# Registre des défauts de la ressource, version 1.1.0 (registre_ressources_110)
export OEDIPAMAAS_REGISTRE="$_d/registre_ressources/registre.jsonl"
# Témoin indépendant de la politique (test_politique_temoin_independant) : la base du chemin complet (base_ref_2612d, copie)
export OEDIPAMAAS_BASE_CHEMIN="$_d/base_ref_2612d"
# WordNet 3.0 Prolog et WOLF intégraux (désignation relationnelle) ; une valeur déjà posée est gardée
: "${OEDIPAMAAS_WOLF:=$_d/wolf/wn-data-fra.tab}"
: "${OEDIPAMAAS_WN_PROLOG:=$_d/wnprolog/prolog}"
export OEDIPAMAAS_WOLF OEDIPAMAAS_WN_PROLOG
# La base contrôlée elle-même, sous ses deux autres noms : OEDIPAMAAS_CI_BASE (groupes de commande de test_d0_titre,
# test_d0b_dr_impl, test_e2_passe_narratif, comme la seconde passe de nuit.yml) et OEDIPAMAAS_BASE_DR (désignation
# relationnelle : sans elle, ses groupes dr_lecteur*, dr_compilation* et dr_commande* sont sautés)
if [ -n "${OEDIPAMAAS_BASE:-}" ]; then
  export OEDIPAMAAS_CI_BASE="$OEDIPAMAAS_BASE" OEDIPAMAAS_BASE_DR="$OEDIPAMAAS_BASE"
else
  echo "env_base_integrale.sh : OEDIPAMAAS_BASE n'est pas posée ; OEDIPAMAAS_CI_BASE et OEDIPAMAAS_BASE_DR ne le sont donc pas" >&2
fi
unset _d
