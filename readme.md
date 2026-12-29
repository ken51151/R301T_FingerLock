# FingerLock｜STM8S103F2P6 指紋鎖

- `stm8_v2` 分支記錄 STM8 搭配 R301T 的低功耗重構方案。觸摸喚醒 MCU 後才開啟指紋主電源，辨識成功後短暫閉合電話開門迴路的 COM、NO 乾接點。
- **草案階段，整機尚未驗證。** 原始程式與 `data/` 舊圖仍對應舊硬體。新版更換了觸摸腳位，指紋電源控制極性也已反轉，請勿直接使用舊韌體測試新接線。
- 本專案使用SDCC進行編譯開發，已將相關函示庫引入，可進行單機編譯。

## 開發流程

### R301T 指紋辨識

適用於舊款 R301T，主電源由 PD2 低有效控制 S8550，TOUCH 獨立供電。確認模組 RXD 可接受 MCU 的 TX 高電位，並確認模組 TXD 高電位符合 MCU 輸入規格後再使用。PD3（AIN4）經串聯電阻接電池正極，關閉內部上拉及 Schmitt Trigger。

上電時先放開感應面，等候 700 ms 後檢查電量再進入 HALT。PD4 下降沿喚醒，10 ms 和 20 ms 後皆為低才開啟指紋主電源。請保持按壓至顯示結果，放開再觸摸可重新辨識。

R301T 上電 500 ms 後，以 57600 bps、8N1、地址 FFFFFFFF 依序取像（0x01）、產生特徵至緩衝區 1（0x02）、搜尋既有指紋（0x04）。沿用舊版 0x06A0 筆的搜尋範圍，包含編號 0 至 1695。一般指紋只開門，編號 0 的管理員指紋開門後自動進入新增模式。

| 燈號 | 含義 |
|---|---|
| 開機綠燈同步三段上升音 | 2000、2400、2800 Hz，依序播放 120、150、300 ms。熄燈後再等 130 ms 檢查電量，不開門 |
| 紅藍交替 5 輪 | 低電量時先熄燈靜音 300 ms，再於紅燈時由 3400 降到 1600 Hz，每 10 ms 降 60 Hz，藍燈無聲 150 ms。含開頭間隔共約 2.6 秒 |
| 確認觸摸後亮綠燈 | 喚醒後第 10 ms 和第 20 ms 都偵測到按壓才亮綠燈，再開啟指紋主電源。取像、特徵提取、搜尋每成功一步，綠燈熄滅 20 ms 再亮。請保持按壓至開門或紅燈提示 |
| 綠燈 1 秒 | 命中有效編號後呼叫 `open_door(300)` 一次。繼電器釋放 150 ms 後播放 2400 Hz 100 ms、3200 Hz 230 ms，再等 220 ms |
| 紅燈同步短嗶 1、2、3 次 | 1 次為取像失敗或取像前手指離開，2 次為特徵提取失敗，3 次為搜尋未命中（0x09）。由 2200 Hz 起，每聲降 150 Hz，每次 120 ms，間隔 120 ms，不開門 |
| 紅燈同步雙頻交替 1.2 秒 | 一般辨識時 UART 逾時、封包異常或模組回報收包錯誤，2800、1800 Hz 各 150 ms，重複 4 輪，不開門 |
| 紅燈 1 秒，無聲 | 其他搜尋錯誤，不開門 |

每次辨識只執行一輪。顯示結果前停止 UART，讓 PD5、PD6 回到浮接輸入並關閉指紋主電源。待機時關閉 PD5、PD6 數位輸入級，喚醒後恢復。

### 新增指紋

1. 使用編號 0 的管理員指紋，等到開門後再放開。指紋模組重新上電並確認空位後，藍燈亮起，播放 2200、2800、2200 Hz 各 100 ms。等提示音結束再開始錄入。若只要開門，請讓感應面保持空白直到藍燈熄滅。
2. 用同一根要新增的手指反覆按壓，每次聽到 70 ms 短嗶才放開。第一聲 2000 Hz，每成功一次升高 100 Hz，第 15 聲為 3400 Hz。每輪必須先放開再觸摸，按住不放只算一次。第一筆存入緩衝區 1，後續存入緩衝區 2，與前面累積的特徵比對及合併成功才計數。
3. 累計成功 15 次後寫入一筆模板。模組確認寫入後，藍燈搭配四段上升音，2000、2400、2800、3400 Hz 分別播放 80、120、160、360 ms。結束後關閉模組、檢查電量並進入 HALT。新增過程不再觸發繼電器。

每輪約 5 秒內未完成放開再觸摸，就取消本次新增，不儲存部分結果。錄入期間紅燈搭配 1、2、3、4、5 聲分別表示取像、產生特徵、比對、合併或儲存失敗。第一筆取像失敗直接取消，其他採集錯誤可重新按壓，不扣除已成功次數。開始前若讀取筆數或索引失敗、無可確認的空位，紅燈嗶 4 聲後退出。儲存未收到成功確認時嗶 5 聲，請先驗證是否已寫入。

沿用舊版以已存筆數作為優先編號，並讀取索引表（0x1F）確認空位。若該編號已占用，改用較前面的空號。R301T 手冊第 25 項指令只列出索引頁 0～3，因此新增只寫入能確認空白的編號 1～1023，保留管理員 0。尚未實作清空、刪除或首位管理員建檔。

每次進入 HALT 前熄燈量測電池。[func.c](src/func.c) 的 `battery_read_mv()` 將 8 次 ADC 取樣總和乘以 `ADC_VREF_MV`，再除以 `8 × 1023`，得到電池電壓（mV）。參考電壓隨 MCU 的 VDD 變動，換算時暫用 5100 mV。電壓低於 [def.h](src/def.h) 的 `BATTERY_LOW_MV`（3500 mV）時，先提示再待機，不限制開門。調整提醒門檻不影響電壓換算。

首次測試時讓 COM、NO 與開門迴路斷開，確認已登錄手指只觸發一次，未登錄手指、通訊中斷及重置均不觸發。確認繼電器釋放後再接回開門迴路。

```powershell
# Build firmware
.\build.bat
```

- 腳本使用專案內的 SDCC 編譯並連結 [src](src/) 內的 `main.c`、`func.c`、`indicator.c`、`power.c`、`tim.c`、[uart.c](src/uart.c) 和 [r301t.c](src/r301t.c)。[uart.h](src/uart.h) 提供 UART1 初始化、收發及關閉介面，R301T 封包和指紋流程由 `r301t.c` 處理。新版腳位定義在 [pinDefine.h](src/pinDefine.h)。
- [indicator.h](src/indicator.h) 定義提示情境，燈色、頻率與節奏集中在 [indicator.c](src/indicator.c)。一般提示呼叫 `indicator_show()`，錄入進度及錯誤次數分別傳給 `indicator_enroll_accepted()` 和 `indicator_enroll_error()`。提示會阻塞主程式，請在 UART 收發完成後呼叫。
- [tim.c](src/tim.c) 的 TIM4 在開機與喚醒時啟動，完成電池檢查及提示後、進入 HALT 前關閉。2 MHz 主時鐘除以 128，固定計數 156 次（ARR = 155），每 9.984 ms 中斷一次，程式以 10 ms 累計。分頻誤差為 −0.16%，設定 1000 ms 實際為 998.4 ms。
- `tim4_now()` 以 CNTR 補足週期內的毫秒。`tim4_elapsed(start)` 用 16 位元無號減法計算經過時間，限同一次喚醒內、間隔小於 65536 ms。計時函式須在開啟中斷的主程式中使用。UART 接收逾時與 `delay_ms()` 共用時間基準。
- 新增指紋時每 10 ms 取樣 TOUCH，放開和按下各需連續三筆相同讀值（跨 20 ms）。ADC 上電後等 10 ms 再開始取樣。
- `build.bat` 僅編譯，輸出 `build\main.hex`。

### 燒錄韌體

若要直接燒錄並驗證現有的 `build\main.hex`，執行 `.\flash.bat`。這個指令不會重新編譯，請先確認 HEX 是要燒錄的版本。執行 `.\flash.bat --dry-run` 可只預覽指令。

接好 ST-LINK 的 SWIM、NRST、GND 和目標電壓參考後，在專案根目錄執行 `.\build_flash.bat`。編譯成功後，腳本會呼叫 STVP 寫入 STM8S103F2 的程式記憶體並驗證。若只想編譯並預覽燒錄指令，請執行 `.\build_flash.bat --dry-run`。

燒錄需要安裝 STVP。若安裝位置不同，請將環境變數 `STVP_CMD` 設為 `STVP_CmdLine.exe` 的完整路徑。

## 新版重點摘要

- **供電與待機**　單顆可更換的 18650 經 TP5410 常駐升壓至 5 V，取消 MCU 自斷電，改用 HALT 等待觸摸。PD1 留給 SWIM。
- **開發板改裝**　拆除 AMS1117-3.3 並核對電源走線、隔離 USB 和燒錄器供電後，才由原 3V3 排針供電給 MCU。未改板前禁止將 5 V 接到 3V3。
- **指紋模組**　沿用 R301T。TOUCH 電源串聯 1N4148，訊號由 PB5 改接 PD4。PD2 拉低使 S8550 導通，供應指紋主電源。PD5、PD6 保留給 UART1。
- **RGB 狀態燈**　+5 V 經共用的 R5（1 kΩ）接 RGB 共陽極。紅、綠、藍陰極分別直接 PC5、PC6、PC7。每次只亮一色，切換前先將三腳拉高熄燈，再拉低目標腳。待機時三腳全高。改板時只斷開板載 PWR、TEST 燈。
- **繼電器與蜂鳴器**　PC3 高電位觸發繼電器。參見[黑色三針模組接線與內部電路推測圖](docs/hardware/stm8/README.md#黑色三針繼電器模組)。PC4（TIM1_CH4）串聯 330 Ω 驅動被動蜂鳴器，提示音使用 1600～3400 Hz、約 50% 占空比，待機時輸出低電位。
- **待機耗電**　電池端 4.0 V 時，升壓板空載約 13 µA。整機待機目標為 100～200 µA，仍需接上開發板、TOUCH 和繼電器模組後量測。

## 新版腳位對照表

對照[腳位配置圖](docs/hardware/stm8/FingerLock_STM8_Pinout.png)，從元件面看，**USB 朝左、SWIM 朝右**。上排 J6、下排 J5 都從左往右數，每列對應同一位置的上下兩孔。從焊接面看時左右相反。

**未改板前禁止將 5 V 接到 J5-9。** 下表的供電接法只適用於已拆除 AMS1117、確認 J5-9 與 MCU VDD 導通，且已隔離 USB 與燒錄器供電的開發板。

| 孔位 | 上排 J6 | 用途與接線                   | 下排 J5 | 用途與接線                         |
|:---:|:-------:|-----------------------------|:-------:|-----------------------------------|
|  1  |   PD3   | ADC AIN4                    |   PD4   | Fp Pin5(TOUCH), falling triggered |
|  2  |   PD2   | FpPower Control, low active |   PD5   | UART1 TX → R301T Pin4 RXD         |
|  3  |   PD1   | - (SWIM)                    |   PD6   | UART1 RX, ← R301T Pin3 TXD        |
|  4  |   PC7   | LED Blue                    |   NRST  | - (MCU Reset)                     |
|  5  |   PC6   | LED Green                   |   PA1   | -                                 |
|  6  |   PC5   | LED Red                     |   PA2   | -                                 |
|  7  |   PC4   | Buzzer                      |   GND   | Ground                            |
|  8  |   PC3   | Relay (Door), active high   |   5V    | x (原板 5 V 輸入，改板後留空)       |
|  9  |   PB4   | -                           |   3V3   | **僅改板後**接 TP5410 OUT+（5 V）  |
| 10  |   PB5   | 未使用，高阻抗輸入          |   PA3   | -                                 |

**RGB** 三色共陽極經 R5（1 kΩ）接 +5 V。每次只拉低一個色腳，全部拉高即熄燈。

**右側 SWIM 接頭** 由上至下為 3V3、SWIM（PD1）、GND、NRST。改板後標示 3V3 的腳位為 5 V，請勿由燒錄器回供電。

## STM8 裝置標頭檔

本專案使用 Georg Icking-Konert（gicking）開發的 [STM8_headers](https://github.com/gicking/STM8_headers)。[STM8S103F2.h](Drivers/STM8S103/Inc/STM8S103F2.h) 直接取自[上游版本 4573fe5](https://github.com/gicking/STM8_headers/blob/4573fe5c973e6bad32e57c435a5f69c9696d890b/include/STM8S103F2.h)，未修改原檔，隨附 [MIT 授權](Drivers/STM8S103/Inc/LICENSE)。

裝置標頭提供周邊暫存器定義，例如 `sfr_PORTB.ODR.byte`。本專案另以 [stm8s103_bits.h](Drivers/STM8S103/Inc/stm8s103_bits.h) 定義腳位遮罩和分頻常數。兩份標頭都已納入專案。

## 電路與改板資料

- [重構草案、原韌體差異與量測紀錄](docs/hardware/stm8/README.md)
- [洞洞板電路圖](docs/hardware/stm8/FingerLock_STM8_Circuit.png)
- [開發板腳位配置與改裝圖](docs/hardware/stm8/FingerLock_STM8_Pinout.png)

## STM8S-Blue 開發板參考

[CIRCUITSTATE 的開發板介紹與腳位說明](https://www.circuitstate.com/pinouts/stm8s-blue-generic-stm8s103f3p6-development-board-pinout-diagram-and-pin-reference/) 使用 **STM8S103F3P6**，本專案的韌體目標為 **STM8S103F2P6**。下列圖面依作者手上的原板繪製，改板前請先核對實板絲印與走線。

- [原板腳位圖 R0.1（PDF）](https://www.circuitstate.com/wp-content/uploads/2023/10/STM8S-Blue-Generic-STM8S103F3P6-Microcontroller-Board-Pinout-Diagram-R0.1-CIRCUITSTATE-Electronics-1.pdf)　從元件面看，USB 朝左、SWIM 接頭朝右。PD1 用於 SWIM，PD5、PD6 分別為 UART1 TX、RX。
- [原板電路圖 R0.1（PDF）](https://www.circuitstate.com/wp-content/uploads/2023/10/STM8S-Blue-STM8S103F3P6-Generic-Development-Board-Schematic-Diagram-R0.1-CIRCUITSTATE-Electronics-1.pdf)　原板由 AMS1117-3.3 將 USB 的 5 V 降至 3.3 V，供應 MCU 與電源指示燈。測試燈接 PB5。改裝後的供電與接線請看上方的專案改裝圖。

## 舊版架構摘要 (僅參考)

舊版採用觸摸上電、MCU 自保持與自斷電設計。接線可參考[舊版電路圖](docs/Finger_circuit.png)，控制流程以 [原始韌體](old_project/main.c) 為準。

1. **觸摸上電**　R301T 的 TOUCH 電路獨立供電。手指觸碰時，低電位訊號觸發外部電路，接通 STM8 開發板電源。
2. **指紋辨識**　STM8 啟動後拉高 PD1 維持自身供電，透過 PB5 讀取觸摸訊號，拉高 PD2 接通 R301T 的 5 V 主電源，再透過 UART1 進行辨識。
3. **開門與提示**　辨識成功後，PC3 短暫驅動繼電器，閉合電話開門接點。原韌體用 PC4 控制蜂鳴器、PC5～PC7 控制 RGB 燈，現場已拔除蜂鳴器。
4. **待機**　逾時後，韌體先關閉指紋主電源，再拉低 PD1 解除供電自保持。若 MCU 仍有供電，程式會進入 HALT。
