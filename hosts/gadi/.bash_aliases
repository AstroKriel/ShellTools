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
function create_int_job_cpu() {
  local project="$1"
  local ncpus="$2"
  local queue="${3:-express}"
  local walltime="${4:-05:00:00}"
  if [[ -z "$project" || -z "$ncpus" ]]; then
    echo "Usage: create_int_job_cpu <project> <ncpus> [queue] [walltime]"
    return 2
  fi
  echo "Requesting: project=${project} queue=${queue} ncpus=${ncpus} walltime=${walltime}"
  qsub -I -P "${project}" -q "${queue}" -l wd -l walltime="${walltime}",ncpus="${ncpus}"
}
alias create_int_job_48cpus_jh2="create_int_job_cpu jh2 48"
alias create_int_job_8cpus_jh2="create_int_job_cpu jh2 8"
alias create_int_job_8cpus_mk27="create_int_job_cpu mk27 8 rsaa"
alias create_int_job_48cpus_mk27="create_int_job_cpu mk27 48 rsaa"

## create interactive GPU jobs
function create_int_job_gpu() {
  local project="$1"
  local ngpus="$2"
  local queue="${3:-gpursaa}"
  local walltime="${4:-05:00:00}"
  local cpu_per_gpu="${5:-}"
  if [[ -z "$cpu_per_gpu" && "$queue" == "gpursaa" ]]; then
    ## if not provided and a queue default is available
    cpu_per_gpu=14
  fi
  if [[ -z "$project" || -z "$ngpus" ]]; then
    echo "Usage: create_int_job_gpu <project> <ngpus> [queue] [walltime] [cpu_per_gpu]"
    return 2
  fi
  if [[ -z "$cpu_per_gpu" ]]; then
    echo "Error: cpu_per_gpu was not provided and no default is known for queue '$queue'."
    echo "Either pass [cpu_per_gpu] explicitly or use a queue with a known CPU:GPU ratio (e.g., gpursaa)."
    return 2
  fi
  local ncpus=$(( ngpus * cpu_per_gpu ))
  echo "Requesting: project=${project} queue=${queue} ngpus=${ngpus} ncpus=${ncpus} walltime=${walltime} (cpu_per_gpu=${cpu_per_gpu})"
  qsub -I -P "${project}" -q "${queue}" -l wd -l walltime="${walltime}",ngpus="${ngpus}",ncpus="${ncpus}"
}
alias create_int_job_1gpu_dg97="create_int_job_gpu dg97 1 gpursaa"
alias create_int_job_4gpu_dg97="create_int_job_gpu dg97 4 gpursaa"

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