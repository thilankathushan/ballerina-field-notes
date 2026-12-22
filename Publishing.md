# Publishing the field notes with Ballerina

Publish.bal converts the two articles in this repository to standalone HTML with an index. It reads trusted Markdown in a limited format (one paragraph per line, headings, inline code and indented examples). It rebuilds the footer and source links. Do not feed it untrusted input or arbitrary Markdown.

## Reproduce the build

From the repository root with Ballerina Swan Lake 2201.14.2, Java 25 and Node.js installed, run

    bal build Publish.bal
    java -jar Publish.jar
    node verify.mjs

The generator overwrites index.html, PracticeSlot.html and RouteAudit.html. Preview index.html locally. Upload the three pages together after the checks pass.

## Results

The generator produced this blog from the two articles. The checks verified the local targets of the links, the guide URL against an allowlist, article headings and disclosure text. They do not test external HTTP availability. There are 17 link occurrences across three pages. An isolated build with only RouteAudit.md correctly failed with “Missing RouteAudit.bal”.

AI assistance was used to implement and test this publishing workflow.
