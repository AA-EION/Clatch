# Third-party notices

This file lists what Clatch contains or uses that Issen Software Group did not write.

## Distributed with Clatch

| What | Version | Used for | License |
|---|---|---|---|
| Swift runtime libraries | The one in the Xcode that builds the release | macOS: Swift Concurrency on macOS 11 | [Apache-2.0 with Runtime Library Exception](https://swift.org/LICENSE.txt) |
| Swift runtime and Foundation | 6.4.3 | Linux: linked into the program | [Apache-2.0 with Runtime Library Exception](https://swift.org/LICENSE.txt) |
| .NET runtime | 10 | Windows: compiled into the app | [MIT](https://github.com/dotnet/runtime/blob/main/LICENSE.TXT) |
| Windows App SDK (WinUI 3) | 1.8 | Windows: the interface | [Microsoft Software License Terms](https://www.nuget.org/packages/Microsoft.WindowsAppSDK) |

Clatch for Linux also uses the system's GTK 4, libadwaita and libcurl. They are not in the package.

## Only for building and testing

None of this is distributed with Clatch.

| What | Used for | License |
|---|---|---|
| Inno Setup | Making the Windows installer | [Inno Setup License](https://jrsoftware.org/files/is/license.txt) |
| xUnit | Tests of the Windows core | [Apache-2.0](https://github.com/xunit/xunit/blob/main/LICENSE) |
| Microsoft.NET.Test.Sdk | Running those tests | [MIT](https://github.com/microsoft/vstest/blob/main/LICENSE) |
