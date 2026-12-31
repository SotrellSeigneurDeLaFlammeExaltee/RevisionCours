"""Régénère tout le pack, une matière après l'autre : python3 tool/content/tout.py"""
import os
import subprocess
import sys

MATIERES = ["r301_web", "r302_java", "r303_analyse", "r304_qualite", "r307_sql",
            "r308_proba", "r309_crypto", "r310_mgmt", "pro_reseau", "sae_s301", "droit"]

here = os.path.dirname(os.path.abspath(__file__))
for name in MATIERES:
    subprocess.run([sys.executable, os.path.join(here, f"{name}.py")], check=True)
subprocess.run([sys.executable, os.path.join(here, "schemas.py")], check=True)
