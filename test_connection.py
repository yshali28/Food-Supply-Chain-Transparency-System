import oracledb

# Enable thick mode if using Instant Client
# oracledb.init_oracle_client(lib_dir=r"C:\oracle\instantclient_19_22")

username = "system"
password = "1234"
dsn = "localhost/XEPDB1"  # change this if needed

try:
    connection = oracledb.connect(user=username, password=password, dsn=dsn)
    print("✅ Connected successfully to Oracle Database!")
    connection.close()
except Exception as e:
    print("❌ Connection failed:", e)
