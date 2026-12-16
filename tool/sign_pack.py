"""Signe content/pack.json avec Ed25519 : écrit content/pack.json.sig (base64).

La clé privée (32 octets en base64) vient de la variable d'environnement
REVIZZ_PACK_SIGNING_KEY, fournie par un secret GitHub : jamais dans le repo.
    REVIZZ_PACK_SIGNING_KEY=... python3 tool/sign_pack.py
"""
import base64
import json
import os
import sys

from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey

PACK = "content/pack.json"


def main():
    seed = os.environ.get("REVIZZ_PACK_SIGNING_KEY", "")
    if not seed:
        sys.exit("Secret REVIZZ_PACK_SIGNING_KEY manquant")
    key = Ed25519PrivateKey.from_private_bytes(base64.b64decode(seed))
    with open(PACK, "rb") as f:
        body = f.read()
    json.loads(body)  # refuse de signer un fichier qui n'est pas du JSON
    signature = key.sign(body)
    with open(PACK + ".sig", "w", encoding="ascii") as f:
        f.write(base64.b64encode(signature).decode() + "\n")
    print(f"{PACK} signé ({len(body)} octets)")


if __name__ == "__main__":
    main()
