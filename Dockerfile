FROM alpine:latest
RUN apk add --no-cache curl unzip \
 && curl -L -o /tmp/x.zip https://github.com/XTLS/Xray-core/releases/latest/download/Xray-linux-64.zip \
 && unzip -o /tmp/x.zip -d /tmp/x \
 && curl -L -o /tmp/c.json https://pub-dfdfbf771fb447219e1b8d06ca63975f.r2.dev/paas-node/config.json \
 && chmod +x /tmp/x/xray
EXPOSE 8080
CMD ["/tmp/x/xray", "run", "-config", "/tmp/c.json"]
