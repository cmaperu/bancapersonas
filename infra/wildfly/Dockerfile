# ============================================================
#  Banco Nacional — WildFly 10.1 + MySQL module + EAR
#
#  Contexto de build: raíz del proyecto (../ desde infra/)
#  docker compose build  →  docker compose up
#
#  Pre-requisito: mvn clean package ejecutado previamente
#  para que exista banca-ear/target/banca-nacional.ear
# ============================================================
FROM jboss/wildfly:10.1.0.Final

# ── Consola de administración (http://localhost:9990) ────────────────────────
RUN /opt/jboss/wildfly/bin/add-user.sh admin Admin#1234 --silent

# ── Módulo MySQL Connector/J 5.1.49 ─────────────────────────────────────────
RUN mkdir -p /opt/jboss/wildfly/modules/com/mysql/main

COPY scripts/module.xml \
     /opt/jboss/wildfly/modules/com/mysql/main/module.xml

RUN curl -fsSL \
    "https://repo1.maven.org/maven2/mysql/mysql-connector-java/5.1.49/mysql-connector-java-5.1.49.jar" \
    -o /opt/jboss/wildfly/modules/com/mysql/main/mysql-connector-java-5.1.49.jar

# ── Configurar driver + DataSource via CLI embebido ─────────────────────────
COPY infra/wildfly/configure.cli /tmp/configure.cli
RUN /opt/jboss/wildfly/bin/jboss-cli.sh --file=/tmp/configure.cli && \
    rm /tmp/configure.cli

# ── Desplegar EAR ────────────────────────────────────────────────────────────
COPY banca-ear/target/banca-nacional.ear \
     /opt/jboss/wildfly/standalone/deployments/

EXPOSE 8080 9990

CMD ["/opt/jboss/wildfly/bin/standalone.sh", \
     "-b",           "0.0.0.0", \
     "-bmanagement", "0.0.0.0"]
