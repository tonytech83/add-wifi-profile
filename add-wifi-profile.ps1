$SSID_NAME = "A1_D19C"
$PROFILE_XML = ".\A1.xml"
$IFACE = "Wi-Fi"

# Remove profile
Write-Output "Removing existing Wi-Fi profile (if present): $SSID_NAME"
netsh wlan delete profile name="$SSID_NAME" interface="$IFACE" | Out-Null

# NOTE: If you want to use a non‑hashed (plain) key in the XML,
# ensure the XML contains: <protected>false</protected>
Write-Output "Adding Wi-Fi profile from: $PROFILE_XML"
netsh wlan add profile filename="$PROFILE_XML" user=current | Write-Output

# Check installation
Write-Output "Verifying profile installation..."
netsh wlan show profiles | Select-String -SimpleMatch "$SSID_NAME" | Write-Output

# Connect and disconnect
try {
    Write-Output "Connecting to: $SSID_NAME on interface: $IFACE"
    netsh wlan connect name="$SSID_NAME" ssid="$SSID_NAME" interface="$IFACE"

    Start-Sleep 20

    Write-Output "Disconnect $SSID_NAME on interface $IFACE"
    netsh wlan disconnect interface="$IFACE"
    return 0
}
catch {
    Write-Output "Failed to connect $SSID_NAME"
    return 1
}
