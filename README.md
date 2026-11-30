# Machine Inventory Database

## Problem Domain
As I slowly accumulate more and more computers, all in different stages of repair, it has become too difficult to keep track of everything
using just pen and paper or flat text files. As such, I'm creating a basic machine inventory database that can be used to store and track the status of
each machine. The database should store identifying information such as the MAC address and SN, along with information about the use case,
what services are running, and what else it is connected to. Additionally, I want to track the loose hardware I have lying around, as well as
the parts missing from each computer. A lot of this is going to be rearranged during this break.
https://github.com/ahendrix1/COMP251_assignment2/edit/main/README.md
As I've been working on this, the parts tracking has turned into managing the various tasks I want to get done with each host. This is largely due to those
being much harder to manage than individual parts. As I got further, I decided to remove both and focus more on describing the structure of the network and how each host is used. A lot of the specifics are NULL values, largely for security / privacy / paranoia.

## Business Rules

### Entities

**HOST** - A Host is an endpoint, server, or network appliance. Each Host has any number of interfaces.

    - host_ID - Three char identifier, shortened form of the hostname.
        Primary key.

    - host_name - Individual host name, less than 64 characters. 

    - class - Three char identifier. A hosts' class is either 
        'srv', 'lap', 'net', or 'vrt'; for servers, laptops, network nodes,
        and virtual hosts.

    - host_desc - Use case and notable info, less than 100 characters.

    - sn - Serial number for off the shelf hardware, less than 32 characters. 
        Can be NULL.

    - os - Operating system, less than 64 characters.

    - os_ver - Operating system version, less than 64 characters.
        A value of NULL either indicates a rolling, non-versioned 
        release schedule or that I'm unable to tell.


**SERVICE** - A Service is any resource available from the network that does not correspond 1:1 with the devices function (i.e a laptop running a print
server would have a Service, a printer with an internal print server would not.) or solely serve the localhost (i.e a DNS resolver or NTP daemon.). A Service is served by an Interface.

    - srv_ID - Auto-incrementing integer. Primary key.

    - srv_name - Name of program, less than 32 characters.

    - srv_desc - Brief description of service, less than 100 characters.

    - srv_ver - Program version, less than 10 characters. 
        A value of NULL indicates an untagged release. 

**INTERFACE** - An Interface is a network interface. Each Interface is connected to exactly one Host and any number of other Interfaces. An Interface can serve any number of servers.

    - if_ID - Auto-incrementing integer. Primary key.

    - host_ID - Foreign key.

    - if_name - OS device name, less than 10 characters.

    - ipv4 - IPv4 address stored as a 4 byte unsigned INT. Can be NULL.

    - ipv6 - IPv6 address stored as a 16 byte binary. 
        Almost all values will be NULL, as my ISP does not offer IPv6

    - mac - MAC address stored as a 6 byte binary. Can be NULL.

**LINK_LIST** - A Link is a connection that associates exactly two Interfaces.

    - if_ID1 - Foreign key

    - if_ID2 - Foreign key.

**SERVER_LIST** - A Server associates a given Service with a given Interface.

    - if_ID - Foreign key.

    - srv_ID - Foreign key.



### Relationships

A **HOST** <ins>has</ins> an **INTERFACE**,  an **INTERFACE** is had by a **HOST**.

An **INTERFACE** <ins>connects</ins> to an **INTERFACE**. Associated by **LINK_LIST**.

A **INTERFACE** <ins>serves</ins> a **SERVICE**, a **SERVICE** is served by an **INTERFACE**. Associated by **SERVER_LIST**

### Assumptions

    - Can an IP address be NULL? - YES, as the network is primarily IPv4. 
        Both IP addresses can be NULL if the host is only addressable by MAC (i.e, a switch).

    - Are all services recorded? - NO, as most services solely serve the localhost, and as such
        are of little relevance to the structure of the whole network.

    - Is a hostname required to be a FQDN? - NO, it's just the short form. Having .home.arpa over
        and over would be redundant.
        
    - Can Links be between more than two Interfaces? - NO, mesh topologies are represented by separate
        Link entries.

    - Can a Service run on multiple Interfaces? - YES.
    

## Queries
### HOST
`-- list all servers and their descriptions
SELECT host_name, host_desc
FROM HOST
WHERE class = "srv";`
<img width="536" height="120" alt="Screenshot from 2026-11-30 at 10_12_42 113979819" src="https://github.com/user-attachments/assets/51687eca-4c00-49d0-af49-74e8d5697003" />

`-- Count hosts by OS
SELECT os, COUNT(*)
FROM HOST
GROUP BY os;`
<img width="336" height="250" alt="Screenshot from 2026-11-30 at 10_12_49 733731750" src="https://github.com/user-attachments/assets/cf85b09f-cbea-4e1f-ad3e-979fdc9f5535" />


`-- get wireguard addresses and host info.
SELECT host_name, host_desc, INET_NTOA(ipv4)
FROM HOST
LEFT JOIN INTERFACE ON HOST_host_ID = host_ID
WHERE INET_ATON('10.66.1.0') < ipv4 AND ipv4 < INET_ATON('10.66.3.254');`

<img width="629" height="136" alt="Screenshot from 2026-11-30 at 10_12_55 937888108" src="https://github.com/user-attachments/assets/e1fa6b3c-21c0-4e01-ae7e-b0404ce2aa89" />

### SERVICE
` -- all services running on celestine
SELECT srv_name, srv_desc
FROM SERVICE
INNER JOIN SERVER_LIST ON srv_ID = SERVICE_srv_ID
INNER JOIN INTERFACE ON if_ID = INTERFACE_if_ID
WHERE HOST_host_ID = 'CEL';`
<img width="333" height="264" alt="Screenshot from 2026-11-30 at 10_13_11 511627267" src="https://github.com/user-attachments/assets/bc7f4694-513c-4f46-abc7-df293cd31790" />
`-- all info about sshd
SELECT *
FROM SERVICE
WHERE srv_name = 'sshd';`
<img width="626" height="68" alt="Screenshot from 2026-11-30 at 10_13_52 541690320" src="https://github.com/user-attachments/assets/93c5acf0-01b0-4a30-b243-14342935bfab" />
`-- DNS services
SELECT srv_name, srv_desc
FROM SERVICE
WHERE srv_desc LIKE '%DNS%';`
<img width="381" height="88" alt="Screenshot from 2026-11-30 at 10_14_13 308385638" src="https://github.com/user-attachments/assets/65f5ef82-84e3-48b3-add5-ff80934faa46" />

### INTERFACE
`-- All interfaces on Agrippina
SELECT if_name, INET_NTOA(ipv4)
WHERE HOST_host_ID = 'AGR';
`
<img width="432" height="125" alt="Screenshot from 2026-11-30 at 10_14_19 411015066" src="https://github.com/user-attachments/assets/895fffe7-2fab-4590-9638-a7bcd83c3dab" />
`
-- interfaces per host
SELECT HOST_host_ID, host_name, COUNT(*))
FROM INTERFACE
JOIN HOST ON HOST_host_ID = host_ID
GROUP BY host_name;`

<img width="638" height="178" alt="Screenshot from 2026-11-30 at 10_14_26 481966605" src="https://github.com/user-attachments/assets/05feee4c-cd1b-438e-b642-34595b3189be" />
`-- host with address 192.168.3.1
SELECT host_name, host_desc, INET_NTOA(ipv4)
FROM INTERFACE
JOIN HOST ON HOST_host_ID = host_ID
WHERE ipv4 = INET_ATON('192.168.3.1')`
<img width="602" height="118" alt="Screenshot from 2026-11-30 at 10_16_49 378976686" src="https://github.com/user-attachments/assets/5985e31d-3dca-4980-876e-29296e0601cc" />

### SERVER_LIST
`-- all servers on wireguard
SELECT srv_name, if_name, INET_NTOA(ipv4)
FROM SERVER_LIST
LEFT JOIN SERVICE ON SERVICE_srv_ID = srv_ID
RIGHT JOIN INTERFACE ON INTERFACE_if_ID = if_ID
WHERE INET_ATON('10.66.1.0') < ipv4 AND ipv4 < INET_ATON('10.66.3.254');`
<img width="601" height="160" alt="Screenshot from 2026-11-30 at 10_14_34 944332332" src="https://github.com/user-attachments/assets/ee15d9fd-5b63-44a2-91c0-875059778c63" />
`-- every ssh instance and interface
SELECT HOST_host_ID, if_name
FROM SERVER_LIST
LEFT JOIN SERVICE ON SERVICE_srv_ID = srv_ID
RIGHT JOIN INTERFACE ON INTERFACE_if_ID = if_ID
WHERE srv_name = 'sshd';`
<img width="417" height="161" alt="Screenshot from 2026-11-30 at 10_14_46 316277114" src="https://github.com/user-attachments/assets/4bf19f64-5f2a-4488-a348-ca02816c8874" />
`-- everything on the home ethernet
SELECT srv_name, srv_desc
FROM SERVER_LIST
LEFT JOIN SERVICE ON SERVICE_srv_ID = srv_ID
JOIN LINK_LIST ON INTERFACE_if_ID1 = if_ID
WHERE if_ID = 4;`
<img width="402" height="178" alt="Screenshot from 2026-11-30 at 10_14_51 576866043" src="https://github.com/user-attachments/assets/09301794-d8fb-4965-8105-ee7b9853d87e" />


### LINK_LIST
`-- grab hosts connected to Proserpina
SELECT host_name, if_name
FROM HOST
JOIN INTERFACE ON HOST_host_ID = host_ID
LEFT JOIN LINK_LIST ON if_ID = INTERFACE_if_ID1
WHERE INTERFACE_if_ID2 = ANY (SELECT if_ID FROM INTERFACE WHERE HOST_host_ID = 'PRO');`
<img width="396" height="133" alt="Screenshot from 2026-11-30 at 10_14_57 886795962" src="https://github.com/user-attachments/assets/7b217aaf-5647-4ba5-943b-539914a7a292" />
`-- wireless clients
SELECT HOST_host_ID, INTERFACE_if_ID1, INTERFACE_if_ID2
FROM INTERFACE
INNER JOIN LINK_LIST ON INTERFACE_if_ID1 = if_ID OR INTERFACE_if_ID2 = if_ID
WHERE INTERFACE_if_ID2 BETWEEN 4 AND 6;`
<img width="632" height="189" alt="Screenshot from 2026-11-30 at 10_15_12 494566343" src="https://github.com/user-attachments/assets/12f76aef-9ae1-4ce0-81a5-6e75aa650dcc" />

`-- all links
SELECT if1.HOST_host_ID, INTERFACE_if_ID1, INTERFACE_if_ID2, if2.HOST_host_ID
FROM LINK_LIST
INNER JOIN INTERFACE if1 ON INTERFACE_if_ID1 = if1.if_ID
INNER JOIN INTERFACE if2 ON INTERFACE_if_ID2 = if2.if_ID;`
<img width="834" height="229" alt="Screenshot from 2026-11-30 at 10_15_30 949092082" src="https://github.com/user-attachments/assets/adefcfc3-6d3c-4abd-934a-2255402d477d" />
