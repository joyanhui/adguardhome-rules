## 规则文件清单
- ADG_chinaDirect_WinUpdate_Gfw.txt 只适合性能尚可的设备：使用dnspod的doh（https://120.53.53.53/dns-query，IP形式，不依赖域名解析）解析国内可直链域名和win更新域名，使用指定的doh解析gfw域名，未配置的使用后续可用的doh域名。也是我自己用在RAX3000M(1G+32G)的规则文件。
- ADG_Only_Gfw.txt 通用性好：使用指定的doh解析gfw的域名，使用其他dns解析其他域名
- ADG_hongguo_filter.txt 红果/番茄/抖音等国内App广告过滤规则，由 sync-hongguo-filter 工作流单独同步，不要手动删除

自动更新脚本见 main 分支 scripts/adguard_upstream_dns_file_update.sh。不要先删除旧规则文件再下载，下载失败会让规则文件变空、国内网站解析失败；脚本会先下载到临时文件、检查行数通过后再替换。

