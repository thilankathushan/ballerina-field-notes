import ballerina/lang.regexp;
import ballerina/io;
import ballerina/file;

const ROOT = "https://github.com/thilankathushan/ballerina-field-notes/blob/main/";
const STYLE = "body{margin:0 auto;max-width:740px;padding:5vw 6vw 12vh;background:#f7f6ef;color:#162f36;font:19px/1.65 Georgia,serif}nav,small,footer{font:600 14px/1.6 system-ui;letter-spacing:.06em}nav{padding-bottom:20px;border-bottom:2px solid}h1,h2{font:700 clamp(32px,5vw,54px)/1.09 system-ui;letter-spacing:-.04em}h2{font-size:27px;margin-top:44px}a{color:#00675c;text-underline-offset:.18em}pre,code{background:#dceee7;white-space:pre-wrap;overflow-wrap:anywhere;font-size:16px}pre{padding:20px}footer{border-top:1px solid;margin-top:50px;padding-top:15px}";

function frame(string title, string body) returns string {
    return string `<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>${title}</title><style>${STYLE}</style><nav><a href="index.html">BALLERINA FIELD NOTES</a> / THILANKA THUSHAN</nav><main>${body}</main><footer>AI assistance was used for the code, tests and articles. Examples use synthetic data.</footer></html>`;
}

function markup(string line) returns string|error {
    string out = "";
    boolean code = false;
    foreach string c in line {
        if c == "`" {
            out += code ? "</code>" : "<code>";
            code = !code;
        } else {
            out += c == "&" ? "&amp;" : c == "<" ? "&lt;" : c == ">" ? "&gt;" : c;
        }
    }
    if code { return error("Unpaired backtick"); }
    return out;
}

// Deliberately limited to the two trusted, one-paragraph-per-line articles.
public function main() returns error? {
    string home = "<h1>Two ways to count twice</h1><p>Technical articles on robot navigation and team scheduling with Ballerina.</p>";
    foreach string slug in ["RouteAudit", "PracticeSlot"] {
        string article = check io:fileReadString(slug + ".md");
        string title = "";
        string body = "";
        foreach string line in regexp:split(re `\n`, article) {
            if line.startsWith("# ") {
                title = check markup(line.substring(2));
                body += "<h1>" + title + "</h1>";
            } else if line.startsWith("## ") {
                body += "<h2>" + check markup(line.substring(3)) + "</h2>";
            } else if line.startsWith("    ") {
                body += "<pre>" + check markup(line.trim()) + "</pre>";
            } else if line.startsWith("[Source") {
                body += "<p><a href=\"https://ballerina.io/learn/by-example/json-type/\">Ballerina JSON guide</a></p>";
            } else if line != "" && !line.startsWith("AI assistance") {
                body += "<p>" + check markup(line) + "</p>";
            }
        }
        if title == "" { return error("Missing title"); }
        foreach string ext in [".bal", ".json", ".mjs"] {
            string path = slug + ext;
            if !(check file:test(path, file:EXISTS)) { return error("Missing " + path); }
            body += string `<a href="${ROOT}${path}">${path}</a> · `;
        }
        body += string `<a href="${ROOT}README.md">Instructions</a>`;
        home += string `<h2><a href="${slug}.html">${title}</a></h2><small>7 TEST CASES / <a href="${ROOT}${slug}.bal">SOURCE</a></small>`;
        check io:fileWriteString(slug + ".html", frame(title, body));
    }
    check io:fileWriteString("index.html", frame("Ballerina field notes", home));
}
