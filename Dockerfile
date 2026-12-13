FROM maven:3.9.16-eclipse-temurin-17 AS build

WORKDIR /app

COPY pom.xml .
COPY mvnw .
COPY .mvn ./.mvn
COPY src ./src

RUN chmod +x mvnw
RUN ./mvnw package -DskipTests


# Runtime
FROM eclipse-temurin:17.0.21.1_2-jre-noble

RUN apt-get update \
    && apt-get upgrade -y --no-install-recommends \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY --from=build /app/target/*.jar app.jar

EXPOSE 8080

# Check Spring Boot application health
HEALTHCHECK --interval=30s \
            --timeout=5s \
            --start-period=60s \
            --retries=3 \
  CMD ["curl", "--fail", "--silent", "--show-error", "http://localhost:8080/actuator/health"]

CMD ["java", "-jar", "app.jar"]
