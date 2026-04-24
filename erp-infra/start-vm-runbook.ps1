param(
  [Parameter(Mandatory = $true)]
  [string]$ResourceGroupName,

  [Parameter(Mandatory = $true)]
  [string]$VMName
)

$ErrorActionPreference = 'Stop'

Import-Module Az.Accounts -ErrorAction Stop
Import-Module Az.Compute -ErrorAction Stop

Connect-AzAccount -Identity | Out-Null

$vmStatus = (Get-AzVM -ResourceGroupName $ResourceGroupName -Name $VMName -Status).Statuses |
  Where-Object { $_.Code -like 'PowerState/*' } |
  Select-Object -First 1

if ($null -ne $vmStatus -and $vmStatus.Code -eq 'PowerState/running') {
  Write-Output "VM '$VMName' is already running."
  exit 0
}

Start-AzVM -ResourceGroupName $ResourceGroupName -Name $VMName -NoWait
Write-Output "Startup initiated for VM '$VMName'."
