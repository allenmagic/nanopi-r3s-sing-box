# nanopi-r3s-sing-box

为 NanoPi R3S（aarch64）构建**精简版 sing-box**，供 `nanopi-r3s-rootfs` 在 rootfs 阶段直接下载。

## 构建标签

默认（Full）：

```text
with_gvisor,with_quic,with_wireguard,with_tailscale,with_cloudflared
```

说明：

- `with_gvisor`：1.14.4 的 Tailscale endpoint 源码标注为 `//go:build with_gvisor`，保留 Tailscale 时必须带；
- 我们的 TUN 使用 `stack: system`，不使用已弃用的 `gvisor`/`mixed` TUN 栈；
- `with_quic`：QUIC / Cloudflared；
- `with_wireguard`：WireGuard endpoint；
- `with_tailscale`：Tailscale / Headscale endpoint；
- `with_cloudflared`：Cloudflare Tunnel inbound（kit/img 的 sing-box 镜像已用 `cf-in` 接入）。

不包含：`with_utls`、`with_acme`、`with_clash_api`、`with_dhcp`、`with_naive_outbound`、`with_usbip`、`with_openvpn`、`with_openconnect`、`with_ccm`、`with_ocm`。

产物：

```text
56 MB  ARM aarch64  statically linked  CGO: disabled
```

纯 Go 静态单文件，Alpine（musl）和 glibc 发行版通用。

## 手动构建（GitHub Actions）

Actions → `Build Router sing-box` → Run workflow：

| Input | 默认 |
|---|---|
| `version` | `1.14.4` |
| `tags` | `with_gvisor,with_quic,with_wireguard,with_tailscale,with_cloudflared` |

生成 Release：

```text
tag:   sing-box-router-v<version>
asset: sing-box-router-linux-arm64
       sing-box-router-linux-arm64.sha256
```

同版本重复构建会覆盖同名资产（`overwrite_files: true`）。

## 本地构建

```bash
# 可选：国内网络
export GOPROXY=https://goproxy.cn,direct

./build.sh                 # 默认 v1.14.4 + Full 标签
./build.sh 1.14.4          # 指定版本
./build.sh 1.14.4 "with_quic,with_wireguard,with_cloudflared"  # Lite（无 Tailscale）
```

产物：`./sing-box-router-linux-arm64`。

## rootfs 引用方式

`nanopi-r3s-rootfs` 的 `distros/*/package.list`：

```text
[dl@https://github.com/allenmagic/nanopi-r3s-sing-box/releases/download/sing-box-router-v1.14.4/sing-box-router-linux-arm64] sing-box
```

## 注意

- 这个仓库的构建频率很低，按需手动触发即可；
- 升级 sing-box 版本后，需要同步更新 rootfs `package.list` 中的 Release URL；
- 如果以后不再需要 Tailscale，可去掉 `with_gvisor,with_tailscale`，体积从 56 MB 降到约 40 MB。
