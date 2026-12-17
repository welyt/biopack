# BioPack · FASTQ 与 BAM 无损压缩

**WGS 双端 FASTQ 有参压缩实测 34.14×。** 读名、碱基、质量值和双端顺序完整保留。在自己的 Linux 服务器上完成归档和校验，测序数据无需上传。

[一键安装](#一键安装) · [估算存储收益](https://welyt.github.io/biopack-releases/#estimate) · [申请商业报价](https://welyt.github.io/biopack-releases/#commercial) · [English](README.md)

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

建议先用一组有代表性的双端文件验证。[查看实测说明](https://welyt.github.io/biopack-releases/wgs.html) · [下载 Linux 版](https://github.com/welyt/biopack-releases/releases/latest)

## 一键安装

Linux x86-64 静态单文件版，无需系统 glibc、Python、Conda 或 sudo。

```bash
bash -o pipefail -c 'curl -fsSL https://welyt.github.io/biopack-releases/install.sh | bash' && export PATH="$HOME/.local/bin:$PATH"
```

安装器校验 SHA-256，保留已安装的 3.0.0 和 4.0.0 读取程序。离线环境可从 [biopack + SHA256SUMS](https://github.com/welyt/biopack-releases/releases/tag/v4.17.0) 下载，核验后执行。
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

静态主程序已内置分桶和模板训练。两个压缩包均附带独立恢复程序 biounpack，可恢复普通单文件和双端归档的逻辑内容。分桶归档、组合归档和 gzip 输出请使用主程序。原地迁移需要完整工具包。原地迁移只适用于专用双端目录和经验证的动态链接读取程序，需通过 biopack-job 运行，可能短暂中断访问。先演练回滚。

保留匹配参考。恢复后的 gzip/BGZF 容器字节可能不同。此版本不提供系统挂载、S3 或加密。

## 授权

**学术免费**。教学和学术研究直接下载，无需申请。

**计划批量部署？** 如需另签付费商业授权或服务协议，请[邮件询价](mailto:weliuyuting@qq.com?subject=BioPack%20商业授权申请)。向 weliuyuting@qq.com 说明文件格式、部署环境和迁移验收要求即可，无需发送样本。

已发布的 4.17.0 仍适用 [Apache 2.0](LICENSE)，按该许可商用无需另付授权费。

[反馈问题](https://github.com/welyt/biopack-releases/issues)时请提供版本、系统和脱敏的复现步骤。请勿发送测序数据、密钥或敏感路径。

## 4.17 离线交接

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
