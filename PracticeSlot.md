# When three votes lose to two: scheduling baseball practice in Ballerina

Tuesday has three available players. Thursday has two. For a catching drill, Thursday can still be the better choice if the only catcher is free that day.

PracticeSlot models a small availability poll with Ballerina records. Each player has an anonymous ID, a catcher flag and a list of acceptable slot indices. The poll supplies the labels and the minimum attendance. The example uses a two-person minimum to make the decision easy to check by hand.

## Count people once

Player A selects Thursday twice. That can happen when a form export includes duplicate entries. The inner loop stops at the first matching slot for each player. A contributes one vote, and B supplies the second.

A second row bearing A’s ID is a different problem. The two rows might disagree about availability or the catcher role. The tool rejects that poll so the organiser can resolve the conflict. IDs are case-sensitive, so use consistent codes when exporting the responses.

## Apply the constraints before ranking

For each time, the program tracks attendance and whether anyone can catch. A slot enters the comparison only after it meets both conditions. If a better eligible slot appears, the program clears the old choices. Equal scores stay together in schedule order so the organiser can decide based on ground availability.

Try raising the minimum to three in PracticeSlot.json. Tuesday reaches three without a catcher. Thursday has a catcher but falls short by one. The expected output is an empty choices array and zero eligible attendance. That zero describes the best eligible session. Players did respond.

## Where the model stops

The program scans the availability lists once per proposed time. This keeps the logic easy to inspect for a small squad. A league managing hundreds of sessions could instead index responses by slot, taking care to deduplicate votes before counting.

## General practice without position constraints

Set `"generalPractice":true` to compare attendance alone. In a separate check, 20 anonymous entries each selected both options. With quorum set to 20, both times qualified. The program preserved the tie, leaving the final choice to the organiser. Run `node trial.mjs` after compiling to reproduce the comparison with generic time labels. Bullpen mode takes priority if both flags are enabled.

## Can one player fill two roles?

Set `"bullpen":true` and give player A the additional field `"pitcher":true`. Thursday now fails. A is the only person who can fill either role. Move the pitcher flag to B and Thursday qualifies again.

The implementation counts catchers, pitchers and distinct players with either skill. Both role counts must be positive, and the combined group must contain at least two people. This works for two roles. With more positions, a matching algorithm would be a better way to check every assignment.

Run `bal build PracticeSlot.bal` and `node PracticeSlot.mjs`. All seven synthetic tests passed on Ballerina 2201.14.2, including the two role assignments above.

[Source and reproduction instructions](README.md) · [Ballerina JSON conversion](https://ballerina.io/learn/by-example/json-type/)

AI assistance was used to develop the code, tests and article. All examples use synthetic data.
