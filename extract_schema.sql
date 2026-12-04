-- Structure only (no data) of the v2 (MariaDB 10.6) tables the count queries need. The password and device-secret
-- columns are left out: the extract never contained them and no query uses them.
CREATE DATABASE IF NOT EXISTS DB1; CREATE DATABASE IF NOT EXISTS DB2;
USE DB1;
/*M!999999\- enable the sandbox mode */ 

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
CREATE TABLE `AWDN_STATIONS` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `STATION_ID` varchar(255) DEFAULT NULL,
  `LATITUDE` double(10,7) DEFAULT NULL,
  `LONGITUDE` double(10,7) DEFAULT NULL,
  `IS_ACTIVE` tinyint(4) DEFAULT 1,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `KZ_NODE_DATA` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `timestamp` varchar(50) DEFAULT NULL,
  `deviceID` int(11) DEFAULT NULL,
  `actuatorState` tinyint(4) DEFAULT NULL,
  `actuatorFaultCode` mediumint(9) DEFAULT NULL,
  `battPercent` mediumint(9) DEFAULT NULL,
  `chargingStatusMain` tinyint(4) DEFAULT NULL,
  `chargingStatusAux` tinyint(4) DEFAULT NULL,
  `RPM` int(11) DEFAULT NULL,
  `temperature` double(5,2) DEFAULT NULL,
  `RSSI` mediumint(9) DEFAULT NULL,
  `SNR` double(5,2) DEFAULT NULL,
  `latitude` double(10,7) DEFAULT NULL,
  `longitude` double(10,7) DEFAULT NULL,
  `DATESTAMP` varchar(20) DEFAULT NULL,
  `deviceEUI` varchar(120) DEFAULT NULL,
  `fullData` mediumtext DEFAULT NULL,
  `pctOpen` smallint(6) DEFAULT NULL,
  `pctTarget` smallint(6) DEFAULT NULL,
  `totalZones` smallint(6) DEFAULT NULL,
  `cfg` smallint(6) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `DAILY_CERCOS_DISEASE_INDEX1` (
  `DEVICE_ID` varchar(100) NOT NULL,
  `DATE` date NOT NULL,
  `DISEASE_INDEX` int(11) NOT NULL,
  `ADJACENT_TWO_DAYS_INDEX` int(11) NOT NULL,
  PRIMARY KEY (`DEVICE_ID`,`DATE`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `CLS_ALERT` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `DATE_CREATED` varchar(255) NOT NULL,
  `START_DATE` varchar(20) NOT NULL,
  `END_DATE` varchar(20) NOT NULL,
  `DEVICE_ID` varchar(999) NOT NULL,
  `DEVICE_TYPE` varchar(255) NOT NULL,
  `EMAIL` varchar(999) DEFAULT NULL,
  `PHONE` varchar(20) DEFAULT NULL,
  `LOCATION` varchar(9999) DEFAULT NULL,
  `ALERT_TYPE` varchar(255) NOT NULL DEFAULT 'cls-email-only',
  `NAME` varchar(255) NOT NULL DEFAULT 'There',
  `MESSAGE` text DEFAULT NULL,
  `IS_ACTIVE` smallint(6) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `CERCOSPORA_DEVICE_IDS` (
  `DEVICE_ID` varchar(100) NOT NULL DEFAULT '',
  `DEVICE_NAME` varchar(150) NOT NULL,
  `LOCATION` varchar(100) NOT NULL,
  `LATITUDE` decimal(10,7) NOT NULL,
  `LONGITUDE` decimal(10,7) NOT NULL,
  `YEAR` int(11) DEFAULT NULL,
  `DEVICE_TYPE` varchar(255) NOT NULL DEFAULT 'n/a',
  PRIMARY KEY (`DEVICE_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

USE DB2;
/*M!999999\- enable the sandbox mode */ 

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
CREATE TABLE `Users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `userType` varchar(1) CHARACTER SET latin1 COLLATE latin1_general_cs NOT NULL,
  `lastName` varchar(150) CHARACTER SET latin1 COLLATE latin1_general_cs NOT NULL,
  `firstName` varchar(150) CHARACTER SET latin1 COLLATE latin1_general_cs NOT NULL,
  `addressId` int(11) DEFAULT NULL,
  `email` varchar(250) CHARACTER SET latin1 COLLATE latin1_general_cs NOT NULL,
  `username` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `affiliatedTo` int(11) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `allowEmailNotif` tinyint(1) DEFAULT NULL,
  `allowSmsNotif` tinyint(4) DEFAULT NULL,
  `allowPushNotif` tinyint(4) DEFAULT NULL,
  `isLawnIrrigation` tinyint(4) DEFAULT 0,
  `showFloatingFeedback` tinyint(4) DEFAULT 1,
  `canUseAIInsights` tinyint(4) DEFAULT 0,
  `createdAt` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniqEmail` (`email`),
  KEY `Users_ibfk_1` (`addressId`),
  CONSTRAINT `Users_ibfk_1` FOREIGN KEY (`addressId`) REFERENCES `Address` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `Farms` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `farmName` varchar(250) NOT NULL,
  `farmerId` int(11) NOT NULL,
  `defaultField` int(11) NOT NULL,
  `isActive` tinyint(6) NOT NULL,
  `isFarmer` tinyint(4) DEFAULT 1,
  `createdAt` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniqName` (`farmName`),
  KEY `Farms_ibfk_1` (`farmerId`),
  CONSTRAINT `Farms_ibfk_1` FOREIGN KEY (`farmerId`) REFERENCES `Users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_general_cs;
CREATE TABLE `FarmFields` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `farmId` int(11) NOT NULL,
  `fieldName` varchar(250) CHARACTER SET latin1 COLLATE latin1_general_cs NOT NULL,
  `location` varchar(250) CHARACTER SET latin1 COLLATE latin1_general_cs NOT NULL,
  `shape` varchar(1) CHARACTER SET latin1 COLLATE latin1_general_cs NOT NULL,
  `lat` double(10,7) NOT NULL,
  `lng` double(10,7) NOT NULL,
  `defaultField` tinyint(1) NOT NULL DEFAULT 0,
  `zoomLevel` smallint(6) NOT NULL DEFAULT 15,
  `isActive` tinyint(4) NOT NULL DEFAULT 1,
  `minPivotIrrigationAngle` double(4,2) DEFAULT 2.00,
  `angleDegrees` decimal(5,2) DEFAULT 360.00,
  `irrigationRate` decimal(10,6) DEFAULT 0.000000,
  `phoneZoomLevel` float(10,7) DEFAULT NULL,
  `fieldWeatherStationId` int(11) DEFAULT NULL,
  `hasKZValve` tinyint(4) DEFAULT 0,
  `awdnStationId` int(11) DEFAULT NULL,
  `fieldKZNodeIDs` varchar(999) DEFAULT NULL,
  `showKZValveDemo` tinyint(4) DEFAULT NULL,
  `KZGatewayId` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `createdAt` timestamp NULL DEFAULT current_timestamp(),
  `timezone` varchar(250) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FarmFields_ibfk_1` (`farmId`),
  CONSTRAINT `FarmFields_ibfk_1` FOREIGN KEY (`farmId`) REFERENCES `Farms` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `userFarm` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `userId` int(11) NOT NULL,
  `farmId` int(11) NOT NULL,
  `createdAt` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniqUsrFarmCombo` (`userId`,`farmId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `FieldSensor` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `fieldId` int(11) NOT NULL,
  `sensorTypeCode` int(20) NOT NULL,
  `deviceCode` varchar(150) NOT NULL,
  `title` varchar(250) NOT NULL,
  `lat` double(10,7) NOT NULL,
  `lng` double(10,7) NOT NULL,
  `removalDate` bigint(20) NOT NULL DEFAULT 1738281363000,
  `installDate` bigint(20) NOT NULL,
  `numberOfSensors` int(4) DEFAULT NULL,
  `legends` longtext DEFAULT NULL,
  `striplines` longtext DEFAULT NULL,
  `avgNumOfSensors` int(11) DEFAULT 1,
  `isChart` smallint(6) DEFAULT 1,
  `extras` text DEFAULT NULL,
  `avgParams` text DEFAULT NULL,
  `availableWaterInputs` text DEFAULT NULL,
  `timezone` varchar(100) DEFAULT NULL,
  `createdAt` timestamp NULL DEFAULT current_timestamp(),
  `sensorConfig` mediumtext DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `FieldSensor_ibfk_1` (`fieldId`),
  CONSTRAINT `FieldSensor_ibfk_1` FOREIGN KEY (`fieldId`) REFERENCES `FarmFields` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_general_cs;
CREATE TABLE `KZMapBoundaries` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `irrigationAmountPercent` smallint(3) NOT NULL,
  `coords` mediumtext NOT NULL,
  `title` varchar(999) DEFAULT NULL,
  `createdAt` varchar(20) DEFAULT NULL,
  `fieldId` int(11) DEFAULT NULL,
  `circleRadiusMeters` int(11) DEFAULT NULL,
  `startAngle` mediumint(9) DEFAULT NULL,
  `endAngle` mediumint(9) DEFAULT NULL,
  `updatedAt` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `permanentFieldInfo` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `fieldId` int(11) NOT NULL,
  `cropAndVariety` varchar(255) DEFAULT 'n/a',
  `soilType` varchar(9999) DEFAULT NULL,
  `tillage` varchar(999) DEFAULT NULL,
  `irrigationEquipment` varchar(255) DEFAULT NULL,
  `rotation` varchar(999) DEFAULT NULL,
  `waterSource` varchar(999) DEFAULT NULL,
  `soilTexture` mediumtext NOT NULL,
  `rootZone` double(4,2) DEFAULT 24.00,
  `inchPerFootWater` double(4,2) DEFAULT 1.80,
  `irrigationEfficiency` double(4,2) DEFAULT 0.85,
  `MADPercent` double(4,2) DEFAULT 0.40,
  `numOfDaysToMaxDepth` mediumint(9) DEFAULT NULL,
  `useDefaults` varchar(999) DEFAULT '{"useDefaultTAW":true,"useDefaultMAD":true,"useDefaultNumOfDaysToMaxDepth":true,"useDefaultRootDepth":true,"useDefaultIrrigationEfficiency":true}',
  PRIMARY KEY (`id`),
  UNIQUE KEY `unq-fieldId` (`fieldId`),
  KEY `uniqPermanentFieldInfo` (`fieldId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `yearlyFieldInfo` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `fieldId` int(11) NOT NULL,
  `crop` mediumtext DEFAULT NULL,
  `plantingDate` varchar(255) DEFAULT NULL,
  `harvestingDate` varchar(255) DEFAULT NULL,
  `_yield` int(11) DEFAULT NULL,
  `nitrogenAppType` tinyint(1) DEFAULT NULL,
  `nitrogenAppRate` int(11) DEFAULT NULL,
  `note` longtext DEFAULT NULL,
  `lastModified` varchar(255) DEFAULT NULL,
  `year` int(5) DEFAULT NULL,
  `units` varchar(100) DEFAULT NULL,
  `chemicalApp` longtext DEFAULT NULL,
  `waterSource` smallint(6) DEFAULT NULL,
  `variety` varchar(255) DEFAULT NULL,
  `seedingRate` int(11) DEFAULT 0,
  `seedingUnits` smallint(6) DEFAULT 0,
  `treatmentPlots` mediumtext DEFAULT NULL,
  `yieldQuality` varchar(999) DEFAULT NULL,
  `emergenceRate` varchar(999) DEFAULT NULL,
  `images` text DEFAULT NULL,
  `treatments` text DEFAULT NULL,
  `emergenceDate` varchar(120) DEFAULT NULL,
  `gddToMaturity` int(11) DEFAULT NULL,
  `growthOverrides` mediumtext DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `irrigationSchedulingNotification` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `userId` int(11) DEFAULT NULL,
  `fieldId` int(11) DEFAULT NULL,
  `createdAt` timestamp NOT NULL DEFAULT current_timestamp(),
  `isActive` tinyint(4) DEFAULT NULL,
  `lastSent` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE `CropWaterSubscription` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(999) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `createdAt` varchar(20) DEFAULT NULL,
  `location` varchar(100) NOT NULL DEFAULT 'NE',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `activities` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `category` int(3) NOT NULL,
  `userId` int(10) NOT NULL,
  `description` varchar(999) NOT NULL,
  `fieldId` int(11) DEFAULT NULL,
  `datestamp` varchar(255) DEFAULT NULL,
  `device` varchar(9999) DEFAULT NULL,
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `AILog` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `userId` int(11) DEFAULT NULL,
  `farmId` int(11) DEFAULT NULL,
  `question` mediumtext DEFAULT NULL,
  `responseQuery` text DEFAULT NULL,
  `response` text DEFAULT NULL,
  `datestamp` varchar(20) DEFAULT NULL,
  `sensorId` int(11) DEFAULT NULL,
  `execTime` double(10,2) DEFAULT NULL,
  `tokens` varchar(9999) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
CREATE TABLE `fieldWeatherStations` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `locationName` varchar(255) DEFAULT NULL,
  `lat` double(10,7) NOT NULL,
  `lng` double(10,7) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

