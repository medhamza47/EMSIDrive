FROM maven:3.9.9-eclipse-temurin-17 AS build

WORKDIR /workspace/backend
COPY backend/pom.xml ./pom.xml
RUN mvn -B -q dependency:go-offline
COPY backend/src ./src
COPY mobile/assets/maps/marrakech.geojson /workspace/mobile/assets/maps/marrakech.geojson
RUN mvn -B -DskipTests package

FROM eclipse-temurin:17-jre

WORKDIR /app
COPY --from=build /workspace/backend/target/emsidrive-api-0.0.1-SNAPSHOT.jar /app/app.jar
# The API needs no root rights.
RUN useradd --system --no-create-home emsidrive
USER emsidrive
EXPOSE 8080
ENTRYPOINT ["sh", "-c", "exec java -Dserver.port=${PORT:-8080} -jar /app/app.jar"]
