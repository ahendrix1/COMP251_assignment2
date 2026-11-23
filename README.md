# Machine Inventory Database

## Problem Domain
As I slowly accumulate more and more computers, all in different stages of repair, it has become too difficult to keep track of everything
using just pen and paper or flat text files. As such, I'm creating a basic machine inventory database that can be used to store and track the status of
each machine. The database should store identifying information such as the MAC address and SN, along with information about the use case,
what services are running, and what else it is connected to. Additionally, I want to track the loose hardware I have lying around, as well as
the parts missing from each computer.

As I've been working on this, the parts tracking has turned into managing the various tasks I want to get done with each host. This is largely due to those
being much harder to manage than individual parts. As I got further, I decided to remove both.

## Business Rules

### Entities

**HOST** - A Host is an endpoint, server, or network appliance. Each host runs any number of Services, has any number of Addresses, and
    - host_ID - Three char identifier, shortened form of the hostname. Primary key.
    - hostname - Individual host name, less than 64 characters. 
    - class - Three char identifier. A hosts' class is either 'srv', 'lap', 'net', or 'vrt'; for servers, laptops, network nodes, and virtual hosts.
    - desc - Use case and notable info, less than 100 characters.
    - sn - Serial number for off the shelf hardware, less than 32 characters. Can be NULL.
    - os - Operating system, less than 64 characters.
    - os_ver - Operating system version, less than 10 characters. A value of NULL indicates a rolling or otherwise non-versioned release schedule.

**SERVICE** - A Service is any resource available from the network that does not correspond 1:1 with the devices function (i.e a computer running a print
server would have a Service, a printer with an internal print server would not.) or solely serve the localhost (i.e a DNS resolver or NTP daemon.). Each
Service is run by any number of Hosts and has any number of Addresses.
    - srv_ID - Auto-incrementing integer. Primary key.
    - srv_name - Name of program, less than 32 characters.
    - desc - Brief description of service, less than 100 characters.
    - srv_ver - Program version, less than 10 characters. A value of NULL indicates an untagged release. 

**ADDRESS** - An Address is a valid IPv4 address. Each address is had by any number of Hosts and a member of any number of zero or one Networks.
    - addr_in - IP address, exactly 4 bytes.
    - net_ID - Foreign key. A value of NULL indicates a loopback address.

**NETWORK** - A Network is a collection of Addresses.
    - net_ID - Auto-incrementing integer. Primary key.
    - addr_in - IP address of entire network, exactly 4 bytes.
    - netmask - Netmask, exactly 4 bytes.

**INTERFACE_LIST** - A Interface associates a given Host with a given Address.
    - if_ID - Auto-incrementing integer. Primary key.
    - if_name - Interface name, less than 10 characters.
    - host_ID - Foreign key.
    - addr_in - Foreign key.

**SERVER_LIST** - A Server associates a given Service with a given Host.
    - host_ID - Foreign key.
    - srv_ID - Foreign key.

**OPEN_PORT_LIST** - An Open_port is a port opened for connection, associated with a specific Service and the Address it listens on.
    - port - Port which a service connects on, smallint.
    - srv_ID - Foreign key. 
    - addr_in - Foreign key.



### Relationships

### Assumptions
    - Are all servers included in Services? - NO, only ones relevant to the broader ecosystem.
    - Can an Address be IPv6? - NO, because my ISP doesn't offer them and I can't be bothered.
    - Can multiple Hosts run the same service? - YES
    - Can services have multiple ports? - YES
