wc -l -c /home/aidefense/.ssh/authorized_keys && awk '{print "LINE", NR, "FIELD1=" $1, "LENGTH=" length($0)}' /home/aidefense/.ssh/authorized_keys
