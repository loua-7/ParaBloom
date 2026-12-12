# ParaBloom backend - multi-stage build.
# Build:  docker build -t parabloom-backend ./backend
# Run:    docker run --rm -p 8080:8080 --env-file .env parabloom-backend

FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /workspace

# Cache dependencies separately from sources.
COPY pom.xml .
RUN mvn -B -q dependency:go-offline

COPY src ./src
RUN mvn -B -q -DskipTests package

FROM eclipse-temurin:17-jre-alpine
WORKDIR /app

RUN addgroup -S parabloom && adduser -S parabloom -G parabloom \
    && mkdir -p /app/media && chown -R parabloom:parabloom /app

COPY --from=build /workspace/target/parabloom-backend-*.jar /app/app.jar
USER parabloom

ENV SERVER_PORT=8080
EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=40s --retries=3 \
    CMD wget -qO- "http://localhost:${SERVER_PORT}/actuator/health" || exit 1

ENTRYPOINT ["java", "-jar", "/app/app.jar"]
