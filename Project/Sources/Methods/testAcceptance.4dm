// testAcceptance (tool4d startup method, no interface).
// Run against a fresh scratch data file with --data and --create-data, then writes the
// acceptance report to docs/evidence/ beside Project/ and quits.

var $report : Object

$report:=cs.CalibraTests.new().runAll()
Folder("/PACKAGE/docs/evidence").create()
File("/PACKAGE/docs/evidence/acceptance-results.json"; fk posix path).setText(JSON Stringify($report; *))
QUIT 4D
