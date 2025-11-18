-- MySQL dump 10.13  Distrib 9.0.1, for Win64 (x86_64)
--
-- Host: localhost    Database: project
-- ------------------------------------------------------
-- Server version	9.0.1

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `notification`
--

DROP TABLE IF EXISTS `notification`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notification` (
  `notification_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `message` text NOT NULL,
  `status` enum('UNREAD','READ') DEFAULT 'UNREAD',
  `timestamp` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`notification_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `notification_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=57 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notification`
--

LOCK TABLES `notification` WRITE;
/*!40000 ALTER TABLE `notification` DISABLE KEYS */;
INSERT INTO `notification` VALUES (1,8,'Welcome to E-Waste Collector! Thank you for registering as a Recycler. You can now accept pickup requests.','UNREAD','2025-04-19 09:15:17'),(2,9,'Welcome to E-Waste Collector! Thank you for registering as a Recycler. You can now accept pickup requests.','UNREAD','2025-04-19 09:17:11'),(3,10,'Welcome to E-Waste Collector! Thank you for registering as a Giver. You can now request e-waste pickups.','UNREAD','2025-04-19 09:18:38'),(4,11,'You have successfully logged in.','UNREAD','2025-04-21 00:27:31'),(5,11,'Your pickup request has been created successfully.','UNREAD','2025-04-21 00:29:29'),(6,8,'You have a new pickup request from Maheshwari Nadar','UNREAD','2025-04-21 00:29:29'),(7,13,'Welcome to E-Waste Collector! Your account has been created successfully.','UNREAD','2025-04-21 00:31:42'),(8,13,'You have successfully logged in.','UNREAD','2025-04-21 00:31:50'),(9,11,'You have successfully logged in.','UNREAD','2025-04-21 00:32:21'),(10,11,'Your pickup request has been created successfully.','UNREAD','2025-04-21 00:33:13'),(11,13,'You have a new pickup request from Maheshwari Nadar','UNREAD','2025-04-21 00:33:13'),(12,13,'You have successfully logged in.','UNREAD','2025-04-21 00:33:27'),(13,11,'Your pickup request status has been updated to COMPLETED by qwe','UNREAD','2025-04-21 00:34:15'),(14,13,'You have updated pickup request #16 status to COMPLETED','UNREAD','2025-04-21 00:34:15'),(15,11,'You have successfully logged in.','UNREAD','2025-04-21 00:36:05'),(16,11,'You have successfully logged in.','UNREAD','2025-04-21 00:56:35'),(17,11,'Your pickup request has been created successfully.','UNREAD','2025-04-21 01:07:10'),(18,12,'You have a new pickup request from Maheshwari Nadar','UNREAD','2025-04-21 01:07:10'),(19,11,'You have successfully logged in.','UNREAD','2025-04-21 01:13:35'),(20,11,'Your profile has been updated successfully','UNREAD','2025-04-21 01:14:16'),(21,12,'You have successfully logged in.','UNREAD','2025-04-21 01:15:19'),(22,11,'You have successfully logged in.','UNREAD','2025-04-21 01:17:04'),(23,12,'You have successfully logged in.','UNREAD','2025-04-21 01:17:43'),(24,11,'You have successfully logged in.','UNREAD','2025-04-21 01:18:59'),(25,11,'Your pickup request has been created successfully.','UNREAD','2025-04-21 01:19:35'),(26,8,'You have a new pickup request from Maheshwari Nadar','UNREAD','2025-04-21 01:19:35'),(27,12,'You have successfully logged in.','UNREAD','2025-04-21 01:32:24'),(28,12,'You have successfully logged in.','UNREAD','2025-04-21 01:37:32'),(29,12,'You have successfully logged in.','UNREAD','2025-04-21 01:42:03'),(30,11,'You have successfully logged in.','UNREAD','2025-04-21 01:50:25'),(31,11,'You have successfully logged in.','UNREAD','2025-04-21 01:56:25'),(32,12,'You have successfully logged in.','UNREAD','2025-04-21 01:57:25'),(33,11,'Your pickup request status has been updated to ASSIGNED by Nived Nadar','UNREAD','2025-04-21 02:02:17'),(34,12,'You have updated pickup request #17 status to ASSIGNED','UNREAD','2025-04-21 02:02:17'),(35,12,'You have successfully logged in.','UNREAD','2025-04-21 02:03:06'),(36,12,'You have successfully logged in.','UNREAD','2025-04-21 02:09:17'),(37,11,'You have successfully logged in.','UNREAD','2025-04-21 10:01:42'),(38,12,'You have successfully logged in.','UNREAD','2025-04-21 10:01:56'),(39,14,'Welcome to E-Waste Collector! Your account has been created successfully.','UNREAD','2025-04-21 10:08:27'),(40,11,'You have successfully logged in.','UNREAD','2025-04-21 10:15:25'),(41,11,'Your pickup request has been created successfully.','UNREAD','2025-04-21 10:17:25'),(42,12,'You have a new pickup request from Maheshwari Nadar','UNREAD','2025-04-21 10:17:25'),(43,12,'You have successfully logged in.','UNREAD','2025-04-21 10:19:19'),(44,12,'Your profile has been updated successfully','UNREAD','2025-04-21 10:19:33'),(45,11,'You have successfully logged in.','UNREAD','2025-04-21 11:25:29'),(46,11,'You have successfully logged in.','UNREAD','2025-04-21 12:23:32'),(47,11,'You have successfully logged in.','UNREAD','2025-04-21 12:43:33'),(48,11,'You have successfully logged in.','UNREAD','2025-04-21 12:45:21'),(49,11,'Your pickup request has been created successfully.','UNREAD','2025-04-21 12:47:44'),(50,12,'You have a new pickup request from Maheshwari Nadar','UNREAD','2025-04-21 12:47:44'),(51,15,'Welcome to E-Waste Collector! Your account has been created successfully.','UNREAD','2025-11-18 20:47:45'),(52,15,'You have successfully logged in.','UNREAD','2025-11-18 20:47:53'),(53,15,'Your pickup request has been created successfully.','UNREAD','2025-11-18 20:49:28'),(54,12,'You have a new pickup request from niveda','UNREAD','2025-11-18 20:49:28'),(55,15,'Your profile has been updated successfully','UNREAD','2025-11-18 20:50:22'),(56,15,'You have successfully logged in.','UNREAD','2025-11-18 20:50:38');
/*!40000 ALTER TABLE `notification` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pickup_request`
--

DROP TABLE IF EXISTS `pickup_request`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pickup_request` (
  `request_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `recycler_id` int DEFAULT NULL,
  `pickup_address` text NOT NULL,
  `pickup_date` datetime NOT NULL,
  `e_waste_type` varchar(100) NOT NULL,
  `latitude` double DEFAULT NULL,
  `longitude` double DEFAULT NULL,
  `status` enum('PENDING','ASSIGNED','REJECTED','COMPLETED') DEFAULT 'PENDING',
  PRIMARY KEY (`request_id`),
  KEY `user_id` (`user_id`),
  KEY `recycler_id` (`recycler_id`),
  CONSTRAINT `pickup_request_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE,
  CONSTRAINT `pickup_request_ibfk_2` FOREIGN KEY (`recycler_id`) REFERENCES `user` (`user_id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pickup_request`
--

LOCK TABLES `pickup_request` WRITE;
/*!40000 ALTER TABLE `pickup_request` DISABLE KEYS */;
INSERT INTO `pickup_request` VALUES (1,11,NULL,'Gateway of India, Apollo Bandar, Colaba, Mumbai, Maharashtra 400001, India','2025-05-03 21:51:00','WASHING_MACHINE',18.9219661,72.8345657,'PENDING'),(2,11,NULL,'thane,India','2025-04-19 12:32:00','COMPUTER',19.1943294,72.9701779,'PENDING'),(3,11,NULL,'thane,India','2025-04-19 12:32:00','COMPUTER',19.1943294,72.9701779,'PENDING'),(4,11,NULL,'thane,India','2025-04-19 12:32:00','COMPUTER',19.1943294,72.9701779,'PENDING'),(5,11,NULL,'thane,India','2025-04-19 12:32:00','COMPUTER',19.1943294,72.9701779,'PENDING'),(6,11,NULL,'thane,India','2025-04-19 12:32:00','COMPUTER',19.1943294,72.9701779,'PENDING'),(7,11,NULL,'thane,India','2025-04-19 12:32:00','COMPUTER',19.1943294,72.9701779,'PENDING'),(8,11,NULL,'thane,India','2025-04-19 12:32:00','COMPUTER',19.1943294,72.9701779,'PENDING'),(9,11,NULL,'thane,India','2025-04-19 12:32:00','COMPUTER',19.1943294,72.9701779,'PENDING'),(10,11,NULL,'thane,India','2025-04-19 12:32:00','COMPUTER',19.1943294,72.9701779,'PENDING'),(11,11,NULL,'thane,India','2025-04-19 12:32:00','COMPUTER',19.1943294,72.9701779,'PENDING'),(12,11,NULL,'thane,India','2025-04-19 12:32:00','COMPUTER',19.1943294,72.9701779,'PENDING'),(13,11,NULL,'thane,India','2025-04-19 12:32:00','COMPUTER',19.1943294,72.9701779,'PENDING'),(15,11,8,'Vashi, India\r\n','2025-04-26 12:32:00','Tablets & E-readers',40.71322355680979,-74.00557644319022,'PENDING'),(16,11,13,'Kalamboli, 410218','2025-04-25 04:32:00','Computer Peripherals',NULL,NULL,'COMPLETED'),(17,11,12,'Vashi,India','2025-04-26 06:11:00','Computer Peripherals',19.0632481,72.9987966,'ASSIGNED'),(18,11,8,'Nerul, India','2025-04-25 05:19:00','Mobile Phones',19.0335938,73.018164,'PENDING'),(19,11,12,'Kamothe , 410209','2025-04-24 02:17:00','TVs & Monitors',19.0164338,73.0806552,'PENDING'),(20,11,12,'Kalamboli, 410218','2025-04-24 16:45:00','Mixed Electronics',19.0344708,73.1149672,'PENDING'),(21,15,12,'pune station','2025-12-06 00:01:00','Mixed Electronics',18.5288773,73.8744146,'PENDING');
/*!40000 ALTER TABLE `pickup_request` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `recycler`
--

DROP TABLE IF EXISTS `recycler`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `recycler` (
  `recycler_id` int NOT NULL,
  `service_area` text NOT NULL,
  PRIMARY KEY (`recycler_id`),
  CONSTRAINT `recycler_ibfk_1` FOREIGN KEY (`recycler_id`) REFERENCES `user` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `recycler`
--

LOCK TABLES `recycler` WRITE;
/*!40000 ALTER TABLE `recycler` DISABLE KEYS */;
INSERT INTO `recycler` VALUES (8,'Chennai'),(9,'Chennai'),(12,'Mumbai, Maharashtra'),(13,'Thane, Mumbai');
/*!40000 ALTER TABLE `recycler` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user`
--

DROP TABLE IF EXISTS `user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user` (
  `user_id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `phone_no` varchar(15) NOT NULL,
  `address` text NOT NULL,
  `role` enum('GIVER','RECYCLER') NOT NULL,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user`
--

LOCK TABLES `user` WRITE;
/*!40000 ALTER TABLE `user` DISABLE KEYS */;
INSERT INTO `user` VALUES (1,'Avanti','avanti@gmail.com','03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4','9856436843','vashi','RECYCLER'),(2,'Niveda','Niveda@gmail.com','03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4','09324472801','Kamothe','GIVER'),(3,'Amma','amma@gmail.com','ef797c8118f02dfb649607dd5d3f8c7623048c9c063d532cc95c5ed7a898a64f','0932447209844','Kharghar','RECYCLER'),(4,'anita','anita@gmail.com','46b09f79db8c6c5531756e39860cfd41fa1b311104f1a416e0c6397a93e63059','1234567890','chennai','RECYCLER'),(5,'abc','abc@gmail.com','15e2b0d3c33891ebb0f1ef609ec419420c20e320ce94c65fbc8c3312448eb225','9876543210','Kamothe','RECYCLER'),(6,'adam','Adam@gmail.com','AXzD7QhOtx7tsLR7E1qM+oyNwpOYEcNyG3k91qeprI2yBt2hoJHpG8DQ6zsFk2sn','9324472801','Kamothe, Pincode: 410209','RECYCLER'),(7,'anu','anu@gmail.com','qqykUdO1VQX6I2/FXlK5kUupRxBtlGn1OnWxTFPmQn4CusQPU2wP9MXQ7vR67sDc','0932447290','chennai, Pincode: 600004','GIVER'),(8,'renu','renu@gmail.com','HofnymjF/mALVe7oXAOYYg6DPL7YSBE8TDcHVosiESwdekWW3P58Q99GDub9Sw9X','1234567890','chennai, Pincode: 600004','RECYCLER'),(9,'pqr','pqr@gmail.com','/TRuE7N1J0pYVxiRu5WWCtNYMvqs+7CaQy5gK5bBESVZ4rAaVyvVqMV9xXZmdyFm','0987654321','chennai, Pincode: 600004','RECYCLER'),(10,'uvw','uvw@gmail.com','qj5gOv2ByD/wDARbmhOmEcduGaEaOYrzInqhyfVbfBPh2uLMwQW7SEj0hfaF47m4','3567890321','Chennai, 600005, Pincode: 600004','GIVER'),(11,'Maheshwari Nadar','ammma@gmail.com','5994471abb01112afcc18159f6cc74b4f511b99806da59b3caf5a9c173cacfc5','9324472900','Kamothe,410209','GIVER'),(12,'Niveda Nadar','nivedanadar1208@gmail.com','ef797c8118f02dfb649607dd5d3f8c7623048c9c063d532cc95c5ed7a898a64f','9324472811','Sanpada, India','RECYCLER'),(13,'qwe','qwe@gmail.com','8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92','1234567890','Kalamboli, 410218','RECYCLER'),(14,'qwert','qwert@gmail.com','a665a45920422f9d417e4867efdc4fb8a04a1f3fff1fa07e998e86f7f7a27ae3','1234567890','Kalamboli, 410218','GIVER'),(15,'niveda','bs@gmail.com','4414111a1edb1dffdfa8c6429e4f9f2cccae076543cc9d7045fd217a53ebe441','1234657892','pune','GIVER');
/*!40000 ALTER TABLE `user` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-11-18 21:53:37
