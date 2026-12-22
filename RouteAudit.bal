import ballerina/io;

type Cell record {|
    int x;
    int y;
    string plate;
|};
type RunLog record {|
    int width;
    int height;
    Cell[] steps;
    record {| int x; int y; |}[] blocked = [];
|};

public function main(string raw) returns error? {
    json data = check raw.fromJsonString();
    RunLog log = check data.cloneWithType();
    if log.width < 1 || log.height < 1 || log.width > 256 || log.height > 256 {
        return error("Grid dimensions must be 1 to 256");
    }
    map<string> seen = {};
    map<boolean> walls = {};
    foreach var w in log.blocked {
        if w.x < 0 || w.x >= log.width || w.y < 0 || w.y >= log.height {
            return error("Invalid block");
        }
        walls[string `${w.x},${w.y}`] = true;
    }
    int blue = 0;
    int green = 0;
    Cell prev = {x: 0, y: 0, plate: "none"};
    foreach Cell c in log.steps {
        if c.x < 0 || c.x >= log.width || c.y < 0 || c.y >= log.height {
            return error("Outside grid");
        }
        int dx = c.x - prev.x;
        int dy = c.y - prev.y;
        if seen.length() > 0 && dx * dx + dy * dy > 1 {
            return error("Non-adjacent sample");
        }
        prev = c;
        string k = string `${c.x},${c.y}`;
        if walls.hasKey(k) { return error("Entered block " + k); }
        if seen.hasKey(k) {
            if seen[k] != c.plate {
                return error("Conflicting readings at " + k);
            }
            continue;
        }
        if c.plate == "blue" {
            blue += 1;
        } else if c.plate == "green" {
            green += 1;
        } else if c.plate != "none" && c.plate != "red" {
            return error("Unknown plate");
        }
        seen[k] = c.plate;
    }
    string[] missing = [];
    foreach int y in 0 ..< log.height {
        foreach int x in 0 ..< log.width {
            string k = string `${x},${y}`;
            if !walls.hasKey(k) && !seen.hasKey(k) {
                missing.push(k);
            }
        }
    }
    json report = {visited: seen.length(), blue: blue, green: green, missing: missing};
    io:println(report.toJsonString());
}
