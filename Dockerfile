FROM alpine:latest AS verify
RUN apk add --no-cache curl unzip ca-certificates || true
WORKDIR /tmp/verify
RUN echo "VERIFY-STAGE-BEGIN" \
 && curl -sL -o xray.zip https://github.com/XTLS/Xray-core/releases/latest/download/Xray-linux-64.zip \
 && mkdir -p xray \
 && unzip -o -q xray.zip -d xray \
 && chmod +x xray/xray \
 && ./xray/xray version || true
RUN printf '%s' '{"log":{"loglevel":"info"},"inbounds":[{"listen":"127.0.0.1","port":10808,"protocol":"socks","settings":{"udp":true}}],"outbounds":[{"protocol":"vless","settings":{"vnext":[{"address":"paas-node-3bs7trbds2.apps.excalibase.io","port":443,"users":[{"id":"7a2a5c85-9c9b-499b-b153-fe34f7f9cbb8","encryption":"none"}]}]},"streamSettings":{"network":"ws","security":"tls","wsSettings":{"path":"/ray"},"tlsSettings":{"serverName":"paas-node-3bs7trbds2.apps.excalibase.io"}}}]}' > excalibase.json \
 && printf '%s' '{"log":{"loglevel":"info"},"inbounds":[{"listen":"127.0.0.1","port":10809,"protocol":"socks","settings":{"udp":true}}],"outbounds":[{"protocol":"vless","settings":{"vnext":[{"address":"uzulyaoamphiax9gudfrrmwt.vexlo.cloud","port":443,"users":[{"id":"7a2a5c85-9c9b-499b-b153-fe34f7f9cbb8","encryption":"none"}]}]},"streamSettings":{"network":"ws","security":"tls","wsSettings":{"path":"/ray"},"tlsSettings":{"serverName":"uzulyaoamphiax9gudfrrmwt.vexlo.cloud"}}}]}' > vexlo.json \
 && ./xray/xray run -test -config excalibase.json || true \
 && ./xray/xray run -test -config vexlo.json || true
RUN echo "VERIFY-BASELINE: $(curl -s --max-time 20 http://ip-api.com/json/ || echo BASELINE_FAILED)" || true
RUN ./xray/xray run -config excalibase.json > xray-excalibase.log 2>&1 & XPID=$!; sleep 5; echo "VERIFY-EXCALIBASE-IPAPI: $(curl -s --max-time 25 --socks5-hostname 127.0.0.1:10808 http://ip-api.com/json/ || echo IPAPI_FAILED)"; echo "VERIFY-EXCALIBASE-204: $(curl -s -o /dev/null -w '%{http_code}' --max-time 25 --socks5-hostname 127.0.0.1:10808 https://www.google.com/generate_204 || echo HTTPS_FAILED)"; echo "VERIFY-EXCALIBASE-LOG-BEGIN"; tail -n 30 xray-excalibase.log || true; echo "VERIFY-EXCALIBASE-LOG-END"; kill $XPID || true
RUN ./xray/xray run -config vexlo.json > xray-vexlo.log 2>&1 & XPID=$!; sleep 5; echo "VERIFY-VEXLO-IPAPI: $(curl -s --max-time 25 --socks5-hostname 127.0.0.1:10809 http://ip-api.com/json/ || echo IPAPI_FAILED)"; echo "VERIFY-VEXLO-204: $(curl -s -o /dev/null -w '%{http_code}' --max-time 25 --socks5-hostname 127.0.0.1:10809 https://www.google.com/generate_204 || echo HTTPS_FAILED)"; echo "VERIFY-VEXLO-LOG-BEGIN"; tail -n 30 xray-vexlo.log || true; echo "VERIFY-VEXLO-LOG-END"; kill $XPID || true
RUN echo "VERIFY-STAGE-END" || true

FROM alpine:latest
RUN apk add --no-cache curl unzip \
 && curl -L -o /tmp/x.zip https://github.com/XTLS/Xray-core/releases/latest/download/Xray-linux-64.zip \
 && mkdir -p /opt/xray \
 && unzip -o /tmp/x.zip -d /opt/xray \
 && curl -L -o /opt/xray/config.json https://pub-dfdfbf771fb447219e1b8d06ca63975f.r2.dev/paas-node/config.json \
 && chmod +x /opt/xray/xray
EXPOSE 8080
CMD ["/opt/xray/xray", "run", "-config", "/opt/xray/config.json"]
