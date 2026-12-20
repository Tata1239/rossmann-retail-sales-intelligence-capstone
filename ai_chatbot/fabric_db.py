
import os
import logging
import threading

import pyodbc
from dotenv import load_dotenv

load_dotenv()

logger = logging.getLogger(__name__)

_connection = None
_connection_lock = threading.RLock()


def _create_connection():

    server = os.getenv("FABRIC_SERVER")
    database = os.getenv("FABRIC_DATABASE")
    user = os.getenv("FABRIC_USER")

    if not all([server, database, user]):
        raise ValueError(
            "Missing Fabric connection settings in .env"
        )

    connection_string = (
        "DRIVER={ODBC Driver 17 for SQL Server};"
        f"SERVER=tcp:{server},1433;"
        f"DATABASE={database};"
        f"UID={user};"
        "Authentication=ActiveDirectoryInteractive;"
        "Encrypt=yes;"
        "TrustServerCertificate=no;"
        "Connection Timeout=30;"
    )

    logger.info("Connecting to Microsoft Fabric")

    connection = pyodbc.connect(
        connection_string,
        timeout=30,
        autocommit=True
    )

    # SQL query execution timeout in seconds.
    connection.timeout = 120

    logger.info("Fabric connection established")

    return connection


def _is_connection_alive(connection):

    cursor = None

    try:

        cursor = connection.cursor()
        cursor.execute("SELECT 1")
        cursor.fetchone()

        return True

    except pyodbc.Error:

        logger.warning("Fabric connection is no longer active")
        return False

    finally:

        if cursor is not None:

            try:
                cursor.close()
            except pyodbc.Error:
                pass


def get_connection():

    global _connection

    with _connection_lock:

        if _connection is not None:

            if _is_connection_alive(_connection):
                return _connection

            try:
                _connection.close()
            except pyodbc.Error:
                pass

            _connection = None

        _connection = _create_connection()

        return _connection


def close_connection():

    global _connection

    with _connection_lock:

        if _connection is not None:

            try:
                _connection.close()
            except pyodbc.Error:
                logger.exception("Error closing Fabric connection")

            _connection = None

            logger.info("Fabric connection closed")


def run_query(sql):

    global _connection

    with _connection_lock:

        connection = get_connection()
        cursor = None
        query_failed = False

        try:

            # Configure SQL query timeout.
            connection.timeout = 120

            cursor = connection.cursor()

            logger.info("Executing Fabric SQL query")

            cursor.execute(sql)

            if cursor.description is None:
                return []

            columns = [
                column[0]
                for column in cursor.description
            ]

            rows = cursor.fetchall()

            result = [
                dict(zip(columns, row))
                for row in rows
            ]

            logger.info(
                "Fabric query returned %s rows",
                len(result)
            )

            return result

        except Exception:

            query_failed = True

            logger.exception("Fabric SQL execution failed")

            raise

        finally:

            # Close cursor before closing its connection.
            if cursor is not None:

                try:
                    cursor.close()
                except pyodbc.Error:
                    logger.warning("Cursor cleanup failed")

            # Discard a failed connection.
            if query_failed:

                try:
                    connection.close()
                except pyodbc.Error:
                    logger.warning("Connection cleanup failed")

                _connection = None
