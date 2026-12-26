// Certify the selected job. Every rule is checked by the entity; the result is shown here.

var $workbench : cs.CalibraWorkbench
var $result : Object

If (Form.selectedJob=Null)
	OBJECT SET TITLE(*; "messageText"; "Select a job first.")
Else
	$workbench:=cs.CalibraWorkbench.new()
	$result:=$workbench.certify(Form.selectedJob.id)
	If ($result.success)
		OBJECT SET TITLE(*; "messageText"; "Certificate "+$result.certNumber+" issued. The job is now read-only.")
	Else
		OBJECT SET TITLE(*; "messageText"; $result.errors.join(" "))
	End if
	Form.jobs:=$workbench.jobRows()
	Form.points:=$workbench.pointRows(Form.selectedJob.id)
	OBJECT SET TITLE(*; "headerDetail"; $workbench.headerText(Form.selectedJob.id))
End if
