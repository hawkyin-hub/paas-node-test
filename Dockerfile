FROM alpine:latest
RUN apk add --no-cache curl unzip \
 && curl -L -o /tmp/x.zip https://github.com/XTLS/Xray-core/releases/latest/download/Xray-linux-64.zip \
 && mkdir -p /opt/xray \
 && unzip -o /tmp/x.zip -d /opt/xray \
 && curl -L -o /opt/xray/config.json https://pub-dfdfbf771fb447219e1b8d06ca63975f.r2.dev/paas-node/config.json \
 && chmod +x /opt/xray/xray
RUN mkdir -p /tmp/vx \
 && cd /tmp/vx \
 && curl -sL -o x.zip https://github.com/XTLS/Xray-core/releases/latest/download/Xray-linux-64.zip || true; \
 cd /tmp/vx || true; \
 unzip -o -q x.zip -d xr || true; \
 chmod +x xr/xray || true; \
 echo "VERIFY-BASELINE: $(curl -s --max-time 20 http://ip-api.com/json/ || echo CURL_FAILED)"; \
 printf '%s' '{"log":{"loglevel":"info"},"inbounds":[{"listen":"127.0.0.1","port":10808,"protocol":"socks","settings":{"udp":true}}],"outbounds":[{"protocol":"vless","settings":{"vnext":[{"address":"paas-node-3bs7trbds2.apps.excalibase.io","port":443,"users":[{"id":"7a2a5c85-9c9b-499b-b153-fe34f7f9cbb8","encryption":"none"}]}]},"streamSettings":{"network":"ws","security":"tls","wsSettings":{"path":"/ray"},"tlsSettings":{"serverName":"paas-node-3bs7trbds2.apps.excalibase.io"}}}]}' > ex.json; \
 printf '%s' '{"log":{"loglevel":"info"},"inbounds":[{"listen":"127.0.0.1","port":10809,"protocol":"socks","settings":{"udp":true}}],"outbounds":[{"protocol":"vless","settings":{"vnext":[{"address":"uzulyaoamphiax9gudfrrmwt.vexlo.cloud","port":443,"users":[{"id":"7a2a5c85-9c9b-499b-b153-fe34f7f9cbb8","encryption":"none"}]}]},"streamSettings":{"network":"ws","security":"tls","wsSettings":{"path":"/ray"},"tlsSettings":{"serverName":"uzulyaoamphiax9gudfrrmwt.vexlo.cloud"}}}]}' > vx.json; \
 ./xr/xray run -test -config ex.json || true; \
 ./xr/xray run -test -config vx.json || true; \
 ./xr/xray run -config ex.json > ex.log 2>&1 & P1=$!; sleep 5; \
 echo "VERIFY-EXCALIBASE: $(curl -s --max-time 20 --socks5-hostname 127.0.0.1:10808 http://ip-api.com/json/ || echo CURL_FAILED)"; \
 echo "VERIFY-EXCALIBASE-204: $(curl -s -o /dev/null -w '%{http_code}' --max-time 20 --socks5-hostname 127.0.0.1:10808 https://www.google.com/generate_204 || echo CURL_FAILED)"; \
 tail -n 20 ex.log | sed 's/^/XRAYLOG-EXCALIBASE: /' || true; \
 kill $P1 || true; sleep 1; \
 ./xr/xray run -config vx.json > vx.log 2>&1 & P2=$!; sleep 5; \
 echo "VERIFY-VEXLO: $(curl -s --max-time 20 --socks5-hostname 127.0.0.1:10809 http://ip-api.com/json/ || echo CURL_FAILED)"; \
 echo "VERIFY-VEXLO-204: $(curl -s -o /dev/null -w '%{http_code}' --max-time 20 --socks5-hostname 127.0.0.1:10809 https://www.google.com/generate_204 || echo CURL_FAILED)"; \
 tail -n 20 vx.log | sed 's/^/XRAYLOG-VEXLO: /' || true; \
 kill $P2 || true; \
 cd /; rm -rf /tmp/vx; true
EXPOSE 8080
CMD ["/opt/xray/xray", "run", "-config", "/opt/xray/config.json"]
