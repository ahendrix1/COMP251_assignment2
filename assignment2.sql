-- DDL

DROP DATABSE IF EXISTS network_db;

CREATE DATABASE IF NOT EXISTS network_db;

USE network_db;


CREATE TABLE HOST  (
	host_ID	CHAR(3) UNIQUE NOT NULL,
	host_name VARCHAR(64) UNIQUE NOT NULL,
	class CHAR(3) NOT NULL,
	host_desc VARCHAR(100) NOT NULL,
	sn VARCHAR(32),
	os VARCHAR(64) NOT NULL,
	os_ver VARCHAR(64),
 	
	PRIMARY KEY (host_ID)
);

CREATE TABLE SERVICE (
	srv_ID INT NOT NULL AUTO_INCREMENT,
	name VARCHAR(32) NOT NULL,
	srv_desc VARCHAR(100) NOT NULL,
	srv_ver VARCHAR(10) NOT NULL,

	
	PRIMARY KEY (srv_ID)
);

CREATE TABLE INTERFACE (
	if_ID INT NOT NULL AUTO_INCREMENT,
	HOST_host_ID CHAR(3) NOT NULL,
	if_name VARCHAR(10) NOT NULL,
	ipv4 BINARY(4) UNIQUE,
	ipv6 BINARY(16) UNIQUE,
	mac BINARY(6),
	
	CONSTRAINT fk_if_host FOREIGN KEY (HOST_host_ID) REFERENCES HOST(host_ID)
	ON DELETE CASCADE,

	PRIMARY KEY (if_ID)
);

CREATE TABLE LINK_LIST (
	INTERFACE_if_ID1 INT NOT NULL,
	INTERFACE_if_ID2 INT NOT NULL,

	CONSTRAINT fk_lnk_if1 FOREIGN KEY (INTERFACE_if_ID1)
	REFERENCES INTERFACE(if_ID) ON DELETE CASCADE,
	
	CONSTRAINT fk_lnk_if2 FOREIGN KEY (INTERFACE_if_ID2) 
	REFERENCES INTERFACE(if_ID) ON DELETE CASCADE,
	
	PRIMARY KEY (INTERFACE_if_ID1, INTERFACE_if_ID2)
);

CREATE TABLE SERVER_LIST (
	SERVICE_srv_ID INT NOT NULL,
	INTERFACE_if_ID INT NOT NULL,

	CONSTRAINT fk_srv_service FOREIGN KEY (SERVICE_srv_ID) 
	REFERENCES SERVICE(srv_ID) ON DELETE CASCADE,
	
	CONSTRAINT fk_srv_if FOREIGN KEY (INTERFACE_if_ID) REFERENCES INTERFACE(if_ID)
	ON DELETE CASCADE,
	

	PRIMARY KEY (SERVICE_srv_ID, INTERFACE_if_ID)
);

-- INSERT
INSERT INTO HOST (host_ID, host_name, class, host_desc, sn, os, os_ver) VALUES
	('MAD', 'Madeline', 'lap', 'Main laptop. Thinkpad X13.', NULL,
		'OpenBSD', NULL),
	('CEL', 'Celestine', 'srv', 'Home network server. Ideapad G50/70.', NULL,
		'Alpine Linux', '3.24'), 
	('BER', 'Bernadette', 'lap', 'Test laptop. IBM Thinkpad R51.', NULL,
		'9front', 'THIS WAS SUPPOSED TO BE FUN'),
	('AGR', 'Agrippina', 'vrt', 'Cloud VPS with addressable IP', NULL,
		'OpenBSD', '8.0'),
	('PRO', 'Proserpina', 'net', 'Home router. NETGEAR R6700.', NULL, 
		'FreshTomato', '2026.5'),
	('CHR', 'Charybdis', 'net', 'VPN hub. Google AC-1304.', NULL,
		'OpenWRT', '25.12.6'),
	('LAV', 'Lavinia', 'net', 'TBD. Google AC-1304.', NULL,
		'Stock', NULL),
	('JUL', 'Julianna', 'srv', 'Missing cord, will be DMZ host. Dell GX240.',
		NULL, 'Windows XP Pro', NULL),
	('EVE', 'Eveline', 'srv', 'Missing storage and power, will be storage.',
		NULL, 'None', NULL);

INSERT INTO SERVICE (name, srv_desc, srv_ver) VALUES
	(

