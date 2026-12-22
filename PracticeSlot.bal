import ballerina/io;

type Player record {|
    string id;
    boolean catcher;
    boolean pitcher = false;
    int[] slots;
|};
type Poll record {|
    int quorum;
    boolean generalPractice = false;
    boolean bullpen = false;
    string[] labels;
    Player[] players;
|};

public function main(string raw) returns error? {
    json data = check raw.fromJsonString();
    Poll poll = check data.cloneWithType();
    if poll.quorum < 1 || poll.labels.length() == 0 {
        return error("Invalid quorum or empty schedule");
    }
    map<boolean> ids = {};
    map<boolean> names = {};
    foreach string label in poll.labels {
        if label.trim() == "" || names.hasKey(label) {
            return error("Blank or duplicate slot");
        }
        names[label] = true;
    }
    foreach Player p in poll.players {
        if p.id.trim() == "" || ids.hasKey(p.id) {
            return error("Blank or duplicate player");
        }
        ids[p.id] = true;
        foreach int s in p.slots {
            if s < 0 || s >= poll.labels.length() {
                return error("Unknown slot");
            }
        }
    }
    int best = 0;
    string[] choices = [];
    foreach int i in 0 ..< poll.labels.length() {
        int total = 0;
        int catchers = 0;
        int pitchers = 0;
        int specialists = 0;
        foreach Player p in poll.players {
            foreach int s in p.slots {
                if s == i {
                    total += 1;
                    if p.catcher { catchers += 1; }
                    if p.pitcher { pitchers += 1; }
                    if p.catcher || p.pitcher { specialists += 1; }
                    break;
                }
            }
        }
        boolean covered = poll.bullpen ? (catchers > 0 && pitchers > 0 && specialists >= 2) : (poll.generalPractice || catchers > 0);
        if covered && total >= poll.quorum && total >= best {
            if total > best {
                choices = [];
                best = total;
            }
            choices.push(poll.labels[i]);
        }
    }
    json report = {attendance: best, choices: choices};
    io:println(report.toJsonString());
}
