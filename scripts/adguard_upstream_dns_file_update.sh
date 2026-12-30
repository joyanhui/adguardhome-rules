#!/bin/sh
RULE_URL="https://你的githubProxy代理站地址/https://raw.githubusercontent.com/joyanhui/adguardhome-rules/refs/heads/release_file/ADG_chinaDirect_WinUpdate_Gfw.txt"
DOH_URL="https://你的doh域名/你的doh后缀"
DNS_FILE_PATH="/overlay/data/adguard_upstream_dns_file.txt"
MIN_LINES=50000
TMP="/tmp/adguard_rules.txt"
mkdir -p "$(dirname "$DNS_FILE_PATH")" || exit 1
if command -v curl >/dev/null 2>&1; then
  curl -sfL --retry 3 --max-time 120 "$RULE_URL" -o "$TMP" || exit 1
else
  wget -O "$TMP" "$RULE_URL" || exit 1
fi
[ -s "$TMP" ] || exit 1
sed -e "s|https://d-o-h.you-cf-domain.com/your-suffix|$DOH_URL|g" -e "s|tls://dot.pub|https://120.53.53.53/dns-query|g" "$TMP" > "$TMP.new" || exit 1
sed -i -E 's#(\[/[^]:/]+):@[^]/]*/\]#\1/]#g' "$TMP.new" || exit 1
grep -q ':@' "$TMP.new" && exit 1
LINES=$(wc -l < "$TMP.new")
[ "$LINES" -ge "$MIN_LINES" ] || exit 1
grep -q "d-o-h.you-cf-domain.com" "$TMP.new" && exit 1
grep -q "your-suffix" "$TMP.new" && exit 1
grep -q "你的" "$TMP.new" && exit 1
cp "$DNS_FILE_PATH" "$DNS_FILE_PATH.bak" 2>/dev/null || true
mv "$TMP.new" "$DNS_FILE_PATH" || exit 1
rm -f "$TMP"
/etc/init.d/adguardhome restart
sleep 6
if command -v dig >/dev/null 2>&1 && [ -z "$(dig +short +time=3 +tries=1 @127.0.0.1 -p 5353 www.baidu.com A 2>/dev/null)" ]; then
  echo "AdGuard Home did not answer after update, rollback to previous rules"
  cp "$DNS_FILE_PATH.bak" "$DNS_FILE_PATH"
  /etc/init.d/adguardhome restart
  exit 1
fi
echo "updated $LINES lines"
