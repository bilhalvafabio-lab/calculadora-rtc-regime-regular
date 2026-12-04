# Servidor da calculadora (perfil offline). Usado pelo Render e pelo teste do GitHub.
FROM eclipse-temurin:25-jdk AS build
WORKDIR /app
COPY . .
RUN chmod +x mvnw && mkdir -p calculadora/db \
 && ./mvnw -q --batch-mode flyway:migrate -Dflyway.configFiles=./flyway/flyway-pro.conf \
 && ./mvnw -q --batch-mode -DskipTests clean package \
 && cp target/*.jar /app/app.jar

FROM eclipse-temurin:25-jre
WORKDIR /app
COPY --from=build /app/app.jar app.jar
COPY --from=build /app/calculadora/db calculadora/db
ENV JAVA_TOOL_OPTIONS="-Xmx300m -Xss512k -XX:+UseSerialGC -XX:MaxMetaspaceSize=150m"
EXPOSE 8080
CMD java -Dspring.profiles.active=offline -Dserver.port=${PORT:-8080} -jar app.jar
