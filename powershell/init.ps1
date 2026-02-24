param($Username, $Secret)

function Hmac([string]$Payload, [string]$Secret) {
    $hmac = [System.Security.Cryptography.HMACSHA1]::new([System.Text.Encoding]::UTF8.GetBytes($Secret))
    $hash = $hmac.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($Payload))
    $hmac.Dispose()
    return [Convert]::ToBase64String($hash)
}

$payload = @{ 'version' = 63; 'language' = 'de'} | ConvertTo-Json -Compress

$irmSplat = @{
    Uri     = 'https://gti.geofox.de/gti/public/init'
    Method  = 'Post'
    Body    = $payload
    Headers = @{
    'Geofox-Auth-User'      = $Username
    'Geofox-Auth-Signature' = Hmac -Payload $payload -Secret $Secret
    'Content-Type'          = 'application/json'
    }
}

Invoke-RestMethod @irmSplat
