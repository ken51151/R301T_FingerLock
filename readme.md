# R301T FingerLock

using STM8 with R301T Finger module to control relay let door unlocked

## 舊版架構摘要

舊版採用觸摸上電、MCU 自保持與自斷電設計。接線可參考[舊版電路圖](data/Finger_circuit.png)，控制流程以 [原始韌體](main.c) 為準。

1. **觸摸上電**　R301T 的 TOUCH 電路獨立供電。手指觸碰時，低電位訊號觸發外部電路，接通 STM8 開發板電源。
2. **指紋辨識**　STM8 啟動後拉高 PD1 維持自身供電，透過 PB5 讀取觸摸訊號，拉高 PD2 接通 R301T 的 5 V 主電源，再透過 UART1 進行辨識。
3. **開門與提示**　辨識成功後，PC3 短暫驅動繼電器，閉合電話開門接點。原韌體用 PC4 控制蜂鳴器、PC5～PC7 控制 RGB 燈，現場已拔除蜂鳴器。
4. **待機**　逾時後，韌體先關閉指紋主電源，再拉低 PD1 解除供電自保持。若 MCU 仍有供電，程式會進入 HALT。
