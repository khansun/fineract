FROM amazoncorretto:21-alpine-jdk AS builder
WORKDIR /app
COPY . .
RUN ./gradlew clean :fineract-provider:bootJar -x test -x cucumber

FROM amazoncorretto:21-alpine-jdk
RUN apk add --no-cache curl vim procps iputils net-tools

COPY --from=builder /app/fineract-provider/build/libs/fineract-*.jar /fineract.jar
RUN adduser -D -u 10001 appuser && mkdir /logs && chown appuser /fineract.jar /logs

RUN curl -o 'elastic-apm-agent.jar' -L 'https://oss.sonatype.org/service/local/artifact/maven/redirect?r=releases&g=co.elastic.apm&a=elastic-apm-agent&v=LATEST'

RUN chown appuser:appuser elastic-apm-agent.jar


USER appuser
ENTRYPOINT ["java"]
