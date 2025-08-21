import os
import sys
from pathlib import Path

## ###############################################################
## GLOBAL PARAMETERS
## ###############################################################

DRY_RUN       = True
BE_AGGRESSIVE = False

SAFE_ROOTS = [
  Path("/scratch/jh2/nk7952"),
  Path("/scratch/ek9/nk7952"),
  Path("/scratch/mk27/nk7952"),
]

REPORT_PATHS = [
  Path("/home/586/nk7952/nci_quarantined_files.txt"),
  Path("/home/586/nk7952/nci_warned_files.txt"),
]

DELETE_IF = [
  ".sh", ".out", ".o1", ".lock", "_backup", ".png", ".pdf",
]

VERIFY_IF = [
  "Turb", "flash", "_chk_", ".dat", ".log",
  ".par", ".txt", ".json", ".h5",
  ".code-workspace",
]

## ###############################################################
## HELPERS
## ###############################################################

def under_safe_root(path: Path) -> bool:
  try:
    rp = path.resolve()
  except FileNotFoundError:
    return any(str(path).startswith(str(root)) for root in SAFE_ROOTS)
  return any(root == rp or root in rp.parents for root in SAFE_ROOTS)

def _is_regularish_file(path: Path) -> bool:
  ## avoid directories
  return path.is_file() or path.is_symlink()

def delete_file(path: Path) -> None:
  if not under_safe_root(path):
    print("OUTSIDE ROOT:", path); return
  if not path.exists():
    print("NOTHING:", path); return
  if not _is_regularish_file(path):
    print("NOTHING:", path); return
  if DRY_RUN:
    print("DELETE (dry-run):", path); return
  try:
    path.unlink()
    print("DELETED:", path)
  except Exception as e:
    print("ERROR deleting", path, "->", e)

def verify_file(path: Path) -> None:
  if not under_safe_root(path):
    print("OUTSIDE ROOT:", path); return
  if not path.exists():
    print("NOTHING:", path); return
  if not _is_regularish_file(path):
    print("NOTHING:", path); return
  if DRY_RUN:
    print("VERIFY (dry-run):", path); return
  try:
    with open(path, "rb") as fp:
      _ = fp.read(16)
    print("VERIFIED:", path)
  except Exception as e:
    print("ERROR verifying", path, "->", e)

def decide_action(path: Path) -> str:
  path_str = str(path)
  if any(s in path_str for s in DELETE_IF):
    return "delete"
  if any(s in path_str for s in VERIFY_IF):
    return "verify"
  if BE_AGGRESSIVE:
    return "delete"
  return "nothing"

def process_report(path: Path) -> None:
  print(f"\nProcessing {path}")
  if not path.exists():
    print("  (missing)"); return
  with path.open() as fp:
    for i, line in enumerate(fp, 1):
      if i == 1 or line.strip().startswith("EXPIRES AT"):
        continue
      if "/" not in line:
        continue
      file_path = Path(line.strip().split()[-1])
      action = decide_action(file_path)
      if action == "delete":
        delete_file(file_path)
      elif action == "verify":
        verify_file(file_path)
      else:
        print("NOTHING:", file_path)

## ###############################################################
## ENTRY POINT
## ###############################################################

def main():
  for report_path in REPORT_PATHS:
    process_report(report_path)

if __name__ == "__main__":
  main()
  sys.exit(0)

##.