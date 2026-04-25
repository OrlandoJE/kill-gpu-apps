$functionCode = @'

function KillGpuApps {
    $pids = nvidia-smi --query-compute-apps=pid --format=csv,noheader,nounits
    
    if ($pids) {
        $foundProcs = @()

        foreach ($id in $pids) {
            $proc = Get-Process -Id $id.Trim() -ErrorAction SilentlyContinue
            # Filter: Only add the process if it's NOT 'dwm'
            if ($proc -and $proc.Name -ne "dwm") { 
                $foundProcs += $proc 
            }
        }

        if ($foundProcs.Count -gt 0) {
            Write-Host "The following processes are using the GPU (excluding System UI):" -ForegroundColor Cyan
            $foundProcs | Select-Object Name, Id, CPU, Memory | Format-Table
            
            $title = "Terminate GPU Processes"
            $message = "Do you want to stop all identified GPU processes?"
            $yes = New-Object System.Management.Automation.Host.ChoiceDescription "&Yes", "Stops the processes."
            $no = New-Object System.Management.Automation.Host.ChoiceDescription "&No", "Aborts the operation."
            $options = [System.Management.Automation.Host.ChoiceDescription[]]($yes, $no)
            
            $result = $host.ui.PromptForChoice($title, $message, $options, 1) 

            if ($result -eq 0) {
                foreach ($p in $foundProcs) {
                    Write-Host "Killing $($p.Name)..." -ForegroundColor Yellow
                    Stop-Process -Id $p.Id -Force
                }
                Write-Host "GPU has been cleared." -ForegroundColor Green
            } else {
                Write-Host "Operation cancelled." -ForegroundColor Gray
            }
        } else {
            Write-Host "No non-system processes found on GPU." -ForegroundColor Gray
        }
    } else {
        Write-Host "No processes found on GPU." -ForegroundColor Gray
    }
}
'@

if (!(Test-Path -Path $PROFILE)) {
    New-Item -ItemType File -Path $PROFILE -Force
    Write-Host "Created new PowerShell profile." -ForegroundColor Cyan
}

Add-Content -Path $PROFILE -Value $functionCode

Write-Host "Function 'KillGpuApps' has been added to your profile!" -ForegroundColor Green
Write-Host "Restart PowerShell or run: . `$PROFILE" -ForegroundColor Yellow