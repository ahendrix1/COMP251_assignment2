# Machine Inventory Database

## Problem Domain
As I slowly accumulate more and more computers, all in different stages of repair, it has become too difficult to keep track of everything
using just pen and paper or flat text files. As such, I'm creating a basic machine inventory database that can be used to store and track the status of
each machine. The database should store identifying information such as the MAC address and SN, along with information about the use case,
what services are running, and what else it is connected to. Additionally, I want to track the loose hardware I have lying around, as well as
the parts missing from each computer.

## Business Rules

### Entities

**HOST**

**SERVICE**

**ADDRESS**

**PART** - 

**DEPENDENCY** - A Dependency is any outside service not under our personal control, such as a SaaS platform.

**HOST_MANIFEST** - A Host_manifest associates a list of Parts currently installed in a given Host

**HOST_LINK** - A Host_link records each connection between two Hosts.

**INTERFACE_LIST** - A Interface associates a given Host with a given Address.



### Relationships

### Assumptions

