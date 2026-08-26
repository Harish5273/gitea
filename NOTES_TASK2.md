# Task 2: Automate Local Gitea Project Setup

## Objective

Created a Bash script to automate the local setup of Gitea without using Docker.

The script automates:

- Project directory verification
- Dependency checking
- Dependency version checking
- Building Gitea from source
- Binary verification
- Port checking
- Starting Gitea server


## Script Features

### Error Handling

Used:

```bash
set -euo pipefail
```

to handle script failures properly.


### Logging

Created logging functions:

```bash
info()
success()
warn()
error()
```

to display clear execution status.


### Project Directory Verification

The script checks whether it is running inside the Gitea source directory by verifying:

```text
Makefile
go.mod
```

If these files are missing, the script exits.


### Dependency Checking

The script checks required tools:

```text
git
go
node
pnpm
make
```

using:

```bash
command -v
```

and displays their versions before starting the build.


## Building Gitea

Gitea is built using:

```bash
TAGS="bindata sqlite sqlite_unlock_notify" make build
```

Build tags used:

- bindata → includes frontend assets in the binary
- sqlite → enables SQLite database support
- sqlite_unlock_notify → improves SQLite locking behavior


## Binary Verification

After the build process, the script verifies:

```bash
./gitea
```

The script checks:

- Binary file exists
- Binary has execute permission

If execute permission is missing, it fixes it automatically.


## Port Configuration Change

Initially, Gitea was configured to run on port for Task1:

```text
2000
```

For Task 2 automation, it was changed to the default Gitea port:

```text
3000
```

The application URL became:

```text
http://localhost:3000
```


## Port Checking Issue

While checking port availability, the initial command was:

```bash
ss -ltn | grep -q '3000'
```

The issue was that another service was running on:

```text
30000
```

Since `30000` contains `3000`, grep matched both ports and caused a false detection.


Example:

```text
*:30000
*:3000
```


## Solution

Updated the port check to:

```bash
ss -ltn | grep -q ':3000 '
```

The space after `3000` ensures that only port 3000 is matched and not similar ports like 30000.


## Starting Gitea

The script starts Gitea using:

```bash
./gitea web &
```

The background process ID is stored using:

```bash
GITEA_PID="$!"
```

The script waits until Gitea becomes ready and then displays:

```text
Gitea URL: http://localhost:3000
```


## Testing

Verified the application using:

Check port:

```bash
ss -ltn | grep ':3000'
```

Check process:

```bash
ps aux | grep gitea
```

Browser:

```text
http://localhost:3000
```


## Learning Outcomes

Through this task, I learned:

- Bash scripting automation
- Dependency validation
- Source code build automation
- Makefile usage
- Linux process handling
- Port checking and debugging
- Automating local development setup


##TASK1 to TASK2 changes

-TASK1 port is 2000 now i change it into 3000 for TASK2
-TASK1 I mention the NOTES.md but now i change into NOTES_TAKS1.md

## Acknowlegdement

Thankyou for giving the opporunity to learn
Have nice day
