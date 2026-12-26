ARG BASE_API_IMAGE=ghcr.io/jersey-energy-technologies/beaver-iot-api
ARG BASE_WEB_IMAGE=ghcr.io/jersey-energy-technologies/beaver-iot-web

FROM ${BASE_WEB_IMAGE} AS web

FROM ${BASE_API_IMAGE} AS monolith
USER root
COPY --from=web /web /web
RUN apk add --no-cache envsubst nginx nginx-mod-http-headers-more libcap-utils \
    && setcap 'cap_net_bind_service=+ep' /usr/sbin/nginx \
    && mkdir -p /run/nginx \
    && chown -R beaver:beaver /run/nginx /etc/nginx/conf.d /var/cache/nginx /var/log/nginx /web
COPY nginx/envsubst-on-templates.sh /envsubst-on-templates.sh
COPY nginx/main.conf /etc/nginx/nginx.conf
COPY nginx/templates /etc/nginx/templates

ENV BEAVER_IOT_API_HOST=localhost
ENV BEAVER_IOT_API_PORT=9200
ENV MQTT_BROKER_WS_PATH=/mqtt
ENV MQTT_BROKER_WS_PORT=""
ENV MQTT_BROKER_MOQUETTE_WEBSOCKET_PORT=8083

EXPOSE 80
EXPOSE 9200
EXPOSE 1883
EXPOSE 8083

ENTRYPOINT ["/docker-entrypoint.sh"]
CMD ["/bin/sh", "-c", "/envsubst-on-templates.sh && nginx && java -Dloader.path=${HOME}/beaver-iot/integrations ${JAVA_OPTS} -jar /application.jar ${SPRING_OPTS}"]

USER beaver
