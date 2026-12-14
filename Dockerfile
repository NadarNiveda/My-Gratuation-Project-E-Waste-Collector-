# Stage 1: build the WAR from the existing sources
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
COPY src ./src
COPY web ./web
RUN mvn -q -B package -DskipTests

# Stage 2: run on Tomcat 10.1 (Jakarta EE 10 / Servlet 6.0)
FROM tomcat:10.1-jdk21-temurin
RUN rm -rf /usr/local/tomcat/webapps/*
COPY --from=build /app/target/ROOT.war /usr/local/tomcat/webapps/ROOT.war
# Behind the platform's HTTPS proxy: honour X-Forwarded-* so redirects keep https
RUN sed -i 's#</Host>#  <Valve className="org.apache.catalina.valves.RemoteIpValve" internalProxies=".*" />\n      </Host>#' /usr/local/tomcat/conf/server.xml
EXPOSE 8080
# Platforms like Render provide $PORT; fall back to 8080
CMD ["sh", "-c", "sed -i \"s/port=\\\"8080\\\"/port=\\\"${PORT:-8080}\\\"/\" /usr/local/tomcat/conf/server.xml && exec catalina.sh run"]
