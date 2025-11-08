#!/usr/bin/env bash
set -euo pipefail
# ----------- functions -----------
function print_usage()
{
  echo "Usage: $0 -h <avocent_kvm_host> -i <avocent_kvm_port_index> -u <LOGIN> -p <PASSWORD>"
  echo "Example: $0 -h kvm-dsr2030.local -i 3 -u Admin -p admin"
}

function get_user_id()
{
  local login_url="https://${avocent_kvm_host}/cgi-bin/kvm.cgi?&file=login"
  local response user_id

  response=$(curl -Ss "$login_url" \
    -H 'Content-Type: application/x-www-form-urlencoded' \
    --data-raw "action=SAVE&saveParms=login&filename=login&loginUsername=${avocent_kvm_user}&loginPassword=${avocent_kvm_password}" \
    --insecure 2>/dev/null)

  user_id=$(echo "$response" | grep -oP 'userid=\K[0-9]+')
  echo "$user_id"
}

function download_jnlp_file()
{
  local avocent_kvm_session_user_id
  avocent_kvm_session_user_id=$(get_user_id)

  local jnlp_url="https://${avocent_kvm_host}/cgi-bin/kvm.cgi?&file=jnlp&userID=${avocent_kvm_session_user_id}&index=${avocent_kvm_port_index}"

  echo "[OK] UserID received: $avocent_kvm_session_user_id"

  echo "[INFO] Downloading JNLP file."
  if ! wget --user="$avocent_kvm_user" --password="$avocent_kvm_password" \
      --secure-protocol=TLSv1 --no-check-certificate \
      -qO "$jnlp_file" "$jnlp_url"
  then
    echo "[ERROR] Failed to download JNLP"
    exit 4
  fi

  if ! grep -q "<jnlp" "$jnlp_file"
  then
    echo "[ERROR] File does not look like JNLP"
    exit 5
  fi
  echo "[OK] JNLP file saved: $jnlp_file"
}

function run_container()
{
  local container_name="avocent-jnlp-${avocent_kvm_host//[^a-zA-Z0-9]/_}-${avocent_kvm_port_index}"
  local container_storage_root="${storage_root}/${container_name}"
  mkdir -p "${container_storage_root}"

  xhost +SI:localuser:$(whoami) >/dev/null 2>&1 || true

  user_id=$(id -u)
  group_id=$(id -g)

  docker build \
    --build-arg USER_ID=$user_id \
    --build-arg GROUP_ID=$group_id \
    -t "$container_name" .

  docker run -it --rm \
    --name "$container_name" \
    -e DISPLAY="$DISPLAY" \
    -v /tmp/.X11-unix:/tmp/.X11-unix \
    -v "${container_storage_root}:/home/worker/.java" \
    -v "${jnlp_file}:/home/worker/app.jnlp:ro" \
    "$container_name" /home/worker/app.jnlp
}
# ----------- functions -----------
# ----------- options -----------
if [ "$#" -eq 0 ]
then
  print_usage
  exit 1
fi

avocent_kvm_host=""
avocent_kvm_port_index=""
avocent_kvm_user=""
avocent_kvm_password=""
while getopts ":h:i:u:p:" opt
do
  case "$opt" in
    h) avocent_kvm_host="$OPTARG" ;;
    i) avocent_kvm_port_index="$OPTARG" ;;
    u) avocent_kvm_user="$OPTARG" ;;
    p) avocent_kvm_password="$OPTARG" ;;
    :) echo "[ERROR] Option -$OPTARG requires an argument."
       print_usage
       exit 1
       ;;
   \?) echo "[ERROR] Unknown option -$OPTARG"
       print_usage
       exit 1
       ;;
  esac
done

if [[ -z "$avocent_kvm_host" || -z "$avocent_kvm_port_index" || -z "$avocent_kvm_user" || -z "$avocent_kvm_password" ]]
then
  echo "[ERROR] All parameters are required."
  print_usage
  exit 1
fi

storage_root="$(pwd)/.storage"
jnlp_file="${storage_root}/kvm-${avocent_kvm_host//./_}-${avocent_kvm_port_index}.jnlp"
# ----------- options -----------
# ----------- main -----------
echo "[INFO] Connecting to ${avocent_kvm_host}, index=${avocent_kvm_port_index}, user=${avocent_kvm_user}"
mkdir -p "${storage_root}"
download_jnlp_file
run_container
