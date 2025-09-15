import os
import sys
from pathlib import Path

## ###############################################################
## GLOBAL PARAMETERS
## ###############################################################

DRY_RUN = False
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
  ".sh", ".out", ".o1", ".lock", "_backup", ".png", ".pdf", ".tmp",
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
  if any(file_pattern in path_str for file_pattern in DELETE_IF):
    return "delete"
  if any(file_pattern in path_str for file_pattern in VERIFY_IF):
    return "verify"
  if BE_AGGRESSIVE:
    return "delete"
  return "nothing"

def process_report(report_path: Path) -> None:
  print(f"\nProcessing {report_path}")
  if not report_path.exists():
    print("  (missing)"); return
  with report_path.open() as fp:
    for entry_index, entry in enumerate(fp, 1):
      if entry_index == 1 or entry.strip().startswith("EXPIRES AT"):
        continue
      if "/" not in entry:
        continue
      file_path = Path(entry.strip().split()[-1])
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