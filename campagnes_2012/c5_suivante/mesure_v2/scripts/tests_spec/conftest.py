import os
import pathlib
import sys

ICI = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(ICI))
# SCRIPTS_MESURE_V2 : copie des scripts à tester (contrôle par mutants) ; par défaut les scripts livrés
sys.path.insert(0, os.environ.get('SCRIPTS_MESURE_V2') or str(ICI.parent / 'scripts'))
