# Start HTTP Server
$port = 8084
$webServer = New-Object System.Net.HttpListener
$webServer.Prefixes.Add("http://localhost:$port/")
$webServer.Start()

Write-Host "Server started at: http://localhost:$port"
Write-Host "Press Ctrl+C to stop the server"

try {
    while ($webServer.IsListening) {
        $context = $webServer.GetContext()
        $request = $context.Request
        $response = $context.Response

        # Get request path
        $path = $request.Url.LocalPath
        if ($path -eq "/") {
            $path = "/merged.html"
        }

        # Build local file path
        $filePath = Join-Path -Path (Get-Location) -ChildPath $path.Substring(1)

        # Check if file exists
        if (Test-Path $filePath -PathType Leaf) {
            # Read file content
            $content = Get-Content -Path $filePath -Encoding Byte -ReadCount 0
            
            # Set content type
            $extension = [System.IO.Path]::GetExtension($filePath)
            switch ($extension) {
                ".html" { $response.ContentType = "text/html" }
                ".css" { $response.ContentType = "text/css" }
                ".js" { $response.ContentType = "application/javascript" }
                ".png" { $response.ContentType = "image/png" }
                ".jpg" { $response.ContentType = "image/jpeg" }
                ".gif" { $response.ContentType = "image/gif" }
                default { $response.ContentType = "application/octet-stream" }
            }

            # Write response
            $response.OutputStream.Write($content, 0, $content.Length)
        } else {
            # File not found
            $response.StatusCode = 404
            $response.ContentType = "text/plain"
            $content = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found")
            $response.OutputStream.Write($content, 0, $content.Length)
        }

        # Close response
        $response.Close()
    }
} catch {
    Write-Host "Server error: $($_.Exception.Message)"
} finally {
    $webServer.Stop()
    Write-Host "Server stopped"
}