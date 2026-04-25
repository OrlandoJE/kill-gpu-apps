# kill-gpu-apps

Ever struggle with "Applications running on this GPU"?

After adding this function, everytime you want to kill the apps running on the GPU simply type `KillGpuApps` on PowerShell terminal.

## Running script to add function

Run the following in PowerShell:

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
irm https://raw.githubusercontent.com/OrlandoJE/kill-gpu-apps/refs/heads/main/gpuApps.ps1 | iex
```

> This enables running scripts, downloads `gpuApps.ps1` from this repository and then adds it to PowerShell's profile

## Manually add function to profile

In PowerShell, run:

```powershell
notepad $PROFILE
```

Paste the function into the file and save.

```powershell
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
```
