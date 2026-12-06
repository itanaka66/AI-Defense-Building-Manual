cd /var/lib/vz/template/iso

wget https://releases.ubuntu.com/24.04/SHA256SUMS

sha256sum -c --ignore-missing SHA256SUMS
