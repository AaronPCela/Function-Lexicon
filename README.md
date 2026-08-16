# Asset Management Lexicon
A lexicon of functions I commonly use among my share of languages. This will be updated with time, and is open source for anyone to contribute to the list.

## Getting Started
**Powershell:** You can dot source functions once they have been added to your script as a file. A module script will be added as well in the future.

```powershell
# Import the function
. $PSScriptRoot\Path\To\Function.ps1

# View help for any function
Get-Help <FunctionName> -Full
```

## Function Index

For parameter syntax, pipeline input, and examples, run `Get-Help <FunctionName>`.

| Function | Description |
| --- | --- |
| `Get-ApiObjectList` | Queries a REST API and returns a targeted key. |

---
## Prerequisites & Dependencies

* **PowerShell:** Version 5.1 or higher.

## File Structure

* `Language\` - This will contain functions for the language named.
* `LICENSE.txt` - Project license  (MIT License).
* `README.md` - Contains project details and information
## License

Distributed under the [MIT License](https://www.google.com/search?q=MIT+License). Copyright (c) 2026.