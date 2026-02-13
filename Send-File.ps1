
function Send-File {
<#
.SYNOPSIS
Function to copy files from local to remote machine

.DESCRIPTION
Function to copy files from local to remote machine.
By default uses PSremoting as the transfer method, if for some reason it fails it tries to use admin share to transfer the file.

.PARAMETER LocalFile
Provide path to local file - can be full path or file from current folder referenced as ./file

.PARAMETER RemoteFile
Provide path to remote file - has to be full path ie. c:\temp\

.PARAMETER Computer
Computer name where you want to send files to.

.EXAMPLE
Send-File .\test.file c:\temp\test.file testcomputer01 -Verbose
VERBOSE: Copying C:\temp\test.file to c:\temp\test.file @ testcomputer01
VERBOSE: Transfer SUCCESS. Method: PSSession

.NOTES
-Verbose 
    Use this paramteter to view the method used for transfer.
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory)]
        [string]$LocalFile,

        [Parameter(Mandatory)]
        [ValidatePattern('^[A-Za-z]:\\(?:.*)?$')]
        [string]$RemoteFile,

        [Parameter(Mandatory)]
        [string]$Computer
    )

    $ErrorActionPreference = 'Stop'

    #Make sure local file is a full path
    $LocalFile = Get-ChildItem $LocalFile | Select -ExpandProperty FullName

    Write-Verbose "Copying $localfile to $remotefile @ $computer"
    try {
        $session = New-PSSession -ComputerName $computer
        Copy-Item -Path $LocalFile -Destination $RemoteFile -ToSession $session
        Remove-PSSession $session
        $RC = 'SUCCESS'
        Write-Verbose "Transfer $RC. Method: PSSession"
    } catch {
        $failover = $true
    }

    if ($failover) {
        try {
            Write-Verbose "Failed using PSRemoting - Trying with Admin shares"
            # Change remote path to admin share version 
            $smbRemoteFile = "\\$computer\$RemoteFile" -replace ':', '$'
            Copy-Item $LocalFile $smbRemoteFile
            $RC = 'SUCCESS'
            Write-Verbose "Transfer $RC. Method: Admin Share"
        } catch {
            $RC = "FAILED"
            Write-Error "Transfer $RC"
        }
    }
}
