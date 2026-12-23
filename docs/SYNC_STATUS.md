# PonWrt-AN7581 同步进度记录

> **触发关键词**：`同步最近更新`  
> 当用户发送 `同步最近更新` 时，自动执行以下流程：
> 1. 检查 [wuziwei/ponwrt-AN7581 Releases](https://github.com/wuziwei/ponwrt-AN7581/releases) 最新版本及 HEAD 提交。
> 2. 检查上游 [pbs05/ponwrt](https://github.com/pbs05/ponwrt) 最新 `master` 提交。
> 3. 与本文档「当前已同步版本」对比；若有更新，将差异同步至本地 `config-repo/` 与 `openwrt/`，并验证补丁兼容性。
> 4. 提交并推送 `config-repo/` 到 GitHub（保留本地未提交的个性化配置：`files/etc/config/dhcp`、`files/etc/config/network`、`files/etc/config/pon`）。
> 5. 更新本文档的版本进度与同步历史表。

---

## 当前已同步版本

| 项目 | 版本 / 提交 | 发布时间 (UTC) |
|------|-------------|----------------|
| 参考发行版 (`wuziwei/ponwrt-AN7581`) | **`v2026.12.22-0800`** (`d8a83bf`) | `2026-12-22T08:00:46Z` |
| `wuziwei/ponwrt-AN7581` 底座 (`pbs05/ponwrt`) | `22ef18f` (Linux `6.18.67`) | `2026-12-19T12:53:55Z` |
| 本地 `openwrt/` (`pbs05/ponwrt` `master`) | `c2dec6df` (Linux `6.18.67`) | `2026-12-22T12:32:36Z` |
| `mt76` 驱动基线 (`pbs05/mt76`) | `5971819bec208570ae56cb391b5a9ee3a2d89101` (`PKG_RELEASE:=2`) | `2026-12-19` |
| 上次同步日期 | `2026-12-23` | — |

---

## 同步历史

| 同步日期 | `wuziwei/ponwrt-AN7581` 版本 | 上游 `pbs05/ponwrt` | `config-repo` 提交 | 主要变更摘要 |
|----------|------------------------------|---------------------|--------------------|--------------|
| `2026-12-23` | `v2026.12.22-0800` (`d8a83bf`) | `c2dec6df` (Linux `6.18.67`) | *待推送更新* | 切换底座至 Linux `6.18.67`；精简并更新 13 个 Airoha 补丁（新增 `745`/`746`/`998-07`/`998-08`/`998-14`/`998-15`/`998-16`）；`mt76` 切换至 `pbs05/mt76` `5971819` 并修复 `137` 中 `priv->direct = true` 错位；更新 `ponwrt-net-tuning.sh`（四核全 bank 中断分核、`pon0 gro off`、内存分档缓冲、`honk` cgroup 硬保险丝）；`diy-part1.sh` 增加弹性 `apply_feed_patch` 与移除上游冲突调优脚本；适配 `target-airoha` 补丁 |
| `2026-12-17` | `v2026.12.17-0320` | `f6977f2` (Linux `6.18.60`) | `961593d` | 更新 AN7581 内核/mt76/NPU/PON 补丁、看门狗 28s 上限对齐、`99-ponwrt-optimized.conf` 与 `ponwrt-net-tuning.sh` |

---

## 本次同步明细（`v2026.12.17-0320` → `v2026.12.22-0800`）

### 1. `patches/kernel-airoha/`（13 个定制补丁，适配 Linux `6.18.67`）
- **移除**（已原生合入 `pbs05/ponwrt` `22ef18f` / Linux `6.18.67`）：
  `931`, `932`, `939-01`, `941-01`, `941-02`, `946-04`, `947-lan`, `947-wan`, `948`, `950`, `951-01`, `951-02`, `990-01`, `990-02`, `991`, `992`, `993`, `994`, `995`, `996`, `997`
- **新增 / 重构**：
  - `745-net-pcs-airoha-extend-manual-rx-calib-to-E2-silicon.patch`
  - `746-net-dsa-mt7530-pre-deassert-phy-reset-gpios-before-mdio-scan.patch`
  - `998-07-net-airoha-refuse-HW-programming-on-cross-ingress-L2-collision.patch`
  - `998-08-net-airoha-share-fallback-mac-base-across-gdms.patch`
  - `998-14-net-airoha-fix-ipv6-wed-and-bridge-smac.patch`
  - `998-15-net-airoha-ppe-sync-mtu-and-updmem-across-all-ppes.patch`
  - `998-16-net-airoha-wed-fix-ser-irq-and-wdma-restart.patch`
- **保留（与上游一致）**：
  `940-05`, `940-06`, `952`, `953`, `998-05`, `998-06`

### 2. `package/mt76/`
- `Makefile` 切换至 `pbs05/mt76` `5971819bec208570ae56cb391b5a9ee3a2d89101` (`2026-12-19`, `PKG_RELEASE:=2`)
- **移除**（已原生合入 `pbs05/mt76`）：`131`–`136`, `139`, `140`
- **更新**：
  - `137-mt7915-npu-allow-ser-restart.patch`（修复 `mt7915_npu_start()` 中 `priv->direct = true` 错位）
  - `138-mt7915-backport-upstream-ser-ps-and-reset-fixes.patch`

### 3. `patches/target-airoha/`
- **移除** `02-hg5585f-98k-npu-dtsi.patch`（上游 `pbs05/ponwrt` 已原生集成 HG5585F MT7916 NPU/WED 绑定）
- **更新** `04-an7581-image-98k-npu-pkg.patch`（仅保留 `h3c_hm2004-du` 的 `airoha-en7581-mt7916-npu-firmware`，其余机型上游已自带）
- **验证通过**（均可在 `pbs05/ponwrt` `c2dec6df` 上无冲突 dry-run 应用）：`01`, `03`, `04`, `05`

### 4. 网络调优与构建脚本
- `files/usr/libexec/ponwrt-net-tuning.sh`：
  - 四核全 bank 中断分核（兼容有 Wi-Fi / 无 Wi-Fi 机型）
  - 关闭 `pon0` GRO，避免 `nf_flow_table` PPPoE IPv6 超长聚合包异常
  - 按物理内存动态分档 Socket 缓冲（`256M→2M / 512M→4M / 1G+→8M`）
  - `honk` 父/子 cgroup 设为 `memory.high=max`、`memory.max=288 MiB`（`301989888`）
- `files/etc/sysctl.d/99-ponwrt-optimized.conf`：更新默认缓冲上限 `4MB`、`netdev_max_backlog=4096`、`tcp_mtu_probing=1`、`nf_conntrack_tcp_be_liberal=1` 等，仍保留不覆盖 `sysctl.conf` 无 ZRAM 内存参数的约定
- `files/etc/hotplug.d/net/98-ponwrt-net`：同步注释
- `diy-part1.sh`：
  - 新增弹性 `apply_feed_patch`（feed 补丁在上游已合入或上下文变化时仅告警跳过）
  - `target-airoha` 补丁检查增加 `--batch` 非交互参数
  - 移除上游新增的 `airoha-irq-affinity` 与 `ponwrt-net-tune` 避免与 `ponwrt-net-tuning.sh` 冲突

### 5. `patches/pon_userspace/` 保留说明
- `07-pon-userspace-ctc-preserve-all-vlans.patch` 与 `08-pon-userspace-huawei-omci-me.patch` 保留当前适配 `02-pon-userspace-loid-padding-wire-view.patch`（`loid_field`）的上下文，避免与 `02` 产生 hunk 冲突。

---

## 临时锁定项（下次同步时检查上游适配）

### `feeds/packages` 锁定（保留 `lang/rust`）
- **位置**：`diy-part1.sh`（「锁定 feeds/packages (保留 lang/rust)」段）
- **锁定提交**：`1b1c520da8b5249c6c902e42bf6685c21c5e4d55`（`2026-12-15`，`sing-box: Update to 1.14.9`）
- **原因**：上游 `immortalwrt/packages` 在 commit `3a9f8b5d4`（`rust: remove the Rust toolchain`，`2026-12-16` 随 `ea985e806` 合入）移除了 `lang/rust/`（含 `rust-package.mk` 和 `rust/host`），迁移至 OpenWrt 主线 `include/rust-package.mk` 与 `tools/rust/`。目前以下 3 个第三方 feed 包仍硬编码旧路径和 `PKG_BUILD_DEPENDS:=rust/host`：
  - `feeds/pon_userspace/airoha-pon-daemons/Makefile`
  - `feeds/pon_userspace/airoha-ponctl/Makefile`
  - `feeds/fttr/fttr/Makefile`
- **实现说明**：检测到 `feeds/packages/lang/rust/rust-package.mk` 缺失时，使用 `git reset --hard` 切回 `1b1c520da`（保持 `master` 跟踪 `origin/master`，避免下次 `local-build.sh` 的 `feeds update -a` 因 detached HEAD 报错），并重建 `packages` 索引、安装 `rust`。不影响内核、PON 驱动和 Wi-Fi/NPU 驱动。
- **解除条件（下次更新时检查）**：
  1. 确认 `pbs05/openwrt-pon-userspace` 和 `LazuliKao/openwrt-fttr` 均已改用 `include $(INCLUDE_DIR)/rust-package.mk` 并移除硬编码 `rust/host`；
  2. 确认 `airoha-pon-daemons` 已适配新 `rust-package.mk` 的 `--offline`（提供 vendor 或在 `Build/Configure` 中 `cargo fetch`）；
  3. 确认构建配置已开启 `CONFIG_USE_RUST_TOOLCHAIN=y`（`EXPERIMENTAL=y` 或 `RUST_TOOLCHAINOPTS=y` + `USE_RUST_PREBUILT=y`）。
  满足后即可删除 `diy-part1.sh` 中该锁定段。

---

## 本地未提交个性化配置（同步时默认保留、不覆盖不提交）
- `files/etc/config/dhcp`
- `files/etc/config/network`
- `files/etc/config/pon`
