"""Chemins communs des tests du pilote (campagne B). Les tests ne modifient ni le dépôt du moteur ni les dossiers d'entrée."""
import os
import sys

RACINE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KIT = os.path.join(RACINE, 'kit')
OUTILS = os.path.join(RACINE, 'outils')
sys.path.insert(0, KIT)
sys.path.insert(0, OUTILS)

DEPOT = os.environ.get('OEDIPAMAAS_DEPOT', '/home/user/oedipamaas')
NOMS_PROPRES = os.path.join(DEPOT, 'oedipamaas', 'socle', 'noms_propres.pl')
MOTEUR_CLES = os.path.join(RACINE, 'tests', 'moteur_cles.pl')
BASE = '/home/user/donnees/base_main_1912'
FREQ = '/home/user/donnees/campagne_b_1912/priorites_reelles/freq/freq_reel.tsv'
AGREG = '/home/user/donnees/campagne_b_1912/priorites_reelles/freq/nom_cles_agreg.tsv'
DIAG = '/home/user/donnees/campagne_b_1912/diagnostic_noms/sorties'
