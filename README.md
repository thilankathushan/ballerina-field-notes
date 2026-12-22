# Ballerina field notes

Two small command-line tools for decisions that can go wrong when you count events instead of distinct people or places.

| Tool | Technical article | Sample result |
|---|---|---|
| [RouteAudit](RouteAudit.bal) | [Did the robot visit every cell?](RouteAudit.md) | 3 distinct cells, 1 blue, 1 green, missing (1,1) |
| [PracticeSlot](PracticeSlot.bal) | [When three votes lose to two](PracticeSlot.md) | Thursday at 16:00, 2 players |

## Reproduce

Install [Ballerina Swan Lake](https://ballerina.io/downloads/), Java 25 and Node.js 22 or newer. From the repository root on macOS or Linux run

```sh
bal build RouteAudit.bal
java -jar RouteAudit.jar "$(cat RouteAudit.json)"
node RouteAudit.mjs

bal build PracticeSlot.bal
java -jar PracticeSlot.jar "$(cat PracticeSlot.json)"
node PracticeSlot.mjs
```

Each test runner compares an independent JavaScript calculation and the compiled Ballerina program against seven expected results. Use small inputs because the shell passes JSON as one argument. Never put personal or confidential information in command-line arguments.

## Adapt the examples

* [Route log](RouteAudit.json) — zero-based x and y, one sample per cardinal step or stop. Plates are red, blue, green or none. Optional blocked is an array of x/y objects. Width and height range from 1 to 256. Diagonal speed runs are outside scope.
* [Practice poll](PracticeSlot.json) — use unique anonymous IDs, zero-based slot indices and a positive quorum. A catcher is required by default. Set generalPractice to true for attendance-only sessions. Bullpen mode takes priority. Run `node trial.mjs` after building PracticeSlot to reproduce a 20-player tie using placeholder slots. Set bullpen to true and mark pitchers with pitcher set to true to require a separate pitcher.

## Scope

Tested on synthetic examples using Ballerina 2201.14.2. Neither hardware deployment nor a live team trial is claimed. AI assistance was used to develop the code, tests and articles.
