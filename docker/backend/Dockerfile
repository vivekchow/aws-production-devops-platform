# ==========================================
# STAGE 1: BUILD
# ==========================================

FROM maven:3.9.9-eclipse-temurin-21 AS build

WORKDIR /workspace

COPY application/backend/ ./

RUN chmod +x mvnw

RUN ./mvnw -B clean verify


# ==========================================
# STAGE 2: RUNTIME
# ==========================================

FROM eclipse-temurin:21-jre-jammy

WORKDIR /app

# Install curl for container health checks
RUN apt-get update \
    && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/*

# Create a non-root application user
RUN groupadd -r appgroup \
    && useradd -r -g appgroup appuser

# Copy only the executable JAR
COPY --from=build /workspace/target/*.jar app.jar

# Set ownership
RUN chown -R appuser:appgroup /app

USER appuser

EXPOSE 8080

# Docker health check
HEALTHCHECK --interval=30s \
    --timeout=5s \
    --start-period=40s \
    --retries=3 \
    CMD curl -fsS http://localhost:8080/actuator/health || exit 1

ENTRYPOINT ["java", "-jar", "/app/app.jar"]