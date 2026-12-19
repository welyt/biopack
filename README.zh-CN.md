# BioPack

[使用文档](https://welyt.github.io/biopack/) · [下载](https://github.com/welyt/biopack/releases/latest) · [English](README.md)

BioPack 是一款用于 FASTQ 和 BAM 的无损压缩工具。

- **少占空间**。已经压缩过的 FASTQ.gz 也能进一步压缩。
- **完整保留测序数据**。恢复后，读段、质量值和顺序都与原来一致。
- **按样本取用**。重跑一个样本，无需解压整个项目。
- **沿用原路径**。配置 Bash 后，支持的命令可直接读取归档中的 FASTQ，无需手动解压。

## 快速开始

Linux x86-64。运行前请先检查安装脚本。脚本会核对程序的 SHA-256。

```bash
curl -fsSL https://welyt.github.io/biopack/install.sh -o install.sh
bash install.sh
export PATH="$HOME/.local/bin:$PATH"
```

归档项目，核对原件，再取回一个样本目录。

```bash
biopack pack project/ --self-contained -o project.bp -t 8
biopack verify project.bp --against project/ -t 8
biopack unpack project.bp -p S002 -o restored/ -t 8
```

将 `S002` 换成你的样本目录名。确认恢复成功前请保留原件。

[与其他压缩工具对比](https://welyt.github.io/biopack/#data) ·
[批量归档与恢复](https://welyt.github.io/biopack/lifecycle.html#views) ·
[发布记录](https://github.com/welyt/biopack/releases)

## 许可与支持

[Apache 2.0](LICENSE) · [问题反馈](https://github.com/welyt/biopack/issues) ·
[部署支持](mailto:weliuyuting@qq.com)
