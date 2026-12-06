$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$listener = $null
$port = $null
foreach ($candidate in 8765..8785) {
  try {
    $listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, [int]$candidate)
    $listener.Start()
    $port = $candidate
    break
  } catch {
    if ($listener -ne $null) { try { $listener.Stop() } catch {} }
    $listener = $null
  }
}
if ($listener -eq $null) { throw 'All local ports (8765-8785) are in use.' }
$url = 'http://127.0.0.1:' + $port + '/index.html'
Write-Host ('Student recipe page: ' + $url)
Write-Host 'Use Ctrl+C to stop the server.'
Start-Process $url
try {
  while ($true) {
    $client = $listener.AcceptTcpClient()
    try {
      $stream = $client.GetStream()
      $reader = New-Object System.IO.StreamReader($stream, [System.Text.Encoding]::ASCII, $false, 1024, $true)
      $firstLine = $reader.ReadLine()
      if ([string]::IsNullOrWhiteSpace($firstLine)) { continue }
      while ($true) {
        $line = $reader.ReadLine()
        if ($null -eq $line -or $line -eq '') { break }
      }
      $parts = $firstLine.Split(' ')
      $requestPath = if ($parts.Length -ge 2) { $parts[1].Split('?')[0] } else { '/' }
      $requestPath = [System.Uri]::UnescapeDataString($requestPath)
      if ($requestPath -eq '/' -or $requestPath -eq '') { $requestPath = '/index.html' }
      $name = $requestPath.TrimStart('/')
      $allowed = @('index.html', 'recipes.json', 'original.png')
      $status = '200 OK'
      $contentType = 'text/html; charset=utf-8'
      if ($name -notin $allowed) {
        $status = '404 Not Found'
        $body = [System.Text.Encoding]::UTF8.GetBytes('Not Found')
        $contentType = 'text/plain; charset=utf-8'
      } else {
        $file = Join-Path $root $name
        if (Test-Path -LiteralPath $file -PathType Leaf) {
          $body = [System.IO.File]::ReadAllBytes($file)
          if ($name -eq 'recipes.json') { $contentType = 'application/json; charset=utf-8' }
          if ($name -eq 'original.png') { $contentType = 'image/png' }
        } else {
          $status = '404 Not Found'
          $body = [System.Text.Encoding]::UTF8.GetBytes('Missing file')
          $contentType = 'text/plain; charset=utf-8'
        }
      }
      $header = "HTTP/1.1 $status`r`nContent-Type: $contentType`r`nCache-Control: no-store`r`nX-Content-Type-Options: nosniff`r`nContent-Length: $($body.Length)`r`nConnection: close`r`n`r`n"
      $headerBytes = [System.Text.Encoding]::ASCII.GetBytes($header)
      $stream.Write($headerBytes, 0, $headerBytes.Length)
      if ($parts.Length -lt 1 -or $parts[0] -ne 'HEAD') { $stream.Write($body, 0, $body.Length) }
      $stream.Flush()
    } catch {
      Write-Host ('Request error: ' + $_.Exception.Message)
    } finally {
      if ($client -ne $null) { $client.Close() }
    }
  }
} finally {
  $listener.Stop()
}
