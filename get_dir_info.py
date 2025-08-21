import sys, os
import humanize
from typing import Iterable, Tuple
from pathlib import Path

def format_bytes(size_bytes: int) -> str:
  return humanize.naturalsize(size_bytes, binary=True)

def list_children(directory: Path) -> Iterable[Path]:
  # return directory.iterdir() # slower than os.scandir
  with os.scandir(directory) as iterator:
    for entry in iterator:
      yield Path(entry.path)

def dir_stats(directory: Path) -> Tuple[int, int]:
  file_count = 0
  total_bytes = 0
  for sub_dir, _, file_names in os.walk(directory, onerror=None, followlinks=False):
    for name in file_names:
      file_path = os.path.join(sub_dir, name)
      try:
        stat_info = os.stat(file_path, follow_symlinks=False)
      except (FileNotFoundError, PermissionError):
        continue
      file_count += 1
      total_bytes += stat_info.st_size
  return file_count, total_bytes

def file_stats(file_path: Path) -> Tuple[int, int]:
  try:
    size_bytes = file_path.stat().st_size
  except (FileNotFoundError, PermissionError):
    size_bytes = 0
  return 1, size_bytes

def collect_and_stream(target_dir: Path) -> tuple[list[tuple[str, int, int]], int, int]:
  sep = ":"
  header = f"NAME {sep} NUM FILES {sep} SIZE"
  print(f"LIVE SUMMARY UNDER: {target_dir}")
  print(header)
  print("-" * len(header))
  total_files = 0
  total_bytes = 0
  results: list[tuple[str, int, int]] = []
  for child in sorted(list_children(target_dir), key=lambda _path: _path.name.casefold()):
    if child.is_dir():
      file_count, size_bytes = dir_stats(child)
    elif child.is_file():
      file_count, size_bytes = file_stats(child)
    else:
      ## skip special entries (symlinks to dirs, sockets, etc.)
      continue
    total_files += file_count
    total_bytes += size_bytes
    results.append((child.name, file_count, size_bytes))
    print(f"{child.name} {sep} {file_count} {sep} {format_bytes(size_bytes)}")
  print("-" * len(header))
  print(f"TOTAL {sep} {total_files} {sep} {format_bytes(total_bytes)}")
  return results, total_files, total_bytes

def print_size_sorted_summary(
    results     : list[tuple[str, int, int]],
    total_files : int,
    total_bytes : int,
  ):
  ## prepare size-sorted rows
  sorted_rows = sorted(results, key=lambda r: r[2], reverse=True)
  ## precompute total row values
  header_name     = "NAME"
  header_files    = "FILES"
  header_size     = "SIZE"
  total_label     = "TOTAL"
  total_files_str = str(total_files)
  total_size_str  = format_bytes(total_bytes)
  ## compute column widths for alignment
  name_width  = max([len(header_name), len(total_label)] + [len(name) for name, _, _ in sorted_rows], default=4)
  files_width = max([len(header_files), len(total_files_str)] + [len(str(count)) for _, count, _ in sorted_rows], default=4)
  size_width = max([len(header_size), len(total_size_str)] + [len(format_bytes(size)) for *_, size in sorted_rows], default=4)
  ## pretty header
  print("SUMMARY SORTED BY DIRECTORY SIZE")
  print(f"{header_name.ljust(name_width)}  {header_files.ljust(files_width)}  {header_size.rjust(size_width)}")
  print(f'{"-"*name_width}  {"-"*files_width}  {"-"*size_width}')
  ## aligned rows
  for name, count, size in sorted_rows:
    size_h = format_bytes(size)
    print(f"{name.ljust(name_width)}  {str(count).ljust(files_width)}  {size_h.rjust(size_width)}")
  ## aligned totals
  print(f'{"-"*name_width}  {"-"*files_width}  {"-"*size_width}')
  print(f"{total_label.ljust(name_width)}  {total_files_str.ljust(files_width)}  {total_size_str.rjust(size_width)}")

def main(argv: list[str] | None = None) -> int:
  argv = argv or sys.argv[1:]
  target_dir = Path(argv[0]) if argv else Path(".")
  target_dir = target_dir.resolve()
  if not target_dir.exists():
    print(f"dir-info: path not found: {target_dir}", file=sys.stderr)
    return 2
  ## enable line-buffered stdout so prints appear immediately
  if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(line_buffering=True)
  ## live pass to collect results
  print(" ")
  results, total_files, total_bytes = collect_and_stream(target_dir)
  ## final summary view
  print(" ")
  print_size_sorted_summary(results, total_files, total_bytes)
  return 0

if __name__ == "__main__":
  raise SystemExit(main())

## .