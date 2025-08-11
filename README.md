\# ATRHelper PS (Powershell)



To install:

```sh

. .\\atrhelper.ps1

```

Get Dependencies will download components needed to communicate with the ATR over USBHID and USB Keyboard modes.

```sh

Get-ATR-Dependencies

```

Sending to the ATR

```sh

Send-ATR <command>



&nbsp;- Timeout (default 10000ms)

&nbsp;- partialPath (default vid\_0db5\&pid\_014)

&nbsp;- Command (default AISFWV)



Example:

\*



&nbsp;   PS C:\\Send-ATR AISOMD?

&nbsp;   Loading HidSharp from .\\packages\\HidSharp.2.1.0\\lib\\netstandard2.0\\HidSharp.dll

&nbsp;   Opening Device:

&nbsp;   \\\\?\\hid#vid\_0db5\&pid\_0141#7\&a90e8f7\&0\&0000#{4d1e55b2-f16f-11cf-88cb-001111000030}

&nbsp;   TX: AISOMD?

&nbsp;   64

&nbsp;   RX: AISOMD0.

&nbsp;   AISOMD0.



\*

