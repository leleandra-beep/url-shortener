# --- ЭТАП 1: Сборка (Build stage) ---
FROM maven:3.9.6-eclipse-temurin-17 AS build
WORKDIR /app
# Копируем pom.xml и скачиваем зависимости (кэшируем слой)
COPY pom.xml .
RUN mvn dependency:go-offline -B
# Копируем исходный код и собираем
COPY src ./src
RUN mvn clean package -DskipTests

# --- ЭТАП 2: Запуск (Runtime stage) ---
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
# Копируем ТОЛЬКО собранный JAR из первого этапа
COPY --from=build /app/target/url-shortener-1.0.0.jar app.jar
# Команда для запуска приложения
ENTRYPOINT ["java", "-jar", "app.jar"]