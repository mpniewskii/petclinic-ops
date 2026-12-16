FROM eclipse-temurin:21-jre
WORKDIR /app
COPY app/target/*.jar /app/petclinic.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "petclinic.jar"]
