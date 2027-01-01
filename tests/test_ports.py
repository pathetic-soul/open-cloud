import json
import shutil
import subprocess
from pathlib import Path

import pytest

DEPLOY = Path(__file__).resolve().parents[1] / "deploy"
STACKS = sorted({p.parent for p in DEPLOY.glob("*/*compose.yml")})


def merged_config(stack: Path) -> dict:
    files = sorted(stack.glob("*compose.yml")) + sorted(stack.glob("override.yml"))
    args = [a for f in files for a in ("-f", str(f))]
    example, real = stack / ".env.example", stack / ".env"
    made = example.exists() and not real.exists()
    if made:
        shutil.copy(example, real)
    try:
        out = subprocess.run(
            ["docker", "compose", *args, "config", "--format", "json"],
            check=True,
            capture_output=True,
            text=True,
        )
    finally:
        if made:
            real.unlink()
    return json.loads(out.stdout)


@pytest.mark.parametrize("stack", STACKS, ids=lambda p: p.name)
def test_ports_are_loopback_only(stack: Path) -> None:
    for name, service in merged_config(stack)["services"].items():
        for port in service.get("ports", []):
            assert port.get("host_ip") == "127.0.0.1", f"{stack.name}/{name}: {port}"
