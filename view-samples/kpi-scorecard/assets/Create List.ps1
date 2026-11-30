<#
.SYNOPSIS
  Creates a "KPIs" list with the columns and sample items used by the KPI Scorecard sample,
  then creates a List-layout view (kpi-scorecard.json: one landscape card per row) and a
  Gallery view (kpi-scorecard-gallery.json: a grid of tiles).

.DESCRIPTION
  Requires PnP.PowerShell (https://pnp.github.io/powershell/) and an Entra ID app registration
  that you pass as -ClientId. Run it as a user who can create lists on the target site.

.EXAMPLE
  ./"Create List.ps1" -SiteUrl "https://contoso.sharepoint.com/sites/team" -ClientId "00000000-0000-0000-0000-000000000000"

.EXAMPLE
  # Spread the dummy items across several owners
  ./"Create List.ps1" -SiteUrl "..." -ClientId "..." -OwnerEmails "ana@contoso.com","raj@contoso.com"

.EXAMPLE
  # Columns only, no sample items and no view formatting
  ./"Create List.ps1" -SiteUrl "..." -ClientId "..." -SkipSampleData -SkipView
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory)] [string] $SiteUrl,
  [Parameter(Mandatory)] [string] $ClientId,
  [string] $ListName = "KPIs",
  [string] $ViewName = "KPI Scorecard",
  [string] $GalleryViewName = "KPI Scorecard (Gallery)",
  # Path to the format JSON. Defaults to kpi-scorecard.json, one folder up from this script.
  [string] $FormatPath = (Join-Path (Split-Path $PSScriptRoot -Parent) "kpi-scorecard.json"),
  # Path to the Gallery (tile) format JSON. Defaults to kpi-scorecard-gallery.json, one folder up from this script.
  [string] $GalleryFormatPath = (Join-Path (Split-Path $PSScriptRoot -Parent) "kpi-scorecard-gallery.json"),
  # Optional list of people (emails or UPNs) to assign as Owner, round-robin. Defaults to the signed-in user.
  [string[]] $OwnerEmails,
  [switch] $SkipSampleData,
  # Only add the six items shown in the README screenshot, not the extra dummy data.
  [switch] $ScreenshotDataOnly,
  [switch] $SkipView,
  # Do not create the Gallery view.
  [switch] $SkipGalleryView
)

$ErrorActionPreference = "Stop"

# Connect to SharePoint
Connect-PnPOnline -Url $SiteUrl -ClientId $ClientId -Interactive

# Create the list (stop if it already exists so existing data is never overwritten)
if (Get-PnPList -Identity $ListName -ErrorAction SilentlyContinue) {
  throw "A list named '$ListName' already exists on this site. Choose another -ListName or delete the list first."
}
New-PnPList -Title $ListName -Template GenericList -OnQuickLaunch | Out-Null
Set-PnPList -Identity $ListName -Description "KPIs with value, target, previous period and direction, shown as scorecard cards." | Out-Null

# Add columns. Internal names must match the ones used in kpi-scorecard.json.
Add-PnPField -List $ListName -DisplayName "Category"  -InternalName "Category"  -Type Choice -AddToDefaultView `
  -Choices @("Finance", "Customer", "People", "Delivery", "Operations") | Out-Null
Add-PnPField -List $ListName -DisplayName "Direction" -InternalName "Direction" -Type Choice -AddToDefaultView `
  -Choices @("Higher", "Lower") | Out-Null
Add-PnPField -List $ListName -DisplayName "Value"     -InternalName "Value"     -Type Number -AddToDefaultView | Out-Null
Add-PnPField -List $ListName -DisplayName "Target"    -InternalName "Target"    -Type Number -AddToDefaultView | Out-Null
Add-PnPField -List $ListName -DisplayName "Previous"  -InternalName "Previous"  -Type Number -AddToDefaultView | Out-Null
Add-PnPField -List $ListName -DisplayName "Prefix"    -InternalName "Prefix"    -Type Text   -AddToDefaultView | Out-Null
Add-PnPField -List $ListName -DisplayName "Suffix"    -InternalName "Suffix"    -Type Text   -AddToDefaultView | Out-Null
Add-PnPField -List $ListName -DisplayName "Owner"     -InternalName "Owner"     -Type User   -AddToDefaultView | Out-Null

Write-Host "List '$ListName' created with all columns." -ForegroundColor Green

# Seed sample items
if (-not $SkipSampleData) {
  # Owner is a Person column. Use the supplied people, or the signed-in user for every item.
  if (-not $OwnerEmails) {
    $OwnerEmails = @((Get-PnPWeb -Includes CurrentUser).CurrentUser.Email)
  }

  # The six items shown in the README screenshot.
  $items = @(
    @{ Title = "Revenue";             Category = "Finance";  Direction = "Higher"; Value = 4.2; Target = 4;  Previous = 3.8; Prefix = '$'; Suffix = "M" },
    @{ Title = "Net Promoter Score";  Category = "Customer"; Direction = "Higher"; Value = 41;  Target = 50; Previous = 38;  Prefix = "";  Suffix = "" },
    @{ Title = "Customer churn";      Category = "Customer"; Direction = "Lower";  Value = 3.1; Target = 2.5; Previous = 3.4; Prefix = "";  Suffix = "%" },
    @{ Title = "Avg resolution time"; Category = "Delivery"; Direction = "Lower";  Value = 6.2; Target = 8;  Previous = 7.1; Prefix = "";  Suffix = "h" },
    @{ Title = "Employee engagement"; Category = "People";   Direction = "Higher"; Value = 78;  Target = 80; Previous = 79;  Prefix = "";  Suffix = "%" },
    @{ Title = "Open defects";        Category = "Delivery"; Direction = "Lower";  Value = 42;  Target = 20; Previous = 35;  Prefix = "";  Suffix = "" }
  )

  # Extra dummy data. Together with the items above this covers green, amber and red for both
  # directions, the exact 90% and 100% boundaries, zero values, a blank Direction and a long title.
  if (-not $ScreenshotDataOnly) {
    $items += @(
      # Higher is better
      @{ Title = "Gross margin";          Category = "Finance";    Direction = "Higher"; Value = 42;   Target = 40;  Previous = 41;   Prefix = "";  Suffix = "%" },       # green, improving
      @{ Title = "Pipeline value";        Category = "Finance";    Direction = "Higher"; Value = 3.2;  Target = 3;   Previous = 2.7;  Prefix = '$'; Suffix = "M" },       # green, improving
      @{ Title = "On-time delivery";      Category = "Delivery";   Direction = "Higher"; Value = 96;   Target = 95;  Previous = 97;   Prefix = "";  Suffix = "%" },       # green, but slipping
      @{ Title = "Customer satisfaction"; Category = "Customer";   Direction = "Higher"; Value = 4.3;  Target = 4.5; Previous = 4.4;  Prefix = "";  Suffix = " / 5" },    # amber, slipping
      @{ Title = "New customers";         Category = "Customer";   Direction = "Higher"; Value = 118;  Target = 150; Previous = 124;  Prefix = "";  Suffix = "" },        # red, slipping
      @{ Title = "Training completion";   Category = "People";     Direction = "Higher"; Value = 90;   Target = 100; Previous = 82;   Prefix = "";  Suffix = "%" },       # amber, exactly 90%
      # Lower is better
      @{ Title = "Cost per ticket";       Category = "Finance";    Direction = "Lower";  Value = 12.4; Target = 11;  Previous = 13.1; Prefix = '$'; Suffix = "" },        # red, but improving
      @{ Title = "Employee attrition";    Category = "People";     Direction = "Lower";  Value = 11.5; Target = 10;  Previous = 10.2; Prefix = "";  Suffix = "%" },       # red, worsening
      @{ Title = "Support backlog";       Category = "Operations"; Direction = "Lower";  Value = 85;   Target = 100; Previous = 110;  Prefix = "";  Suffix = "" },        # green, improving
      @{ Title = "Security incidents";    Category = "Operations"; Direction = "Lower";  Value = 2;    Target = 2;   Previous = 5;    Prefix = "";  Suffix = "" },        # green, exactly 100%
      @{ Title = "Page load time";        Category = "Operations"; Direction = "Lower";  Value = 2.1;  Target = 2;   Previous = 2.4;  Prefix = "";  Suffix = " s" },     # amber, improving
      # Edge cases
      @{ Title = "Critical outages";      Category = "Operations"; Direction = "Lower";  Value = 0;    Target = 0;   Previous = 1;    Prefix = "";  Suffix = "" },        # zero value: treated as 100%
      @{ Title = "Customer onboarding time to first value"; Category = "Delivery"; Direction = "Lower"; Value = 14; Target = 10; Previous = 16; Prefix = ""; Suffix = " days" },  # long title
      @{ Title = "Brand awareness";       Category = "Customer";   Value = 33;   Target = 40;  Previous = 30;   Prefix = "";  Suffix = "%" }                              # blank Direction: treated as higher-is-better
    )
  }

  $i = 0
  foreach ($item in $items) {
    $item.Owner = $OwnerEmails[$i % $OwnerEmails.Count]
    Add-PnPListItem -List $ListName -Values $item | Out-Null
    $i++
  }
  Write-Host "Added $($items.Count) sample items (owners: $($OwnerEmails -join ', '))." -ForegroundColor Green
}

# Create the view and apply the format
if (-not $SkipView) {
  if (-not (Test-Path $FormatPath)) {
    Write-Warning "Format file not found at '$FormatPath'. Skipping the view; paste the JSON in manually."
    return
  }
  $json = Get-Content -Path $FormatPath -Raw

  $fields = @("Title", "Category", "Direction", "Value", "Target", "Previous", "Prefix", "Suffix", "Owner")
  $view = Add-PnPView -List $ListName -Title $ViewName -Fields $fields -SetAsDefault

  try {
    # The List layout uses the row format, stored in the view's CustomFormatter property.
    Set-PnPView -List $ListName -Identity $view -Values @{ CustomFormatter = $json } | Out-Null
    Write-Host "View '$ViewName' created with the card format applied." -ForegroundColor Green
  }
  catch {
    Write-Warning "Could not apply the format automatically: $($_.Exception.Message)"
    Write-Host "Finish manually: open the view, then Format current view > Advanced mode and paste $(Split-Path $FormatPath -Leaf)." -ForegroundColor Yellow
  }
}

# Create the Gallery view and apply the tile format
if (-not $SkipView -and -not $SkipGalleryView) {
  if (-not (Test-Path $GalleryFormatPath)) {
    Write-Warning "Gallery format file not found at '$GalleryFormatPath'. Skipping the Gallery view; paste the JSON in manually."
  }
  else {
    $galleryJson = Get-Content -Path $GalleryFormatPath -Raw
    $fields = @("Title", "Category", "Direction", "Value", "Target", "Previous", "Prefix", "Suffix", "Owner")
    $galleryView = Add-PnPView -List $ListName -Title $GalleryViewName -Fields $fields
    try {
      # ViewType2 = TILES switches the view to the Gallery layout; the tile format is stored in CustomFormatter.
      Set-PnPView -List $ListName -Identity $galleryView -Values @{ ViewType2 = "TILES"; CustomFormatter = $galleryJson } | Out-Null
      Write-Host "View '$GalleryViewName' created with the tile format applied." -ForegroundColor Green
    }
    catch {
      Write-Warning "Could not apply the Gallery format automatically: $($_.Exception.Message)"
      Write-Host "Finish manually: open the view, switch it to Gallery (View options > Gallery), then Format current view > Advanced mode and paste $(Split-Path $GalleryFormatPath -Leaf)." -ForegroundColor Yellow
    }
  }
}

Write-Host "Done. Open: $SiteUrl/Lists/$ListName" -ForegroundColor Cyan
