
function Get-ATR-Dependencies {
	Invoke-WebRequest -Uri https://dist.nuget.org/win-x86-commandline/latest/nuget.exe -OutFile nuget.exe
	.\nuget.exe install HidSharp -OutputDirectory .\packages
}

function Send-ATR {
    param (
        [string]$Command = "AISFWV?",
		[string]$partialPath = "vid_0db5&pid_014",
        [string]$DllPath = ".\packages\HidSharp.2.1.0\lib\netstandard2.0\HidSharp.dll"
    )

    try {
        # Load HidSharp DLL
		Write "Loading HidSharp from $DllPath"
        Add-Type -Path $DllPath
		
    } catch {
        Write-Error "Failed to load HidSharp DLL from path: $DllPath"
        return
    }

    try {
        # Get the HID device
        $deviceList = [HidSharp.DeviceList]::Local
        $devices = $deviceList.GetAllDevices()
		$hidDevice = $devices | where-object { $_.DevicePath.Contains($partialPath) -and -not $_.DevicePath.Contains("kbd")  }

        if (-not $hidDevice) {
            Write-Error "HID device with VID=$VendorId and PID=$ProductId not found."
            return
        }

		Write "Opening Device: " $hidDevice.DevicePath

        # Open stream to the device
        $stream = $hidDevice.Open()
		# Prefix hex values 1D, 4D, 0D to the command string
		$prefix = [byte[]](0x16, 0x4D, 0x0D)
        # Convert command string to byte array and pad to 64 bytes
		$commandBytes = [System.Text.Encoding]::UTF8.GetBytes($Command)

		$toDeviceHeader = [byte[]](0xfd, ($commandBytes.Length + 3))
        $bytes = $toDeviceHeader + $prefix + $commandBytes

		Write "TX: $command"
		
		# $hexString = ($bytes | ForEach-Object { $_.ToString("X2") }) -join '-'
        # $hexString # debug output 
		
        # Send command
		$stream.ReadTimeout = 10000
        $stream.Write($bytes)

        # Read response
        $response = New-Object byte[] 64
		
		# stream.Read outputs to STDOUT the report size
        $stream.Read($response, 0, $response.Length)

		if (($response -contains 0x06) -and ($response[0] -eq 0x02)) {
			#Write-Output "Command Ack'd"

			$trimmed = $response[5..($response.Length - 4)]

			# Convert response to string
			$responseString = [System.Text.Encoding]::UTF8.GetString($trimmed).Trim([char]0)
			Write "RX: $responseString"

			return $responseString

		}
		elseif ($response -contains 0x15 -and $response[0] -eq 0x02) {
			Write-Error "Command Nack'd"
			$hexString # debug output 
		}
		else
		{
			Write-Error("Failed to find valid message with ACK/NACK");
			$hexString # debug output 
		}

		
		
    } catch {
        Write-Error "Error communicating with HID device: $_"
    }
}
