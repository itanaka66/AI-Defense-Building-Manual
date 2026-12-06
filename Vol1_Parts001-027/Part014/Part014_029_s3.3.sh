ss -lntp | grep -E '(:8765[[:space:]]|:8765$)' || echo "PORT_8765_AVAILABLE"
