##practice : 1 - with this docker file i done jenkins pipeline and build the docker image and run the container successfully..but in this one problem - not able to used cashed memory while building image.
#  FROM maven:3.9.9-eclipse-temurin-17 AS builder
# WORKDIR /app
# COPY . .
# RUN mvn clean package -DskipTests

# FROM eclipse-temurin:17-jre
# WORKDIR /app
# COPY --from=builder /app/target/*.jar app.jar
# EXPOSE 8080
# ENTRYPOINT ["java","-jar","app.jar"]




##practice : 2 - with this docker file i done jenkins pipeline and build the docker image and run the container successfully..and in this one problem - able to used cashed memory while building image.
FROM maven:3.9.9-eclipse-temurin-17 AS builder
WORKDIR /app
COPY pom.xml .
RUN mvn dependency:go-offline
COPY src ./src
RUN mvn clean package -DskipTests


FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=builder /app/target/*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java","-jar","app.jar"]






# # Stage 1 - Build Application
# FROM maven:3.9.9-eclipse-temurin-17 AS builder

# WORKDIR /app

# COPY pom.xml .

# COPY src ./src

# RUN mvn clean package -DskipTests

# # Stage 2 - Runtime Image
# FROM eclipse-temurin:17-jre

# WORKDIR /app

# COPY --from=builder /app/target/*.jar app.jar

# EXPOSE 8080

# ENTRYPOINT ["java","-jar","app.jar"]