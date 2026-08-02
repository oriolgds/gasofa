@echo off
setlocal

echo Building v2-gasofa-history-fetch-scheduled...
cd aws\lambdas\v2-gasofa-history-fetch-scheduled
set GOOS=linux
set GOARCH=arm64
set CGO_ENABLED=0
go build -tags lambda.norpc -o bootstrap main.go
tar.exe -a -c -f fetch_fuel_prices.zip bootstrap
cd ..\..\..

echo Building v2-gasofa-history-api...
cd aws\lambdas\v2-gasofa-history-api
set GOOS=linux
set GOARCH=arm64
set CGO_ENABLED=0
go build -tags lambda.norpc -o bootstrap main.go
tar.exe -a -c -f get_fuel_prices.zip bootstrap
cd ..\..\..

echo Done! The deployment zips are ready in their respective directories.
