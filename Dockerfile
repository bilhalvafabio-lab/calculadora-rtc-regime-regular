# Servidor da calculadora (perfil offline). Usado pelo Render e pelo teste do GitHub.
FROM maven:3.9-eclipse-temurin-25 AS build
WORKDIR /app
COPY . .
RUN mkdir -p calculadora/db \
 && mvn -q --batch-mode flyway:migrate -Dflyway.configFiles=./flyway/flyway-pro.conf \
 && mvn -q --batch-mode -DskipTests clean package \
 && cp target/*.jar /app/app.jar

FROM eclipse-temurin:25-jre
WORKDIR /app
COPY --from=build /app/app.jar app.jar
COPY --from=build /app/calculadora/db calculadora/db
ENV JAVA_TOOL_OPTIONS="-Xmx300m -Xss512k -XX:+UseSerialGC -XX:MaxMetaspaceSize=150m"
EXPOSE 8080
CMD java -Dspring.profiles.active=offline -Dserver.port=${PORT:-8080} -jar app.jar
