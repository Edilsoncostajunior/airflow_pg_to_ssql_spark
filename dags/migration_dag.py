from airflow import DAG
from airflow.providers.apache.spark.operators.spark_submit import SparkSubmitOperator
from airflow.utils.task_group import TaskGroup
from datetime import datetime, timedelta

default_args = {
    'owner': 'dados_teste',
    'depends_on_past': False,
    'retries': 1,
    'retry_delay': timedelta(minutes=5),
}

def create_spark_task(tabela):
    return SparkSubmitOperator(
        task_id=f"carga_{tabela}",
        application="/opt/airflow/scripts/spark_migration.py",
        name=f"migracao_{tabela}",
        application_args=[tabela],
        conn_id="spark_default",
        jars="/opt/airflow/jars/postgresql-42.6.0.jar,/opt/airflow/jars/mssql-jdbc-12.4.2.jre11.jar",
        driver_memory="1g",
        executor_memory="1g",
        conf={
            "spark.driver.extraClassPath": "/opt/airflow/jars/postgresql-42.6.0.jar:/opt/airflow/jars/mssql-jdbc-12.4.2.jre11.jar"
        }
    )

with DAG(
    'dag_migracao_pg_para_sqlserver',
    default_args=default_args,
    description='DAG para migrar tabelas utilizando TaskGroups e SparkSubmitOperator',
    schedule_interval=None,
    start_date=datetime(2026, 1, 1),
    catchup=False,
    tags=['migracao', 'pyspark', 'refatorada'],
) as dag:

    with TaskGroup("tabelas_base") as tg_base:
        t_departamento = create_spark_task("departamento")
        t_tecnico = create_spark_task("tecnico")
        t_tipo_software = create_spark_task("tipo_software")
        t_tipo_equipamento = create_spark_task("tipo_equipamento")
        t_tipo_mobiliario = create_spark_task("tipo_mobiliario")

    with TaskGroup("tabelas_intermediarias") as tg_intermediarias:
        t_laboratorio = create_spark_task("laboratorio")
        t_recurso = create_spark_task("recurso")
        t_professor = create_spark_task("professor")

    with TaskGroup("tabelas_finais") as tg_finais:
        t_equipamento = create_spark_task("equipamento")
        t_mobiliario = create_spark_task("mobiliario")
        t_solicitacao = create_spark_task("solicitacao")
        t_recurso_digital = create_spark_task("recurso_digital")
        t_recurso_fisico = create_spark_task("recurso_fisico")
        t_solicitacao_equipamento = create_spark_task("solicitacao_equipamento")

    # Definindo dependências entre grupos e tarefas específicas
    [t_departamento, t_tecnico] >> t_laboratorio
    
    t_laboratorio >> [t_recurso, t_professor]
    
    t_laboratorio >> t_mobiliario
    t_tipo_mobiliario >> t_mobiliario

    t_laboratorio >> t_equipamento
    t_tipo_equipamento >> t_equipamento

    t_recurso >> [t_recurso_digital, t_recurso_fisico]
    t_tipo_software >> t_recurso_digital

    t_professor >> t_solicitacao
    
    [t_solicitacao, t_equipamento] >> t_solicitacao_equipamento
