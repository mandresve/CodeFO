# @NAME@

@ABOUT@

```sh
dotnet run --project src/App     # opens it
sh check.sh                      # builds it and runs the tests, without opening a window
dotnet publish src/App -c Release -r osx-arm64 --self-contained   # or linux-x64, win-x64
```

It needs the .NET SDK 10 or newer.
