// On Startup (database method, interactive run only).
// Seeds an empty data file once, then opens the Workbench. An existing database is never changed.

var $report : Object
var $window : Integer

$report:=cs.CalibraSeed.new().run()
If ($report.error)
	ALERT("Calibra could not prepare its sample data. "+$report.reason)
End if

$window:=Open form window("Workbench"; Plain form window; Horizontally centered; Vertically centered)
DIALOG("Workbench"; *)
