# 網頁試玩驗證

在專案根目錄執行 `node --test tests/web/*.test.cjs`。

有 X 顯示、Python 3、GTK 3 和 WebKitGTK 4.1 的 Linux 電腦可執行下列指令。

```sh
SLIP_ENGINE=webkit node --test tests/web/slip_browser.cjs
```

無桌面時可在前面加 `xvfb-run -a env`。有 Chromium 的電腦亦可執行 `CHROME=chromium node --test tests/web/slip_browser.cjs`。

測試用實際網頁對話框和 DK1 回條，在瀏覽器內模擬拒絕、缺少 API、沒有回傳承諾、逾時和成功。五種情形都符合才通過。這不驗證真機權限或在手機備忘錄貼上的結果。
