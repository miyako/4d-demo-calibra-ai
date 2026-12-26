// Job list selection changed: show the job's points and its summary.

var $workbench : cs.CalibraWorkbench
If (Form.selectedJob#Null)
	$workbench:=cs.CalibraWorkbench.new()
	Form.points:=$workbench.pointRows(Form.selectedJob.id)
	OBJECT SET TITLE(*; "headline"; "Job "+Form.selectedJob.jobNumber)
	OBJECT SET TITLE(*; "headerDetail"; $workbench.headerText(Form.selectedJob.id))
	OBJECT SET TITLE(*; "messageText"; "")
End if
