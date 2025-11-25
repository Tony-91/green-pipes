# Base image can be overridden via --build-arg
ARG BASE_IMAGE=eclipse-temurin:11-jre
FROM ${BASE_IMAGE}

# Metadata as defined in OCI image spec
LABEL org.opencontainers.image.title="${APP_NAME:-Java Application}" \
      org.opencontainers.image.description="${APP_DESCRIPTION:-A Java application}" \
      org.opencontainers.image.vendor="${VENDOR:-Your Company}" \
      org.opencontainers.image.version="${VERSION:-1.0.0}"

# Set working directory
WORKDIR /app

# Create directory for application JARs
RUN mkdir -p /app/libs

# Add application JARs
COPY {{ app_artifact_path | default('target/*.jar') }} /app/libs/

# Set runtime configuration
ENV JAVA_OPTS="${JAVA_OPTS:--Xmx512m -Xms256m}"
ENV SPRING_PROFILES_ACTIVE=${SPRING_PROFILES_ACTIVE:-production}

# Expose the application port (can be overridden at runtime)
EXPOSE ${APP_PORT:-8080}

# Configure health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD curl -f http://localhost:${APP_PORT:-8080}/actuator/health || exit 1

# Run the application
ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar app.jar"]
