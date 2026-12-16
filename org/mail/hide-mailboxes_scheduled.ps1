<#
    .SYNOPSIS
    Hide or show all Bookings calendars in the address book

    .DESCRIPTION
    Hides every Microsoft Bookings calendar mailbox from the global address list, or shows them again, on each run. New Bookings calendars are covered automatically the next time the runbook runs.

    .PARAMETER HideBookingCalendars
    Hidden calendars cannot be found in Outlook or the address book; turn off to list them again.

    .PARAMETER CallerName
    Name of the user who started the runbook. Set by the portal and recorded for auditing.

    .INPUTS
    RunbookCustomization: {
        "Parameters": {
            "HideBookingCalendars": {
                "DisplayName": "Hide Bookings calendars?"
            },
            "CallerName": {
                "Hide": true
            }
        }
    }
#>

#Requires -Modules @{ModuleName = "RealmJoin.RunbookHelper"; ModuleVersion = "0.8.10" }
#Requires -Modules @{ModuleName = "ExchangeOnlineManagement"; ModuleVersion = "3.9.2" }

param (
    [Parameter(Mandatory = $true)]
    [bool] $HideBookingCalendars = $true,
    # CallerName is tracked purely for auditing purposes
    [Parameter(Mandatory = $true)]
    [string] $CallerName
)

Write-RjRbLog -Message "Caller: '$CallerName'" -Verbose

$Version = "1.0.4"
Write-RjRbLog -Message "Version: $Version" -Verbose

Connect-RjRbExchangeOnline

# Without -ResultSize Unlimited, Get-Mailbox returns only the first 1000 mailboxes
$updatedCount = 0
$failedMailboxes = @()
Get-Mailbox -RecipientTypeDetails SchedulingMailbox -ResultSize Unlimited -ErrorAction Stop | ForEach-Object {
    $mailbox = $_
    # Address the mailbox by its SMTP address - the 'Identity' property holds the mailbox Name, which is
    # not unique in Exchange Online and can fail as an ambiguous identity.
    try {
        Set-Mailbox -HiddenFromAddressListsEnabled $HideBookingCalendars -Identity $mailbox.PrimarySmtpAddress -ErrorAction Stop
        "## Updated Booking Calendar '$($mailbox.Alias)' - hide in address book: '$HideBookingCalendars'."
        $updatedCount++
    }
    catch {
        # A failed calendar does not stop the others; the run fails at the end
        Write-Error "Could not update Booking Calendar '$($mailbox.Alias)': $($_.Exception.Message)" -ErrorAction Continue
        $failedMailboxes += [string]$mailbox.Alias
    }
}

""
"## Booking calendars updated: $updatedCount, failed: $($failedMailboxes.Count)."

Disconnect-ExchangeOnline -Confirm:$false | Out-Null

if ($failedMailboxes.Count -gt 0) {
    throw "$($failedMailboxes.Count) Booking calendars could not be updated: $($failedMailboxes -join ', '). The reason per calendar is in the errors above."
}

