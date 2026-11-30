# KPI Scorecard

## Summary

This sample formats a list as KPI scorecards. Each card shows the current value, the change since the previous period, a progress bar with a target marker, and a red/amber/green status stripe.

There are two formats, one for each layout:

| File | Layout | Shows |
|------|--------|-------|
| `kpi-scorecard.json` | List | One landscape card per row, centred and about 90 px tall |
| `kpi-scorecard-gallery.json` | Gallery | A grid of 300 x 200 px tiles with the same content stacked vertically |

A **Direction** column tells the format whether higher or lower values are better. This matters for metrics such as customer churn or open defects, where a falling number is an improvement.

![screenshot of the sample](./assets/screenshot.png)

> The screenshot is a preview of the List format rendered locally with the six sample items below. A Gallery screenshot is not included yet.

## How the status is calculated

| Direction | Progress toward target |
|-----------|------------------------|
| Higher    | `Value / Target`       |
| Lower     | `Target / Value`       |

Progress of 100% or more always means on target or better.

- **Green**: 100% or more
- **Amber**: 90% to under 100%
- **Red**: under 90%

The trend arrow shows the raw direction of change, but its colour shows whether the change is good for that metric. The 100% and 90% thresholds appear in the colour expressions in the JSON (the `>= 1` and `>= 0.9` tests) and can be changed there. They are repeated in both files, so change them in both.

## View requirements

Use the standard **List** layout (for `kpi-scorecard.json`) or the **Gallery** layout (for `kpi-scorecard-gallery.json`) on a list with these columns, using the internal names shown:

| Column | Type | Notes |
|--------|------|-------|
| Title | Single line of text | KPI name |
| Category | Choice | Shown as a chip, for example Finance, Customer, People, Delivery |
| Direction | Choice | `Higher` or `Lower` (which is better) |
| Value | Number | Current value |
| Target | Number | Goal for the period |
| Previous | Number | Value for the previous period |
| Prefix | Single line of text | Optional, for example `$` |
| Suffix | Single line of text | Optional, for example `%`, `h` or `M` |
| Owner | Person | Shown as avatar and name |

### Create the list with a script

[assets/Create List.ps1](./assets/Create%20List.ps1) uses [PnP PowerShell](https://pnp.github.io/powershell/) to create the list and columns, add the sample items below, and create a List view and a Gallery view with the formats applied:

```powershell
./"Create List.ps1" -SiteUrl "https://contoso.sharepoint.com/sites/team" -ClientId "<app registration client id>"
```

By default the script adds 20 items: the six from the screenshot plus 14 extra dummy items that cover green, amber and red for both directions, the exact 90% and 100% boundaries, zero values, a blank Direction and a long title. Use `-ScreenshotDataOnly` for just the six screenshot items, `-SkipSampleData` for none, `-SkipGalleryView` to leave out the Gallery view, or `-SkipView` to leave out both views. Pass `-OwnerEmails "a@contoso.com","b@contoso.com"` to spread the owners round-robin; otherwise every item is owned by the signed-in user. If the format cannot be applied automatically, the script says so. In that case paste `kpi-scorecard.json` (List view) or `kpi-scorecard-gallery.json` (Gallery view) into **Format current view** > **Advanced mode**.

### Create a view and apply the JSON manually

Use these steps if you already have the list, or if the script could not apply a format. Create the columns from the table above first, using the internal names shown. You need permission to create and edit views on the list.

#### Gallery view (tiles, `kpi-scorecard-gallery.json`)

1. Open the list and select the view drop-down at the top right (for example **All Items**), then **Create new view**.
2. Name the view `KPI Scorecard (Gallery)`, choose **Gallery** as the view type and select **Create**.
3. Make sure the view shows the columns Title, Category, Direction, Value, Target, Previous, Prefix, Suffix and Owner. Use the view drop-down > **Edit current view** > **Columns** to add any that are missing. A column that is not in the view is not available to the format.
4. Open the layout drop-down at the top right (**List** / **Compact list** / **Gallery**) and check that **Gallery** is selected. Then choose **Format current view**.
5. In the **Format view** pane, make sure **Gallery** is selected, then choose **Advanced mode** at the bottom.
6. Select everything in the editor and delete it. Open [kpi-scorecard-gallery.json](./kpi-scorecard-gallery.json), copy the whole file and paste it in. The first line of the pasted JSON should reference `tile-formatting.schema.json`.
7. Select **Preview** to check the tiles, then **Save**.

#### List view (one card per row, `kpi-scorecard.json`)

1. Open the view drop-down at the top right and choose **Create new view**.
2. Name the view `KPI Scorecard`, choose **List** as the view type and select **Create**.
3. Add the same columns as in step 3 above.
4. Open the layout drop-down, make sure **List** is selected, and choose **Format current view**.
5. In the **Format view** pane, make sure **List** is selected, then choose **Advanced mode**.
6. Replace the editor contents with [kpi-scorecard.json](./kpi-scorecard.json). The first line should reference `view-formatting.schema.json`.
7. Select **Preview**, then **Save**.

#### Using the views

- Pick a view from the view drop-down at the top right. Each layout keeps its own format, so the List and Gallery views can sit side by side on the same list.
- In the Gallery view, select a tile to open the item. Tiles are a fixed size and wrap into as many columns as fit the page width.
- To change the thresholds, colours or tile size, open **Format current view** > **Advanced mode** again and edit the JSON. The tile size is the `height` and `width` at the top of `kpi-scorecard-gallery.json`.
- To remove the formatting, open **Format current view** > **Advanced mode**, clear the editor and save.

> The List and Gallery formats are not interchangeable. Each layout needs its own file, and a format pasted into the wrong layout is rejected or ignored. If **Preview** shows an error or the view looks unformatted, check that the layout shown in the **Format view** pane matches the file you pasted.

### Sample data

Sample items used for the screenshot:

| Title | Category | Direction | Value | Target | Previous | Prefix | Suffix |
|-------|----------|-----------|-------|--------|----------|--------|--------|
| Revenue | Finance | Higher | 4.2 | 4 | 3.8 | $ | M |
| Net Promoter Score | Customer | Higher | 41 | 50 | 38 | | |
| Customer churn | Customer | Lower | 3.1 | 2.5 | 3.4 | | % |
| Avg resolution time | Delivery | Lower | 6.2 | 8 | 7.1 | | h |
| Employee engagement | People | Higher | 78 | 80 | 79 | | % |
| Open defects | Delivery | Lower | 42 | 20 | 35 | | |

## Notes and limitations

- Each card is up to 760 px wide and wraps its sections on narrow screens. `kpi-scorecard.json` is a row format, so it only applies to the List layout; use `kpi-scorecard-gallery.json` for the Gallery layout.
- Gallery tiles are a fixed 300 x 200 px; long titles and owner names are truncated with an ellipsis.
- Totals across KPIs are not possible in view formatting.
- If **Target** is 0 or less, progress is shown as 100%. If **Value** and **Target** are both 0, the bar is empty.
- If **Direction** is blank, the card is treated as higher-is-better.

## Sample

Solution|Author(s)
--------|---------
kpi-scorecard.json, kpi-scorecard-gallery.json | [sudeepghatak](https://github.com/sudeepghatak)

## Version history

Version|Date|Comments
-------|----|--------
1.0|December 1, 2026|Initial release
1.1|December 1, 2026|Added Gallery view format

## Disclaimer
**THIS CODE IS PROVIDED *AS IS* WITHOUT WARRANTY OF ANY KIND, EITHER EXPRESS OR IMPLIED, INCLUDING ANY IMPLIED WARRANTIES OF FITNESS FOR A PARTICULAR PURPOSE, MERCHANTABILITY, OR NON-INFRINGEMENT.**

---

<img src="https://m365-visitor-stats.azurewebsites.net/list-formatting/view-samples/kpi-scorecard" />
