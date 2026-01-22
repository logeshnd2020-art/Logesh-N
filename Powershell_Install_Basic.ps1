# ================== CONFIG ==================
$BasePath = "C:\Users\User\Desktop\Softwares"
$BitLockerPassword = "Pass123"
# ============================================

Write-Host "Starting workstation provisioning..." -ForegroundColor Cyan

# -------------------------------------------------
# 1. Netwrix DLP (MSI - Silent)
# -------------------------------------------------
$Netwrix = "$BasePath\1Netwrix DLP\EPPClientSetup.6.2.5.3000_x86_64_[a=zyoni1u.hosted.endpointprotector.com,o=0,n=0].msi"
Write-Host "Installing Netwrix DLP..."
Start-Process "msiexec.exe" -ArgumentList "/i `"$Netwrix`" /qn /norestart" -Wait

# -------------------------------------------------
# 2. CrowdStrike Sensor (No CID / License)
# -------------------------------------------------
$CrowdStrike = "$BasePath\2CrowdStrike\WindowsSensor.MaverickGyr.exe"
Write-Host "Installing CrowdStrike..."
Start-Process $CrowdStrike -ArgumentList "/install /quiet /norestart" -Wait

# -------------------------------------------------
# 3. Software Agent
# -------------------------------------------------
$MyCompany = "$BasePath\3Company Default Windows Workstation Agent_New\EPMAgentInstaller.exe"
Write-Host "Installing MyCompnay Agent..."
Start-Process $MyCompany -ArgumentList "/quiet /norestart" -Wait

# -------------------------------------------------
# 4. Google Chrome
# -------------------------------------------------
$Chrome = "$BasePath\4ChromeStandaloneSetup64.exe"
Write-Host "Installing Google Chrome..."
Start-Process $Chrome -ArgumentList "/silent /install" -Wait

Write-Host "All software installations completed."

# -------------------------------------------------
# 5. Enable BitLocker with password
# -------------------------------------------------
Write-Host "Enabling BitLocker on C: drive..."

$SecurePwd = ConvertTo-SecureString $BitLockerPassword -AsPlainText -Force

try {
    $BL = Get-BitLockerVolume -MountPoint "C:" -ErrorAction Stop

    if ($BL.ProtectionStatus -eq "Off") {
        Enable-BitLocker -MountPoint "C:" `
            -PasswordProtector `
            -Password $SecurePwd `
            -UsedSpaceOnly `
            -SkipHardwareTest

        Write-Host "BitLocker encryption initiated."
    }
    else {
        Write-Host "BitLocker already enabled."
    }
}
catch {
    Write-Host "BitLocker is not available on this system's edition."
}

# -------------------------------------------------
# 6. Local User Configuration
# -------------------------------------------------
Write-Host "Configuring local user accounts..."

# Enable DefaultAccount
if (Get-LocalUser -Name "DefaultAccount" -ErrorAction SilentlyContinue) {
    Enable-LocalUser -Name "DefaultAccount"
}

# Enable Admin
if (Get-LocalUser -Name "Admin" -ErrorAction SilentlyContinue) {
    Enable-LocalUser -Name "Admin"
}

# Delete Admin
if (Get-LocalUser -Name "Admin" -ErrorAction SilentlyContinue) {
    Remove-LocalUser -Name "Admin"
}

# Delete built-in Administrator
if (Get-LocalUser -Name "Administrator" -ErrorAction SilentlyContinue) {
    Remove-LocalUser -Name "Administrator"
}

Write-Host "Provisioning completed successfully." -ForegroundColor Green
