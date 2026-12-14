from __future__ import annotations

from getpass import getpass
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from app.security import hash_password


def main() -> None:
    password = getpass("Contraseña administrativa (mínimo 10 caracteres): ")
    confirmation = getpass("Repite la contraseña: ")
    if password != confirmation:
        raise SystemExit("Las contraseñas no coinciden.")
    print(hash_password(password))


if __name__ == "__main__":
    main()

