"""Copies the library into the addons that embed it. Run with --check to verify embedded copies. Default updates them."""
from pathlib import Path
import argparse

parser = argparse.ArgumentParser()
parser.add_argument("--check", action="store_true")
args = parser.parse_args()
source = Path(__file__).with_name("LibDanpielUI.lua")
root = source.parent.parent
addons = "dBattleText dDisenchant dHideTaxiLeave dKeep dLootTable dMouseOverCasts dOutfits sFilter ChronicleCompanionForever".split()
targets = [root / name / source.name for name in addons]
# GearSetImprover keeps every library in its Libs folder.
targets.append(root / "GearSetImprover-Forever" / "Libs" / "LibDanpielUI" / source.name)
for target in targets:
    if not target.is_file() or source.read_bytes() != target.read_bytes():
        if args.check:
            raise SystemExit(f"Out of sync: {target}")
        target.write_bytes(source.read_bytes())
