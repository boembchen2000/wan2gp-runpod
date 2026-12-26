#!/usr/bin/env python3
"""Drop packages that would replace the base image CUDA/Blackwell PyTorch stack."""

from __future__ import annotations

import re
import sys
from pathlib import Path

SKIP = {"torch", "torchvision", "torchaudio", "xformers"}


def package_name(requirement: str) -> str:
    requirement = requirement.split(";", 1)[0].strip()
    return re.split(r"[\s\[=<>!~@]", requirement, maxsplit=1)[0].strip().lower()


def main() -> int:
    if len(sys.argv) != 3:
        print(f"Usage: {sys.argv[0]} REQUIREMENTS_IN REQUIREMENTS_OUT", file=sys.stderr)
        return 2

    src = Path(sys.argv[1])
    dst = Path(sys.argv[2])
    filtered: list[str] = []

    for raw in src.read_text(encoding="utf-8").splitlines():
        stripped = raw.split("#", 1)[0].strip()
        if not stripped:
            filtered.append(raw)
            continue
        name = package_name(stripped)
        if name in SKIP:
            print(f"Skipping {name} to preserve the base image PyTorch stack")
            continue
        filtered.append(raw)

    dst.write_text("\n".join(filtered) + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
