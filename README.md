# linux-sm7150-tools

SM7150 (EEBBK S6/H130) mainline bring-up 需要的四个用户态服务，交叉编译到 aarch64。

| 组件 | 作用 | 我们的修改 |
|---|---|---|
| `qrtr` | QRTR 库与 `qrtr-lookup` | 无 |
| `rmtfs` | Modem EFS（modemst1/2、fsc、fsg） | 去掉 libudev，直接读 `/sys/class/rmtfs/...` 的 `phys_addr`/`size` |
| `tqftpserv` | Modem 内部 TFTP（取 `wlanmdsp.mbn`、写 `server_check.txt`） | 关闭 xz/zstd 依赖 |
| `pd-mapper` | servreg 服务注册表（回答 `kernel/elf_loader`） | 使用内核 `CONFIG_QCOM_PD_MAPPER` 时**不需要**运行它；本仓库保留用户态版本备用 |

## 预编译

`bin/` 下是已经在设备上验证过的 aarch64 二进制：

```text
rmtfs  tqftpserv  pd-mapper  qrtr-lookup  libqrtr.so.1.2
```

部署：

```sh
install -m755 bin/rmtfs bin/tqftpserv bin/qrtr-lookup /usr/local/bin/
install -m644 bin/libqrtr.so.1.2 /usr/local/lib/
ln -sf libqrtr.so.1.2 /usr/local/lib/libqrtr.so.1
ldconfig
```

## 服务启动顺序（关键）

```text
systemd-modules-load
  └─ rmtfs            （需要 /dev/qcom_rmtfs_mem1，即 remoteproc 已注册）
  └─ tqftpserv
       └─ modem-start （写 remoteproc1/state = start）
            └─ wifi-reload （重新加载 ath10k_snoc）
```

`systemd/` 下的单元已按此顺序配置。

## 交叉编译

```sh
./scripts/build.sh /path/to/sysroot-prefix
```

需要 `aarch64-linux-gnu-gcc`。脚本会依次构建 qrtr、rmtfs、tqftpserv、pd-mapper。

## 许可

各组件沿用其原始许可（BSD-3-Clause / GPL-2.0）。
