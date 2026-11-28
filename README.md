# Machine Inventory Database

## Problem Domain
As I slowly accumulate more and more computers, all in different stages of repair, it has become too difficult to keep track of everything
using just pen and paper or flat text files. As such, I'm creating a basic machine inventory database that can be used to store and track the status of
each machine. The database should store identifying information such as the MAC address and SN, along with information about the use case,
what services are running, and what else it is connected to. Additionally, I want to track the loose hardware I have lying around, as well as
the parts missing from each computer.

As I've been working on this, the parts tracking has turned into managing the various tasks I want to get done with each host. This is largely due to those
being much harder to manage than individual parts. As I got further, I decided to remove both and focus more on describing the structure of the network and how they each host is used.

## Business Rules

### Entities

**HOST** - A Host is an endpoint, server, or network appliance. Each Host runs any number of Services and has any number of Interfaces.

    - host_ID - Three char identifier, shortened form of the hostname.
        Primary key.

    - hostname - Individual host name, less than 64 characters. 

    - class - Three char identifier. A hosts' class is either 
        'srv', 'lap', 'net', or 'vrt'; for servers, laptops, network nodes,
        and virtual hosts.

    - desc - Use case and notable info, less than 100 characters.

    - sn - Serial number for off the shelf hardware, less than 32 characters. 
        Can be NULL.

    - os - Operating system, less than 64 characters.

    - os_ver - Operating system version, less than 10 characters.
        A value of NULL indicates a rolling or otherwise non-versioned 
        release schedule.


**SERVICE** - A Service is any resource available from the network that does not correspond 1:1 with the devices function (i.e a laptop running a print
server would have a Service, a printer with an internal print server would not.) or solely serve the localhost (i.e a DNS resolver or NTP daemon.). Each
Service is run by any number of Hosts.

    - srv_ID - Auto-incrementing integer. Primary key.

    - name - Name of program, less than 32 characters.

    - desc - Brief description of service, less than 100 characters.

    - srv_ver - Program version, less than 10 characters. 
        A value of NULL indicates an untagged release. 

**INTERFACE** - An Interface is a network interface. Each Interface is connected to exactly one Host and any number of other Interfaces.

    - if_ID - Auto-incrementing integer. Primary key.

    - host_ID - Foreign key.

    - name - OS device name, less than 10 characters.

    - ipv4 - IPv4 address stored as a 4 byte binary. Can be NULL.

    - ipv6 - IPv6 address stored as a 16 byte binary. 
        Almost all values will be NULL, as my ISP does not offer IPv6

    - mac - MAC address stored as a 6 byte binary. Can be NULL.

**LINK_LIST** - A Link is a connection that associates exactly two Interfaces.

    - if_ID - Foreign key

    - if_ID - Foreign key.

**SERVER_LIST** - A Server associates a given Service with a given Host.

    - host_ID - Foreign key.

    - srv_ID - Foreign key.



### Relationships

### Assumptions

    - Are all servers included in Services? - NO, only ones relevant to 
        the broader ecosystem.

    - Can multiple Hosts run the same service? - YES

    - Can services have multiple ports? - YES

