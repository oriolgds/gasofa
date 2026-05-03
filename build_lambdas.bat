@echo off
setlocal

echo Building fetch_fuel_prices...
cd aws\lambdas\fetch_fuel_prices
set GOOS=linux
set GOARCH=arm64
set CGO_ENABLED=0
go build -o bootstrap main.go
tar.exe -a -c -f fetch_fuel_prices.zip bootstrap
del bootstrap
cd ..\..\..

echo Building get_fuel_prices...
cd aws\lambdas\get_fuel_prices
set GOOS=linux
set GOARCH=arm64
set CGO_ENABLED=0
go build -o bootstrap main.go
tar.exe -a -c -f get_fuel_prices.zip bootstrap
del bootstrap
cd ..\..\..

echo Done! The deployment zips are ready in their respective directories.
