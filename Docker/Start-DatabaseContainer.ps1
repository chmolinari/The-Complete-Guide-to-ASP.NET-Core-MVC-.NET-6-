$Program = "docker.exe"
[string[]]$Arguments = @(
      "run"
    , "-tid"
    , "-p 1433:1433"
    , "-e", "ACCEPT_EULA=Y"
    , "-e", "MSSQL_PID=Developer"
    , "-e", "MSSQL_SA_PASSWORD=P4ssw@rd"
    , "-e", "MSSQL_AGENT_ENABLED=true"
    , "--name", "aspnet-core-mvc-6"
    , "--cpus", "2"
    , "--memory", "4g"
    , "mcr.microsoft.com/mssql/server:2022-latest"
 )

Start-Process -FilePath $Program -ArgumentList $Arguments -Wait
