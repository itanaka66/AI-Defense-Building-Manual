ssh-keygen -lf /home/aidefense/.ssh/authorized_keys && stat -c 'Owner=%U:%G Mode=%a Size=%s' /home/aidefense/.ssh/authorized_keys && namei -l /home/aidefense/.ssh/authorized_keys
