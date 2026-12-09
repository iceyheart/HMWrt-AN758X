# HMWrt CI — Airoha AN758x PON 云编译
> 固件免费开源分享。如果帮你省了事、省了心，欢迎扫码支持一下 ☕ —— 您的每一份心意，都是本ID继续编译、持续更新的动力
>
> <img src="docs/donate.png" alt="赞赏码" width="240"/>

---
基于 P3TERX `Actions-OpenWrt` 模板重构，源码指向 [pbs05/ponwrt](https://github.com/pbs05/ponwrt)（默认分支 `master`），改进pon认证级线路稳定,加强WIFI机型无线能力到完美!
## 支持的机型

| SoC | profile |
|-----|---------|
| AN7581 | `fiberhome_hg5382a` `fiberhome_hg5585f-ct` `fiberhome_hg5585f-cu` `gemtek_xg2010g` `nokia_xg-040g-md-ubi` `nokia_xg-040g-tf-ubi` `unionman_ung00a` `znxt_zn504xg-d` `znxt_zn515xg-d` `H3C_HM2004-du`|
| AN7583 | `nokia_xg-040g-mf` `nokia_xg-040g-mf-ubi` |

configs中适配多机型,其中nokia_xg-040g-md-ubi、nokia_xg-040g-mf-ubi、H3C_HM2004-du 三款机型实机验证.其余机型需自行调整内核文件

## Release 2 个变体

- daeuniverse-nikki 集成clash系最好用的nikki和将dae+honk统一管理的daeuniverse
- bare


### H3C_HM2004-du 机型特别说明

- Fttr组件完善,整合全光组网,支持下挂绝大多数GPON猫，各种FTTR子猫等
- 基于 https://github.com/wuziwei/ponwrt-AN7581 加强WIFI联接稳定性及pon认证

## ☕ 赞赏支持

固件为**免费开源**分享。如果您觉得好用，欢迎扫码支持一杯咖啡。

<img src="docs/donate.png" alt="赞赏码" width="240"/>


