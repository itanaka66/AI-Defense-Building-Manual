sed -i \
  -e 's/("inode_string", "123", 456, False)/("inode_string", "123", 456, True)/' \
  -e 's/("offset_string", 123, "456", False)/("offset_string", 123, "456", True)/' \
  /tmp/test_step330_29b.py

python3 /tmp/test_step330_29b.py
