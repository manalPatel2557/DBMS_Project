#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <libpq-fe.h>

/* Global database connection */
PGconn *conn = NULL;

/*
 * ExecuteQuery:
 * Executes a SELECT-type SQL statement.
 * Displays returned rows, one row per line, on stdout.
 * Displays error details if something goes wrong.
 */
void ExecuteQuery(const char *sql) {
    printf("\n[QUERY] %s\n", sql);
    printf("--------------------------------------------------\n");

    PGresult *res = PQexec(conn, sql);

    if (PQresultStatus(res) != PGRES_TUPLES_OK) {
        fprintf(stderr, "[ERROR] %s\n", PQerrorMessage(conn));
        PQclear(res);
        return;
    }

    int nrows = PQntuples(res);
    int ncols = PQnfields(res);

    /* Print column headers */
    for (int i = 0; i < ncols; i++) {
        printf("%-20s", PQfname(res, i));
    }
    printf("\n");
    for (int i = 0; i < ncols * 20; i++) printf("-");
    printf("\n");

    /* Print rows */
    for (int r = 0; r < nrows; r++) {
        for (int c = 0; c < ncols; c++) {
            printf("%-20s", PQgetvalue(res, r, c));
        }
        printf("\n");
    }

    printf("[%d rows returned]\n", nrows);
    PQclear(res);
}

/*
 * ExecuteUpdate:
 * Executes an INSERT/UPDATE/DELETE type SQL statement.
 * Displays "Successful" on stdout if no error.
 * Displays error details otherwise.
 */
void ExecuteUpdate(const char *sql) {
    printf("\n[UPDATE] %s\n", sql);
    printf("--------------------------------------------------\n");

    PGresult *res = PQexec(conn, sql);

    if (PQresultStatus(res) != PGRES_COMMAND_OK) {
        fprintf(stderr, "[ERROR] %s\n", PQerrorMessage(conn));
        PQclear(res);
        return;
    }

    printf("[Successful] Rows affected: %s\n", PQcmdTuples(res));
    PQclear(res);
}

int main() {
    /* ---------------------------------------------------------- */
    /* 1. Connect to the database                                  */
    /* ---------------------------------------------------------- */
    const char *conninfo = "host=localhost dbname=fleetflow user=postgres password=yourpassword port=5432";
    conn = PQconnectdb(conninfo);

    if (PQstatus(conn) != CONNECTION_OK) {
        fprintf(stderr, "Connection failed: %s\n", PQerrorMessage(conn));
        PQfinish(conn);
        return 1;
    }
    printf("=================================================\n");
    printf("   FleetFlow Database Console (C + libpq)       \n");
    printf("=================================================\n");
    printf("[Connected to database: fleetflow]\n");

    /* ---------------------------------------------------------- */
    /* 2. Test ExecuteQuery                                        */
    /* ---------------------------------------------------------- */

    /* Q1: List all available vehicles */
    ExecuteQuery(
        "SELECT vin, license_plate, fuel_type, status "
        "FROM Vehicle "
        "WHERE status = 'Available'"
    );

    /* Q2: List all clients */
    ExecuteQuery(
        "SELECT client_id, name, email, phone "
        "FROM Client "
        "ORDER BY name"
    );

    /* Q3: Trips with their assigned drivers and vehicles */
    ExecuteQuery(
        "SELECT t.trip_id, d.name AS driver, v.license_plate, t.status "
        "FROM Trip t "
        "JOIN Driver d ON t.driver_license = d.license_no "
        "JOIN Vehicle v ON t.vin = v.vin "
        "ORDER BY t.trip_id"
    );

    /* Q4: Shipments and their clients */
    ExecuteQuery(
        "SELECT s.shipment_id, c.name AS client, s.status, "
        "       s.pickup_address, s.delivery_address "
        "FROM Shipment s "
        "JOIN Client c ON s.client_id = c.client_id"
    );

    /* Q5: Total fuel cost per vehicle */
    ExecuteQuery(
        "SELECT v.license_plate, COUNT(f.log_id) AS refuels, "
        "       SUM(f.cost) AS total_cost "
        "FROM Vehicle v "
        "LEFT JOIN Fuel_Log f ON v.vin = f.vin "
        "GROUP BY v.license_plate "
        "ORDER BY total_cost DESC NULLS LAST"
    );

    /* ---------------------------------------------------------- */
    /* 3. Test ExecuteUpdate                                       */
    /* ---------------------------------------------------------- */

    /* U1: Update a vehicle status */
    ExecuteUpdate(
        "UPDATE Vehicle "
        "SET status = 'Under-Maintenance' "
        "WHERE vin = 'GJ01AB1234'"
    );

    /* U2: Delete test shipment status log */
    ExecuteUpdate(
        "DELETE FROM Shipment_Status_Log "
        "WHERE shipment_id = 'S999' AND timestamp < NOW() - INTERVAL '30 days'"
    );

    /* ---------------------------------------------------------- */
    /* 4. Add 2 rows using Prepared Statements                     */
    /* ---------------------------------------------------------- */
    printf("\n=================================================\n");
    printf("   Inserting 2 Drivers using Prepared Statement  \n");
    printf("=================================================\n");

    /* Prepare the statement */
    PGresult *res = PQprepare(
        conn,
        "insert_driver",   /* statement name */
        "INSERT INTO Driver (license_no, name, license_type, availability, license_expiry, experience_years) "
        "VALUES ($1, $2, $3, $4, $5, $6)",
        6,     /* number of params */
        NULL   /* param types (let server infer) */
    );

    if (PQresultStatus(res) != PGRES_COMMAND_OK) {
        fprintf(stderr, "[ERROR] Prepare failed: %s\n", PQerrorMessage(conn));
        PQclear(res);
        PQfinish(conn);
        return 1;
    }
    PQclear(res);
    printf("[Prepared statement 'insert_driver' ready]\n");

    /* Insert Driver 1 */
    const char *params1[] = {
        "DL-GJ-2025-001",   /* license_no */
        "Arjun Mehta",       /* name */
        "HMV",               /* license_type */
        "true",              /* availability */
        "2030-06-15",        /* license_expiry */
        "8"                  /* experience_yrs */
    };
    res = PQexecPrepared(conn, "insert_driver", 6, params1, NULL, NULL, 0);
    if (PQresultStatus(res) != PGRES_COMMAND_OK) {
        fprintf(stderr, "[ERROR] Insert Driver 1 failed: %s\n", PQerrorMessage(conn));
    } else {
        printf("[Successful] Driver 1 inserted: Arjun Mehta (DL-GJ-2025-001)\n");
    }
    PQclear(res);

    /* Insert Driver 2 */
    const char *params2[] = {
        "DL-GJ-2025-002",
        "Priya Sharma",
        "LMV",
        "true",
        "2028-11-30",
        "4"
    };
    res = PQexecPrepared(conn, "insert_driver", 6, params2, NULL, NULL, 0);
    if (PQresultStatus(res) != PGRES_COMMAND_OK) {
        fprintf(stderr, "[ERROR] Insert Driver 2 failed: %s\n", PQerrorMessage(conn));
    } else {
        printf("[Successful] Driver 2 inserted: Priya Sharma (DL-GJ-2025-002)\n");
    }
    PQclear(res);

    /* Verify inserts */
    ExecuteQuery(
        "SELECT license_no, name, license_type, experience_yrs "
        "FROM Driver "
        "WHERE license_no IN ('DL-GJ-2025-001', 'DL-GJ-2025-002')"
    );

    /* ---------------------------------------------------------- */
    /* 5. Disconnect                                               */
    /* ---------------------------------------------------------- */
    PQfinish(conn);
    printf("\n[Disconnected from database]\n");
    printf("=================================================\n");
    return 0;
}