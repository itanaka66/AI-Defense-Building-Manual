if status == "line":
    if connection is None or connection.closed:
        connection = psycopg.connect(**DB_CONFIG)
