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

## create interactive jobs
function createIntJob() {
  local group_name="$1"
  local num_cpus="$2"
  local queue_name="${3:-express}"
  local mem=$((4 * $2))
  qsub -I -P "$group_name" -l wd -q "$queue_name" -l walltime=05:00:00,ncpus="$num_cpus",mem="${mem}GB"
}
alias create_int_job_48cpus_jh2="createIntJob jh2 48"
alias create_int_job_8cpus_jh2="createIntJob jh2 8"
alias create_int_job_8cpus_mk27="createIntJob mk27 8 rsaa"
alias create_int_job_48cpus_mk27="createIntJob mk27 48 rsaa"

## check project quotas
function getGroupInfo() {
  local group_to_check="$1"
  nci-files-report -f scratch --project "$group_to_check"
  echo -e "\n"
  nci-files-report -f gdata --project "$group_to_check"
  echo -e "\n"
  nci_account -v -P "$group_to_check"
}
alias get_group_info_jh2="getGroupInfo jh2"
alias get_group_info_ek9="getGroupInfo ek9"
alias get_group_info_mk27="getGroupInfo mk27"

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