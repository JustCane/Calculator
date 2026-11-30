FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /source

COPY . .
RUN set -eu; \
    if [ -f CalculatorApp/CalculatorApp.csproj ]; then \
        project_path=CalculatorApp/CalculatorApp.csproj; \
    elif [ -f CalculatorApp.csproj ]; then \
        project_path=CalculatorApp.csproj; \
    else \
        echo "CalculatorApp.csproj not found in the Docker build context." >&2; \
        exit 1; \
    fi; \
    dotnet restore "$project_path"; \
    dotnet publish "$project_path" \
    --configuration Release \
    --no-restore \
    --output /app/publish \
    /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime
WORKDIR /app
COPY --from=build /app/publish .

ENV ASPNETCORE_ENVIRONMENT=Production
EXPOSE 10000
CMD ["sh", "-c", "dotnet CalculatorApp.dll --urls http://0.0.0.0:${PORT:-10000}"]
