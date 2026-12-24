#!/usr/bin/env bash
# 一鍵訓練 Beatrice 2 變聲模型（Linux 或 Windows 的 WSL2，需要 NVIDIA 顯示卡）
#   ./train.sh                 照預設訓練 10000 步；中斷後再執行一次會接著練
#   BATCH_SIZE=4 ./train.sh    顯示卡記憶體不夠時用
#   STEPS=15000 ./train.sh     改訓練步數
set -euo pipefail
cd "$(dirname "$0")"
REV=f34836de014b86956096878aecb8d3b17feaaa0b   # beatrice-trainer 2.0.0-rc.0

command -v uv >/dev/null || { echo "找不到 uv。安裝方法：https://docs.astral.sh/uv/getting-started/installation/"; exit 1; }
command -v nvidia-smi >/dev/null || { echo "找不到 NVIDIA 顯示卡驅動程式（nvidia-smi）。"; exit 1; }

if [ ! -f trainer/.ready ]; then
  echo "== 下載訓練程式和預訓練模型（約 440 MB）"
  uvx --from huggingface_hub hf download fierce-cats/beatrice-trainer --revision "$REV" --local-dir trainer
  touch trainer/.ready
fi
mkdir -p trainer/.git   # 訓練程式靠 .git 資料夾找自己的位置，沒有的話會找到本專案
echo "== 安裝 Python 套件（第一次約 6.5 GB）"
(cd trainer && uv sync --python 3.12 --extra cu128)
# pyworld 需要 pkg_resources，新版 setuptools 已經拿掉
uv pip install --python trainer/.venv "setuptools<81"

mkdir -p output
PY="$PWD/trainer/.venv/bin/python"
"$PY" - "${BATCH_SIZE:-8}" "${STEPS:-10000}" <<'P'
import json, sys
c = json.load(open("trainer/assets/default_config.json"))
c["batch_size"], c["n_steps"] = int(sys.argv[1]), int(sys.argv[2])
json.dump(c, open("output/train_config.json", "w"), indent=4)
P

RESUME=""
[ -f output/checkpoint_latest.pt.gz ] && RESUME="-r" && echo "== 接著上次的進度"
echo "== 開始訓練"
(cd trainer && "$PY" -W ignore beatrice_trainer -d ../data -o ../output -c ../output/train_config.json $RESUME)

"$PY" - <<'P'
import glob, os, shutil
d = sorted(glob.glob("output/paraphernalia_*"))[-1]
shutil.make_archive("output/my_voice", "zip", "output", os.path.basename(d))
print("== 完成。把 output/my_voice.zip 匯入 VCClient 就能用（來源：%s）" % d)
P
