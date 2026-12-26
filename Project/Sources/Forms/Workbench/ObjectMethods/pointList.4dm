// A reading was entered: validate and save it through the entity rule, then refresh.

var $workbench : cs.CalibraWorkbench
var $result : Object
var $pointID : Integer
var $saved : Real

If (Form.selectedPoint#Null)
	$workbench:=cs.CalibraWorkbench.new()
	$pointID:=Form.selectedPoint.id
	$result:=$workbench.recordReading($pointID; Form.selectedPoint.reading)
	If ($result.success)
		OBJECT SET TITLE(*; "messageText"; "Reading saved for point "+String(Form.selectedPoint.pointNo)+".")
	Else
		OBJECT SET TITLE(*; "messageText"; $result.errors.join(" "))
	End if
	Form.jobs:=$workbench.jobRows()
	Form.points:=$workbench.pointRows(Form.selectedJob.id)
End if
