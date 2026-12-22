# Did the robot visit every cell? Reading a maze log with Ballerina

A robot takes four readings in a four-cell maze. Has it finished? Try tracing this route on paper.

    red (0,0) → blue (1,0) → red (0,0) → green (0,1)

The last square, (1,1), is still empty on the drawing. A counter attached to the sensor would report four samples. A coverage check should report three distinct cells.

## Give each square a stable identity

RouteAudit takes a JSON log, parses it with fromJsonString and converts it to a RunLog using cloneWithType. The closed Cell record describes exactly three fields. An integer coordinate can still fall outside the maze, so a second check compares it with the grid dimensions.

A map associates each coordinate pair with its first plate reading. The comma in the key matters. Without it, (1,11) and (11,1) could both become 111. A repeated blue square contributes once to the blue count. A blue square that turns green on a later visit stops the audit. That gives the operator a specific location to investigate before trusting the totals.

## Decide which movements the log can represent

For consecutive samples, the program checks whether dx² + dy² exceeds one. Integer coordinates make this a compact way to allow a stationary reading and the four cardinal moves. A diagonal step scores two. That is appropriate for a cell-by-cell exploration run. A diagonal speed run would need a different rule. A dropped sample can also look like an impossible jump, so this error alone cannot diagnose a motor fault.

## Try a controlled change

Append {"x":1,"y":1,"plate":"blue"} to the sample steps. The expected missing list becomes empty and the blue count rises to two. Append the same reading again. Neither result should change.

The final scan covers the whole rectangle. On a course with solid blocks, a missing coordinate might be inaccessible. Add `"blocked":[{"x":1,"y":1}]` to the original sample. The unvisited square disappears from the missing list, but the visited count stays at three. Marking a square that was actually visited as blocked raises an error. The audit cannot infer reachability behind a wall without more information about the layout.

## Reproduce the results

Run `bal build RouteAudit.bal` and `node RouteAudit.mjs`. All seven synthetic tests passed on Ballerina 2201.14.2, including both blocked-cell cases. This checks the log analysis independently of the robot hardware.

[Source and reproduction instructions](README.md) · [Ballerina JSON conversion](https://ballerina.io/learn/by-example/json-type/)

AI assistance was used to develop the code, tests and article. All examples use synthetic data.
