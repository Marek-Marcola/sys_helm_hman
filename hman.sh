#!/bin/bash
#
# Helm chart management tools.

VERSION_BIN="261217"

SN="${0##*/}"
ID="[${SN%.sh}]"

SDIR="/dep/c"
DDIR="/var/backup/hman"

ARCHIVE=0
ARCHIVE_DIR="/tmp"
INSTALL_RSYNC=0
INSTALL_RSYNC_HL="$(hostname -s)"
INSTALL_ANPB=0
INSTALL_ANPB_HP="hman"
VERSION=0
STAGE_LIST=0
BACKUP=0
BACKUP_LIST=0
LINK=0
LINK_CHECK=0
EXEC=0
EVAL=0
ELIST=0
ESHOW=0
ESHOW_RE=""
EEDIT=0
EEDIT_TEMPLATE=0
RLIST=0
RUPDATE=0
RSEARCH=0
CSHOW=0
ADIFF=0
AINIT=0
AINSTALL=0
AUNINSTALL=0
ALIST=0
AHISTORY=0
AMANIFEST=0
ACHART=0
ACHART_RE=""
ALOG=0
RRESTART=0
RHISTORY=0
RSTATUS=0
RSCALE=""
SLIST=0
SLOAD=0
ARCH=0
HELP=0
QUIET=0

ARGC=$#
declare -a ARGS1
declare -a OPTS2
ARGS2=""

s=0

: ${A:=${SN%.sh}}
: ${APN:=$(echo $A|cut -d- -f2)}
: ${API:=$(echo $A|cut -d- -f3-)}
: ${EDIR:="/usr/local/etc/hman.d"}
: ${LDIR:="/usr/local/bin/alias-hman"}
: ${COMM:=$(readlink -f ${BASH_SOURCE})}

if [[ $COMM == *hman-exec.sh ]]; then
  set - -- $*
  QUIET=1
fi

while [ $# -gt 0 ]; do
  case $1 in
    --ver*|-ver*)
      VERSION=1
      shift
      ;;
    --arch*|-arch*)
      ARCHIVE=1
      [[ -n "$2" && ${2:0:1} != "-" ]] && ARCHIVE_DIR="$2" && shift
      shift
      ;;
    --inst*|-inst*)
      INSTALL_RSYNC=1
      [[ -n "$2" && ${2:0:1} != "-" ]] && INSTALL_RSYNC_HL="$2" && shift
      shift
      ;;
    --anpb|-anpb)
      INSTALL_ANPB=1
      [[ -n "$2" && ${2:0:1} != "-" ]] && INSTALL_ANPB_HP="$2" && shift
      shift
      ;;
    --stage|-stage)
      STAGE_LIST=1
      shift
      ;;
    -B)
      BACKUP=1
      BACKUP_LIST=1
      shift
      ;;
    -Bl)
      BACKUP_LIST=1
      shift
      ;;
    -A)
      A="$2"
      APN=$(echo $A|cut -d- -f2)
      API=$(echo $A|cut -d- -f3-)
      shift; shift
      ;;
    -V)
      V="$2"
      shift; shift
      ;;
    -C)
      C="$2"
      shift; shift
      ;;
    -N)
      N="$2"
      shift; shift
      ;;
    -T)
      T="$2"
      shift; shift
      ;;
    -Ed)
      EDIR="$2"
      shift; shift
      ;;
    -Ld)
      LDIR="$2"
      shift; shift
      ;;
    -L)
      LINK=1
      shift
      ;;
    -Lc)
      LINK_CHECK=1
      QUIET=1
      shift
      ;;
    -x)
      EVAL=1
      shift
      ;;
    -e)
      EXEC=1
      QUIET=1
      shift
      ARGS2=$*
      break
      ;;
    -l)
      ELIST=1
      shift
      ;;
    -s*)
      [[ "$1" != "-s" ]] && ESHOW_RE=${1:2}
      ESHOW=1
      QUIET=1
      shift
      ;;
    -E)
      EEDIT=1
      shift
      ;;
    -Et)
      EEDIT_TEMPLATE=1
      shift
      ;;
    -rl)
      RLIST=1
      shift
      ;;
    -ru)
      RUPDATE=1
      shift
      ;;
    -r)
      RSEARCH=1
      shift
      ;;
    -c)
      CSHOW=1
      shift
      ;;
    -cr)
      CSHOW=2
      shift
      ;;
    -cv)
      CSHOW=3
      shift
      ;;
    -D)
      ADIFF=1
      shift
      ;;
    --init|-init)
      AINIT=1
      shift
      ;;
    -iu)
      AINSTALL=1
      shift
      ;;
    -u)
      AUNINSTALL=1
      shift
      ;;
    -a)
      ALIST=1
      QUIET=1
      shift
      ;;
    -ah)
      AHISTORY=1
      shift
      ;;
    -am)
      AMANIFEST=1
      shift
      ;;
    -ac)
      ACHART=1
      shift
      ;;
    -al)
      ALOG=1
      shift
      ;;
    -RR)
      RRESTART=1
      RSTATUS=1
      shift
      ;;
    -RH)
      RHISTORY=1
      shift
      ;;
    -RS)
      RSTATUS=1
      shift
      ;;
    -ls)
      QUIET=1
      SLIST=1
      shift
      ;;
    -la)
      QUIET=1
      SLOAD=1
      ARCH=1
      shift
      ;;
    -R[[:digit:]]*)
      RSCALE=${1:2}
      shift
      ;;
    -h|-help|--help)
      HELP=1
      shift
      ;;
    -q)
      QUIET=1
      shift
      ;;
    --)
      shift
      ARGS2=$*
      break
      ;;
    *)
      OPTS2+=("$1")
      shift
      ;;
  esac
done

if [[ $ARGC -eq 0 && "$A" = "hman" ]]; then
  ACHART=1
  QUIET=1
elif [[ $ARGC -eq 0 && $COMM != *hman-exec.sh ]]; then
  AHISTORY=1
elif [[ $ARGC -eq 1 && "${OPTS2[0]}" != "" ]]; then
  ACHART=1
  ACHART_RE=${OPTS2[0]}
  QUIET=1
fi

#
# stage: HELP
#
if [ $HELP -eq 1 ]; then
  echo "Helm chart management tools."
  echo ""
  echo "$SN -ver                      # version"
  echo "$SN -arch [dir]               # archive"
  echo "$SN -inst [host_list]    [-x] # install with rsync"
  echo "$SN -anpb [host_pattern] [-x] # install with ansible"
  echo "$SN -stage                    # stage list"
  echo ""
  echo "$SN -B                        # backup"
  echo "$SN -Bl                       # backup list"
  echo ""
  echo "$SN -L [-x]                   # link show,run"
  echo ""
  echo "$SN -e [args2]                # exec"
  echo "$SN -rl                       # repo list"
  echo "$SN -ru [repo]                # repo update"
  echo "$SN -r [keyword]              # repo search"
  echo "$SN -c                        # chart info"
  echo "$SN -cr                       # chart readme"
  echo "$SN -cv                       # chart values"
  echo "$SN -D                        # app diff yaml"
  echo ""
  echo "$SN -init [-x]                # app init show/run"
  echo "$SN -iu   [-x]                # app install/update"
  echo "$SN -u    [-x]                # app uninstall"
  echo "$SN -a                        # app list"
  echo "$SN -ah                       # app history"
  echo "$SN -am                       # app manifest"
  echo "$SN -ac                       # app chart"
  echo "$SN -al                       # app log"
  echo ""
  echo "$SN -RR                       # res rollout restart"
  echo "$SN -RH                       # res rollout history"
  echo "$SN -RS                       # res rollout status"
  echo "$SN -Rn                       # res scale replicas to n"
  echo ""
  echo "$SN -ls                       # spooler list"
  echo "$SN -la                       # spooler load,archive"
  echo ""
  echo "$SN -l                        # env list"
  echo "$SN -s[re]                    # env show"
  echo "$SN -E                        # env edit"
  echo "$SN -Et                       # env edit with template"
  echo ""
  echo "$SN [re]                      # app chart"
  echo ""
  echo "opts:"
  echo "  -A  release name"
  echo "  -V  chart version"
  echo "  -C  chart name"
  echo "  -N  namespace"
  echo "  -T  type"
  echo "  -Ed env   dir (edir: $EDIR)"
  echo "  -Ld link  dir (ldir: $LDIR)"
  echo "  -Sd spool dir (sdir: $SDIR)"
  echo ""
  echo "env files: /usr/local/etc/hman.env $EDIR/\$A \$HOME/.hman.env .hman.env \$HMANENV"
  echo ""
  echo "env variables used in env file:"
  echo "  \$V   - chart version"
  echo "  \$C   - chart name"
  echo "  \$N   - namespace"
  echo "  \$T   - type"
  echo ""
  echo "env variables available in env file:"
  echo "  \$A   - release name"
  echo "  \$APN - app name"
  echo "  \$API - app id"
  echo ""
  echo "notes:"
  echo "  hm -L -x            # link"
  echo "  ap-apn-api -init -x # init"
  echo ""
  echo "  ap-apn-api -ru -r   # repo update/show"
  echo "  ap-apn-api -E       # env edit"
  echo "  ap-apn-api -D       # app diff"
  echo "  ap-apn-api -iu -x   # install/update"
  echo "  ap-apn-api -u -x    # uninstall"
  exit 0
fi

#
# stage: CONFIG
#
for f in /usr/local/etc/hman.env $EDIR/$A $HOME/.hman.env .hman.env $CMANENV; do
  if [ -e $f ]; then
    [[ "$EFILE" != "" ]] && EFILE="$EFILE $f" || EFILE="$f"
    . $f
  fi
done

if [ "$T" = "" ]; then
  T=deployment
fi

if [ "$ETEMPLATE" = "" ]; then
ETEMPLATE=': ${V:=0}
: ${C:=scm/chart}
OPTS=(
)'
fi

#
# stage: VERSION
#
if [ $VERSION -eq 1 ]; then
  echo "${0##*/}  $VERSION_BIN"
  if [ $(type -t helm) ]; then
    echo
    set -ex
    helm version --short
    { set +ex; } 2>/dev/null
    echo
    set -ex
    helm plugin list
    { set +ex; } 2>/dev/null
  fi
  exit 0
fi

#
# stage: ARCHIVE
#
if [ $ARCHIVE -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: ARCHIVE (DIR=$ARCHIVE_DIR)"

  if [ ! -d "$ARCHIVE_DIR" ]; then
    echo "$ID: E: arch dir not found: $ARCHIVE_DIR"
    exit 1
  fi

  if [ ! -f hman.sh ]; then
    echo "$ID: E: no files to archive"
    exit 1
  fi

  D=hman-$(date "+%y%m%d%H%M")
  F=$ARCHIVE_DIR/$D.tar

  set -x
  tar cf $F --transform "s|^|$D/|" LICENSE README* *.sh
  gzip -f $F
  ls -ogh --time-style=long $F.gz
  { set +x; } 2>/dev/null

  exit 0
fi

#
# stage: INSTALL-RSYNC
#
if [ $INSTALL_RSYNC -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: INSTALL-RSYNC (EVAL=$EVAL HL=$INSTALL_RSYNC_HL)"

  [[ $EVAL -ne 1 ]] && EVAL_OPT="-n" || EVAL_OPT=""

  if [ -f hman.sh ]; then
    for d in /usr/local/bin /pub/pkb/pb/playbooks/999222-hman/files; do
      if [ -d $d ]; then
        set -ex
        rsync -ai $EVAL_OPT hman.sh $d/hman.sh
        rsync -ai $EVAL_OPT hman.sh $d/hman-exec.sh
        { set +ex; } 2>/dev/null
      fi
    done
  elif [ /pub/pkb/pb/playbooks/999222-hman/files/hman.sh ]; then
    for h in $(echo $INSTALL_RSYNC_HL|sed 's/,/ /g'); do
      set -ex
      rsync -ai $EVAL_OPT /pub/pkb/pb/playbooks/999222-hman/files/hman.sh $h:/usr/local/bin/hman.sh
      rsync -ai $EVAL_OPT /pub/pkb/pb/playbooks/999222-hman/files/hman.sh $h:/usr/local/bin/hman-exec.sh
      { set +ex; } 2>/dev/null
    done
  fi

  if [ -f zlocal-hman.sh ]; then
    for d in /etc/profile.d/ /pub/pkb/pb/playbooks/999222-hman/files/; do
      if [ -d $d ]; then
        set -ex
        rsync -ai $EVAL_OPT zlocal-hman.sh $d
        { set +ex; } 2>/dev/null
      fi
    done
  elif [ -f /pub/pkb/pb/playbooks/999222-hman/files/zlocal-hman.sh ]; then
    for h in $(echo $INSTALL_RSYNC_HL|sed 's/,/ /g'); do
      set -ex
      rsync -ai $EVAL_OPT /pub/pkb/pb/playbooks/999222-hman/files/zlocal-hman.sh $h:/etc/profile.d/zlocal-hman.sh
      { set +ex; } 2>/dev/null
    done
  fi

  exit 0
fi

#
# stage: INSTALL-ANPB
#
if [ $INSTALL_ANPB -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: INSTALL-ANPB (EVAL=$EVAL HP=$INSTALL_ANPB_HP)"

  if [ ! $(type -t anpb) ]; then
    echo "$ID: E: command not found: anpb"
    exit 1
  fi

  [[ $EVAL -ne 1 ]] && EVAL_OPT="--check --diff" || EVAL_OPT=""

  set -ex
  anpb hman_install.yml -e h=$INSTALL_ANPB_HP $EVAL_OPT
  { set +ex; } 2>/dev/null

  exit 0
fi

#
# stage: STAGE-LIST
#
if [ $STAGE_LIST -eq 1 ]; then
  cat $COMM | grep '^#' | grep 'stage:'
  exit 0
fi

#
# stage: INFO
#
if [ $QUIET -eq 0 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: INFO"

  [[ -n $INFO ]] && echo "info   = ${INFO}"
  echo "cwd    = $(pwd -P)"
  echo "efile  = ${EFILE:-[none]}"
  echo "App    = ${A:-[none]}"
  echo "APN    = ${APN:-[none]}"
  echo "API    = ${API:-[none]}"
  echo "Ver    = ${V:-[none]}"
  echo "Chart  = ${C:-[none]}"
  echo "Nspace = ${N:-[none]}"
  echo "Type   = ${T:-[none]}"
  echo "wdir   = ${WDIR:-[none]}"
  echo "edir   = ${EDIR:-[none]}"
  echo "ldir   = ${LDIR:-[none]}"
  echo "comm   = ${COMM:-[none]}"

  if [ "$OPTS" != "" ]; then
    echo "opts   = $(echo ${OPTS[@]}|sed 's/--/\n--/g'|grep -v '^$'|sed '2,$s/^--/         --/')"
  else
    echo "opts   = [none]"
  fi
  if [ "$OPTS2" != "" ]; then
    echo "opts2  = ${OPTS2[@]}"
  else
    echo "opts2  = [none]"
  fi

  echo "args   = ${ARGS:-[none]}"
  echo "args2  = ${ARGS2:-[none]}"

  if [ "$INIT" != "" ]; then
    echo -n "init   = "
    for s in "${INIT[@]}"; do
      echo "$s"
    done | sed '2,$s/^/         /'
  else
    echo "init   = [none]"
  fi

  if [ "$DOCS" != "" ]; then
    echo -n "docs   = "
    for s in "${DOCS[@]}"; do
      echo "$s"
    done | sed '2,$s/^/         /'
  fi
fi

#
# stage: LINK
#
if [ $LINK -ne 0 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: LINK (EVAL=$EVAL)"

  if [ ! -d $EDIR ]; then
    echo "$ID: E: directory not found: $EDIR"
    exit 1
  fi
  if [ ! -d $LDIR ]; then
    echo "$ID: E: directory not found: $LDIR"
    exit 1
  fi

  ls $EDIR/ | \
  while read E; do
    if grep -q EXEC=1 $EDIR/$E; then
      LSRC=${COMM%.sh}-exec.sh
    else
      LSRC=${COMM}
    fi
    if [ ! -f $LDIR/$E ]; then
      if [ $EVAL -ne 0 ]; then
        set -ex
        ln -svr $LSRC $LDIR/$E
        { set +ex; } 2>/dev/null
      else
        echo "ln -svr $LSRC $LDIR/$E"
      fi
    else
      echo "# ln -svr $LSRC $LDIR/$E"
    fi
  done
fi

#
# stage: LINK-CHECK
#
if [ $LINK_CHECK -ne 0 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: LINK-CHECK"

  if [ ! -d $EDIR ]; then
    echo "$ID: E: directory not found: $EDIR"
    exit 1
  fi
  if [ ! -d $LDIR ]; then
    echo "$ID: E: directory not found: $LDIR"
    exit 1
  fi

  ls $LDIR/ | \
  while read L; do
    if [ ! -f $EDIR/$L ]; then
      echo " - $LDIR/$L"
    fi
  done
fi

#
# stage: EXEC
#
if [ $EXEC -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: EXEC"

  if [ "$WDIR" != "" ]; then
    set -ex
    cd $WDIR
    { set +ex; } 2>/dev/null
  fi

  NS_POD=$(
    kubectl get pod -A -o=jsonpath='{range .items[*]}{"\n"}{.metadata.namespace}{" "}{.metadata.name}' |\
    grep $A |\
    awk '{if(val==$1){gsub("^"val,"");printf $0}else{if(NR>1)print "";val=$1;printf $0}}END{print ""}' |\
    grep -v ^$ |\
    head -1 |\
    cut -f1,2 -d" "
  )

  if [ -z "$ARGS2" ]; then
    cmd="bash -l"
  else
    cmd=$ARGS2
  fi

  set -ex
  kubectl exec -n $NS_POD -ti -- $cmd
  { set +ex; } 2>/dev/null
fi

#
# stage: ENV-LIST
#
if [ $ELIST -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: ENV-LIST"

  if [ ! -d $EDIR ]; then
    echo "$ID: E: directory not found: $EDIR"
  else
    set -ex
    ls -log $EDIR/
    { set +ex; } 2>/dev/null
  fi
fi

#
# stage: ENV-SHOW
#
if [ $ESHOW -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: ENV-SHOW (re: *$ESHOW_RE*)"

  if [ "$A" != "hman" -a  "$ESHOW_RE" = "" ]; then
    if [ ! -f $EDIR/$A ]; then
      echo "$ID: E: file not found: $EDIR/$A"
    else
      set -ex
      cat $EDIR/$A
      { set +ex; } 2>/dev/null
    fi
  else
    for f in $EDIR/*$ESHOW_RE*; do
      if [ -f $f ]; then
        set -ex
        cat $f  2>&1
        { set +ex; } 2>/dev/null
        echo
      fi
    done
  fi
fi

#
# stage: ENV-EDIT
#
if [ $EEDIT -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: ENV-EDIT"

  if [ ! -d $EDIR ]; then
    echo "$ID: E: directory not found: $EDIR"
  else
    set -ex
    vi $EDIR/$A
    { set +ex; } 2>/dev/null
  fi
fi

#
# stage: ENV-EDIT-TEMPLATE
#
if [ $EEDIT_TEMPLATE -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: ENV-EDIT-TEMPLATE"

  if [ ! -d $EDIR ]; then
    echo "$ID: E: directory not found: $EDIR"
  else
    if [ ! -f $EDIR/$A ]; then
      echo "$ID: I: create file: $EDIR/$A"
      echo "$ETEMPLATE" > $EDIR/$A
    else
      echo "$ID: I: file exists: $EDIR/$A"
    fi
    set -ex
    vi $EDIR/$A
    { set +ex; } 2>/dev/null
  fi
fi

#
# stage: REPO-LIST
#
if [ $RLIST -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: REPO-LIST"

  set -ex
  helm repo list
  { set +ex; } 2>/dev/null
fi

#
# stage: REPO-UPDATE
#
if [ $RUPDATE -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: REPO-UPDATE"

  if [ "$OPTS2" != "" ]; then
    O="$OPTS2"
  else
    if [ "$A" != "hman" ]; then
      O="$(echo $C|awk -F/ '{print $1}')"
    else
      O=""
    fi
  fi

  set -ex
  helm repo update $O
  { set +ex; } 2>/dev/null
fi

#
# stage: REPO-SEARCH
#
if [ $RSEARCH -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: REPO-SEARCH"

  if [ "$OPTS2" != "" ]; then
    O="$OPTS2 -l"
  else
    if [ "$A" != "hman" ]; then
      O="$C -l"
    else
      O=""
    fi
  fi

  set -ex
  helm search repo $O
  { set +ex; } 2>/dev/null
fi

#
# stage: CHART-SHOW
#
if [ $CSHOW -ne 0 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: CHART-SHOW"

  if [ $CSHOW -eq 1 ]; then
    set -ex
    helm show chart $C
    { set +ex; } 2>/dev/null
  elif [ $CSHOW -eq 2 ]; then
    set -ex
    helm show readme $C
    { set +ex; } 2>/dev/null
  elif [ $CSHOW -eq 3 ]; then
    set -ex
    helm show values $C
    { set +ex; } 2>/dev/null
  fi
fi

#
# stage: APP-DIFF
#
if [ $ADIFF -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: APP-DIFF"

  set -ex
  helm diff upgrade $A $C --version=$V -n $N --install --debug "${OPTS[@]}" "${OPTS2[@]}"
  { set +ex; } 2>/dev/null
fi

#
# stage: APP-INIT
#
if [ $AINIT -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: APP-INIT (EVAL=$EVAL)"

  for cmd in "${INIT[@]}"; do
    if [ $EVAL -eq 0 ]; then
      echo $cmd
    else
      set -ex
      eval $cmd
      { set +ex; } 2>/dev/null
    fi
  done
fi

#
# stage: APP-INSTALL-UPDATE
#
if [ $AINSTALL -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: APP-INSTALL-UPDATE"

  if [ $EVAL -eq 0 ]; then
    O="-i --create-namespace --wait --debug --dry-run"
  else
    O="-i --create-namespace --wait --debug"
  fi

  set -ex
  helm upgrade $A $C --version=$V -n $N $O "${OPTS[@]}" "${OPTS2[@]}"
  { set +ex; } 2>/dev/null
fi

#
# stage: APP-UNINSTALL
#
if [ $AUNINSTALL -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: APP-UNINSTALL"

  if [ $EVAL -eq 0 ]; then
    O="--wait --debug --dry-run"
  else
    O="--wait --debug"
  fi

  set -ex
  helm uninstall $A -n $N $O
  { set +ex; } 2>/dev/null
fi

#
# stage: APP-LIST
#
if [ $ALIST -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: APP-LIST"

  set -ex
  helm list -A
  { set +ex; } 2>/dev/null
fi

#
# stage: APP-HISTORY
#
if [ $AHISTORY -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: APP-HISTORY"

  set -ex
  helm history $A -n $N
  { set +ex; } 2>/dev/null
fi

#
# stage: APP-MANIFEST
#
if [ $AMANIFEST -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: APP-MANIFEST"

  set -ex
  helm get manifest $A -n $N
  { set +ex; } 2>/dev/null
fi

#
# stage: APP-CHART
#
if [ $ACHART -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: APP-CHART (re: *$ACHART_RE*)"

  (
  echo App Nspace Chart Ver
  for f in $EDIR/*$ACHART_RE*; do
    (
    if [ -f $f ]; then
      unset N
      unset C
      unset V
      . $f
      [[ "$N" = "" ]] && N="-"
      [[ "$C" = "" ]] && C="-"
      [[ "$V" = "" ]] && V="-"
      echo $(basename $f) $N $C $V
    fi
    )
  done
  ) 2>/dev/null | column -t
fi

#
# stage: APP-LOG
#
if [ $ALOG -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: APP-LOG"

  set -ex
  kubectl logs -l app.kubernetes.io/instance=$A --all-containers=true -n $N -f --tail=-1
  { set +ex; } 2>/dev/null
fi

#
# stage: RES-ROLLOUT-RESTART
#
if [ $RRESTART -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: RES-ROLLOUT-RESTART"

  set -ex
  kubectl rollout restart $T/$A -n $N
  { set +ex; } 2>/dev/null
fi

#
# stage: RES-ROLLOUT-HISTORY
#
if [ $RHISTORY -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: RES-ROLLOUT-HISTORY"

  set -ex
  kubectl rollout history $T/$A -n $N
  { set +ex; } 2>/dev/null
fi

#
# stage: RES-ROLLOUT-STATUS
#
if [ $RSTATUS -eq 1 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: RES-ROLLOUT-STATUS"

  set -ex
  kubectl rollout status $T/$A -n $N
  { set +ex; } 2>/dev/null
fi

#
# stage: RES-SCALE
#
if [ "$RSCALE" != "" ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: RES-SCALE"

  set -ex
  kubectl scale --replicas=$RSCALE $T/$A -n $N
  { set +ex; } 2>/dev/null
fi

#
# stage: SPOOLER-LIST
#
if [ $SLIST -ne 0 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: SPOOLER-LIST"

  if [ ! -d "$SDIR" ]; then
    echo "$ID: E: no spooler dir: $SDIR"
    exit 1
  fi

  set -ex
  cd $SDIR
  tree --noreport -F -h -C -L 1 -f $SDIR
  { set +ex; } 2>/dev/null
fi

#
# stage: SPOOLER-LOAD
#
if [ $SLOAD -ne 0 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: SPOOLER-LOAD"

  if [ ! -f "$SDIR" -a ! -d "$SDIR" ]; then
    echo "$ID: E: access: $SDIR"
    exit 1
  fi

  if [ -z "$CM_HOST" ]; then
    echo "$ID: E: require: CM_HOST"
    exit 1
  fi

  set -ex
  cd $SDIR
  tree --noreport -F -h -C -L 1 -f $SDIR
  { set +ex; } 2>/dev/null
  echo

  ls *.tgz 2>/dev/null | sort | \
  while read C; do
    for r in $CM_HOST; do
      set -ex
      curl -sk --netrc-file $CM_AUTH --data-binary "@$C" $r/api/charts?force | jq
      { set +ex; } 2>/dev/null
    done
    if [ $ARCH -ne 0 ]; then
      if [ -d archive ]; then
        echo
        set -ex
        mv -fv $C archive/
        { set +ex; } 2>/dev/null
      fi
    fi
  done
fi

#
# stage: BACKUP
#
if [ $BACKUP -ne 0 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: BACKUP"

  if [ ! -d $DDIR ]; then
    set -x
    mkdir -pv $DDIR
    { set +x; } 2>/dev/null
  fi

  F=$DDIR/hman-$(hostname -s)-$(date "+%y%m%d%H%M").tar

  set -x
  cd /usr/local
  tar cf $F etc/hman* bin/hman*
  gzip -f $F
  { set +x; } 2>/dev/null
fi

#
# stage: BACKUP-LIST
#
if [ $BACKUP_LIST -ne 0 ]; then
  (( s != 0 )) && echo; (( ++s ))
  echo "$ID: stage: BACKUP-LIST"

  set -x
  tree --noreport -F -h -C -L 1 $DDIR
  { set +x; } 2>/dev/null
fi
