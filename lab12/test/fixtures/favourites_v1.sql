CREATE TABLE favourites (
            uuid TEXT PRIMARY KEY NOT NULL,
            first_name TEXT NOT NULL,
            last_name TEXT NOT NULL,
            email TEXT NOT NULL,
            phone TEXT NOT NULL,
            city TEXT NOT NULL,
            country TEXT NOT NULL,
            postcode TEXT NOT NULL,
            nat TEXT NOT NULL,
            age INTEGER NOT NULL,
            birthday TEXT NOT NULL,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            id_value TEXT,
            thumbnail TEXT NOT NULL,
            picture TEXT NOT NULL,
            saved_at INTEGER NOT NULL
          )
