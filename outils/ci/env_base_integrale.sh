# Exemple d'environnement pour les tests plunit qui demandent une base intégrale et des données d'acceptation figées.
# À charger (". outils/ci/env_base_integrale.sh") après restauration des archives : docs/TESTS_BASE_INTEGRALE.md.
# Il ne pose ni OEDIPAMAAS_BASE (la base intégrale contrôlée), ni OEDIPAMAAS_UDPIPE, ni OEDIPAMAAS_MODELES.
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
# Héritage des noms (test_heritage_noms) : base d'avant E-H (UDPipe) ; index Stanza sans E-H (invariant 73A237)
export OEDIPAMAAS_HERITAGE_BASE="$_d/base_ref_2712b"
export OEDIPAMAAS_HERITAGE_AVANT_STANZA="$_d/tri_3112/idx/base_sansEH/requetes_index.pl"
# D0-b A1 et D-r R3 (test_d0b_genres, test_d_r_recit) : la base des références 1.4 (19/12)
export OEDIPAMAAS_BASE_REF_1912="$_d/base_ref_d0b"
# Protocole 1.10 et politique du témoin (test_identite_categories_protocole_independant, test_politique_temoin_independant .pl et .py) :
# la base intégrale contrôlée elle-même. Sans cette variable, et sans base au chemin par défaut, leurs groupes de commande sont sautés.
if [ -n "${OEDIPAMAAS_BASE:-}" ]; then export OEDIPAMAAS_BASE_CHEMIN="$OEDIPAMAAS_BASE"
else echo "env_base_integrale.sh : OEDIPAMAAS_BASE n'est pas posée avant ce fichier ; OEDIPAMAAS_BASE_CHEMIN non posée, groupes de commande sautés" >&2; fi
unset _d
