# Backend Dockerfile - Spring Boot (Debian-based)

# ===== Stage 1: Build =====
FROM openjdk:17-slim AS build

WORKDIR /app

# Install Maven
RUN apt-get update \
    && apt-get install -y maven \
    && rm -rf /var/lib/apt/lists/*

# Copy Maven descriptor and sources
COPY pom.xml .
COPY src ./src

# Build the application (skip tests for faster image build)
RUN mvn -B -DskipTests clean package

# ===== Stage 2: Runtime =====
FROM openjdk:17-slim AS runtime

WORKDIR /app

# Copy the built jar from the build stage
COPY --from=build /app/target/farmacia_backend-0.0.1-SNAPSHOT.jar app.jar

# Environment variables for DB configuration (used by Spring via application.properties / overrides)
ENV DB_HOST=db \
    DB_NAME=farmaceutica_db \
    DB_USER=postgres \
    DB_PASSWORD=root

# Expose Spring Boot default port
EXPOSE 8080

# Pass DB variables as Spring properties so they override the URL in application.properties
ENTRYPOINT ["sh", "-c", "java -jar app.jar \\
  --spring.datasource.url=jdbc:postgresql://${DB_HOST}:5432/${DB_NAME}?currentSchema=farmacia \\
  --spring.datasource.username=${DB_USER} \\
  --spring.datasource.password=${DB_PASSWORD}"]
