find /root/.ssh /home/aidefense/.ssh -maxdepth 1 -type f -name '*.pub' -exec ssh-keygen -lf {} \; 2>/dev/null
