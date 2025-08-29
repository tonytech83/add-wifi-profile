try {
    $ErrorActionPreference = 'Stop'

    $SSID_NAME = "A1_D19C"
    $PROFILE_XML = ".\A1.xml"
    $IFACE = "Wi-Fi"

    # Remove profile
    Write-Output "Removing existing Wi-Fi profile (if present): $SSID_NAME"
    netsh wlan delete profile name="$SSID_NAME" interface="$IFACE" | Out-Null

    # NOTE: If you want to use a non‑hashed (plain) key in the XML,
    # ensure the XML contains: <protected>false</protected>
    Write-Output "Adding $SSID_NAM profile from: $PROFILE_XML"
    $addOut = netsh wlan add profile filename="$PROFILE_XML" user=current
    Write-Output $addOut

    # Check Profile add
    Write-Output "Verifying profile installation..."
    $profilesOut = netsh wlan show profiles interface="$IFACE"
    if (-not ($profilesOut -match ":\s*$([regex]::Escape($SSID_NAME))\b")) {
        throw "Profile '$SSID_NAME' not found on interface '$IFACE' after import."
    }

    Write-Output "Connecting to: $SSID_NAME on interface: $IFACE"
    $null = netsh wlan connect name="$SSID_NAME" ssid="$SSID_NAME" interface="$IFACE"
    if ($LASTEXITCODE -ne 0) {
        throw "netsh connect failed with exit code $LASTEXITCODE."
    }

    # (Optional) wait a few seconds and confirm state
    Start-Sleep -Seconds 5

    Write-Output "Connected successfully to '$SSID_NAME' on '$IFACE'."

    # (Optional) disconnect if you really want to
    Write-Output "Disconnecting $SSID_NAME on interface $IFACE"
    netsh wlan disconnect interface="$IFACE" | Out-Null

} 
catch {
    Write-Error "Failed: $($_.Exception.Message)"
    exit 1
}