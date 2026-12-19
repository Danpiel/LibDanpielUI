"""Run with --check to verify embedded copies. Default updates them."""
from pathlib import Path
import argparse

parser = argparse.ArgumentParser()
parser.add_argument("--check", action="store_true")
args = parser.parse_args()
source = Path(__file__).with_name("LibDanpielUI.lua")
addons = "dDisenchant dHideTaxiLeave dLootTable dMouseOverCasts dOutfits sFilter".split()
for name in addons:
    target = source.parent.parent / name / source.name
    if not target.is_file() or source.read_bytes() != target.read_bytes():
        if args.check:
            raise SystemExit(f"Out of sync: {target}")
        target.write_bytes(source.read_bytes())
