#!/usr/bin/env bash
# Restores the tables of the ACREE production extract that the count queries need into a throwaway MariaDB
# container, so every count in sql/ runs on exactly the data that was extracted (Nov 6-10, 2026).
#
#   EXTRACT_DIR=/path/to/extract sudo -E ./load_extract.sh   # start the container and load (about 1 minute)
#   ./query.sh sql/table7.sql         # run a query file against it
#   docker rm -f acree-extract-counts # remove it when done
#
# EXTRACT_DIR (required): the folder with the extract's TSV files (production data: never put it in a repository).
# Format: `mariadb -B -N` output with NULL written as \N, which LOAD DATA reads as is.
# Column lists: from the extract scripts of the next version (not public).
set -euo pipefail
cd "$(dirname "$0")"
EXTRACT_DIR="${EXTRACT_DIR:?set EXTRACT_DIR to the folder with the extract TSV files}"
NAME=acree-extract-counts
[[ -f .dbpw ]] || (umask 077; head -c 18 /dev/urandom | base64 | tr -dc A-Za-z0-9 > .dbpw)
docker rm -f "$NAME" >/dev/null 2>&1 || true
docker run -d --name "$NAME" -e MARIADB_ROOT_PASSWORD="$(cat .dbpw)" -v "$EXTRACT_DIR":/extract:ro \
  mariadb:10.6 --sql-mode=NO_ENGINE_SUBSTITUTION --local-infile=1 >/dev/null
for _ in $(seq 60); do docker exec "$NAME" mariadb -uroot -p"$(cat .dbpw)" -e 'SELECT 1' >/dev/null 2>&1 && break; sleep 1; done
db() { docker exec -i "$NAME" mariadb -uroot -p"$(cat .dbpw)" --local-infile=1 "$@"; }
db < extract_schema.sql

# table -> extracted columns (from the extract scripts)
declare -A COLS=(
  [DB1.AWDN_STATIONS]="id,STATION_ID,LATITUDE,LONGITUDE,IS_ACTIVE"
  [DB1.KZ_NODE_DATA]="id,DATESTAMP,timestamp,deviceID,actuatorState,actuatorFaultCode,battPercent,chargingStatusMain,RPM,temperature,RSSI,SNR,latitude,longitude,pctOpen,pctTarget,totalZones,cfg,fullData"
  [DB1.DAILY_CERCOS_DISEASE_INDEX1]="DEVICE_ID,DATE,DISEASE_INDEX,ADJACENT_TWO_DAYS_INDEX"
  [DB1.CLS_ALERT]="id,DATE_CREATED,START_DATE,END_DATE,DEVICE_ID,DEVICE_TYPE,EMAIL,PHONE,LOCATION,ALERT_TYPE,NAME,MESSAGE,IS_ACTIVE"
  [DB1.CERCOSPORA_DEVICE_IDS]="DEVICE_ID,DEVICE_NAME,LOCATION,LATITUDE,LONGITUDE,YEAR,DEVICE_TYPE"
  [DB2.Users]="id,userType,lastName,firstName,email,username,affiliatedTo,phone,allowEmailNotif,allowSmsNotif,allowPushNotif,isLawnIrrigation,showFloatingFeedback,canUseAIInsights,createdAt"
  [DB2.Farms]="id,farmName,farmerId,defaultField,isActive,isFarmer,createdAt"
  [DB2.FarmFields]="id,farmId,fieldName,shape,lat,lng,isActive,location,defaultField,zoomLevel,minPivotIrrigationAngle,angleDegrees,irrigationRate,phoneZoomLevel,fieldWeatherStationId,hasKZValve,awdnStationId,fieldKZNodeIDs,showKZValveDemo,KZGatewayId,createdAt,timezone"
  [DB2.userFarm]="id,userId,farmId,createdAt"
  [DB2.FieldSensor]="id,fieldId,sensorTypeCode,deviceCode,title,lat,lng,removalDate,installDate,numberOfSensors,legends,striplines,avgNumOfSensors,isChart,extras,avgParams,availableWaterInputs,timezone,createdAt,sensorConfig"
  [DB2.KZMapBoundaries]="id,fieldId,irrigationAmountPercent,coords,title,circleRadiusMeters,startAngle,endAngle"
  [DB2.permanentFieldInfo]="id,fieldId,cropAndVariety,soilType,tillage,irrigationEquipment,rotation,waterSource,soilTexture,rootZone,inchPerFootWater,irrigationEfficiency,MADPercent,numOfDaysToMaxDepth,useDefaults"
  [DB2.yearlyFieldInfo]="id,fieldId,crop,plantingDate,harvestingDate,_yield,nitrogenAppType,nitrogenAppRate,note,lastModified,year,units,chemicalApp,waterSource,variety,seedingRate,seedingUnits,treatmentPlots,yieldQuality,emergenceRate,images,treatments,emergenceDate,gddToMaturity,growthOverrides"
  [DB2.irrigationSchedulingNotification]="id,userId,fieldId,createdAt,isActive,lastSent"
  [DB2.CropWaterSubscription]="id,name,phone,createdAt,location"
  [DB2.activities]="id,category,userId,description,fieldId,datestamp,device"
  [DB2.AILog]="id,userId,farmId,question,responseQuery,response,datestamp,sensorId,execTime,tokens"
  [DB2.fieldWeatherStations]="id,locationName,lat,lng"
)
for t in "${!COLS[@]}"; do
  f="/extract/$t.tsv"
  cols="${COLS[$t]//,/\`,\`}"
  db -e "SET FOREIGN_KEY_CHECKS=0; LOAD DATA LOCAL INFILE '$f' INTO TABLE $t CHARACTER SET utf8mb4 FIELDS TERMINATED BY '\t' (\`$cols\`)" 2>&1 | grep -v Warning || true
done
echo "loaded:"; db -N -e "SELECT CONCAT(table_schema,'.',table_name), table_rows FROM information_schema.TABLES WHERE table_schema IN ('DB1','DB2') ORDER BY 1"
