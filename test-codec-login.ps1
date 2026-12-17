# Diagnoses why roomos-control.html cannot connect to a codec.
# Usage: powershell -ExecutionPolicy Bypass -File .\test-codec-login.ps1 -Codec 10.0.66.100
# The password is asked for interactively and is never printed or stored.
param([Parameter(Mandatory = $true)][string]$Codec)

if ($Codec -notmatch '^[A-Za-z0-9.\-:\[\]]{1,253}$') { Write-Host 'Invalid codec address.' -ForegroundColor Red; exit 1 }

$cred = Get-Credential -Message "Login for codec $Codec" -UserName 'localadmin'
if (-not $cred) { exit 1 }
$user = $cred.UserName
$pw = $cred.GetNetworkCredential().Password

function Show([string]$label, [bool]$ok, [string]$detail) {
    $c = if ($ok) { 'Green' } else { 'Red' }
    Write-Host ("{0,-28} {1,-5} {2}" -f $label, $(if ($ok) { 'OK' } else { 'FAIL' }), $detail) -ForegroundColor $c
}

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# 1) Certificate as the browser sees it (no bypass)
try {
    $r = [Net.WebRequest]::Create("https://$Codec/"); $r.Timeout = 8000; $r.GetResponse().Close()
    Show 'Certificate trusted' $true ''
} catch [Net.WebException] {
    $trustFail = $_.Exception.Status -eq 'TrustFailure' -or $_.Exception.Status -eq 'SecureChannelFailure'
    if ($trustFail) { Show 'Certificate trusted' $false "self-signed/untrusted: the browser must accept it (open https://$Codec once)" }
    else { Show 'Certificate trusted' $true '(server answered)' }
}

# Ignore the certificate from here on, for this diagnostic process only
[Net.ServicePointManager]::ServerCertificateValidationCallback = { $true }

# 2) Login (HTTP basic auth against the xAPI)
try {
    $r = [Net.WebRequest]::Create("https://$Codec/getxml?location=/Status/SystemUnit/ProductId"); $r.Timeout = 8000
    $r.Headers['Authorization'] = 'Basic ' + [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes("${user}:$pw"))
    $resp = $r.GetResponse(); $body = (New-Object IO.StreamReader $resp.GetResponseStream()).ReadToEnd(); $resp.Close()
    $prod = ([regex]::Match($body, '<ProductId>([^<]*)</ProductId>')).Groups[1].Value
    Show 'Login (user/password)' $true "accepted, device: $prod"
} catch [Net.WebException] {
    $code = if ($_.Exception.Response) { [int]$_.Exception.Response.StatusCode } else { 0 }
    $why = switch ($code) { 401 { 'wrong user/password, or account temporarily locked' } 403 { 'user lacks the required role (Admin/Integrator)' } default { $_.Exception.Message } }
    Show 'Login (user/password)' $false "HTTP $code - $why"
}

# 3) WebSocket with the same auth token the page uses
$bytes = [Text.Encoding]::UTF8.GetBytes("${user}:$pw")
$tok = 'auth-' + ([Convert]::ToBase64String($bytes).Replace('+', '-').Replace('/', '_').TrimEnd('='))
$ws = New-Object Net.WebSockets.ClientWebSocket
$ws.Options.AddSubProtocol($tok)
try {
    $ws.ConnectAsync([Uri]"wss://$Codec/ws", [Threading.CancellationToken]::None).Wait(8000) | Out-Null
    Show 'WebSocket login' ($ws.State -eq 'Open') "state: $($ws.State)"
} catch {
    Show 'WebSocket login' $false ($_.Exception.InnerException.Message)
} finally { $ws.Dispose() }
$pw = $null
