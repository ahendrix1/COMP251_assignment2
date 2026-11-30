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
	srv_name VARCHAR(32) NOT NULL,
	srv_desc VARCHAR(100) NOT NULL,
	srv_ver VARCHAR(10),

	
	PRIMARY KEY (srv_ID)
);

CREATE TABLE INTERFACE (
	if_ID INT NOT NULL AUTO_INCREMENT,
	HOST_host_ID CHAR(3) NOT NULL,
	if_name VARCHAR(10) NOT NULL,
	ipv4 INT UNSIGNED,
	ipv6 BINARY(16),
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
	('LAV', 'Lavinia', 'net', 'Missing cord. Google AC-1304.', NULL,
		'Stock', NULL),
	('JUL', 'Julianna', 'srv', 'Missing cord, will be DMZ host. Dell GX240.',
		NULL, 'Windows XP Pro', NULL),
	('EVE', 'Eveline', 'srv', 'Missing storage and power, will be storage.',
		NULL, 'None', NULL);

INSERT INTO SERVICE (srv_name, srv_desc, srv_ver) VALUES
	('deluge', 'p2p client + webserver', NULL),
	('nginx', 'internal webserver', NULL),
	('radicale', 'CalDAV', NULL),
	('jellyfin', 'Media server', NULL),
	('pihole', 'DNS adblock', NULL),
	('unbound', 'DNS resolver + cache', NULL),
	('dnsmasq', 'DHCP', NULL),
	('sshd', 'SSH', NULL),
	('httpd', 'HTTP server', NULL),
	('fingerd', 'Finger', NULL);

INSERT INTO INTERFACE (HOST_host_ID, if_name, ipv4, ipv6, mac) VALUES
	('MAD', 'qwx0', INET_ATON('192.168.1.25'), NULL, NULL),
	('CEL', 'eth0', INET_ATON('192.168.2.1'), NULL, NULL),
	('BER', 'fxp0', INET_ATON('192.168.2.3'), NULL, NULL),
	('PRO', 'br0', INET_ATON('192.168.3.1'), NULL, NULL),
	('PRO', 'wl0', INET_ATON('192.168.3.1'), NULL, NULL),
	('PRO', 'wl1', INET_ATON('192.168.3.1'), NULL, NULL),
	('AGR', 'vio0', NULL, NULL, NULL),
	('CHR', 'eth0', INET_ATON('192.168.3.2'), NULL, NULL),
	('MAD', 'wg0', INET_ATON('10.66.1.25'), NULL, NULL),
	('CEL', 'wg0', INET_ATON('10.66.2.1'), NULL, NULL),
	('AGR', 'wg0', INET_ATON('10.66.3.1'), NULL, NULL),
	('CHR', 'wg0', INET_ATON('10.66.3.2'), NULL, NULL),
	('MAD', 'lo0', INET_ATON('127.0.0.1'), NULL, NULL),
	('CEL', 'lo0', INET_ATON('127.0.0.1'), NULL, NULL),
	('BER', 'lo0', INET_ATON('127.0.0.1'), NULL, NULL),
	('PRO', 'lo0', INET_ATON('127.0.0.1'), NULL, NULL),
	('AGR', 'lo0', INET_ATON('127.0.0.1'), NULL, NULL),
	('CHR', 'lo0', INET_ATON('127.0.0.1'), NULL, NULL),
	('PRO', 'wlan0', NULL, NULL, NULL);

INSERT INTO SERVER_LIST (SERVICE_srv_ID, INTERFACE_if_ID) VALUES
	(1,2),
	(2,2),
	(2,10),
	(3,2),
	(4,2),
	(5,2),
	(6,14),
	(7,4),
	(7,5),
	(7,6),
	(8,2),
	(8,9),
	(8,10),
	(8,11),
	(8,12),
	(9,7),
	(10,7);

INSERT INTO LINK_LIST (INTERFACE_if_ID1, INTERFACE_if_ID2) VALUES
	(1,6),
	(2,4),
	(3,4),
	(7,19),
	(9,11),
	(10,11),
	(12,11);


-- QUERIES


-- HOST
-- list all servers and their descriptions
SELECT host_name, host_desc
FROM HOST
WHERE class = "srv";

-- Count hosts by OS
SELECT os, COUNT(*)
FROM HOST
GROUP BY os;

-- get wireguard addresses and host info.
SELECT host_name, host_desc, INET_NTOA(ipv4)
FROM HOST
LEFT JOIN INTERFACE ON HOST_host_ID = host_ID
WHERE INET_ATON('10.66.1.0') < ipv4 AND ipv4 < INET_ATON('10.66.3.254');


-- SERVICE
-- all services running on Celestine
SELECT srv_name, srv_desc
FROM SERVICE
INNER JOIN SERVER_LIST ON srv_ID = SERVICE_srv_ID
INNER JOIN INTERFACE ON if_ID = INTERFACE_if_ID
WHERE HOST_host_ID = 'CEL';

-- all info about sshd
SELECT *
FROM SERVICE
WHERE srv_name = 'sshd';

-- DNS services
SELECT srv_name, srv_desc
FROM SERVICE
WHERE srv_desc LIKE '%DNS%';


-- INTERFACE
-- All interfaces on Agrippina
SELECT if_name, INET_NTOA(ipv4)
WHERE HOST_host_ID = 'AGR';

-- interfaces per host
SELECT HOST_host_ID, host_name, COUNT(*))
FROM INTERFACE
JOIN HOST ON HOST_host_ID = host_ID
GROUP BY host_name;

-- host with address 192.168.3.1
SELECT host_name, host_desc, INET_NTOA(ipv4)
FROM INTERFACE
JOIN HOST ON HOST_host_ID = host_ID
WHERE ipv4 = INET_ATON('192.168.3.1')


-- SERVER_LIST
-- all servers on wireguard
SELECT srv_name, if_name, INET_NTOA(ipv4)
FROM SERVER_LIST
LEFT JOIN SERVICE ON SERVICE_srv_ID = srv_ID
RIGHT JOIN INTERFACE ON INTERFACE_if_ID = if_ID
WHERE INET_ATON('10.66.1.0') < ipv4 AND ipv4 < INET_ATON('10.66.3.254');

-- every ssh instance and interface
SELECT HOST_host_ID, if_name
FROM SERVER_LIST
LEFT JOIN SERVICE ON SERVICE_srv_ID = srv_ID
RIGHT JOIN INTERFACE ON INTERFACE_if_ID = if_ID
WHERE srv_name = 'sshd';

-- everything on the home ethernet
SELECT srv_name, srv_desc
FROM SERVER_LIST
LEFT JOIN SERVICE ON SERVICE_srv_ID = srv_ID
JOIN LINK_LIST ON INTERFACE_if_ID1 = if_ID
WHERE if_ID = 4;


-- LINK_LIST
-- grab hosts connected to Proserpina
SELECT host_name, if_name
FROM HOST
JOIN INTERFACE ON HOST_host_ID = host_ID
LEFT JOIN LINK_LIST ON if_ID = INTERFACE_if_ID1
WHERE INTERFACE_if_ID2 = ANY (SELECT if_ID FROM INTERFACE WHERE HOST_host_ID = 'PRO');

-- wireless clients
SELECT HOST_host_ID, INTERFACE_if_ID1, INTERFACE_if_ID2
FROM INTERFACE
INNER JOIN LINK_LIST ON INTERFACE_if_ID1 = if_ID OR INTERFACE_if_ID2 = if_ID
WHERE INTERFACE_if_ID2 BETWEEN 4 AND 6;

-- all links
SELECT if1.HOST_host_ID, INTERFACE_if_ID1, INTERFACE_if_ID2, if2.HOST_host_ID
FROM LINK_LIST
INNER JOIN INTERFACE if1 ON INTERFACE_if_ID1 = if1.if_ID
INNER JOIN INTERFACE if2 ON INTERFACE_if_ID2 = if2.if_ID;
