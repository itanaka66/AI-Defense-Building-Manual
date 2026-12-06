qm guest exec 220 -- bash -c '
apt-get update &&
DEBIAN_FRONTEND=noninteractive apt-get install -y postgresql-client
'
