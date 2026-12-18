# BioPack · Linux 上的 FASTQ 无损压缩与 BAM 归档

[一键安装](#一键安装) · [估算存储收益](https://welyt.github.io/biopack/#estimate) · [申请商业报价](https://welyt.github.io/biopack/#commercial) · [English](README.md)

BioPack 是 NGS 数据存储优化与生命周期管理平台。可在自己的 Linux 服务器上进行双端 FASTQ 有参或无参压缩、BAM 批量归档和恢复校验。
[使用中心](https://welyt.github.io/biopack/lifecycle.html) · [本地审计报告](https://welyt.github.io/biopack/lifecycle.html#review)

## 设计理念

**极致压缩，照常使用，随时恢复。**

样本归档几个月后，分析人员可能还要用原来的脚本重跑一次。我们希望通过透明访问，让脚本沿用熟悉的文件路径，减少迁移时的改动。

压缩率、速度和资源效率决定归档成本。能否放心迁移，还要看恢复是否简单、结果能否核验。用 BioPack 6.2 迁移时，可以先保留原件，试恢复一个样本并核对内容，再逐步扩大范围。有参归档请一并保存匹配的参考序列。

**6.1 实测**　对比 6.0.0，打包至视图可读提速 **2.16×**，
依次读取双端提速 **1.77×**。归档等大，读取峰值内存从 0.77 增至 3.10 GiB。
五组无参 FASTQ 各 800 万对，交替测试两轮，以合计时间计算。
[测试方法与适用范围](https://welyt.github.io/biopack/lifecycle.html#view-measurements)

## 6.2 新功能

混合项目可以先预览，再按路径恢复单个样本。请用新路径试用，
切换视图前暂停读写，并保留原件。目录中的 BAM 和索引按原字节恢复。
FASTQ.gz 默认核对解压内容。需要原始 gzip 字节时，目录打包加 `--fast`。

本地参考库中的 `human` 对应 T2T-CHM13v2.0（UCSC hs1）。
程序下载不含参考和索引。普通混合目录满足条件时会尝试本地 human，
可用 `--self-contained` 保证独立恢复。请用 `info` 查看
`restore_reference.required`，需要时保留内容精确匹配的参考。

默认启用有参和内嵌模板的字段压缩优化，复用匹配的参考索引。
双端 FASTQ 可以再试压一次，减少 RNA 等文库误选有参的情况。
这可能增加打包时间，收益随文库而异。

```bash
biopack pack project/ --view-dir preview/ --self-contained -o project.bp -t 8
biopack info project.bp --json
biopack unpack project.bp -p S001 -o restored/ -t 8
```

## 快速上手

安装 6.2.0 后，运行合成演练，打开 `demo/index.html` 查看归档和恢复结果。

```bash
biopack doctor --demo -t 8 -o demo
```

运行 `biopack server` 启动内置网页。远程连接时，在个人电脑上执行
终端打印的 SSH 转发命令，打开提示中的浏览器地址，再粘贴所需角色的密钥。
只监听回环地址。无需 Python、独立数据库或 VS Code。

[6.2 下载页](https://github.com/welyt/biopack/releases/tag/v6.2.0) 仅提供三个附件。
日常使用下载 `biopack`，内含管理网页和完整恢复功能。
`biounpack` 用于独立解码和项目按路径恢复。
`SHA256SUMS` 用于核对程序。
[使用指南、样本表和流程模板](https://welyt.github.io/biopack/lifecycle.html#production)
可独立下载。

```bash
biopack pack demo/reads -o project.bp --verify -t 8
biopack info project.bp --tree
biopack unpack project.bp -p demo_R1.fastq.gz -o copy.fastq.gz -t 8
biopack pack demo/reads --split -o library -t 8
biopack verify library --audit -t 8
```

目录默认生成一个归档。需要按样本分别归档时使用 `--split`。
用 `-p` 选择文件、目录或带引号的通配符。

## 直接读取压缩后的 FASTQ

在 Bash 中安装可选的透明读取功能。当前终端立即生效，
之后读取 `~/.bashrc` 的新终端会自动加载。
仅在专用目录中用一对 FASTQ.gz 副本试用。切换前暂停读写。

```bash
curl -fsSL https://welyt.github.io/biopack/install.sh -o install.sh
source ./install.sh --views
biopack pack /data/S001 --view -t 8 -o /archive/S001.bp
biopack doctor --view /archive/S001.bp
zcat /data/S001/S001_R1.fastq.gz | head
seqkit stats /data/S001/*.fastq.gz
biopack unpack /archive/S001.bp --restore -t 8
```

已有普通双端归档和同名原件，可用 `biopack pack R1.fq.gz R2.fq.gz --view-dir live --reuse -o existing.bp`
核对内容并补建视图。分桶归档不支持该操作。新视图按需生成 Stored gzip，
逻辑流可能变大。常规解包仍使用压缩 gzip。上面的 doctor 只探测两端开头。
完整离线校验使用 `biounpack existing.bp --check -t 8`，有参归档加 `-r` 指定精确参考。

默认保留原件用于回滚，不释放原件空间。请保留归档、视图链接和状态目录。
仅对已配置的 Bash 命令和显式传入的文件路径自动生效。请先验证下游工具。
[配置、限制及卸载](https://welyt.github.io/biopack/lifecycle.html#views)



我们的目标是打造**最好的 NGS 数据压缩软件**。

## 4.17.0 同输入实测

| BioPack 模式 | 对照 | 双方通过 | 归档缩小 | 压缩速度 | 恢复速度 |
|---|---|---:|---:|---:|---:|
| **强制有参** | Qzip | 6/9 | **27.93%** | **2.29×** | **2.48×** |
| 有参 Auto | Qzip | 6/9 | 27.93% | 1.67× | 2.41× |
| **无参 Auto** | SPRING2 | 14/14 | **9.03%** | **4.39×** | 1.33× |
| 无参 Auto | Qzip | 13/14 | 26.58% | 1.12× | **5.06×** |
| 无参 Auto | DSRC | 14/14 | 51.77% | 0.40× | 0.33× |
| 无参 Auto | Zstd | 14/14 | 61.91% | 0.40× | 0.40× |

相同 8 CPU、64 GiB，BioPack L1、32 MiB、`-t 8`。按双方通过组的归档和
墙钟总量计算，速度大于 1 表示 BioPack 更快。恢复输出原文。
有参 6 组归档合计从 2.600 GB 降至 1.874 GB，未计参考和索引。
BioPack 无参 14 组、有参 9 组均通过。Qzip 三组有参压缩退出，一组
无参恢复摘要不符。DSRC 和 Zstd 更快。单轮项目测试，缓存未控制。

[全部模式与条件](https://welyt.github.io/biopack/#data) · [下载汇总 CSV](docs/fastq-4.17.csv) · [咨询批量迁移与验收](https://welyt.github.io/biopack/#commercial)

**先试压，再迁移，交接时独立复核。** 用 `estimate` 估算占用和成本，
`batch` 批量配对并重试，`migrate` 保留原件并生成清单，`recovery`
导出离线交接包。下方附可直接运行的示例。

## 压完之后，谁来管迁移和恢复？

对照各工具公开命令行文档。— 表示所列资料未说明同等内置流程，其他版本或外部脚本可能实现。功能文档可能与计时版本不同。

| 任务 | BioPack 4.17 | SPRING2 | Qzip | DSRC | Zstd | samtools |
|---|---|---|---|---|---|---|
| 无参 FASTQ | 双端归档 | 双端及多路 | 多文件 | 单文件 | 通用字节流 | — |
| 参考辅助压缩 | FASTQ / BAM | — | FASTQ | — | — | CRAM |
| 完整性检查 | 逐端对照原件 | 通道 CRC32 | valid --deep | 可选块 CRC32 | zstd -t | 头尾快检 |
| 局部读取 | FASTQ 读段范围 | — | — | — | — | 索引坐标区间 |
| 试压与成本报告 | estimate · HTML | — | — | — | — | — |
| 保留原件并生成核验清单 | migrate · migration-check | — | — | — | — | — |
| 配对、重试与缺失审计 | batch --audit | — | — | — | — | — |
| 交付恢复包并核验 | recovery · recovery-check | — | — | — | — | — |
| 原路径读取与回滚 | 可选工具包¹ | — | — | — | — | — |

¹ 原路径访问需完整工具包、专用双端目录和兼容的动态链接程序，通过 biopack-job 启动。保留备份，先演练回滚。恢复有参归档须保存匹配参考，分桶归档须保存完整主程序。

[SPRING2](https://spring2.readthedocs.io/en/latest/user/DECOMPRESSION/) · [Qzip](https://github.com/NGDC-GSA/Qzip) · [DSRC](https://github.com/refresh-bio/DSRC) · [Zstd](https://github.com/facebook/zstd/blob/v1.5.4/programs/zstd.1) · [samtools](https://www.htslib.org/doc/samtools-view.html) · [quickcheck](https://www.htslib.org/doc/samtools-quickcheck.html)

## 4.17 更新

双端 FASTQ 的字典训练、质量编码和适用的参考试压可并行执行。
内部计算预算随线程数伸缩，例如 `-t 8` 对应 16 个计算线程的预算。
比较版本时请保持相同的 CPU 配额。

```bash
biopack pack -t 8 -o reads.bp R1.fastq.gz R2.fastq.gz
biopack verify -t 8 --against R1.fastq.gz --against R2.fastq.gz reads.bp
```

Auto 根据双端采样选择自包含编码。提供 `--reference genome.fa` 后，
对适用的输入自动比较有参和无参 Auto 的预估体积与耗时。前缀可能
无法代表整份数据。空间有限或优先考虑速度时，可用 `--mode fast`。
有参 FASTQ 和 BAM 可用 `--size-first` 尝试更小的字段编码。

Auto 可能需要数十 GiB 内存及临时空间。请保留完整的 `biopack`
主程序用于分桶归档恢复，并保管归档依赖的外部参考。可通过
`--report run.json` 查看实际选择和恢复要求。

## WGS 实测

| 归档方式 | 压缩倍数 | 适用场景 |
|---|---:|---|
| 有参 FASTQ | **34.14×** | 团队统一管理参考，恢复时能提供匹配版本。 |
| 无参 FASTQ | **14.96×** | 跨团队交付或长期保存，恢复无需外部参考。 |
| 有参 BAM | **4.42×** | 已完成比对，需要保留 BAM 头部和全部记录。 |

以上为 BioPack 3.0 在同一 WGS 文库上的实测。两项 FASTQ 均按同一批双端原文计算，BAM 按该文库派生子集的原 BAM 文件计算。均不计外部参考与索引，其他文库的结果可能不同。

**完整恢复已核验。** 双端 FASTQ 解压后的 SHA-256、字节数、记录数逐端一致，BAM 解压后的内容逐字节一致。重建的 gzip 或 BGZF 容器字节可能变化。

建议先用一组有代表性的双端文件验证。[查看实测说明](https://welyt.github.io/biopack/wgs.html) · [下载 Linux 版](https://github.com/welyt/biopack/releases/latest)

## 一键安装

Linux x86-64 静态单文件版，无需系统 glibc、Python、Conda 或 sudo。

```bash
bash -o pipefail -c 'curl -fsSL https://welyt.github.io/biopack/install.sh | bash' && export PATH="$HOME/.local/bin:$PATH"
```

安装器校验 SHA-256，保留已安装的 3.0.0、4.x、5.x 和旧版 6.x 读取程序。离线环境可从 [biopack + SHA256SUMS](https://github.com/welyt/biopack/releases/tag/v6.2.0) 下载，核验后执行。
```bash
sha256sum --ignore-missing -c SHA256SUMS && chmod +x biopack && ./biopack --version
```

## 从试压到迁移

```bash
biopack estimate -t 8 R1.fastq.gz R2.fastq.gz --html-report estimate.html
biopack migrate -t 8 R1.fastq.gz R2.fastq.gz --archive sample.bp --dry-run
biopack migrate -t 8 R1.fastq.gz R2.fastq.gz --archive sample.bp
biopack migration-check sample.bp.verified.json
biopack recovery -t 8 sample.bp -o reader-kit
biopack unpack -t 8 --raw -o restored sample.bp
```

试压按前缀推算。加上 `--reference genome.fa` 可对照有参和无参结果。加上 `--timing-from prior.json` 可使用同一机器同类文库的 4.17 版 `pack --json` 实测速度。迁移默认保留原件，核对后生成清单。独立恢复成功前请保留原件。归档、恢复包和可信校验值应分别保存。

## 批量归档

```bash
biopack batch -t 8 reads -o archives --dry-run
biopack batch -t 8 reads -o archives --jobs 2 --retries 1
biopack batch -t 8 reads -o archives --audit
```

使用独立目录，支持 R1/R2、R1_001/R2_001 配对及 BAM。重跑会复核已完成项目。缺失配对、符号链接或校验失败时返回非零退出码。

## 可选组件与限制

内置透明读取组件面向 Linux x86-64。视图管理和回滚请使用主程序。

保留匹配参考。恢复后的 gzip/BGZF 容器字节可能不同。此版本不提供系统挂载、S3 或加密。

## 授权

**学术免费**。教学和学术研究直接下载，无需申请。

**计划批量部署？** 如需另签付费商业授权或服务协议，请[邮件询价](mailto:weliuyuting@qq.com?subject=BioPack%20商业授权申请)。向 weliuyuting@qq.com 说明文件格式、部署环境和迁移验收要求即可，无需发送样本。

已发布的 6.2.0 仍适用 [Apache 2.0](LICENSE)，按该许可商用无需另付授权费。

[反馈问题](https://github.com/welyt/biopack/issues)时请提供版本、系统和脱敏的复现步骤。请勿发送测序数据、密钥或敏感路径。

## 6.1 离线交接

```bash
biopack recovery -t 8 reads.bp --include-archive -o portable
biopack recovery-check -t 8 portable --trusted-sha256 DIGEST --verify
```

单独保存创建时输出的 SHA256SUMS 摘要。接收端将 DIGEST 替换为
该可信摘要，使用已安装的可信程序校验。归档依赖外部参考时，创建
恢复包需加 --reference 并提供匹配的 FASTA。便携包包含数据全本，
请妥善保管。未随包复制归档时，检查时用 --archive 指定独立归档。

成本估算可用 estimate --months 36 --migration-cost 100。
批量任务可加 --summary run.json，清单需位于输入和输出目录之外。
跨块序列复用可用 list reads.bp --redundancy 250000 --json 试算。

[第三方许可及声明](https://welyt.github.io/biopack/THIRD-PARTY.txt)
