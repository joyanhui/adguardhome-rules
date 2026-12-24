# 本仓库旨在提供一个自动维护的adguardhome的规则

> 规则文件 在 [release_file分支](https://github.com/joyanhui/adguardhome-rules/tree/release_file)

> 使用问题交流请去恩山或[discussions](https://github.com/joyanhui/adguardhome-rules/discussions)

> bug反馈和建议以及公共doh/github proxy分享都可以提[issues](https://github.com/joyanhui/adguardhome-rules/issues)，我会尽快处理.给个star我会很开心.

> PR请尽量通过一次commit提交过来.

> 关于爱快的分流规则请查看我另外的仓库 [[joyanhui/ikuai-bypass]](https://github.com/joyanhui/ikuai-bypass)

## 单adguardhome分流解析

### 安装和启动

这里以opwenwrt主路由的情况为例子，其他环境随便使用docker或者官方的安装命令等都可以正常安装。此文不涵盖相关内容。

非常不建议使用luci-app-adguardhome,不但没必要而且会带来更多困扰。

先确定你的openwrt配置了正确的源，并且没有项目展会用3000端口，然后依次运行下面两行命令

```sh
opkg update #更新软件列表
opkg install adguardhome #安装
/etc/init.d/adguardhome start #启动
/etc/init.d/adguardhome enable #下次开机自动运行
```

### adguardhome 替代路由器自带的Dnsmasq

- 关闭Dnsmasq的dns功能：openwrt web界面：网络>DHCP/DNS>高级设置 `DNS 服务器端口` 默认是53修改为0 即可关闭
- 修改dhcp下发的dns ：openwrt web界面：网络>接口 找到`br-lan` 编辑 一般在这个接口的DHCP服务器的高级设置里面 找到 `DHCP 选项` 添加或者修改一协调`6,192.168.1.1,223.6.6.6` 即给dhcp客户端分配两个dns地址192.168.1.1,223.6.6.6 如果你的 adguardhome的安装ip不是在192.168.1.1那么这里要修改一下

> 如果是爱快直接使用dns代理功能指定到adguardhome即可

### adguardhome 基本配置

访问你运行adguardhome的加端口号 3000，例如:http://192.168.1.1:3000

dns端口就用53,因为上面我们已经把Dnsmasq的dns功能关闭了，所以这里adguard可以占用53端口。 web访问端口不要用80,还是改回3000。

最后配置好管理账号密码以后 进入adg的管理面板

#### adguardhome 基本dns配置

adg的管理面板：设置 > DNS设置

- 上游 DNS 服务器 暂时随便输入一个可用的，不用配置太多，因为后面我们要用配置路径的方式用文件来配置上游dns规则会覆盖掉此处的配置。建议就输入一个 `223.5.5.5`
- 负载均衡/并行请求/最快ip地址 建议选择 并行请求
- Bootstrap DNS 服务器 输入几个公共dns的ip 例如 `123.125.81.6` `223.6.6.6` `119.29.29.29`一行一个，这个是负责解析dot/doh域名的。
- DNS 服务配置 速度限制 建议修改20-100左右，我这里配置为50
- DNS缓存配置 根据自己需求和硬件性能配置我这里配置 缓存大小`1024000` 最小ttl`30` 最大ttl`1800`

> 此时 整个局域网的，包括路由器openwrt自己的dns 均由adguard接管，只是还没有完成分流工作。你可以ping一下你从未访问过的域名看是否可以ping到ip地址。例如：`ping news.163.com` `ping news.163.com` `ping mail.126.com`  `ping news.baidu.com` `ping image.baidu.com`

### adguardhome 配置分流规则

#### adguardhome 分流思路

原理：adguard home支持 `[/example.local/]94.140.14.140: 指定为特定域名的上游服务器；` 这样的规则，那么我们只需要整理对应的域名列表 然后指定对应的上游dns即可。但是在adguard home的管理面部中的上游dns配置这个页面 显然不可能输入上几万个域名。

但是adguard支持直接用文件配置。而我们又可以从Loyalsoldier等大佬的仓库获得一些我们需要的域名清单。虽然格式不符合要求，但是我们可以自己用脚本稍微处理一下让他符合adguard home的格式，再把多个域名清单列表合并到一个里面那就大功告成了。

所以我提供好了 每天会更新的规则文件，你只需要下载回去自己配合一个脚本（后文提供了）。 然后这个脚本 可以用wget下载sed修改，然后添加到计划任务每天运行就可以自动更新了。 规则文件地址是 `https://github.com/joyanhui/adguardhome-rules/tree/release_file`

#### 无辅助上网环境的情况下

你要确定你有办法可以直接方法github的文件，以及有无污染的dns上游可用，建议自己准备一个域名自己从cloudflare自建一个github镜像站和自建一个私有doh.

域名，可以申请免费那些域名。不过建议从阿里云或者cloudflare或者其他地方购买一个。8位数字的xyz域名一年只要几块钱。免费的二级域名比较容易在敏感时期全部被大局域网屏蔽，然后dns托管到cloudflare,开通 cloudflare worker。这个网络很多教程。

- 配置自己的 github代理镜像网址 worker源码 https://github.com/joyanhui/gh-proxy/blob/master/index.js
- 另外一个 推荐 [cfworks_proxy_alot.js](https://github.com/joyanhui/adguardhome-rules/blob/main/cfworks_proxy_alot.js) from[1234567Yang](https://github.com/1234567Yang/cf-proxy-ex/blob/main/_worker.js)
- 配置自己的 doh源码： [cfworks_doh.js](https://github.com/joyanhui/adguardhome-rules/blob/main/cfworks_doh.js) 记得修改里面的?dns-query=

如果你不想折腾可以从网络搜索其他人的，这里提供几个目前可用的

##### github proxy 地址收集

- https://goppx.com/
- github proxy: https://github.akams.cn/
- github proxy: https://ghproxy.net/

##### 无污染的 dns 地址收集

dot因为端口特殊的问题基本都不稳定，doh的话 cloudclare在多数下可用

- https://dns.cloudflare.com/dns-query

#### 创建一个自动更新adguard上游dns规则文件的脚本

直接使用本仓库提供的脚本 [scripts/adguard_upstream_dns_file_update.sh](https://github.com/joyanhui/adguardhome-rules/blob/main/scripts/adguard_upstream_dns_file_update.sh)，把它保存为 `/overlay/data/adguard_upstream_dns_file_update.sh`，然后只改脚本开头的三个变量：

- `RULE_URL`：规则文件的下载地址
- `DOH_URL`：你自己的 doh 完整地址，例如 `https://dns.cloudflare.com/dns-query`
- `DNS_FILE_PATH`：规则文件保存路径，默认 `/overlay/data/adguard_upstream_dns_file.txt`

不要自己改成先删除旧文件再下载的写法。旧写法一旦下载失败，规则文件就会变成空文件，adguardhome 只剩下默认上游，国内网站会大面积解析失败。仓库脚本的顺序是固定的：

1. 先下载到临时文件，下载失败直接退出，旧规则文件不动，也不重启 adguardhome
2. 在临时文件上替换 doh 占位地址，并把 `tls://dot.pub` 换成 dnspod 的 IP 形式 doh `https://120.53.53.53/dns-query`，避免路由器上还有 mihomo 之类劫持 53 端口时，dot.pub 被解析成假地址导致国内域名解析失败
3. 检查新文件行数不少于 `MIN_LINES`（默认 50000，适合 ADG_chinaDirect_WinUpdate_Gfw.txt，换用其他规则文件时按实际行数改），且占位地址已经全部替换掉，检查不过就退出，旧文件不动
4. 全部检查通过后，先把旧文件备份为同名 `.bak`，再用新文件替换，最后才重启 adguardhome

如果你没有自己的私有githubPoryx和doh

- GithubProxy
  - 把 `RULE_URL` 开头的 `https://你的githubProxy代理站地址/` 修改为 `https://goppx.com/`。也可以把 `RULE_URL` 完整更换为
  - `https://joyanhui.github.io/adguardhome-rules/ADG_chinaDirect_WinUpdate_Gfw.txt`
  - `https://gcore.jsdelivr.net/gh/joyanhui/adguardhome-rules@release_file/ADG_chinaDirect_WinUpdate_Gfw.txt`
  - `https://testingcf.jsdelivr.net/gh/joyanhui/adguardhome-rules@release_file/ADG_chinaDirect_WinUpdate_Gfw.txt`
  - `https://cdn.jsdmirror.com/gh/joyanhui/adguardhome-rules@release_file/ADG_chinaDirect_WinUpdate_Gfw.txt`
- 无污染的dns,udp/tcp无可用的，tls不稳定，目前只有cloudflare的多数时间和地区可用。强烈建议自建
  - `DOH_URL` 可以修改为 `https://dns.cloudflare.com/dns-query`

[[joyanhui/adguardhome-rules/tree/release_file]](https://github.com/joyanhui/adguardhome-rules/tree/release_file) 分支中有多个每日自动更新的规则文件，选择其中一个适合你的

你需要根据你的情况修改一下 里面两个地址 以及文件路径。如果不是openwrt还需要修改对应的重启adgurd的命令

运行一次 `sh /overlay/data/adguard_upstream_dns_file_update.sh`,然后自己检查获取到的adguard_upstream_dns_file.txt这个文件是否正常，行数应该在十万行左右，脚本输出也会打印行数。

如果你中间运行出错了，导致dns全部失效，可以先用备份恢复，再重启 adguardhome：

```sh
cp /overlay/data/adguard_upstream_dns_file.txt.bak /overlay/data/adguard_upstream_dns_file.txt
/etc/init.d/adguardhome restart
```

没有备份时，可以执行下面命令恢复dns基本的运行

```sh
printf '114.114.114.114\n223.6.6.6\n' > /overlay/data/adguard_upstream_dns_file.txt
/etc/init.d/adguardhome restart
```

### 添加到计划任务

```sh
chmod +x  /overlay/data/adguard_upstream_dns_file_update.sh
```

然后在openwrt的web管理里面：系统>计划任务 增加一行 本机时间每天早上8点15运行

```sh
15 8 * * *   /overlay/data/adguard_upstream_dns_file_update.sh
```

#### 配置adguard home 的上游dns为规则文件模式

找到你的adguardhome的yaml配置文件。上面按照的是在`/etc/adguardhome.yaml`,如果你不确定可以搜索一下 `find / -name "*uard*ome.yaml"`

编辑这个文件 找到这行 `upstream_dns_file` 修改为

```yaml
upstream_dns_file: /overlay/data/adguard_upstream_dns_file.txt
```

在修改`upstream_dns_file`并重启adguardhome后`upstream_dns` 部分的配置会失效，adguardhome的网页端也可以看到

在修改upstream_dns_file 之前可以先ping一个gfw的域名。例如 `ping google.com`,修改完成后 重启adguardhome ，然后再ping一下看看能否获取正确的ip

### 进阶 adguardhome 搭建自己的doh

本地的adguardhome也可以对外提供 doh。有两种方式 一种是自签证书[[在线生成]](https://www.toolhelper.cn/SSL/SSLGenerate)或者购买一个长期证书。另外一种方式就是配合证书管理和反向代理工具，下面用 lucky来做简单说明。

#### adguardhome 启用doh

在 adguardhome 的设置 加密设置里面 启用加密 HTTPS 端口 配置为一个可用的端口，例如 30443 不要打开https重定向，无意义

DNS-over-TLS 端口 和 DNS-over-QUIC 端口 因为牵扯到证书续签的问题，这里就干脆设置为0,不使用了。

然后 证书内容 粘贴一下随便一个目前可用的域名证书（暂时可用的就ok） 可以从lucky的ssl管理的 映射路径 里面 crt 和key文件里面获取到。

然后保存修改

#### lucky接管 adguardhome的https

lucky web服务正常可用的情况下，添加一个子规则：

- 前端地址 你的域名
- 后端地址 adguardhome 的https地址 例如 https://192.168.1.1:30443
- 忽略后端TLS证书验证 一定要勾选 这样我们就不用关心adguardhome的证书是否可用。

#### doh 测试命令 大全

```sh

dnslookup x.com  https://你的doh域名/你的doh后缀
doggo x.com A AAAA MX  --time @https://你的doh域名/你的doh后缀
doggo x.com  @https://你的doh域名/你的doh后缀

doggo x.com @https://cloudflare-dns.com/dns-query

```

## adguard 广告过滤规则 收集

adguard home广告过滤

```sh
# easylist国际网页
https://easylist-downloads.adblockplus.org/easylist.txt
# easylist国内网页
https://easylist-downloads.adblockplus.org/easylistchina.txt
# easylist-cookis 阻止Cookie标语，GDPR覆盖窗口和其他与隐私相关的通知
https://easylist-downloads.adblockplus.org/easylist-cookie.txt

# anti-AD中文区命中率最高 的广告过滤列表 电视盒子 日志收集、大数据统计
https://gh.leiyanhui.com/https://raw.githubusercontent.com/privacy-protection-tools/anti-AD/master/anti-ad-easylist.txt


```

## 感谢

- [[Loyalsoldier]](github.com/Loyalsoldier)
