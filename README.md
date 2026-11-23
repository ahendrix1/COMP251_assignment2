# Machine Inventory Database

## Problem Domain
As I slowly accumulate more and more computers, all in different stages of repair, it has become too difficult to keep track of everything
using just pen and paper or flat text files. As such, I'm creating a basic machine inventory database that can be used to store and track the status of
each machine. The database should store identifying information such as the MAC address and SN, along with information about the use case,
what services are running, and what else it is connected to. Additionally, I want to track the loose hardware I have lying around, as well as
the parts missing from each computer.

## Business Rules

### Entities

**HOST** - A Host is an endpoint, server, or network appliance.
    - hostID
    - hostname
    - class
    - description
    - sn
    - os

**SERVICE** - A Service is any resource available from the network that does not correspond 1:1 with the devices function (i.e a computer running a print
server would have a Service, a printer with an internal print server would not.) or solely serve the localhost (i.e a DNS resolver or NTP daemon.).
    - name
    - description
    - version
    - port

**ADDRESS** - An Address is a valid IPv4 address.
    - addr_in
    - netID

**PART** - A Part is any individual component that can be reasonably removed and replaced outside of basic mechanical functioning (i.e a laptop's hard drive is a Part, but the built-in fans are not.).

**NETWORK** - A Network is a collection of Addresses.
    - netID
    - addr_in
    - netmask

**HOST_MANIFEST** - A Host_manifest associates a list of Parts currently installed in a given Host
    - hostID
    - partID

**INTERFACE_LIST** - A Interface associates a given Host with a given Address.
    - hostID
    - addr_in
    - mac




### Relationships

### Assumptions
    - Are all servers included in Services? - NO, only ones relevant to the broader ecosystem.
    - Can an Address be IPv6? - NO, because my ISP doesn't offer them.
    - Does each individual Part need to be recorded? - NO, the Part table focuses on replaceable, standardized parts (SATA drives, PCI expansion cards, etc.) 
      Counting every screw would be overly complex.
