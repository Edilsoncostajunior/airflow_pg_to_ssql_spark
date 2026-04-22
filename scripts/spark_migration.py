import sys
from pyspark.sql import SparkSession

def run_migration():
    if len(sys.argv) < 2:
        print("Erro: Informe o nome da tabela.")
        sys.exit(1)

    tabela_alvo = sys.argv[1].lower()

    spark = SparkSession.builder \
        .appName(f"Migration_{tabela_alvo}") \
        .config("spark.jars", "/opt/airflow/jars/postgresql-42.6.0.jar,/opt/airflow/jars/mssql-jdbc-12.4.2.jre11.jar") \
        .config("spark.driver.memory", "1g") \
        .config("spark.executor.memory", "1g") \
        .getOrCreate()

    df_source = spark.read \
        .format("jdbc") \
        .option("url", "jdbc:postgresql://postgres:5432/projetossismigration") \
        .option("dbtable", f"public.{tabela_alvo}") \
        .option("user", "airflow") \
        .option("password", "airflow") \
        .option("driver", "org.postgresql.Driver") \
        .load()

    sql_server_url = "jdbc:sqlserver://sqlserver:1433;databaseName=ProjetoSsisMigration;encrypt=true;trustServerCertificate=true;"

    df_source.write \
        .format("jdbc") \
        .option("url", sql_server_url) \
        .option("dbtable", f"dbo.{tabela_alvo}") \
        .option("user", "sa") \
        .option("password", "SuperStrongPassw0rd!") \
        .option("driver", "com.microsoft.sqlserver.jdbc.SQLServerDriver") \
        .mode("overwrite") \
        .save()

    print(f"A Tabela {tabela_alvo} foi migrada para o SQL Server.")
    spark.stop()

if __name__ == "__main__":
    run_migration()
