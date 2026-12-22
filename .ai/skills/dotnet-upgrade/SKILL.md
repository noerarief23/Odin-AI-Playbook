---
name: dotnet-upgrade
description: Upgrade a .NET solution to .NET 10, covering target frameworks, NuGet packages, breaking changes, Dockerfiles, and CI, then verify with a build and tests. Use when a project targets netcoreapp, net5.0 to net9.0, or an out-of-support .NET version, or when asked to upgrade or migrate .NET.
---

# .NET Upgrade to .NET 10

Keep the upgrade separate from modernisation. Do not enable nullable reference types, move to minimal hosting, or replace `Newtonsoft.Json` in the same change unless asked.

## Procedure

1. **Record a baseline.** Run `dotnet build` and `dotnet test` before any change, and note the warnings and failures that already exist.
2. **Inventory.** Find `*.sln`, `*.slnx`, `*.csproj`, `*.fsproj`, `*.vbproj`, `Directory.Build.props`, `Directory.Packages.props`, and `global.json`. The target framework or package versions may be set centrally.
3. **Read the breaking changes** for every version you cross, not just the last: <https://learn.microsoft.com/en-us/dotnet/core/compatibility/breaking-changes>.
4. **SDK.** If `global.json` exists, set `version` to an installed .NET 10 SDK. Do not add the file if the repo has none.
5. **Target framework.** Change it to `net10.0`. Leave `netstandard2.x` libraries alone. For multi-targeted libraries, add `net10.0` and ask before dropping older targets.
6. **Packages.** Run `dotnet list package --outdated`. Move `Microsoft.AspNetCore.*`, `Microsoft.EntityFrameworkCore.*`, and `Microsoft.Extensions.*` to 10.x together. For other packages, take the lowest version that supports `net10.0`.
7. **Code.** Fix compile errors, then new warnings. Common ones:

   | Found | Change |
   |---|---|
   | `IHostingEnvironment` | `IWebHostEnvironment`, or `IHostEnvironment` outside web projects |
   | `WebHost`, `IWebHost`, `WebHostBuilder` (obsolete in .NET 10) | `Host.CreateDefaultBuilder().ConfigureWebHostDefaults(...)`, which keeps `Startup.cs` |
   | `<LangVersion>` pinned to an old version | Remove the pin if nothing needs it; .NET 10 defaults to C# 14 |
   | Ambiguous overloads with arrays and spans | C# 14 changed span conversions; add an explicit cast or `.AsSpan()` |

8. **Containers and CI.** Update `mcr.microsoft.com/dotnet/*` tags to `10.0` and `dotnet-version` to `10.0.x`. The default .NET 10 images are based on Ubuntu, not Debian, so check any `apt-get` lines.
9. **EF Core.** Update the `dotnet-ef` tool too, then run `dotnet ef migrations has-pending-model-changes`. Add a migration only if it reports changes, and read the generated SQL.
10. **Verify.** Run `dotnet build` and `dotnet test`, and compare with the baseline. Start the app once: dependency injection and configuration errors appear only at runtime.

## Output format

```
## Upgrade summary
<Source TFM> → net10.0, <n> projects

## Package changes
| Package | Old | New |
|---|---|---|

## Breaking changes addressed
- **[File:line]** <Change and reason>

## Result against the baseline
- Build: <result, new warnings>
- Tests: <passed / failed, compared with before>

## Manual follow-up
- <Package with no net10.0 support, deployment host that needs the .NET 10 runtime, and so on>
```

## Common pitfalls
- `System.*` package references: remove one only after confirming it is part of `net10.0`, and keep it for older targets in a multi-targeted project.
- `dotnet new sln` creates `.slnx` in .NET 10. Pass `--format sln` if your tooling needs the old format.
- If a package blocks the upgrade, report it. Do not silence `NU1701` or `NU1605`.
