# syntax=docker/dockerfile:1
# Build context: repository root (needs api/openapi.yaml and backend/)

FROM maven:3.9.9-eclipse-temurin-21 AS builder
WORKDIR /workspace

COPY api/openapi.yaml /workspace/api/openapi.yaml
COPY backend/pom.xml /workspace/backend/pom.xml
COPY backend/.mvn /workspace/backend/.mvn
COPY backend/src /workspace/backend/src

RUN mvn -f /workspace/backend/pom.xml -B -ntp package -DskipTests

FROM eclipse-temurin:21-jre-alpine AS runtime

RUN addgroup -g 10001 -S gastrogit \
    && adduser -u 10001 -S gastrogit -G gastrogit

WORKDIR /app
COPY --from=builder --chown=gastrogit:gastrogit /workspace/backend/target/gastrogit-backend-*.jar /app/app.jar

USER gastrogit:gastrogit
EXPOSE 8080

HEALTHCHECK --interval=10s --timeout=3s --retries=6 --start-period=25s \
    CMD wget -qO- http://127.0.0.1:8080/actuator/health/readiness || exit 1

ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75.0", "-Djava.security.egd=file:/dev/./urandom", "-jar", "/app/app.jar"]
