## useful shortcuts
alias less="less -SR"
alias da='deactivate'
alias cache_github_ssh_key='eval "$(ssh-agent -s)"; ssh-add ~/.ssh/id_ed25519_github'

## listing files
alias lsl='ls -lhF --color=auto'
alias lst='ls -lt --color=auto'
alias lsa='ls -alhF --color=auto'

## check expiry report
get_nci_expiry_report() {
  nci-file-expiry list-quarantined > "$HOME/nci_quarantined_files.txt"
  echo "Wrote $HOME/nci_quarantined_files.txt"
  nci-file-expiry list-warnings > "$HOME/nci_warned_files.txt"
  echo "Wrote $HOME/nci_warned_files.txt"
}

## create interactive CPU jobs
# usage: create_int_job_cpu --project <PROJECT> --ncpus <N>
#        [--queue Q]                 # e.g. express, normal, rsaa
#        [--walltime HH:MM:SS]       # e.g. 02:00:00
#        [--mem-per-cpu-gb M]        # auto: total mem = N × M
#        [--mem-gb T]                # explicit total host mem (overrides)
#        [--extra-storage path 1]    # e.g. scratch/other_project
#        [--extra-storage path 2]    # e.g. gdata/other_project
function create_int_job_cpu() {
  local project=""
  local ncpus=""
  local queue="express"
  local walltime="05:00:00"
  local mem_per_cpu_gb=""
  local total_mem_gb=""
  local -a extra_storages=()
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -p|--project)        project="$2"; shift 2 ;;
      -n|--ncpus)          ncpus="$2"; shift 2 ;;
      -q|--queue)          queue="$2"; shift 2 ;;
      -w|--walltime)       walltime="$2"; shift 2 ;;
      -M|--mem-per-cpu-gb) mem_per_cpu_gb="$2"; shift 2 ;;
      -m|--mem-gb)         total_mem_gb="$2"; shift 2 ;;
      -S|--extra-storage)  extra_storages+=("$2"); shift 2 ;;
      --)                  shift; break ;;
      -*)                  echo "Unknown option: $1" >&2; return 2 ;;
      *)                   echo "Unexpected positional arg: $1" >&2; return 2 ;;
    esac
  done
  if [[ -z "$project" || -z "$ncpus" ]]; then
    echo "Usage: create_int_job_cpu --project <PROJECT> --ncpus <N> [--queue Q] [--walltime HH:MM:SS] [--mem-per-cpu-gb M] [--mem-gb T] [--extra-storage path]..."
    return 2
  fi
  if ! [[ "$ncpus" =~ ^[0-9]+$ ]]; then echo "Error: --ncpus must be an integer" >&2; return 2; fi
  if [[ -n "$mem_per_cpu_gb" && ! "$mem_per_cpu_gb" =~ ^[0-9]+$ ]]; then echo "Error: --mem-per-cpu-gb must be an integer" >&2; return 2; fi
  if [[ -n "$total_mem_gb" && ! "$total_mem_gb" =~ ^[0-9]+$ ]]; then echo "Error: --mem-gb must be an integer" >&2; return 2; fi
  if [[ -z "$total_mem_gb" && -n "$mem_per_cpu_gb" ]]; then total_mem_gb=$(( ncpus * mem_per_cpu_gb )); fi
  local storage="scratch/${project}+gdata/${project}"
  for extra_storage in "${extra_storages[@]}"; do
    if [[ "$extra_storage" =~ ^(scratch|gdata)/[^/]+$ ]]; then
      storage+="+${extra_storage}"
    else
      echo "Warning: ignoring invalid --extra-storage '${extra_storage}'" >&2
    fi
  done
  local resource_list="walltime=${walltime},ncpus=${ncpus},storage=${storage}"
  if [[ -n "$total_mem_gb" ]]; then resource_list+=",mem=${total_mem_gb}GB"; fi
  echo "Requesting:"
  echo "> project=${project}"
  echo "> queue=${queue}"
  echo "> ncpus=${ncpus}"
  [[ -n "$mem_per_cpu_gb" ]] && echo "> mem_per_cpu_gb=${mem_per_cpu_gb}"
  [[ -n "$total_mem_gb"    ]] && echo "> mem=${total_mem_gb}GB"
  echo "> walltime=${walltime}"
  echo "> storage=${storage}"
  echo "> -l ${resource_list}"
  qsub -I -P "${project}" -q "${queue}" -l wd -l "${resource_list}"
}
function create_int_job_8cpus_jh2()   { create_int_job_cpu --project jh2 --ncpus 8 "$@"; }
function create_int_job_48cpus_jh2()  { create_int_job_cpu --project jh2 --ncpus 48 "$@"; }
function create_int_job_8cpus_rsaa()  { create_int_job_cpu --project mk27 --ncpus 8 --queue rsaa "$@"; }
function create_int_job_48cpus_rsaa() { create_int_job_cpu --project mk27 --ncpus 48 --queue rsaa "$@"; }

## create interactive GPU jobs
# usage: create_int_job_gpu --project <PROJECT> --ngpus <N>
#        [--queue Q]                 # e.g. gpursaa, gpuvolta
#        [--walltime HH:MM:SS]       # e.g. 03:00:00
#        [--cpu-per-gpu N]           # CPUs allocated per GPU (default 14 for gpursaa)
#        [--mem-per-gpu-gb M]        # auto: total mem = N × M
#        [--mem-gb T]                # explicit total host mem (overrides)
#        [--extra-storage path 1]    # e.g. scratch/other_project
#        [--extra-storage path 2]    # e.g. gdata/other_project
function create_int_job_gpu() {
  local project_name=""
  local num_gpus=""
  local queue_name="gpursaa"
  local walltime_hms="05:00:00"
  local cpu_per_gpu=""
  local mem_per_gpu_gb=""
  local total_mem_gb=""
  local -a extra_storages=()
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -p|--project)        project_name="$2"; shift 2 ;;
      -g|--ngpus)          num_gpus="$2"; shift 2 ;;
      -q|--queue)          queue_name="$2"; shift 2 ;;
      -w|--walltime)       walltime_hms="$2"; shift 2 ;;
      -c|--cpu-per-gpu)    cpu_per_gpu="$2"; shift 2 ;;
      -M|--mem-per-gpu-gb) mem_per_gpu_gb="$2"; shift 2 ;;
      -m|--mem-gb)         total_mem_gb="$2"; shift 2 ;;
      -S|--extra-storage)  extra_storages+=("$2"); shift 2 ;;
      --)                  shift; break ;;
      -*)                  echo "Unknown option: $1" >&2; return 2 ;;
      *)                   echo "Unexpected positional arg: $1" >&2; return 2 ;;
    esac
  done
  if [[ -z "$project_name" || -z "$num_gpus" ]]; then
    echo "Usage: create_int_job_gpu --project <PROJECT> --ngpus <N> [--queue Q] [--walltime HH:MM:SS] [--cpu-per-gpu N] [--mem-per-gpu-gb M] [--mem-gb T] [--extra-storage path]..."
    return 2
  fi
  if ! [[ "$num_gpus" =~ ^[0-9]+$ ]]; then echo "Error: --ngpus must be integer" >&2; return 2; fi
  if [[ -n "$cpu_per_gpu" && ! "$cpu_per_gpu" =~ ^[0-9]+$ ]]; then echo "Error: --cpu-per-gpu must be integer" >&2; return 2; fi
  if [[ -n "$mem_per_gpu_gb" && ! "$mem_per_gpu_gb" =~ ^[0-9]+$ ]]; then echo "Error: --mem-per-gpu-gb must be integer" >&2; return 2; fi
  if [[ -n "$total_mem_gb" && ! "$total_mem_gb" =~ ^[0-9]+$ ]]; then echo "Error: --mem-gb must be integer" >&2; return 2; fi
  if [[ -z "$cpu_per_gpu" && "$queue_name" == "gpursaa" ]]; then
    cpu_per_gpu=14
  fi
  if [[ -z "$cpu_per_gpu" ]]; then
    echo "Error: --cpu-per-gpu required unless using a queue with known ratio (e.g. gpursaa)" >&2
    return 2
  fi
  local num_cpus=$(( num_gpus * cpu_per_gpu ))
  if [[ -z "$total_mem_gb" && -n "$mem_per_gpu_gb" ]]; then
    total_mem_gb=$(( num_gpus * mem_per_gpu_gb ))
  fi
  local storage_str="scratch/${project_name}+gdata/${project_name}"
  for storage_path in "${extra_storages[@]}"; do
    if [[ "$storage_path" =~ ^(scratch|gdata)/[^/]+$ ]]; then
      storage_str+="+${storage_path}"
    else
      echo "Warning: ignoring invalid --extra-storage '${storage_path}' (expected scratch/PROJ or gdata/PROJ)" >&2
    fi
  done
  local resource_list="walltime=${walltime_hms},ngpus=${num_gpus},ncpus=${num_cpus},storage=${storage_str}"
  if [[ -n "$total_mem_gb" ]]; then resource_list+=",mem=${total_mem_gb}GB"; fi
  echo "Requesting:"
  echo "> project=${project_name}"
  echo "> queue=${queue_name}"
  echo "> ngpus=${num_gpus}"
  echo "> ncpus=${num_cpus} cpu_per_gpu=${cpu_per_gpu}${total_mem_gb:+ mem=${total_mem_gb}GB}"
  echo "> walltime=${walltime_hms}"
  echo "> storage=${storage_str}"
  qsub -I -P "${project_name}" -q "${queue_name}" -l wd -l "${resource_list}"
}
function create_int_job_1gpu_rsaa() { create_int_job_gpu --project dg97 --ngpus 1 --queue gpursaa --extra-storage scratch/jh2 --extra-storage gdata/jh2 "$@"; }
function create_int_job_4gpu_rsaa() { create_int_job_gpu --project dg97 --ngpus 4 --queue gpursaa --extra-storage scratch/jh2 --extra-storage gdata/jh2 "$@"; }

## check project quotas
function get_group_info() {
  local group_to_check="$1"
  nci-files-report -f scratch --project "$group_to_check"
  echo -e "\n"
  nci-files-report -f gdata --project "$group_to_check"
  echo -e "\n"
  nci_account -v -P "$group_to_check"
}
alias get_group_info_jh2="get_group_info jh2"
alias get_group_info_ek9="get_group_info ek9"
alias get_group_info_mk27="get_group_info mk27"

## queue inspection
qs() { qstat | grep -e "$USER"; }      # quick job listing
qa() { nqstat_anu; }                   # ANU NCI job list
qn() { qstat -f | grep "Job_Name"; }   # job names
qi() { qstat -f | grep "Job Id"; }     # job IDs
get_num_jobs() { qs | wc -l; }         # job count
get_myps() { ps -elf | grep "$USER"; } # find your running processes

## home
export DHOME=/home/586/$USER
alias dhome="cd $DHOME"
## bin
export DBIN=$HOME/bin
alias dbin="cd $DBIN"
## scratch
export DSCREK9=/scratch/ek9/$USER
export DSCRJH2=/scratch/jh2/$USER
alias dscrek9="cd $DSCREK9"
alias dscrjh2="cd $DSCRJH2"
## gdata
export DGDEK9=/g/data1b/ek9/$USER
export DGDJH2=/g/data1b/jh2/$USER
alias dgdek9="cd $DGDEK9"
alias dgdjh2="cd $DGDJH2"
## quokka
export DQUOKKA=$DGDJH2/quokka
alias dquokka="cd $DQUOKKA"
## new analysis codes
export DCODES=$HOME/analysis
alias dcodes="cd $DCODES"
## old analysis codes
export DMHD=$HOME/MHDCodes
alias dmhd="cd $DMHD"
## flash
export DFLASH=$DGDJH2/flash4
export DFFORCE=$DFLASH/source/physics/sourceTerms/Stir/StirFromFileMain/turbulence_generator
export DFSTIR=$DFLASH/source/Simulation/SimulationMain/StirFromFile
alias dflash="cd $DFLASH"
alias dforce="cd $DFFORCE"
alias dstir="cd $DFSTIR"

## .