# Machine Inventory Database

## Problem Domain
As I slowly accumulate more and more computers, all in different stages of repair, it has become too difficult to keep track of everything
using just pen and paper or flat text files. As such, I'm creating a basic machine inventory database that can be used to store and track the status of
each machine. The database should store identifying information such as the MAC address and SN, along with information about the use case,
what services are running, and what else it is connected to. Additionally, I want to track the loose hardware I have lying around, as well as
the parts missing from each computer. A lot of this is going to be rearranged during this break.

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
    
