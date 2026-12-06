state = load_state()
handle, active_inode = open_initial_file(state)

try:
    while True:
