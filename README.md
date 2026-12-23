## 规则文件清单
- ADG_chinaDirect_WinUpdate_Gfw.txt 只适合性能尚可的设备：使用dnspod的doh解析国内可直链域名和win更新域名，使用指定的doh解析gfw域名，未配置的使用后续可用的doh域名。也是我自己用在RAX3000M(1G+32G)的规则文件。
- ADG_Only_Gfw.txt 通用性好：使用指定的doh解析gfw的域名，使用其他dns解析其他域名


- ADG_hongguo_filter.txt 红果等国内App广告过滤规则，定时同步上游 abclq/home-dns-adblock 原样复制，不手工维护
