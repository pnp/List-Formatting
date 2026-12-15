# Multi-Choice Icons

## Summary
This sample demonstrates using the `indexOf` and `join` functions (O365 only) to test if a multi-select choice field has a selected choice. Providing icons of the known choices and applying themed colors based on if the given choice is selected or not creates an intuitive, easy to understand visualization that doesn't suffer from varying item order or text formatting issues.

![screenshot of the sample](./assets/screenshot.png)

This sample also demonstrates how to use double-quotes within your values. To include double quotes, you'll need to escape them using standard JSON syntax where you place a slash in front of the double quote: `"\"Juice\""`

The `indexOf` function returns the index where a given value is found within a string (indexes start at 0). If the value is not found in the text, the result is -1.

To evaluate if text contains a given value, we want to know if the index of the value within the string is anything but -1. So we can use the function like this:

`"=if(indexOf(@currentField,'dog') != -1, 'Yes', 'No')"`

Some example values and the result using the function above:
`@currentField`|result
---|---
A dog | Yes
a Dog | No
dog's are nice | Yes
bark dog bark | Yes

Notice that the `indexOf` function is **case-sensitive**. You can do a case-insensitive check by adding the `toLowerCase` function like this:

`"=if(indexOf(toLowerCase(@currentField),'dog') != -1, 'Yes', 'No')"`

When it comes to an array of values (such as a multi-select choice or person column) we can't use `indexOf` directly because it expects a string value. Using it directly on multi-select fields will always result in -1.

We can use the `join` or `toString` functions on the value first and then nest those within the `indexOf` call:

`"=if(indexOf(join(@currentField,''),'dog') != -1, 'Yes', 'No')`

### Match a whole choice when you adapt the sample

The sample searches the text produced by `join`. If you reuse this pattern with choices that share part of a name, an empty separator can give a false match. For example, searching for `Beer` also finds it in `Root Beer`.

One way to keep the `join` pattern is to add a separator before and after each choice and search with the same boundaries:

```text
=if(indexOf('|' + join(@currentField,'|') + '|','|Beer|') != -1, 'Yes', 'No')
```

| Selected choices | Match for Beer |
| --- | --- |
| Beer | Yes |
| Water, Beer | Yes |
| Root Beer | No |
| No selection | No |

Choose a separator that cannot occur in any of your choice labels. See the [formatting syntax reference](https://learn.microsoft.com/en-us/sharepoint/dev/declarative-customization/formatting-syntax-reference#operator) for more on `join` and `indexOf`.

## View requirements
- This format can be applied to a Multi-Select Choice column
- This format uses operators only available in SharePoint Online and cannot be used in SharePoint 2019

### Sample Choice Values
- Water
- Coffee
- Wine
- Beer
- "Juice"

## Sample

Solution|Author(s)
--------|---------
multi-choice-icons.json | [Chris Kent](https://github.com/thechriskent)

## Version history

Version|Date|Comments
-------|----|--------
1.0|February 5, 2019|Initial release

## Disclaimer
**THIS CODE IS PROVIDED *AS IS* WITHOUT WARRANTY OF ANY KIND, EITHER EXPRESS OR IMPLIED, INCLUDING ANY IMPLIED WARRANTIES OF FITNESS FOR A PARTICULAR PURPOSE, MERCHANTABILITY, OR NON-INFRINGEMENT.**

---

## Additional notes
- [Use column formatting to customize SharePoint](https://docs.microsoft.com/en-us/sharepoint/dev/declarative-customization/column-formatting)

The `indexOf` and `join` functions are not available in SharePoint 2019

<img src="https://m365-visitor-stats.azurewebsites.net/list-formatting/column-samples/multi-choice-icons" />
