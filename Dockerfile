FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /source

COPY CalculatorApp/CalculatorApp.csproj CalculatorApp/
RUN dotnet restore CalculatorApp/CalculatorApp.csproj

COPY CalculatorApp/ CalculatorApp/
WORKDIR /source/CalculatorApp
RUN dotnet publish CalculatorApp.csproj \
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
