FROM apache/airflow:2.8.1

USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       default-jre-headless \
       procps \
       wget \
    && apt-get autoremove -yqq --purge \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

ENV JAVA_HOME=/usr/lib/jvm/default-java

RUN mkdir -p /opt/airflow/jars \
    && wget -q -O /opt/airflow/jars/postgresql-42.6.0.jar https://jdbc.postgresql.org/download/postgresql-42.6.0.jar \
    && wget -q -O /opt/airflow/jars/mssql-jdbc-12.4.2.jre11.jar https://repo1.maven.org/maven2/com/microsoft/sqlserver/mssql-jdbc/12.4.2.jre11/mssql-jdbc-12.4.2.jre11.jar \
    && chown -R airflow: /opt/airflow/jars

USER airflow

COPY requirements.txt /tmp/requirements.txt

RUN pip install \
    --no-cache-dir -r /tmp/requirements.txt
