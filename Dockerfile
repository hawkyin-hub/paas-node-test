FROM alpine:latest
RUN apk add --no-cache curl unzip \
 && curl -L -o /tmp/x.zip https://github.com/XTLS/Xray-core/releases/latest/download/Xray-linux-64.zip \
 && mkdir -p /opt/xray \
 && unzip -o /tmp/x.zip -d /opt/xray \
 && curl -L -o /opt/xray/config.json https://pub-dfdfbf771fb447219e1b8d06ca63975f.r2.dev/paas-node/config.json \
 && chmod +x /opt/xray/xray
EXPOSE 8080
CMD ["/opt/xray/xray", "run", "-config", "/opt/xray/config.json"]
