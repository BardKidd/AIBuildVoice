#!/bin/bash
# 雙擊開啟變聲器（Mac）。第一次會下載 VCClient（約 114 MB），並放入 voices/ 的兩個聲音。
cd "$(dirname "$0")" || exit 1
fail() { echo; echo "失敗：$1"; read -n 1 -s -r -p "按任意鍵關閉"; exit 1; }

URL="https://huggingface.co/wok000/vcclient000/resolve/b03c5379b9a638cf73298641a8048e379befb802/vcclient_std_mac_2.2.2-beta_only_beatrice.zip"
SHA="f3c584ce2b065ede208dd30435e97b1d55a13419821fd66d365fef0293c0c727"

[ "$(uname -m)" = arm64 ] || fail "這個版本的 VCClient 只支援 Apple 晶片（M1 以後）的 Mac。"
if lsof -nP -iTCP:18000 -sTCP:LISTEN -t >/dev/null 2>&1; then fail "變聲器已經在執行，或 18000 連接埠被其他程式用掉了。"; fi

if [ ! -f app/dist/main ]; then
  mkdir -p app
  echo "第一次使用，下載 VCClient……"
  curl -fL --retry 3 -C - -o app/vcclient.zip "$URL" || fail "下載沒有完成，請確認網路後再開一次。"
  [ "$(shasum -a 256 app/vcclient.zip | cut -d' ' -f1)" = "$SHA" ] || { rm -f app/vcclient.zip; fail "下載的檔案不完整，請再開一次。"; }
  unzip -q -o app/vcclient.zip -d app || fail "解壓縮失敗。"
  rm -f app/vcclient.zip
  [ -f app/dist/main ] || fail "找不到 app/dist/main。"
fi

# 放入聲音；已經有的格子不動，保留使用者改過的設定
slot=0
for v in ai-female low-female; do
  d="app/dist/model_dir/$slot"
  if [ ! -e "$d/params.json" ]; then
    mkdir -p "$d/model" && unzip -q -o "voices/$v.zip" -d "$d/model" && cp "voices/$v.zip" "$d/" && cp "voices/$v.json" "$d/params.json" || fail "放入聲音 $v 失敗。"
  fi
  slot=$((slot + 1))
done

cd app/dist || exit 1
xattr -rc main; chmod +x main
echo "變聲器啟動中，約 30 秒到 1 分鐘後會開啟視窗。關掉這個視窗就會結束變聲器。"
./main start --host 127.0.0.1 --port 18000
