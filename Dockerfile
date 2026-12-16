FROM maven:3.9-eclipse-temurin-21 AS builder
WORKDIR /src
COPY pom.xml .
COPY src ./src
RUN mvn -B -ntp package -DskipTests
FROM eclipse-temurin:21-jre
WORKDIR /opt/api
COPY --from=builder /src/target/prestamoservice-*.jar app.jar
USER 10001
ENTRYPOINT ["java","-XX:MaxRAMPercentage=65","-Duser.timezone=America/Lima","-jar","app.jar"]
