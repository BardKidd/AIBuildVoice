# AIBuildVoice

兩個可以即時變聲的 Beatrice 2 聲音，並附 AI女聲 的完整訓練資料。

## 兩個聲音

| 名稱 | 檔案 | 預設音高 | 說明 |
| --- | --- | --- | --- |
| AI女聲 | `voices/ai-female.zip` | +11 | 用 VoxCPM2 設計的合成聲音，不是真人 |
| 低女聲+空間感 | `voices/low-female.zip` | +13 | 用 Common Voice 25 zh-TW 的真人志願者錄音訓練，只提供模型，不附錄音 |

## 直接使用（Mac，Apple 晶片）

1. 下載本專案：
   ```bash
   git clone https://github.com/BardKidd/AIBuildVoice.git
   ```
2. 打開資料夾，雙擊「`開啟變聲器.command`」。第一次執行會自動下載 VCClient（約 114 MB），啟動約需 30 秒到 1 分鐘。
3. 視窗開啟後，選聲音、選 Input（麥克風）、選 Output（輸出裝置），再按 Start 即可開始變聲。關掉終端機視窗就會結束變聲器。

如果是從網頁直接下載 ZIP 而不是用 `git clone`，macOS 可能會擋住不讓開，請到「系統設定 > 隱私權與安全性」按「強制打開」。

如果要把變聲後的聲音傳給 Discord 或 Zoom 用，需要另外安裝 BlackHole 2ch 虛擬音效卡：變聲器的 Output 選 BlackHole 2ch，Discord 或 Zoom 裡面的麥克風也選 BlackHole 2ch。

## Windows

到 https://huggingface.co/wok000/vcclient000 下載 `vcclient_std_win_2.2.2-beta_only_beatrice.zip`，解壓縮啟動後，把 `voices/` 資料夾裡的 `.zip` 檔案匯入，再自己設定音高與參數。

註：這個方法沒有實測過。

## 調整

- 預設音高是照聲音偏低的男生（平均約 121 Hz）設定的。本身聲音比較高的人請把音高調低；女生可以從 0 附近開始試。
- 變聲只改音色與音高，語調、咬字和句尾習慣還是會跟著講話的人。
- `VQ Neighbor Count` 請設為 `0`。

## 自己訓練

環境需求：
- NVIDIA 顯示卡（預設設定約使用 9 GB 顯示記憶體）
- Linux 或 Windows 的 WSL2
- 先安裝好 `uv`

在專案資料夾執行：

```bash
./train.sh
```

第一次執行會自動下載訓練程式與預訓練模型（約 440 MB）並安裝 Python 套件（約 6.5 GB）。以 RTX 5060 Ti 跑預設的 10000 步，大約需要 1 小時 40 分。如果中途關掉或中斷，再執行一次 `./train.sh` 會接著上次存檔的進度繼續練（每 2000 步存一次）。

調整訓練參數的寫法：
- 顯示卡記憶體較小時：`BATCH_SIZE=4 ./train.sh`
- 修改訓練步數：`STEPS=15000 ./train.sh`

訓練完成後會產生 `output/my_voice.zip`，直接匯入 VCClient 就能用。

如果要換成別的聲音：把 `data/sweet` 換成 `data/名字` 資料夾，裡面放同一個人的錄音檔（`.wav` 或 `.flac`）。請先取得錄音者本人同意，錄音建議總長 20 分鐘以上、自然的聊天語氣、安靜沒有雜音。開始前先把舊的 `output/` 資料夾移走或改名，否則會接著練上一個聲音。

## 資料內容

- `data/sweet/`：共 187 句錄音，總長 25.4 分鐘，格式為 48 kHz 單聲道 FLAC。句子文字由 Gemini 撰寫，錄音由 VoxCPM2 產生，並用語音辨識剔除念錯較多的句子，裡面可能仍有少量錯字。
- `metadata.csv`：逐字稿與秒數清單，欄位為 `file_name,text,seconds`。
- `reference/`：AI女聲的聲音原型（`reference.flac`）和對應文字（`reference.txt`），可以用在其他支援參考音檔的語音合成工具。

## 使用限制

- 不要拿來冒充別人、詐騙或騷擾。
- 不要嘗試找出低女聲的原聲是誰。
- 公開使用時，請說明這是 AI 或變聲。

## 授權與致謝

本專案依 [LICENSE](LICENSE) 分成三部分授權：
1. 程式（`train.sh`、`開啟變聲器.command`）：MIT License。
2. AI女聲的錄音、逐字稿和模型（`data/`、`reference/`、`metadata.csv`、`voices/ai-female.*`）：CC BY 4.0。
3. 低女聲模型（`voices/low-female.*`）：CC0 1.0。

致謝：
- [Beatrice Trainer](https://huggingface.co/fierce-cats/beatrice-trainer)（MIT）
- [VCClient](https://github.com/w-okada/voice-changer)
- [VoxCPM2](https://huggingface.co/openbmb/VoxCPM2)（Apache-2.0）
- [Common Voice 25 zh-TW 資料集](https://huggingface.co/datasets/JacobLinCool/common_voice_25_zh-TW_taiwan_accent)（CC0）
